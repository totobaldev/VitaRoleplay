/*******************************************************************************

			a_vehiculos > include
		--------------------------

	Descripción
		funcionalidades con vehículos.
	Versión
	    0.0.1       >       18-03-2015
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

#if defined _a_veh_included
	#endinput
#endif
#define _a_veh_included

//||		Versión del include
#define VERSION_A_VEH_INC 0.0.1

//||		Definiciones importantes
#define VEHICLE_HEALTH_INFINITY (99999.0) // Máxima vida posible para un vehículo
#define INVALID_VEHICLE_MODEL -1 // Modelo inválido de los vehículos
#define MIN_NATIVE_VEHICLE_MODEL 400 // Modelo mínimo nativo de SA-MP
#define MAX_NATIVE_VEHICLE_MODEL 611 // Modelo máximo nativo de SA-MP
#define NATIVE_VEHICLE_MODELS ((MAX_NATIVE_VEHICLE_MODEL)-(MIN_NATIVE_VEHICLE_MODEL)+1)
//||		Quiere incluir todo el código (no solo lo básico)
	// Si no se crea un máximo de modelos disponibles (sin contar los por defecto de SA-MP)
#if !defined MAX_VEHICLE_MODELS
		// Se deja como máximo N modelos disponibles para crear
	#define MAX_VEHICLE_MODELS 16
#endif
#define MIN_VEHICLE_MODEL MIN_NATIVE_VEHICLE_MODEL // ID del modelo mínimo que se puede crear con el incluido
#if !defined A_VEH_SIMPLE
	#define MAX_VEHICLE_MODEL (MAX_NATIVE_VEHICLE_MODEL+MAX_VEHICLE_MODELS) // ID del modelo máximo que se puede llegar a crear
#else
	#define MAX_VEHICLE_MODEL (MAX_NATIVE_VEHICLE_MODEL)
#endif
	// Se supera el límite de modelos disponibles para el script
#if MAX_VEHICLE_MODELS > 4096
		// Muestra un mensaje de error que avisa que debe bajar el número
	#error MAX_VEHICLE_MODELS no puede ser mayor a 4096 (12 bits)...
#endif
	// No crea un límite de objetos pegados a los modelos
#if !defined MAX_VEHICLE_OBJECTS
		// Se deja como defecto de objetos 16
	#define MAX_VEHICLE_OBJECTS 16
#endif
// Se supera el máximo de objetos disponibles de acuerdo al "include"
#if MAX_VEHICLE_OBJECTS > 256
	    // Mensaje de error avisando que debe bajar el dígito
	#error MAX_VEHICLE_OBJECTS no puede ser mayor a 256 (8 bits)...
#endif
#define MAX_VEHICLE_FONT_LEN 24 // Longitud máxima de los estilos de letras que se podrán utilizar
	// No crea un límite de textos pegados a los modelos
#if !defined MAX_VEHICLE_ATTACHED_TEXTS
	    // Se establece el defecto
	#define MAX_VEHICLE_ATTACHED_TEXTS 8
#endif
	// No crea un límite de longitud para los textos pegados
#if !defined MAX_VEHICLE_ATTACHED_TEXT_LEN
	    // Se crea un tamaño máximo
	#define MAX_VEHICLE_ATTACHED_TEXT_LEN 128
#endif
// Se supera el límite de tamaño de los textos para los modelos
#if MAX_VEHICLE_ATTACHED_TEXT_LEN > 2048
		// Mensaje de error avisando sobre le límite
	#error MAX_VEHICLE_ATTACHED_TEXT_LEN no puede superar los 2048...
#endif
	// OffsetX; OffsetY; OffsetZ; RotX; RotY; RotZ
#define MAX_VEHICLE_OBJECT_DATA 6
// Solo quiere incluir lo simple
#if defined A_VEH_SIMPLE
	// Si no ha definido el no usar objetos
	#if !defined A_VEH_OBJECT_NO
	    // Define el no usar objetos
		#define A_VEH_OBJECT_NO
	#endif
	// Si no ha definido el no usar textos en los modelos
	#if !defined A_VEH_TEXT_NO
	    // Lo define
		#define A_VEH_TEXT_NO
	#endif
#endif

// Nativa de SA-MP
native IsValidVehicle(vehicleid);

//||		Enumeración de los datos que se crearán para los objetos en los vehículos
enum _@en@veh_@params
{
	#if !defined A_VEH_OBJECT_NO
		Float:_@object = 1.0,
	#endif
	Float:_@categories = 2.0,
	#if !defined A_VEH_TEXT_NO
		Float:_@text = 3.0,
	#endif
}
#define OBJECT->%0[%1] {Float:_@object, %0.0, %1}
#define CATEGORIES->[%0] {_:_@categories, %0 & 0x7FFFFFFF}
#define TEXT->%0[%1,%2](%3)[%4] {Float:_@text, %0.0, %4},{%3},%1,%2

//||		Categorías nativas de los vehículos
enum (<<= 1)
{
	CATEGORY_NONE,
	CATEGORY_AIRVEHICLES = 1,
	CATEGORY_AIRPLANES,
	CATEGORY_HELICOPTERS,
	CATEGORY_LANDVEHICLES,
	CATEGORY_BIKES,
	CATEGORY_CONVERTIBLES,
	CATEGORY_INDUSTRIAL,
	CATEGORY_LOWRIDERS,
	CATEGORY_OFFROAD,
	CATEGORY_PUBLICSERVICEVEHICLES,
	CATEGORY_SALOONS,
	CATEGORY_SPORTVEHICLES,
	CATEGORY_STATIONWAGONS,
	CATEGORY_SEAVEHICLES,
	CATEGORY_BOATS,
	CATEGORY_MISCELLANEOUSVEHICLES,
	CATEGORY_TRAILERS,
	CATEGORY_UNIQUEVEHICLES,
	CATEGORY_RCVEHICLES,
	CATEGORY_WAR,
	CATEGORY_TRAIN,
	CATEGORY_FIRE,
}

//||		Nuevos modelos creados
#define _@VEH_INFO_CREATED 0x0 // Esta creado o nó este modelo
#define _@VEH_INFO_BASE 0x1 // Modelo que se utilizó de base para la creación del nuevo modelo
#define _@VEH_INFO_MODEL 0x9 // 12 bits para el nuevo modelo, siendo MAX_VEHICLE_MODELS el máximo de modelos disponibles
#define _@VEH_INFO_OBJECTS 0x15 // Cantidad de objetos pegados
	// Obtener la longitud máxima del nombre de los nuevos modelos
#if defined A_VEH_LESS
	// Se está utilizando la versión que ocupa menos ram
	#define _@MOD_NAME_LENGTH 32 char
#else
	// Versión que ocupa mas ram
	#define _@MOD_NAME_LENGTH 32
#endif
enum _@en@veh_@mod
{
	_@mod_@info, // Creado | Modelo base | Modelo nuevo | Cantidad de objetos
	_@mod_@name[_@MOD_NAME_LENGTH], // Nombre del nuevo modelo
	_@mod_@categories[2], // Categorías del modelo: 0 = Categorías establecidas por el include; 1 = Categorías creadas externamente
	// Quiere utilizar los textos en los vehículos
	#if !defined A_VEH_TEXT_NO
		// Número de textos en el modelo
		_@mod_@texts,
	#endif
}
#undef _@MOD_NAME_LENGTH
	// Datos para los modelos nativos de SA-MP mas los que se pueden crear con el include
		// Creamos la macro del tamaño del array
			// Si quiere utilizar el código simple
		#if defined A_VEH_SIMPLE
				// La cantidad de modelos serán los nativos de SA-MP solamente
			#define _@MODS_SIZE NATIVE_VEHICLE_MODELS
			// Pero si quiere utilizar el código completo
		#else
				// El tamaño será los de posibles creaciones del código junto a los nativos de SA-MP
			#define _@MODS_SIZE NATIVE_VEHICLE_MODELS+MAX_VEHICLE_MODELS
		#endif
		// Creación final de la macro
static stock _@veh_mod[_@MODS_SIZE+1][_@en@veh_@mod];
		// Eliminamos la macro anterior
		#undef _@MODS_SIZE

//||		Si no esta definida la macro para no tener objetos en los modelos
#if !defined A_VEH_OBJECT_NO
	//||		Objetos atados a los modelos
	enum _@en@veh_@objects
	{
		_@objects_@models[MAX_VEHICLE_OBJECTS/0b10], // ID (modelo) de los modelos de objetos pegados al modelo
		Float:_@objects_@position[MAX_VEHICLE_OBJECT_DATA*MAX_VEHICLE_OBJECTS], // Posiciones de los objetos atados
	}
		// Datos de los objetos que tendrán los nuevos modelos
	static stock _@veh_obj[MAX_VEHICLE_MODELS][_@en@veh_@objects];
#endif

//||		Si no esta definida la macro para no tener objetos con textos en los modelos
#if !defined A_VEH_TEXT_NO
	//||		Textos en los nuevos modelos
	/*#define _@VEH_TEXT_INFO_MODELO 0xF
	#define _@VEH_TEXT_INFO_INDEX 0x18
	#define _@VEH_TEXT_INFO_SIZE 0x1F
	#define _@VEH_TEXT_INFO2_FONTSIZE 0x8
	#define _@VEH_TEXT_INFO2_BOLD 0x9
	#define _@VEH_TEXT_INFO2_ 0xB*/
	enum _@en@veh_@texts
	{
		_@text_@model, // ID de los modelos de objetos que se pegarán
		_@text_@index, //
		_@text_@size, //
		_@text_@fontsize, //
		_@text_@bold, //
		_@text_@fontcolor, // Color de las letras
		_@text_@backcolor, // Color del fondo del objeto
		_@text_@alignment, //

		/*text_info, // Model (objeto) | Index | Size
		text_info2, // FontSize | Bold | Alignment
		_@text_@fontcolor, // Color de las letras
		_@text_@backcolor, // Color del fondo del objeto*/

		_@text_@fontface // Fuentes que se utilizarán
			#if defined A_VEH_LESS
				// Utilizar menos memoria
				[MAX_VEHICLE_FONT_LEN char]
			#else
				// Utilizar mas velocidad
				[MAX_VEHICLE_FONT_LEN]
			#endif
		,
		_@text_@string // Contenido (texto) que tendrá el objeto
			#if defined A_VEH_LESS
				// Utilizar menos memoria
				[MAX_VEHICLE_ATTACHED_TEXT_LEN char]
			#else
				// Mas velocidad
				[MAX_VEHICLE_ATTACHED_TEXT_LEN]
			#endif
		,
		Float:_@text_@position[MAX_VEHICLE_OBJECT_DATA], // Posiciones de los objetos
	}
		// Datos de los objetos que tendrán los nuevos modelos
	static stock _@veh_text[MAX_VEHICLE_MODELS*MAX_VEHICLE_ATTACHED_TEXTS][_@en@veh_@texts];
