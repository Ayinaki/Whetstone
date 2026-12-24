#!/usr/bin/env bash
# Builds Whetstone and runs tests/whetstone_host_test.calx through Calcite's PluginHost in a
# scratch copy of the loader sources.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CALCITE_SRC="${CALCITE_SRC:-$REPO/../calcite}"
CALX="${CALX:-calx}"
if ! command -v "$CALX" >/dev/null 2>&1 && [ ! -x "$CALX" ]; then
    echo "run_host_test.sh: set CALX to a calx binary that supports --plugin" >&2
    exit 2
fi
CALX_BIN="$(command -v "$CALX" 2>/dev/null || printf '%s' "$CALX")"
CALX_HOME="$(cd "$(dirname "$CALX_BIN")/.." && pwd)"
# The Calcite checkout at the minimum supported commit does not build with a newer nightly
# (borrow rules in storage/chunk.calx and server/chunk_jobs.calx changed), so the host test
# prefers the calx kept in .update/old when it exists, and falls back to CALX.
if [ -z "${CALX_HOST:-}" ]; then
    CALX_HOST="$CALX_BIN"
    for candidate in "$CALX_HOME/.update/old/bin/calx.exe" "$CALX_HOME/.update/old/bin/calx"; do
        if [ -x "$candidate" ]; then
            CALX_HOST="$candidate"
            break
        fi
    done
fi
if [ -z "${CALX_CC:-}" ]; then
    for candidate in "$CALX_HOME/toolchain/bin/clang.exe" "$CALX_HOME/toolchain/bin/clang"; do
        if [ -x "$candidate" ]; then
            export CALX_CC="$candidate"
            break
        fi
    done
fi
if [ -z "${WHETSTONE_TEST_SCRATCH:-}" ]; then
    SCRATCH_ROOT="$(mktemp -d)"
    OWN_SCRATCH=1
else
    SCRATCH_ROOT="$WHETSTONE_TEST_SCRATCH"
    OWN_SCRATCH=0
fi
WORK="$SCRATCH_ROOT/host-test"
KEEP="${KEEP_WORK:-0}"

if [ ! -f "$CALCITE_SRC/src/plugin/loader.calx" ]; then
    echo "run_host_test.sh: set CALCITE_SRC to a Calcite checkout (default ../calcite)" >&2
    exit 2
fi

rm -rf "$WORK"
mkdir -p "$WORK/plugins/whetstone" "$WORK/plugins2/whetstone" "$WORK/cache" "$WORK/reports" \
    "$WORK/cache2" "$WORK/reports2" "$WORK/universe" "$WORK/universe2"
cp -R "$CALCITE_SRC/src" "$WORK/src"
mkdir -p "$WORK/plugins/sdk"
cp -R "$REPO/sdk/." "$WORK/plugins/sdk/"
printf '[package]\nname = "hosttest"\nversion = "0.1.0"\n\n[c]\nsources = ["src/plugin/native_deadline.c"]\n' > "$WORK/calx.toml"

(cd "$REPO" && "$CALX_BIN" build --plugin src/whetstone/main.calx -o "$WORK/plugins/whetstone.dll")
cp "$REPO/plugin.toml" "$WORK/plugins/whetstone.toml"
cp "$WORK/plugins/whetstone.dll" "$WORK/plugins2/whetstone.dll"
cp "$REPO/plugin.toml" "$WORK/plugins2/whetstone.toml"
printf 'tooltip_style = "compact"\ncount_blocks_mined = false\ncount_mob_kills = true\n' > "$WORK/plugins2/whetstone/config.toml"
mkdir -p "$WORK/src/test"
cp "$REPO/tests/whetstone_host_test.calx" "$WORK/src/test/whetstone_host_test.calx"

cleanup() {
    if [ "$KEEP" = "1" ]; then
        echo "work kept at $WORK"
        return
    fi
    rm -rf "$WORK"
    if [ "$OWN_SCRATCH" = "1" ]; then
        rm -rf "$SCRATCH_ROOT"
    fi
}
trap cleanup EXIT

cd "$WORK"
echo "host runner: $("$CALX_HOST" --version)"
"$CALX_HOST" src/test/whetstone_host_test.calx
