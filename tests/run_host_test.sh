#!/usr/bin/env bash
# Builds Whetstone and runs tests/whetstone_host_test.calx through Calcite's PluginHost in a
# scratch copy of the loader sources, as docs/plugins/testing.md describes.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CALCITE_SRC="${CALCITE_SRC:-D:/Devs/calcite}"
CALX="${CALX:-D:/Devs/.scratch/calcite/calx-install/calx/bin/calx.exe}"
CALX_HOME="$(cd "$(dirname "$CALX")/.." && pwd)"
# The Calcite checkout at the minimum supported commit does not build with a newer nightly
# (borrow rules in storage/chunk.calx and server/chunk_jobs.calx changed), so the host test
# prefers the calx kept in .update/old when it exists, and falls back to CALX.
if [ -z "${CALX_HOST:-}" ]; then
    if [ -x "$CALX_HOME/.update/old/bin/calx.exe" ]; then
        CALX_HOST="$CALX_HOME/.update/old/bin/calx.exe"
    else
        CALX_HOST="$CALX"
    fi
fi
if [ -z "${CALX_CC:-}" ] && [ -x "$CALX_HOME/toolchain/bin/clang.exe" ]; then
    export CALX_CC="$CALX_HOME/toolchain/bin/clang.exe"
fi
SCRATCH_ROOT="${WHETSTONE_TEST_SCRATCH:-D:/Devs/.scratch/calcite/plugin-whetstone}"
WORK="$SCRATCH_ROOT/host-test"
KEEP="${KEEP_WORK:-0}"

rm -rf "$WORK"
mkdir -p "$WORK/plugins/whetstone" "$WORK/plugins2/whetstone" "$WORK/cache" "$WORK/reports" \
    "$WORK/cache2" "$WORK/reports2" "$WORK/universe" "$WORK/universe2"
cp -R "$CALCITE_SRC/src" "$WORK/src"
mkdir -p "$WORK/plugins/sdk"
cp -R "$CALCITE_SRC/plugins/sdk/." "$WORK/plugins/sdk/"
printf '[package]\nname = "hosttest"\nversion = "0.1.0"\n\n[c]\nsources = ["src/plugin/native_deadline.c"]\n' > "$WORK/calx.toml"

(cd "$REPO" && "$CALX" build --plugin src/whetstone/main.calx -o "$WORK/plugins/whetstone.dll")
cp "$REPO/plugin.toml" "$WORK/plugins/whetstone.toml"
cp "$WORK/plugins/whetstone.dll" "$WORK/plugins2/whetstone.dll"
cp "$REPO/plugin.toml" "$WORK/plugins2/whetstone.toml"
printf 'tooltip_style = "compact"\ncount_blocks = false\nrank_thresholds = [1, 5, 10, 20, 40]\n' > "$WORK/plugins2/whetstone/config.toml"
mkdir -p "$WORK/src/test"
cp "$REPO/tests/whetstone_host_test.calx" "$WORK/src/test/whetstone_host_test.calx"

cleanup() {
    if [ "$KEEP" = "1" ]; then
        echo "work kept at $WORK"
    else
        rm -rf "$WORK"
    fi
}
trap cleanup EXIT

cd "$WORK"
echo "host runner: $("$CALX_HOST" --version)"
"$CALX_HOST" src/test/whetstone_host_test.calx
