#!/usr/bin/env fish

# Top-level installer for the my-caelestia mega-repo.
#
#   ├── dots/    Hyprland config (Lua) + fish + app configs + installer
#   ├── shell/   Quickshell QML overlay + C++ plugin source
#   └── install.fish (this script)
#
# What this does:
#   1. Adds caelestia-cli + caelestia-shell to IgnorePkg in /etc/pacman.conf so
#      a stray `yay -Syu` can't replace our forked packages with the AUR ones.
#   2. Downloads caelestia-cli and caelestia-shell .pkg.tar.zst files from the
#      latest GitHub release and installs them via pacman.
#   3. Runs ./dots/install.fish (which installs hyprland + all configs + every app:
#      spotify, discord, vscode-bin, obsidian, cursor-bin).
#   4. Points ~/.config/quickshell/caelestia at ./shell so Quickshell loads our
#      QML overlay on top of the installed C++ plugin.

argparse -n 'install.fish' -X 0 \
    'h/help' \
    'noconfirm' \
    'aur-helper=!contains -- "$_flag_value" yay paru' \
    'skip-packages' \
    'skip-pacman-ignore' \
    'skip-shell-symlink' \
    -- $argv
or exit

if set -q _flag_h
    echo 'usage: ./install.fish [-h] [--noconfirm] [--aur-helper=yay|paru] [--skip-packages]'
    echo '                      [--skip-pacman-ignore] [--skip-shell-symlink]'
    echo
    echo '  -h, --help               show this help message and exit'
    echo '  --noconfirm              do not confirm package installation'
    echo '  --aur-helper=[yay|paru]  the AUR helper to use (default: paru)'
    echo '  --skip-packages          skip downloading caelestia-cli/shell from the latest GitHub release'
    echo '  --skip-pacman-ignore     skip adding our packages to IgnorePkg in /etc/pacman.conf'
    echo '  --skip-shell-symlink     skip pointing ~/.config/quickshell/caelestia at ./shell'
    exit
end

set -q XDG_CONFIG_HOME && set -l config $XDG_CONFIG_HOME || set -l config $HOME/.config
set -l install_dir (path dirname (path resolve (status filename)))
cd $install_dir || exit 1

set_color magenta
echo ':: my-caelestia mega-installer'
set_color normal

# ─── 1. Pin our forked packages against AUR upgrades ──────────────────────────
# Our caelestia-cli / caelestia-shell are built from THIS repo and versioned off
# ./VERSION, which sits *below* the AUR's plain version numbers -- so `yay -Syu`
# sees a perpetual "upgrade" and would overwrite our patches (the Hyprland Lua
# dispatcher translator in cli/, and the C++ QML plugins our shell/ QML is
# written against). The PKGBUILDs carry epoch=1, which already outranks any
# non-epoch upstream release; IgnorePkg is a second, visible guard.
#
# This does NOT block our own `pacman -U` below -- per pacman.conf(5), IgnorePkg
# only suppresses upgrades during a --sysupgrade.
if not set -q _flag_skip_pacman_ignore
    set -l conf /etc/pacman.conf
    set -l ours caelestia-cli caelestia-shell

    set -l lines (cat $conf)
    set -l idx 0

    for i in (seq (count $lines))
        if string match -qr '^\s*IgnorePkg\s*=' -- $lines[$i]
            set idx $i
            break
        end
    end

    set -l missing
    if test $idx -gt 0
        # Existing active IgnorePkg line -- merge, don't stomp.
        set -l current (string split -n ' ' -- (string replace -r '^\s*IgnorePkg\s*=\s*' '' -- $lines[$idx]))
        for p in $ours
            contains -- $p $current
            or set -a missing $p
        end
        test (count $missing) -gt 0
        and set lines[$idx] "IgnorePkg   = $current $missing"
    else
        # No active line (the stock file ships it commented out) -- add one
        # directly under the [options] header.
        set missing $ours
        for i in (seq (count $lines))
            if string match -qr '^\s*\[options\]\s*$' -- $lines[$i]
                set idx $i
                break
            end
        end

        if test $idx -eq 0
            set_color yellow
            echo ":: no [options] section in $conf -- skipping IgnorePkg setup"
            echo "   (add manually:  IgnorePkg = $ours)"
            set_color normal
        else
            set lines $lines[1..$idx] "IgnorePkg   = $ours" $lines[(math $idx + 1)..-1]
        end
    end

    # idx is still 0 only if we bailed above (already warned).
    if test $idx -eq 0
        set missing
    else if test (count $missing) -eq 0
        echo ":: $conf already ignores $ours"
    end

    if test (count $missing) -gt 0
        echo ":: adding $missing to IgnorePkg in $conf"
        set -l tmp (mktemp)
        printf '%s\n' $lines > $tmp
        sudo -A cp -a $conf $conf.my-caelestia.bak
        and sudo -A install -m644 -o root -g root $tmp $conf
        or begin
            set_color red
            echo ":: failed to update $conf"
            set_color normal
            rm -f $tmp
            exit 1
        end
        rm -f $tmp
    end
