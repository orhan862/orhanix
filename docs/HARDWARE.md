# Hardware

El portátil en el que corre todo esto, y las decisiones de configuración que
existen **sólo** por cómo es esta máquina. Si algún día cambio de equipo, esto
es lo primero que hay que revisar.

Una instantánea automática del sistema tal y como estaba en el último `backup.sh`
está en [`sistema-actual.txt`](sistema-actual.txt).

---

## La máquina

| | |
|---|---|
| Modelo | **Victus by HP Gaming Laptop 15-fb3xxx** |
| CPU | AMD Ryzen 5 8645HS — 6 núcleos / 12 hilos, hasta 5,0 GHz |
| GPU integrada | **AMD Radeon 760M** (RDNA 3, dentro de la APU) |
| GPU dedicada | **NVIDIA GeForce RTX 3050 6 GB Laptop** |
| RAM | 16 GB (14,9 GB útiles) + zram |
| Disco | KIOXIA KBG60ZNV512G · 512 GB NVMe |
| Pantalla | CMN1560 · 1920×1080 · 144 Hz · 15,6" |
| Wifi | `wlan0` |
| Arranque | **Limine** (no GRUB) + Plymouth |
| Sistema de ficheros | ext4 |

## La GPU híbrida: quién hace qué

Esto es lo más importante del documento. Es un portátil **Optimus**: la pantalla
está cableada a la AMD y la NVIDIA sólo puede renderizar y pasarle el resultado.
La regla que sigo es:

> **El compositor va siempre en la AMD. La NVIDIA se enciende app por app.**

Poner el compositor en la NVIDIA gasta batería sin ganar nada, y con Wayland da
más problemas que soluciones.

### Cómo se fuerza el compositor a la AMD

En `/etc/environment` (respaldado en `system/etc/environment`):

```sh
AQ_DRM_DEVICES=/dev/dri/card2
```

`card1` es la NVIDIA y `card2` la AMD — **verificado en `/sys/class/drm`**, y ese
orden no está garantizado entre arranques ni entre versiones de kernel. Si algún
día el escritorio arranca en la GPU equivocada, lo primero es volver a mirar qué
`card` es cada una:

```bash
for d in /sys/class/drm/card*/device; do
  echo "$d -> $(cat $d/uevent | grep DRIVER)"
done
```

### Cómo se enciende la NVIDIA para una app concreta

Con el wrapper `nv-run` (`system/bin/nv-run`), que exporta las variables de
PRIME offload y ejecuta lo que le pases:

```bash
nv-run glxinfo | grep "OpenGL renderer"
nv-run vkcube
```

```sh
__NV_PRIME_RENDER_OFFLOAD=1
__NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
__GLX_VENDOR_LIBRARY_NAME=nvidia
__VK_LAYER_NV_optimus=NVIDIA_only
VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json
```

> [!WARNING]
> Estas variables **no van nunca en `environment.d` de forma global**. Ya lo
> probé: cuando están puestas para toda la sesión, el escritorio entero acaba
> renderizando en la NVIDIA. El fichero `system/config/environment.d/gpu.conf`
> está vacío a propósito, con un comentario que lo recuerda.

### Apps con la NVIDIA activada de fábrica

Los lanzadores de `system/applications/` están retocados a mano para meter el
offload en su línea `Exec=`:

| App | Por qué |
|---|---|
| **Steam** | Los juegos la necesitan (a través de `steam-nvidia-launch`) |
| **Discord** | Codificación de vídeo al compartir pantalla |
| **OBS Studio** | Codificador NVENC |
| **Kdenlive** | Aceleración al renderizar |
| **PrismLauncher** | Minecraft con shaders |
| **Sober** (Roblox) | Va por flatpak, así que su offload está en `system/flatpak-overrides/org.vinegarhq.Sober` |

> [!NOTE]
> **Nunca envolver Steam con `gamemoderun`.** El wrapper hay que ponerlo en las
> opciones de lanzamiento de cada juego, no en el cliente: si se envuelve Steam
> entero, el propio cliente se queda con el gamemode activado todo el rato.
> Para eso está `system/bin/steam-nvidia-launch`, que se pone como *launch option*
> del juego (`steam-nvidia-launch %command%`).

### Ahorro de energía de la NVIDIA

`system/etc/modprobe.d/nvidia-power.conf`:

```sh
options nvidia NVreg_PreserveVideoMemoryAllocations=1
options nvidia NVreg_TemporaryFilePath=/var/tmp
```

Esto es lo que hace que la NVIDIA pueda suspenderse y volver sin dejar las
ventanas en negro. Con el driver `nvidia-open-dkms`.

## Audio

PipeWire + WirePlumber. Dos ajustes propios en
`system/config/wireplumber/wireplumber.conf.d/`:

- **`50-bluez-no-autoswitch.conf`** — los Sony **WH-CH520** van forzados a A2DP
  estéreo y se desactiva el salto automático a HFP. El micro lo pone un Trust
  dedicado, así que no quiero que los auriculares bajen a calidad de llamada
  cuando una app abre el micrófono.
- **`50-disable-nvidia-hdmi-audio.conf`** — la salida HDMI de la NVIDIA aparecía
  como tarjeta de sonido sin estar conectada nada.

## Cámara virtual

`system/etc/modprobe.d/v4l2loopback.conf` crea `/dev/video10` con la etiqueta
`VRChat Cam`, para OBS y para VRChat.

## Pantalla y escalado

En `hyprland/hypr/hyprland.lua` el monitor va a `scale = 1`, **no a `auto`**.
Con `auto` Hyprland elegía 1,5× en este panel de 15,6" a 144 DPI, y eso deja el
escritorio en 1280×720 lógicos: se desperdicia media pantalla. A 1× se aprovecha
la resolución nativa entera.

## Instantáneas

Timeshift con modo **rsync sobre ext4** (no BTRFS). Cada instantánea ocupa unos
30 GB, así que en este disco de 512 GB caben **dos como máximo** — hay que
borrar la vieja antes de crear una nueva.

```bash
sudo timeshift --list
sudo timeshift --create --comments "antes de X"
sudo timeshift --delete --snapshot 'AAAA-MM-DD_HH-MM-SS'
```
