#!/usr/bin/env fish
# Bump VERSION + cli/pyproject.toml in lockstep, commit, tag, and (optionally)
# push. Without --push this leaves you with a local commit + tag to review;
# with --push it does `git push && git push --tags` for the convenience case.
#
# Usage:
#   ./scripts/release.fish 0.2.0
#   ./scripts/release.fish 0.2.0 --push

argparse -n 'release.fish' -X 1 \
    'h/help' \
    'push' \
    -- $argv
or exit 1

if set -q _flag_h
    echo 'usage: ./scripts/release.fish [-h] [--push] X.Y.Z'
    exit
end

set -l new $argv[1]
if test -z "$new"
    echo "error: version arg required (e.g. 0.2.0)" >&2
    exit 1
end
if not string match -rq '^[0-9]+\.[0-9]+\.[0-9]+$' -- $new
    echo "error: '$new' does not look like a semver X.Y.Z" >&2
    exit 1
end

set -l repo (path dirname (path resolve (status filename)))/..
set -l repo (path normalize $repo)
cd $repo; or exit 1

# Refuse to release with uncommitted changes — releases must be reproducible
# from the tag alone.
set -l dirty (git status --porcelain)
if test -n "$dirty"
    echo "error: working tree is dirty. Commit or stash first." >&2
    git status --short
    exit 1
end

set -l cur (cat VERSION | string trim)
echo ":: bumping VERSION  $cur -> $new"
echo $new > VERSION

echo ":: syncing cli/pyproject.toml"
sed -i -E "s/^version = \".*\"/version = \"$new\"/" cli/pyproject.toml

# Sanity check: confirm the two now agree.
set -l proj (awk -F'"' '/^version = / { print $2; exit }' cli/pyproject.toml)
if test "$proj" != "$new"
    echo "error: post-sed pyproject.toml shows version='$proj', expected '$new'" >&2
    exit 1
end

echo ":: committing"
git add VERSION cli/pyproject.toml
git commit -m "release: v$new"
or exit 1

echo ":: tagging v$new"
git tag -a "v$new" -m "v$new"
or exit 1

if set -q _flag_push
    echo ":: pushing"
    git push; or exit 1
    git push --tags; or exit 1
    echo "Done. CI will publish the GitHub release when the v$new tag arrives."
else
    echo
    set_color green
    echo "Local commit + tag created. Push with:"
    set_color normal
    echo "    git push && git push origin v$new"
end