end

# ─── 2. Install caelestia-cli and caelestia-shell from the latest GitHub release
if not set -q _flag_skip_packages
    set -l repo 'mKonic/my-caelestia'
    set -l api "https://api.github.com/repos/$repo/releases/latest"

    echo ":: fetching latest release metadata from $repo"

    # curl + jq must be present before we can read the release JSON.
    sudo -A pacman -S --needed --noconfirm curl jq
    or begin
        set_color red
        echo ':: failed to install curl + jq (needed to query the GitHub API)'
        set_color normal
        exit 1
    end

    set -l release_json (curl -fsSL $api 2> /dev/null)
    if test -z "$release_json"
        set_color red
        echo ":: failed to query $api"
        echo "   (no releases yet? re-run with --skip-packages and push a v* tag first)"
        set_color normal
        exit 1
    end

    # Use startswith/endswith/contains instead of regex to dodge fish's
    # single-quote backslash handling (which eats the \. escapes jq needs).
    # Excluding "-debug-" filters out caelestia-shell-debug-*.pkg.tar.zst.
    set -l asset_urls (echo $release_json \
        | jq -r '.assets[]
                  | select((.name | startswith("caelestia-cli-")) or (.name | startswith("caelestia-shell-")))
                  | select(.name | endswith(".pkg.tar.zst"))
                  | select(.name | contains("-debug-") | not)
                  | .browser_download_url')
    if test (count $asset_urls) -lt 2
        set_color red
        echo ':: latest release does not contain both caelestia-cli and caelestia-shell .pkg.tar.zst'
        echo '   assets found:'
        for u in $asset_urls
            echo "     - $u"
        end
        set_color normal
        exit 1
    end

    set -l tmpdir (mktemp -d)
    for url in $asset_urls
        echo ":: downloading "(string split / -- $url)[-1]
        curl -fLS --output-dir $tmpdir -O $url
        or exit 1
    end

    set -l helper paru
    set -q _flag_aur_helper && set helper $_flag_aur_helper

    # The local .pkg.tar.zst files declare AUR dependencies. `pacman -U` (and
    # `paru -U`, which just wraps it) can't satisfy AUR deps — only `paru -S`
    # / `yay -S` does AUR resolution. So:
    #   1) Pull AUR deps via the helper's -S (this builds them if needed).
    #   2) Then install our local pkgs via pacman -U with no further resolution
    #      needed.
    # --sudoflags=-A makes the helper's internal sudo use SUDO_ASKPASS (GUI)
    # instead of failing with "a terminal is required" in this non-tty context.
    echo ':: installing AUR dependencies of caelestia-cli + caelestia-shell'
    $helper --sudoflags=-A -S --needed --noconfirm \
        python-materialyoucolor app2unit libcava ttf-rubik-vf
    or exit 1

    echo ':: installing packages'
    sudo -A pacman -U --needed --noconfirm $tmpdir/*.pkg.tar.zst
    or exit 1

    rm -rf $tmpdir
end

# ─── 3. Run the dots installer ────────────────────────────────────────────────
set -l fwd
set -q _flag_noconfirm && set -a fwd --noconfirm
set -q _flag_aur_helper && set -a fwd --aur-helper=$_flag_aur_helper

./dots/install.fish $fwd
or exit 1

# ─── 4. Point Quickshell at our shell/ fork ───────────────────────────────────
if not set -q _flag_skip_shell_symlink
    echo ":: linking $config/quickshell/caelestia -> ./shell"
    mkdir -p $config/quickshell
    if test -e $config/quickshell/caelestia -o -L $config/quickshell/caelestia
        rm -rf $config/quickshell/caelestia
    end
    ln -s (realpath shell) $config/quickshell/caelestia
end

set_color green
echo ':: Done!'
set_color normal
echo 'You may want to:  caelestia shell -k && caelestia shell -d   to restart the shell.'