#endif

//||		Quiere incluir todo el código (no solo lo básico)
#if !defined A_VEH_SIMPLE
	//||		Información de los vehículos creados
	enum _@en@veh_
	{
		_@veh_@modelid, // Modelo del vehículo
		_@veh_@objectsID[MAX_VEHICLE_OBJECTS/0b10], // ID (SA-MP) de los objetos del modelo
		_@veh_@textsID[MAX_VEHICLE_ATTACHED_TEXTS/0b10], // ID (SA-MP) de los textos del modelo
	}
	static stock _@veh_[MAX_VEHICLES][_@en@veh_];
#endif

/*

	Función
		getVehicleCellModel
	Descripción
		obtener la celda que utilizará el script para almacenar
			los datos del modelo que se ingrese en el parámetro "modelid"
	Parámetros
		- modelid
			modelo del cual se quiere obtener la celda
	Retorno
		- celda del modelo ingresado en el parámetro "modelid"
		- INVALID_VEHICLE_MODEL en caso de que en el parámetro "modelid"
			se ingrese un modelo inválido (que no se pueda crear con el
			"include")
	Nota
		retornará la celda del parámetro "modelid" haya o no un tipo de
			vehículo creado con dicho modelo

*/
static getVehicleCellModel(modelid)
{
	// No tiene un modelo válido para ser creado (sale de los límites de SA-MP y/o el incluido)
	if(!isValidVehicleModelToMake(modelid)) return INVALID_VEHICLE_MODEL;

	// Retorna la celda del vehículo de acuerdo al modelo
	return modelid-MIN_NATIVE_VEHICLE_MODEL;
}

