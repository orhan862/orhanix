<div align="center">

# 🔻 orhanix

**Mi escritorio entero, en un sitio.**
CachyOS · Hyprland + Moonlit Shell · KDE Plasma · tema **rojinegro**: escarlata sobre negro

![CachyOS](https://img.shields.io/badge/CachyOS-e11835?style=flat-square&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-0.56-a8122a?style=flat-square)
![KDE Plasma](https://img.shields.io/badge/Plasma-6.7-6e101f?style=flat-square)
![Licencia](https://img.shields.io/badge/config-MIT-2c1219?style=flat-square)

Con la ayuda de [**Fi3w0**](https://github.com/Fi3w0) en todo este camino por Linux 🔻

</div>

---

<details>
<summary><b>Así saluda la terminal</b> (fastfetch con el logo de CachyOS en rojo)</summary>

```
                                                           orhan@OrhanDESK
                                                           ────────────────────────────────────────────
            .-------------------------:                      sistema
           .+=========================.                      os     CachyOS x86_64
          :++===++==================-       :++-            󰌢 kernel  Linux 7.1.5-1-cachyos
         :*++====+++++=============-        .==:            󰣪 init  systemd 261.2-1-arch
        -*+++=====+***++==========:                         󰏖 pkgs  1668 pacman · 17 flatpak
       =*++++========------------:                           shell  fish 4.8.1
      =*+++++=====-                     ...                 󰅐 uptime  53 mins
    .+*+++++=-===:                    .=+++=:
   :++++=====-==:                     -*****+                hardware
  :++========-=.                      .=+**+.               󰇄 host  Victus by HP Gaming Laptop 15-fb3xxx
 .+==========-.                          .                   cpu    AMD Ryzen 5 8645HS (12) @ 5.02 GHz
  :+++++++====-                                .--==-.      󰢮 gpu   NVIDIA GeForce RTX 3050 6GB Laptop GPU [Discrete]
   :++==========.                             :+++++++:     󰢮 gpu   AMD Radeon 760M Graphics [Integrated]
    .-===========.                            =*****+*+     󰍛 ram   ━━━━──────  6.6 GiB / 14.9 GiB (44%)
     .-===========:                           .+*****+:     󰓡 swap  ──────────  2.2 MiB / 14.9 GiB (0%)
       -=======++++:::::::::::::::::::::::::-:  .---:       󰋊 disk  ━━━━━━━━──  391.6 GiB / 464.4 GiB (84%) - ext4
        :======++++====+++******************=.              󰁹 bat   ━━━━━━━━━━ 100% · AC Connected
         :=====+++==========++++++++++++++*-
          .====++==============++++++++++*-                  escritorio
           .===+==================+++++++:                  󰧨 de    KDE Plasma 6.7.3
            .-=======================+++:                    wm     KWin (Wayland)
              ..........................                    󰉼 tema  Breeze (BlackGlass) [Qt]
                                                            󰀻 icons  breeze-dark [Qt]
                                                            󰍹 pantalla  1920x1080 @ 144 Hz
                                                             term    kitty 0.48.1
                                                            󰛖 fuente  Monocraft Nerd Font (13pt)

                                                              ● ● ● ● ● ● ● ●
```

En rojo de verdad se ve mejor. El logo lleva un degradado de cinco tonos —
ver [docs/TEMA.md](docs/TEMA.md#un-detalle-el-logo-de-fastfetch).

</details>

## Qué es esto

Mi copia de seguridad de configuración. No es un *dotfiles* pensado para que lo
instale otra gente: es **mi** escritorio guardado de forma ordenada para que
cuando la cague, formatee o me cambie de distro no tenga que volver a montarlo
todo de memoria.

Uso dos escritorios sobre la misma máquina:

- **Hyprland** con [Moonlit Shell](https://github.com/Fi3w0/Moonlit-shell) (Quickshell) para el día a día
- **KDE Plasma** como sesión de respaldo, y como proveedor de temas Qt para las apps de KDE dentro de Hyprland

Los dos comparten la misma paleta: escarlata `#e11835` sobre negro `#110609`.

## Cómo se usa

```bash
git clone git@github.com:orhan862/orhanix.git ~/dotfiles
cd ~/dotfiles

./scripts/deploy.sh --dry      # ver qué se sobrescribiría (hazlo siempre primero)
./scripts/deploy.sh            # instalarlo todo, con copia previa automática
./scripts/deploy.sh hyprland terminals   # o sólo unas secciones
```

Y al revés, cuando toco algo en el escritorio y lo quiero guardar:

```bash
./scripts/backup.sh            # re-sincroniza el repo desde el sistema
git add -A && git commit -m "..."
```

Los dos scripts leen [`scripts/manifest.tsv`](scripts/manifest.tsv), que es la
única lista de "qué fichero va dónde". Si quiero añadir algo al respaldo,
añado una línea ahí y ya está en los dos sentidos.

> [!IMPORTANT]
> `backup.sh` limpia solo las claves de emisión de OBS y los tokens de los
> widgets antes de guardarlos. Aun así, **mira el `git diff` antes de cada
> push**: la configuración de KDE arrastra rutas de ficheros recientes.

El orden completo para una instalación desde cero está en
**[docs/INSTALACION.md](docs/INSTALACION.md)**.

## Estructura

```
orhanix/
│
├── hyprland/          Hyprland en Lua (0.56): hyprland.lua, desktop.lua,
│                      hyprlock, hypridle y el script de bloqueo
├── moonlit-shell/     Moonlit Shell — barra, dock, paneles (Quickshell/QML)
│                      + config.json del shell
│
├── kde/               Plasma: kdeglobals, kwin, atajos globales, appletsrc,
│   ├── config/        apps (Dolphin, Kate, Kdenlive, Krita, Spectacle…)
│   └── share/         esquemas de color propios
│
├── terminals/         kitty · Konsole · Alacritty · fastfetch
│                      (los tres con el mismo tema rojinegro)
├── shell/             fish + starship
├── editors/           Neovim (lazy.nvim) y micro
│
├── extras/            rofi · cava · glava · eww · conky · MangoHud
│
├── system/            lo que no es "una app":
│   ├── bin/           nv-run, steam-nvidia-launch
│   ├── config/        environment.d, autostart, wireplumber, portales, GTK
│   ├── applications/  lanzadores retocados para el PRIME offload de la NVIDIA
│   ├── flatpak-overrides/
│   └── etc/           modprobe.d (NVIDIA, v4l2loopback) y teclado
│
├── streaming/         OBS (perfiles y escenas, sin claves) + overlay de chat
│
├── fonts/             Monocraft Nerd Font (la fuente de todo el escritorio)
├── wallpapers/        mis fondos + los paquetes de fondo de Plasma
│
├── packages/          listas de pacman / AUR / flatpak y servicios activos
├── docs/              hardware, programas, tema, instalación y notas
└── scripts/           backup.sh · deploy.sh · manifest.tsv
```

## Documentación

| Documento | Qué hay dentro |
|---|---|
| [docs/INSTALACION.md](docs/INSTALACION.md) | El orden exacto para reconstruir todo desde una ISO limpia |
| [docs/HARDWARE.md](docs/HARDWARE.md) | El portátil, la GPU híbrida AMD+NVIDIA y cómo se reparte el trabajo |
| [docs/PROGRAMAS.md](docs/PROGRAMAS.md) | Todos los programas y proyectos que uso, con sus enlaces y créditos |
| [docs/TEMA.md](docs/TEMA.md) | La paleta rojinegro y todos los sitios donde está aplicada |
| [docs/NOTAS.md](docs/NOTAS.md) | Cosas fijadas a propósito, bugs conocidos y trampas en las que ya caí |
| [packages/temas-externos.md](packages/temas-externos.md) | Iconos, cursores y decoraciones que hay que volver a descargar |

## El tema, en corto

| | Color | |
|---|---|---|
| Acento | `#e11835` | bordes de Hyprland, cursor, pestaña activa, claves de fastfetch |
| Fondo | `#110609` | terminales |
| Texto | `#f6e2e4` | |
| Realce | `#eba0ac` | enlaces, detalles del logo ASCII |
| Profundo | `#a8122a` `#6e101f` | degradados y separadores |

Los verdes, amarillos y azules del ANSI se quedan en tonos Catppuccin a
propósito: si tiño los 16 colores de rojo, los diffs y los logs dejan de leerse.

## Agradecimientos

### [**Fi3w0**](https://github.com/Fi3w0) 🔻

Mi ayudante en todo este camino por Linux. No sólo es quien hace
[Moonlit Shell](https://github.com/Fi3w0/Moonlit-shell), que es la barra y los
paneles de este escritorio: me ha acompañado montando todo esto, resolviendo
dudas y echando una mano cada vez que algo se rompía.

Buena parte de que este escritorio exista y funcione es gracias a Fi3w0.
Gracias de verdad. 🙏

**→ [github.com/Fi3w0](https://github.com/Fi3w0)**

## Créditos

Y el resto de lo que no he hecho yo:

- **[Moonlit Shell](https://github.com/Fi3w0/Moonlit-shell)** — la barra y los paneles del escritorio Hyprland
- **[Quickshell](https://quickshell.org/)** — el motor QML sobre el que corre
- **[monasm-dots](https://github.com/Mon4sm/monasm-dots)** — de donde salieron varias ideas de Hyprland (ver [docs/PROGRAMAS.md](docs/PROGRAMAS.md))
- **[CachyOS](https://cachyos.org/)** — la base del sistema
- **[Catppuccin](https://github.com/catppuccin)** — los colores ANSI de las terminales

La lista completa, con lo que usé de cada uno, está en
[docs/PROGRAMAS.md](docs/PROGRAMAS.md).

## Licencia

[MIT](LICENSE) para mi configuración y mis scripts. Los fondos, las fuentes y
los temas de terceros que hay vendorizados mantienen la licencia de sus autores.
