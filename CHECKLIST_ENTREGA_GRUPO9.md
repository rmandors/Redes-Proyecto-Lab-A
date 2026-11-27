# Checklist de entrega · Grupo 9

Esta carpeta es la entrega. Tiene la estructura que pide el enunciado, más los textos en Markdown.

```
Grupo_9_Proyecto/
  Fase_1_grupo_9.md
  GUIA_FASE2_GRUPO9.md
  Fase_3_grupo_9.md
  CHECKLIST_ENTREGA_GRUPO9.md
  proyecto/
  evidencias/
  pcap/
    f2_cliente.pcap
    f2_interno.pcap
```

Las capturas ya están con el nombre definitivo. `captura_2.1_celular.png` es el `wg show` del celular de Jorge (`10.9.100.4`). `evidencias_fase1/image.png` no se copió: la vecindad OSPF todavía estaba en Init.

La prohibición de llaves privadas aplica al informe y a las capturas. Los `wg0.conf` sí van dentro de `proyecto/`.

## Lo que todavía no está en esa carpeta

| Falta | Dónde conseguirlo | Responsable |
|---|---|---|
| `proyecto/empresa/borde/wireguard/wg0.conf` | Ubuntu `ubunturedesg9`, después de `preparar_servidor.sh` y de cada `registrar_cliente.sh`. Tiene que traer un peer por cliente. La llave del contenedor cambió entre las capturas; vale la de este archivo | Integrante 2 |
| `proyecto/empresa/borde/wireguard/wg0.pub` | Mismo directorio en la Ubuntu | Integrante 2 |
| `proyecto/cliente/wg0.conf` | Lo crea `fase2/crear_cliente_contenedor.sh` en la Ubuntu | Integrante 2 |
| `informe.pdf` | Secciones de abajo. Al redactarlo, no pegar ninguna línea `PrivateKey` | Todo el grupo |
| `evidencias/captura_2.1_handshakes.png` | Un solo `wg show` con handshake reciente de `.2`, `.3` y `.4` a la vez | Integrante 2 |
| `evidencias/captura_2.2_celular_tunel.png` | App de WireGuard del celular de Jorge: dirección, endpoint y AllowedIPs, sin llave privada | Integrante 3 |
| `evidencias/captura_2.2_mac_interfaz.png` | `ifconfig utun8` o la pantalla del túnel en el Mac. Si el Mac no cuenta como otra red, la serie 2.2 se toma en la PC `10.9.100.5` | Integrante 3 |

Si el único cliente real termina siendo el celular, la captura del lado cliente pasa a ser `pcap/f2_borde.pcap` (tcpdump en `eth0` de borde) y reemplaza a `f2_cliente.pcap`.

## informe.pdf

| Sección | Fuente | Responsable |
|---|---|---|
| Portada, resumen, problemas, conclusiones | Falta redactarlas | Todo el grupo |
| Equipos | Tabla de [Fase_3_grupo_9.md](Fase_3_grupo_9.md). El celular es de Jorge. Falta confirmar la red de la Ubuntu | Integrante 3 |
| Fase 1, captura 1.1 y pregunta 1.1 | [Fase_1_grupo_9.md](Fase_1_grupo_9.md) | Integrante 1 |
| Servidor, playit, captura 2.1, preguntas 2.1 y 2.2 | [GUIA_FASE2_GRUPO9.md](GUIA_FASE2_GRUPO9.md), secciones 2, 5 y 8 | Integrante 2 |
| Clientes, captura 2.2 y pregunta 2.5 | [Fase_3_grupo_9.md](Fase_3_grupo_9.md) | Integrante 3 |
| Capturas 2.3 y 2.4, preguntas 2.3 y 2.4 | Falta redactarlas. Las imágenes y los pcap ya están en `Grupo_9_Proyecto` | Integrante 4 |

## Antes de cerrar el zip

- Jorge responde si la Ubuntu UTM corre en el MacBook de `10.9.100.2`. El criterio y las dos salidas están en [Fase_3_grupo_9.md](Fase_3_grupo_9.md).
- El panel de playit sigue publicando UDP hacia `127.0.0.1:51820` en `147.185.221.213:12015`. Si el puerto cambió, se actualizan los clientes y la sección de configuración de la fase 3.
- `sudo containerlab deploy` de `empresa/` levanta OSPF y `wg0` sin pasos extra, con los `wg0.conf` ya copiados.
- Ninguna captura ni el PDF muestran una llave privada.
