# 0011 — Formularios guiados y una sola base abierta

**Estado:** Aprobada (2026-12-10, plan del Sprint 8)

## Contexto
El Sprint 8 pide formularios más rápidos (fichas, fecha rápida, nota
plegada, Guardar fijo), una confirmación al guardar y errores que lleven al
campo. Además, la validación del Sprint 7 en Android mostró el aviso de Drift
«AppDatabase creada varias veces» al borrar todos los datos.

## Decisión
- Componentes reutilizables en `app/lib/core/widgets/forms/`:
  `ChoiceChipsField`, `DateChipsField`, `CollapsibleNoteField`,
  `StickySaveBar`, `FieldHelpButton` y `validateAndReveal`. No dependen de
  ninguna funcionalidad; los textos de Eco llegan como parámetro.
- `ChoiceChipsField` guarda el valor en el formulario padre; el `FormField`
  interno solo valida el valor actual.
- Los formularios usan `SingleChildScrollView` con una columna, no
  `ListView`: son cortos, y así todos los campos existen al validar. Con una
  lista perezosa, un campo fuera de la pantalla no se valida ni se puede
  mostrar.
- `validateAndReveal` usa `FormState.validateGranularly` y lleva la vista al
  primer campo con error.
- La confirmación es un `SnackBar` flotante del `ScaffoldMessenger` raíz, que
  se pide antes de cerrar el formulario y aparece en la pantalla de destino.
  Abrir otro formulario la quita para que no tape Guardar.
  Desde la validación en Android de los Sprints 8 a 11, las pestañas tienen
  su propio `ScaffoldMessenger` para que el aviso no tape el botón flotante
  (por ejemplo «Nueva cuenta»).
- El orden de categorías por uso es un conteo en la capa `application`; no
  es un cálculo de dinero. El estado de un vencimiento (`DueStatus`) es regla
  de negocio y vive en `finance_core`.
- `appDatabaseProvider` espera a que la base anterior termine de cerrarse
  (hasta 2 segundos; su conexión ya está cerrada) antes de abrir la nueva.

## Consecuencias
- Sin dependencias nuevas y sin cambios en la base (schemaVersion 6).
- Las pruebas eligen opciones con `pickChip` y abren notas con `enterNote`.
- `test/core/persistence/single_database_test.dart` falla si vuelve a haber
  dos instancias abiertas a la vez.
