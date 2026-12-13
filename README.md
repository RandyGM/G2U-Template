# G2U Template

Prebuilt [Cafe Godot](https://github.com/Maximized9182/cafe-godot) export templates for **G2U**, a Windows app that turns Godot games into Wii U `.wuhb` files.

G2U finds and downloads new versions by itself, so you don't need to download anything from here.

## What each release contains

| File | Description |
|---|---|
| `godot.wiiu.template_debug.ppc32.rpx` | The export template: Godot for Wii U |
| `cafeglsl.rpl` | Needed by games that use shaders or 3D. Goes in `SD:\wiiu\libs\` |
| `template.json` | Version, matching Godot version, file sizes and SHA-256 checksums |
| `LICENSES.txt` | Licenses of Godot, its components and CafeGLSL |

Export your game with the Godot version shown in the release title.

## How it works

A GitHub Actions workflow checks Cafe Godot once a day. When it has changed, the workflow builds both files and publishes a new release. Builds are automated and are not tested on a console before release.

## Building it yourself

You need Linux with [devkitPro](https://devkitpro.org/wiki/Getting_Started) (`wut` and `wut-tools`), Clang with `LLVMgold.so`, SCons and Python 3. The exact versions are in [`versions.env`](versions.env).

```bash
VERSION=2026.12.15 ./build.sh path/to/cafe-godot path/to/cafeglsl out
```

`path/to/cafeglsl` is the extracted [CafeGLSL](https://github.com/Exzap/CafeGLSL) Wii U release.

## Credits

- [Cafe Godot](https://github.com/Maximized9182/cafe-godot) by Maximized9182, based on [Godot Engine](https://godotengine.org)
- [CafeGLSL](https://github.com/Exzap/CafeGLSL) by Exzap
- [devkitPro](https://devkitpro.org) and [wut](https://github.com/devkitPro/wut)

This is an unofficial project. It is not affiliated with Godot Engine, Cafe Godot or Nintendo.