/*

	Función
		createVehicleModel
	Descripción
		crear un nuevo modelo de vehículo
	Parámetros
		- modelid
			modelo que tendra el nuevo tipo
		- baseid
			modelo que se utilizará como base para crear el nuevo tipo
		- name[]
			nombre que tendrá el nuevo modelo de vehículos
		- _:...
			opciones del diseño que tendrá el nuevo modelo
	Retorno
		- falso en caso de que no se haya creado
			(normalmente porque ya existe un tipo con ese modelo o
			porque se ingresó un modelo que no puede ser creado
			por el script ya que supera el MAX_VEHICLE_MODEL, siendo
			la solución, aumentar este)
		- true en caso de que el nuevo modelo haya sido creado
			con éxito

*/
stock createVehicleModel(modelid, baseid, name[], _:...)
{
	//
	if
	(
		// El modelo ya esta creado
		isValidVehicleModel(modelid) ||
		// El modelo es inválido para crear
		!isValidVehicleModelToMake(modelid) ||
		// La base no es un modelo nativo
		!isVehicleModelNative(baseid)
	)
		// Retorna falso
		return false;

	// Definidos temporales
		// Número de argumentos que no serán removidos de ahí, hasta que se comiencen a colocar los
		// Argumentos dinámicos que representarían a los objetos, textos y categorías de los modelos
	#define ARGUMENTOS_FIJOS 3

	// Obtiene el número de argumentos de la función
	new icategorias = numargs();

	// Celda real que se debe utilizar
	new icelda = getVehicleCellModel(modelid);

	#if !defined A_VEH_SIMPLE
		// Celda solo para creados (con el incluido)
		new icelda2 = icelda-NATIVE_VEHICLE_MODELS;
	#endif

	// Configuración inicial del nuevo modelo
	_@veh_mod[icelda][_@mod_@info] =
		(
			// Se ha creado el nuevo modelo
			((1 & 0x1) << _@VEH_INFO_CREATED) |
			// Modelo base
			((baseid-MIN_NATIVE_VEHICLE_MODEL & 0xFF) << _@VEH_INFO_BASE) |
			// Nuevo ID del modelo creado
			((modelid & 0xFFF) << _@VEH_INFO_MODEL) |
			// Cantidad de objetos que estan pegados en el modelo
			((0 & 0xFF) << _@VEH_INFO_OBJECTS)
		);

	// Memoria
	#if defined A_VEH_LESS
		// Guarda el nombre del vehículo
		strpack(_@veh_mod[icelda][_@mod_@name], name, 32);
	// Velocidad
	#else
		// Guarda el nombre del vehículo
		format(_@veh_mod[icelda][_@mod_@name], 32, name);
	#endif

	// Distintas opciones de los nuevos modelos
	{
		//
		new
			// Si quiere la opción de objetos en los nuevos modelos
			#if !defined A_VEH_OBJECT_NO
				// Conteo de objetos que estarán en el modelo
				iconteobjects,
			#endif
			// Si quiere la opción de los textos en los nuevos modelos
			#if !defined A_VEH_TEXT_NO
				// Conteo de textos que se pegarán al modelo
				iconteotexts,
			#endif
			// Se establecieron las categorías o no
			bool:icatesta;

		for(new iarguments = ARGUMENTOS_FIJOS; iarguments < icategorias; iarguments++)
		{
			// Recorrido por todos los objetos argumentos

			// Tipo de argumento que se analizará
			new iargtipo = floatround(Float:getarg(iarguments, 0), floatround_ceil);

			// Tiene habilitada la opción de los objetos en los modelos nuevos
			#if !defined A_VEH_OBJECT_NO
				// Verifica si este argumento es de un objeto
				if(float(iargtipo) == floatround(Float:_@object, floatround_ceil))
				{
					// Tipo de argumento de objeto pegado

					// Inicio de los parámetros reales
					new tmp = 1;

					// Guarda el modelo del objeto que se pegará
					_@veh_obj[icelda2][_@objects_@models][iconteobjects >> 0x1] |= ((floatround(Float:getarg(iarguments, tmp), floatround_floor) & 0xFFFF) << ((iconteobjects & 0x1) ? (0xF) : (0x0)));
					
					// Coordenadas del objeto atado
					{
						while(tmp < MAX_VEHICLE_OBJECT_DATA)
							// Recorrido por todas las coordenadas que se quieren obtener
							_@veh_obj[icelda2][_@objects_@position][iconteobjects*MAX_VEHICLE_OBJECT_DATA+(tmp-1)] = Float:getarg(iarguments, ++tmp);
					}

					// Aumenta el conteo de objetos que se pegarán al modelo
					iconteobjects++;
				}
			#endif

			if(float(iargtipo) == floatround(Float:_@categories, floatround_ceil))
			{
				// Tipo de argumento de categoría

				// Le establece las categorías
				_@veh_mod[icelda][_@mod_@categories][0] = getarg(iarguments, 1);

				// Se establecieron categorías
				icatesta = true;
			}

			// Tiene habilitada la opción de los textos en los modelos nuevos
			#if !defined A_VEH_TEXT_NO
				// Verifica si este argumento es de un texto
				if(float(iargtipo) == floatround(Float:_@text, floatround_ceil))
				{
					// Tipo de argumento de material text

					// Celda que se manejará sobre el texto de este modelo
					new celda = icelda2*MAX_VEHICLE_ATTACHED_TEXTS+iconteotexts;

					// Obtener las posiciones de los objetos
					{
						// Inicio de los parámetros reales
						new tmp = 1;

						// Objeto ID
						_@veh_text[celda][_@text_@model] = floatround(Float:getarg(iarguments, tmp), floatround_floor);

						// Coordenadas del objeto atado
						while(tmp < MAX_VEHICLE_OBJECT_DATA+1) // +1 es porque se inició el bucle cuando la variable tmp ya estaba en 1
							// Recorrido por todas las coordenadas que se quieren obtener
							_@veh_text[celda][_@text_@position][(tmp-1)] = Float:getarg(iarguments, ++tmp);
					}

					// Parámetros de función
					{
						for(new i = 1; _@en@veh_@texts:i < _@en@veh_@texts-_@en@veh_@texts:4; i++)
						{
							// Recorrido por los datos disponibles de los textos que se guardarán

							// Guarda el parámetro obtenido
							_@veh_text[celda][_@en@veh_@texts:i] = getarg(iarguments+1, i-1);
						}
					}

					// Texto
					{
						//
						new
							icaracter, // Guarda el caracter actual
							iconteo; // Conteo de los caracteres encontrados

						#if defined A_VEH_LESS
							// Utilizar menos memoria
							new source[MAX_VEHICLE_ATTACHED_TEXT_LEN];
						#endif

						for(new i = 0; i < MAX_VEHICLE_ATTACHED_TEXT_LEN; i++)
						{
							// Obtiene el caracter actual
							icaracter = getarg(iarguments+2, iconteo);

							// Concatena el caracter al texto del objeto
							#if defined A_VEH_LESS
								// Utilizar menos memoria
								source[iconteo++] = icaracter;
							#else
								// Mas velocidad
								_@veh_text[celda][_@text_@string][iconteo++] = icaracter;
							#endif

							// Llegó al término de la cadena del texto del objeto
							if(icaracter == EOS) break;
						}

						#if defined A_VEH_LESS
							// Utilizar menos memoria
							strpack(_@veh_text[celda][_@text_@string], source, MAX_VEHICLE_ATTACHED_TEXT_LEN);
						#endif
					}

					// Fuente
					{
						//
						new
							icaracter, // Guarda el caracter actual
							iconteo; // Conteo de los caracteres encontrados

						#if defined A_VEH_LESS
							// Utilizar menos memoria
							new source[MAX_VEHICLE_ATTACHED_TEXT_LEN];
						#endif

						for(new i = 0; i < 32; i++)
						{
							// Obtiene el caracter actual
							icaracter = getarg(iarguments+3, iconteo);

							// Concatena el caracter al nombre de la fuente
							#if defined A_VEH_LESS
								// Utilizar menos memoria
								source[iconteo++] = icaracter;
							#else
								// Mas velocidad
								_@veh_text[celda][_@text_@fontface][iconteo++] = icaracter;
							#endif

							// Llegó al término de la cadena del nombre de la fuente
							if(icaracter == EOS) break;
						}

						#if defined A_VEH_LESS
							// Utilizar menos memoria
							strpack(_@veh_text[celda][_@text_@fontface], source, MAX_VEHICLE_FONT_LEN);
						#endif
					}

					// Aumenta el conteo de textos que se pegarán al modelo
					iconteotexts++;

					// Hace que se salte las demás opciones del material text
					iarguments += 3;
				}
			#endif
		}

		// Si quiere la opción de objetos en los nuevos modelos
		#if !defined A_VEH_OBJECT_NO
			// Conteo de objetos que se pegarán al modelo
				// Establece la cantidad de objetos atados al modelo
			_@veh_mod[icelda][_@mod_@info] |= ((iconteobjects & 0xFF) << _@VEH_INFO_OBJECTS);
		#endif

		// Si quiere la opción de los textos en los nuevos modelos
		#if !defined A_VEH_TEXT_NO
				// Cuantos objetos con texto se pegarán
			_@veh_mod[icelda][_@mod_@texts] = iconteotexts;
		#endif

		// Si no se establecieron categorías, se le establecerán las por defecto
		if(!icatesta)
			// Copia las categorías del vehículo desde cual se copia
			_@veh_mod[icelda][_@mod_@categories][0] = _@veh_mod[baseid-MIN_NATIVE_VEHICLE_MODEL][_@mod_@categories][0],
			_@veh_mod[icelda][_@mod_@categories][1] = _@veh_mod[baseid-MIN_NATIVE_VEHICLE_MODEL][_@mod_@categories][1];
	}

	//
	#undef ARGUMENTOS_FIJOS

	return true;
}

