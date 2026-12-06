#!/data/data/com.termux/files/usr/bin/bash
set -u

ROOT="$(cd "$(dirname "$0")" && pwd -P)"
PIDFILE="$ROOT/.noxveil.pid"
LOGDIR="$ROOT/logs"
LOGFILE="$LOGDIR/bot.log"
AUTHFILE="$ROOT/baileys_auth_info/creds.json"

find_bot_pids() {
  local proc pid cwd cmd
  for proc in /proc/[0-9]*; do
    [ -d "$proc" ] || continue
    pid="${proc##*/}"
    cwd="$(readlink "$proc/cwd" 2>/dev/null || true)"
    [ "$cwd" = "$ROOT" ] || continue
    cmd="$(tr '\0' ' ' < "$proc/cmdline" 2>/dev/null || true)"
    case "$cmd" in
      *"$ROOT/start.sh"*|*"node index.js"*) printf '%s\n' "$pid" ;;
    esac
  done
}

is_running() {
  [ -n "$(find_bot_pids | head -n 1)" ]
}

do_status() {
  local pids
  pids="$(find_bot_pids)"
  if [ -n "$pids" ]; then
    echo "Estado: ACTIVO"
    echo "Procesos:"
    printf '%s\n' "$pids"
    echo "Registro: $LOGFILE"
  else
    echo "Estado: DETENIDO"
    rm -f "$PIDFILE"
  fi
}

do_start() {
  if is_running; then
    echo "NoxVeil ya está activo."
    do_status
    return 0
  fi

  if [ ! -s "$AUTHFILE" ]; then
    echo "No hay una sesión de WhatsApp vinculada todavía."
    echo "Se iniciará en primer plano y podrás elegir:"
    echo "  1. Vincular con código"
    echo "  2. Vincular con QR"
    echo "Después podrás introducir el número del dueño."
    echo "Cuando aparezca 'Bot Conectado', usa Ctrl+C para volver al menú."
    bash "$ROOT/start.sh"
    return $?
  fi

  mkdir -p "$LOGDIR"
  nohup bash "$ROOT/start.sh" >> "$LOGFILE" 2>&1 < /dev/null &
  local pid=$!
  echo "$pid" > "$PIDFILE"
  sleep 2

  if kill -0 "$pid" 2>/dev/null || is_running; then
    echo "NoxVeil se inició en segundo plano."
    echo "Usa 'bash manage.sh status' para revisar el estado."
    echo "Usa 'bash manage.sh logs' para ver el registro."
  else
    rm -f "$PIDFILE"
    echo "No se pudo iniciar. Últimas líneas del registro:"
    tail -n 40 "$LOGFILE" 2>/dev/null || true
    return 1
  fi
}

do_stop() {
  local pids pid attempt remaining
  pids="$(find_bot_pids)"
  if [ -z "$pids" ]; then
    rm -f "$PIDFILE"
    command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true
    echo "NoxVeil ya está detenido."
    return 0
  fi

  while IFS= read -r pid; do
    [ -n "$pid" ] && kill -TERM "$pid" 2>/dev/null || true
  done <<EOF
$pids
EOF

  attempt=0
  while [ "$attempt" -lt 8 ]; do
    remaining=""
    for pid in $pids; do
      if kill -0 "$pid" 2>/dev/null; then
        remaining="$remaining $pid"
      fi
    done
    [ -z "$remaining" ] && break
    sleep 1
    attempt=$((attempt + 1))
  done

  for pid in $remaining; do
    kill -KILL "$pid" 2>/dev/null || true
  done

  rm -f "$PIDFILE"
  command -v termux-wake-unlock >/dev/null 2>&1 && termux-wake-unlock || true
  echo "NoxVeil se detuvo."
}

do_links() {
  bash "$ROOT/install-links.sh" || return 1
  if is_running; then
    echo "Reiniciando NoxVeil para cargar los descargadores..."
    do_stop
    do_start
  fi
}

