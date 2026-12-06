#!/data/data/com.termux/files/usr/bin/bash
set -e

ROOT="$(cd "$(dirname "$0")" && pwd -P)"
echo "NoxVeil Stickers - instalación del soporte para enlaces"

if [ -n "$PREFIX" ] && [ -x "$PREFIX/bin/pkg" ]; then
  # En versiones recientes de Termux, pip se distribuye en un paquete separado.
  pkg install -y python python-pip || exit 1
fi

if ! command -v python >/dev/null 2>&1; then
  echo "No se encontró Python. Instálalo y vuelve a ejecutar este archivo."
  exit 1
fi

VENV="$ROOT/.venv"
echo "Preparando entorno Python local..."
python -m venv "$VENV" || {
  echo "No se pudo crear el entorno Python. En Termux ejecuta: pkg install -y python"
  exit 1
}

PYTHON="$VENV/bin/python"
if ! "$PYTHON" -m pip --version >/dev/null 2>&1; then
  "$PYTHON" -m ensurepip --upgrade || {
    echo "No se pudo preparar pip dentro del entorno."
    exit 1
  }
fi

echo "Instalando yt-dlp (TikTok, YouTube, Pinterest, Facebook y X)..."
echo "Instalando Instaloader (Instagram)..."
"$PYTHON" -m pip install --upgrade yt-dlp instaloader || {
  echo "Falló la instalación. Comprueba tu conexión a Internet y vuelve a intentarlo."
  exit 1
}

if [ ! -x "$VENV/bin/yt-dlp" ] || [ ! -x "$VENV/bin/instaloader" ]; then
  echo "La instalación terminó, pero no se encontraron los ejecutables."
  exit 1
fi

echo ""
echo "Listo: NoxVeil ya tiene soporte para crear stickers desde enlaces."
echo "TikTok, YouTube, Pinterest, Facebook y X: yt-dlp"
echo "Instagram: Instaloader"
echo "Los enlaces deben ser públicos y accesibles."
