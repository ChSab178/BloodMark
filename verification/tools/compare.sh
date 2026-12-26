#!/usr/bin/env bash
# Measure two unmodified captures against their corresponding reference crops.
set -euo pipefail
cd "$(dirname "$0")/../.."
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
reference=design/references/desing.png
[[ $(magick identify -format '%wx%h' "$reference") == 1122x1402 ]]
for mode in dark light; do
    y=0
    if [[ $mode == light ]]; then y=701; fi
    shot="verification/screenshots/$mode-split.png"
    [[ $(magick identify -format '%wx%h' "$shot") == 1122x701 ]]
    magick "$reference" -crop "1122x701+0+$y" +repage "$scratch/target.png"
    for region in full sidebar header source preview status; do
        case "$region" in
            full) bounds=1122x701+0+0 ;;
            sidebar) bounds=252x701+0+0 ;;
            header) bounds=870x61+252+0 ;;
            source) bounds=429x587+252+61 ;;
            preview) bounds=441x587+681+61 ;;
            status) bounds=870x53+252+648 ;;
        esac
        magick "$scratch/target.png" -crop "$bounds" +repage "$scratch/a.png"
        magick "$shot" -crop "$bounds" +repage "$scratch/b.png"
        result=0
        score=$(magick compare -metric RMSE "$scratch/a.png" "$scratch/b.png" null: 2>&1) || result=$?
        [[ $result -lt 2 ]] || { echo "$score" >&2; exit "$result"; }
        echo "$mode $region $bounds RMSE $score"
    done
done
