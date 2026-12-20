#!/usr/bin/env bash
# Render every print part of handheld.scad into scad/case/stl/, with provenance tags.
# Commit first: the tags carry the git SHA (a "+" marks uncommitted changes).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p stl
parts=(base_top base_bottom lid_inner lid_outer sled_tray sled_cover plunger)
for p in "${parts[@]}"; do
    ../render.sh handheld.scad "stl/$p.stl" -D "part=\"$p\"" --backend=Manifold &
done
wait
ls -l stl
