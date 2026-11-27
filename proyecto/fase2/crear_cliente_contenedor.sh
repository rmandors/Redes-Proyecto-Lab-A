#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 1 || "$1" != *:* ]]; then
  echo 'Uso: ./crear_cliente_contenedor.sh HOST_PLAYIT:PUERTO_PUBLICO' >&2
  exit 2
fi
ENDPOINT="$1"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_PUB="$ROOT/empresa/borde/wireguard/wg0.pub"
CLIENT_CONF="$ROOT/cliente/wg0.conf"
[[ -s "$SERVER_PUB" ]] || { echo 'Primero ejecuta preparar_servidor.sh' >&2; exit 1; }
if [[ -s "$CLIENT_CONF" ]]; then
  echo 'Ya existe cliente/wg0.conf. No se sobreescribe para evitar perder llaves.' >&2
  exit 1
fi
command -v wg >/dev/null || { echo 'Instala wireguard-tools' >&2; exit 1; }
umask 077
PRIVATE="$(wg genkey)"
PUBLIC="$(printf '%s\n' "$PRIVATE" | wg pubkey)"
SERVER="$(cat "$SERVER_PUB")"
cat > "$CLIENT_CONF" <<EOF
[Interface]
Address = 10.9.100.3/24
MTU = 1280
PrivateKey = $PRIVATE

[Peer]
PublicKey = $SERVER
Endpoint = $ENDPOINT
AllowedIPs = 10.9.0.0/30, 10.9.1.0/24, 10.9.2.0/24, 10.9.100.0/24
PersistentKeepalive = 25
EOF
chmod 600 "$CLIENT_CONF"
unset PRIVATE
printf 'Cliente contenedor: 10.9.100.3; clave publica: %s\n' "$PUBLIC"
"$(dirname "${BASH_SOURCE[0]}")/registrar_cliente.sh" 3 "$PUBLIC"
