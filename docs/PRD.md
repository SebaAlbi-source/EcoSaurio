# ECOSAURIO — Product Requirements Document

**Código:** ECO-DOC-001  
**Versión:** 0.3  
**Estado:** Borrador de producto para revisión  
**Etapa:** Sprint 0 — Discovery  
**Plataformas objetivo:** Android e iOS  
**Moneda inicial:** Peso chileno (CLP)  
**Modelo de negocio:** Gratuito

## 1. Visión del producto

Ecosaurio es una aplicación móvil de finanzas personales dirigida al público general. Busca ayudar a las personas a registrar, organizar y analizar sus ingresos y gastos mediante una experiencia sencilla, visual, amigable y educativa.

La aplicación tendrá dos mascotas con responsabilidades complementarias:

- **Eco:** acompaña al usuario en el registro y organización de ingresos, gastos y compromisos mensuales.
- **Saurio:** analiza la información financiera disponible, explica los resultados e identifica oportunidades de ahorro o dinero que podría destinarse a gustos personales.

La aplicación no debe hacer sentir culpable al usuario por sus decisiones de consumo. Su propósito es enseñar y ayudar a tomar decisiones informadas.

## 2. Decisiones de producto confirmadas

| Área | Decisión |
|---|---|
| Público objetivo | Público general |
| Plataformas | Android e iOS |
| Moneda inicial | CLP |
| Registro de movimientos | Manual y automático, según viabilidad por plataforma |
| Cuentas | Múltiples cuentas |
| Modalidad | Uso local o mediante cuenta |
| Sincronización | Nube para usuarios registrados |
| Tarjetas de crédito | Fuera del MVP inicial |
| Modelo de negocio | Gratuito |
| Estilo visual | Amigable |
| Personajes | Eco y Saurio, respetando las referencias originales |

## 3. Objetivos del MVP

1. Permitir uso local o con cuenta.
2. Guiar al usuario en una configuración financiera inicial.
3. Registrar ingresos y gastos.
4. Administrar múltiples cuentas.
5. Configurar gastos recurrentes y compromisos.
6. Mostrar un dashboard mensual.
7. Presentar estadísticas básicas.
8. Permitir presupuestos y objetivos de ahorro.
9. Incorporar a Eco en los flujos de registro y organización.
10. Incorporar a Saurio en los flujos de análisis y educación financiera.
11. Mantener las operaciones principales disponibles sin conexión.
12. Sincronizar los datos de usuarios registrados.

## 4. Onboarding financiero

Eco deberá guiar al usuario para construir una primera fotografía de sus finanzas.

### Ingresos
Preguntar por sueldo, ingresos adicionales, trabajos independientes u otras fuentes. Para cada ingreso se podrá registrar nombre, monto, frecuencia, fecha estimada de recepción y cuenta de destino.

### Gastos y compromisos
Preguntar por gastos habituales, incluyendo:

- Vivienda: arriendo, dividendo, gastos comunes, estacionamiento.
- Servicios: agua, electricidad, gas, internet, telefonía.
- Alimentación: supermercado, feria, delivery y comidas fuera del hogar.
- Transporte: combustible, transporte público, TAG, peajes y estacionamiento.
- Suscripciones: plataformas de streaming, música, almacenamiento y aplicaciones.
- Mascotas: alimento, veterinario, medicamentos y accesorios.
- Salud: consultas, medicamentos y seguros.
- Finanzas: créditos, préstamos y otros compromisos.
- Otros: gimnasio, educación, vestuario, entretenimiento y gastos personales.

Para cada compromiso, cuando corresponda, permitir nombre, categoría, monto estimado, frecuencia, fecha de vencimiento, cuenta prevista y estado.

El usuario podrá omitir preguntas, agregar categorías propias y completar los datos posteriormente.

### Resultado
Mostrar ingresos estimados, gastos fijos y variables estimados, compromisos mensuales, próximos vencimientos y diferencia entre ingresos y compromisos.

**Regla esencial:** un gasto declarado en el onboarding es un compromiso o estimación, no un gasto efectivamente pagado. Debe mantenerse separado de las transacciones reales.

## 5. Módulos funcionales del MVP

