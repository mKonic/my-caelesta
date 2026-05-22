#!/usr/bin/env fish
# Re-apply local patches to system files after `pacman -Syu` clobbers them.
#
# Currently just one: the Lua-syntax dispatcher translator inside
# caelestia-cli's hypr.py. Without it the CLI's `dispatch()` / `batch()`
# helpers send legacy hyprctl strings to a 0.55+ Hyprland that evaluates
# them as Lua and rejects them.
#
# Idempotent: skips if the system file already matches our patched copy.
# Always runs sudo via the askpass agent (-A) so this works headlessly.

set -l script_dir (path dirname (path resolve (status filename)))
set -l patched   $script_dir/caelestia-hypr-py-patched.py

if not test -f $patched
    echo "error: $patched not found" >&2
    exit 1
end

# Resolve whichever python the system caelestia-cli landed in.
# glob expansion errors out in fish if there's no match; -e returns the
# expanded result OR exits with the empty list if no match.
set -l targets /usr/lib/python*/site-packages/caelestia/utils/hypr.py
if test (count $targets) -eq 0
    echo "error: no caelestia/utils/hypr.py found under /usr/lib/python*/site-packages/" >&2
    echo "       (is caelestia-cli installed?)" >&2
    exit 1
end

set -l applied 0
for target in $targets
    if cmp -s $patched $target
        echo ":: $target already patched"
    else
        echo ":: patching $target"
        sudo -A install -m 644 $patched $target
        or exit 1
        set applied 1
    end
end

if test $applied -eq 1
    echo ":: done — restart any running caelestia-cli processes"
end
