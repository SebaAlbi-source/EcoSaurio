<!--
  BANNER PRINCIPAL
  Cuando esté listo el banner oficial, guardarlo en: assets/branding/github-banner.png
  e insertar aquí:

  <p align="center">
    <img src="assets/branding/github-banner.png" alt="EcoSaurio - Eco y Saurio" width="100%">
  </p>
-->

<h1 align="center">🦕 EcoSaurio</h1>

<p align="center">
  <strong>¡Organiza tu dinero, descubre tus dinoahorros y date tus dinolujos!</strong>
</p>

<p align="center">
  Una forma más amigable, sencilla y entretenida de gestionar tus finanzas personales.
</p>

## 🌱 ¿Qué es EcoSaurio?

EcoSaurio es una aplicación gratuita de gestión de finanzas personales que busca
ayudar a las personas a organizar su dinero, comprender sus hábitos de consumo y
tomar mejores decisiones financieras.

La idea es hacer que administrar el dinero no sea una tarea aburrida, complicada
ni intimidante. Queremos transformar esa experiencia en algo más cercano,
intuitivo y entretenido, acompañando al usuario durante su recorrido financiero.

Para eso contamos con dos compañeros muy especiales:

- 🦕 **Eco**: nuestro dinosaurio organizado. Te ayuda a registrar y organizar tus
  ingresos, gastos, cuentas y compromisos financieros.
- 🦖 **Saurio**: nuestro dinosaurio analítico. Te ayuda a comprender tus gastos,
  identificar oportunidades de ahorro y descubrir cuánto dinero podrías destinar
  a tus gustos personales.

Juntos buscan ayudarte a encontrar un equilibrio entre organizar tu dinero,
ahorrar y disfrutarlo.

Porque administrar tus finanzas no significa dejar de darte gustos. ¡Significa
encontrar la manera de disfrutar tus **dinolujos** sin descuidar tu bolsillo!

## ✨ Funcionalidades

> 🚧 **EcoSaurio se encuentra en desarrollo.** Estas son las funcionalidades
> contempladas para el proyecto; todavía no están todas disponibles.

### 💰 Gestión financiera

- Registro y administración de múltiples cuentas.
- Registro de ingresos y gastos.
- Gestión de gastos y compromisos recurrentes.
- Visualización de saldos y dinero disponible.
- Organización de movimientos por categorías.
- Historial de movimientos financieros.

### 📊 Análisis y planificación

- Dashboard con un resumen de tu situación financiera.
- Estadísticas y gráficos de ingresos y gastos.
- Identificación de hábitos y patrones de consumo.
- Presupuestos y límites de gastos.
- Creación y seguimiento de metas de ahorro.
- Análisis de oportunidades para ahorrar.

### 🦕 Eco y Saurio

- Mascotas interactivas con personalidades propias.
- Mensajes y recomendaciones según tu actividad financiera.
- Celebración de avances y objetivos cumplidos.
- Consejos para organizar tus finanzas.
- El concepto de **Dinolujos**, para descubrir cuánto podrías destinar a
  disfrutar de tu dinero.

### 🔐 Privacidad y accesibilidad

- Funcionamiento local sin necesidad de crear una cuenta.
- Almacenamiento local cifrado.
- Diseño pensado para ser sencillo, claro y accesible.
- Sincronización entre dispositivos contemplada para una etapa posterior.
- Control sobre tus datos y tu información financiera.

### 📱 Plataformas

- Android.
- iOS.

## 🎨 Nuestra filosofía

En EcoSaurio creemos que las finanzas personales no deberían generar miedo,
culpa ni frustración.

No importa si estás comenzando a organizar tu dinero, si te cuesta mantener un
presupuesto o si simplemente quieres entender mejor en qué estás gastando.

Cada pequeño avance cuenta.

Queremos que EcoSaurio sea una herramienta que acompañe, no que juzgue; que
explique, no que complique; y que ayude a las personas a disfrutar de su dinero
de una manera más consciente.

**¡Un dino paso a la vez!**

## ❤️ Una historia detrás del proyecto

Hola, soy **SebaAlbi**, creador y desarrollador de EcoSaurio.

Esta idea nació hace aproximadamente dos años. Durante mucho tiempo tuve el
proyecto en mente, imaginando cómo podría funcionar, qué características tendría
y cómo Eco y Saurio podrían ayudar a las personas a organizar sus finanzas.

