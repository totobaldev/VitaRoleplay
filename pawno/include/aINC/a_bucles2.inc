/*******************************************************************************

			a_bucles > include
		--------------------------

	Descripción
		bucles precisos y exactos, veloces y mejores.
	Versión
	    0.0.1       >       14-06-2013
	Actualizaciones e informaciones
	    14-06-2013  ;
			publicación primera versión (0.0.1)
	Agradecimientos
	    > SA-MP Team <			contribuir a SA-MP
		> Kalcor <          	creación de SA-MP
		> Kalcor <          	modificación de PAWN
		> ITB CompuPhase <      creación de PAWN
	Créditos
	    DesingMyCry/Alparkom - Código; inicio del script y finalización del mismo

*******************************************************************************/

#if defined _bucles_included
	#endinput
#endif
#define _bucles_included

//||		Versión del include
#define VERSION 0.0.3

#define INVALID_FOREACH_ITEM (65535)

//Nuevo TAG Bucle para declarar un nuevo bucle
#define Bucle:%0<%1> 	%0[%1+1],						aB@%0[%1],					aB@@%0[%1],				aB@@@%0 = %1,								aB@@@@%0
//		TagVar			Contenedor de los valores		0 =< Números <= %1			Cantidades de aB@%0 	Contenedor de los tamaños				Número de valores actuales

#define forArray(%0) for(new i = 0; i < sizeof(%0); i++) aB@@@%0[i] = sizeof(%0[])-1

/*******************************************************************************

	forEach
	    crea repeticiones exactas sin tener que esperar a comprobar
	    los posibles problemas

	native forEach();
	
*******************************************************************************/
#define forEach(%0:%1)										\
for 														\
(															\
	new %0 = %1[0], %0@aB@tmp@;								\
	%0@aB@tmp@ < aB@@@@%1;									\
	%0 = %1[++%0@aB@tmp@]									\
)

#define forAs(%0) %0@aB@tmp@

#define forUl(%0,%1) (forIndex(%0, forTo(%0)-1) == %1)

#define forAg(%0,%1) forAg_(%0, aB@%0, aB@@%0, aB@@@@%0, aB@@@%0, %1)

#define forIndex(%0,%1) forIndex_(%0, aB@@@@%0, %1)
stock forIndex_(variable[], valores, index)
{
	//if(-1 >= index >= valores) return INVALID_FOREACH_ITEM;
	if(index >= valores || index <= -1) return INVALID_FOREACH_ITEM;

	return variable[index];
}

stock forAg_(variable[], celdas[], cantidades[], &valores, maximo, valor)
{
	if(valores >= maximo) return INVALID_FOREACH_ITEM;

	if(0 <= valor <= maximo-1)
		celdas[valor] = valores, cantidades[valor]++;

	variable[valores] = valor;
	
	return valores++;
}

#define forEl(%0,%1) forEl_(%0, aB@%0, aB@@%0, aB@@@@%0, aB@@@%0, %1)

stock forEl_(variable[], celdas[], cantidades[], &valores, maximo, valor)
{
	if(!valores) return 0;
	
	if(0 <= valor <= maximo-1)
	{
		if(cantidades[valor])
		{
			for(new i = celdas[valor]; i < valores; i++)
			{
				variable[i] = variable[i+1];
				celdas[variable[i]] = i;
			}
			valores--;
			
			if(--cantidades[valor] >= 1)
			{
				for(new i = 0; i < maximo; i++)
					if(variable[i] == valor)
						celdas[valor] = i;
			}

			return 1;
		}
		return 0;
	}
	else
	{
		for(new i = 0; i < valores; i++)
		{
			if(variable[i] == valor)
			{
				for(new i2 = i; i2 < valores; i2++)
					variable[i2] = variable[i2+1];

				valores--;

				return 1;
			}
		}
	}
	
	return 0;
}

#define forElS(%0,%1) forElS_(%0, aB@%0, aB@@%0, aB@@@@%0, aB@@@%0, %1, %1@aB@tmp@)

stock forElS_(variable[], celdas[], cantidades[], &valores, maximo, valor, &repeticion)
{
	if(!valores) return 0;
	
	if(0 <= valor <= maximo-1)
	{
		if(cantidades[valor])
		{
			for(new i = celdas[valor]; i < valores; i++)
			{
				variable[i] = variable[i+1];
				celdas[variable[i]] = i;
			}
			valores--;
			
			if(--cantidades[valor] >= 1)
			{
				for(new i = 0; i < maximo; i++)
					if(variable[i] == valor)
						celdas[valor] = i;
			}

			repeticion--;

			return 1;
		}
		return 0;
	}
	else
	{
		for(new i = 0; i < valores; i++)
		{
			if(variable[i] == valor)
			{
				for(new i2 = i; i2 < valores; i2++)
					variable[i2] = variable[i2+1];

				valores--;
				repeticion--;

				return 1;
			}
		}
	}
	
	return 0;
}

#define forLi(%0) forLi_(aB@@%0, aB@@@@%0, aB@@@%0)

stock forLi_(cantidades[], &valores, maximo)
{
	for(new i = 0; i < maximo; i++)
	{
		cantidades[i] = 0;
	}
	valores = 0;

	return 1;
}

#define forAz(%0) forAz_(%0, aB@@@@%0)

#define forInvalid(%0) (%0 == INVALID_FOREACH_ITEM)

