#!/bin/sh
# Renders the filter on a real photo into tests/output/photo: a CC0 night
# photo of Unter den Linden in Berlin (tests/images/fetch.py downloads
# it) with the simple depth map of tests/photo-depth.py (a radial
# gradient around the vanishing point), focus near and far and the bokeh
# shapes. Uses the operation from build/ and the gegl command line (or
# tests/gegl-cli.py), isolated from your folders like tests/run.sh.
# For the pictures on the project page.
#
#   tests/photo.sh
#
# Copyright 2026 David
# SPDX-License-Identifier: GPL-3.0-or-later
set -e
here=$(cd "$(dirname "$0")" && pwd)
top=$(dirname "$here")
out=$here/output/photo
mkdir -p "$out"
src=$top
GIMP_RUN_HOME=${GIMP_RUN_HOME:-$here/output/gimp-home}
export GIMP_RUN_HOME
# shellcheck source=SCRIPTDIR/isolate.sh
. "$here/isolate.sh"

photo=$here/images/unter-den-linden-night.jpg
[ -f "$photo" ] || { echo "FAIL  no $photo: run tests/images/fetch.py"; exit 1; }
python3 "$here/photo-depth.py" "$photo" "$out"

mod=$here/output/modules-photo
rm -rf "$mod"
mkdir -p "$mod"
cp "$top/build/depth-blur.so" "$mod/"
gegl_ops=$(pkg-config --variable=pluginsdir gegl-0.4)

render () {
  name=$1; shift
  if command -v gegl >/dev/null 2>&1; then
    gimp_run --env=GEGL_PATH="$mod:$gegl_ops" -- gegl \
      "$out/photo.png" -o "$out/$name.png" -- \
      depth:blur "$@" aux=[ load path="$out/depth.png" "]"
  else
    gimp_run --env=GEGL_PATH="$mod:$gegl_ops" -- python3 "$here/gegl-cli.py" \
      "$out/photo.png" "$out/$name.png" \
      depth:blur "$@" aux=[ load path="$out/depth.png" "]"
  fi
  echo "$out/$name.png"
}

snapshot_take "$here/output/snapshot-photo-before.txt"
render focus-near  focus=0.8 radius=20
render focus-far   focus=0.1 radius=20
render highlights  focus=0.8 radius=20 highlight-factor=0.6
render hexagon     focus=0.8 radius=20 highlight-factor=0.6 shape=polygon blades=6 rotation=15
render ring        focus=0.8 radius=20 highlight-factor=0.6 shape=ring
snapshot_check "$here/output/snapshot-photo-before.txt" ""
