-- ============================================================
--  desktop.lua — capa de escritorio para Hyprland
--  Barra superior: Moonlit Shell (Quickshell)
--  Cargado desde hyprland.lua con: require("desktop")
--  Para desactivarlo todo: comenta ese require y recarga.
-- ============================================================

local mainMod  = "SUPER"
local terminal = "kitty"

-- Carpeta de capturas de pantalla
local SHOTDIR = os.getenv("HOME") .. "/Imágenes/Capturas de pantalla"
os.execute('mkdir -p "' .. SHOTDIR .. '"')


-------------------------------
---- VARIABLES DE ENTORNO ----
-------------------------------

hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE",    "wayland")

-- Qt (Quickshell, Dolphin, Konsole, OBS) en Wayland nativo
hl.env("QT_QPA_PLATFORM",                     "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR",         "1")

-- ESTO es lo que hace que tus ajustes de KDE se apliquen aquí.
-- Sin esta variable, Dolphin/Konsole/Kate/Ajustes del Sistema ignoran el
-- tema, los colores, los iconos y las fuentes que configuras en Plasma.
-- En una sesión de Plasma se carga sola; en Hyprland hay que pedirla.
hl.env("QT_QPA_PLATFORMTHEME", "kde")

-- GTK / Firefox
hl.env("GDK_BACKEND",        "wayland,x11")
hl.env("MOZ_ENABLE_WAYLAND", "1")

-- Cursor: el mismo que tienes puesto en Plasma
hl.env("XCURSOR_THEME",   "Vimix-cursors")
hl.env("XCURSOR_SIZE",    "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------------------------
---- AUTOSTART: servicios del escritorio
-----------------------------------------

hl.on("hyprland.start", function()
    -- Exporta el entorno a systemd/D-Bus. Imprescindible para los portales
    -- (compartir pantalla en OBS/Discord) y los servicios de usuario.
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE")

    -- Agente de autenticación (diálogos de contraseña de root).
    -- Encadenado a dbus-update para evitar la carrera: si arranca antes de que
    -- WAYLAND_DISPLAY esté en el entorno de systemd, Qt no conecta al display,
    -- cae a xcb y aborta (qFatal) hasta agotar el start-limit.
    hl.exec_cmd("sh -c 'dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE HYPRLAND_INSTANCE_SIGNATURE; systemctl --user start hyprpolkitagent'")

    -- LA BARRA: Moonlit Shell. Incluye tray, notificaciones, wifi,
    -- bluetooth, audio, calendario, portapapeles, monitor y power menu.
    hl.exec_cmd("quickshell")

    -- Fondo de pantalla (daemon + restaurar el último usado)
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd([[sh -c 'sleep 1; awww restore || awww img "$HOME/Imágenes/Wallpapers/wallpaper4.jpg" -t none']])

    -- Gestión de inactividad (apagar pantalla / bloquear)
    hl.exec_cmd("hypridle")

    -- Automontaje de USB en la bandeja
    hl.exec_cmd("udiskie --tray")

    -- Historial del portapapeles (lo lee el panel Clipboard de la barra)
    hl.exec_cmd("wl-paste --type text  --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Aplica a las apps GTK el mismo tema/iconos/cursor que usas en Plasma.
    -- En Plasma lo hace kde-gtk-config; aquí hay que replicarlo a mano.
    hl.exec_cmd([[sh -c '
        gsettings set org.gnome.desktop.interface gtk-theme    "Breeze"
        gsettings set org.gnome.desktop.interface icon-theme   "breeze-dark"
        gsettings set org.gnome.desktop.interface cursor-theme "Vimix-cursors"
        gsettings set org.gnome.desktop.interface cursor-size  24
        gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
    ']])
end)


-- Al cerrar Hyprland, limpia las variables que dejamos en el gestor de
-- systemd. Si no, una sesión de Plasma posterior podría heredar
-- XDG_CURRENT_DESKTOP=Hyprland y cargar los portales equivocados.
hl.on("hyprland.shutdown", function()
    hl.exec_cmd("systemctl --user unset-environment XDG_CURRENT_DESKTOP XDG_SESSION_DESKTOP QT_QPA_PLATFORMTHEME QT_QPA_PLATFORM HYPRLAND_INSTANCE_SIGNATURE")
end)


-------------------------------------
---- ATAJOS ----
-------------------------------------

-- ── Lanzador (rofi) ──────────────────────────────────────────────
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd("rofi -show combi"))
hl.bind(mainMod .. " + D",     hl.dsp.exec_cmd("rofi -show drun"))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))

-- ── Paneles de la barra (vía IPC de Quickshell) ──────────────────
hl.bind("ALT + TAB",               hl.dsp.exec_cmd("qs ipc call panel toggle overview"))  -- vista de ventanas
hl.bind(mainMod .. " + B",         hl.dsp.exec_cmd("qs ipc call panel toggle wallpaper")) -- elegir fondo
hl.bind(mainMod .. " + N",         hl.dsp.exec_cmd("qs ipc call panel toggle cal"))       -- notificaciones/calendario
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("qs ipc call panel toggle clip"))      -- portapapeles
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("qs ipc call panel toggle power"))     -- apagar/reiniciar
hl.bind(mainMod .. " + I",         hl.dsp.exec_cmd("qs ipc call panel toggle qs"))        -- ajustes rápidos

