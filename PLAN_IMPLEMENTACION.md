# Plan de implementación · Grupo 9

Cierra lo que ya está demostrado y deja el informe en un borrador que se puede exportar a PDF en cuanto Jorge responda los bloqueos de [URGENTE.md](URGENTE.md). No hay forma, desde esta carpeta, de generar `wg0.conf`, de tomar la pantalla del celular ni de saber si la Ubuntu corre dentro del MacBook.

El borrador armado con el material actual es [Informe_Grupo_9.docx](Informe_Grupo_9.docx). El PDF final del enunciado sigue llamándose `informe.pdf`.

## Ya se puede dar por cerrado

| Pieza | Dónde está |
|---|---|
| OSPF de borde e interno, captura 1.1 y pregunta 1.1 | `frr.conf`, [Informe_Grupo_9.docx](Informe_Grupo_9.docx), tres PNG en `evidencias/` |
| Servidor WireGuard en las pruebas, preguntas 2.1 y 2.2 | [GUIA_FASE2_GRUPO9.md](GUIA_FASE2_GRUPO9.md), `captura_2.1_wg.png`, `captura_2.1_celular.png`, `captura_2.1_ruta_interno.png` |
| Clientes Mac, contenedor y celular, pregunta 2.5 | [Informe_Grupo_9.docx](Informe_Grupo_9.docx) y las capturas 2.2, salvo la pantalla del túnel |
| Captura 2.4 y su lectura | `captura_2.4_caida_playit.png` y `Parte_4_Grupo_9.docx`. Los números coinciden: secuencias 1–9, corte 10–25, recuperación 26–38, 42,1053 % de pérdida |
| Texto de las preguntas 2.3 y 2.4 | `Parte_4_Grupo_9.docx`. La explicación del recorrido sirve. Las figuras que cita no coinciden con los pcap del repo |
| Topología y scripts | `proyecto/empresa/empresa.clab.yml`, `proyecto/fase2/` |

## Orden de trabajo

### Paso 1. Decisión de equipos

Jorge responde el punto 1 de [URGENTE.md](URGENTE.md) antes de retocar evidencias.

- Camino A, Ubuntu en otra máquina. Se conserva el Mac `10.9.100.2`. La captura 2.3 actual cumple el enunciado: Wireshark en la interfaz física del cliente y `tcpdump` en `eth3` de interno. Hay que reescribir en el informe la parte 4 para que describa `10.9.100.2` y `f2_cliente.pcap`, no `f2_borde.pcap`.
- Camino B, Ubuntu dentro del Mac, y no hay otra PC. El celular es el único cliente real. Se repiten la captura 2.3 y `f2_interno.pcap` como dice el punto 5 de [URGENTE.md](URGENTE.md). El texto de `Parte_4_Grupo_9.docx` pasa al informe casi como está.
- Camino C, Ubuntu dentro del Mac, y hay otra PC. Esa PC entra como `10.9.100.5`. Se repite la serie 2.2 desde esa red. La 2.3 se toma en su interfaz física.

Quien integra el informe cambia solo la tabla de equipos y los pies de la captura 2.3. El resto de las fases no depende de esta respuesta.

### Paso 2. Archivos para que el laboratorio levante solo

En la Ubuntu, con el lab que ya hizo las pruebas:

```bash
cd proyecto
ls -l empresa/borde/wireguard/wg0.conf empresa/borde/wireguard/wg0.pub cliente/wg0.conf
sudo docker exec clab-empresa-borde wg show
```

Se copian esos tres archivos al repo, en las mismas rutas. `wg show` tiene que listar un peer por cliente que vaya a quedar en la tabla. Si falta el `.5` del camino C:

```bash
bash fase2/registrar_cliente.sh 5 LLAVE_PUBLICA_DE_ESA_PC
```

Comprobar el despliegue limpio, que es requisito del enunciado:

```bash
cd empresa
sudo containerlab destroy -t empresa.clab.yml
sudo containerlab deploy -t empresa.clab.yml
sudo docker exec clab-empresa-borde wg show
sudo docker exec clab-empresa-interno vtysh -c 'show ip route 10.9.100.0/24'
```

