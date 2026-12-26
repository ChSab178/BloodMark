#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
scripts/offline.sh bench
python3 benchmarks/measure.py "$@"
