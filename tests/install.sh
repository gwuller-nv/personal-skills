#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
scratch=$(mktemp -d "${TMPDIR:-/tmp}/personal-skills-test.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
fixture="$scratch/source with spaces"
mkdir -p "$fixture/scripts" "$fixture/skills/first/alpha" \
    "$fixture/skills/second/beta" "$fixture/skills/duplicate/alpha" \
    "$fixture/skills/empty"
cp "$root/scripts/install.sh" "$fixture/scripts/install.sh"
for skill in first/alpha second/beta duplicate/alpha; do
    printf '%s\n' '---' "name: ${skill##*/}" 'description: Test fixture.' '---' \
        > "$fixture/skills/$skill/SKILL.md"
done
installer="$fixture/scripts/install.sh"

fail() { echo "FAIL: $*" >&2; exit 1; }
reject() {
    if bash "$installer" "$@" > "$scratch/rejected.log" 2>&1; then
        fail "Unexpected success: $*"
    fi
    [[ -s "$scratch/rejected.log" ]] || fail "Missing error message: $*"
}

# Install from outside the checkout, with spaces in both paths.
cd "$scratch"
target="$scratch/custom target"
bash "$installer" --target "$target" first second
for skill in first/alpha second/beta; do
    [[ "$(readlink "$target/${skill##*/}")" == "$fixture/skills/$skill" ]] ||
        fail "Wrong link: $skill"
    [[ -f "$target/${skill##*/}/SKILL.md" ]] || fail "Unreadable skill: $skill"
done
printf 'keep\n' > "$target/unrelated"
bash "$installer" --target "$target" first second
[[ "$(cat "$target/unrelated")" == keep ]] || fail 'Unrelated file changed'

# Selection failures must not create a target or install an earlier valid tree.
for invalid in missing ../first /first empty; do
    reject --target "$scratch/invalid" first "$invalid"
    [[ ! -e "$scratch/invalid" ]] || fail "Partial install for: $invalid"
done
reject --target "$scratch/invalid" first duplicate
reject --target "$scratch/invalid" first first
[[ ! -e "$scratch/invalid" ]] || fail 'Duplicate names partially installed'
reject
reject --target
reject --target '' first
reject --unknown first
reject --target "$target"

# Each kind of existing destination is preserved; alpha must not be installed
# before discovering beta's conflict in the second tree.
for kind in file directory symlink broken; do
    collision="$scratch/collision-$kind"
    mkdir -p "$collision"
    case "$kind" in
        file) printf 'keep\n' > "$collision/beta" ;;
        directory) mkdir "$collision/beta"; printf 'keep\n' > "$collision/beta/keep" ;;
        symlink) ln -s "$fixture/skills/first/alpha" "$collision/beta" ;;
        broken) ln -s "$scratch/missing" "$collision/beta" ;;
    esac
    reject --target "$collision" first second
    [[ ! -e "$collision/alpha" && ! -L "$collision/alpha" ]] ||
        fail "Partial install on $kind collision"
    case "$kind" in
        file) [[ "$(cat "$collision/beta")" == keep ]] || fail 'File replaced' ;;
        directory) [[ "$(cat "$collision/beta/keep")" == keep ]] || fail 'Directory changed' ;;
        symlink) [[ "$(readlink "$collision/beta")" == "$fixture/skills/first/alpha" ]] || fail 'Link replaced' ;;
        broken) [[ "$(readlink "$collision/beta")" == "$scratch/missing" ]] || fail 'Broken link replaced' ;;
    esac
done

printf 'keep\n' > "$scratch/not-a-directory"
reject --target "$scratch/not-a-directory" first
[[ "$(cat "$scratch/not-a-directory")" == keep ]] || fail 'Target file replaced'
bash "$installer" --help > /dev/null
echo 'Installer tests passed.'
