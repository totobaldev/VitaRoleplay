# VitaRoleplay

Gamemode roleplay para SA-MP.

## Requisitos
- Servidor SA-MP 0.3.7
- Plugins requeridos (segun `server.cfg.example`)

## Configuracion rapida
1. Copia `server.cfg.example` a `server.cfg`.
2. Cambia `rcon_password` por una clave segura.
3. Ajusta puerto, hostname y plugins segun tu entorno.
4. Compila el gamemode en Pawno si realizas cambios en `.pwn`.

## Estructura
- `gamemodes/`: gamemode principal y fuentes
- `filterscripts/`: filterscripts del servidor
- `npcmodes/`: NPC modes y recordings
- `include/`: includes base
- `pawno/`: editor/compilador y includes adicionales

## Nota de seguridad
No publiques `server.cfg` real ni credenciales de base de datos.
