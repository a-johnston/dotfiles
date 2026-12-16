---
description: Show this session's network-taint status and download log (handled by the net-taint hook)
disable-model-invocation: true
---
The net-taint UserPromptSubmit hook should have intercepted /taint before it reached you, so it isn't installed or didn't fire. Tell the user that in one line, and suggest typing `taint` as a plain prompt instead. Don't touch the taint markers yourself.
