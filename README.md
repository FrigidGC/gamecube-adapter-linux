# Adaptador Oficial de GameCube (Nintendo Switch / Wii U) en Linux

Driver, reglas `udev`, servicio `systemd` y utilidad de cambio de modo para usar controles de **GameCube** en Linux mediante el **adaptador oficial USB de Nintendo Switch / Wii U** (`WUP-028`, USB ID `057e:0337`).

Basado en [`ToadKing/wii-u-gc-adapter`](https://github.com/ToadKing/wii-u-gc-adapter) (licencia MIT), con parche de apagado limpio rápido (`SIGTERM`), instalación automatizada para Linux/Fedora (compatible con SELinux), persistencia automática tras reinicios y soporte de *hotplug*.

---

## Características

- **Plug & Play persistente:** el servicio `wii-u-gc-adapter.service` arranca automáticamente con el sistema y carga `uinput`.
- **Hotplug completo:** detecta en vivo tanto el adaptador USB como los 4 puertos de control al conectarlos o desconectarlos.
- **Mapeo SDL/Steam corregido:** el botón **Z** se mapea a `BTN_TR` (**RB** / `rightshoulder`, en lugar de `BTN_TR2` que SDL ignoraba), el click digital de **L** a `BTN_TL` (**LB**), y los gatillos analógicos **L/R** tienen zona muerta calibrada para evitar pulsaciones fantasma en menús y remapeo de controles.
- **Soporte completo de Steam Input y Switch Pro Controller:** incluye las reglas oficiales `60-steam-input.rules` de Valve para otorgar permisos `uaccess` sobre `/dev/uinput` y `/dev/hidraw*` (necesarios en Steam Flatpak para que Steam Input pueda crear mandos virtuales Xbox 360 y leer el Nintendo Switch Pro Controller por USB o Bluetooth).
- **Soporte de vibración (rumble):** conecta también el cable USB **gris** además del **negro**.
- **Compatible con Dolphin / Slippi:** incluye reglas `udev` para acceso directo y el comando `gc-adapter-mode` para alternar entre modo PC y modo Dolphin nativo en un segundo.

---

## Requisitos previos

Instala el compilador y los encabezados de `libusb` y `libudev`:

### Fedora
```bash
sudo dnf install gcc make pkgconf-pkg-config libusb1-devel systemd-devel
```

### Ubuntu / Debian
```bash
sudo apt install build-essential pkg-config libusb-1.0-0-dev libudev-dev
```

### Arch Linux
```bash
sudo pacman -S base-devel pkgconf libusb systemd-libs
```

---

## Instalación

1. Clona el repositorio:
   ```bash
   git clone https://github.com/FrigidGC/gamecube-adapter-linux.git
   cd gamecube-adapter-linux
   ```

2. Ejecuta el instalador (compila el driver si aún no existe, instala binarios, reglas `udev`, carga de `uinput` y activa el servicio `systemd`):
   ```bash
   sudo bash install.sh
   ```

> **Nota:** Si prefieres compilar antes como usuario normal, corre `make` y luego `sudo bash install.sh`.

---

## Uso diario

Una vez instalado **no tienes que volver a configurarlo**:
- Conecta el cable USB **negro** a la PC (y el **gris** si quieres vibración).
- Conecta hasta 4 controles de GameCube al adaptador en cualquier momento.
- Aparecerán automáticamente como `Wii U GameCube Adapter Port 1..4`.

### Alternar entre modo PC/Steam y Dolphin nativo

El adaptador oficial (`057e:0337`) solo puede ser reclamado por un programa a la vez:
- **Modo PC / Steam (por defecto):** el servicio `wii-u-gc-adapter` convierte el adaptador en mandos estándar para toda la PC.
- **Modo Dolphin / Slippi nativo:** Dolphin habla directamente por USB con el adaptador (*GameCube Adapter for Wii U*), por lo que requiere detener temporalmente el servicio.

Usa la utilidad `gc-adapter-mode`:

```bash
# Ver si el adaptador y los mandos están detectados
gc-adapter-mode status

# Liberar el USB para usar modo nativo en Dolphin / Slippi
gc-adapter-mode dolphin

# Volver al modo PC / Steam / juegos generales
gc-adapter-mode pc
```

*(Al reiniciar la PC, el sistema siempre arranca de nuevo en modo PC automáticamente.)*

---

## Configuración en Steam (incluyendo Flatpak)

1. Abre **Steam → Parámetros → Mando**.
2. Asegúrate de tener activado **Steam Input** para mandos genéricos si deseas remapear botones por juego.
3. En Steam Flatpak los permisos `devices=all` y `/run/udev:ro` suelen venir activos; las reglas en `51-gcadapter.rules` ya otorgan acceso de lectura/escritura (`uaccess` / `0666`) a los mandos virtuales.

### Mapeo opcional para juegos SDL2 antiguos
Si un juego antiguo con SDL2 no reconoce el orden de botones automáticamente, revisa [`SDL_GameController.txt`](SDL_GameController.txt).

---

## Diagnóstico y solución de problemas

```bash
# Comprobar que el sistema detecta el adaptador USB (057e:0337)
lsusb -d 057e:0337

# Ver estado del servicio y controles virtuales activos
gc-adapter-mode status

# Ver registros en vivo del driver
journalctl -u wii-u-gc-adapter.service -f
```

- **No aparece ningún mando en `/dev/input/js*`:** revisa que el cable USB **negro** esté bien conectado y que el control esté enchufado firmemente al adaptador.
- **Los sticks tienen rango reducido o prefieres valores crudos:** puedes pasar `--raw` en `ExecStart` dentro de `/etc/systemd/system/wii-u-gc-adapter.service` y recargar con `sudo systemctl daemon-reload && sudo systemctl restart wii-u-gc-adapter.service`.

---

## Desinstalación

```bash
sudo bash uninstall.sh
```

---

## Licencia y créditos

El driver en C (`wii-u-gc-adapter.c`) es obra original de **Michael Lelli (`ToadKing`)** bajo la licencia **MIT** (ver [`LICENSE`](LICENSE)).
