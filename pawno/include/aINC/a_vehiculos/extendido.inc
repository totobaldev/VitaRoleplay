/*******************************************************************************

			a_vehiculos : extendido : > include
		--------------------------

	Descripción
		funciones extendidas de los vehículos
	Agradecimientos
	    > SA-MP Team <			contribuir a SA-MP
		> Kalcor <          	creación de SA-MP
		> ITB CompuPhase <      creación de PAWN
	Créditos
	    DesingMyCry/Alparkom - Código; inicio del script y finalización del mismo

*******************************************************************************/

#if defined _a_veh_ex_included
	#endinput
#endif
#define _a_veh_ex_included

// No esta utilizando "a_bucles"
#if !defined _bucles_included
	// Mensaje de error
	#error "#define A_VEH_EXTENDED" solo funcionará si usas "a_bucles.inc"
	#error incluye "aINC\a_bucles" arriba de "aINC\a_vehiculos"
#endif

//||		Definidos importantes
#define INVALID_SEAT_ID 128

//||		Estadísticas de los vehículos
enum _@en@veh_ex_@veh
{
	_@veh_@driver, // ID del último jugador que subió
}
new stock _@veh_veh[MAX_VEHICLES][_@en@veh_ex_@veh];

//||		Estadísticas de los jugadores
enum _@en@veh_ex_@player
{
	_@player_@lastVeh, // ID del último vehículo en el que estuvo
}
new stock _@veh_player[MAX_PLAYERS][_@en@veh_ex_@player];

//||		Lista de jugadores dentro de un vehículo
new Bucle:vehSeats[MAX_VEHICLES+1]<8>;

/*

	Función
		getVehicleLastDriver
	Descripción
		obtener el ID del último conductor de un vehículo
	Parámetros
		- vehicleid
			ID del vehículo del cual se quiere obtener su último conductor
	Retorno
		- INVALID_VEHICLE_ID si el vehículo no existe
		- INVALID_PLAYER_ID si no tiene un último conductor
		- ID del jugador que se subió por última ves al vehículo
	Nota
		esta función solo guarda el ID del jugador, pero no verifica que dicha ID
		sea la del jugador que se subió del vehículo; ejemplo, si un jugador ID 3
		se sube al vehículo ID 866 pero este jugador (ID 3) se desconecta, al obtener
		el último conductor del vehículo ID 866, seguirá retornando "3" aunque
		se haya conectado otro jugador con dicha ID (por lo que no sería el mismo
		jugador)

*/
stock getVehicleLastDriver(vehicleid)
{
	// El vehículo no es válido
	if(!IsValidVehicle(vehicleid)) return INVALID_VEHICLE_ID;

	// Devuelve el ID del jugador
	return _@veh_veh[vehicleid-1][_@veh_@driver];
}

