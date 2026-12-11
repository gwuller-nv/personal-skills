#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 [--target DIRECTORY] TREE [TREE ...]"
    echo "Link selected skill trees into ~/.agents/skills (or DIRECTORY)."
}

die() {
    echo "Error: $*" >&2
    exit 1
}

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
target="$HOME/.agents/skills"
trees=()

while (( $# )); do
    case "$1" in
        --target)
            (( $# >= 2 )) && [[ -n "$2" ]] || die "--target needs a directory"
            target=$2
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        -*) die "Unknown option: $1" ;;
        *) trees+=("$1"); shift ;;
    esac
done

(( ${#trees[@]} )) || { usage >&2; exit 1; }
[[ ! -e "$target" && ! -L "$target" || -d "$target" ]] ||
    die "Target is not a directory: $target"

sources=()
names=()
shopt -s nullglob
for tree in "${trees[@]}"; do
    [[ "$tree" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || die "Invalid tree name: $tree"
    [[ -d "$root/skills/$tree" ]] || die "Unknown tree: $tree"
    found=false
    for source in "$root/skills/$tree"/*; do
        [[ -d "$source" && -f "$source/SKILL.md" ]] || continue
        found=true
        name=${source##*/}
        [[ "$name" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ && ${#name} -le 64 ]] ||
            die "Invalid skill directory name: $name"
        # Bash 3.2 needs this empty-array guard with nounset enabled.
        for previous in ${names[@]+"${names[@]}"}; do
            [[ "$previous" != "$name" ]] || die "Duplicate skill name: $name"
        done
        destination="$target/$name"
        if [[ -e "$destination" || -L "$destination" ]]; then
            [[ -L "$destination" && "$(readlink "$destination")" == "$source" ]] ||
                die "Destination already exists: $destination"
        fi
        sources+=("$source")
        names+=("$name")
    done
    "$found" || die "Tree contains no skills: $tree"
done

mkdir -p -- "$target"
for source in "${sources[@]}"; do
    destination="$target/${source##*/}"
    if [[ -L "$destination" && "$(readlink "$destination")" == "$source" ]]; then
        echo "Already installed: ${source##*/}"
    else
        ln -s -- "$source" "$destination"
        echo "Installed: ${source##*/}"
    fi
done
