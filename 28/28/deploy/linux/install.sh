#!/usr/bin/env bash
set -euo pipefail

if [[ "${EUID}" -ne 0 ]]; then
  echo "Execute como root: sudo bash deploy/linux/install.sh"
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
DEST="${DEST:-/opt/plaza-lazer}"
MODE="${1:-auto}"

echo "Publicando Plaza Residence em ${DEST}"
mkdir -p "${DEST}/css" "${DEST}/js" "${DEST}/homeassistant"
cp -a "${ROOT}/index.html" "${ROOT}/serve.mjs" "${DEST}/"
cp -a "${ROOT}/css/." "${DEST}/css/"
cp -a "${ROOT}/js/." "${DEST}/js/"
cp -a "${ROOT}/homeassistant/." "${DEST}/homeassistant/"

if [[ "${MODE}" == "auto" ]]; then
  if command -v nginx >/dev/null 2>&1; then
    MODE="nginx"
  elif command -v node >/dev/null 2>&1 || command -v nodejs >/dev/null 2>&1; then
    MODE="node"
  else
    echo "Instale nginx ou Node.js 18+:"
    echo "  apt update && apt install -y nginx"
    echo "  # ou: apt install -y nodejs"
    exit 1
  fi
fi

if [[ "${MODE}" == "nginx" ]]; then
  if ! command -v nginx >/dev/null 2>&1; then
    apt-get update
    apt-get install -y nginx
  fi
  install -m 644 "${SCRIPT_DIR}/nginx-plaza-lazer.conf" /etc/nginx/sites-available/plaza-lazer
  ln -sfn /etc/nginx/sites-available/plaza-lazer /etc/nginx/sites-enabled/plaza-lazer
  rm -f /etc/nginx/sites-enabled/default
  nginx -t
  systemctl enable --now nginx
  systemctl reload nginx
  PORT_INFO="80"
elif [[ "${MODE}" == "node" ]]; then
  NODE_BIN="$(command -v node || command -v nodejs || true)"
  if [[ -z "${NODE_BIN}" ]]; then
    apt-get update
    apt-get install -y nodejs
    NODE_BIN="$(command -v node || command -v nodejs)"
  fi
  sed "s|/usr/bin/node|${NODE_BIN}|" "${SCRIPT_DIR}/plaza-lazer.service" \
    > /etc/systemd/system/plaza-lazer.service
  chown -R www-data:www-data "${DEST}"
  systemctl daemon-reload
  systemctl enable --now plaza-lazer
  PORT_INFO="5030"
else
  echo "Modo inválido: ${MODE} (use nginx ou node)"
  exit 1
fi

echo
echo "Painel publicado."
echo "Local:  http://127.0.0.1:${PORT_INFO}"
hostname -I 2>/dev/null | tr " " "\n" | awk -v p="${PORT_INFO}" 'NF{print "Rede:   http://" $1 (p=="80"?"":":" p)}'
echo
echo "Pacotes Home Assistant em ${DEST}/homeassistant"
echo "  copie packages/ para /config/packages/ do HA"
