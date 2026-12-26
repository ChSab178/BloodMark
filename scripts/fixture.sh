#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
bin=${1:-build/linux-x86_64/bloodmark}
sample=$(mktemp -d "${TMPDIR:-/tmp}/bloodmark-fixture.XXXXXXXX")
mkdir "$sample/home" "$sample/notes"
cp -R fixtures/. "$sample/notes"
echo "Disposable test home and notes under $sample"
HOME="$sample/home" "$bin" "$sample/notes" "$sample/notes/Essays/The quiet hours.md"
