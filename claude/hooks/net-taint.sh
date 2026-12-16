#!/usr/bin/env bash
# Session-scoped network taint tracking.
#
# The realistic attack is not text that talks Claude into something bad, but a downloaded page
# that makes an ordinary action happen in a context the attacker controls: their URL, script,
# repo or config value. Downloading untrusted content is the first half of that chain; running
# code the classifier can be argued about, or reaching the network again, is the second. This
# hook is a deterministic backstop under the auto-mode classifier: a classifier can be argued
# with by text in its context, a grep cannot.
#
# Taint sources (subagents included, since they share the session id):
#   WebFetch, browser MCP tools, and Bash commands that run a raw HTTP/socket client (or inline
#   code using an HTTP library). Web searches, gh, git and package managers do not taint.
#   Every taint-source event is appended to the marker, which doubles as the download log.
#
# Once tainted, for Bash:
#   deny  inline interpreter code (python -c, python3 - <<EOF, node -e, perl -e, | python ...),
#         with guidance so the model reroutes to sed/Edit/Write/jq on its own
#   ask   network clients, shell re-entry, privilege/persistence tools, publishing,
#         git remote rewrites, sensitive paths (~/.ssh, ~/.claude config, shell rc files) and
#         anything touching the taint markers
#
# Clearing: only the user can, by submitting exactly "/untaint" (or "untaint") as a prompt. That
# runs this script as a UserPromptSubmit hook, which the model cannot trigger. "/taint" shows the
# status and the download log. The marker is append-only (chflags uappnd) so a stray rm can't
# clear it; the cleared log is kept under cleared/.
#
# Wired as PreToolUse on WebFetch|Bash|browser MCP tools, and as UserPromptSubmit. Model-facing
# documentation is the "Network taint" section of ~/.claude/CLAUDE.md.

set -u

command -v jq >/dev/null 2>&1 || exit 0

payload=$(cat)
event=$(jq -r '.hook_event_name // "PreToolUse"' <<<"$payload")
session=$(jq -r '.session_id // "unknown"' <<<"$payload")
state_dir="${NET_TAINT_DIR:-$HOME/.claude/state/net-taint}"
marker="$state_dir/$session"
notify="$state_dir/notify/$session"

now() { date -u +%Y-%m-%dT%H:%M:%SZ; }
flat() { tr '\n\t' '  ' | cut -c1-"${1:-200}"; }
has_chflags() { command -v chflags >/dev/null 2>&1; }

# Formats the download log for the user: the first taint, then the most recent entries.
show_log() {
  local n
  n=$(wc -l <"$marker" | tr -d ' ')
  printf 'Tainted since %s by %s. %s download(s) logged:\n' \
    "$(head -1 "$marker" | cut -f1)" "$(head -1 "$marker" | cut -f2)" "$n"
  tail -20 "$marker" | awk -F'\t' '{ printf "  %s  %-10s %s\n", substr($1, 12, 8), $2, $3 }'
  [ "$n" -gt 20 ] && printf '  (%s earlier, full log: %s)\n' "$((n - 20))" "$marker"
  return 0
}

block() { jq -n --arg r "$1" '{decision: "block", reason: $r}'; exit 0; }

# ---------------------------------------------------------------------------------------------
if [ "$event" = "UserPromptSubmit" ]; then
  prompt=$(jq -r '.prompt // empty' <<<"$payload" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
  case "$prompt" in
    /untaint | untaint)
      [ -f "$marker" ] || block "This session isn't network-tainted."
      summary=$(show_log)
      mkdir -p "$state_dir/cleared" "$state_dir/notify"
      has_chflags && chflags nouappnd "$marker"
      mv "$marker" "$state_dir/cleared/$session.$(date -u +%Y%m%dT%H%M%SZ)"
      now >"$notify"
      block "Network taint cleared. Claude will be told with your next message. What you cleared:
