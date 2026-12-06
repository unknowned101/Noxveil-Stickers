# NoxVeil Stickers

Bot de WhatsApp para crear stickers de imágenes, GIF, videos y videos con sonido. Funciona en Termux (Android) y PC con Node.js 20+ y FFmpeg.

Este proyecto está basado en [opgbl/BotStickers](https://github.com/opgbl/BotStickers). Conserva la licencia MIT y los avisos de copyright del proyecto de referencia.

## Comandos de stickers

| Comando | Función |
| --- | --- |
| `#menu` | Muestra los comandos |
| `#s` | Crea un sticker desde una imagen, GIF o video enviado o citado |
| `#s <link>` | Descarga un enlace compatible y crea un sticker sin sonido |
| `#s+a` | Crea un sticker de video con sonido, respondiendo al video o enviándolo junto al comando |
| `#s+a <link>` | Descarga ese video y crea un sticker conservando su sonido |
| `#toimg` | Convierte un sticker a imagen |
| `#tomp4` | Convierte un sticker animado a video |
| `#recortar` | Recorta un video (barras, blur o cuadrado) |
| `#s-name "paquete" "autor"` | Cambia el nombre y autor del sticker |

Enlaces compatibles: TikTok, YouTube (videos y Shorts), Pinterest, Instagram (publicaciones y reels públicos), Facebook y X. La disponibilidad depende de que la publicación sea pública y de los cambios de cada plataforma.

- `#s <link>`: sticker normal, sin audio.
- `#s+a <link>`: sticker de video con el audio del mismo enlace.
- Para un video enviado al chat, responde al video con `#s+a` o envía el video junto al comando.

## Instalación en Termux

Instala Termux desde una fuente confiable y ejecuta:

```bash
pkg update -y && pkg upgrade -y
pkg install -y git
git clone https://github.com/unknowned101/Noxveil-Stickers.git ~/NoxVeil-Stickers
cd ~/NoxVeil-Stickers
```

Elige **una** modalidad:

### 1. Bot básico (sin descarga de enlaces)

```bash
cd ~/NoxVeil-Stickers && bash start.sh
```

### 2. Bot completo (con descarga desde enlaces)

```bash
cd ~/NoxVeil-Stickers && bash start.sh --links
```

La modalidad completa instala yt-dlp e Instaloader dentro de un entorno Python local del proyecto. yt-dlp gestiona TikTok, YouTube, Pinterest, Facebook y X; Instaloader gestiona Instagram. No hace falta instalar esos programas manualmente ni de forma global.

También puedes instalar el soporte para enlaces después, desde el menú de control con la opción 5, o con:

```bash
cd ~/NoxVeil-Stickers && bash manage.sh links
```

## Vincular WhatsApp por primera vez

Cuando no existe una sesión guardada, el bot muestra:

1. Vincular mediante código.
2. Vincular mediante QR.

Si eliges código, introduce el número de WhatsApp que vas a vincular con código de país, sin espacios. Si eliges QR, escanéalo desde WhatsApp > Dispositivos vinculados > Vincular un dispositivo. Después introduce tu número personal para que el bot te reconozca como dueño. Puedes dejarlo vacío si no deseas registrar un dueño.

No compartas el código, el QR ni la carpeta `baileys_auth_info`. Esa carpeta contiene las credenciales privadas de la sesión.

En las nuevas vinculaciones, el dispositivo se identificará como **Chrome (NoxVeil Bot)**. Si WhatsApp ya muestra una sesión anterior como Chrome (Ubuntu), elimina esa sesión desde Dispositivos vinculados y vuelve a vincular el bot para que se actualice el nombre.

## Activar, detener y administrar el bot

**Importante:** cada vez que abras una sesión nueva de Termux, puedes ejecutar los comandos desde cualquier carpeta usando el prefijo `cd ~/NoxVeil-Stickers &&`. No hace falta entrar manualmente a la carpeta primero.

Abre el menú de administración:

```bash
cd ~/NoxVeil-Stickers && bash manage.sh
```

El menú permite:

1. Activar / iniciar el bot.
2. Detener el bot.
3. Reiniciar el bot.
4. Consultar el estado.
5. Instalar soporte para enlaces.
6. Eliminar la instalación local del teléfono.
7. Ver el registro.
8. Buscar actualizaciones.
8. Buscar actualizaciones y confirmar si quieres instalarlas.

Comandos directos (también funcionan desde una sesión nueva de Termux):

```bash
cd ~/NoxVeil-Stickers && bash manage.sh start
cd ~/NoxVeil-Stickers && bash manage.sh stop
cd ~/NoxVeil-Stickers && bash manage.sh restart
cd ~/NoxVeil-Stickers && bash manage.sh status
cd ~/NoxVeil-Stickers && bash manage.sh links
cd ~/NoxVeil-Stickers && bash manage.sh logs
cd ~/NoxVeil-Stickers && bash manage.sh update
cd ~/NoxVeil-Stickers && bash manage.sh delete
```

La eliminación borra la carpeta local del teléfono y la sesión guardada ahí; no borra el repositorio de GitHub. Para revocar el dispositivo vinculado, entra en WhatsApp > Dispositivos vinculados y cierra esa sesión.

## Buscar e instalar actualizaciones

Ejecuta el comprobador desde cualquier sesión de Termux:

```bash
cd ~/NoxVeil-Stickers && bash manage.sh update
```

NoxVeil consulta GitHub y primero informa si no hay novedades o si hay commits nuevos. Si hay actualizaciones, muestra los commits y pregunta si quieres instalarlas. Si respondes `s`, detiene el bot si estaba activo, descarga los cambios, actualiza las dependencias de Node.js cuando cambian y vuelve a iniciar el bot. Si respondes `n` o presionas Enter, no modifica nada. Si Git necesita sobrescribir cambios locales, aborta sin descartarlos y muestra cómo revisarlos. Si el bot estaba detenido, permanece detenido.

## Requisitos

- Node.js 20 o superior.
- FFmpeg con soporte para libwebp.
- Para enlaces: yt-dlp e Instaloader (se instalan con `--links`).
- Conexión a Internet.

## Aviso

Este bot usa una biblioteca de terceros para conectarse a WhatsApp. Las automatizaciones no oficiales pueden no estar permitidas por los términos del servicio y WhatsApp puede restringir cuentas. Evita el spam y utiliza contenido que tengas derecho a descargar y compartir. La descarga desde plataformas externas puede dejar de funcionar cuando cambien sus sistemas.

## Licencia y atribución

Este proyecto conserva la licencia MIT del trabajo original. Consulta [LICENSE](LICENSE) y conserva los avisos de copyright correspondientes. Proyecto de referencia: [opgbl/BotStickers](https://github.com/opgbl/BotStickers).
