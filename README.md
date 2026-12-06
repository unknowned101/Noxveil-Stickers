# NoxVeil Stickers

Bot de WhatsApp para crear stickers estáticos, animados y stickers de video con sonido. Funciona en Termux (Android) y en PC con Node.js y FFmpeg.

> Este proyecto está basado en [opgbl/BotStickers](https://github.com/opgbl/BotStickers). Se conserva la licencia MIT y los avisos de copyright del proyecto original. NoxVeil mantiene sus propias modificaciones y configuración.

## Comandos

| Comando | Función |
| --- | --- |
| `#menu` | Muestra los comandos |
| `#s` | Crea un sticker desde una imagen, GIF o video enviado o citado |
| `#s <link>` | Descarga un enlace compatible y crea un sticker normal, sin audio |
| `#s+a` | Crea un sticker de video con el audio, respondiendo a un video o enviándolo junto al comando |
| `#s+a <link>` | Descarga ese video y crea el sticker conservando su sonido |
| `#toimg` | Convierte un sticker a imagen |
| `#tomp4` | Convierte un sticker animado a video |
| `#recortar` | Recorta un video a formato cuadrado |
| `#s-name "paquete" "autor"` | Cambia el nombre y autor del sticker |

### Enlaces compatibles

TikTok, YouTube (videos y Shorts), Pinterest (pines), Instagram (publicaciones y reels públicos), Facebook y X/Twitter. La disponibilidad depende de que el enlace sea público y de que las herramientas de descarga puedan acceder al contenido.

- `#s <link>`: crea el sticker sin sonido.
- `#s+a <link>`: crea el sticker desde el mismo video, extrayendo y adjuntando su audio.
- Para contenido adjunto en el chat, responde al video con `#s+a` o envía el video junto al comando.

Enlaces: yt-dlp es necesario para TikTok, YouTube, Pinterest, Facebook y X. Instagram utiliza Instaloader. Son herramientas externas y pueden requerir actualizaciones cuando las plataformas cambian.

## Instalación en Termux

Instala Termux desde una fuente confiable (F-Droid o el repositorio oficial de GitHub). Luego ejecuta:

```bash
pkg update -y && pkg upgrade -y
pkg install -y git
git clone https://github.com/unknowned101/Noxveil-Stickers.git ~/NoxVeil-Stickers
cd ~/NoxVeil-Stickers
bash start.sh
```

El instalador comprueba Node.js, FFmpeg y las dependencias del proyecto. Para enlaces, instala las herramientas opcionales:

```bash
pkg install -y python
pip install -U yt-dlp instaloader
```

## Vincular WhatsApp

Al iniciar por primera vez, selecciona vinculación por código o QR. La carpeta `baileys_auth_info` contiene las credenciales privadas de la sesión vinculada. No la compartas, no la subas a GitHub y no envíes códigos de vinculación a otras personas.

## Requisitos

- Node.js 20 o superior.
- FFmpeg con soporte para libwebp.
- Para enlaces: yt-dlp; para Instagram, Instaloader.
- Conexión estable a Internet.

## Aviso

Este bot utiliza una biblioteca de terceros para conectarse a WhatsApp. Las automatizaciones no oficiales pueden no estar permitidas por los términos del servicio y WhatsApp puede restringir cuentas. Úsalo con responsabilidad, sin spam y solo con contenido que tengas derecho a utilizar. No se garantiza compatibilidad permanente con cambios de WhatsApp o de las plataformas de video.

## Licencia y atribución

Este proyecto mantiene la licencia MIT del trabajo original. Consulta [LICENSE](LICENSE) y conserva los avisos de copyright correspondientes. Proyecto de referencia: [opgbl/BotStickers](https://github.com/opgbl/BotStickers).
