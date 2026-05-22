#!/usr/bin/env fish
# Health check for the my-caelestia install. Walks the dot-symlinks, checks the
# VERSION/pyproject.toml sync, diffs the in-repo python patch against the
# system file, and reports anything broken. Exits non-zero if there are issues.
#
# Usage:  ./scripts/verify.fish

set -l repo (path dirname (path resolve (status filename)))/..
set -l repo (path normalize $repo)

set -q XDG_CONFIG_HOME && set -l config $XDG_CONFIG_HOME || set -l config $HOME/.config

set -g problems 0
function pass -a msg
    set_color green; echo -n "  OK  "; set_color normal; echo $msg
end
function fail -a msg
    set_color red;   echo -n " FAIL "; set_color normal; echo $msg
    set -g problems (math $problems + 1)
end
function warn -a msg
    set_color yellow; echo -n " WARN "; set_color normal; echo $msg
end
function section -a title
    echo
    set_color cyan; echo "== $title =="; set_color normal
end

section "VERSION sync"
set -l v_repo (cat $repo/VERSION 2>/dev/null | string trim)
set -l v_proj (awk -F'"' '/^version = / { print $2; exit }' $repo/cli/pyproject.toml 2>/dev/null)
if test -z "$v_repo"
    fail "$repo/VERSION missing or empty"
else if test -z "$v_proj"
    fail "$repo/cli/pyproject.toml has no version line"
else if test "$v_repo" = "$v_proj"
    pass "VERSION ($v_repo) matches cli/pyproject.toml"
else
    fail "VERSION=$v_repo but cli/pyproject.toml=$v_proj"
end

section "Dotfile symlinks under $config"
# Map of expected symlinks: target path → required source path inside the repo.
set -l expected \
    "$config/hypr"               "$repo/dots/hypr" \
    "$config/caelestia/shell.json"    "$repo/dots/caelestia/shell.json" \
    "$config/caelestia/hypr-user.lua" "$repo/dots/caelestia/hypr-user.lua" \
    "$config/starship.toml"      "$repo/dots/starship.toml" \
    "$config/foot"               "$repo/dots/foot" \
    "$config/fish"               "$repo/dots/fish" \
    "$config/fastfetch"          "$repo/dots/fastfetch" \
    "$config/uwsm"               "$repo/dots/uwsm" \
    "$config/btop"               "$repo/dots/btop" \
    "$config/spicetify"          "$repo/dots/spicetify" \
    "$config/quickshell/caelestia" "$repo/shell"

set -l n (math (count $expected) / 2)
for i in (seq 1 $n)
    set -l link $expected[(math "($i - 1) * 2 + 1")]
    set -l want $expected[(math "($i - 1) * 2 + 2")]
    if not test -L $link
        if test -e $link
            fail "$link exists but is not a symlink"
        else
            warn "$link missing (run dots/install.fish to create it)"
        end
        continue
    end
    set -l got (path resolve $link)
    set -l want_resolved (path resolve $want)
    if test "$got" = "$want_resolved"
        pass "$link → $want"
    else
        fail "$link → $got  (expected $want_resolved)"
    end
end

section "System patch: caelestia/utils/hypr.py"
set -l patched $repo/dots/hypr/scripts/caelestia-hypr-py-patched.py
if not test -f $patched
    warn "$patched not in repo — system-patch check skipped"
else
    set -l targets /usr/lib/python*/site-packages/caelestia/utils/hypr.py
    if test (count $targets) -eq 0
        warn "no caelestia/utils/hypr.py installed — caelestia-cli missing?"
    else
        for t in $targets
            if cmp -s $patched $t
                pass "$t is patched"
            else
                fail "$t differs from $patched — run dots/hypr/scripts/apply-system-patches.fish"
            end
        end
    end
end

section "Caelestia shell binary"
if command -q caelestia
    pass "`caelestia` CLI on PATH"
else
    fail "`caelestia` CLI not on PATH"
end
if test -d /etc/xdg/quickshell/caelestia
    pass "/etc/xdg/quickshell/caelestia present (caelestia-shell installed)"
else
    fail "caelestia-shell does not appear installed (no /etc/xdg/quickshell/caelestia)"
end

echo
if test $problems -eq 0
    set_color green; echo "All checks passed."; set_color normal
    exit 0
else
    set_color red; echo "$problems problem(s) found."; set_color normal
    exit 1
end