Sin embargo, por diferentes motivos, nunca me atreví a comenzar a desarrollarlo.

Hoy finalmente decidí dar ese paso.

EcoSaurio es un proyecto que significa mucho para mí. No es solamente una
aplicación que quiero programar: es una idea personal que llevaba bastante
tiempo queriendo convertir en realidad.

Mi intención es que sea un proyecto sin fines de lucro, gratuito y pensado para
ayudar a las personas. Quiero construir algo útil, cercano y que pueda seguir
creciendo gracias a las ideas y aportes de quienes quieran formar parte de él.

No pretendo tener todas las respuestas ni desarrollar todo por mi cuenta. Por
eso, cualquier feedback, sugerencia, crítica constructiva o idea que quieran
compartir será más que bienvenida.

Si tienes una idea para una funcionalidad, encuentras un error, quieres proponer
una mejora o simplemente tienes algo que decir sobre el proyecto, ¡me encantaría
escucharte!

Gracias por tomarte el tiempo de conocer EcoSaurio. 💚

— SebaAlbi

## 🤝 ¿Quieres colaborar?

¡Toda ayuda es bienvenida!

Puedes contribuir de distintas maneras:

- Proponiendo nuevas funcionalidades.
- Compartiendo ideas para mejorar la experiencia de usuario.
- Reportando errores o problemas.
- Sugiriendo mejoras de diseño y accesibilidad.
- Colaborando con el desarrollo.
- Compartiendo el proyecto con otras personas.

Si tienes alguna propuesta, puedes abrir un
[Issue](../../issues) en este repositorio o participar en las discusiones del
proyecto.

¡Toda idea puede convertirse en una nueva aventura jurásica!

> Al enviar un aporte (código, diseño o texto), aceptas que se incorpore al
> proyecto bajo los mismos términos de la [licencia](LICENSE).

## 🛠️ Para desarrolladores

Stack: Flutter, Drift (SQLite cifrado), Riverpod, go_router y el paquete de
dominio `finance_core` en Dart puro. La primera etapa (MVP 1) es una app local,
sin registro ni internet; la cuenta y la sincronización llegan en el MVP 2.

### Estructura

```
app/                  App Flutter (Android e iOS)
  lib/app/            Raíz, tema y rutas
  lib/core/           Formato, tema, persistencia cifrada
  lib/features/       Módulos del MVP (uno por carpeta)
  test/               Pruebas unitarias y de widgets
  integration_test/   Pruebas en dispositivo (cifrado)
packages/finance_core Dominio financiero en Dart puro
backend/supabase/     Nube del MVP 2 (vacío por ahora)
assets/               Originales de referencia de Eco, Saurio y la marca
docs/                 Producto, arquitectura, ADR, sprints
tool/                 Scripts de verificación
```

### Requisitos

- Flutter 3.50.2 (fijado en `.fvmrc`; se recomienda [FVM](https://fvm.app)).
- Android Studio con un emulador, para Android.
- macOS con Xcode, para compilar y probar en iOS.

### Primeros pasos

```bash
flutter pub get
(cd packages/finance_core && dart test)
(cd app && flutter test)
(cd app && flutter run)
```

Validación del cifrado en un dispositivo:

```bash
cd app
flutter test integration_test/encryption_test.dart -d <dispositivo>
```

### Ramas e integración continua

- `main`: versiones estables.
- `develop`: integración de lo aprobado.
- `feature/<historia>`: trabajo diario, con PR hacia `develop`.

Cada PR pasa por la integración continua (`.github/workflows/ci.yml`): originales
de los personajes intactos, límites de arquitectura, formato, análisis estático
y pruebas del dominio y de la app.

### Documentación

Empieza por [docs/README.md](docs/README.md) y la hoja de ruta en
[docs/ROADMAP.md](docs/ROADMAP.md). Las reglas permanentes del proyecto están en
[CLAUDE.md](CLAUDE.md).

## 📜 Licencia

Copyright © 2026 SebaAlbi. **Todos los derechos reservados.**

El código es público para que cualquiera pueda conocer el proyecto, pero no es
de código abierto: no está permitido copiarlo, modificarlo, redistribuirlo ni
usarlo sin permiso. Esto incluye a Eco, a Saurio y la marca EcoSaurio. Detalles
en [LICENSE](LICENSE).

---

<p align="center">
  <strong>🦕 Eco &amp; Saurio te esperan. ¡Vamos a organizar este mundo jurásico de las finanzas!</strong>
</p>