stock forAz_(variable[], valores)
{
	if(!valores) return INVALID_FOREACH_ITEM;
	return variable[random(valores)];
}

#define forTo(%0) forTo_(aB@@@@%0)

stock forTo_(valores)
{
	return valores;
}

#define forBu(%0,%1) forBu_(%0, aB@@%0, aB@@@@%0, aB@@@%0, %1)

stock forBu_(variable[], cantidades[], valores, maximo, valor)
{
	new conteo;
	if(0 <= valor <= maximo-1)
	{
		if(cantidades[valor] >= 1) return cantidades[valor];
		else return 0;
	}
	else
	{
		for(new i = 0; i < valores; i++)
			if(variable[i] == valor) conteo++;
	}
	return conteo;
}

#define forNu(%0,%1) forNu_(%0, aB@@@@%0, aB@@@%0, %1)

stock forNu_(variable[], valores, maximo, celda)
{
	if(!(0 <= celda <= valores)) return -1;

	return variable[celda];
}

/*******************************************************************************

	Bucles por defecto
	
	    Players - 		solo jugadores
	    Npcs - 			solo npc's
	    PlayerNPC - 	jugadores y npc's
	    Rcons -         solo administradores rcon

*******************************************************************************/
#if !defined BUCLES_NO_PLAYERS
	new Bucle:Players<MAX_PLAYERS>;
#endif
#if defined BUCLES_SI_NPCS
	new Bucle:Npcs<MAX_PLAYERS>;
#endif
#if defined BUCLES_SI_NPC_PLAYERS
	new Bucle:PlayerNPC<MAX_PLAYERS>;
#endif
#if defined BUCLES_SI_RCONS
	new Bucle:Rcons<MAX_PLAYERS>;
#endif

/*******************************************************************************

	hook
	    OnGameModeInit

*******************************************************************************/
#if !defined FILTERSCRIPT
public OnGameModeInit()
{
	printf("||\t\ta_bucles.inc\t\t¡v%s!\t||", #VERSION);
    return CallLocalFunction("bucles_OnGameModeInit", "");
}
#if defined _ALS_OnGameModeInit
    #undef OnGameModeInit
#else
    #define _ALS_OnGameModeInit
#endif
#define OnGameModeInit bucles_OnGameModeInit
forward bucles_OnGameModeInit();
#endif

/*******************************************************************************

	hook
	    OnPlayerConnect

*******************************************************************************/
public OnPlayerConnect(playerid)
{
	#if !defined BUCLES_NO_PLAYERS
	    if(!IsPlayerNPC(playerid)) forAg(Players, playerid);
	#endif
	#if defined BUCLES_SI_NPCS
	    if(IsPlayerNPC(playerid)) forAg(Npcs, playerid);
	#endif
	#if defined BUCLES_SI_NPC_PLAYERS
	    forAg(PlayerNPC, playerid);
	#endif
    return CallLocalFunction("bucles_OnPlayerConnect", "i", playerid);
}
#if defined _ALS_OnPlayerConnect
    #undef OnPlayerConnect
#else
    #define _ALS_OnPlayerConnect
#endif
#define OnPlayerConnect bucles_OnPlayerConnect
forward bucles_OnPlayerConnect(playerid);

/*******************************************************************************

	hook
	    OnPlayerDisconnect

*******************************************************************************/
public OnPlayerDisconnect(playerid, reason)
{
	#if !defined BUCLES_NO_PLAYERS
	    if(!IsPlayerNPC(playerid)) forEl(Players, playerid);
	#endif
	#if defined BUCLES_SI_NPCS
	    if(IsPlayerNPC(playerid)) forEl(Npcs, playerid);
	#endif
	#if defined BUCLES_SI_NPC_PLAYERS
	    forEl(PlayerNPC, playerid);
	#endif
	#if defined BUCLES_SI_RCONS
	    forEl(Rcons, playerid);
	#endif
    return CallLocalFunction("bucles_OnPlayerDisconnect", "ii", playerid, reason);
}
#if defined _ALS_OnPlayerDisconnect
    #undef OnPlayerDisconnect
#else
    #define _ALS_OnPlayerDisconnect
#endif
#define OnPlayerDisconnect bucles_OnPlayerDisconnect
forward bucles_OnPlayerDisconnect(playerid, reason);

/*******************************************************************************

	hook
	    OnRconLoginAttempt

*******************************************************************************/
#if defined BUCLES_SI_RCONS
	#if defined BUCLES_NO_PLAYERS
	    #error El bucle Rcons necesita de el bucle Players.
	#else
		public OnRconLoginAttempt(ip[], password[], success)
		{
		    if(success)
			{
		        new ip2[16];
				forEach(playerid:Players)
		        {
		            GetPlayerIp(playerid, ip2, sizeof(ip2));
		            if(!strcmp(ip, ip2, true) && !IsPlayerAdmin(playerid))
		            {
					    forAg(Rcons, playerid);
						break;
		            }
		        }
		    }
		    return CallLocalFunction("bucles_OnRconLoginAttemp", "ssi", ip, password, success);
		}
		#if defined _ALS_OnRconLoginAttempt
		    #undef OnRconLoginAttempt
		#else
		    #define _ALS_OnRconLoginAttempt
		#endif
		#define OnRconLoginAttempt bucles_OnRconLoginAttemp
		forward bucles_OnRconLoginAttemp(ip[], password[], success);
	#endif
#endif

#undef VERSION