#if !defined A_VEH_SIMPLE
	// Versión avanzada del "include"

	/*

		Función
			hook_aVeh@GetVehicleModel
		Descripción
			obtener el modelo de un vehículo de acuerdo a su ID de creación
		Parámetros
			- vehicleid
				ID del vehículo (identificador) al cual se quiere obtener
				el modelo; este identificador normalmente se obtiene al crearlo
				(el vehículo)
		Retorno
			- falso cuando el vehículo no existe
			- el modelo del vehículo
		Nota
			solo se utiliza cuando el "include" no esta en forma "simple" ya que
			cuando esta en dicha forma, se utiliza la función nativa de SA-MP

	*/
	stock hook_aVeh@GetVehicleModel(vehicleid)
	{		
		// El vehículo no es válido
		if(!IsValidVehicle(vehicleid)) return false;

		// Devuelve el modelo
		return _@veh_[vehicleid-1][_@veh_@modelid];
	}
#endif

#if !defined A_VEH_SIMPLE
	// Versión avanzada del incluido

	/*

		Función
			hook_aVeh@DestroyVehicle
		Descripción
			eliminar un vehículo creado con "CreateVehicle"
		Parámetros
			- vehicleid
				ID del vehículo que se eliminará
		Retorno
			- falso cuando el vehículo no existe (no ha sido creado, por ejemplo)
			- el modelo del vehículo
		Nota
			solo se utiliza cuando el "include" no esta en forma "simple" ya que
			cuando esta en dicha forma, se utiliza la función nativa de SA-MP

	*/
	stock hook_aVeh@DestroyVehicle(vehicleid)
	{
		// Destruir un vehículo

		// Obtener el modelo
		new modelo = hook_aVeh@GetVehicleModel(vehicleid);

		// El modelo del vehículo que va a ser eliminado, es inválido
		if(!modelo)
			// No se elimina
			return false;

		// Elimina el vehículo
		new retorno = DestroyVehicle(vehicleid);

		// El modelo es creado desde el "include"
		if(!isVehicleModelNative(modelo))
		{
			// Si esta utilizando los objetos en los modelos
			#if !defined A_VEH_OBJECT_NO

			#endif
		}

		// Retorna el resultado
		return retorno;
	}
