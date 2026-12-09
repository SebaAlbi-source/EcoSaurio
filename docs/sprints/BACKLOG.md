# Backlog del MVP 1

Orden propuesto. Cada sprint se aprueba antes de empezar. Historias en
[../USER_STORIES.md](../USER_STORIES.md).

| Sprint | Objetivo | Historias | Bloqueos o decisiones previas |
| --- | --- | --- | --- |
| 0 | Esqueleto técnico | — | Terminado en código; falta validar cifrado en Android e iOS |
| **1** | **Bienvenida y cuentas** (alcance aprobado; inicio pendiente) | US-01, US-02, US-03, US-04, US-05 | Revisión de recortes de sprites por el propietario; validación en Android la ejecuta el propietario |
| 2 | Movimientos y transferencias | US-06, US-07, US-08, US-09, US-10, US-11 | Lista base de categorías; ¿borrado definitivo o papelera? |
| 3 | Onboarding financiero y compromisos | US-12, US-13, US-14, US-15, US-16 | Sueldo líquido o bruto; pagos parciales y atrasados (BUSINESS_RULES) |
| 4 | Dashboard | US-17, US-18, US-19 | Fórmula de dinero disponible y "dinero para gustos" aprobadas |
| 5 | Presupuestos y metas | US-20, US-21 | Cómo se representa dinero reservado para una meta |
| 6 | Eco, Saurio y privacidad | US-22, US-23, US-24, US-25, US-26, US-27, US-28 | Formato de exportación; textos de privacidad |

## Deuda y tareas técnicas abiertas

- Ejecutar `integration_test/encryption_test.dart` en Android (lo ejecuta el
  propietario en su PC). iOS pendiente hasta contar con macOS y Xcode.
- Decidir si se excluye el archivo de la base del respaldo de iCloud.
- Limpieza de las hojas de sprites (recorte y transparencia, sin redibujar).
- Validar contraste de la paleta v1.
- Confirmar derechos de uso de los personajes antes de publicar en tiendas.