$summary"
      ;;
    /taint | taint)
      [ -f "$marker" ] || block "This session isn't network-tainted."
      block "$(show_log)
Review these, then submit /untaint to clear."
      ;;
  esac
  if [ -f "$notify" ]; then
    when=$(cat "$notify")
    rm -f "$notify"
    jq -n --arg w "$when" '{hookSpecificOutput: {hookEventName: "UserPromptSubmit",
      additionalContext: ("The user reviewed this session'"'"'s downloads and cleared its network taint at " + $w + ". The taint rules no longer apply until something downloads web content again.")}}'
  fi
  exit 0
fi

# ---------------------------------------------------------------------------------------------
tool=$(jq -r '.tool_name // empty' <<<"$payload")

newly_tainted=""
decision=""
reason=""

# Appends a taint-source event to the marker, creating it (append-only) on first taint.
log_taint() {
  local fresh=""
  [ -f "$marker" ] || fresh=1
  mkdir -p "$state_dir"
  printf '%s\t%s\t%s\n' "$(now)" "$1" "$2" >>"$marker"
  if [ -n "$fresh" ]; then
    has_chflags && chflags uappnd "$marker"
    newly_tainted=$1
    find "$state_dir" -type f -mtime +30 \( -exec chflags nouappnd {} \; -o -true \) \
      -exec rm -f {} \; 2>/dev/null
  fi
}

# Word boundaries that also see through quotes, $( and paths: "curl, $(curl, /usr/bin/curl.
B='(^|[^[:alnum:]_.-])'
E='([^[:alnum:]_-]|$)'
INTERP='(python[0-9.]*|pypy[0-9.]*|node|nodejs|ruby|perl|php|deno|bun|lua|Rscript|osascript)'
FLAGS='([[:space:]]+-[^[:space:]]*)*'
SHELLS='(bash|sh|zsh|fish|dash|ksh)'

matches() { grep -Eq -- "$1" <<<"$cmd"; }

LOCAL='(localhost|127\.0\.0\.1|\[::1\]|0\.0\.0\.0)'

# True when the command names a local host and no remote URL (a dev server, a local MCP server).
# A client with no literal URL at all (curl "$URL") is not local.
local_only() {
  matches "$LOCAL" || return 1
  ! grep -Eo 'https?://(\[[^]]*\]|[^]/[:space:]"'"'"':]+)' <<<"$cmd" | grep -Evq "^https?://${LOCAL}\$"
}

http_client() {
  matches "${B}(curl|wget|nc|ncat|netcat|socat|telnet|aria2c)${E}" \
    || matches '(^|[;&|(`]|\$\()[[:space:]]*(https?|xh)[[:space:]]' \
    || matches '(urllib\.request|urlopen|requests\.(get|post|put|request|Session)|httpx|niquests|aiohttp|http\.client|fetch\()'
}

fetches() { http_client && ! local_only; }

inline_code() {
  matches "${B}${INTERP}${FLAGS}[[:space:]]+(-c|-e|-E|-p|-pe|-pi|-ne|--eval|--print|-)([[:space:]\"']|$)" \
    || matches "${B}${INTERP}${FLAGS}[[:space:]]*<<" \
    || matches "\|[[:space:]]*${INTERP}${FLAGS}[[:space:]]*($|[;&|)])" \
    || matches "${B}(deno|bun)[[:space:]]+eval${E}"
}

risky() {
  if matches 'net-taint|\.claude/state'; then
    echo "touches the network-taint markers (only the user clears taint, with /untaint)"
  elif matches "${B}(ssh|scp|sftp|rsync|ftp)${E}" || fetches; then
    echo "runs a network client (possible exfiltration or a second download)"
  elif matches "${B}${SHELLS}[[:space:]]+(-[[:alnum:]]*c|-s|<<)" \
    || matches "\|[[:space:]]*(sudo[[:space:]]+)?${SHELLS}([[:space:]]|$)" \
    || matches "${B}(eval|exec|source)${E}" \
    || matches "-exec(dir)?[[:space:]]+${SHELLS}${E}"; then
    echo "re-enters a shell with code this hook cannot inspect"
  elif matches "${B}(sudo|doas|launchctl|crontab|chmod|chown|chflags|osascript)${E}" \
    || matches "${B}security[[:space:]]+(find|dump|export|unlock|add)-" \
    || matches "${B}defaults[[:space:]]+write${E}"; then
    echo "uses a privilege, persistence or credential tool"
  elif matches "${B}(npm|pnpm|yarn|uv|twine|cargo|gem)[[:space:]]+publish${E}" \
    || matches "${B}git[[:space:]]+remote[[:space:]]+(add|set-url)${E}"; then
    echo "publishes or redirects where code is pushed"
  elif matches '(~|\$HOME|\$\{HOME\}|/Users/[^/[:space:]]+)/(\.ssh|\.aws|\.gnupg|\.netrc|\.config/gh|\.config/fish|\.zshrc|\.zprofile|\.bashrc|\.bash_profile|\.profile|Library/LaunchAgents|\.claude\.json|\.claude/(settings[^/[:space:]]*\.json|hooks|state|CLAUDE\.md|skills|agents|commands))'; then
    echo "touches credentials, shell startup files or Claude Code configuration"
  fi
}

case "$tool" in
  WebFetch)
    log_taint "WebFetch" "$(jq -r '.tool_input.url // empty' <<<"$payload" | flat)"
    ;;
  mcp__*)
    log_taint "${tool##*__}" "$(jq -r '.tool_input.url // (.tool_input | tostring)' <<<"$payload" | flat)"
    ;;
  Bash)
    cmd=$(jq -r '.tool_input.command // empty' <<<"$payload")
    was_tainted=""
    [ -f "$marker" ] && was_tainted=1
    fetches && log_taint "Bash" "$(flat <<<"$cmd")"
    if [ -n "$was_tainted" ]; then
      source_desc=$(head -1 "$marker" | cut -f2)
      if inline_code; then
        decision=deny
        reason="Network taint: web content entered this session (via ${source_desc:-a download}), so inline interpreter code (python -c, heredocs into an interpreter, node -e, perl -e, piping into an interpreter) is blocked until the user reviews the downloads and clears it with /untaint. Edit files with sed, Edit or Write; query JSON with jq; run code through the project's runner (uv run pytest, npm test). Don't move the same code into a script file to get around this: if ad-hoc code is really needed, ask the user. See \"Network taint\" in ~/.claude/CLAUDE.md."
      else
        why=$(risky)
        if [ -n "$why" ]; then
          decision=ask
          reason="Network taint (${source_desc:-a download}): this command ${why}. Approve it only if you expected it. /taint lists this session's downloads."
        fi
      fi
    fi
    ;;
  *)
    exit 0
    ;;
esac

[ -z "$newly_tainted$decision" ] && exit 0

notice=""
if [ -n "$newly_tainted" ]; then
  notice="Session is now network-tainted (by ${newly_tainted}). Until the user reviews the downloads and submits /untaint, including in subagents: inline interpreter code is denied, and network clients, shell re-entry, privilege tools and sensitive paths need the user's approval. /taint lists the downloads. See \"Network taint\" in ~/.claude/CLAUDE.md."
fi

jq -n --arg notice "$notice" --arg decision "$decision" --arg reason "$reason" '
  ({hookEventName: "PreToolUse"}
    + (if $decision != "" then {permissionDecision: $decision, permissionDecisionReason: $reason} else {} end)
    + (if $notice != "" then {additionalContext: $notice} else {} end)) as $out
  | {hookSpecificOutput: $out}
  + (if $notice != "" then {systemMessage: ("⚠ " + $notice)} else {} end)'

exit 0
