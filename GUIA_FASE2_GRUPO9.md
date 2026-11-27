# Grupo 9 — Fase 2: servidor WireGuard y playit.gg

Usar estos archivos **despues** de revisar la Fase 1. Este paquete conserva la topologia y configuraciones OSPF del companero. No contiene llaves privadas ni directorios temporales de Containerlab.

## 1. Requisitos: en Ubuntu UTM

- Docker y Containerlab instalados, con la maquina virtual conectada a Internet.
- `sudo apt install -y wireguard-tools curl gpg`.
- Ejecutar los comandos siguientes desde `proyecto/`.

## 2. Generar servidor WireGuard (solo una vez)

```
cd proyecto
bash fase2/preparar_servidor.sh
```

Esto crea `empresa/borde/wireguard/wg0.conf` con `10.9.100.1/24`, puerto UDP `51820`, MTU `1280`, su llave privada y un archivo `wg0.pub` con solo la publica. **Nunca compartir la llave privada**.

## 3. Construir y desplegar la empresa

```
sudo docker build -t frr-wg:10.2.1 ./imagen
cd empresa
sudo containerlab deploy -t empresa.clab.yml
cd ..
sudo docker exec clab-empresa-borde wg show
sudo docker exec clab-empresa-interno vtysh -c 'show ip route 10.9.100.0/24'
```

Si el lab ya existia con wg0 desactivada, el archivo no carga por si solo: reactivar con `sudo docker exec clab-empresa-borde wg-quick up wg0` o destruir/recrear el laboratorio de forma controlada. No sobrescribir el trabajo de otras personas sin coordinación.

Si usas `sudo` para Docker, puedes ejecutar los scripts con `sudo` solo cuando necesiten hablar con Docker; las claves de servidor se crean con permisos restrictivos en el usuario local.

## 4. Clientes reales: la llave publica la genera cada dueno

Cliente real 1: `10.9.100.2/24`. Cliente contenedor opcional: `10.9.100.3/24`. Cada uno genera sus claves (por ejemplo, desde la app oficial WireGuard). En el servidor, registrar la llave PUBLICA del cliente desde `proyecto/`:

```
bash fase2/registrar_cliente.sh 2 CLAVE_PUBLICA_DEL_CLIENTE
```

Si el script no puede hablar con Docker por permisos, registra de todos modos en el archivo y aplica la configuracion al reiniciar el lab; alternativamente usa `sudo docker exec clab-empresa-borde wg set wg0 peer CLAVE_PUBLICA_DEL_CLIENTE allowed-ips 10.9.100.2/32`.

Configuracion del cliente real:

```
[Interface]
Address = 10.9.100.2/24
MTU = 1280
PrivateKey = CLAVE_PRIVADA_CREADA_EN_ESE_CLIENTE

[Peer]
PublicKey = CLAVE_PUBLICA_DE_BORDE
Endpoint = HOST_PUBLICO_PLAYIT:PUERTO_PUBLICO_ASIGNADO
AllowedIPs = 10.9.0.0/30, 10.9.1.0/24, 10.9.2.0/24, 10.9.100.0/24
PersistentKeepalive = 25
```

No pongas la IP interna de borde como Endpoint del cliente remoto, sino el host y puerto que entrega playit.gg.

## 5. Instalar playit en la misma Ubuntu que Docker

Instalar desde el repositorio oficial https://packages.playit.gg/ (Ubuntu/Debian). Opcion manual:

```
sudo apt install -y curl gpg
curl -SsL https://packages.playit.gg/keys/playit.gpg | gpg --dearmor | sudo tee /usr/share/keyrings/playit.gpg >/dev/null
sudo chmod 0644 /usr/share/keyrings/playit.gpg
sudo curl -fsSL -o /etc/apt/sources.list.d/playit.list https://packages.playit.gg/repo-files/playit-debian.list
sudo apt update
sudo apt install -y playit
playit setup
sudo systemctl enable --now playit
```

Al ejecutar `playit setup`, reclamar el agente en la web y crear tunel **UDP**, destino local **127.0.0.1:51820**, Proxy Protocol **None**. Anotar host y puerto externo asignados, que pueden no ser 51820.

## 6. Si necesitas un cliente contenedor (uno solo real)

Una vez publicado playit y conocido el Endpoint:

```
cd proyecto
bash fase2/crear_cliente_contenedor.sh HOST_PUBLICO_PLAYIT:PUERTO_PUBLICO
sudo docker build -t cliente-wg:1.0 ./imagen/cliente
cd cliente
sudo containerlab deploy -t cliente.clab.yml
cd ..
```

Este script crea `cliente/wg0.conf` con una llave privada **solo en Ubuntu** y registra su llave publica en `borde`. Evitar ejecutar dos veces.

## 7. Verificar y guardar evidencia

```
sudo docker exec clab-empresa-borde wg show
sudo docker exec clab-empresa-interno vtysh -c 'show ip route 10.9.100.0/24'
sudo docker port clab-empresa-borde 51820/udp
```

La captura 2.1 solo esta completa cuando cada peer tiene `latest handshake` reciente. Con cada cliente activo, probar `ping 10.9.100.1`, `ping 10.9.2.10` y `http://10.9.2.10/` desde ese cliente. La respuesta interna debe usar OSPF hacia `borde`.

## 8. Respuestas para tu parte del informe

**Pregunta 2.1.** Solo el servidor debe poder recibir paquetes a traves del endpoint publico de playit.gg. Los clientes inician trafico UDP saliente, aun si estan detras de NAT/CGNAT; con `PersistentKeepalive = 25` mantienen la asignacion NAT activa. La disponibilidad de playit sustituye la necesidad de abrir puertos en el router de la empresa.

**Pregunta 2.2.** `wg show` muestra como endpoint la direccion IP y el puerto UDP **observados por borde** para cada peer, que pueden corresponder al agente de playit, al puente de Docker o a un proxy, no necesariamente a la IP publica original del cliente. No aparece la IP privada de su red domestica o movil porque NAT y playit sustituyen/reenvían el origen visible. La IP del tunel (10.9.100.N) aparece en `allowed ips`, no en `endpoint`.

**Captura 2.1:** `sudo docker exec clab-empresa-borde wg show` y `sudo docker exec clab-empresa-interno vtysh -c 'show ip route 10.9.100.0/24'`. No capturar el contenido completo del fichero `wg0.conf` con `PrivateKey` visible.

## 9. Problemas comunes

- `wg0` no existe: archivo ausente, no montado, o `wg-up` no se ejecuto; comprobar `docker logs clab-empresa-borde` y `docker exec clab-empresa-borde wg show`.
- `wg0` subio pero sin handshake: falta registrar peer, clave publica equivocada, endpoint playit incorrecto, agente sin conectar, UDP o Proxy Protocol equivocados.
- `wg show` tiene handshake pero falla ping: revisar `AllowedIPs`, `ip_forward`, OSPF de retorno y firewall del cliente.
- No correr `asignar_grupo.sh`: Grupo 9 ya esta sustituido en los archivos.
- Por seguridad se excluyeron de este ZIP los archivos generados `clab-empresa/.tls/ca/ca.key` y los secretos. El laboratorio se regenera en tu maquina.