`wg0` tiene que existir sin `wg-quick up` manual. Interno tiene que aprender `10.9.100.0/24` por OSPF vía `10.9.0.1`.

Esos conf van en el zip. No se commitean. Antes de cualquier `git add`:

```bash
printf '%s\n' 'proyecto/empresa/borde/wireguard/wg0.conf' 'proyecto/empresa/borde/wireguard/wg0.pub' 'proyecto/cliente/wg0.conf' >> .gitignore
```

`wg0.pub` no es secreto, pero se versiona junto con el par y es más simple dejar los tres fuera del remoto.

### Paso 3. Evidencias que faltan, en una sola sesión

Con los tres clientes conectados (o dos, si se descartó el Mac):

1. `sudo docker exec clab-empresa-borde wg show` y guardar `evidencias/captura_2.1_handshakes.png`. Cada peer con `latest handshake` de pocos segundos.
2. En el celular, pantalla del túnel sin llave privada: `evidencias/captura_2.2_celular_tunel.png`.
3. En el Mac, o en la PC nueva si el Mac no cuenta: `ifconfig utun8` (o la interfaz que muestre `10.9.100.N/24`) como `evidencias/captura_2.2_mac_interfaz.png`. En el camino C, en la misma toma van ping, HTTP y traceroute a srv1 y al otro cliente.
4. Solo en el camino B, los dos `tcpdump` del punto 5 de [URGENTE.md](URGENTE.md), mientras el celular abre `http://10.9.2.10`. Copiarlos con `docker cp` a `pcap/f2_borde.pcap` y `pcap/f2_interno.pcap`. Reemplazar `f2_cliente.pcap` en el zip. El de interno tiene que mostrar origen `10.9.100.4`.
5. Mirar el panel de playit. Si el UDP ya no es `147.185.221.213:12015`, anotar el endpoint nuevo y actualizar clientes e informe.

### Paso 4. Pasar el borrador a `informe.pdf`

[Informe_Grupo_9.docx](Informe_Grupo_9.docx) ya trae portada en borrador, resumen, equipos, fase 1, fase 2 con las preguntas 2.1 a 2.5, los problemas que las guías ya documentan y unas conclusiones marcadas como borrador. Las figuras insertadas son las de `evidencias/`.

Al volver del paso 3:

- Sustituir la nota de la portada por el curso, la fecha y la lista oficial.
- Quitar las marcas de pendiente que ya se hayan cerrado.
- Si el camino es A, reemplazar la sección 2.3 por la descripción del Mac que ya está en el docx y no por el texto del celular de `Parte_4_Grupo_9.docx`.
- Si el camino es B, sustituir las dos figuras 2.3 y el párrafo que dice que el origen interno es `10.9.100.2`.
- Exportar a `informe.pdf`. Revisar que ninguna página muestre una línea `PrivateKey`. Las capturas actuales de `wg show` dicen `private key: (hidden)`; las nuevas tienen que quedar igual.
- `GUIA_FASE2_GRUPO9.md` se queda en el repo para volver a armar el servidor. No va dentro del PDF. El docx ya dejó solo la parte que el enunciado pide.

### Paso 5. Zip

El enunciado pide `Grupo_9_Proyecto.zip` con esta raíz:

```
Grupo_9_Proyecto/
  informe.pdf
  proyecto/
  evidencias/
  pcap/
```

Los Markdown, este plan, `URGENTE.md` y el `.docx` pueden ir en el repo. No hacen falta dentro del zip. `f2_cliente.pcap` pesa 136 MB y GitHub ya lo guarda con Git LFS. El zip de la entrega sí debe llevar el pcap completo, no el puntero de LFS. Comprobarlo al armar el zip: `file pcap/f2_cliente.pcap` tiene que decir `pcap capture file`, no `ASCII text`.

## Qué no hace falta rehacer

- No volver a correr la fase 1. La vecindad OSPF en `Full/DR` y el ping y el HTTP de pc1 a srv1 ya están.
- No volver a hacer la caída de playit. La captura 2.4 ya cumple.
- No regenerar llaves si `wg0.conf` de la Ubuntu sigue siendo el de las pruebas. Regenerarlas obliga a rehacer handshakes, capturas 2.1 y 2.2 y los pcap.