do_update() {
  if [ ! -d "$ROOT/.git" ]; then
    echo "No se encontró el repositorio Git en: $ROOT"
    return 1
  fi
  command -v git >/dev/null 2>&1 || {
    echo "Git no está instalado. En Termux ejecuta: pkg install -y git"
    return 1
  }

  cd "$ROOT" || return 1
  local branch old_head behind ahead answer was_running=0 changed_deps=0
  branch="$(git symbolic-ref --quiet --short HEAD 2>/dev/null)" || {
    echo "No se pudo identificar la rama actual."
    return 1
  }

  echo "Buscando actualizaciones de NoxVeil en GitHub..."
  git fetch --prune origin || {
    echo "No se pudo consultar GitHub. Comprueba tu conexión a Internet."
    return 1
  }

  if ! git show-ref --verify --quiet "refs/remotes/origin/$branch"; then
    echo "No se encontró origin/$branch. No se puede comprobar la actualización."
    return 1
  fi

  if [ -n "$(git status --porcelain)" ]; then
    echo "Hay cambios locales en los archivos del proyecto."
    echo "Por seguridad no voy a sobrescribirlos. Guarda o revisa esos cambios y vuelve a intentar."
    return 1
  fi

  behind="$(git rev-list --count "HEAD..origin/$branch")" || return 1
  ahead="$(git rev-list --count "origin/$branch..HEAD")" || return 1

  if [ "$behind" -eq 0 ] && [ "$ahead" -eq 0 ]; then
    echo "NoxVeil ya está actualizado. No hay nuevas versiones."
    return 0
  fi

  if [ "$behind" -eq 0 ] && [ "$ahead" -gt 0 ]; then
    echo "Esta copia tiene $ahead commit(s) local(es) que no están en GitHub."
    echo "No se actualizará para evitar sobrescribir cambios propios."
    return 1
  fi

  if [ "$ahead" -gt 0 ]; then
    echo "La rama local y GitHub tienen cambios diferentes."
    echo "No haré una actualización automática para evitar perder archivos."
    return 1
  fi

  echo ""
  echo "Hay $behind actualización(es) disponible(s):"
  git --no-pager log --oneline "HEAD..origin/$branch" | head -n 12
  echo ""
  printf "¿Quieres actualizar NoxVeil ahora? [s/N]: "
  read -r answer
  case "$answer" in
    s|S|si|SI|Si|sí|Sí|y|Y|yes|YES) ;;
    *)
      echo "Actualización cancelada. No se modificó el bot."
      return 0
      ;;
  esac

  old_head="$(git rev-parse HEAD)" || return 1
  is_running && was_running=1

  if [ "$was_running" -eq 1 ]; then
    echo "Deteniendo NoxVeil para aplicar la actualización..."
    do_stop
  fi

  if ! git pull --ff-only origin "$branch"; then
    echo "No se pudo completar la actualización. Revisa el estado de Git."
    if [ "$was_running" -eq 1 ]; then
      echo "Intentando volver a iniciar la versión local..."
      do_start
    fi
    return 1
  fi

  if git diff --name-only "$old_head" HEAD | grep -Eq '^(package\.json|package-lock\.json)
  case "$ROOT" in
    "$HOME/NoxVeil-Stickers"|"$HOME/Noxveil-Stickers") ;;
    *)
      echo "Por seguridad, solo se permite eliminar la carpeta NoxVeil-Stickers directamente dentro de HOME."
      echo "Carpeta detectada: $ROOT"
      return 1
      ;;
  esac

  echo "Esto eliminará de este teléfono:"
  echo "- El código descargado de NoxVeil."
  echo "- La sesión local vinculada de WhatsApp."
  echo "- La configuración y los registros locales."
  echo "No elimina el repositorio de GitHub."
  printf "Escribe BORRAR para confirmar: "
  read -r confirm
  [ "$confirm" = "BORRAR" ] || {
    echo "Cancelado."
    return 0
  }

  do_stop
  cd "$HOME" || return 1
  rm -rf -- "$ROOT"
  echo "NoxVeil se eliminó de este teléfono."
  echo "Para desvincular el teléfono de WhatsApp, revisa Dispositivos vinculados desde WhatsApp."
  exit 0
}

do_menu() {
  while true; do
    echo ""
    echo "╭────── NOXVEIL STICKERS ──────"
    echo "  1. Activar / iniciar bot"
    echo "  2. Detener bot"
    echo "  3. Reiniciar bot"
    echo "  4. Ver estado"
    echo "  5. Instalar soporte para enlaces"
    echo "  6. Eliminar bot de este teléfono"
    echo "  7. Ver registro"
    echo "  0. Salir"
    echo "╰─────────────────────────────"
    printf "Selecciona una opción: "
    read -r choice
    case "$choice" in
      1) do_start ;;
      2) do_stop ;;
      3) do_stop; do_start ;;
      4) do_status ;;
      5) do_links ;;
      6) do_delete ;;
      7)
        if [ -f "$LOGFILE" ]; then tail -n 60 -f "$LOGFILE"; else echo "Todavía no hay registro."; fi
        ;;
      0) echo "Listo."; return 0 ;;
      *) echo "Opción no válida." ;;
    esac
  done
}

