# alias godot "~/Documents/Godot_v4.8-beta1_mono_linux_x86_64/Godot_v4.8-beta1_mono_linux.x86_64"

if status is-login
    if test -z "$WAYLAND_DISPLAY" -a -z "$DISPLAY" -a "$XDG_VTNR" = 1
        export XDG_SESSION_TYPE=wayland
	exec /usr/lib/plasma-dbus-run-session-if-needed /usr/bin/startplasma-wayland
    end
end
