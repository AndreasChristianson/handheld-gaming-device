#!/usr/bin/env bash
# Render a .scad with its provenance tag filled in (see scad/lib/provenance.scad).
#
#   scad/render.sh path/to/part.scad [out.stl] [extra openscad args...]
#
# The tag gets the file's repo-relative path and HEAD's short SHA. Commit
# first: a file with uncommitted changes gets a "+" on its SHA.
#
# A part that uses with_provenance() renders as the body (out.stl) plus one
# STL per inlay layer (out.tag.stl, out.<layer>.stl), so each can print in
# its own filament: load them all in Orca at once and accept "load as a
# single object with multiple parts".
set -euo pipefail

src=$1
shift
out=${1:-${src%.scad}.stl}
[ $# -gt 0 ] && shift
out="$(cd "$(dirname "$out")" && pwd)/$(basename "$out")"

openscad=${OPENSCAD:-$(command -v openscad || echo /usr/local/bin/openscad)}
cd "$(dirname "$src")"
src=$(basename "$src")
top=$(git rev-parse --show-toplevel)
path=$(git ls-files --full-name --error-unmatch "$src" 2>/dev/null \
    || echo "$(git rev-parse --show-prefix)$src")
sha=$(git rev-parse --short HEAD)
if ! git diff --quiet HEAD -- "$src" "$top/scad/lib" 2>/dev/null \
    || [ -z "$(git ls-files "$src")" ]; then
    sha="$sha+"
fi

echo "tag: $path @ $sha"
tag=(-D "scad_path=\"$path\"" -D "git_sha=\"$sha\"")
if grep -q "with_provenance" "$src"; then
    # the body pass echoes the part's layer names; a part of the file may
    # carry none (e.g. a lid when the base has the tag). Stale layers go.
    rm -f "${out%.stl}".*.stl
    log=$("$openscad" -o "$out" "${tag[@]}" -D 'prov_part="body"' "$@" "$src" 2>&1) || { echo "$log" >&2; exit 1; }
    echo "$log"
    layers=$(sed -n 's/^ECHO: "prov_layers=\(.*\)"$/\1/p' <<<"$log" | head -1)
    if [ -z "$layers" ]; then
        echo "no tag in this part"
    else
        IFS=, read -ra names <<<"$layers"
        for n in "${names[@]}"; do
            "$openscad" -o "${out%.stl}.$n.stl" "${tag[@]}" -D "prov_part=\"$n\"" "$@" "$src"
        done
    fi
else
    "$openscad" -o "$out" "${tag[@]}" "$@" "$src"
fi
