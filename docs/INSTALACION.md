# Reconstruir el escritorio desde cero

El orden importa. Si se lanza `deploy.sh` antes de tener los paquetes, la mitad
de las configuraciones apuntan a programas que no existen y parece que no
funciona nada.

Tiempo total realista: **una tarde**, contando descargas.

---

## 0. Antes de formatear

Si todavía hay acceso al sistema viejo, lo último que se hace es:

```bash
cd ~/dotfiles
./scripts/backup.sh
git add -A && git commit -m "último respaldo antes de reinstalar"
git push
```

Y aparte, **a mano**, lo que no está en el repo:

- Las claves de emisión de OBS (YouTube / Twitch), del panel de cada plataforma
- `~/.ssh` y `~/.gnupg` si hacen falta
- Perfiles de Firefox y Brave (o iniciar sesión y sincronizar)
- Mundos de Minecraft: `~/.minecraft`, `~/Minecraft`, PrismLauncher
- Partidas: `~/Zomboid`, `~/.local/share/Terraria`, `~/.local/share/Steam/userdata`
- Proyectos de Kdenlive y ficheros `.kra` de Krita en `~/Imágenes`

---

## 1. Sistema base

Instalar **[CachyOS](https://cachyos.org/)** con:

- Escritorio **KDE Plasma**
- Sistema de ficheros **ext4** (no BTRFS — las instantáneas van con rsync)
- Gestor de arranque **Limine**

Después:

```bash
sudo pacman -Syu
sudo chwd -a            # detectar y poner los drivers de esta máquina
```

## 2. Paquetes

```bash
cd ~/dotfiles

# de los repos
sudo pacman -S --needed - < packages/pacman-explicit.txt

# de AUR (paru viene ya en CachyOS)
paru -S --needed - < packages/pacman-aur.txt

# flatpaks
xargs -a packages/flatpak.txt flatpak install -y flathub
```

Si algún paquete ya no existe con ese nombre, pacman se para y lo dice: se quita
esa línea del fichero y se vuelve a lanzar. Las tres listas llevan la fecha en
que se generaron.

## 3. La configuración

```bash
./scripts/deploy.sh --dry     # leer la lista con calma
./scripts/deploy.sh
```

Pide confirmación para los ficheros de `/etc` (módulos de NVIDIA, v4l2loopback,
teclado). Todo lo que ya existiera en `$HOME` se guarda antes en
`~/.config-backup-<fecha>/`.

## 4. Comprobar la GPU

**Antes de entrar en Hyprland**, verificar que el `card` de cada GPU sigue
siendo el mismo que en `/etc/environment`:

```bash
for d in /sys/class/drm/card*/device; do
  echo "$d -> $(grep DRIVER $d/uevent)"
done
```

`AQ_DRM_DEVICES` tiene que apuntar a la **AMD**. Si el orden cambió, corregirlo
en `/etc/environment` — está explicado en [HARDWARE.md](HARDWARE.md).

Y que el offload funciona:

```bash
nv-run glxinfo | grep "OpenGL renderer"    # debe decir NVIDIA
glxinfo | grep "OpenGL renderer"           # debe decir AMD
```

## 5. Servicios

```bash
# ver qué había activado
cat packages/servicios-systemd.txt

# los imprescindibles
sudo systemctl enable --now NetworkManager bluetooth ufw
systemctl --user enable --now gnome-keyring-daemon
```

> **No** activar kwallet. El llavero es gnome-keyring — ver [NOTAS.md](NOTAS.md#el-llavero-es-gnome-keyring-no-kwallet).

## 6. Temas descargados

Los temas de iconos, cursores y decoraciones de ventana no están en el repo (son
23 MB de cosas que se descargan). La lista con enlaces está en
[`../packages/temas-externos.md`](../packages/temas-externos.md).

Sin ellos KDE arranca con Breeze y se ve raro, pero funciona.

## 7. Fuentes

`deploy.sh` ya copia Monocraft y lanza `fc-cache`. Comprobar:

```bash
fc-list | grep -i monocraft
```

Si no aparece, las terminales saldrán con la fuente de respaldo y los iconos de
fastfetch como cuadrados vacíos.

## 8. Moonlit Shell

La configuración del shell ya está puesta. Falta sólo la app de ajustes:

```bash
git clone https://github.com/Fi3w0/Moonlit-shell
# compilar moonlit-settings con `go build` y volver a aplicar los dos parches
# descritos en NOTAS.md
```

Sin `moonlit-settings` el escritorio funciona igual: es sólo la interfaz para
editar `~/.config/moonlit/config.json`, que también se puede tocar a mano.

## 9. Primer arranque en Hyprland

```bash
hyprland --verify-config      # siempre antes de entrar
```

Cerrar sesión y elegir **Hyprland** en el gestor de sesión. Deberían arrancar
solos: quickshell (barra + dock), awww (fondo), hypridle, udiskie, cliphist y el
agente de polkit — todos desde `hyprland/hypr/desktop.lua`.

Si la barra no sale:

```bash
quickshell        # lanzarlo a mano y leer el error
```

## 10. OBS y streaming

1. Abrir OBS: los perfiles y escenas ya están.
2. Poner las claves de emisión de verdad donde dice `PON-AQUI-TU-CLAVE`
   (Ajustes → Emisión, y en el panel de `obs-multi-rtmp`).
3. Comprobar que la cámara virtual existe: `ls /dev/video10`.

## 11. Timeshift

En cuanto todo funcione, hacer la primera instantánea — antes de volver a tocar
nada:

```bash
sudo timeshift --create --comments "sistema recién montado, todo OK"
```

Recordar: modo rsync, ~30 GB cada una, **máximo dos** en este disco.

---

## Repaso final

- [ ] `nv-run` da NVIDIA y sin él da AMD
- [ ] Hyprland arranca con barra, dock y fondo
- [ ] kitty y Konsole salen en rojinegro, con blur, y fastfetch se ve bien
- [ ] El audio sale por los WH-CH520 en estéreo (no en calidad de llamada)
- [ ] Compartir pantalla funciona (necesita `xdg-desktop-portal-hyprland`)
- [ ] Steam abre y un juego arranca en la NVIDIA
- [ ] OBS emite
- [ ] Primera instantánea de Timeshift hecha
