#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Ejecuta este script con sudo: sudo bash $0"
  exit 1
fi

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "[1/6] Verificando compilación de wii-u-gc-adapter..."
if [[ ! -x "$SRC_DIR/wii-u-gc-adapter" ]]; then
  for cmd in gcc make pkg-config; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      echo "Error: falta '$cmd'. Instala las dependencias primero (ver README.md)."
      exit 1
    fi
  done
  if ! pkg-config --exists libusb-1.0 libudev; then
    echo "Error: faltan encabezados de desarrollo de libusb-1.0 o libudev (ver README.md)."
    exit 1
  fi
  echo "Compilando wii-u-gc-adapter..."
  make -C "$SRC_DIR"
fi

echo "[2/6] Instalando binarios en /usr/local/bin..."
install -m 0755 "$SRC_DIR/wii-u-gc-adapter" /usr/local/bin/wii-u-gc-adapter
install -m 0755 "$SRC_DIR/gc-adapter-mode" /usr/local/bin/gc-adapter-mode
command -v restorecon >/dev/null 2>&1 && restorecon -v /usr/local/bin/wii-u-gc-adapter /usr/local/bin/gc-adapter-mode || true

echo "[3/6] Configurando carga automática del módulo uinput..."
echo "uinput" > /etc/modules-load.d/uinput.conf
modprobe uinput

echo "[4/6] Instalando reglas udev en /etc/udev/rules.d/51-gcadapter.rules..."
install -m 0644 "$SRC_DIR/51-gcadapter.rules" /etc/udev/rules.d/51-gcadapter.rules
command -v restorecon >/dev/null 2>&1 && restorecon -v /etc/udev/rules.d/51-gcadapter.rules || true
udevadm control --reload-rules
udevadm trigger --subsystem-match=usb --attr-match=idVendor=057e --attr-match=idProduct=0337
udevadm trigger --subsystem-match=hidraw

echo "[5/6] Instalando y habilitando servicio systemd wii-u-gc-adapter.service..."
install -m 0644 "$SRC_DIR/wii-u-gc-adapter.service" /etc/systemd/system/wii-u-gc-adapter.service
command -v restorecon >/dev/null 2>&1 && restorecon -v /etc/systemd/system/wii-u-gc-adapter.service || true
systemctl daemon-reload
systemctl enable --now wii-u-gc-adapter.service

echo "[6/6] Verificando estado..."
sleep 1
systemctl --no-pager status wii-u-gc-adapter.service || true
echo
echo "=== Controles detectados ==="
grep -i -B1 -A4 "Wii U GameCube Adapter" /proc/bus/input/devices || echo "Asegúrate de tener un control de GameCube enchufado al adaptador (y el cable USB negro conectado)."
echo
echo "¡Listo! Usa 'gc-adapter-mode status' para comprobar, 'gc-adapter-mode dolphin' para modo nativo en Dolphin, o 'gc-adapter-mode pc' para Steam/PC."
