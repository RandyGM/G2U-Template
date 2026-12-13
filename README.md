# Plantillas de Cafe Godot para G2U

Cada día, GitHub mira si [Cafe Godot](https://github.com/Maximized9182/cafe-godot) cambió. Si cambió, lo compila y publica aquí los archivos que G2U descarga para crear los `.wuhb`:

| Archivo | Qué es |
|---|---|
| `godot.wiiu.template_debug.ppc32.rpx` | La plantilla: Godot para Wii U |
| `cafeglsl.rpl` | Lo que necesitan los shaders y el 3D, en `SD:\wiiu\libs\` |
| `plantilla.json` | Versión, versión de Godot, tamaños y SHA-256, para que G2U compruebe la descarga |
| `LICENCIAS.txt` | Licencias de Godot, de sus componentes y de CafeGLSL |

No es un proyecto oficial de Godot, de Cafe Godot ni de Nintendo.

## Ponerlo en marcha

1. En GitHub, el repositorio [RandyGM/G2U-Template](https://github.com/RandyGM/G2U-Template) tiene que ser **público**.
2. Sube todo lo que hay en esta carpeta, incluida `.github`, a su rama principal.
3. En la pestaña **Actions**, elige **Plantilla** y presiona **Run workflow**. Tarda media hora o más.
4. Al terminar, en **Releases** aparece la primera plantilla.

Tiene que ser público: G2U descarga sin cuenta, y en los repositorios públicos GitHub no cobra por compilar.

## Después

- **Corre solo** todos los días a las 6:17 UTC. Si Cafe Godot no cambió, no compila nada.
- **Si falla**, GitHub te avisa por correo y G2U sigue con la plantilla anterior.
- **Si no hay actividad en 60 días**, GitHub pausa la revisión diaria. Se reactiva con un botón en **Actions**.
- **Si una versión sale mala**, edítala en **Releases** y marca "Set as a pre-release": G2U deja de ofrecerla. No la borres, porque al día siguiente se compilaría otra vez. Quien ya la tenga puede elegir "La incluida en la app" en Configuración.

## Publicar solo lo que hayas probado

Nadie prueba estas compilaciones en una consola antes de publicarlas. Si prefieres probarlas tú primero, cambia en `versiones.env`:

```
PUBLICAR_DIRECTO=no
```

Entonces cada versión queda como "Pre-release" y G2U no la ve. Cuando la hayas probado, edítala en **Releases**, quita "Set as a pre-release" y marca "Set as the latest release".

## Qué hay aquí

- `versiones.env`: qué se compila y con qué herramientas, con las versiones fijas.
- `compilar.sh`: la compilación. También funciona en tu Linux.
- `plantilla.py`: crea y comprueba `plantilla.json`.
- `parches/`: un arreglo para que Cafe Godot compile con wut 1.9.2. Se deja de usar solo cuando ya no haga falta.
- `.github/workflows/plantilla.yml`: la revisión diaria y la publicación.
