# Backlog del MVP 1

Orden propuesto. Cada sprint se aprueba antes de empezar. Historias en
[../USER_STORIES.md](../USER_STORIES.md).

| Sprint | Objetivo | Historias | Bloqueos o decisiones previas |
| --- | --- | --- | --- |
| 0 | Esqueleto técnico | — | Terminado en código; falta validar cifrado en Android e iOS |
| **1** | **Bienvenida y cuentas** (integrado en develop; ver [REPORT](sprint-01/REPORT.md)) | US-01, US-02, US-03, US-04, US-05 | Recortes aprobados; falta la validación en Android que ejecuta el propietario |
| **2** | **Movimientos y transferencias** (integrado en develop; ver [REPORT](sprint-02/REPORT.md)) | US-06, US-07, US-08, US-09, US-10, US-11 | D1 a D5 aprobadas; falta validación en Android |
| **3** | **Onboarding financiero y compromisos** (integrado en develop; ver [REPORT](sprint-03/REPORT.md)) | US-12, US-13, US-14, US-15, US-16 | D1 a D7 aprobadas; validado en Android el 2026-12-09 |
| **4** | **Dashboard** (integrado en develop; ver [REPORT](sprint-04/REPORT.md)) | US-17, US-18, US-19 | RN-005 y D1 a D7 aprobadas; validado en Android el 2026-12-09. "Dinero para gustos" pasa al Sprint 7 |
| **5** | **Presupuestos y metas** (integrado en develop; ver [REPORT](sprint-05/REPORT.md)) | US-20, US-21 | D1 a D6 aprobadas; validado en Android el 2026-12-09 |
| **6** | **Privacidad y ajustes** (integrado en develop; ver [REPORT](sprint-06/REPORT.md)) | US-25, US-26, US-27, US-28 | D1 a D7 aprobadas; validado en Android el 2026-12-10. Revisión legal de la política antes de publicar en tiendas |
| **7** | **Eco y Saurio cobran vida** (integrado en develop; ver [PLAN](sprint-07/PLAN.md) y [REPORT](sprint-07/REPORT.md)) | US-22, US-23 (parte) | D1 a D6 aprobadas el 2026-12-10; validado en Android el 2026-12-10 |
| **8** | **Formularios guiados y Pagos pendientes con estado** (integrado en develop; ver [PLAN](sprint-08/PLAN.md) y [REPORT](sprint-08/REPORT.md)) | US-29, US-30, US-31, US-32 | D1 a D5 aprobadas el 2026-12-10; falta validación en Android |
| **9** | **Onboarding nuevo e Inicio más limpio** (integrado en develop; ver [PLAN](sprint-09/PLAN.md) y [REPORT](sprint-09/REPORT.md)) | US-33, US-34, US-35, US-36 | D1 a D6 aprobadas el 2026-12-10; falta validación en Android |
| **10** | **Dinoanálisis de Saurio** (integrado en develop; ver [PLAN](sprint-10/PLAN.md) y [REPORT](sprint-10/REPORT.md)) | US-23, US-37 | RN-013, RN-014 y D1 a D6 aprobadas el 2026-12-10; falta validación en Android |
| **11** | **Dinolujos y cierre del MVP 1** (integrado en develop; ver [PLAN](sprint-11/PLAN.md), [REPORT](sprint-11/REPORT.md) y [VALIDATION](sprint-11/VALIDATION.md)) | US-38 | RN-015 y D1 a D6 aprobadas el 2026-12-11; Sprints 8 a 11 validados en Android el 2026-12-11 |
| Fase de prueba | **Enviar comentarios** desde Ajustes (pedido directo del propietario; ver [ADR 0012](../adr/0012-comentarios-por-correo.md)) | US-39 | Canal correo elegido el 2026-12-11 |

## Deuda y tareas técnicas abiertas

- Ejecutar `integration_test/encryption_test.dart` y
  `integration_test/app_flow_test.dart` en Android (los ejecuta el
  propietario con [sprint-01/VALIDATION.md](sprint-01/VALIDATION.md)). iOS
  pendiente hasta contar con macOS y Xcode.
- Decidir si se excluye el archivo de la base del respaldo de iCloud.
- Aviso de Drift en debug al borrar todos los datos en el dispositivo: el
  `close()` de la base vieja tarda más de 2 s (ver
  [sprint-11/REPORT.md](sprint-11/REPORT.md), 4b). La conexión ya está
  cerrada; falta que el aviso no aparezca.
- Limpieza de halos en los cuadros de sprites (solo transparencia, sin redibujar).
- Validar contraste de la paleta v1.
- Confirmar derechos de uso de los personajes antes de publicar en tiendas.
