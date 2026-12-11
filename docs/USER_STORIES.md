# ECOSAURIO — Historias de usuario del MVP 1

**Código:** ECO-DOC-010 · **Versión:** 0.1 · **Estado:** Borrador. Cada
historia se refina y aprueba en la planificación de su sprint.

Formato: *Como usuario, quiero… para…* + criterios de aceptación (CA).
Prioridad: P1 imprescindible para el MVP 1, P2 deseable.

## Bienvenida y perfil local

**US-01 Bienvenida (P1, RF-002).** Como usuario nuevo, quiero ver una
bienvenida con Eco y Saurio para entender qué hace cada uno.
- CA1: Eco y Saurio aparecen en pixel art, recortados de sus hojas oficiales.
- CA2: Cada uno se presenta con su rol en una frase.
- CA3: Un botón lleva al siguiente paso; la bienvenida no vuelve a mostrarse.

**US-02 Empezar sin cuenta (P1, RF-001).** Como usuario, quiero usar la app sin
registrarme ni tener internet.
- CA1: No se pide correo ni contraseña.
- CA2: Con el teléfono en modo avión, todo el flujo funciona.

## Cuentas

**US-03 Crear cuenta (P1, RF-003).** Quiero crear una cuenta con nombre, tipo,
moneda, saldo inicial y estado para reflejar dónde tengo mi dinero.
- CA1: Tipos: cuenta corriente, cuenta vista, cuenta de ahorro, efectivo, otra.
  Tarjetas de crédito fuera del MVP.
- CA2: Moneda CLP por defecto (única disponible en el MVP 1).
- CA3: El saldo inicial acepta pesos enteros positivos, cero o negativos.
- CA4: El nombre es obligatorio y no se repite entre cuentas activas.
- Detalle y criterios definitivos en `sprints/sprint-01/PLAN.md`.

**US-04 Editar y desactivar cuenta (P1, RF-003).**
- CA1: Puedo cambiar nombre, tipo, saldo inicial y estado.
- CA2: Una cuenta desactivada conserva sus datos, no participa en el total ni
  se ofrece para operaciones nuevas, y se puede reactivar.

**US-05 Ver saldos (P1, RF-003, RN-004).**
- CA1: Cada cuenta muestra su saldo actual, calculado (no guardado). Sin
  movimientos, es igual al saldo inicial.
- CA2: El total suma solo las cuentas activas.

**US-06 Transferir entre cuentas propias (P1, RN-007).**
- CA1: Baja la cuenta origen y sube la destino por el mismo monto.
- CA2: No cuenta como ingreso ni gasto en estadísticas.
- CA3: Si falla a mitad, no queda ningún lado guardado.

## Movimientos

**US-07 Registrar ingreso (P1, RF-004).** CA: monto, fecha, categoría, cuenta,
descripción opcional; actualiza el saldo; origen `manual`.

**US-08 Registrar gasto (P1, RF-005).** CA: igual que US-07; valida monto > 0.

**US-09 Historial, búsqueda y filtros (P1, RF-005).** CA: por fecha, categoría y
cuenta; más recientes primero.

**US-10 Editar y eliminar movimiento (P1).** CA: el saldo se recalcula; queda
registro en el historial de cambios.

**US-11 Categorías (P1).** CA: lista base del PRD; el usuario agrega las suyas.

Criterios detallados de US-06 a US-11 y decisiones D1 a D5:
[sprints/sprint-02/PLAN.md](sprints/sprint-02/PLAN.md).

## Onboarding financiero y compromisos

**US-12 Registrar ingresos habituales con Eco (P1, RF-002).** CA: nombre, monto,
frecuencia, fecha estimada, cuenta; se guardan como ingresos **esperados**.

**US-13 Registrar gastos habituales con Eco (P1, RF-002).** CA: preguntas por
grupo del PRD §4; se pueden omitir y completar después; quedan como
**compromisos**, nunca como gastos pagados.

**US-14 Resumen inicial (P1, RF-002).** CA: ingresos esperados, compromisos
mensuales y próximos vencimientos, marcados como estimaciones.

**US-15 Compromisos recurrentes (P1, RF-006, RN-008).** CA: crear, editar,
pausar, finalizar; frecuencias del RF-006.

**US-16 Confirmar pago de un compromiso (P1, RF-006).** CA: crea el gasto y lo
enlaza; si ya existía el gasto, se asocia sin duplicar.

Criterios detallados de US-12 a US-16 y decisiones D1 a D7:
[sprints/sprint-03/PLAN.md](sprints/sprint-03/PLAN.md).

## Dashboard

