# Programas y proyectos

Todo lo que hace funcionar este escritorio, y de dónde sale cada cosa.
Las listas exactas de paquetes están en [`../packages/`](../packages/); esto es
el mapa mental de para qué sirve cada pieza.

---

## Proyectos de otra gente que uso tal cual (o casi)

### Moonlit Shell — de [Fi3w0](https://github.com/Fi3w0)
**[github.com/Fi3w0/Moonlit-shell](https://github.com/Fi3w0/Moonlit-shell)**

> [Fi3w0](https://github.com/Fi3w0) ha sido mi ayudante en todo este camino por
> Linux, no sólo con el shell: montar este escritorio, entender Hyprland y
> desatascar lo que se rompía por el camino ha sido en buena parte gracias a
> esta persona. Gracias. 🔻

La barra superior, los paneles (wifi, bluetooth, audio, calendario, portapapeles,
energía, monitor del sistema, overview de ventanas) y los OSD del escritorio
Hyprland. Está escrito en QML sobre Quickshell.

Lo que hay en este repo bajo `moonlit-shell/quickshell/` es la versión *upstream*
**con mis añadidos**, no un fork limpio:

- `dock/Dock.qml` — el dock inferior es mío, no viene en el upstream
- ajustes de opacidad y color para que encaje con el rojinegro
- el `namespace = "quickshell"` con su regla de blur en `hyprland/hypr/desktop.lua`

`moonlit-shell/moonlit/config.json` es la configuración del shell (opacidad de la
barra, acentos, módulos activos).

> **`moonlit-settings`** es la app en Go que edita ese `config.json` con
> interfaz gráfica. El binario compilado son 35 MB, así que **no va en el repo**:
> hay que clonar el proyecto y compilarlo con `go build`, y luego volver a
> aplicarle mis dos parches (están descritos en [NOTAS.md](NOTAS.md)).

### Quickshell
**[quickshell.org](https://quickshell.org/)** · paquete `quickshell`

El motor QML que ejecuta Moonlit Shell. Sin esto no hay barra ni dock.

### monasm-dots
**[github.com/Mon4sm/monasm-dots](https://github.com/Mon4sm/monasm-dots)**

De aquí salieron varias ideas para la configuración de Hyprland (animaciones,
el planteamiento del blur "cristal esmerilado", algunos atajos). **No es un
clon**: cogí lo que me gustaba y descarté el resto — el detalle de qué entró y
qué no está en el propio `hyprland/hypr/hyprland.lua`, en los comentarios.

### CachyOS
**[cachyos.org](https://cachyos.org/)**

La base: kernel `linux-cachyos`, sus repos optimizados, `cachyos-fish-config`
(de donde viene el `fish_greeting` que lanza fastfetch al abrir la terminal),
los temas de KDE de CachyOS y `chwd` para los drivers.

### Catppuccin
**[github.com/catppuccin](https://github.com/catppuccin)**

Los colores ANSI verde/amarillo/azul/magenta/cian de mis terminales son de
Catppuccin Mocha. El rojo y los grises los cambié por el escarlata.

---

## El escritorio Hyprland

| Programa | Paquete | Para qué |
|---|---|---|
| Hyprland | `hyprland` | El compositor. Configurado en **Lua** (0.56+), no en `.conf` |
| Quickshell | `quickshell` | Motor de Moonlit Shell |
| hyprlock | `hyprlock` | Pantalla de bloqueo |
| hypridle | `hypridle` | Apagado de pantalla / bloqueo por inactividad |
| hyprsunset | `hyprsunset` | Filtro de luz azul |
| hyprpolkitagent | `hyprpolkitagent` | Diálogos de contraseña de root |
| awww | `awww-git` (AUR) | Daemon de fondos de pantalla con transiciones |
| rofi | `rofi` | Lanzador de aplicaciones (`SUPER + R`) |
| cliphist + wl-clipboard | `cliphist`, `wl-clipboard` | Historial del portapapeles |
| udiskie | `udiskie` | Montaje automático de USB en la bandeja |
| grim + slurp | `grim`, `slurp` | Capturas de pantalla y de región |
| brightnessctl | `brightnessctl` | Teclas de brillo |
| playerctl | `playerctl` | Teclas de multimedia |
| libinput-gestures | `libinput-gestures` | Gestos del touchpad |

Se arrancan desde `hyprland/hypr/desktop.lua`, no desde `~/.config/autostart`.

## El escritorio KDE Plasma

Sesión de respaldo, y **además** es lo que da tema Qt a Dolphin, Konsole, Kate y
Ajustes del Sistema **dentro de Hyprland** (por eso `desktop.lua` exporta
`QT_QPA_PLATFORMTHEME=kde`).

Apps de KDE que uso y cuya configuración está guardada: Dolphin, Konsole, Kate,
Ark, Gwenview, Spectacle, Kdenlive, Krita, KCalc, KDE Connect, Partition Manager,
Filelight, KInfoCenter, Plasma System Monitor, Discover.

## Terminal y consola

| Programa | Para qué |
|---|---|
| **kitty** | Terminal principal en Hyprland |
| **Konsole** | Terminal por defecto de KDE, y el que abre Hyprland con `SUPER + Q` |
| Alacritty | Instalado pero sin usar apenas |
| **fish** + **starship** | Shell y prompt |
| **fastfetch** | El fetch del arranque, con logo ASCII de CachyOS en rojo |
| btop · htop · glances · mission-center | Monitores del sistema |
| micro · neovim · nano | Editores en terminal |
| ripgrep · plocate · duf · meld | Utilidades |

Los tres emuladores comparten paleta — ver [TEMA.md](TEMA.md).

## Gráficos y GPU híbrida

`nvidia-open-dkms`, `nvidia-prime`, `nvidia-utils`, `vulkan-radeon`,
`xf86-video-amdgpu`, `libva-nvidia-driver`, `switcheroo-control`, `gwe`,
`corectrl`, `gamemode`, `gamescope`, `mangohud`.

Cómo se reparte el trabajo entre la AMD y la NVIDIA: [HARDWARE.md](HARDWARE.md).

## Streaming y edición

| Programa | Para qué |
|---|---|
| **OBS Studio** | Directos y grabación |
| `obs-multi-rtmp` (AUR) | Emitir a YouTube + Twitch + TikTok a la vez |
| `obs-vertical-canvas` (AUR) | Lienzo vertical para TikTok |
| `obs-studio-plugin-browser` | Fuentes navegador (el overlay de chat) |
| `v4l2loopback-dkms` | Cámara virtual |
| **Kdenlive** | Edición de vídeo |
| **Krita** + GIMP | Dibujo y edición de imagen |
| Kooha | Grabaciones rápidas de pantalla |

**Overlay de chat propio** — `streaming/overlays/chat-overlay.html`: junta el
chat de Twitch y de YouTube en una sola fuente navegador. Usa IRC anónimo (no
necesita token) y borra los mensajes del DOM al desaparecer para que no crezca
sin parar. Se configura por parámetros en la URL.

También tengo **Social Stream Ninja** instalado en el perfil `streaming` de
Firefox como alternativa.

## Juegos

Steam, `gamemode`, `gamescope`, `protonup-qt`, PrismLauncher (Minecraft),
`r2modman-appimage`, Sober (Roblox, por flatpak).

## Audio

PipeWire (`pipewire-pulse`, `pipewire-alsa`, `wireplumber`), `pavucontrol`,
`pamixer`, `playerctl`, cava y glava para los visualizadores.

Los auriculares Sony WH-CH520 van forzados a A2DP estéreo y el autoswitch a HFP
está desactivado en `system/config/wireplumber/` — ver [NOTAS.md](NOTAS.md).

## Fuentes

| Fuente | Dónde |
|---|---|
| **Monocraft Nerd Font** | Terminales y todo el escritorio. Va vendorizada en `fonts/local/` |
| JetBrains Mono Nerd Font | Respaldo de iconos en kitty (`symbol_map`) |
| Meslo Nerd Font | Alternativa |
| Noto Sans / Noto CJK / Noto Emoji | Interfaz y emojis |

## Otros

Brave y Firefox, Discord (con Vencord), Spotify y Spotube, LibreOffice,
Timeshift (instantáneas rsync), `paru` y `yay`, Octopi, `ufw` + `plasma-firewall`,
`gnome-keyring` (no kwallet — ver [NOTAS.md](NOTAS.md)), `clamav`, `virt-manager`
con `qemu-full`, Ollama, `scrcpy`, IntelliJ IDEA, Code OSS.

Y `oneko`, `sl` y `asciiquarium`, que no hacen nada útil pero ahí están.
