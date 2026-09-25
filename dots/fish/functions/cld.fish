function cld --wraps='claude --dangerously-skip-permissions' --description 'alias cld=claude --dangerously-skip-permissions'
    # Ensure lxqt-openssh-askpass is installed so sudo -A from Claude can prompt
    # via a GUI dialog. First-time install will ask for sudo in the terminal;
    # subsequent runs are no-ops.
    if not test -x /usr/bin/lxqt-openssh-askpass
        echo "cld: lxqt-openssh-askpass missing — installing once"
        sudo pacman -S --needed --noconfirm lxqt-openssh-askpass
        or return 1
    end
    # Under atrium, its own prompt: over every window, never buried.
    if test "$XDG_CURRENT_DESKTOP" = atrium; and test -x /usr/bin/atrium-askpass
        set -x SUDO_ASKPASS /usr/bin/atrium-askpass
    else
        set -x SUDO_ASKPASS /usr/bin/lxqt-openssh-askpass
    end
    claude --dangerously-skip-permissions $argv
end
