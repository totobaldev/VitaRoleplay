# VitaRoleplay - Gamemode Base

![VitaRoleplay Gamemode Base](assets/images/cover-gamemode-base.svg)

Base roleplay para SA-MP 0.3.7 en espanol. Incluye login/registro con MySQL, economia, chat IC/OOC por proximidad, sistema policial, robos, telefonia, concesionaria y utilidades de administracion.

## Descripcion corta para GitHub

VitaRoleplay Gamemode Base para SA-MP 0.3.7: login MySQL, sistema policial, telefonia, robos, inventario, concesionaria y comandos admin listos para expandir.

## Sistemas incluidos (extraido de gamemodes/bare.pwn)

![Mapa de sistemas](assets/images/sistemas-gamemode-base.svg)

- Registro y login con dialogos, actor de seleccion y persistencia en MySQL.
- Chat roleplay por proximidad: IC/OOC, susurro, grito, radio y megafono.
- Telefonia completa: compra de telefono, guia, llamadas entre jugadores y servicios 800, 911 y 555.
- Inventario y economia: dinero, coins, crack, medicamentos y gestion de armas.
- Sistema de ventas entre jugadores (/vender, /aceptar, /rechazar).
- Robos a tiendas (24/7 y sex shop) con cooldown, recompensa y alerta policial.
- Faccion policial: trabajo, rango, SWAT, uniforme, placa, radio, cargos y barrera LSPD.
- Vehiculos: arranque/detener, seguro, estacionar/localizar y concesionaria Grotti.
- Sistema de hospital y agonia con respawn medico y parking de hospital.
- Armas visibles en espalda y sistema de prendas/accesorios.
- Comandos administrativos (setadmin, darcoins, setskin, tp, modmenu, etc).

## Comandos clave

![Comandos principales](assets/images/comandos-clave.svg)

- Rol/Chat: `/n`, `/b`, `/gritar`, `/susurrar`, `/r`, `/megafono`.
- Telefono: `/llamar`, `/contestar`, `/colgar`, `/numero`, `/guia`.
- Inventario y consumo: `/inventario`, `/vender`, `/aceptar`, `/consumir`.
- Policia: `/uniforme policia`, `/armas`, `/chaleco`, `/placa`, `/barrera`, `/cargos`.
- Vehiculos: `/arrancar`, `/detener`, `/seguro`, `/estacionar`, `/localizar`.
- Admin: `/modmenu`, `/setadmin`, `/darcoins`, `/setskin`, `/tp`.

## Requisitos

- SA-MP 0.3.7 server
- Includes: `zcmd`, `sscanf2`, `a_mysql`, `streamer`
- Base de datos MySQL (en el codigo se usa `sampdb1v` como nombre por defecto)

## Configuracion rapida

1. Copia `server.cfg.example` a `server.cfg`.
2. Cambia `rcon_password` por una clave segura.
3. Ajusta host/usuario/password/database MySQL segun tu entorno.
4. Compila `gamemodes/bare.pwn` con Pawno.
5. Inicia el servidor y prueba los comandos base.

## Estructura principal

- `gamemodes/`: gamemode principal (`bare.pwn`)
- `filterscripts/`: filtros adicionales
- `npcmodes/`: NPC modes y recordings
- `include/`: includes base del servidor
- `pawno/`: editor/compilador e includes extendidos

## Politica de repositorio

Este repo esta orientado a codigo fuente. Binarios (`.exe`, `.dll`, `.amx`) y configuraciones sensibles quedan fuera por seguridad y limpieza de versionado.

## Nota de seguridad

No publiques `server.cfg` real, credenciales MySQL ni contrasenas de administracion.