#endif

// Si esta utilizando la versión avanzada
#if !defined A_VEH_SIMPLE

	/*

		Función
			hook_aVeh@CreateVehicle
		Descripción
			crear un vehículo
		Parámetros
			- vehicletype
				modelo del vehículo que se va a crear, incluyendo los creados con el "include"
			- Float:x
				posición X que tendrá el vehículo al momento de spawnear y respawnear
			- Float:y
				posición Y que tendrá el vehículo al momento de spawnear y respawnear
			- Float:z
				posición Z que tendrá el vehículo al momento de spawnear y respawnear
			- Float:rotation
				ángulo que tendrá el vehículo al momento de spawnear y respawnear
			- color1
				color #1 del vehículo
			- color2
				color #2 del vehículo
			- respawn_delay
				tiempo que demorará en respawnear el vehículo
			- addsiren
				el vehículo tendrá sirena o no
		Retorno
			- INVALID_VEHICLE_ID si el vehículo no se creó
			- si el vehículo es creado, entonces devolverá su ID
		Nota
			tambien se pueden crear modelos de vehículos que hayan sido generados mediante
			la función "createVehicleModel"

	*/
	stock hook_aVeh@CreateVehicle(vehicletype, Float:x, Float:y, Float:z, Float:rotation, color1, color2, respawn_delay, addsiren = 0)
	{
		// Modelo de vehículo no creado
		if(!isValidVehicleModel(vehicletype)) return INVALID_VEHICLE_ID;

		new
			// Obtener la celda real
			celda = getVehicleCellModel(vehicletype), // SA-MP y modelos creados con el incluido
			// Si esta utilizando la versión avanzada
			#if !defined A_VEH_SIMPLE
				// Celda especial de los no-nativos
				celda2 = (celda+MIN_NATIVE_VEHICLE_MODEL)-MAX_NATIVE_VEHICLE_MODEL, // Solo modelos creados con el incluido
			#endif
			// Guarda el modelo nativo de SA-MP
			imodelo = MIN_VEHICLE_MODEL+((_@veh_mod[celda][_@mod_@info] >> _@VEH_INFO_BASE) & 0xFF);

		// Crea el vehículo y obtiene la ID
		new _@id = CreateVehicle(imodelo, Float:x, Float:y, Float:z, Float:rotation, color1, color2, respawn_delay, addsiren);

		// No se creó el vehículo por límite de vehículos alcanzado
		if(_@id == INVALID_VEHICLE_ID)
			return INVALID_VEHICLE_ID;

		// El vehículo fue creado correctamente

		// Guarda la información del vehículo
		_@veh_[_@id-1][_@veh_@modelid] = vehicletype;

		// Si es un vehículo nativo
		if(isVehicleModelNative(vehicletype))
			return _@id;

		// Si esta utilizando la versión avanzada
		#if !defined A_VEH_OBJECT_NO
			// Opciones del incluido

			for(new bucle = (((_@veh_mod[celda][_@mod_@info] >> _@VEH_INFO_OBJECTS) & 0xFF) & 0xFFFF) << 0xF; bucle & 0xFFFF < (bucle >> 0xF) & 0xFFFF; bucle = (((bucle & 0xFFFF)+0b01) & 0xFFFF) | (((bucle >> 0xF) & 0xFFFF) & 0xFFFF) << 0xF)
			{
				// Recorrido por todos los objetos del modelo

				// Crea el objeto
				{
					#if defined A_VEH_STREAMERPLUGIN
						// Esta utilizando streamer plugin por lo que hará uso de sus funciones
						#define tmp@ CreateDynamicObject
					#else
						// Crea el objeto con las funciones nativas de SA:MP
						#define tmp@ CreateObject
					#endif

					// Crea el objeto y modelo del objeto
					new objetoid = tmp@((_@veh_obj[celda2][_@objects_@models][(bucle & 0xFFFF) >> 1] >> (((bucle & 0xFFFF) & 0x01) ? (0xF) : (0x0))) & 0xFFFF, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);

					//
					#undef tmp@

					// Guarda el ID (interno) del objeto pegado
					_@veh_[_@id-1][_@veh_@objectsID][(bucle & 0xFFFF) >> 1] = ((objetoid & 0xFFFF) << (((bucle & 0xFFFF) & 0x01) ? (0xF) : (0x0)));

					#if defined A_VEH_STREAMERPLUGIN
						// Esta utilizando streamer plugin por lo que hará uso de sus funciones
						#define tmp@ AttachDynamicObjectToVehicle
					#else
						// Ata el objeto con las funciones nativas de SA:MP
						#define tmp@ AttachObjectToVehicle
					#endif

					// Objeto ID (interno) - Vehiculo ID (interno)
					tmp@(objetoid, _@id,
					// OffsetX - OffsetY
					_@veh_obj[celda2][_@objects_@position][(bucle & 0xFFFF)*MAX_VEHICLE_OBJECT_DATA+0], _@veh_obj[celda2][_@objects_@position][(bucle & 0xFFFF)*MAX_VEHICLE_OBJECT_DATA+1],
					// OffsetZ - RotX
					_@veh_obj[celda2][_@objects_@position][(bucle & 0xFFFF)*MAX_VEHICLE_OBJECT_DATA+2], _@veh_obj[celda2][_@objects_@position][(bucle & 0xFFFF)*MAX_VEHICLE_OBJECT_DATA+3],
					// RotY - RotZ
					_@veh_obj[celda2][_@objects_@position][(bucle & 0xFFFF)*MAX_VEHICLE_OBJECT_DATA+4], _@veh_obj[celda2][_@objects_@position][(bucle & 0xFFFF)*MAX_VEHICLE_OBJECT_DATA+5]);

					//
					#undef tmp@
				}
			}
		#endif

		// Si esta utilizando la versión avanzada
		#if !defined A_VEH_TEXT_NO
			// Opciones del incluido

			for(new conteo = 0; conteo < _@veh_mod[celda][_@mod_@texts]; conteo++)
			{
				// Recorrido por todos los materialtext del modelo

				// Crea el objeto
				{
					#if defined A_VEH_STREAMERPLUGIN
						// Esta utilizando streamer plugin por lo que hará uso de sus funciones
						#define tmp@ CreateDynamicObject
					#else
						// Crea el objeto con las funciones nativas de SA:MP
						#define tmp@ CreateObject
					#endif
					// Crea el objeto y modelo del objeto
					new objetoid = tmp@(_@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@model], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);

					// Guarda el ID (interno) del objeto pegado
					_@veh_[_@id-1][_@veh_@textsID][conteo/2] = ((objetoid & 0xFFFF) << (((conteo/2) & 0x01) ? (0x10) : (0x0)));

					//
					#undef tmp@

					#if defined A_VEH_STREAMERPLUGIN
						// Esta utilizando streamer plugin por lo que hará uso de sus funciones
						#define tmp@ AttachDynamicObjectToVehicle
					#else
						// Ata el objeto con las funciones nativas de SA:MP
						#define tmp@ AttachObjectToVehicle
					#endif
					
					// Objeto ID (interno) - Vehiculo ID (interno)
					tmp@(objetoid, _@id,
					// OffsetX - OffsetY
					_@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@position][0], _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@position][1],
					// OffsetZ - RotX
					_@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@position][2], _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@position][3],
					// RotY - RotZ
					_@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@position][4], _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@position][5]);

					//
					#undef tmp@

					#if defined A_VEH_STREAMERPLUGIN
						// Esta utilizando streamer plugin por lo que hará uso de sus funciones
						#define tmp@ SetDynamicObjectMaterialText
					#else
						// Usa las funciones nativas de SA:MP
						#define tmp@ SetObjectMaterialText
					#endif
					
					// Objeto ID (interno) - Texto
					tmp@(objetoid, .text = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@string],
					// Index - Tamaño del material
					.materialindex = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@index], .materialsize = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@size],
					// Fuente tipográfica - Tamaño de la fuente
					.fontface = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@fontface], .fontsize = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@fontsize],
					// Color de la fuente - Color del fondo
					.fontcolor = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@fontcolor], .backcolor = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@backcolor],
					// Alineación del texto
					.textalignment = _@veh_text[(celda2*MAX_VEHICLE_ATTACHED_TEXTS)+conteo][_@text_@alignment]);

					//
					#undef tmp@
				}
			}
		#endif

		return _@id;
	}
