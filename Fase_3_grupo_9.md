# Fase 3. Clientes y conectividad · Grupo 9

Cada cliente tiene un solo peer, borde. El dueño de cada equipo genera su par de llaves y entrega solo la pública. El integrante 2 la registra en `wg0.conf` con `fase2/registrar_cliente.sh`. El tráfico hacia la empresa y entre clientes entra por el túnel y sale a Internet por el endpoint UDP de playit.

## Tabla de equipos

| Equipo | Función | Red | Dirección VPN | Dueño |
|---|---|---|---|---|
| Ubuntu `ubunturedesg9` (UTM) | PC de la empresa: containerlab y agente de playit | Pendiente de confirmar | borde `10.9.100.1/24` | Jorge |
| MacBook Pro (`jorge_almeida`) | Cliente WireGuard | WiFi `192.168.100.0/24` (origen `192.168.100.37` en `f2_cliente.pcap`), interfaz `utun8` | `10.9.100.2/24` | Jorge |
| Contenedor `clab-cliente-cliente` | Segundo cliente cuando hace falta otro extremo para ping y traceroute | Misma máquina que Docker; el túnel sale por el endpoint público de playit | `10.9.100.3/24` | Jorge |
| Celular de Jorge | Cliente WireGuard | Claro Ecuador 4G | `10.9.100.4/24` | Jorge |

La guía del servidor dice que la empresa corre en Ubuntu UTM y el shell del cliente Mac es `jorge_almeida@Jorges-MacBook-Pro-6`. Esos dos nombres no bastan para saber si la máquina virtual está dentro de ese MacBook. Jorge tiene que confirmarlo antes de cerrar la tabla.

- Si la Ubuntu corre en otra computadora, el Mac y el celular son clientes en redes distintas y la tabla de arriba queda válida.
- Si la Ubuntu corre en ese MacBook, el Mac no cuenta como equipo en otra red. La salida prevista es que el integrante 3 conecte su propia PC desde otra red como `10.9.100.5`: genera sus llaves, entrega solo la pública y Jorge ejecuta `bash fase2/registrar_cliente.sh 5 CLAVE_PUBLICA`. Se repite desde esa PC la captura 2.2. La alternativa del enunciado es dejar el celular como único cliente real, usar el contenedor para ping y traceroute entre clientes, y pasar la captura 2.3 a `tcpdump` en `eth0` de borde. Esa alternativa también cambia el trabajo del integrante 4.

El celular en Claro 4G cumple el requisito de al menos un cliente por datos móviles. Hay que volver a mirar el panel de playit y confirmar que el túnel UDP sigue en el puerto 12015 antes de reutilizar el endpoint.

## Configuración de los clientes

La misma plantilla vale para cada cliente. `N` es 2 en el Mac, 3 en el contenedor y 4 en el celular. La llave privada se crea y se queda en ese equipo. No va al informe ni a las capturas.

```
[Interface]
Address = 10.9.100.N/24
MTU = 1280
PrivateKey = <solo en ese equipo>

[Peer]
PublicKey = W81UbEpNQ+QQjmx8SCLA9KoqQX0TEndibJGUcQANQzc=
Endpoint = 147.185.221.213:12015
AllowedIPs = 10.9.0.0/30, 10.9.1.0/24, 10.9.2.0/24, 10.9.100.0/24
PersistentKeepalive = 25
```

La llave pública de borde sale de `wg show` en las evidencias 2.1. El endpoint es el destino UDP del tráfico WireGuard en `pcap/f2_cliente.pcap` y en la captura de Wireshark del cliente: `147.185.221.213` puerto `12015`. En el repositorio no hay un nombre `algo.playit.gg`; esa IP y ese puerto son los que el cliente usó.

MTU 1280 deja margen para la reencapsulación de playit. `AllowedIPs` incluye las tres redes de la empresa y `10.9.100.0/24`. Sin la red de la VPN, el ping entre clientes no entra al túnel. El enlace `10.9.0.0/30` permite que el traceroute muestre el salto `10.9.0.2`. `PersistentKeepalive = 25` mantiene el mapeo NAT, incluido el CGNAT de la red móvil.

En borde, cada peer queda con `AllowedIPs = 10.9.100.N/32`. En `Evidencia_21a.png` el `.2` es la llave `XyKk1XXbeErNaafpeqbS/puB1cmJQX709xHBZhRQ+Q4=` y el `.3` es `dqWoysLHIIWga1yycDRV1hIBMNwt0TYYvUjUnWLApTs=`. En `Evidencia_25c.png` el `.4` es `vvGng+t12NTZ51vL5o/eLYBgZRhZZ2w8+VPUR112+CA=` y el `.2` se repite, pero el `.3` aparece con otra llave pública (`ZmC2HSMosL1WfMFkLtAAbK1Vcnl1m+19bc1n31s+xyQ=`). La copia vigente es la de `wg0.conf` en la Ubuntu, no una llave copiada de una captura anterior.

