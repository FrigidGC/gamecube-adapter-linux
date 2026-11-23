#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Ejecuta este script con sudo: sudo bash $0"
  exit 1
fi

echo "[1/4] Deteniendo y deshabilitando servicio systemd..."
systemctl disable --now wii-u-gc-adapter.service 2>/dev/null || true
rm -f /etc/systemd/system/wii-u-gc-adapter.service
systemctl daemon-reload

echo "[2/4] Eliminando reglas udev..."
rm -f /etc/udev/rules.d/51-gcadapter.rules /etc/udev/rules.d/60-steam-input.rules
udevadm control --reload-rules

echo "[3/4] Eliminando configuración de uinput..."
rm -f /etc/modules-load.d/uinput.conf

echo "[4/4] Eliminando binarios de /usr/local/bin..."
rm -f /usr/local/bin/wii-u-gc-adapter /usr/local/bin/gc-adapter-mode

echo "Desinstalación completada."
