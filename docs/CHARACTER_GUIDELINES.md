# ECOSAURIO — Guía de personajes

**Código:** ECO-DOC-005  
**Versión:** 0.2  
**Estado:** Estilo oficial decidido (pixel art) el 2026-12-08.

## 1. Regla principal

Las imágenes originales entregadas por el propietario del proyecto son la fuente de verdad visual. No rediseñar, reinterpretar ni reemplazar a Eco o Saurio por personajes genéricos.

Las nuevas poses, expresiones, ilustraciones y animaciones deben conservar la identidad de cada personaje.

## 1.1 Estilo oficial (decisión del 2026-12-08)

- Dentro de la app, Eco y Saurio se muestran en **pixel art**.
- Las hojas de sprites son las referencias oficiales de forma, colores,
  proporciones, contornos y animaciones.
- No se usa ni se mezcla el estilo vectorial de `assets/branding/app-design-reference.png`.
- Los cuadros se recortan de las hojas sin redibujar y se escalan sin suavizado
  (vecino más cercano). Ver [ADR 0006](adr/0006-personajes-pixel-art.md).

## 2. Eco

**Rol en el producto:** asistente de registro y organización financiera.

Archivo de referencia oficial:
`assets/sprites/eco/eco-sprite-sheet-reference.png`

Es una hoja de sprites de 1122 × 1402 px en 4 columnas × 8 filas (32 cuadros):
caminar, alegría, duda, monedas, dormir, manzana, sorpresa y corazones. Se
recibió con el nombre `eco-original-reference.png`; el contenido es idéntico.

Rasgos que deben conservarse según la referencia:
- Dinosaurio verde.
- Vientre amarillo.
- Contorno oscuro.
- Silueta, proporciones y rasgos faciales originales.

No inventar detalles anatómicos que no estén respaldados por la referencia.

## 3. Saurio

**Rol en el producto:** asistente de análisis financiero y ahorro.

Archivo de referencia oficial:
`assets/sprites/saurio/saurio-sprite-sheet-reference.png`

Hoja de 1122 × 1402 px en 4 columnas × 8 filas (32 cuadros): caminar, idea,
duda, calculadora, gráfico, celebrar, dormir, leer y brillos.

La hoja de sprites recibida deberá conservarse como referencia original. Para extraer fotogramas, primero revisar su distribución y dimensiones; no asumir cantidad de filas, columnas ni orden de animación sin inspeccionarla.

Rasgos que deben conservarse según la referencia:
- Cuerpo turquesa/celeste.
- Placas dorsales coral/rosadas.
- Mejillas rosadas.
- Contorno oscuro.
- Forma y proporciones originales.

## 3.1 Personalidad y diálogos

Ver [CHARACTER_VOICE.md](CHARACTER_VOICE.md): Eco organiza y acompaña; Saurio
analiza y orienta. Ninguno juzga las decisiones del usuario.

## 4. Reglas para nuevos recursos

- No alterar colores característicos.
- No cambiar anatomía, proporciones, silueta ni rasgos faciales.
- No agregar accesorios permanentes sin aprobación.
- Mantener consistencia entre vistas y expresiones.
- Preferir fondos transparentes para assets destinados a la app.
- Conservar los originales sin sobrescribirlos.
- Nombrar variantes de forma clara y versionada.

## 5. Recursos

- La hoja de Eco sí estaba en el paquete recibido (con otro nombre). Ya no falta.
- No hay imagen individual en alta resolución de ninguno de los dos. No se
  necesita: el estilo oficial es pixel art y sale de las hojas.
- Las hojas tienen separación irregular y halos de color en algunos bordes; se
  limpian solo con recorte y transparencia, nunca redibujando.
- Los originales no se modifican; `assets/ORIGINALS.sha256` lo verifica.

## 6. Cuadros usados en la app

| Uso | Personaje | Fila de la hoja | Archivos |
| --- | --- | --- | --- |
| Bienvenida | Eco | 5, monedas | `app/assets/sprites/eco_coins_0..3.png` |
| Bienvenida | Saurio | 4, calculadora | `app/assets/sprites/saurio_calculator_0..3.png` |

Aprobados por el propietario el 2026-12-08. Se generan con
`python3 tool/sprites/extract_frames.py`; nunca se editan a mano. Ver
[ADR 0006](adr/0006-personajes-pixel-art.md).
