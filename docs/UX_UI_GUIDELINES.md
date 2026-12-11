# ECOSAURIO — Guía UX/UI

**Código:** ECO-DOC-004  
**Versión:** 0.1  
**Estado:** Referencia visual inicial; pendiente de diseño detallado.

## 1. Principios de experiencia

- La aplicación debe ser amigable, intuitiva y educativa.
- El público objetivo es general; no asumir conocimientos financieros.
- Preferir lenguaje cotidiano y explicaciones breves.
- Mostrar primero la información esencial y permitir profundizar.
- Evitar culpabilizar al usuario por sus gastos.
- Diferenciar visualmente datos reales, estimaciones y compromisos pendientes.
- Diseñar para accesibilidad, contraste y legibilidad.

## 2. Paleta de referencia

Los siguientes valores son aproximaciones visuales iniciales a partir de la imagen de referencia entregada. Deben verificarse con el archivo original de diseño antes de fijarse como tokens definitivos.

| Uso | Color aproximado | HEX |
|---|---|---|
| Fondo principal | Verde menta | `#BFF4CE` |
| Fondo secundario | Menta claro | `#E9FCEF` |
| Botones / acento | Turquesa | `#84E1D7` |
| Bordes / acento | Verde lima | `#8BD56B` |
| Texto principal | Carbón | `#343432` |
| Superficie clara | Blanco menta | `#F4FDF6` |

No asumir que estos HEX son valores oficiales de marca: son una primera aproximación extraída de la referencia.

## 3. Componentes y estilo

- Botones de apariencia redondeada.
- Fondos suaves en tonos menta.
- Texto oscuro con contraste suficiente.
- Verde lima para acentos y estados.
- Turquesa para acciones principales, sujeto a pruebas de contraste.
- Mascotas en contextos relevantes, sin saturar las pantallas.
- Gráficos sencillos acompañados de una explicación textual.

## 4. Uso de personajes

Eco acompaña tareas de registro y organización. Saurio acompaña análisis, estadísticas y recomendaciones.

Cómo hablan, cuándo aparecen y cómo se evitan repeticiones: [CHARACTER_VOICE.md](CHARACTER_VOICE.md).
Los mensajes nunca interrumpen un formulario ni una confirmación.

Las poses y expresiones nuevas deben derivarse de las referencias oficiales y mantener continuidad visual.

## 5. Pantallas a diseñar

- Bienvenida.
- Selección de modalidad local o cuenta.
- Registro e inicio de sesión.
- Onboarding financiero.
- Resumen de onboarding.
- Dashboard.
- Lista de movimientos.
- Formulario de ingreso.
- Formulario de gasto.
- Cuentas.
- Detalle de cuenta.
- Gastos recurrentes.
- Presupuestos.
- Objetivos de ahorro.
- Estadísticas.
- Configuración.

## 5.1 Decisiones del 2026-12-08

- Personajes en pixel art desde sus hojas de sprites ([ADR 0006](adr/0006-personajes-pixel-art.md)).
- La paleta de la sección 2 se usa como v1 en `app/lib/core/theme/eco_colors.dart`
  hasta que exista un archivo de diseño fuente.

## 5.2 Decisiones del 2026-12-10 (Sprint 7)

- Navegación de **4 pestañas**: Inicio, Cuentas, Movimientos y Metas y ahorro.
  Movimientos tiene dos pestañas internas, "Registrados" y "Pagos pendientes".
  Metas y ahorro reúne metas y presupuestos.
- En la app los compromisos se llaman **pagos pendientes**.
- Todo formulario abre con la cabecera de Eco (`EcoFormHeader`): pose animada
  y un globo con una frase distinta cada vez, con palabra "dino". Con el
  teclado abierto se compacta; con "reducir movimiento" no se anima.
- Los campos de dinero muestran puntos de miles mientras se escribe
  (`MoneyInputFormatter`). El saldo inicial de una cuenta empieza vacío y
  vacío vale 0.