case "${1:-menu}" in
  start|activar) do_start ;;
  stop|detener) do_stop ;;
  restart|reiniciar) do_stop; do_start ;;
  status|estado) do_status ;;
  links|enlaces) do_links ;;
  delete|eliminar) do_delete ;;
  logs|registro)
    [ -f "$LOGFILE" ] && tail -n 60 -f "$LOGFILE" || echo "Todavía no hay registro."
    ;;
  menu|"") do_menu ;;
  *)
    echo "Uso: bash manage.sh [start|stop|restart|status|links|update|delete|logs]"
    exit 2
    ;;
esac
; then
    changed_deps=1
  fi

  if [ "$changed_deps" -eq 1 ]; then
    echo "Se actualizaron dependencias. Instalando los paquetes de Node.js..."
    npm install --omit=dev --no-audit --no-fund || {
      echo "El código se actualizó, pero falló la instalación de dependencias."
      echo "Revisa tu conexión y ejecuta: cd ~/NoxVeil-Stickers && npm install --omit=dev"
      return 1
    }
  fi

  echo "NoxVeil se actualizó correctamente."
  if [ "$was_running" -eq 1 ]; then
    echo "Iniciando el bot con la nueva versión..."
    do_start
  else
    echo "El bot estaba detenido. Puedes iniciarlo con: cd ~/NoxVeil-Stickers && bash manage.sh start"
  fi
}

do_delete() {
  case "$ROOT" in
    "$HOME/NoxVeil-Stickers"|"$HOME/Noxveil-Stickers") ;;
    *)
      echo "Por seguridad, solo se permite eliminar la carpeta NoxVeil-Stickers directamente dentro de HOME."
      echo "Carpeta detectada: $ROOT"
      return 1
      ;;
  esac

  echo "Esto eliminará de este teléfono:"
  echo "- El código descargado de NoxVeil."
  echo "- La sesión local vinculada de WhatsApp."
  echo "- La configuración y los registros locales."
  echo "No elimina el repositorio de GitHub."
  printf "Escribe BORRAR para confirmar: "
  read -r confirm
  [ "$confirm" = "BORRAR" ] || {
    echo "Cancelado."
    return 0
  }

  do_stop
  cd "$HOME" || return 1
  rm -rf -- "$ROOT"
  echo "NoxVeil se eliminó de este teléfono."
  echo "Para desvincular el teléfono de WhatsApp, revisa Dispositivos vinculados desde WhatsApp."
  exit 0
}

do_menu() {
  while true; do
    echo ""
    echo "╭────── NOXVEIL STICKERS ──────"
    echo "  1. Activar / iniciar bot"
    echo "  2. Detener bot"
    echo "  3. Reiniciar bot"
    echo "  4. Ver estado"
    echo "  5. Instalar soporte para enlaces"
    echo "  6. Eliminar bot de este teléfono"
    echo "  7. Ver registro"
    echo "  0. Salir"
    echo "╰─────────────────────────────"
    printf "Selecciona una opción: "
    read -r choice
    case "$choice" in
      1) do_start ;;
      2) do_stop ;;
      3) do_stop; do_start ;;
      4) do_status ;;
      5) do_links ;;
      6) do_delete ;;
      7)
        if [ -f "$LOGFILE" ]; then tail -n 60 -f "$LOGFILE"; else echo "Todavía no hay registro."; fi
        ;;
      0) echo "Listo."; return 0 ;;
      *) echo "Opción no válida." ;;
    esac
  done
}

case "${1:-menu}" in
  start|activar) do_start ;;
  stop|detener) do_stop ;;
  restart|reiniciar) do_stop; do_start ;;
  status|estado) do_status ;;
  links|enlaces) do_links ;;
  delete|eliminar) do_delete ;;
  logs|registro)
    [ -f "$LOGFILE" ] && tail -n 60 -f "$LOGFILE" || echo "Todavía no hay registro."
    ;;
  menu|"") do_menu ;;
  *)
    echo "Uso: bash manage.sh [start|stop|restart|status|links|delete|logs]"
    exit 2
    ;;
esac
