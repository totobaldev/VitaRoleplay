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
#define VERSION_BUCLES "0.0.1"

//Definidos básicos por defecto

	//Total inicial de los bucles
#define A_BUCLES_TOTAL 0
	//Número de repeticiones de los bucles
#define A_BUCLES_MAX -1
	//Valor de la primera repetición
#define A_BUCLES_IN -1

//Nuevo TAG Bucle para declarar un nuevo bucle
#define Bucle:%0<%1> %0[%1], %0@aBucles@tam = %1, %0@aBucles@total = A_BUCLES_TOTAL, %0@aBucles@max = A_BUCLES_MAX, %0@aBucles@in = A_BUCLES_IN

/*******************************************************************************

	forEach
	    crea repeticiones exactas sin tener que esperar a comprobar
	    los posibles problemas

	native forEach();
	
*******************************************************************************/
#define forEach(%0,%1)										\
for                                                         \
(															\
	new %0 = %1@aBucles@in, %0@aBucles_tmp;					\
	%0@aBucles_tmp < %1@aBucles@total;						\
	%0 = %1[%0@aBucles_tmp]-1, ++%0@aBucles_tmp				\
)

/*******************************************************************************

	Función
	    forAg
	        agregar un nuevo valor al bucle.
	        
	        
	Parámetros
	    Bucle:tipo
			bucle que se le agregará un nuevo valor
		valor
		    nuevo valor o nueva repetición
		    
		    
	Notas
	    si el bucle esta completo, simplemente la función pasará por alto su uso
		    
	native forAg(Bucle:tipo, valor);

*******************************************************************************/
#define forAg(%0,%1) forAg_(%0, %0@aBucles@tam, %0@aBucles@total, %0@aBucles@in, %0@aBucles@max, %1)

/*******************************************************************************

	Función include
		forAg_
		    preparar la función forAg


	Parámetros
	    variable[]
	        bucle que se le agregará un nuevo valor
		tamano
			número máximo de repeticiones que guarda
		&total
			número total o actual que se le han agregado a el bucle
		&inicio
			primera repetición del bucle
		&maximo
			posición en array de la máxima repetición
		valor
		    nuevo valor agregado
		

*******************************************************************************/
stock forAg_(variable[], tamano, &total, &inicio, &maximo, valor)
{
    if(inicio == -1)
	{
		return inicio = valor, total = 1, maximo = 0;
	}
    
    for(new i = 0; i < tamano; i++)
    {
        if(variable[i] == 0)
        {
		    return variable[i] = valor+1, total++, maximo = i;
		}
    }
    
    return 1;
}

/*******************************************************************************

	Función
	    forEl
	        eliminar un valor de un bucle.


	Parámetros
	    Bucle:tipo
			bucle que se le eliminará el valor
		valor
		    valor a eliminar


	Notas
	    si el valor que se desea eliminar no se encuentra, no habrá efecto

	native forEl(Bucle:tipo, valor);

*******************************************************************************/
#define forEl(%0,%1) forEl_(%0, %0@aBucles@tam, %0@aBucles@total, %0@aBucles@in, %0@aBucles@max, %1)
#define forElS(%0,%1) forElS_(%0, %0@aBucles@tam, %0@aBucles@total, %0@aBucles@in, %0@aBucles@max, %1, %1@aBucles_tmp)

/*******************************************************************************

	Función include
		forEl_
		    preparar la función forEl


	Parámetros
	    variable[]
	        bucle que se le eliminará el valor
		tamano
			número máximo de repeticiones que guarda
		&total
			número total o actual que se le han agregado a el bucle
		&inicio
			primera repetición del bucle
		&maximo
			posición en array de la máxima repetición
		valor
		    nuevo valor agregado


*******************************************************************************/
stock forEl_(variable[], tamano, &total, &inicio, maximo, valor)
{
	if(total == 0) return 1;
	
	new b, bool:r = false;
	
	if(valor == inicio) variable[b] = 0, total--, inicio = -1;

	if(total == 1)
	{
		while(b < tamano)
		{
		    if(variable[b] == valor) return variable[b] = 0, total = 0, inicio = -1;
		    b++;
		}
	}
	else
	{
		while(b < maximo+1)
	    {
		    if(variable[b]-1 == valor)
			{
				variable[b] = variable[b+1], variable[b+1] = valor+1;
				if(r == false) total--, r = true;
				//forRes(variable, tamano);
			}
		    b++;
	    }
	}
	
	return 1;
}
stock forElS_(variable[], tamano, &total, &inicio, maximo, valor, &enbucle)
{
	if(total == 0) return 1;

	new b, bool:r = false;
	
	if(total == 1)
	{
		while(b < tamano)
		{
		    if(variable[b] == valor) return variable[b] = 0, total = 0, inicio = -1;
		    b++;
		}
	}
	else
	{
		while(b < maximo+1)
	    {
		    if(variable[b]-1 == valor)
			{
				variable[b] = variable[b+1], variable[b+1] = valor+1;
				if(r == false) total--, r = true;
				//forRes(variable, tamano);
				
			}
		    b++;
	    }
	}

	enbucle--;
	
	return 1;
}

