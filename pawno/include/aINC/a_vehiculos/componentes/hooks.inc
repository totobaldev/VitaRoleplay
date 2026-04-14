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

#if defined _a_veh_comp_hooks_included
	#endinput
#endif
#define _a_veh_comp_hooks_included

// forward OnGameModeInit
#if defined _ALS_OnGameModeInit
	#undef OnGameModeInit
#else
	#define _ALS_OnGameModeInit
#endif
#define OnGameModeInit hook_aVeh@comp@OnGameModeInit
#if defined hook_aVeh@comp@OnGameModeInit
	forward hook_aVeh@comp@OnGameModeInit();
#endif

// native ChangeVehiclePaintjob
#if defined _ALS_ChangeVehiclePaintjob
    #undef ChangeVehiclePaintjob
#else
    #define _ALS_ChangeVehiclePaintjob
#endif
#define ChangeVehiclePaintjob hook_aVeh@comp@ChangeVehiclePai

// native ChangeVehicleColor
#if defined _ALS_ChangeVehicleColor
    #undef ChangeVehicleColor
#else
    #define _ALS_ChangeVehicleColor
#endif
#define ChangeVehicleColor hook_aVeh@comp@ChangeVehicleCol

// native CreateVehicle
#if defined _ALS_CreateVehicle
    #undef CreateVehicle
#else
    #define _ALS_CreateVehicle
#endif
#define CreateVehicle hook_aVeh@comp@CreateVehicle

// native AddStaticVehicle
#if defined _ALS_AddStaticVehicle
    #undef AddStaticVehicle
#else
    #define _ALS_AddStaticVehicle
#endif
#define AddStaticVehicle hook_aVeh@comp@AddStaticVeh

// native AddStaticVehicleEx
#if defined _ALS_AddStaticVehicleEx
    #undef AddStaticVehicleEx
#else
    #define _ALS_AddStaticVehicleEx
#endif
#define AddStaticVehicleEx hook_aVeh@comp@AddStaticVehEx

