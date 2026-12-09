# 0006 — Personajes en pixel art

**Estado:** Aprobada (2026-12-08)

## Contexto
Las referencias llegaron en dos estilos: personajes vectoriales en una captura
de un prototipo anterior y hojas de sprites en pixel art.

## Decisión
- El estilo oficial dentro de la app es **pixel art**.
- Las hojas de sprites de Eco y Saurio son las referencias oficiales de forma,
  colores, proporciones, contornos y animaciones.
- No se usa ni se mezcla el estilo vectorial de la captura.
- Los originales en `assets/` no se modifican; `assets/ORIGINALS.sha256` lo
  verifica en CI.
- Los cuadros para la app se recortan de las hojas sin redibujar, con escalado
  por vecino más cercano (sin suavizado) para no deformar el pixel art.

## Consecuencias
- Las hojas tienen separación irregular y halos de color en algunos bordes. Su
  limpieza (solo recorte y transparencia, sin redibujar) es una tarea técnica
  de un sprint posterior y se revisa con el propietario cuadro a cuadro.

## Actualización Sprint 1 (2026-12-09)

- Animaciones aprobadas por el propietario para la bienvenida: **Eco fila 5
  (monedas)** y **Saurio fila 4 (calculadora)**, 4 cuadros cada una.
- `tool/sprites/extract_frames.py` recorta los cuadros con las coordenadas de
  `tool/sprites/frames.json`, sin redibujar ni cambiar colores, y los ancla
  abajo al centro en un lienzo común. Salida: `app/assets/sprites/`.
- La CI ejecuta `extract_frames.py --check`, que compara píxel a píxel los
  cuadros de la app con los recortes de las hojas originales.
- En pantalla se muestran con `FilterQuality.none` (vecino más cercano). Con
  "reducir movimiento" activo se muestra un cuadro fijo.
- Pendiente: limpieza de halos en bordes (solo transparencia), con revisión
  cuadro a cuadro del propietario.
