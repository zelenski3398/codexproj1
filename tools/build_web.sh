#!/usr/bin/env bash
set -euo pipefail
project_dir=$(cd "$(dirname "$0")/.." && pwd)
godot_bin="${GODOT_BIN:-godot}"
preset="${WINGS_WEB_PRESET:-Web Lite}"
output_dir="$project_dir/builds/web"
if [[ "$preset" == Web ]]; then output_dir="$project_dir/builds/web-full"; fi
output_dir="${WINGS_WEB_OUTPUT_DIR:-$output_dir}"
mkdir -p "$output_dir"
"$godot_bin" --headless --path "$project_dir" --editor --import --quit
"$godot_bin" --headless --path "$project_dir" --export-release "$preset" "$output_dir/index.html"
if [[ "$preset" == Web ]]; then
    for intro in loading-intro.mp4 loading-intro.webm; do
        if [[ -s "$project_dir/web/$intro" ]]; then
            cp "$project_dir/web/$intro" "$output_dir/"
            sed -i "s/const loadingVideo = '';/const loadingVideo = '$intro';/" "$output_dir/index.html"
            break
        fi
    done
else
    rm -f "$output_dir/loading-intro.mp4" "$output_dir/loading-intro.webm"
fi
cp "$project_dir/web/duel-config.js" "$output_dir/"
cp "$project_dir/web/GODOT-LICENSE.txt" "$project_dir/web/GODOT-COPYRIGHT.txt" "$output_dir/"
cp "$project_dir/assets/fonts/DejaVu-LICENSE.txt" "$output_dir/DejaVu-LICENSE.txt"
cp "$project_dir/assets/malta/ATTRIBUTION.txt" "$output_dir/MALTA-ATTRIBUTION.txt"
cp "$project_dir/assets/audio/ATTRIBUTION.txt" "$output_dir/AUDIO-ATTRIBUTION.txt"
cp "$project_dir/assets/characters/ATTRIBUTION.txt" "$output_dir/PILOT-ATTRIBUTION.txt"
cp "$project_dir/assets/ground/british_aa/ATTRIBUTION.txt" "$output_dir/AA-ATTRIBUTION.txt"
cp "$project_dir/assets/vehicles/ATTRIBUTION.txt" "$output_dir/VEHICLE-ATTRIBUTION.txt"
cp "$project_dir/assets/malta/vegetation/ATTRIBUTION.txt" "$output_dir/TREE-ATTRIBUTION.txt"
touch "$output_dir/.nojekyll"
printf 'Browser build: %s\n' "$output_dir"
