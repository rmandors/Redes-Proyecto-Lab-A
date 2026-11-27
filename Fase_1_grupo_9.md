# Fase 1. Red de la empresa · Grupo 9

La topología conecta las oficinas y los servidores mediante el router interno. El router borde enlaza la red de la empresa con los clientes de la VPN en la fase 2. Los dos routers tienen habilitado el reenvío IPv4.

| Segmento | Direcciones |
|---|---|
| Enlace entre routers | borde eth1 (10.9.0.1/30) e interno eth1 (10.9.0.2/30) |
| Oficinas | pc1 (10.9.1.10/24), puerta de enlace interno eth2 (10.9.1.1) |
| Servidores | srv1 (10.9.2.10/24), puerta de enlace interno eth3 (10.9.2.1) |
| VPN en la fase 2 | borde wg0 (10.9.100.1/24) |

Los routers intercambian rutas con OSPF en el área 0 por eth1. Interno anuncia las redes de oficinas y servidores. Borde conserva la ruta por defecto de eth0 y tiene configurado el anuncio de la red VPN para cuando se active wg0. Las interfaces hacia los equipos finales son pasivas en OSPF.

## Captura 1.1

![Tabla de rutas de borde](evidencias/captura_1.1_borde.png)

![Tabla de interno y ping de pc1 a srv1](evidencias/captura_1.1_interno_ping.png)

![HTTP de pc1 a srv1](evidencias/captura_1.1_http.png)

Los routers borde e interno establecieron la vecindad OSPF. En la tabla de borde, las redes de oficinas y servidores aparecen con 10.9.0.2 como siguiente salto. En interno, ambas redes están directamente conectadas. Desde pc1 se enviaron cuatro solicitudes de ping a srv1 y se recibieron las cuatro respuestas. El servidor también respondió con HTTP/1.0 200 OK, lo que confirmó el acceso al servicio web desde la red de oficinas.

## Pregunta 1.1

Interno aprende la ruta hacia 10.9.100.0/24 mediante OSPF. Cuando se activa wg0, borde tiene esa red directamente conectada y la anuncia a interno. Interno puede entonces reenviar los paquetes destinados a los clientes VPN al siguiente salto 10.9.0.1. Sin esa ruta, una solicitud del cliente podría llegar a srv1, pero su respuesta se perdería en interno, que en esta topología tampoco tiene ruta por defecto. Por eso el cliente no recibiría respuesta al ping ni podría completar una conexión HTTP.
