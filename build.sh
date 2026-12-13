#!/usr/bin/env bash
# Builds the template (.rpx) and cafeglsl.rpl, and leaves them in the output folder with their template.json.
# Usage: VERSION=2026.12.15 ./build.sh <cafe-godot folder> <cafeglsl folder> <output folder>
# Needs Linux with devkitPro (wut), Clang with LLVMgold.so, SCons and Python 3. It modifies the cafe-godot folder.
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
CAFE=$(cd "${1:?missing the cafe-godot folder}" && pwd)
CAFEGLSL=$(cd "${2:?missing the cafeglsl folder}" && pwd)
mkdir -p "${3:?missing the output folder}"
OUT=$(cd "$3" && pwd)
: "${VERSION:?missing VERSION, for example 2026.12.15}"

export DEVKITPRO=${DEVKITPRO:-/opt/devkitpro}
export DEVKITPPC=$DEVKITPRO/devkitPPC
export PATH=$DEVKITPRO/tools/bin:$DEVKITPPC/bin:$PATH

cd "$CAFE"

# wut 1.9.2 renamed a few things. The patch is skipped once Cafe Godot supports it by itself.
patch=$HERE/patches/wut-1.9.2.patch
if ! grep -q 'VPADAccStatus accelerometer;' "$DEVKITPRO/wut/include/vpad/input.h"; then
	echo "wut is older than 1.9.2: patch not needed"
elif git apply --check "$patch" 2>/dev/null; then
	git apply "$patch"
	echo "wut 1.9.2 patch applied"
elif git apply --check --reverse "$patch" 2>/dev/null; then
	echo "wut 1.9.2 patch was already applied"
else
	echo "WARNING: the wut 1.9.2 patch no longer applies; building without it"
fi

scons platform=wiiu profile=platform/wiiu/profiles/cafe.py wiiu_lto=full wiiu_udp_log=no optimize=size_extra -j"${JOBS:-$(nproc)}"
sh platform/wiiu/cafeglsl_rpl/build.sh "$CAFEGLSL"

cp bin/godot.wiiu.template_debug.ppc32.rpx platform/wiiu/cafeglsl_rpl/build/cafeglsl.rpl "$OUT/"

{
	printf 'Cafe Godot: https://github.com/Maximized9182/cafe-godot\n\n'
	cat LICENSE.txt
	printf '\n\n----- Godot components -----\n\n'
	cat COPYRIGHT.txt
	printf '\n\n----- cafeglsl.rpl: CafeGLSL, https://github.com/Exzap/CafeGLSL -----\n\n'
	cat "$CAFEGLSL/LICENSE"
} > "$OUT/LICENSES.txt"

python3 "$HERE/template.py" create "$OUT" "$VERSION" "$(git rev-parse HEAD)" "$CAFE/version.py"
python3 "$HERE/template.py" check "$OUT"
