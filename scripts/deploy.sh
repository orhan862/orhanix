#!/usr/bin/env bash
# deploy.sh — devuelve la configuración del repo al sistema.
#
#   ./scripts/deploy.sh --dry     enseña qué se sobrescribiría (haz esto primero)
#   ./scripts/deploy.sh           copia todo, guardando antes lo que había
#   ./scripts/deploy.sh hyprland terminals    sólo esas secciones
#
# Lo que ya existe en $HOME se mueve a ~/.config-backup-<fecha>/ antes de
# sobrescribirlo, así que nunca se pierde nada por lanzar esto sin pensar.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$REPO/scripts/manifest.tsv"
BACKUP="$HOME/.config-backup-$(date '+%Y%m%d-%H%M%S')"
DRY=0
FILTERS=()

for arg in "$@"; do
  case "$arg" in
    --dry|-n) DRY=1 ;;
    -*) echo "opción desconocida: $arg" >&2; exit 2 ;;
    *) FILTERS+=("$arg") ;;
  esac
done

rojo=$'\e[1;38;2;225;24;53m'; gris=$'\e[38;2;158;127;132m'; ama=$'\e[38;2;249;226;175m'; fin=$'\e[0m'
log()  { printf '%s»%s %s\n' "$rojo" "$fin" "$*"; }
warn() { printf '%s!%s %s\n' "$ama" "$fin" "$*"; }
skip() { printf '%s·%s %s\n' "$gris" "$fin" "$gris$*$fin"; }

matches() { # ¿la entrada está en las secciones pedidas?
  (( ${#FILTERS[@]} == 0 )) && return 0
  local p="$1" f
  for f in "${FILTERS[@]}"; do [[ "$p" == "$f"/* || "$p" == "$f" ]] && return 0; done
  return 1
}

(( DRY )) && log "modo --dry: no se escribe nada" || log "Instalando en el sistema (copia previa en $BACKUP)"

n_ok=0 n_skip=0 need_sudo=0
while IFS=$'\t' read -r repo_path home_path; do
  [[ -z "${repo_path// }" || "$repo_path" == \#* ]] && continue
  matches "$repo_path" || continue

  src="$REPO/$repo_path"
  [[ "$home_path" == /* ]] && dst="$home_path" || dst="$HOME/$home_path"

  if [[ ! -e "$src" ]]; then skip "no está en el repo: $repo_path"; n_skip=$((n_skip + 1)); continue; fi

  if (( DRY )); then
    printf '  %s -> %s%s\n' "$repo_path" "$dst" "$([[ -e $dst ]] && echo '  (sobrescribe)')"
    n_ok=$((n_ok + 1)); continue
  fi

  # /etc necesita root: se agrupa al final para pedir la contraseña una sola vez.
  if [[ "$dst" == /etc/* ]]; then need_sudo=1; continue; fi

  if [[ -e "$dst" ]]; then
    mkdir -p "$BACKUP/$(dirname "$home_path")"
    cp -a "$dst" "$BACKUP/$home_path"
  fi

  mkdir -p "$(dirname "$dst")"
  if [[ -d "$src" ]]; then
    rsync -a "$src/" "$dst/"
  else
    rsync -a "$src" "$dst"
  fi
  n_ok=$((n_ok + 1))
done < "$MANIFEST"

if (( DRY )); then log "$n_ok entradas se copiarían, $n_skip no están en el repo"; exit 0; fi

# ─── /etc ─────────────────────────────────────────────────────────────────
if (( need_sudo )); then
  warn "Quedan ficheros de /etc (módulos NVIDIA, v4l2loopback, teclado)."
  read -rp "  ¿Copiarlos con sudo? [s/N] " r
  if [[ "$r" =~ ^[sSyY]$ ]]; then
    while IFS=$'\t' read -r repo_path home_path; do
      [[ -z "${repo_path// }" || "$repo_path" == \#* ]] && continue
      [[ "$home_path" == /etc/* ]] || continue
      matches "$repo_path" || continue
      [[ -e "$REPO/$repo_path" ]] || continue
      sudo install -Dm644 "$REPO/$repo_path" "$home_path"
      echo "  $home_path"
    done < "$MANIFEST"
  else
    skip "/etc sin tocar"
  fi
fi

# ─── Fuentes ──────────────────────────────────────────────────────────────
if [[ -d "$REPO/fonts/local" ]]; then
  log "Refrescando la caché de fuentes"
  fc-cache -f >/dev/null 2>&1 || true
fi

log "$n_ok entradas instaladas"
cat <<EOF

Falta a mano (a propósito, ver docs/INSTALACION.md):
  · paquetes            packages/pacman-explicit.txt, pacman-aur.txt, flatpak.txt
  · temas descargados   packages/temas-externos.md  (iconos, cursores, aurorae)
  · moonlit-settings    se recompila, no va binario en el repo
  · claves de emisión   streaming/obs tiene PON-AQUI-TU-CLAVE en su sitio
  · cerrar sesión       KDE y quickshell releen su config al arrancar
EOF
