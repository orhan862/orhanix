# Notas y trampas

Cosas que están así **a propósito**, bugs conocidos que no merece la pena
perseguir, y sitios donde ya me he tropezado una vez. Leer esto antes de
"arreglar" algo que parece roto.

---

## Cosas fijadas a propósito

### Sober (Roblox) está congelado

Sober está retenido en el commit de flatpak del **22-07-2026** y bloqueado para
que no se actualice. La 1.7.1 tenía una caída del servicio de actualización que
lo dejaba sin arrancar.

Comprobar en qué commit está:

```bash
flatpak info org.vinegarhq.Sober | grep -i commit
```

Para deshacerlo el día que arreglen el problema: quitar la máscara con
`flatpak mask --remove org.vinegarhq.Sober` y actualizar normal.

> El APK de Roblox va firmado con un certificado propio; si algún día hay que
> reinstalar de cero, ese certificado se necesita.

### El llavero es gnome-keyring, no kwallet

KWallet entraba en bucle de caídas bajo Hyprland. El Secret Service lo sirve
**`gnome-keyring`**.

Si vuelven a salir diálogos de `kdewallet` pidiendo contraseña, es que algo ha
reactivado kwallet:

```bash
grep -i enabled ~/.config/kwalletrc     # debe estar en false
systemctl --user status gnome-keyring-daemon
```

### La escala del monitor está en 1, no en auto

Ver [HARDWARE.md](HARDWARE.md#pantalla-y-escalado). Con `auto`, Hyprland elige
1,5× y deja 1280×720 lógicos.

### Las variables de PRIME no van en environment.d

`system/config/environment.d/gpu.conf` está **vacío a propósito**. Ver
[HARDWARE.md](HARDWARE.md#cómo-se-enciende-la-nvidia-para-una-app-concreta).

### Steam nunca se envuelve con gamemoderun

Ver [HARDWARE.md](HARDWARE.md#apps-con-la-nvidia-activada-de-fábrica).

---

## Bugs conocidos que son cosméticos

Estos dos aparecen en el log en cada arranque. Son fallos de upstream, no hay
nada que tocar por mi parte, y no rompen nada:

1. **Configuración del sistema de Bluetooth** — error al leer una clave de
   configuración global de BlueZ.
2. **Carrera de WirePlumber con ACP** — WirePlumber intenta cargar el módulo ACP
   antes de que el dispositivo esté listo y se queja una vez.

Si algún día el bluetooth o el audio fallan **de verdad**, el problema no es
ninguno de estos dos mensajes.

---

## Hyprland 0.56: qué rompe de las configuraciones viejas

La configuración está en **Lua**, no en `hyprland.conf`. Cosas que cambiaron y
que hacen fallar cualquier fragmento copiado de un tutorial antiguo:

- `windowrulev2` → ahora es **`windowrule`** con tabla `match = { class = "…" }`
- Los gestos ya no van en `gestures { … }`, se declaran uno a uno
- `layoutmsg` cambió de forma
- Los binds llevan tabla de opciones: `{ locked = true, repeating = true }`

Antes de recargar, **siempre**:

```bash
hyprland --verify-config
```

Los ficheros `.pre-*` y `.bak` que hay en `~/.config/hypr` son mis puntos de
guardado de cada cambio grande; **no** se suben al repo (`backup.sh` los excluye).

---

## Moonlit Shell: los dos parches de moonlit-settings

`moonlit-settings` (la app en Go que edita `moonlit/config.json`) **no** va
compilada en el repo, son 35 MB. Hay que clonar el proyecto y compilarla. Al
hacerlo se pierden dos cambios míos que hay que volver a aplicar a mano; están
documentados en el propio repo de origen y consisten en:

1. Que respete el acento rojinegro en lugar de forzar el azul del upstream.
2. Que escriba el `config.json` sin reordenar las claves, para que el `git diff`
   del respaldo se pueda leer.

Además, el **dock** (`moonlit-shell/quickshell/dock/Dock.qml`) es añadido mío: no
existe en el upstream. Si algún día actualizo Moonlit Shell tirando del proyecto
original, ese fichero y la regla de blur del namespace `quickshell` en
`hyprland/hypr/desktop.lua` hay que reponerlos.

---

## Streaming

- **TikTok** sigue bloqueado: hacen falta 1000 seguidores para tener clave RTMP.
  La salida está configurada en `obs-multi-rtmp` pero desactivada.
- Las claves de emisión del repo son **`PON-AQUI-TU-CLAVE`**. Las de verdad se
  saca cada una de su panel: YouTube Live Dashboard, Twitch Creator Dashboard.
- El overlay de chat usa **IRC anónimo** para Twitch, así que no necesita token.
  Se configura por parámetros en la URL de la fuente navegador.
- **Social Stream Ninja** está instalado y configurado en el perfil `streaming`
  de Firefox, como alternativa al overlay propio.

---

## Qué **no** está en este repo

A propósito, para que quede claro que no es un olvido:

| | Por qué |
|---|---|
| Contraseñas, llaveros, claves SSH/GPG | Nunca. Se rehacen. |
| Claves de emisión y tokens de widgets | `backup.sh` los sustituye por marcadores |
| `~/.config/discord`, Vencord, navegadores | Sesiones y tokens |
| Configuración de KDE Connect | Contiene claves de emparejamiento |
| `fish_variables` | Estado volátil, no configuración |
| Temas de iconos, cursores y aurorae | 23 MB de cosas descargables → [`../packages/temas-externos.md`](../packages/temas-externos.md) |
| `moonlit-settings` (binario) | 35 MB, se recompila |
| Los `.desktop` de juegos de Steam | Los genera Steam solo |
| `plugin_config` de OBS | 155 MB de cachés de plugins |
| Instantáneas de Timeshift | Están en el disco, no en git |