**US-17 Resumen del mes (P1, RF-007).** CA: ingresos recibidos, gastos pagados,
compromisos pendientes por separado; cambio de período.

**US-18 Dinero disponible estimado (P1, RN-005).** CA: saldo actual de
cuentas activas + ingresos esperados pendientes hasta fin de mes − compromisos
atrasados y pendientes hasta fin de mes, con desglose y como estimación.
Fórmula aprobada el 2026-12-09.

**US-19 Gastos por categoría (P1, RF-008).** CA: gráfico simple con explicación
en texto; solo transacciones confirmadas.

Criterios detallados de US-17 a US-19 y decisiones D1 a D7:
[sprints/sprint-04/PLAN.md](sprints/sprint-04/PLAN.md).

## Presupuestos y metas

**US-20 Presupuesto por categoría (P1, RF-009).** CA: ejemplo del RF-009
($200.000 − $150.000 = $50.000 restantes).

**US-21 Meta de ahorro (P1, RF-010).** CA: crear, editar, aportar, completar;
los aportes entre cuentas propias no son gasto.

Criterios detallados de US-20 y US-21 y decisiones D1 a D6:
[sprints/sprint-05/PLAN.md](sprints/sprint-05/PLAN.md).

## Eco y Saurio

**US-22 Eco acompaña el registro (P2, RF-011).** CA: mensajes por reglas, sin IA,
tomados del catálogo de [CHARACTER_VOICE.md](CHARACTER_VOICE.md) y con sus reglas
de selección y anti repetición.

**US-23 Saurio explica el mes (P2, RF-012).** CA: identifica la categoría de
mayor gasto y compara con el mes anterior; distingue datos de estimaciones;
sigue el tono y las reglas R-01 a R-12 de [CHARACTER_VOICE.md](CHARACTER_VOICE.md).

**US-24 Animaciones y expresiones (P2).** CA: solo cuadros de las hojas
oficiales.

## Privacidad y ajustes

**US-25 Exportar mis datos (P1, Ley 21.719).** CA: un archivo con todos mis
datos; formato a definir (CSV y/o JSON).

**US-26 Borrar todos mis datos (P1, Ley 21.719).** CA: confirmación doble; borra
base y clave; la app vuelve a la bienvenida.

**US-27 Aviso si falta la clave de la base (P1, ADR 0004).** CA: mensaje claro y
opciones; nunca borrar en silencio.

**US-28 Política de privacidad en la app (P1).**

Criterios detallados de US-25 a US-28 y decisiones D1 a D7:
[sprints/sprint-06/PLAN.md](sprints/sprint-06/PLAN.md). Eco y Saurio
(US-22 a US-24) pasan al Sprint 7.

**US-29 Registrar más rápido (P2).** Elegir categoría, cuenta y fecha con un
toque. **US-30 Saber que se guardó (P2).** Confirmación breve al guardar.
**US-31 Ver qué pagos vienen (P2).** Pagos pendientes con estado y «Ya lo
pagué». **US-32 Entender un error (P2).** Qué falta, sin retar, y salto al
campo. Criterios CA8.1 a CA8.14:
[sprints/sprint-08/PLAN.md](sprints/sprint-08/PLAN.md).

**US-33 Empezar en tres pasos (P1).** Ingreso mensual (con desglose
opcional), gastos habituales y resumen. **US-34 Ver primero lo importante en
Inicio (P1).** Disponible, pagos próximos con «Ya lo pagué» y resumen; lo
demás en «Ver más». **US-35 Que Saurio me diga una cosa útil (P2).** Un solo
mensaje según prioridad. **US-36 Celebrar una meta (P3).** Una sola vez, con
Eco y Saurio. Criterios CA9.1 a CA9.12:
[sprints/sprint-09/PLAN.md](sprints/sprint-09/PLAN.md).

**US-37 Ver una idea de ahorro (P2).** Una sugerencia opcional basada en mis
gastos (RN-014), sin retar. Con US-23, criterios CA10.1 a CA10.8:
[sprints/sprint-10/PLAN.md](sprints/sprint-10/PLAN.md).

**US-38 Saber cuánto puedo darme un gusto (P2).** Cuánto queda este mes
para gustos sin tocar lo planeado (RN-015) y cómo se calculó. Criterios
CA11.1 a CA11.7: [sprints/sprint-11/PLAN.md](sprints/sprint-11/PLAN.md).

**US-39 Enviar comentarios (P2).** Desde Ajustes, mandar una idea, una
propuesta de cambio o un error por correo, con la versión de la app y del
sistema, sin datos financieros. Si no hay app de correo, el texto se copia.
Decisión: [adr/0012-comentarios-por-correo.md](adr/0012-comentarios-por-correo.md).
