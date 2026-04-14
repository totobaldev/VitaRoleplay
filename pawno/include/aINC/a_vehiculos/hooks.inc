/*******************************************************************************

			a_vehiculos : hooks : > include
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

#if defined _a_veh_hooks_included
	#endinput
#endif
#define _a_veh_hooks_included

// native CreateVehicle
#if defined _ALS_CreateVehicle
    #undef CreateVehicle
#else
    #define _ALS_CreateVehicle
#endif
#define CreateVehicle hook_aVeh@CreateVehicle

// native DestroyVehicle
#if defined _ALS_DestroyVehicle
    #undef DestroyVehicle
#else
    #define _ALS_DestroyVehicle
#endif
#define DestroyVehicle hook_aVeh@DestroyVehicle

// native GetVehicleModel
#if defined _ALS_GetVehicleModel
    #undef GetVehicleModel
#else
    #define _ALS_GetVehicleModel
#endif
#define GetVehicleModel hook_aVeh@GetVehicleModel