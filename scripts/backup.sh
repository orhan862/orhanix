#!/usr/bin/env bash
# backup.sh — trae al repo el estado actual del sistema.
#
#   ./scripts/backup.sh          copia todo lo del manifiesto + listas de paquetes
#   ./scripts/backup.sh --dry    enseña lo que haría sin tocar nada
#
# Es idempotente: se puede lanzar tantas veces como quieras. Después basta con
# `git diff` para ver qué has cambiado en el escritorio desde la última vez.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$REPO/scripts/manifest.tsv"
DRY=0
[[ "${1:-}" == "--dry" || "${1:-}" == "-n" ]] && DRY=1

rojo=$'\e[1;38;2;225;24;53m'; gris=$'\e[38;2;158;127;132m'; fin=$'\e[0m'
log()  { printf '%s»%s %s\n' "$rojo" "$fin" "$*"; }
skip() { printf '%s·%s %s\n' "$gris" "$fin" "$gris$*$fin"; }

# Basura que nunca entra al repo: backups míos, cachés, binarios gordos y
# el symlink de claude (apunta a una versión concreta, no sirve en otra máquina).
EXCLUDES=(
  --exclude='*.bak'          --exclude='*.bak.*'        --exclude='*.old'
  --exclude='*~'             --exclude='*.orig'
  --exclude='*.pre-*'        --exclude='*.save.*'       --exclude='*.tbcache'      --exclude='*.ini.??????'
  --exclude='.git'           --exclude='__pycache__'
  --exclude='backups/'       --exclude='logs/'          --exclude='crashes/'
  --exclude='profiler_data/' --exclude='plugin_config/'
  --exclude='moonlit-settings'   # 35 MB de binario Go; se recompila (docs/PROGRAMAS.md)
  --exclude='claude'             # symlink a ~/.local/share/claude/versions/*
  --exclude='fish_variables'     # estado volátil de fish, no configuración
)

copy() { # copy <origen> <destino-en-repo>
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -d "$src" ]]; then
    rsync -a --delete --delete-excluded "${EXCLUDES[@]}" "$src/" "$dst/"
  else
    rsync -a "$src" "$dst"
  fi
}

# ─── 1. Ficheros del manifiesto ───────────────────────────────────────────
log "Copiando configuración según el manifiesto"
n_ok=0 n_skip=0
while IFS=$'\t' read -r repo_path home_path; do
  [[ -z "${repo_path// }" || "$repo_path" == \#* ]] && continue
  [[ "$home_path" == /* ]] && src="$home_path" || src="$HOME/$home_path"
  if [[ ! -e "$src" ]]; then skip "no existe: $home_path"; n_skip=$((n_skip + 1)); continue; fi
  if (( DRY )); then
    echo "  $home_path -> $repo_path"
  else
    copy "$src" "$REPO/$repo_path"
  fi
  n_ok=$((n_ok + 1))
done < "$MANIFEST"
log "$n_ok entradas copiadas, $n_skip saltadas"

if (( DRY )); then log "modo --dry: no se ha escrito nada"; exit 0; fi

# ─── 2. Limpiar secretos de OBS ───────────────────────────────────────────
# Las claves de emisión de YouTube/Twitch/TikTok y los tokens de los widgets
# viven dentro de la config de OBS. Aquí se sustituyen por marcadores para que
# el repo se pueda publicar sin regalar las llaves del canal.
log "Limpiando claves de emisión y tokens de OBS"
python3 - "$REPO/streaming/obs" <<'PY'
import json, pathlib, re, sys

root = pathlib.Path(sys.argv[1])
if not root.exists():
    sys.exit(0)

PLACEHOLDER = "PON-AQUI-TU-CLAVE"
touched = []

def scrub_json(path, fn):
    try:
        raw = path.read_text(encoding="utf-8-sig")
        data = json.loads(raw)
    except Exception:
        return
    if fn(data):
        path.write_text(json.dumps(data, indent=4, ensure_ascii=False), encoding="utf-8")
        touched.append(path.name)

def scrub_service(d):
    s = d.get("settings", {})
    if s.get("key"):
        s["key"] = PLACEHOLDER
        return True
    return False

def scrub_multirtmp(d):
    hit = False
    for t in d.get("targets", []):
        for k in ("key", "stream_key"):
            if t.get(k):
                t[k] = PLACEHOLDER
                hit = True
    return hit

# tokens que van pegados en URLs de fuentes navegador (DonationAlerts, StreamElements,
# Social Stream Ninja...): se recortan sin romper el JSON de la escena.
TOKEN_RE = re.compile(r'((?:token|session|api_key|apikey)=)[A-Za-z0-9_\-]{8,}')

for p in root.rglob("service.json"):
    scrub_json(p, scrub_service)
for p in root.rglob("obs-multi-rtmp.json"):
    scrub_json(p, scrub_multirtmp)
for p in root.rglob("*.json"):
    txt = p.read_text(encoding="utf-8-sig", errors="ignore")
    new = TOKEN_RE.sub(r"\1" + PLACEHOLDER, txt)
    if new != txt:
        p.write_text(new, encoding="utf-8")
        touched.append(p.name)

print("  limpiados: " + (", ".join(sorted(set(touched))) if touched else "nada que limpiar"))
PY

# ─── 3. Listas de paquetes ────────────────────────────────────────────────
log "Generando listas de paquetes"
pk="$REPO/packages"
mkdir -p "$pk"

{
  echo "# Paquetes instalados a mano desde los repos (pacman -Qqen)"
  echo "# Restaurar:  sudo pacman -S --needed - < pacman-explicit.txt"
  echo "# Generado: $(date '+%Y-%m-%d')"
  pacman -Qqen
} > "$pk/pacman-explicit.txt"

{
  echo "# Paquetes de AUR / externos (pacman -Qqem)"
  echo "# Restaurar:  paru -S --needed - < pacman-aur.txt"
  echo "# Generado: $(date '+%Y-%m-%d')"
  pacman -Qqem
} > "$pk/pacman-aur.txt"

{
  echo "# Todo lo instalado con versión, sólo como referencia para comparar."
  echo "# Generado: $(date '+%Y-%m-%d')"
  pacman -Q
} > "$pk/pacman-todo-con-versiones.txt"

if command -v flatpak >/dev/null; then
  {
    echo "# Flatpaks (aplicaciones)"
    echo "# Restaurar:  xargs -a flatpak.txt flatpak install -y flathub"
    echo "# Generado: $(date '+%Y-%m-%d')"
    flatpak list --app --columns=application | tail -n +1
  } > "$pk/flatpak.txt"
fi

# ─── 4. Servicios activados ───────────────────────────────────────────────
{
  echo "# Unidades systemd habilitadas — para reactivarlas a mano tras reinstalar."
  echo "# Generado: $(date '+%Y-%m-%d')"
  echo
  echo "## sistema"
  systemctl list-unit-files --state=enabled --no-pager --no-legend 2>/dev/null | awk '{print $1}'
  echo
  echo "## usuario"
  systemctl --user list-unit-files --state=enabled --no-pager --no-legend 2>/dev/null | awk '{print $1}'
} > "$pk/servicios-systemd.txt"

# ─── 5. Instantánea del hardware ──────────────────────────────────────────
if command -v fastfetch >/dev/null; then
  fastfetch --logo none --pipe true > "$REPO/docs/sistema-actual.txt" 2>/dev/null || true
fi

log "Listo. Revisa los cambios con:  git -C $REPO status"
