const { stickerSeconds } = require('../config/settings');

const USER_MENU = [
  '╭─「 *NOXVEIL STICKERS* 」',
  '╰─ _Tu creador de stickers con sonido_',
  '',
  '*CREAR STICKERS*',
  '› *#s* — Imagen o video enviado/citado → sticker normal.',
  '› *#s <link>* — TikTok, YouTube, Pinterest, Instagram, Facebook o X → sticker sin sonido.',
  '› *#s+a* — Video enviado/citado → sticker con sonido.',
  '› *#s+a <link>* — Descarga ese video y crea un sticker con sonido.',
  '› *#s <link> completo* — Video sin recortar.',
  '',
  '*EDITAR Y CONVERTIR*',
  '› *#toimg* — Sticker a imagen.',
  '› *#tomp4* — Sticker animado a video.',
  '› *#recortar* — Recortar video (barras/blur).',
  '› *#s-name "paquete" "autor"* — Cambiar nombre y autor.',
  '',
  '_Plataformas: TikTok · YouTube · Pinterest · Instagram · Facebook · X_',
  '_Los enlaces deben ser públicos y accesibles. Instagram requiere Instaloader; los demás enlaces usan yt-dlp._',
  '',
  '*¿CÓMO USARLO?*',
  'Envía el comando junto a una foto o video, o responde al archivo con el comando.'
];
const handler = async (message, sock, reply, isGroup, body, owner = false) => {
  const lines = [...USER_MENU, '', `_Duración máxima del sticker de video: ${stickerSeconds(owner)} s._`];
  if (owner) lines.push('', '_Menú para el dueño:_ `#menu-owner`');
  await reply(`\n${lines.join('\n')}`);
};
module.exports = { command: '#menu', aliases: ['#ayuda', '#help', '#comandos'], handler };