#endif

/*

	Función
		isVehicleModelNative
	Descripción
		verificar si un modelo de vehículo es nativo de SA-MP o no
	Parámetros
		- modelid
			el modelo que se verificará
	Retorno
		- verdadero para cuando el modelo ingresado en el parámetro "modelid" es uno incluido en SA-MP
		- falso para cuando es uno inexistente o creado con la función "createVehicleModel"

*/
stock isVehicleModelNative(modelid)
{
	// El modelo esta entre los márgenes de SA-MP
	if(MIN_NATIVE_VEHICLE_MODEL <= modelid <= MAX_NATIVE_VEHICLE_MODEL)
		// Devuelve verdadero
		return true;

	// No es nativo
	return false;
}

/*

	Función
		isValidVehicleModel
	Descripción
		saber si un modelo de vehículo existe o no
	Parámetros
		- modelid
			modelo que se verificará si se puede utilizar para la creación de vehículos
	Retorno
		- falso si el modelo no existe
		- verdadero si el modelo se puede utilizar
	Nota
		funciona tanto para modelos nativos de SA-MP o para los creados mediante "createVehicleModel"

*/
stock isValidVehicleModel(modelid)
{
	// Obtiene la celda real
	new celda = getVehicleCellModel(modelid);

	// Ingresa un modelo inválido
	if(celda == INVALID_VEHICLE_MODEL) return false;

	// Este modelo ya esta creado
	if(((_@veh_mod[celda][_@mod_@info] >> _@VEH_INFO_CREATED) & 0x1)) return true;

	// Aun no se crea el modelo
	return false;
}

