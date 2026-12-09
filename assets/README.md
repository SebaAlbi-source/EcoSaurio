# Assets originales de referencia

Estos archivos son las referencias oficiales entregadas por el propietario del
proyecto. **No se editan, no se sobrescriben y no se redibujan.** Las versiones
recortadas y optimizadas que usa la app se generan a partir de ellos y viven en
`app/assets/`.

| Archivo | Qué es | Uso |
| --- | --- | --- |
| `sprites/eco/eco-sprite-sheet-reference.png` | Hoja de sprites de Eco, pixel art, 1122 × 1402, 4 columnas × 8 filas | Referencia oficial de Eco y de sus animaciones |
| `sprites/saurio/saurio-sprite-sheet-reference.png` | Hoja de sprites de Saurio, pixel art, 1122 × 1402, 4 columnas × 8 filas | Referencia oficial de Saurio y de sus animaciones |
| `branding/app-design-reference.png` | Captura de una pantalla de bienvenida de un prototipo anterior | Solo referencia de paleta y composición. Sus personajes vectoriales **no** son el estilo oficial |

El archivo de Eco se recibió como `assets/characters/eco/eco-original-reference.png`.
Se movió a `sprites/eco/` porque es una hoja de sprites; el contenido es idéntico
byte a byte (mismo SHA-256).

## Cuadros derivados para la app

`app/assets/sprites/` contiene cuadros recortados de estas hojas, sin redibujar,
generados con `python3 tool/sprites/extract_frames.py`. Para cambiar un cuadro se
cambia `tool/sprites/frames.json` y se vuelve a generar; los originales no se
tocan. La CI verifica que coinciden con las hojas (`--check`).

## Integridad

`ORIGINALS.sha256` guarda la huella de cada original. La integración continua
la verifica en cada cambio, así que una modificación accidental hace fallar el
build:

```bash
cd assets && sha256sum -c ORIGINALS.sha256
```
