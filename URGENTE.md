# Urgente · Grupo 9

Lo de abajo no se puede cerrar desde este repositorio. Cada ítem bloquea el zip o cambia evidencias que ya están escritas. El orden es el de dependencia: el 1 decide el 4 y el 5.

## 1. Jorge: ¿la Ubuntu UTM corre dentro del MacBook de `10.9.100.2`?

El shell de la empresa es `jorge@ubunturedesg9`. El cliente Mac es `jorge_almeida@Jorges-MacBook-Pro-6`. Con eso no se sabe si son la misma máquina.

- Si la Ubuntu está en otra computadora, el Mac (`10.9.100.2`, WiFi `192.168.100.37`) y el celular (`10.9.100.4`, Claro 4G) son clientes en redes distintas. La tabla de equipos del informe queda válida. La captura 2.3 puede seguir siendo `pcap/f2_cliente.pcap` más `pcap/f2_interno.pcap`.
- Si la Ubuntu está dentro de ese MacBook, el Mac no cuenta como otra red. Hay dos salidas del enunciado: conectar otra PC como `10.9.100.5`, o dejar el celular como único cliente real, el contenedor para ping y traceroute, y pasar la captura del cliente a `pcap/f2_borde.pcap` (`tcpdump` en `eth0` de borde).

`Parte_4_Grupo_9.docx` ya está escrito como si el celular fuera el único cliente real y pide no usar las capturas del Mac. Las evidencias del repo son las del Mac. Hasta esta respuesta, el informe y la parte 4 describen escenarios distintos.

## 2. Jorge: copiar los tres archivos de WireGuard que no están en el repo

En `proyecto/empresa/borde/wireguard/` solo está `plantilla.ejemplo`. Sin estos archivos `containerlab deploy` no levanta `wg0`:

| Archivo | Dónde está |
|---|---|
| `proyecto/empresa/borde/wireguard/wg0.conf` | Ubuntu, después de `preparar_servidor.sh` y de cada `registrar_cliente.sh`. Un peer por cliente |
| `proyecto/empresa/borde/wireguard/wg0.pub` | El mismo directorio |
| `proyecto/cliente/wg0.conf` | Lo crea `fase2/crear_cliente_contenedor.sh` |

La llave pública del contenedor cambió entre capturas (`dqWoysLHIIWga1yycDRV1hIBMNwt0TYYvUjUnWLApTs=` en `captura_2.1_wg.png`, `ZmC2HSMosL1WfMFkLtAAbK1Vcnl1m+19bc1n31s+xyQ=` en `captura_2.1_celular.png`). Vale la del `wg0.conf` vigente, no la de una captura anterior.

Esos archivos sí van en el zip de entrega. No van en el PDF ni en capturas. No se deben pushear a GitHub: traen `PrivateKey`.

## 3. Jorge: un `wg show` con los tres handshakes a la vez

`captura_2.1_wg.png` muestra handshake reciente de `.2` (3 s) y `.3` (19 s). El peer `.4` queda cortado. `captura_2.1_celular.png` muestra handshake del `.4` (`Now`) y a `.2` y `.3` sin handshake. Falta `evidencias/captura_2.1_handshakes.png`: un solo `wg show` con handshake reciente de `.2`, `.3` y `.4`.

```bash
sudo docker exec clab-empresa-borde wg show
```

## 4. Capturas de túnel que el enunciado pide y no están

- `evidencias/captura_2.2_celular_tunel.png`. App de WireGuard del celular: dirección `10.9.100.4/24`, endpoint y AllowedIPs. La llave privada no puede verse. El centro de control y el HTTP del celular ya están.
- `evidencias/captura_2.2_mac_interfaz.png`. `ifconfig utun8` o la pantalla del túnel, con `10.9.100.2/24`. Si el punto 1 descarta al Mac, esta toma se hace en la PC `10.9.100.5` junto con ping, HTTP y los dos traceroute.

## 5. Evidencia 2.3, solo si el punto 1 descarta al Mac

Hoy `pcap/f2_cliente.pcap` (136 MB) es Wireshark en el Mac `192.168.100.37` hacia `147.185.221.213:12015`. `pcap/f2_interno.pcap` son 17 paquetes de `10.9.100.2` a `10.9.2.10` (ICMP y `GET /`). No existe `pcap/f2_borde.pcap`.

Si el celular queda como único cliente real, hay que repetir el acceso a `http://10.9.2.10` desde `10.9.100.4` y capturar a la vez:

```bash
sudo docker exec clab-empresa-borde tcpdump -i eth0 -w /tmp/f2_borde.pcap
sudo docker exec clab-empresa-interno tcpdump -i eth3 -w /tmp/f2_interno.pcap
```

El pcap de interno de esa prueba tiene que mostrar origen `10.9.100.4`, no `10.9.100.2`. Después se actualizan las figuras del informe. Si el Mac sí cuenta, esta repetición no hace falta y hay que corregir `Parte_4_Grupo_9.docx`, que hoy pide descartar esas capturas.

## 6. Jorge: el panel de playit

Los clientes y el pcap usan `147.185.221.213:12015`, UDP hacia `127.0.0.1:51820`, sin Proxy Protocol. Hay que confirmar que el túnel sigue publicado ahí. Si el puerto cambió, se actualizan los clientes y la sección de configuración del informe.

## 7. Lista oficial para la portada

En el material aparecen Jorge Almeida, Andrés Greffa y Raymond Portilla. Faltan el nombre oficial del curso, la fecha de entrega y confirmar si esos tres son todos los integrantes.
