# 0005 — Sincronización sin pérdida silenciosa (MVP 2)

**Estado:** Aprobada en principio. Se detalla al iniciar el MVP 2.

## Contexto
MVP 2 agrega cuenta y sincronización entre dispositivos. El propietario exige
que ningún conflicto provoque pérdida silenciosa de información financiera.

## Decisión
- Desde el MVP 1, cada registro tiene: UUID creado en el teléfono, fecha de
  creación y de modificación (UTC), número de versión y borrado lógico.
- Cambios locales se anotan en una cola de salida y se envían cuando hay
  conexión; se descargan cambios remotos desde el último punto conocido.
- Reenviar no duplica: el UUID identifica el registro.
- Conflicto (dos dispositivos editan lo mismo sin conexión): no se descarta
  ninguna versión. La perdedora se guarda en un historial de conflictos y el
  usuario ve un aviso para revisarla. Los movimientos de dinero nunca se
  fusionan campo a campo en silencio.
- Nube: Supabase (Postgres + autenticación + acceso por fila).

## Consecuencias
- El esquema del MVP 1 ya incluye las columnas de sincronización, así que el
  MVP 2 no necesita migrar datos existentes.
- Convertir un perfil local en cuenta sube todos los datos locales (RF-001).
