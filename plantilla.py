#!/usr/bin/env python3
"""Crea y comprueba plantilla.json, el archivo con el que G2U sabe qué hay en cada publicación.

plantilla.py crear <carpeta> <versión> <commit> <version.py de Godot>
plantilla.py comprobar <carpeta>
"""

import hashlib
import json
import re
import runpy
import sys
from pathlib import Path

RPX = "godot.wiiu.template_debug.ppc32.rpx"
RPL = "cafeglsl.rpl"
MINIMO = {RPX: 10_000_000, RPL: 1_000_000}  # mucho menos que esto es una compilación a medias


def ficha(ruta: Path) -> dict:
    datos = ruta.read_bytes()
    # Un .rpx y un .rpl son ELF de PowerPC con el tipo propio de la Wii U (0xFE01).
    if datos[:4] != b"\x7fELF" or datos[16:18] != b"\xfe\x01":
        sys.exit(f"{ruta.name} no es un archivo de Wii U")
    if len(datos) < MINIMO[ruta.name]:
        sys.exit(f"{ruta.name} es demasiado pequeño: {len(datos)} bytes")
    return {"archivo": ruta.name, "tamano": len(datos), "sha256": hashlib.sha256(datos).hexdigest()}


def crear(carpeta: Path, version: str, commit: str, version_py: str) -> None:
    if not re.fullmatch(r"\d{4}\.\d{2}\.\d{2}(\.\d+)?", version):
        sys.exit(f"Versión rara: {version}")
    godot = runpy.run_path(version_py)
    numeros = [godot["major"], godot["minor"]] + ([godot["patch"]] if godot["patch"] else [])
    info = {"version": version, "godot": ".".join(map(str, numeros)), "commit": commit, **ficha(carpeta / RPX), "shaders": ficha(carpeta / RPL)}
    (carpeta / "plantilla.json").write_text(json.dumps(info, indent=2) + "\n", encoding="utf-8")


def comprobar(carpeta: Path) -> None:
    info = json.loads((carpeta / "plantilla.json").read_text(encoding="utf-8"))
    if any(info[clave] != valor for clave, valor in ficha(carpeta / RPX).items()) or info["shaders"] != ficha(carpeta / RPL):
        sys.exit("plantilla.json no coincide con los archivos")
    if not (carpeta / "LICENCIAS.txt").stat().st_size:
        sys.exit("Falta LICENCIAS.txt")
    print(json.dumps(info, indent=2))


if __name__ == "__main__":
    orden, carpeta, *resto = sys.argv[1:]
    {"crear": crear, "comprobar": comprobar}[orden](Path(carpeta), *resto)