## Captura 2.2

Mac, `10.9.100.2`. La ruta hacia srv1 sale por `utun8`. Cuatro ping a `10.9.2.10` con TTL 62 y 0 % de pérdida. HTTP devuelve el listado del directorio. El traceroute a srv1 hace tres saltos: `10.9.100.1`, `10.9.0.2`, `10.9.2.10`. El traceroute a `10.9.100.3` hace dos: `10.9.100.1` y el contenedor.

![Mac: ping, HTTP y traceroute](evidencias/captura_2.2_mac.png)

Contenedor, `10.9.100.3`. `wg0` tiene `10.9.100.3/24` y MTU 1280. Ping y HTTP a srv1 responden igual que en el Mac. El traceroute a srv1 repite los tres saltos y el traceroute a `10.9.100.2` pasa solo por `10.9.100.1`.

![Contenedor: dirección, ping, HTTP y traceroute](evidencias/captura_2.2_contenedor.png)

Esos dos traceroute muestran la topología hub-and-spoke: un cliente no habla directo con el otro. El paquete llega a borde, borde lo descifra y lo vuelve a cifrar hacia el segundo peer. El TTL 62 del ping a srv1 coincide con el paso por borde e interno.

Celular de Jorge, `10.9.100.4`. El centro de control muestra VPN activa sobre Claro EC 4G. El navegador abre `http://10.9.2.10` y recibe el listado del directorio. Para un celular el enunciado pide la configuración del túnel y el acceso a srv1 por navegador. La segunda parte está. La pantalla del túnel en la app de WireGuard todavía no está en la carpeta.

![Celular en Claro 4G con VPN](evidencias/captura_2.2_celular_red.png)

![Celular: HTTP a srv1](evidencias/captura_2.2_celular_http.png)

Faltan dos tomas para cerrar la captura 2.2:

1. En el celular, la pantalla del túnel en la app oficial de WireGuard, con dirección `10.9.100.4/24`, el endpoint `147.185.221.213:12015` y los AllowedIPs. La llave privada no debe verse. Guardarla como `captura_2.2_celular_tunel.png`.
2. En el Mac, `ifconfig utun8` o la pantalla equivalente del túnel, para mostrar la dirección `10.9.100.2/24` además del `route get` que ya está en `Evidencia_22a.png`. Guardarla como `captura_2.2_mac_interfaz.png`. Si el Mac no cuenta como otra red, esta toma se hace en la PC nueva `10.9.100.5`, junto con ping, HTTP y los dos traceroute.

## Pregunta 2.5

Si dos clientes de la VPN se comunican, el tráfico pasa por borde. El traceroute de `10.9.100.2` a `10.9.100.3`, y el inverso, tiene como único salto intermedio `10.9.100.1`. Borde descifra el paquete del primer cliente, comprueba que el origen sea el peer registrado y lo cifra de nuevo hacia el segundo. Los dos tramos UDP salen además por el relay de playit, porque ningún cliente publica su propio puerto: el contenedor también usa el endpoint público y el RTT ronda los 144 ms, igual que el del Mac.

Si borde falla, desaparece el único punto que descifra y vuelve a cifrar. Los clientes dejan de verse entre sí y dejan de llegar a srv1. Si playit falla, desaparece el camino UDP hasta borde y el efecto es el mismo. `captura_2.4_caida_playit.png` lo muestra con un ping continuo del contenedor a `10.9.2.10`: al detener y reiniciar el agente hay una ráfaga sin respuesta (secuencias 10 a 25) y el ping se recupera cuando el agente vuelve.

![Ping durante el reinicio de playit](evidencias/captura_2.4_caida_playit.png)

En una VPN P2P como ZeroTier el componente central solo coordina el encuentro de los peers. Los equipos intentan hablar directo y usan un relay solo cuando la conexión directa no se puede establecer. Caído el coordinador, una sesión directa que ya está establecida puede seguir. En esta VPN cliente-servidor, borde y playit están siempre en el camino de los datos.

## Pendientes de esta parte

- Jorge confirma si la Ubuntu UTM corre en el MacBook que usa `10.9.100.2`. Según la respuesta, se deja el Mac o se agrega la PC `10.9.100.5` y se anota en la tabla la red de esa PC.
- Confirmar en el panel de playit que el UDP sigue publicado en `147.185.221.213:12015`.
- Tomar `captura_2.2_celular_tunel.png` y `captura_2.2_mac_interfaz.png` (o la serie completa desde la PC nueva).
- Copiar desde la Ubuntu el `wg0.conf` vigente, para no documentar la llave vieja del contenedor.
