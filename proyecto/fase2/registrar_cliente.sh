#!/usr/bin/env bash
set -euo pipefail
if [[ $# -ne 2 ]]; then
  echo 'Uso: ./registrar_cliente.sh NUMERO_VPN CLAVE_PUBLICA' >&2
  echo 'Ejemplo: ./registrar_cliente.sh 2 <clave_publica_del_cliente>' >&2
  exit 2
fi
NUM="$1"
PUB="$2"
if ! [[ "$NUM" =~ ^[0-9]+$ ]] || (( 10#$NUM < 2 || 10#$NUM > 254 )); then
  echo 'Numero VPN valido: 2 a 254 (servidor usa 1)' >&2; exit 2
fi
if ! [[ "$PUB" =~ ^[A-Za-z0-9+/]{43}=$ ]]; then
  echo 'La clave publica debe ser base64 WireGuard (44 caracteres)' >&2; exit 2
fi
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="$ROOT/empresa/borde/wireguard/wg0.conf"
[[ -f "$CONF" ]] || { echo 'Primero ejecuta preparar_servidor.sh' >&2; exit 1; }
if grep -qF "$PUB" "$CONF"; then
  echo 'Esta clave publica ya esta registrada' >&2; exit 1
fi
# Evita que dos clientes reciban la misma direccion.
if grep -Eq "^AllowedIPs[[:space:]]*=[[:space:]]*10\.9\.100\.${NUM}/32([[:space:]]*)$" "$CONF"; then
  echo "La IP 10.9.100.${NUM} ya esta asignada" >&2; exit 1
fi
umask 077
cat >> "$CONF" <<EOF

[Peer]
# Cliente VPN $NUM
PublicKey = $PUB
AllowedIPs = 10.9.100.$NUM/32
EOF
chmod 600 "$CONF"
echo "Cliente 10.9.100.$NUM/32 registrado en wg0.conf."
if command -v docker >/dev/null && docker ps --format '{{.Names}}' | grep -Fxq clab-empresa-borde; then
  if docker exec clab-empresa-borde wg show wg0 >/dev/null 2>&1; then
    docker exec clab-empresa-borde wg set wg0 peer "$PUB" allowed-ips "10.9.100.$NUM/32"
    echo 'Peer agregado tambien a wg0 en ejecucion (sin reiniciar el tunel).'
  else
    echo 'wg0 no esta activo: despliega/reinicia el laboratorio despues.'
  fi
fi
