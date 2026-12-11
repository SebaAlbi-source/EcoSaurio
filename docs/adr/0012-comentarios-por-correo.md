# 0012 — Comentarios de las personas por correo

**Estado:** Aprobada (2026-12-11, pedido del propietario para la fase de
prueba; canal elegido: correo)

## Contexto
Antes del MVP 2 el propietario hará una fase de prueba con otras personas y
necesita recibir sus ideas, propuestas de cambio y reportes de errores. El
MVP 1 no tiene servidor ni cuenta, y la app no se conecta a internet.

## Decisión
- Ajustes tiene «Enviar comentarios». La persona elige el tipo (Idea,
  Propuesta de cambio o Error) y escribe hasta 2000 caracteres.
- La app arma un enlace `mailto:` hacia la dirección de `feedbackEmail`
  (`lib/core/app_info.dart`) y abre la app de correo del teléfono. El asunto
  lleva la versión y el tipo; el cuerpo agrega la versión de la app y la del
  sistema. Nada se envía hasta que la persona toca Enviar en su correo.
- El mensaje no incluye datos financieros ni archivos.
- Si no hay app de correo, el texto se copia al portapapeles y se muestra la
  dirección para enviarlo a mano.
- La política de privacidad tiene una sección «Comentarios».

## Alternativas descartadas
- Formulario web o servicio externo: obliga a la app a conectarse a internet
  y a sumar un tercero que recibe datos; contradice el MVP 1.
- Enviar desde un servidor propio: no existe hasta el MVP 2.

## Dependencias nuevas
| Paquete | Para qué | Por qué este |
| --- | --- | --- |
| `url_launcher` | Abrir el enlace `mailto:` en la app de correo | Paquete oficial del equipo de Flutter; no pide permisos. En Android 11+ requiere declarar la consulta `SENDTO`/`mailto` en el manifiesto |

## Consecuencias
- La dirección de destino queda dentro de la app y del repositorio. Conviene
  una dirección creada solo para esto.
- En el MVP 2 se puede reemplazar por un envío propio sin cambiar la pantalla.
