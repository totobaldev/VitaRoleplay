/*******************************************************************************

			a_vehiculos : extendido : acciones : > include
		--------------------------

	Descripción
		acciones que se ejecutarán automáticamente en el script del cual se llama
		al "include" principal ("aINC\a_vehiculos.inc")
	Agradecimientos
	    > SA-MP Team <			contribuir a SA-MP
		> Kalcor <          	creación de SA-MP
		> ITB CompuPhase <      creación de PAWN
	Créditos
	    DesingMyCry/Alparkom - Código; inicio del script y finalización del mismo

*******************************************************************************/

#if defined _a_veh_ex_ac_included
	#endinput
#endif
#define _a_veh_ex_ac_included

public OnGameModeInit()
{
	// Iniciar el bucle de los pasajeros de los vehículos
	forArray(vehSeats);

	// Recorrido por todos los vehículos posibles
	// Comienza desde 0 ya que luego se hace el calculo restando 1 al ID del vehículo
	// Reinicia los últimos conductores que estuvieron en el vehículo
	for(new i = 0; i < MAX_VEHICLES; i++) _@veh_veh[i][_@veh_@driver] = INVALID_PLAYER_ID;

	// Reinicia el último vehículo al que se subieron los jugadores
	for(new playerid = 0; playerid < MAX_PLAYERS; playerid++) _@veh_player[playerid][_@player_@lastVeh] = INVALID_VEHICLE_ID;

	#if defined hook_aVeh@ex@OnGameModeInit
		return hook_aVeh@ex@OnGameModeInit();
	#else
		return 1;
	#endif
}

public OnPlayerStateChange(playerid, newstate, oldstate)
{
	if(PLAYER_STATE_DRIVER <= newstate <= PLAYER_STATE_PASSENGER)
	{
		// Si el nuevo estado es conductor o pasajero

		// ID del vehículo al que se subió
		new vehA = GetPlayerVehicleID(playerid);

		// El jugador no esta en ese vehículo
		if(!forBu(vehSeats[vehA], playerid))
		{
			// Agrega al jugador a la tripulación del vehículo
			forAg(vehSeats[vehA], playerid);

			// Guarda el ID del vehículo en el que entró el jugador
			_@veh_player[playerid][_@player_@lastVeh] = vehA;

			// Si se subió de conductor, lo guarda
			if(newstate == PLAYER_STATE_DRIVER)	_@veh_veh[vehA-1][_@veh_@driver] = playerid;
		}
	}

	if(PLAYER_STATE_DRIVER <= oldstate <= PLAYER_STATE_PASSENGER)
	{
		// Si el anterior estado es conductor o pasajero

		// Elimina al jugador de la tripulación del vehículo
		forEl(vehSeats[_@veh_player[playerid][_@player_@lastVeh]], playerid);
	}

	#if defined hook_aVeh@ex@OnPlayerStateChang
		return hook_aVeh@ex@OnPlayerStateChang(playerid, newstate, oldstate);
	#else
		return 1;
	#endif
}

public OnPlayerDisconnect(playerid, reason)
{
	// Obtenemos el ID del vehículo en el que esta
	new vehA = GetPlayerVehicleID(playerid);

	// Esta arriba de un vehículo
	if(vehA)
		// Lo elimina de la tripulación
		forEl(vehSeats[vehA], playerid);

	// Último vehículo en el que se subió
	_@veh_player[playerid][_@player_@lastVeh] = INVALID_VEHICLE_ID;

	#if defined hook_aVeh@ex@OnPlayerDisconnect
		return hook_aVeh@ex@OnPlayerDisconnect(playerid, reason);
	#else
		return 1;
	#endif
}