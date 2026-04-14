/*******************************************************************************

			aINC.inc > include
		--------------------------

	Descripción
		librería aINC.inc
			para PAWN orientado a SA-MP
	Versión
	    0.0.1 		>			03-06-2015
	Actualizaciones e informaciones
	    18-03-2015  ;
			publicación primera versión (0.0.1)
	Agradecimientos
	    > SA-MP Team <			contribuir a SA-MP
		> Kalcor <          	creación de SA-MP
		> ITB CompuPhase <      creación de PAWN
	Créditos
	    DesingMyCry/Alparkom - Código; inicio del script y finalización del mismo

*******************************************************************************/

/*
	Inclusión
		-> inicio
		-> a_vehiculos
			-> funciones y acciones dirigidas a los vehículos
*/
	#tryinclude "aINC\a_vehiculos.inc"
		// native createVehicleModel(modelid, baseid, name[], _:...);
		// native isVehicleModelNative(modelid);
		// native isValidVehicleModel(modelid);
		// native getVehicleModelBase(modelid);
		// native getVehicleNameFromModel(modelid, name[], size = sizeof(name));
		// native findVehicleModel(partOfName[] = 0);
		// native isVehicleModelCategory(modelid, category);
		// native getVehicleModelCategory(modelid, &internal, &external = -1);
		// native addVehicleModelCategory(modelid, category);
		// native removeVehicleModelCategory(modelid, category);
	//#tryinclude "aINC\a_vehiculos\extendido.inc"
		// native getVehicleLastDriver(vehicleid);
		// native getVehicleDriver(vehicleid);
		// native getVehicleOccupants(vehicleid);
		// native getVehiclePlayerSeat(vehicleid, seatid);
		// native isVehicleSeatOccupied(vehicleid, seatid);
		// native getVehicleModelSeats(modelid);
		// native getVehicleSeats(vehicleid, occupants[], size = sizeof(occupants));
		// native getPlayerLastVehicle(playerid);
	//#tryinclude "aINC\a_vehiculos\componentes.inc"
		// native isValidCarComponent(componentid);
		// native isValidCarComponentType(type);
		// native getCarComponentName(componentid, name[], size = sizeof name);
		// native isCarComponentModelCompatible(modelid, componentid);
		// native getCarComponentType(componentid);
		// native getCarComponentModelCompatibles(componentid, modelids[], size = sizeof modelids);
		// native getCarComponentModelType(modelid, type, componentids[], size = sizeof componentids);
		// native getVehiclePaintjobID(vehicleid);
		// native getVehicleColor(vehicleid, &color1, &color2);
		// native isValidVehicleColor(color);
		// native getVehicleColorRGBA(color);
		// native isVehicleModelPaintjobSupported(modelid, paintjobid);
		// native getVehicleModelPaintjobs(modelid, paintjobs[], size = sizeof(paintjobs));
/*
	Inclusión
		-> finalización
		-> a_vehiculos
*/