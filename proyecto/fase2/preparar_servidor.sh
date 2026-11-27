#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="$ROOT/empresa/borde/wireguard"
CONF="$DIR/wg0.conf"
PUB="$DIR/wg0.pub"
command -v wg >/dev/null || { echo 'Falta wireguard-tools (sudo apt install wireguard-tools)' >&2; exit 1; }
umask 077
mkdir -p "$DIR"
chmod 700 "$DIR"
if [[ -e "$CONF" ]]; then
  echo "No se sobrescribe una configuracion existente: $CONF" >&2
  echo 'Para ver la clave publica: cat empresa/borde/wireguard/wg0.pub' >&2
  exit 1
fi
PRIVATE="$(wg genkey)"
PUBLIC="$(printf '%s\n' "$PRIVATE" | wg pubkey)"
printf '%s\n' "$PUBLIC" > "$PUB"
cat > "$CONF" <<EOF
[Interface]
Address = 10.9.100.1/24
ListenPort = 51820
MTU = 1280
PrivateKey = $PRIVATE
EOF
chmod 600 "$CONF" "$PUB"
unset PRIVATE
echo "Servidor creado: $CONF"
echo 'Clave publica de borde (SI se comparte con clientes):'
printf '%s\n' "$PUBLIC"
echo 'Todavia NO hay peers: registrar clientes antes de probar el handshake.'
