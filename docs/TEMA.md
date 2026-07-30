# El tema rojinegro

Escarlata sobre negro. Nació del fondo `wallpapers/collection/V1.png`, y de ahí
se fue extendiendo a todo lo demás.

---

## La paleta

| Nombre | Hex | RGB | Dónde se usa |
|---|---|---|---|
| **Escarlata** | `#e11835` | `225,24,53` | El acento. Borde de ventana activa, cursor, pestaña activa, títulos de sección |
| Escarlata claro | `#f5344f` | `245,52,79` | Rojo brillante del ANSI, claves de fastfetch |
| Rosa claro | `#ff6a7d` | `255,106,125` | Parte alta del degradado del logo ASCII |
| Realce | `#eba0ac` | `235,160,172` | Enlaces al pasar el ratón, detalles del logo |
| Rojo profundo | `#a8122a` | `168,18,40` | Degradados, separadores |
| Rojo oscuro | `#6e101f` | `110,16,31` | Parte baja del degradado, líneas finas |
| **Negro** | `#110609` | `17,6,9` | Fondo de las terminales |
| Negro profundo | `#070003` | `7,0,3` | Fondo de la barra de pestañas |
| Gris rojizo | `#2c1219` | `44,18,25` | `color0` (negro del ANSI), fondo intenso |
| Gris rojizo claro | `#5a2731` | `90,39,49` | `color8`, bordes inactivos |
| **Texto** | `#f6e2e4` | `246,226,228` | Primer plano |
| Texto apagado | `#c98a93` | `201,138,147` | Pestañas inactivas, texto atenuado |
| Rosa medio | `#e2b6bc` | `226,182,188` | `color7` (blanco del ANSI) |

### Los colores que **no** son rojos

Los ANSI 2–6 (verde, amarillo, azul, magenta, cian) se quedan en tonos de
**Catppuccin Mocha**, sin tocar:

| | Hex |
|---|---|
| Verde | `#a6e3a1` |
| Amarillo | `#f9e2af` |
| Azul | `#89b4fa` |
| Magenta | `#f5c2e7` |
| Cian | `#94e2d5` |

Es a propósito. Si tiño los 16 colores en la gama del rojo, los `git diff`, el
resaltado de sintaxis y los logs con colores dejan de distinguirse. El rojo se
queda para el *chrome* (bordes, cursores, acentos) y los 16 colores siguen
siendo legibles.

---

## Dónde está aplicado

| Sitio | Fichero | Qué se tiñe |
|---|---|---|
| **Hyprland** | `hyprland/hypr/hyprland.lua` | `active_border = rgba(e11835ff)`, `inactive_border = rgba(2c121980)` |
| **Moonlit Shell** | `moonlit-shell/moonlit/config.json` | Acento de la barra y los paneles, opacidad `0.72` |
| **kitty** | `terminals/kitty/rojinegro.conf` | Los 16 colores, cursor, pestañas, marcas, bordes |
| **Konsole** | `terminals/konsole/share/Rojinegro.colorscheme` | Los 16 colores × 3 intensidades, `Blur=true`, `Opacity=0.95` |
| » perfil | `terminals/konsole/share/Rojinegro.profile` | Monocraft 12, cursor escarlata, color de pestaña |
| **fastfetch** | `terminals/fastfetch/config.jsonc` | Claves, título, separadores |
| » logo | `terminals/fastfetch/cachyos-red.txt` | Logo de CachyOS con degradado rojo de 5 tonos |
| **hyprlock** | `hyprland/hypr/hyprlock.conf` | Pantalla de bloqueo |
| **KDE** | `kde/share/color-schemes/BlackGlass.colors` | Esquema de color de Plasma |
| **rofi** | `extras/rofi/themes/` | Lanzador |

### Un detalle: el logo de fastfetch

`terminals/fastfetch/cachyos-red.txt` es el logo de CachyOS (el del gato con la
huella) pero repintado: el cuerpo lleva un degradado vertical de cuatro tonos de
rojo (`$1`→`$4`, de claro a oscuro) y las almohadillas de la huella van en el
rosa de realce (`$5`). Los marcadores `$1`–`$5` los resuelve fastfetch con el
mapa `logo.color` del `config.jsonc`.

El original se sacó del logo integrado (`fastfetch --logo CachyOS`), que viene en
verde y cian.

### Otro detalle: las barras de porcentaje

En fastfetch, `display.percent.type` está en **11** (barra monocroma + número sin
colorear) en lugar del 9 por defecto. El estilo por defecto pinta los porcentajes
en verde/amarillo/rojo según el uso, y esos semáforos se peleaban con el rojo del
tema.

---

## La fuente

**Monocraft Nerd Font** en todo el escritorio — es la de Minecraft, parcheada con
los glifos de Nerd Fonts. Va vendorizada en `fonts/local/minecraft_font.ttc`
porque no está en los repos con un nombre estable.

En kitty hay un `symbol_map` que manda el rango de glifos privados
(`U+E000–U+F8FF` y los planos de Nerd Fonts) a **JetBrains Mono Nerd Font**, por
si Monocraft se queda corta con algún icono: así sale el icono correcto en vez de
un cuadrado vacío. Konsole no tiene esa opción y se apoya en el respaldo de
fontconfig.

---

## Transparencia y blur

El blur es **global de Hyprland**, no de cada terminal:

```lua
blur = {
  enabled = true, size = 4, passes = 2,
  ignore_opacity = true,   -- ← la clave
  vibrancy = 0.1, vibrancy_darkness = 0.05, noise = 0.008,
}
```

`ignore_opacity = true` es lo que convierte la opacidad de una ventana en
**cristal esmerilado**. Sin eso, una ventana con `opacity < 1` deja ver el fondo
nítido a través: se ve translúcida, no esmerilada.

Por eso kitty tiene `background_opacity 0.92` y **no** usa `background_blur`
propio, y Konsole tiene `Opacity=0.95` en su esquema de color. El desenfoque lo
pone el compositor para los dos.
