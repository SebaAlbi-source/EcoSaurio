# ECOSAURIO — Especificación de Requerimientos Funcionales

**Código:** ECO-DOC-002  
**Versión:** 0.3  
**Estado:** Borrador para refinamiento del Sprint 0

## RF-001 — Modalidad local y cuenta

El sistema deberá permitir:
- Utilizar la aplicación sin crear una cuenta.
- Crear una cuenta e iniciar/cerrar sesión.
- Recuperar acceso a la cuenta.
- Convertir un perfil local en una cuenta registrada.
- Sincronizar información entre dispositivos para usuarios registrados.
- Solicitar eliminación de cuenta y datos.

**Aceptación:** los datos locales se conservan al pasar a cuenta registrada; la sincronización no duplica movimientos y una pérdida temporal de conexión no impide operar localmente.

## RF-002 — Onboarding financiero

Eco deberá guiar al usuario para registrar ingresos y compromisos habituales.

El cuestionario incluirá categorías de vivienda, servicios básicos, alimentación, transporte, suscripciones, mascotas, salud, finanzas y otros gastos.

Por cada ítem se podrá solicitar nombre, categoría, monto estimado, frecuencia, vencimiento, cuenta prevista y estado, según corresponda.

El usuario podrá omitir preguntas, agregar conceptos personalizados y editar la información después.

**Aceptación:** al finalizar se presenta un resumen de estimaciones y compromisos; ningún compromiso se registra como transacción pagada sin confirmación.

## RF-003 — Administración de cuentas

Permitir crear, editar, desactivar y consultar cuentas. Tipos iniciales (decisión del 2026-12-08, reemplaza la sugerencia anterior de "cuenta digital" y "personalizada"): cuenta corriente, cuenta vista, cuenta de ahorro, efectivo y otra.

Cada cuenta tendrá nombre, tipo, moneda (CLP por defecto), saldo inicial y estado. El saldo inicial se guarda; el saldo actual se calcula (RN-004). Solo las cuentas activas suman al total. Se podrán consultar movimientos asociados y realizar transferencias entre cuentas propias.

**Aceptación:** las transferencias reducen una cuenta y aumentan otra, sin contabilizarse como ingreso o gasto consolidado. Las cuentas desactivadas conservan su historial.

## RF-004 — Registro de ingresos

Permitir crear, editar, eliminar y consultar ingresos. Campos propuestos: descripción, monto, fecha, categoría, cuenta de destino, frecuencia y observaciones.

Categorías iniciales: sueldo, trabajo independiente, bonos, arriendos recibidos, devoluciones y otros ingresos.

Los ingresos esperados deberán distinguirse de los efectivamente recibidos.

## RF-005 — Registro de gastos

Permitir crear, editar, eliminar, buscar y filtrar gastos por fecha, categoría y cuenta.

Campos propuestos: descripción, monto, fecha, categoría, cuenta de origen, método de pago y observaciones.

Los gastos confirmados afectan el saldo de la cuenta correspondiente. Los montos ingresados deberán validarse.

## RF-006 — Gastos recurrentes

Permitir crear, editar, pausar y finalizar recurrencias. Frecuencias iniciales: semanal, quincenal, mensual, bimestral, trimestral, semestral, anual y personalizada.

El sistema mostrará próximos vencimientos y permitirá confirmar el pago. Al confirmar, se registrará una transacción efectiva asociada al compromiso.

**Aceptación:** una recurrencia no se contabiliza como gasto pagado hasta registrar o confirmar el pago. Si ya existe una transacción, debe poder asociarse al compromiso sin duplicarla.

## RF-007 — Dashboard

Mostrar ingresos recibidos del período, gastos pagados, compromisos pendientes, gastos fijos y variables, balance, dinero disponible estimado, distribución por categoría y próximos vencimientos.

Permitir cambiar el período de consulta.

## RF-008 — Estadísticas y reportes

Mostrar resumen mensual y anual, comparación entre períodos, gastos e ingresos por categoría, evolución y principales categorías de consumo.

Los reportes de movimientos reales se basarán en transacciones confirmadas. Los compromisos futuros se presentarán por separado.

## RF-009 — Presupuestos

Permitir crear presupuestos por período y categoría, modificar límites, consultar consumo y mostrar porcentaje utilizado y saldo presupuestario.

Ejemplo de aceptación: presupuesto de alimentación de $200.000 y consumo confirmado de $150.000 deben mostrar $50.000 restantes.

## RF-010 — Objetivos de ahorro

Permitir crear, editar y completar metas. Campos: nombre, monto objetivo, fecha deseada, ahorro acumulado y cuenta asociada opcional.

Los aportes entre cuentas propias no deben contabilizarse como gastos de consumo.

## RF-011 — Asistente Eco

Eco participará en onboarding, registro y organización. Podrá guiar preguntas, ayudar a crear movimientos, sugerir categorías, recordar vencimientos e informar compromisos.

## RF-012 — Asistente Saurio

Saurio analizará datos disponibles, identificará categorías de mayor consumo, comparará períodos y sugerirá oportunidades de ahorro.

Las recomendaciones deben basarse en información existente, distinguir datos confirmados de estimaciones y no presentar estimaciones como garantías.

## RF-013 — Detección automática de movimientos

Se evaluará la detección mediante fuentes autorizadas, como notificaciones compatibles en Android y correos electrónicos autorizados. La disponibilidad en iOS deberá investigarse y no se asumirá equivalencia con Android.

Flujo propuesto: detectar candidato, extraer datos, clasificar, revisar duplicados y solicitar confirmación cuando exista incertidumbre.

## RF-014 — Calendario financiero

Mostrar vencimientos, gastos recurrentes, ingresos esperados, recordatorios y movimientos históricos.

## RF-015 — Configuración y privacidad

Permitir administrar perfil, moneda, preferencias, categorías, cuentas, notificaciones, permisos, sincronización y eliminación de datos.

---

## Reglas transversales de aceptación

- No confundir compromisos presupuestados con transacciones pagadas.
- No contabilizar transferencias propias como ingreso o gasto.
- Evitar duplicaciones entre registros manuales y automáticos.
- Mantener la información local disponible sin conexión.
- Validar los cálculos financieros con pruebas unitarias.
- Conservar trazabilidad de las modificaciones relevantes.