## 5.3 Decisiones del 2026-12-10 (Sprint 8)

- **Fichas en lugar de listas desplegables** para categoría, cuenta y tipo de
  cuenta (`ChoiceChipsField`). Categorías: las 6 más usadas del tipo y una
  ficha «Más» con la lista completa; la elegida siempre se ve (D1).
- **Fecha con fichas** «Hoy», «Ayer» y «Otra fecha» en movimientos y
  transferencias. Los vencimientos y fechas de metas siguen con calendario.
- **Nota plegada**: «Agregar nota» o «Agregar descripción» la abre; al editar
  con texto, se ve abierta.
- **Guardar fijo abajo** (`StickySaveBar`), fuera de la lista: queda sobre el
  teclado. Los formularios usan una lista no perezosa para que todos los
  campos existan al validar.
- **Errores**: se salta al primer campo con error; el mensaje bajo el campo
  es normal; Eco pasa a la pose de duda con una frase tranquila.
- **Ayuda «?»** en monto, cuenta, categoría y saldo inicial (D5).
- **Confirmación al guardar**: aviso flotante de 3 segundos con Eco feliz,
  sin bloquear (D2). Abrir otro formulario lo quita para no tapar Guardar.
- **Pagos pendientes como tarjetas** con estado de color y botón «Ya lo
  pagué» / «Ya llegó» (D3, D4). Los resueltos del mes quedan en «Ya
  resueltos».
- **Primera cuenta**: sin cuentas, Eco señala el botón «Crear mi primera
  cuenta».

## 5.4 Decisiones del 2026-12-10 (Sprint 9)

- **Bienvenida**: Eco y Saurio juntos, cada uno con su frase.
- **Onboarding en 3 pasos** con número de paso en el título: ingreso mensual
  (obligatorio, acepta 0; «Desglosar» agrega partes y muestra la suma), gastos
  habituales (fichas de categoría con monto y día; se puede omitir) y
  resumen con Eco y Saurio. «Siguiente» y «Listo» van fijos abajo.
- **Inicio**, en este orden: disponible estimado, el comentario de Saurio
  (uno solo), hasta 3 pagos atrasados o próximos con «Ya lo pagué», y el
  resumen del mes. Categorías, presupuestos y metas quedan en «Ver más»; la
  pantalla recuerda si está abierto al cambiar de pestaña.
- **Celebración de meta**: escena con Eco feliz y Saurio celebrando, una
  sola vez por meta.
- **Estados vacíos** con personaje y frase en Metas, Presupuestos y
  Movimientos.

## 5.5 Decisiones del 2026-12-10 (Sprint 10)

- **Dinoanálisis** en pantalla propia, sin pestaña nueva: se abre con «Ver
  dinoanálisis» bajo el comentario de Saurio en Inicio (mes en curso) y
  desde «Ver más».
- Arriba Saurio y el rango comparado; luego tarjetas «Mayor gasto»,
  «Respecto del mes pasado» e «Idea de ahorro». Cada hallazgo es la frase
  completa más el dato que la respalda y la etiqueta «Dato» o «Estimado»;
  el lector de pantalla lo lee como un solo texto.
- Tocar un cambio abre Movimientos filtrado por esa categoría y período.
- En Movimientos, los botones de fecha del filtro pasan a varias filas
  cuando no caben.

## 5.6 Decisiones del 2026-12-11 (Sprint 11)

- **Dinolujos** como tarjeta del dinoanálisis, solo en el mes en curso: la
  frase de Saurio rotulada «Estimado» y, plegado, «¿Cómo se calculó?» con
  disponible, metas, presupuestos y el resultado. Sin dinolujos, la última
  línea dice «No alcanza este mes» en vez de una cifra negativa.

## 6. Pendientes

- Confirmar valores HEX exactos.
- Definir tipografías y escalas.
- Definir espaciado, radios y elevaciones.
- Definir estados de botones, formularios y errores.
- Validar contraste y accesibilidad.
- Crear prototipo navegable.
