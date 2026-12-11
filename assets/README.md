# Assets originales de referencia

Estos archivos son las referencias oficiales entregadas por el propietario del
proyecto. **No se editan, no se sobrescriben y no se redibujan.** Las versiones
recortadas y optimizadas que usa la app se generan a partir de ellos y viven en
`app/assets/`.

| Archivo | Qué es | Uso |
| --- | --- | --- |
| `sprites/eco/eco-sprite-sheet-reference.png` | Hoja de sprites de Eco, pixel art, 1122 × 1402, 4 columnas × 8 filas | Referencia oficial de Eco y de sus animaciones |
| `sprites/saurio/saurio-sprite-sheet-reference.png` | Hoja de sprites de Saurio, pixel art, 1122 × 1402, 4 columnas × 8 filas | Referencia oficial de Saurio y de sus animaciones |
| `sprites/eco/ext/eco-libreta.png`, `eco-senalando.png`, `eco-saludo.png` | Poses nuevas de Eco (libreta, señalando, saludo), una fila de 4 cuadros cada una | Aprobadas por el propietario el 2026-12-10 (Sprint 7) |
| `sprites/saurio/ext/saurio-lupa.png`, `saurio-grafico.png`, `saurio-calendario.png`, `saurio-alcancia.png` | Poses nuevas de Saurio (lupa, gráfico, calendario, alcancía), una fila de 4 cuadros cada una | Aprobadas por el propietario el 2026-12-10 (Sprint 7) |
| `branding/app-design-reference.png` | Captura de una pantalla de bienvenida de un prototipo anterior | Solo referencia de paleta y composición. Sus personajes vectoriales **no** son el estilo oficial |

El archivo de Eco se recibió como `assets/characters/eco/eco-original-reference.png`.
Se movió a `sprites/eco/` porque es una hoja de sprites; el contenido es idéntico
byte a byte (mismo SHA-256).

## Cuadros derivados para la app

`app/assets/sprites/` contiene cuadros recortados de estas hojas, sin redibujar,
generados con `python3 tool/sprites/extract_frames.py`. Para cambiar un cuadro se
cambia `tool/sprites/frames.json` y se vuelve a generar; los originales no se
tocan. La CI verifica que coinciden con las hojas (`--check`).

Desde el Sprint 7 se exportan las 8 filas de cada hoja (16 animaciones) y las
7 poses nuevas de `ext/` (23 en total; en el código, `CharacterPose`). Las
poses nuevas vienen mucho más grandes y con fondo liso: el script quita el
fondo que toca los bordes (el blanco encerrado por el contorno, como ojos o la
libreta, se conserva), separa los 4 cuadros por las columnas vacías y los
reduce a 160 px de alto promediando píxeles, con la transparencia en 0 o 255
para que el borde siga nítido. No se redibuja nada.

## Integridad

`ORIGINALS.sha256` guarda la huella de cada original. La integración continua
la verifica en cada cambio, así que una modificación accidental hace fallar el
build:

```bash
cd assets && sha256sum -c ORIGINALS.sha256
```