1. **Onboarding:** bienvenida, perfil financiero, ingresos y gastos habituales.
2. **Cuentas:** alta, edición, desactivación, saldo inicial, consulta de saldos y transferencias propias.
3. **Movimientos:** ingresos, gastos, categorías, historial, edición, eliminación y recurrencias.
4. **Dashboard:** ingresos, gastos realizados, compromisos pendientes, balance y dinero disponible estimado.
5. **Presupuestos y ahorro:** límites por categoría y objetivos de ahorro.
6. **Eco y Saurio:** mensajes contextuales, asistencia de registro, análisis y consejos.

La detección automática de movimientos se contempla como evolución del producto y debe analizarse por separado para Android e iOS, ya que las plataformas tienen capacidades y restricciones diferentes. No asumir que ambas permiten el mismo acceso a notificaciones de otras aplicaciones.

## 6. Dinero disponible

El producto debe diferenciar claramente:

- Saldo actual de las cuentas.
- Ingresos recibidos.
- Gastos efectivamente pagados.
- Compromisos pendientes.
- Dinero disponible estimado.

La regla inicial acordada es calcular el dinero disponible a partir de los ingresos, descontando gastos reales y compromisos pendientes, teniendo en cuenta saldos iniciales y evitando descontar dos veces movimientos ya pagados.

La definición matemática final y los casos límite deberán cerrarse en `BUSINESS_RULES.md` antes de implementar cálculos.

## 7. Estadísticas

Mostrar resúmenes mensuales y anuales, gastos por categoría, evolución de ingresos y gastos, comparaciones entre períodos y principales categorías de consumo.

Las estadísticas de gastos reales deben basarse en transacciones confirmadas. Los compromisos futuros deben mostrarse separadamente.

## 8. Alcance excluido inicialmente

- Administración completa de tarjetas de crédito.
- Facturación y ciclos de tarjetas.
- Compras en cuotas.
- Integraciones bancarias directas.
- Automatización avanzada de notificaciones y correos.
- Asistente conversacional basado en IA.
- Predicción avanzada de gastos.

Estos elementos podrán evaluarse para versiones posteriores.

## 9. Requisitos no funcionales

- Protección de datos personales y financieros.
- Almacenamiento local seguro y sincronización confiable.
- Funcionamiento offline de las operaciones locales.
- Integridad de datos y prevención de duplicados.
- Interfaz accesible y adaptable a distintos tamaños de pantalla.
- Cálculos monetarios exactos, sin errores de precisión de punto flotante.
- Pruebas automatizadas para reglas financieras críticas.

## 10. Criterios generales de aceptación del MVP

Un usuario debe poder iniciar en modo local o crear una cuenta, completar su perfil financiero, administrar varias cuentas, registrar ingresos y gastos, configurar compromisos recurrentes, consultar saldos y estadísticas, crear presupuestos y metas, y conservar sus datos sin conexión. La sincronización no debe duplicar ni perder movimientos.

## 11. Pendientes de Discovery

- Arquitectura multiplataforma definitiva.
- Modelo de sincronización y resolución de conflictos.
- Reglas matemáticas completas del dinero disponible.
- Tratamiento de ingresos y gastos variables.
- Transferencias, saldos iniciales y ajustes.
- Cuentas compartidas y gastos compartidos.
- Diseño definitivo de pantallas.
- Alcance de recordatorios y calendario.
- Viabilidad y diseño de automatización por plataforma.
- Política de respaldo, exportación y eliminación de datos.

## 12. Decisiones de Sprint 0 (2026-12-08)

| Tema | Decisión |
| --- | --- |
| Arquitectura | Flutter, Drift, Riverpod, go_router y paquete `finance_core`. Ver `ARCHITECTURE.md` |
| Alcance | **MVP 1:** app local completa, sin registro ni internet. **MVP 2:** cuenta y sincronización con Supabase |
| Registro automático | Fuera del MVP. Todo movimiento guarda su origen; los detectados requieren confirmación |
| Personajes | Pixel art desde las hojas de sprites oficiales |
| Privacidad | Exportación y eliminación de datos desde el MVP 1 |
| Dinero disponible | No se implementa hasta documentar y aprobar la fórmula |
| Sincronización | Ningún conflicto puede perder información financiera en silencio |

Con esto, los objetivos 1 y 12 de la sección 3 pasan al MVP 2, y la
"arquitectura multiplataforma definitiva" de la sección 11 queda resuelta.