/*

	Función
		isValidVehicleModelToMake
	Descripción
		verificar si un modelo se puede crear (o ya fue creado)
	Parámetros
		- modelid
			modelo que se va a verificar
	Retorno
		- falso si no es válido
		- verdadero es válido
	Nota
		se utiliza para evitar el desborde de las celdas del máximo posible de modelos

*/
static isValidVehicleModelToMake(modelid)
{
	// Es válido para la creación de un modelo
	if(MIN_VEHICLE_MODEL <= modelid <= MAX_VEHICLE_MODEL) return true;

	// No es válido
	return false;
}

/*

	Función
		getVehicleModelBase
	Descripción
		obtener el modelo base desde el cual se creó un modelo
	Parámetros
		- modelid
			modelo del que se quiere obtener la base
	Retorno
		- INVALID_VEHICLE_MODEL si el modelo no existe
		- modelo base
	Nota
		si se utiliza con modelos nativos de SA-MP, devolverá el mismo modelo ingresado en el parámetro "modelid"

*/
stock getVehicleModelBase(modelid)
{
	// El modelo no existe
	if(!isValidVehicleModel(modelid)) return INVALID_VEHICLE_MODEL;

	// Obtener la celda que ocupa el modelo
	new celda = getVehicleCellModel(modelid);

	// Devuelve la base del modelo
	return ((_@veh_mod[celda][_@mod_@info] >> _@VEH_INFO_BASE) & 0xFF)+MIN_NATIVE_VEHICLE_MODEL;
}

/*

	Función
		getVehicleNameFromModel
	Descripción
		obtener el nombre de un modelo de vehículos
	Parámetros
		- modelid
			modelo del que se quiere obtener el nombre
		- name[]
			nombre del modelo
		- size
			tamaño máximo que se podrá almacenar en la variable que se ingrese en el parámetro "name"
	Retorno
		- falso si no se pudo obtener el nombre (modelo inexistente)
		- verdadero si se guardó el nombre del modelo "modelid" en la variable "name[]"

*/
stock getVehicleNameFromModel(modelid, name[], size = sizeof(name))
{
	// El modelo no esta creado
	if(!isValidVehicleModel(modelid)) return false;

	// El modelo esta creado

	// Obtiene la celda del modelo
	new celda = getVehicleCellModel(modelid);

	#if defined A_VEH_LESS
		// Memoria

		// Desempaqueta el nombre y lo deja en la variable
		strunpack(name, _@veh_mod[celda][_@mod_@name], size);
	#else
		// Velocidad

		// Copia el nombre a la variable
		format(name, size, _@veh_mod[celda][_@mod_@name]);
	#endif

	return true;
}

/*

	Función
		findVehicleModel
	Descripción
		buscar el modelo de un vehículo
	Parámetros
		- partOfName[]
			parte del nombre del modelo que se quiere buscar
	Retorno
		- INVALID_VEHICLE_MODEL si no se encuentra un modelo de acuerdo a los parámetros ingresados
		- modelo que corresponde con los parámetros de búsqueda
	Nota
		también busca entre modelos creados con "createVehicleModel"

*/
stock findVehicleModel(partOfName[] = 0)
{
	for(new i = MIN_NATIVE_VEHICLE_MODEL; i <= MAX_VEHICLE_MODEL; i++)
	{
		// Recorrido por todos los posibles modelos

		// Obtener la celda real del modelo actual
		//new celda = getVehicleCellModel(i);
		#define celda ((i)-(MIN_NATIVE_VEHICLE_MODEL))

		// El modelo no esta creado
		if(0b01 ^ (((_@veh_mod[celda][_@mod_@info] >> _@VEH_INFO_CREATED) & 0x1) & ((_@veh_mod[celda][_@mod_@info] >> _@VEH_INFO_CREATED) & 0x1))) continue;

		// El modelo esta creado

		// Busca en el contenido del nombre de este modelo
		if(strfind(_@veh_mod[celda][_@mod_@name], partOfName, true) != -1)
			// Lo encontró, y devuelve el modelo
			return (((_@veh_mod[celda][_@mod_@info] >> _@VEH_INFO_MODEL) & 0xFFF));

		//
		#undef celda
	}

	// No se encontró un modelo
	return INVALID_VEHICLE_MODEL;
}

/*

	Función
		isVehicleModelCategory
	Descripción
		saber si un modelo de vehículo tiene una categoría agregada
	Parámetros
		- modelid
			modelo del cual se buscará la categoría
		- category
			categoría que se verificará sobre el modelo
	Retorno
		- falso si el modelo ingresado en el parámetro "modelid" no tiene la categoría del parámetro "category"
		- verdadero si coinciden
	Nota
		también busca entre modelos creados con "createVehicleModel"

*/
stock isVehicleModelCategory(modelid, category)
{
	// El modelo no existe
	if(!isValidVehicleModel(modelid)) return false;

	// Obtiene la celda real
	new celda = getVehicleCellModel(modelid);

	// Obtiene la ID de la categoría
	new real = (category & 0b01 << 0x1F) ? category+0x1F : category;

	// Si es de la categoría
	if(_@veh_mod[celda][_@mod_@categories][category & 0b01 << 0x1F] & real) return true;

	// No es de la categoría
	return false;
}

