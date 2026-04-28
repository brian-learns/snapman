#!/bin/bash

# snapman - Generate MANPATH from snap man pages
# Snap packages store man pages in versioned directories, but don't add them to MANPATH
#
# Usage:
#   ./snapman.sh                    # Print the generated MANPATH
#   source snapman.sh               # Set MANPATH in current shell
#   echo "source snapman.sh" >> ~/.bashrc  # Permanently add to shell

set -euo pipefail

SNAP_DIR="/snap"

# Find all man directories in /snap
find_man_dirs() {
    find "$SNAP_DIR" -type d \( -path "*/share/man" -o -path "*/usr/share/man" \) 2>/dev/null
}

# Get unique man paths, preferring 'current' symlink when available
get_best_paths() {
    local -A seen_packages
    local paths=""

    # First, collect paths from 'current' symlinks
    while IFS= read -r current_link; do
        [ -z "$current_link" ] && continue

        local pkg_name
        pkg_name=$(dirname "$current_link" | xargs basename 2>/dev/null)
        [ -z "$pkg_name" ] && continue

        local resolved
        resolved=$(readlink -f "$current_link" 2>/dev/null)
        [ -z "$resolved" ] && continue

        # Find man dir under resolved path
        local man_dir
        man_dir=$(find "$resolved" -maxdepth 3 -type d -name "man" \
            \( -path "*/share/man" -o -path "*/usr/share/man" \) 2>/dev/null | head -1)

        if [ -n "$man_dir" ]; then
            paths="$paths$man_dir"$'\n'
            seen_packages["$pkg_name"]=1
        fi
    done < <(find "$SNAP_DIR" -maxdepth 2 -type l -name "current" 2>/dev/null)

    # Add any remaining man dirs from packages without 'current' symlink
    while IFS= read -r man_dir; do
        [ -z "$man_dir" ] && continue

        local pkg_name
        pkg_name=$(echo "$man_dir" | grep -oP "^$SNAP_DIR/\K[^/]+")
        [ -z "$pkg_name" ] && continue

        if [ -z "${seen_packages[$pkg_name]+_}" ]; then
            paths="$paths$man_dir"$'\n'
        fi
    done < <(find_man_dirs)

    echo "$paths" | sort -u | grep -v '^$'
}

# Build MANPATH
build_manpath() {
    local paths
    paths=$(get_best_paths)

    if [ -z "$paths" ]; then
        echo "No snap man pages found in $SNAP_DIR" >&2
        return 1
    fi

    # Join paths with colon
    echo "$paths" | tr '\n' ':' | sed 's/:$//'
}

main() {
    local manpath
    manpath=$(build_manpath)

    if [ -n "$manpath" ]; then
        # If sourced, set MANPATH; if executed, print it
        if [[ "${BASH_SOURCE[0]}" != "${0}" ]]; then
            export MANPATH="$manpath${MANPATH:+:$MANPATH}"
            echo "MANPATH updated: $MANPATH"
        else
            echo "$manpath"
        fi
    fi
}

main "$@"
