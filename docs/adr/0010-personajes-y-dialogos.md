# 0010 — Sistema de personajes y diálogos

**Estado:** Aprobada (2026-12-10, plan del Sprint 7)

## Contexto
El propietario pidió que Eco y Saurio acompañen al usuario en toda la app, en
especial en los formularios, con frases distintas y juegos de palabras dino
(decisión D1 del Sprint 7). Hasta el Sprint 6 cada pantalla elegía sus
cuadros y textos por su cuenta, y solo se usaban 2 de las 16 filas de las
hojas.

## Decisión
- **Poses con nombre.** `CharacterPose` (`app/lib/core/companions/`) nombra
  las 23 animaciones: las 8 filas de cada hoja y las 7 poses nuevas aprobadas.
  Ninguna pantalla escribe rutas de cuadros.
- **Componentes de presentación** en `core/companions/`: `SpeechBubble`
  (globo con borde pixel dibujado en código), `CompanionHeader` (personaje y
  globo; modo chico) y `CompanionScene` (Eco y Saurio juntos).
  `SpriteAnimation` suma reproducción única y `SpriteAnimation.pose`.
- **Catálogo como datos.** `DialogueCatalog`
  (`features/companions/application/`) guarda las frases por situación con
  ids estables (`situacion.variante`). Las pruebas verifican las reglas de
  CHARACTER_VOICE: al menos 6 frases, palabra dino, sin números, hasta 120
  caracteres.
- **Selección sin repetir.** `DialogueBag` es lógica pura: bolsa aleatoria
  que no repite hasta usarlas todas ni dos veces seguidas.
  `CompanionHistoryRepository` guarda la bolsa por situación en la tabla
  `companion_history` (solo ids; no se exporta).
- **Eco en los formularios.** `EcoFormHeader` elige la frase una vez al abrir
  y queda arriba del formulario. Con el teclado abierto se achica
  (`didChangeMetrics`, porque el `Scaffold` quita el teclado de los márgenes
  de su cuerpo). Con «reducir movimiento», cuadro fijo y sin transiciones. Si
  la base falla, el formulario sigue igual y Eco no habla.
- Las pestañas internas (Movimientos y Metas y ahorro) usan `IndexedStack`
  en vez de `TabBarView`: conservan el estado y no agregan un desplazamiento
  horizontal que se mueva al enfocar un campo.

## Por qué no en `finance_core`
Elegir frases no es lógica financiera. Cuando un mensaje lleve montos
(Sprint 10), los montos saldrán de `finance_core` y el catálogo solo los
formateará.

## Dependencias nuevas
Ninguna.

## Consecuencias
- Agregar una situación es agregar un valor al enum y sus frases; las pruebas
  la validan sola.
- Un cambio de texto no requiere migración: la bolsa ignora ids que ya no
  existen.
