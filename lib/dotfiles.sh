#!/usr/bin/env bash

repo="$HOME/dev/dotfiles"
profile=""
dry_run=false

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

parse_args() {
    while (( $# > 0 )); do
        case "$1" in
            --profile)
                [[ $# -ge 2 ]] || die "Missing profile name"
                profile="$2"
                shift 2
                ;;
            --dry-run)
                dry_run=true
                shift
                ;;
            --help|-h)
                echo "Usage: $(basename "$0") [--profile NAME] [--dry-run]"
                exit 0
                ;;
            *)
                die "Unknown argument: $1"
                ;;
        esac
    done

    local detected
    detected="$(bash "$repo/bin/dotprofile" --name)" ||
        die "Profile detection failed"

    if [[ -z "$profile" ]]; then
        profile="$detected"
    fi

    case "$profile" in
        garuda|cachyos|asahi) ;;
        *) die "Unsupported profile: $profile" ;;
    esac

    [[ "$profile" == "$detected" ]] ||
        die "Selected profile does not match detected system"

    [[ -f "$repo/manifests/common.links" ]] ||
        die "Common manifest not found"

    [[ -f "$repo/manifests/$profile.links" ]] ||
        die "Profile manifest not found: $profile"
}

valid_path() {
    local path="$1"

    [[ -n "$path" &&
       "$path" != /* &&
       "/$path/" != *"/../"* &&
       "/$path/" != *"/./"* &&
       "$path" != *"//"* &&
       "$path" != *"|"* ]]
}

load_manifest() {
    sources=()
    targets=()

    local manifest line source target
    local -A seen=()

    for manifest in \
        "$repo/manifests/common.links" \
        "$repo/manifests/$profile.links"; do

        while IFS= read -r line || [[ -n "$line" ]]; do

            [[ -z "$line" || "$line" == \#* ]] && continue
            [[ "$line" == *"|"* ]] ||
                die "Invalid manifest entry: $line"

            source="${line%%|*}"
            target="${line#*|}"

            valid_path "$source" ||
                die "Invalid source: $source"

            valid_path "$target" ||
                die "Invalid target: $target"

            [[ "$target" == .config/* ||
               "$target" == .local/bin/* ]] ||
                die "Unsupported target: $target"

            [[ -f "$repo/$source" ]] ||
                die "Missing source: $source"

            [[ -z "${seen[$target]+x}" ]] ||
                die "Duplicate target: $target"

            seen["$target"]=1

            sources+=("$source")
            targets+=("$target")

        done < "$manifest"
    done
}

is_linked() {
    local source="$repo/$1"
    local target="$HOME/$2"

    [[ -f "$source" &&
       -L "$target" &&
       -e "$target" &&
       "$(readlink -f "$target")" == "$(readlink -f "$source")" ]]
}
validate_target_parents() {
    local relative="$1"
    local parent
    local current="$HOME"
    local part
    local -a parts

    parent="$(dirname -- "$relative")"

    IFS='/' read -r -a parts <<< "$parent"

    for part in "${parts[@]}"; do
        current="$current/$part"

        if [[ -L "$current" ]]; then
            die "Unsafe parent symbolic link: $current"
        fi

        if [[ -e "$current" && ! -d "$current" ]]; then
            die "Parent is not a directory: $current"
        fi
    done
}
