/*******************************************************************************

			a_vehiculos : extendido : hooks : > include
		--------------------------

	Descripción
		funciones "hook" del "include" para una fácil utilización referente a
		las funciones nativas de SA-MP
	Agradecimientos
	    > SA-MP Team <			contribuir a SA-MP
		> Kalcor <          	creación de SA-MP
		> ITB CompuPhase <      creación de PAWN
	Créditos
	    DesingMyCry/Alparkom - Código; inicio del script y finalización del mismo

*******************************************************************************/

#if defined _a_veh_ex_hooks_included
	#endinput
#endif
#define _a_veh_ex_hooks_included

// native PutPlayerInVehicle
#if defined _ALS_hook_aVeh@ex@PutPlayerInVe
    #undef hook_aVeh@ex@PutPlayerInVe
#else
    #define _ALS_hook_aVeh@ex@PutPlayerInVe
#endif
#define hook_aVeh@ex@PutPlayerInVe hook_aVeh@ex@PutPlayerInVe

// native RemovePlayerFromVehicle
#if defined _ALS_RemovePlayerFromVehicle
    #undef RemovePlayerFromVehicle
#else
    #define _ALS_RemovePlayerFromVehicle
#endif
#define RemovePlayerFromVehicle hook_aVeh@ex@RemovePlayerFromVe

// native DestroyVehicle
#if defined _ALS_DestroyVehicle
    #undef DestroyVehicle
#else
    #define _ALS_DestroyVehicle
#endif
#define DestroyVehicle hook_aVeh@ex@DestroyVehicle

// forward OnGameModeInit
#if defined _ALS_OnGameModeInit
	#undef OnGameModeInit
#else
	#define _ALS_OnGameModeInit
#endif
#define OnGameModeInit hook_aVeh@ex@OnGameModeInit
#if defined hook_aVeh@ex@OnGameModeInit
	forward hook_aVeh@ex@OnGameModeInit();
#endif

// forward OnPlayerStateChange
#if defined _ALS_OnPlayerStateChange
	#undef OnPlayerStateChange
#else
	#define _ALS_OnPlayerStateChange
#endif
#define OnPlayerStateChange hook_aVeh@ex@OnPlayerStateChang
#if defined hook_aVeh@ex@OnPlayerStateChang
	forward hook_aVeh@ex@OnPlayerStateChang(playerid, newstate, oldstate);
#endif

// forward OnPlayerDisconnect
#if defined _ALS_OnPlayerDisconnect
	#undef OnPlayerDisconnect
#else
	#define _ALS_OnPlayerDisconnect
#endif
#define OnPlayerDisconnect hook_aVeh@ex@OnPlayerDisconnect
#if defined hook_aVeh@ex@OnPlayerDisconnect
	forward hook_aVeh@ex@OnPlayerDisconnect(playerid, reason);
#endif
