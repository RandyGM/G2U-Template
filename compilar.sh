#!/usr/bin/env bash
# Compila la plantilla (.rpx) y cafeglsl.rpl, y los deja en la carpeta de salida con su plantilla.json.
# Uso: VERSION=2026.12.15 ./compilar.sh <carpeta de cafe-godot> <carpeta de cafeglsl> <salida>
# Hace falta Linux con devkitPro (wut), clang con LLVMgold.so, SCons y Python 3. Modifica la carpeta de cafe-godot.
set -euo pipefail

AQUI=$(cd "$(dirname "$0")" && pwd)
CAFE=$(cd "${1:?falta la carpeta de cafe-godot}" && pwd)
CAFEGLSL=$(cd "${2:?falta la carpeta de cafeglsl}" && pwd)
mkdir -p "${3:?falta la carpeta de salida}"
SALIDA=$(cd "$3" && pwd)
: "${VERSION:?falta VERSION, por ejemplo 2026.12.15}"

export DEVKITPRO=${DEVKITPRO:-/opt/devkitpro}
export DEVKITPPC=$DEVKITPRO/devkitPPC
export PATH=$DEVKITPRO/tools/bin:$DEVKITPPC/bin:$PATH

cd "$CAFE"

# wut 1.9.2 cambió un par de nombres. El parche sobra en cuanto Cafe Godot lo arregle por su cuenta.
parche=$AQUI/parches/wut-1.9.2.patch
if ! grep -q 'VPADAccStatus accelerometer;' "$DEVKITPRO/wut/include/vpad/input.h"; then
	echo "wut anterior a 1.9.2: el parche no hace falta"
elif git apply --check "$parche" 2>/dev/null; then
	git apply "$parche"
	echo "Parche de wut 1.9.2 aplicado"
elif git apply --check --reverse "$parche" 2>/dev/null; then
	echo "El parche de wut 1.9.2 ya estaba aplicado"
else
	echo "AVISO: el parche de wut 1.9.2 ya no encaja; se compila sin él"
fi

scons platform=wiiu profile=platform/wiiu/profiles/cafe.py wiiu_lto=full wiiu_udp_log=no optimize=size_extra -j"${HILOS:-$(nproc)}"
sh platform/wiiu/cafeglsl_rpl/build.sh "$CAFEGLSL"

cp bin/godot.wiiu.template_debug.ppc32.rpx platform/wiiu/cafeglsl_rpl/build/cafeglsl.rpl "$SALIDA/"

{
	printf 'Cafe Godot: https://github.com/Maximized9182/cafe-godot\n\n'
	cat LICENSE.txt
	printf '\n\n----- Componentes de Godot -----\n\n'
	cat COPYRIGHT.txt
	printf '\n\n----- cafeglsl.rpl: CafeGLSL, https://github.com/Exzap/CafeGLSL -----\n\n'
	cat "$CAFEGLSL/LICENSE"
} > "$SALIDA/LICENCIAS.txt"

python3 "$AQUI/plantilla.py" crear "$SALIDA" "$VERSION" "$(git rev-parse HEAD)" "$CAFE/version.py"
python3 "$AQUI/plantilla.py" comprobar "$SALIDA"
