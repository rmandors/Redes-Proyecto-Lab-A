# Grupo 9 — Acceso remoto con VPN

Red de la empresa en Containerlab, con OSPF entre borde e interno y WireGuard en borde. El único cliente externo de la prueba final es el celular en datos móviles. El contenedor `10.9.100.3` es el segundo cliente. El informe de esa prueba es `informe.pdf`. `Informe_Grupo_9.docx` es la fuente de ese PDF.

## Despliegue

Hace falta Docker. El grupo ya está sustituido en los archivos: no hay que correr `asignar_grupo.sh`.

```bash
cd proyecto/imagen && docker build -t frr-wg:10.2.1 .
cd ../imagen/cliente && docker build -t cliente-wg:1.0 .
cd ../empresa && sudo containerlab deploy -t empresa.clab.yml
cd ../cliente && sudo containerlab deploy -t cliente.clab.yml
```

`empresa.clab.yml` monta `empresa/borde/wireguard/` en el contenedor y `wg-up` levanta `wg0` al arrancar. El contenedor monta `cliente/wg0.conf`.

Playit no forma parte de este repositorio. En la prueba el túnel UDP era `147.185.221.213:12015` (`stallion-biology.tun.ply.gg`) hacia `127.0.0.1:51820`, sin Proxy Protocol. El agente tiene que estar corriendo en el mismo equipo que Docker.

## Llaves

`wg0.conf` de borde y el del contenedor se generaron en esta máquina. La llave privada original de la prueba del 30 de noviembre no estaba en el repositorio: sigue en la Ubuntu `ubunturedesg9`.

La llave pública de borde de aquella prueba, la que tiene el celular, es `W81UbEpNQ+QQjmx8SCLA9KoqQX0TEndibJGUcQANQzc=`. La de estos archivos es la de `proyecto/empresa/borde/wireguard/wg0.pub`. Con este par, el contenedor sí cierra handshake con borde. El celular no, hasta que su túnel use la llave pública nueva o se reemplacen estos tres archivos por los de la Ubuntu:

- `proyecto/empresa/borde/wireguard/wg0.conf`
- `proyecto/empresa/borde/wireguard/wg0.pub`
- `proyecto/cliente/wg0.conf`

El peer `10.9.100.4` de `wg0.conf` usa la llave pública del celular de la prueba. No hay llaves privadas en el informe ni en las capturas.

## Entrega

`Grupo_9_Proyecto.zip` trae solo lo que pide el enunciado: `informe.pdf`, `proyecto/`, `evidencias/` y `pcap/`.
