# Paquetes

Estas listas las regenera [`../scripts/backup.sh`](../scripts/backup.sh) cada vez
que se lanza, con la fecha en la primera línea. No hace falta editarlas a mano.

| Fichero | Qué es | Cómo se restaura |
|---|---|---|
| `pacman-explicit.txt` | Lo que instalé a mano desde los repos (`pacman -Qqen`) | `sudo pacman -S --needed - < pacman-explicit.txt` |
| `pacman-aur.txt` | AUR y paquetes externos (`pacman -Qqem`) | `paru -S --needed - < pacman-aur.txt` |
| `flatpak.txt` | Aplicaciones flatpak | `xargs -a flatpak.txt flatpak install -y flathub` |
| `pacman-todo-con-versiones.txt` | Todo con versión — sólo para comparar | *(no se instala)* |
| `servicios-systemd.txt` | Unidades que estaban activadas | a mano, con `systemctl enable` |
| `temas-externos.md` | Iconos, cursores y decoraciones que hay que volver a descargar | a mano, ahí está explicado |

Las listas **explícitas** son las que importan: no llevan las dependencias, así
que pacman las vuelve a resolver solo y no arrastro basura de hace dos años.

Si un paquete cambió de nombre o desapareció del AUR, pacman se para y lo dice.
Se quita esa línea del fichero y se vuelve a lanzar el comando.

El orden completo de la reinstalación está en
[`../docs/INSTALACION.md`](../docs/INSTALACION.md).