/*******************************************************************************

	Función
	    forLi
	        limpiar un bucle completo, eliminar todas sus repeticiones.


	Parámetros
	    Bucle:tipo
			bucle que se vaciará


	native forLi(Bucle:tipo);

*******************************************************************************/
#define forLi(%0) forLi_(%0, %0@aBucles@total, %0@aBucles@in, %0@aBucles@max)

/*******************************************************************************

	Función include
		forLi_
		    preparar la función forLi


	Parámetros
	    variable[]
	        bucle que se le vaciará
		&total
			número total o actual que se le han agregado a el bucle
		&inicio
			primera repetición del bucle
		&maximo
			posición en array de la máxima repetición


*******************************************************************************/
stock forLi_(variable[], &total, &inicio, &maximo)
{
	for(new i = 0; i < maximo+1; i++) variable[i] = 0;
	total = A_BUCLES_TOTAL, inicio = A_BUCLES_IN, maximo = A_BUCLES_MAX;

	return 1;
}

/*******************************************************************************

	Función
	    forAz
	        obtener un resultado al azar.


	Parámetros
	    Bucle:tipo
			bucle donde se buscará el azar


	native forAz(Bucle:tipo);

*******************************************************************************/
#define forAz(%0) forAz_(%0, %0@aBucles@max)

/*******************************************************************************

	Función include
		forAz_
		    preparar la función forAz.


	Parámetros
	    variable[]
	        bucle donde se buscará
		&maximo
			posición en array de la máxima repetición


*******************************************************************************/
stock forAz_(variable[], maximo)
{
	new rand = random(maximo+1);
	return ((variable[rand]-1) == -1) ? (0) : (variable[rand]-1);
}

/*******************************************************************************

	Función
	    forTo
	        obtener el número de repeticiones de un bucle.


	Parámetros
	    Bucle:tipo
			bucle que se obtendrá el número de repeticiones


	native forTo(Bucle:tipo);

*******************************************************************************/
#define forTo(%0) forTo_(%0@aBucles@total)

/*******************************************************************************

	Función include
		forTo_
		    preparar la función forTo.


	Parámetros
		total
		    el número de repeticiones de un bucle


*******************************************************************************/
stock forTo_(total)
{
	return total;
}

/*******************************************************************************

	Función
	    forBu
	        buscar un valor dentro de un bucle.


	Parámetros
	    Bucle:tipo
			bucle donde se buscará
		valor
		    el valor que se buscará

	Retorna
	    true
	        encontró el valor que se buscaba
		false
		    no se ha encontrado el valor
		    
	
	native forBu(Bucle:tipo, valor);

*******************************************************************************/
#define forBu(%0,%1) forBu_(%0, %0@aBucles@total, %0@aBucles@in, %1)

/*******************************************************************************

	Función include
		forBu_
		    preparar la función forBu


	Parámetros
	    variable[]
	        bucle donde se buscará el valor
		total
			número total o actual que se le han agregado a el bucle
		inicio
			primera repetición del bucle
		valor
			valor buscado


*******************************************************************************/
stock bool:forBu_(variable[], total, inicio, valor)
{
	if(inicio == valor) return true;
	for(new i = 0; i < total; i++) if(variable[i] == valor+1) return true;
	return false;
}

/*******************************************************************************

	Función
	    forNu
	        obtener el index de un bucle


	Parámetros
	    Bucle:tipo
			bucle donde se buscará
		index
		    el número de repetición que se obtendrá

	Retorna
	    el número guardado de la repetición


	native forNu(Bucle:tipo, index);

*******************************************************************************/
#define forNu(%0,%1) forNu_(%0, %0@aBucles@in, %1)

/*******************************************************************************

	Función include
		forNu_
		    preparar la función forNu


	Parámetros
	    variable[]
	        bucle donde se obtendrá el index
		inicio
			primera repetición del bucle
		index
			número de repetición que se obtendrá


*******************************************************************************/
stock forNu_(variable[], inicio, index)
{
	if(index == 0) return inicio;
	return variable[index-1]-1;
}

/*******************************************************************************

	Función include
		forRes
		    ordenar un bucle, reestructurar un bucle


	Parámetros
	    variable[]
	        bucle que se reestructurará
		tamano
			número máximo de repeticiones que guarda


*******************************************************************************/
stock forRes(variable[], tamano)
{
	while(i < tamano)
	{
		if(variable[i] == 0)
		{
		    for(new l = v; l < tamano; l++)
		    {
			    if(variable[l] != 0)
			    {
			        variable[i] = variable[l];
			        variable[l] = 0;
			        break;
			    }
		    }
		}
	}
	
	return 1;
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
	printf("||\t\ta_bucles.inc\t\t¡v%s!\t||", VERSION_BUCLES);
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
				forEach(playerid, Players)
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