-- Bloquear pantalla
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- ── Ventanas ─────────────────────────────────────────────────────
hl.bind(mainMod .. " + F",         hl.dsp.window.fullscreen(0))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen(1))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.window.center())
hl.bind(mainMod .. " + T",         hl.dsp.window.pin())

hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left"  }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up"    }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down"  }))

hl.bind(mainMod .. " + CTRL + left",  hl.dsp.window.resize({ x = -60, y =   0 }), { repeating = true })
hl.bind(mainMod .. " + CTRL + right", hl.dsp.window.resize({ x =  60, y =   0 }), { repeating = true })
hl.bind(mainMod .. " + CTRL + up",    hl.dsp.window.resize({ x =   0, y = -60 }), { repeating = true })
hl.bind(mainMod .. " + CTRL + down",  hl.dsp.window.resize({ x =   0, y =  60 }), { repeating = true })

-- ── Capturas de pantalla ─────────────────────────────────────────
--   Impr          → seleccionar región (se copia y se guarda)
--   Shift + Impr  → pantalla completa
hl.bind("PRINT", hl.dsp.exec_cmd(
    [[sh -c 'grim -g "$(slurp -d)" - | tee "]] .. SHOTDIR .. [[/$(date +%Y-%m-%d_%H-%M-%S).png" | wl-copy --type image/png']]))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd(
    [[sh -c 'grim - | tee "]] .. SHOTDIR .. [[/$(date +%Y-%m-%d_%H-%M-%S).png" | wl-copy --type image/png']]))


-------------------------------------
---- REGLAS DE VENTANA ----
-------------------------------------

hl.window_rule({
    name  = "dialogos-flotantes",
    match = { class = "^(pavucontrol|blueman-manager|nm-connection-editor|hyprpolkitagent|org.kde.polkit-kde-authentication-agent-1)$" },
    float  = true,
    center = true,
})

-- Steam y juegos: sin bordes redondeados ni transparencia
hl.window_rule({
    name  = "juegos-limpios",
    match = { class = "^(steam_app_.*|steam|gamescope)$" },
    rounding = 0,
})


-------------------------------------
---- EFECTOS DE CAPA (Moonlit Shell)
-------------------------------------
-- Todas las superficies de Moonlit (barra, dock, paneles, toasts) usan el
-- namespace "quickshell". Con barOpacity 0.72 en ~/.config/moonlit/config.json
-- hace falta blur detrás, o se ve translúcida sobre el fondo crudo.
--
-- ignore_alpha = 0.3 -> los huecos entre las "islas" son casi transparentes
-- (alpha < 0.3) y NO se desenfocan, así el blur sigue la forma de cada isla
-- en vez de pintar un rectángulo continuo de lado a lado.
hl.layer_rule({
    name  = "moonlit-blur",
    match = { namespace = "^quickshell$" },

    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.3,
})

-- Menú de rofi con el mismo tratamiento
hl.layer_rule({
    name  = "rofi-blur",
    match = { namespace = "^rofi$" },

    blur         = true,
    ignore_alpha = 0.3,
})


-------------------------------------
---- TRANSPARENCIA POR APP (Moonlit)
-------------------------------------
-- Portado de .config/hypr/decoration.conf del repo Moonlit-shell.
-- El theme.json de Prism ya define alfa (#04111820 = #AARRGGBB en Qt), pero
-- Qt sola no la aplica: la transparencia real la pone el compositor.
-- Formato "activa inactiva".

hl.window_rule({
    name  = "prism-frost",
    match = { class = "^(PrismLauncher|prismlauncher|org\\.prismlauncher\\.PrismLauncher)$" },
    opacity = "0.78 0.74",
})

-- Moonlit Settings se busca por título: Fyne sobre XWayland deja la clase vacía.
hl.window_rule({
    name  = "moonlit-settings",
    match = { title = "^(Moonlit Settings)$" },
    float    = true,
    center   = true,
    rounding = 12,
    opacity  = "0.94 0.90",
})

hl.window_rule({
    name  = "portal-filechooser",
    match = { class = "^([Xx]dg-desktop-portal-gtk)$" },
    float       = true,
    center      = true,
    border_size = 2,
    rounding    = 10,
    opacity     = "0.95 0.92",
})