/*

	Función
		getVehicleDriver
	Descripción
		obtener el ID jugador que conduce actualmente el vehículo
	Parámetros
		- vehicleid
			ID del vehículo que se quiere obtener su conductor
	Retorno
		- INVALID_VEHICLE_ID si el vehículo no existe
		- INVALID_PLAYER_ID si no tiene un conductor actualmente
		- ID del jugador que lo esta conduciendo

*/
stock getVehicleDriver(vehicleid)
{
	// Obtenemos el último conductor del vehículo
	new conductor = getVehicleLastDriver(vehicleid);

	// El vehículo no existe
	if(conductor == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;

	// El vehículo no tiene último conductor (osea que tampoco tiene un conductor actual)
	if(conductor == INVALID_PLAYER_ID) return INVALID_PLAYER_ID;

	// El último conductor no esta en un vehículo (osea que el vehículo no tiene conductor)
	//if(!IsPlayerInAnyVehicle(conductor)) return INVALID_PLAYER_ID;

	// El último conductor del vehículo no se encuentra conectado
	if(!IsPlayerConnected(conductor)) return INVALID_PLAYER_ID;

	// Obtenemos el vehículo actual del último conductor
	new veh = GetPlayerVehicleID(conductor);

	// Si el vehículo actual del jugador es igual al que se consulta, significa que aun sigue en ese
	if(veh == vehicleid)
		// Devuelve el ID del jugador
		return conductor;

	// No tiene conductor actual
	return INVALID_PLAYER_ID;
}

/*

	Función
		getVehicleOccupants
	Descripción
		obtener la cantidad de jugadores que estan en el vehículo actualmente
	Parámetros
		- vehicleid
			ID del vehículo del cual se obtendrá la cantidad de ocupantes
	Retorno
		- INVALID_VEHICLE_ID si el vehículo no existe
		- número total de jugadores dentro del vehículo (todos los asientos)

*/
stock getVehicleOccupants(vehicleid)
{
	// El vehículo no es válido
	if(!IsValidVehicle(vehicleid)) return INVALID_VEHICLE_ID;

	// Retorna el número de ocupantes
	return forTo(vehSeats[vehicleid]);
}

/*

	Función
		getVehiclePlayerSeat
	Descripción
		obtener el ID del jugador que se encuentra en un asiento de un vehículo
	Parámetros
		- vehicleid
			ID del vehículo del cual se buscará en sus asientos
		- seatid
			identificador del asiento
	Retorno
		- INVALID_VEHICLE_ID si el vehículo no existe
		- INVALID_PLAYER_ID cuando el asiento no esta siendo ocupado
		- ID del jugador que esta en el asiento

*/
stock getVehiclePlayerSeat(vehicleid, seatid)
{
	// El vehículo no es válido
	if(!IsValidVehicle(vehicleid)) return INVALID_VEHICLE_ID;

	// Recorrido por todos los jugadores dentro del vehículo
	forEach(vehSeats[vehicleid]:playerid)
		// Si esta en el asiento que busca
		if(GetPlayerVehicleSeat(playerid) != seatid) return playerid;

	// El asiento no esta siendo ocupado
	return INVALID_PLAYER_ID;
}

/*

	Función
		isVehicleSeatOccupied
	Descripción
		saber si un asiento de un vehículo esta siendo ocupado o no
	Parámetros
		- vehicleid
			ID del vehículo del cual se buscará en sus asientos
		- seatid
			Identificador del asiento
	Retorno
		- INVALID_VEHICLE_ID si el vehículo no existe
		- falso si el asiento enviado en el parámetro "seatid" no se encuentra ocupado
		- verdadero si el asiento esta ocupado

*/
stock isVehicleSeatOccupied(vehicleid, seatid)
{
	// Obtener el ID del jugador que está en el asiento
	new playerid = getVehiclePlayerSeat(vehicleid, seatid);

	// El vehículo no existe
	if(playerid == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;

	// Si el asiento esta siendo ocupado, retornará verdadero, de lo contrario será falso
	return !(playerid == INVALID_PLAYER_ID);
}

/*

	Función
		getVehicleModelSeats
	Descripción
		obtener la cantidad de asientos de un modelo de vehículo
	Parámetros
		- modelid
			modelo del cual se quiere obtener la cantidad de asientos que posee
	Retorno
		- INVALID_VEHICLE_MODEL si el modelo no existe
		- la cantidad de asientos que tiene el modelo ingresado en el parámetro "modelid"
	Nota
		si se ingresa en el parámetro "modelid", un modelo creado con "createVehicleModel",
		entonces se obtendrá el modelo base desde el cual fue creado, y de acuerdo a ese
		se obtendrá la cantidad de asientos que tiene

*/
stock getVehicleModelSeats(modelid)
{
	// Cantidad de asientos de todos los modelos nativos de SA-MP
	static const vehAsientos[] =
	{
		4, 2, 2, 2, 4, 4, 1, 2, 2, 4, 2, 2, 2, 4, 2, 2, 4, 2, 4, 2, 4, 4, 2, 2, 2, 1, 4, 4, 4, 2, 1, 9, 1, 2, 2,
		1, 2, 9, 4, 2, 4, 1, 2, 2, 2, 4, 1, 2, 1, 6, 1, 2, 1, 1, 1, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2, 4, 4, 2, 2,
		4, 2, 1, 1, 2, 2, 1, 2, 2, 4, 2, 1, 4, 3, 1, 1, 1, 4, 2, 2, 4, 2, 4, 1, 2, 2, 2, 4, 4, 2, 2, 2, 2, 2, 2,
		2, 2, 4, 2, 1, 1, 2, 1, 1, 2, 2, 4, 2, 2, 1, 1, 2, 2, 2, 2, 2, 2, 2, 2, 4, 1, 1, 1, 2, 2, 2, 2, 0, 0, 1,
		4, 2, 2, 2, 2, 2, 4, 4, 2, 2, 4, 4, 2, 1, 2, 2, 2, 2, 2, 2, 4, 4, 2, 2, 1, 2, 4, 4, 1, 0, 0, 1, 1, 2, 1,
		2, 2, 2, 2, 4, 4, 2, 4, 1, 1, 4, 2, 2, 2, 2, 6, 1, 2, 2, 2, 1, 4, 4, 4, 2, 2, 2, 2, 2, 4, 2, 1, 1, 1, 4,
		1, 1
	};

	// Obtenemos el modelo real del vehículo
	new vehBase = getVehicleModelBase(modelid);

	// El modelo ingresado es inválido
	if(vehBase == INVALID_VEHICLE_MODEL) return INVALID_VEHICLE_MODEL;

	// Devolvemos la cantidad de asientos
	return vehAsientos[vehBase-MIN_NATIVE_VEHICLE_MODEL];
}

/*

	Función
		getVehicleSeats
	Descripción
		obtener los IDs de los jugadores que estan ocupando los asientos de un vehículo
	Parámetros
		- vehicleid
			vehículo del cual se quieren obtener los datos de sus asientos
		- occupants[]
			arreglo contenedor (devuelta) de los IDs de los jugadores de acuerdo a sus asientos
		- size
			tamaño máximo (o ID máxima del asiento) que se podrá guardar
	Retorno
		- INVALID_VEHICLE_ID si el vehículo no existe
		- falso si el vehículo no tiene asientos ocupados
		- verdadero si la función guardó al menos un ID de jugador en un asiento

*/
stock getVehicleSeats(vehicleid, occupants[], size = sizeof(occupants))
{
	// El vehículo no es válido
	if(!IsValidVehicle(vehicleid)) return INVALID_VEHICLE_ID;

	// Recorrido por los ocupantes del vehículo
	forEach(vehSeats[vehicleid]:playerid)
	{
		// Obtenemos el asiento del jugador actual
		new asiento = GetPlayerVehicleSeat(playerid);

		// Asiento inválido
		if(asiento == INVALID_SEAT_ID) continue;

		// Si el asiento se puede guardar en la variable
		if(asiento < size)
			// Guarda el ID del jugador en la celda del asiento
			occupants[asiento] = playerid;
	}

	return !forTo(vehSeats[vehicleid]);
}

/*

	Función
		getPlayerLastVehicle
	Descripción
		obtener el ID del último vehículo al que el jugador se subió
	Parámetros
		- playerid
			ID del jugador del cual se obtendrán los datos
	Retorno
		- INVALID_PLAYER_ID si el jugador no se encuentra conectado o no es válido
		- INVALID_VEHICLE_ID si el jugador nunca se ha subido a un vehículo desde que se conectó al servidor
		- ID del último vehículo al que el jugador se subió

*/
stock getPlayerLastVehicle(playerid)
{
	// Jugador no conectado o no válido
	if(!IsPlayerConnected(playerid)) return INVALID_PLAYER_ID;

	// Retorna el vehículo
	return _@veh_player[playerid][_@player_@lastVeh];
}

/*

	Función
		hook_aVeh@ex@PutPlayerInVe
	Descripción
		subir a un jugador en un vehículo
	Parámetros
		- playerid
			ID del jugador al cual se subirá al vehículo
		- vehicleid
			ID del vehículo al cual se subirá el jugador del parámetro "playerid"
		- seatid
			ID del asiento en el cual se subirá al jugador
	Retorno
		- verdadero si el jugador se subió correctamente al vehículo
		- falso si ocurrió algun problema

*/
stock hook_aVeh@ex@PutPlayerInVe(playerid, vehicleid, seatid)
{
	// Obtenemos el ID del vehículo en el que esta actualmente
	new vehA = GetPlayerVehicleID(playerid);

	// Sube al jugador al nuevo vehículo
	new retorno = PutPlayerInVehicle(playerid, vehicleid, seatid);

	// Ocurrió algun problema al intentar subir al jugador al vehículo
	if(!retorno) return false;

	// El jugador ya estaba en un vehículo
	if(vehA && vehicleid != vehA)
		// Lo elimina de la lista de jugadores en el vehículo anterior
		forEl(vehSeats[vehA], playerid);

	// Agrega al jugador a la tripulación del vehículo
	/*if(!forBu(vehSeats[vehicleid], playerid))*/
	forAg(vehSeats[vehicleid], playerid);

	// Si se subió de conductor, lo guarda como el último conductor del vehículo
	if(seatid == 0) _@veh_veh[vehicleid-1][_@veh_@driver] = playerid;

	// Guarda el ID del vehículo en el que entró el jugador
	_@veh_player[playerid][_@player_@lastVeh] = vehicleid;

	return true;
}

/*

	Función
		hook_aVeh@ex@RemovePlayerFromVe
	Descripción
		expulsar a un jugador de un vehículo
	Parámetros
		- playerid
			ID del jugador que será expulsado del vehículo
	Retorno
		- falso si ocurrió algun problema y no se ejecutó (como que el jugador no estaba en un vehículo)
		- verdadero si fue removido exitosamente del vehículo

*/
stock hook_aVeh@ex@RemovePlayerFromVe(playerid)
{
	// Obtenemos el ID del vehículo en el que esta actualmente
	new vehA = GetPlayerVehicleID(playerid);

	// No esta en un vehículo
	if(!vehA) return false;

	// Lo elimina de la lista de jugadores en el vehículo
	forEl(vehSeats[vehA], playerid);

	// Saca al jugador del vehículo
	return RemovePlayerFromVehicle(playerid);
}

/*

	Función
		hook_aVeh@ex@DestroyVehicle
	Descripción
		destruir un vehículo
	Parámetros
		- vehicleid
			ID del vehículo que será destruido
	Retorno
		- falso si ocurrió algun problema y no se ejecutó (como que el vehículo no existe)
		- verdadero si el vehículo fue destruido correctamente

*/
stock hook_aVeh@ex@DestroyVehicle(vehicleid)
{
	// Destruye el vehículo
	new retorno = DestroyVehicle(vehicleid);

	// El vehículo no se destruyó
	if(retorno) return false;

	// Limpia los asientos del vehículo
	forLi(vehSeats[vehicleid]);

	// Elimina el último conductor
	_@veh_veh[vehicleid-1][_@veh_@driver] = INVALID_PLAYER_ID;

	return retorno;
}

// Incluye las acciones que ejecuta el "include" sobre el script que lo llama
#tryinclude <aINC\a_vehiculos\extendido\acciones.inc>
#if !defined _a_veh_ex_ac_included
	// No se incluyó el archivo "acciones.inc"
	#error no se encuentra el archivo "acciones.inc" de "aINC\a_vehiculos\extendido\acciones.inc"
	#error las funciones extendidas de "a_vehiculos.inc" no pueden ejecutarse sin este archivo
#endif

// Cambio con las versiones nativas de SA-MP
#tryinclude "extendido/hooks.inc"
#if !defined _a_veh_ex_hooks_included
	// No se incluyó el archivo "hooks.inc"
	#error no se encuentra el archivo "hooks.inc" de "aINC\a_vehiculos\extendido\hooks.inc"
	#error las funciones extendidas de "a_vehiculos.inc" no pueden ejecutarse sin este archivo
#endif

