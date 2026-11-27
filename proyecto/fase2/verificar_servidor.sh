#!/usr/bin/env bash
set -euo pipefail
echo '=== Enrutamiento OSPF ==='
docker exec clab-empresa-borde vtysh -c 'show ip ospf neighbor'
echo '=== Estado de WireGuard ==='
docker exec clab-empresa-borde ip -br addr show wg0
docker exec clab-empresa-borde wg show wg0
echo '=== Ruta de retorno en interno ==='
docker exec clab-empresa-interno vtysh -c 'show ip route 10.9.100.0/24'
echo '=== Puerto UDP publicado en Docker ==='
docker port clab-empresa-borde 51820/udp