/*

	Función
		getVehicleModelCategory
	Descripción
		obtener todas las categorías de un modelo de vehículo
	Parámetros
		- modelid
			modelo del cual se obtendrán las categorías
		- &internal
			variable donde se guardarán las categorías internas
		- &external
			variable donde se guardarán las categorías externas
	Retorno
		- falso si el modelo del parámetro "modelid" no existe
		- verdadero si las categorías fueron obtenidas correctamente
	Nota
		las categorías internas son las establecidas por el "include" y las "externas" las que se pueden crear desde otro archivo

*/
stock getVehicleModelCategory(modelid, &internal, &external = -1)
{
	// El modelo no existe
	if(!isValidVehicleModel(modelid)) return false;

	// Celda real que se debe utilizar
	new celda = getVehicleCellModel(modelid); // Nativos y creados

	// Obtener las categorías internas de los modelos
	internal = _@veh_mod[celda][_@mod_@categories][0];

	if(~external)
	{
		// Ingresa una variable para guardar las categorías agregadas externamente
		external = _@veh_mod[celda][_@mod_@categories][1];
	}

	// Funcionó correctamente
	return true;
}

/*

	Función
		addVehicleModelCategory
	Descripción
		agregar una categoría a un modelo de vehículo
	Parámetros
		- modelid
			modelo al cual se le agregará una categoría
		- category
			categoría que se agregará al modelo de vehículo
	Retorno
		- falso si el modelo del parámetro "modelid" no existe o ya tenía la categoría; la categoría no fué agregada
		- verdadero si la categoría fue agregada correctamente

*/
stock addVehicleModelCategory(modelid, category)
{
	// El modelo no existe
	if(!isValidVehicleModel(modelid)) return false;

	// Ya tiene la categoría
	if(isVehicleModelCategory(modelid, category)) return false;

	// Celda real que se debe utilizar
	new celda = getVehicleCellModel(modelid); // Nativos y creados

	// Categoría real
	new real = (category & 0b01 << 0x1F) ? ~category+0b01 : category;

	// Agrega la nueva categoría
	_@veh_mod[celda][_@mod_@categories][(category & 0b01 << 0x1F) ? 1 : 0] |= real;

	// Se agregó correctamente
	return true;
}

/*

	Función
		removeVehicleModelCategory
	Descripción
		eliminar una categoría de un modelo de vehículo
	Parámetros
		- modelid
			modelo al cual se le eliminará la categoría
		- category
			categoría que se eliminará del modelo
	Retorno
		- falso si el modelo no existe o no tiene la categoría que se intenta eliminar
		- verdadero si la categoría fue eliminada correctamente

*/
stock removeVehicleModelCategory(modelid, category)
{
	// El modelo no existe
	if(!isValidVehicleModel(modelid)) return false;

	// No tiene la categoría
	if(!IsVehicleModelCategory(modelid, category)) return false;

	// Celda real que se debe utilizar
	new celda = getVehicleCellModel(modelid); // Nativos y creados

	// En el caso de que sea una categoría creada externamente, obtiene su ID
	new real = (category & 0b01 << 0x1F) ? ~category+0b01 : category;

	// Elimina la categoría del modelo
	_@veh_mod[celda][_@mod_@categories][(category & 0b01 << 0x1F) ? 1 : 0] &= ~real;

	// Eliminada correctamente
	return true;
}

// Versión avanzada del "incluido"
#if !defined A_VEH_SIMPLE
	// Cambio con las versiones originales de SA-MP
	#tryinclude <aINC\a_vehiculos\hooks>
	#if !defined _a_veh_hooks_included
		// No se incluyó el archivo "hooks.inc"
		#error no se encuentra el archivo "hooks.inc" de "aINC\a_vehiculos\hooks.inc"
		#error "a_vehiculos.inc" no puede funcionar sin este archivo
	#endif
#endif

// Incluimos los vehículos nativos de SA-MP
#tryinclude <aINC\a_vehiculos\nativos>
#if !defined _a_veh_nativos_included
	// No se incluyó el archivo "nativos.inc"
	#error no se encuentra el archivo "nativos.inc" de "aINC\a_vehiculos\nativos.inc"
	#error "a_vehiculos.inc" no puede funcionar sin este archivo
#endif

// Utilizar las funciones extendidas de los vehículos
#if defined A_VEH_EXTENDED
	// Incluimos las funciones extendidas de los vehículos
	#tryinclude <aINC\a_vehiculos\extendido>
	#if !defined _a_veh_ex_included
		// No tiene el archivo para las funciones extendidas
		#error las funciones extendidas de "a_vehiculos.inc" no pueden funcionar
		#error falta el archivo "extendido.inc" de "aINC\a_vehiculos\extendido.inc"
	#endif
#endif

// Utilizar las funciones referentes a los componentes de los vehículos
#if defined A_VEH_COMPONENTS
	// Incluimos las funciones de los componentes de los vehículos
	#tryinclude <aINC\a_vehiculos\componentes>
	#if !defined _a_veh_comp_included
		// No tiene el archivo para las funciones extendidas
		#error las funciones para componentes de "a_vehiculos.inc" no pueden funcionar
		#error falta el archivo "componentes.inc" de "aINC\a_vehiculos\componentes.inc"
	#endif
#endif
