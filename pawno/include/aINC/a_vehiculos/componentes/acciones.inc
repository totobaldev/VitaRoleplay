/*******************************************************************************

			a_vehiculos : componentes : acciones : > include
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

#if defined _a_veh_comp_ac_included
	#endinput
#endif
#define _a_veh_comp_ac_included

public OnGameModeInit()
{
	// Recorrido por todos los modelos de vehículos posibles
	for(new modelid = 0; modelid < NATIVE_VEHICLE_MODELS; modelid++)
	{
		// Recorrido por todos los componentes disponibles
		for(new componentid = MIN_COMPONENT_ID; componentid <= MAX_COMPONENT_ID; componentid++)
		{
			// El tipo del componente
			new type = getCarComponentType(componentid);

			// Componente inválido
			if(type == -1) continue;

			// El componente no es compatible con el modelo de vehículo
			if(!isCarComponentModelCompatible(modelid+MIN_NATIVE_VEHICLE_MODEL, componentid)) continue;

			// Aumenta la cantidad de componentes válidos de este tipo para este modelo
			new aumento = ++_@veh_componentmodels[modelid][_@veh_@compatibles][type*MAX_CAR_COMPONENTS_PER_TYPE+MAX_CAR_COMPONENTS_PER_TYPE];

			// Guarda el ID del componente
			_@veh_componentmodels[modelid][_@veh_@compatibles][type*MAX_CAR_COMPONENTS_PER_TYPE+aumento] = componentid;
		}
	}

	#if defined hook_aVeh@comp@OnGameModeInit
		return hook_aVeh@comp@OnGameModeInit();
	#else
		return 1;
	#endif
}
