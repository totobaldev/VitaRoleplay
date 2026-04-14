// ================= INCLUDES =================
#include <a_samp>
#include <core>
#include <float>
#include <zcmd>
#define SSCANF_NO_NICE_FEATURES
#include <sscanf2>
#include <a_mysql>
#include <streamer>

// 24/7
// 24/7
// ================= VARIABLES GLOBALES (Restauradas) =================
new MySQL:dbHandle;

// Defines Globales Dialogs
// Defines Globales Dialogs
#define DIALOG_LOCALIZAR_AUTO 10001
#define DIALOG_GRUA_LISTA     10002

#define DPRENDAS              25005
#define DPRENDAS2             25006


// ================= VARIABLES GROTTI =================
#define NUM_GROTTI_EXHIB 7
static const GrottiVehIDs[NUM_GROTTI_EXHIB] = {480, 545, 480, 562, 474, 434, 508};
static const Float:GrottiVehPos[NUM_GROTTI_EXHIB][4] = {
	{562.9308, -1290.9261, 16.8918, 0.0},
	{555.9108, -1290.9261, 17.0518, 0.0},
	{542.2508, -1290.9261, 17.0118, 0.0},
	{549.1308, -1290.9261, 16.9118, 0.0},
	{535.2308, -1290.9261, 17.0118, 0.0},
	{528.2308, -1290.9261, 17.1918, 0.0},
	{521.7308, -1289.7861, 17.4918, 0.0}
};
static const GrottiVehPrecio[NUM_GROTTI_EXHIB] = {120000, 90000, 120000, 95000, 70000, 1000, 1500};
static const bool:GrottiVehEsVIP[NUM_GROTTI_EXHIB] = {false, false, false, false, false, true, true};
new GrottiVehExhibID[NUM_GROTTI_EXHIB];
new Text3D:GrottiVehText[NUM_GROTTI_EXHIB];


// ================= SISTEMA DE VENTAS =================
#define OFERTA_NINGUNA      0
#define OFERTA_ARMA         1
#define OFERTA_CRACK        2
#define OFERTA_MEDICAMENTOS 3


// TextDraws Login/Registro
new Text:gCineBarTop;
new Text:gCineBarBottom;

// Variables para la Barra de Nivel (3 capas: borde, fondo, relleno)
new PlayerText:pBarraNivel[MAX_PLAYERS][3];

// Macro para calcular el porcentaje de la barra
#define pb_percent(%1,%2,%3,%4) ((%1 - 6.0) + ((((%1 + 6.0 + %2 - 2.0) - %1) / %3) * %4))

// ================= MÚSICA LOGIN/REGISTRO =================
#define LOGIN_MUSIC_URL "https://dl.dropboxusercontent.com/scl/fi/n37a9penulwys54y25c7r/musica_intro.mp3?rlkey=325o6ek11425luwmbnnafcqoe&st=mo0lmhaq&dl=1"


// Sistema de Vehículos
#define MAX_VEHICULOS_DEALER 7

// --- SISTEMA DE GASOLINA Y VELOCÍMETRO NATIVO ---
#define MAX_GASOLINA 100
new VehiculoGasolina[MAX_VEHICLES];
new Float:VehiculoOdometer[MAX_VEHICLES];
new TimerActualizarSpeedo; // Handle para timer global si se usa
new TimerConsumoGasolina;

new PlayerText:ptd_SpeedoFondo[MAX_PLAYERS];
new PlayerText:ptd_SpeedoBorde[MAX_PLAYERS];
new PlayerText:ptd_SpeedValueNum[MAX_PLAYERS];
new PlayerText:ptd_KMHLabelTxt[MAX_PLAYERS];
new PlayerText:ptd_FuelValueNum[MAX_PLAYERS];
new PlayerText:ptd_HPValueNum[MAX_PLAYERS];
new PlayerText:ptd_SpeedoOdometer[MAX_PLAYERS];
new PlayerText:ptd_KilometrajeLabel[MAX_PLAYERS];
new PlayerText:ptd_SpeedoFade[MAX_PLAYERS][20]; // 10 capas por lado para un desvanecido total
new pSpeedoTimer[MAX_PLAYERS]; // Mantenemos el timer por jugador para eficiencia
new Text3D:pHeridoLabel[MAX_PLAYERS];            // Etiqueta "Jugador herido" (Nuevo)
new Text3D:pAdminLabel[MAX_PLAYERS];             // Etiqueta "Administrador"


// Variables para el vehículo propio del jugador (SISTEMA MULTI-VEHICULO)
#define MAX_PLAYER_VEHICULOS 4

// ================= TELEPHONE SYSTEM =================
#define ESTADO_LIBRE 0
#define ESTADO_LLAMANDO 1
#define ESTADO_RECIBIENDO 2
#define ESTADO_RECIBIENDO 2
#define ESTADO_EN_LLAMADA 3

new pCheckpointType[MAX_PLAYERS]; // 1 = Localizar Auto
new pCallState[MAX_PLAYERS];
new pCallPartner[MAX_PLAYERS];
new pCallTime[MAX_PLAYERS];
new pCallTimer[MAX_PLAYERS];
new PlayerVehiculoID[MAX_PLAYERS][MAX_PLAYER_VEHICULOS];
new PlayerVehiculoModelo[MAX_PLAYERS][MAX_PLAYER_VEHICULOS];
new PlayerVehiculoMatricula[MAX_PLAYERS][MAX_PLAYER_VEHICULOS][13];
new PlayerVehiculoColor1[MAX_PLAYERS][MAX_PLAYER_VEHICULOS];
new PlayerVehiculoColor2[MAX_PLAYERS][MAX_PLAYER_VEHICULOS];
new Float:PlayerVehiculoPos[MAX_PLAYERS][MAX_PLAYER_VEHICULOS][4];
new PlayerVehiculoDB[MAX_PLAYERS][MAX_PLAYER_VEHICULOS];
new Float:PlayerVehiculoHP[MAX_PLAYERS][MAX_PLAYER_VEHICULOS];
new Float:PlayerVehiculoKM[MAX_PLAYERS][MAX_PLAYER_VEHICULOS];
// (Variable PlayerVehiculoTuning eliminada por desuso)

// ================= TEXTDRAWS =================
new Text:TDEditor_TD[3];

// === Regalo de bienvenida ===
static Float:gRegaloPos[3] = {1142.2006, -1428.9751, 15.7969};
new gRegaloPickup;

// === Sistema de Bicis de Bienvenida ===
static Float:gBicisPos[3] = {1142.82922, -1413.50256, 13.43390};
new gBicisObjeto;
new BiciVehiculoID[MAX_PLAYERS] = {INVALID_VEHICLE_ID, ...};
new Float:gBicisRotZ = 0.0; // Ángulo de rotación actual
new Float:gBicisOffsetZ = 0.0; // Offset Z para movimiento flotante
new bool:gBicisSubiendo = true; // Dirección del movimiento

// === Sistema de Clima Dinámico ===
new gHoraActual = 12; // Hora actual del servidor (0-23)
new gMinutoActual = 0; // Minuto actual (0-59)

// Variables de posicionamiento y compatibilidad
static Float:gPoliciaPuertaExterior[3] = {1555.5015, -1675.6210, 16.1953};
new g_EmptyParams[1] = "";

// ================= HOSPITAL PARKING INTERIOR (VW 5) =================
#define HOSPITAL_PARKING_VW 5
static Float:gHospitalParkingExterior[4] = {1178.3699, -1308.6792, 13.9878, 269.5551}; // Entrada exterior (LS Hospital)
static Float:gHospitalParkingInterior[4] = {-2580.8782, 658.2363, 14.6021, 180.0271}; // Interior (San Fierro)


// Variables de sesión para Login Profesional
new pLoginActorID[MAX_PLAYERS];
new pLoginActorDancer[MAX_PLAYERS];
new pLoginActorSmoker[MAX_PLAYERS];
new pLoginActorActress[MAX_PLAYERS];

// Actores y Vehículos (Compatibilidad)
new gActorShifu;
new gActorHabibi;
new gActorHugo;
new VehiculoPolicia1;
new VehiculoPolicia2;

// ================= ESTRUCTURA DE TIENDAS =================
enum E_TIENDA_DATA {
	tienda_nombre[32],
	Float:tienda_ext_x,
	Float:tienda_ext_y,
	Float:tienda_ext_z,
	Float:tienda_ext_a,
	Float:tienda_int_x,
	Float:tienda_int_y,
	Float:tienda_int_z,
	Float:tienda_int_a,
	tienda_interior,
	tienda_icono
};

// --- DATA: 24/7 ---
// Variedad de interiores:
// 17 = Tu diseño (GRANDE)
// 18 = Estilo Market (PEQUEÑO)
// 4  = Estilo Clásico
new const gTiendas247[][E_TIENDA_DATA] = {
	// Nombre, ExtX, ExtY, ExtZ, ExtA, IntX, IntY, IntZ, IntA, Interior, Icono
	{"24/7 Unity", 1833.7745, -1842.4498, 13.5781, 0.0, -30.9007, -91.4636, 1003.5469, 0.0, 18, 17},
	{"24/7 Vinewood", 1315.5830, -897.7324, 39.5781, 0.0, -25.8131, -188.0023, 1003.5469, 0.0, 17, 17},
	{"24/7 Market", 1112.1129, -1370.0366, 13.9843, 0.0, -30.9007, -91.4636, 1003.5469, 0.0, 18, 17},
	{"24/7 Centro", 1565.6444, -1171.1234, 24.0931, 0.0, -25.8131, -188.0023, 1003.5469, 0.0, 17, 17},
	{"24/7 LS Oeste", 1352.3689, -1759.2521, 13.5078, 0.0, -27.3931, -58.2556, 1003.6500, 180.0, 6, 17},
	{"24/7 SF", -2442.7354, 755.4177, 35.1719, 0.0, -30.9007, -91.4636, 1003.5469, 0.0, 18, 17},
	{"24/7 LV", 2194.9385, 1991.0005, 12.2969, 0.0, -25.8131, -188.0023, 1003.5469, 0.0, 17, 17},
	{"24/7 Fort Carson", 2247.6574, 2396.1682, 10.8203, 0.0, -30.9007, -91.4636, 1003.5469, 0.0, 18, 17},
	{"24/7 Mullholland", 2424.2266, -1742.7798, 13.5457, 0.0, -25.8131, -188.0023, 1003.5469, 0.0, 17, 17}
};

// --- DATA: TIENDAS DE ROPA ---
new const gTiendasRopa[][E_TIENDA_DATA] = {
	// Nombre, ExtX, ExtY, ExtZ, ExtA, IntX, IntY, IntZ, IntA, Interior, Icono
	{"Binco LS", 2244.4436, -1665.2526, 15.4766, 0.0, 207.6859, -110.8290, 1005.1328, 0.0, 11, 45},
	{"Zip LS", 1456.4785, -1137.6067, 23.9485, 0.0, 161.4287, -96.9712, 1001.8047, 0.0, 16, 45},
	{"SubUrban LS", 2112.9055, -1211.4561, 23.9629, 270.0, 203.9241, -50.6627, 1001.8047, 0.0, 1, 45},
	{"Victim LS", 461.7039, -1500.7959, 31.0453, 270.0, 227.5291, -8.1299, 1002.2109, 0.0, 12, 45},
	{"Didier Sachs LS", 454.2013, -1477.9746, 30.8137, 270.0, 204.2934, -168.8588, 1000.5234, 0.0, 14, 45},
	{"ProLaps LS", 499.5177, -1360.6284, 16.3690, 0.0, 207.0226, -140.2560, 1003.5078, 0.0, 3, 45}
};

// ================= COLOR CONSTANTS =================
// ================= COLOR CONSTANTS =================
#define COLOR_VERDE 0x33FF33AA
#define COLOR_CIELO 0xFFF4A460 // Canal Cielo (prefijo)
#define COLOR_BLANCO 0xFFFFFFFF // Texto blanco
#define COLOR_FUERA_ROL 0xDDDDDDFF // #dddddd, color para chat OOC (/b)
#define COLOR_ROJO 0xFF0000FF // Color rojo para mensajes de error
#define COLOR_GRIS 0xAFAFAFAA // Color gris
#define COLOR_BLUE_POLICIA 0x3399FFFF // Azul policía (R:33 G:99 B:FF)
#define COLOR_MEGAFONO 0x00BFFFFF // Color cyan para megáfono
#define COLOR_MORADO 0xC2A2DAFF // Color morado para acciones
#define COLOR_AMARILLO 0xFFCC00FF
#define COLOR_CANALCIELO 0xFFF4A460
// Colores Vita
#define COLOR_VITA_BRONZE_DARK  0xB8860BFF
#define COLOR_VITA_BRONZE_LIGHT 0xE0C080FF
// Colores Barra Nivel
#define COLOR_BARRA_BORDE  0x000000FF // Negro sólido
#define COLOR_BARRA_FONDO  0x696969FF // Gris Oscuro (DimGray)
#define COLOR_BARRA_LLENA  0xFFFFFFFF // Gris Claro / Casi Blanco
#define RANGO_CHAT_IC 20.0      // Rango en metros para chat IC (normal)
#define RANGO_CHAT_OOC 15.0     // Rango en metros para chat OOC (/b)
#define RANGO_GRITO 40.0        // Rango para gritos
#define RANGO_SUSURRO 5.0       // Rango para susurros

// ================= HOSPITALES (Posiciones de spawn al morir) =================
#define MAX_HOSPITALES 4
static Float:gHospitales[MAX_HOSPITALES][4] = {
	{1172.0809,-1323.3261,15.4029, 270.0},  // Hospital Los Santos Central
	{2034.1003,-1401.6727,17.2941, 140.0},  // Hospital Los Santos Jefferson
	{1607.4504,1815.2471,12.5, 180.0},   // Hospital Las Venturas
	{-2661.7305,599.8032,14.4531, 180.0}    // Hospital San Fierro
};


// ================= SISTEMA DE ARMAS VISIBLES EN ESPALDA =================
// Slots de armas para el sistema de visibilidad (IDs de attached objects)
#define SLOT_ARMA_MELEE     6    // Armas cuerpo a cuerpo
#define SLOT_ARMA_SMG       5    // Micro SMG, MP5, Tec-9
#define SLOT_ARMA_PISTOLA   9    // Pistolas en pierna
#define SLOT_ARMA_ESCOPETA  7    // Escopetas y Rifles
#define SLOT_ARMA_ASALTO    8    // AK-47, M4, etc.

// Variables para recordar armas del jugador por slot
new PlayerArmaSlot[MAX_PLAYERS][13]; // Slots 0-12 de armas SAMP

// ================= PLAYER DATA =================
enum pDatos
{
	bool:registrado,
	bool:logeado,
	sexo,
	correo[64],
	contrasena[64],
	paso_registro,
	mostrar_bienvenida, // flag para mostrar bienvenida tras respawn
	nivel, // nivel del jugador
	paydays, // cantidad de paydays acumulados para el siguiente nivel
	skin, // skin del jugador
	armas[256], // armas serializadas
	bool:armas_vacio_valido, // true si se debe persistir armas='' (drop/muerte)
	Float:pos_x,
	Float:pos_y,
	Float:pos_z,
	Float:angulo,
	virtual_world,
	interior,
	id,
	admin, // 0 = Usuario, 1 = Administrador
	bool:agonizando, // Estado de agonía al morir
	bool:tenia_armas, // Si tenía armas cuando murió
	dinero_perdido, // Dinero perdido al morir
	coins, // Moneda VIP
	crack, // Cantidad de crack que tiene el jugador
	medicamentos, // Cantidad de medicamentos que tiene el jugador
	bool:regalo_recibido, // Si ya recibió el regalo de bienvenida
	trabajo, // 0 = Desempleado, 1 = Policía
	rango_policia, // 0 = Sin rango, 1-8 = Cadete a Comisario
	bool:es_swat, // Si es miembro de la división SWAT
	placa_policia, // Número de placa policial
	bool:uniforme_policia, // Si tiene uniforme de policía puesto
	skin_civil, // Skin civil guardado antes de ponerse uniforme
	spawn_hospital, // ID del hospital donde spawneará (-1 = spawn normal)

	// Telefonía y Salud (NUEVO)
	bool:tiene_telefono, // 0 = No, 1 = Si
	numero_telefono, // Número asignado
	gastos_medicos, // Gastos acumulados
	bool:tiene_guia, // 0 = No, 1 = Si (Guía Telefónica)

	Float:agonizado_x,
	Float:agonizado_y,
	Float:agonizado_z,
	agonizado_int,
	agonizado_vw,
	agonizado_desde // Timestamp de cuando entró en agonía para evitar remate instantáneo
};

#define MAX_PRENDAS_PLAYER 30
#define MAX_ACCESORIOS_PUESTOS 10

enum E_PRENDA_DATA {
	prenda_db_id,
	prenda_model,
	prenda_bone,
	Float:p_pos_x, Float:p_pos_y, Float:p_pos_z,
	Float:p_rot_x, Float:p_rot_y, Float:p_rot_z,
	Float:p_scale_x, Float:p_scale_y, Float:p_scale_z,
	bool:p_equipada
}
new PlayerPrendas[MAX_PLAYERS][MAX_PRENDAS_PLAYER][E_PRENDA_DATA];
new PlayerPrendasCargadas[MAX_PLAYERS];
new gEditandoPrendaID[MAX_PLAYERS]; // ID local (index) de la prenda que se está editando

new PlayerDatos[MAX_PLAYERS][pDatos];
new AgoniaTimer[MAX_PLAYERS]; // Timer para sangrado durante agonía
new PaydayTimer[MAX_PLAYERS];
new bool:gArmasRetryPending[MAX_PLAYERS];
new bool:gHasPaydaysColumn = false;
#define PAYDAY_INTERVAL_MS (3600000)
#define PAYDAY_DINERO 500

forward OnCheckPaydaysColumn();
forward Payday(playerid);
forward GuardarArmasJugadorRetry(playerid);
forward OnCargarPrendas(playerid);
forward ShowLoginDialog(playerid);
forward ShowRegisterDialog(playerid);



// Variables para ofertas de venta
new OfertaTipo[MAX_PLAYERS];          // Tipo de oferta (arma, crack, medicamentos)
new OfertaItem[MAX_PLAYERS];          // ID del item (weaponid si es arma)
new OfertaPrecio[MAX_PLAYERS];        // Precio ofrecido
new OfertaVendedor[MAX_PLAYERS];      // ID del vendedor
new OfertaCantidad[MAX_PLAYERS];      // Cantidad (para crack/medicamentos)
new OfertaTiempo[MAX_PLAYERS];        // Tiempo (gettime) cuando se creó la oferta
#define TIEMPO_EXPIRACION_OFERTA 30   // Segundos para que expire una oferta

// Guardar el vehículo de kitcreador por jugador
new KitVehiculoID[MAX_PLAYERS] = {INVALID_VEHICLE_ID, ...};


// ================= VARIABLES PARA ROBOS DE TIENDAS =================
#define TIENDA_SEXSHOP 0
#define TIENDA_247 1
#define MAX_TIENDAS_ROBO 2

// IDs de actores (se asignan en OnGameModeInit)
new gTiendaActorID[MAX_TIENDAS_ROBO];
// Cooldown de robo (timestamp hasta cuando no se puede volver a robar)
new gTiendaRobadaHasta[MAX_TIENDAS_ROBO];
// Dinero disponible para recoger tras robo
new gTiendaDineroDisponible[MAX_TIENDAS_ROBO];
// Pickup de dinero tras robo
new gTiendaDineroPickup[MAX_TIENDAS_ROBO];
// Label de dinero tras robo
new Text3D:gTiendaDineroLabel[MAX_TIENDAS_ROBO];
// ID del jugador que está robando actualmente cada tienda (-1 = nadie)
new gTiendaRobandoID[MAX_TIENDAS_ROBO] = {-1, -1};
new bool:gActorSacandoDinero[MAX_TIENDAS_ROBO]; // Para saber si el actor está en animación de sacar dinero
// Cooldown por jugador para evitar spam de robo
new gJugadorRobandoHasta[MAX_PLAYERS];
new gLimpiezaCargosTimer[MAX_PLAYERS]; // Timer para limpiar cargos tras el robo

// ================= SISTEMA LOBBY DE DINERO (ADMIN) =================
#define MAX_LOBBY_PICKUPS 100
new gLobbyPickup[MAX_LOBBY_PICKUPS] = {-1, ...};
new gLobbyDineroVal[MAX_LOBBY_PICKUPS];
new gLobbyLabel[MAX_LOBBY_PICKUPS] = { -1, ... }; // Labels dinámicos
new Float:gLobbyPickupPos[MAX_LOBBY_PICKUPS][3];
new bool:gAdminLobby[MAX_PLAYERS];
new gAdminLobbyTimer[MAX_PLAYERS];
new gNextLobbySlot = 0;

// ================= PICKUPS Y BIENVENIDA =================
new bool:MostroBienvenida[MAX_PLAYERS];
new lspdBarrier; // Objeto barrera LSPD
new bool:lspdBarrierOpen = false; // Estado barrera
new lspdBarrierTick; // Anti-spam
new gLSPDFleet[14]; // Array para flota LSPD restringida
new pLoginSnow[MAX_PLAYERS]; // Objeto de nieve 1 para login/registro
new pLoginSnow2[MAX_PLAYERS]; // Objeto de nieve 2 para login/registro
new pLoginSnow3[MAX_PLAYERS]; // Objeto de nieve 3 para login/registro
new pLoginSnow4[MAX_PLAYERS]; // Objeto de nieve 4 para login/registro
new pLoginSnow5[MAX_PLAYERS]; // Objeto de nieve 5 para login/registro
new pLoginSnow6[MAX_PLAYERS]; // Objeto de nieve 6 para login/registro

// Mensaje de bienvenida de Habibi tras entrar al 24/7
forward MensajeHabibiBienvenida(playerid);
public MensajeHabibiBienvenida(playerid)
{
	new mensaje[128];
	format(mensaje, sizeof(mensaje), "Habibi: ¡Bienvenido, amigo! Si necesitas algo, dímelo sin miedo.");
	SendClientMessage(playerid, 0x00CFFFFF, mensaje);
	return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
	if(ProcesarDialogosVehiculos(playerid, dialogid, response, listitem)) return 1;
	// Check Grotti System Dialogs first
	if(OnDialogResponse_Grotti(playerid, dialogid, response, listitem, inputtext)) return 1;
	if(OnGrottiCallResponse(playerid, dialogid, response, listitem, inputtext)) return 1;

	// DIALOGO DE LISTADO DE PRENDAS (DPRENDAS)
	if(dialogid == DPRENDAS)
	{
		if(!response) return 1;

		new item = listitem;
		if(item < 0 || item >= PlayerPrendasCargadas[playerid]) return 1;
		gEditandoPrendaID[playerid] = item;

		new menu[128];
		format(menu, 128, "%s\nAjustar Posición\n{FF0000}Tirar Accesorio", (PlayerPrendas[playerid][item][p_equipada]) ? ("Quitar") : ("Poner"));
		ShowPlayerDialog(playerid, DPRENDAS2, DIALOG_STYLE_LIST, GetNombreModeloPrenda(PlayerPrendas[playerid][item][prenda_model]), menu, "Seleccionar", "Atrás");
		return 1;
	}

	// DIALOGO DE OPCIONES DE PRENDA (DPRENDAS2)
	if(dialogid == DPRENDAS2)
	{
		if(!response) return cmd_prendas(playerid, g_EmptyParams); // Volver a la lista

		new item = gEditandoPrendaID[playerid];
		switch(listitem)
		{
			case 0: // Poner / Quitar
			{
				if(PlayerPrendas[playerid][item][p_equipada])
				{
					PlayerPrendas[playerid][item][p_equipada] = false;
					DesaplicarPrendaAtada(playerid);
					new query[128];
					mysql_format(dbHandle, query, sizeof(query), "UPDATE prendas SET equipado = 0 WHERE id = %d", PlayerPrendas[playerid][item][prenda_db_id]);
					mysql_tquery(dbHandle, query);
					SendClientMessage(playerid, COLOR_VERDE, "Te has quitado el accesorio.");
				}
				else
				{
					// Contamos cuantos tiene puestos
					new puestos = 0;
					for(new i=0; i<MAX_PRENDAS_PLAYER; i++) if(PlayerPrendas[playerid][i][p_equipada]) puestos++;
					if(puestos >= MAX_ACCESORIOS_PUESTOS) return SendClientMessage(playerid, COLOR_ROJO, "No puedes usar más de 10 accesorios a la vez.");

					PlayerPrendas[playerid][item][p_equipada] = true;
					AplicarPrendaAtada(playerid, item);
					new query[128];
					mysql_format(dbHandle, query, sizeof(query), "UPDATE prendas SET equipado = 1 WHERE id = %d", PlayerPrendas[playerid][item][prenda_db_id]);
					mysql_tquery(dbHandle, query);
					SendClientMessage(playerid, COLOR_VERDE, "Te has puesto el accesorio.");
				}
				cmd_prendas(playerid, g_EmptyParams); // Refrescar lista
			}
			case 1: // Ajustar
			{
				if(!PlayerPrendas[playerid][item][p_equipada]) return SendClientMessage(playerid, COLOR_ROJO, "Primero debes ponerte el accesorio.");

				// Resetear todos los slots y re-aplicar para asegurar slot conocido
				for(new s=0; s<MAX_ACCESORIOS_PUESTOS; s++) RemovePlayerAttachedObject(playerid, s);

				new target_slot = -1;
				// Primero aplicamos todos los DEMÁS equipados
				for(new i=0; i<PlayerPrendasCargadas[playerid]; i++)
				{
					if(PlayerPrendas[playerid][i][p_equipada] && i != item) AplicarPrendaAtada(playerid, i);
				}

				// Ahora aplicamos el que vamos a editar al primer slot libre (probablemente el 0 o 1)
				for(new s=0; s<MAX_ACCESORIOS_PUESTOS; s++)
				{
					if(!IsPlayerAttachedObjectSlotUsed(playerid, s)) { target_slot = s; break; }
				}

				if(target_slot != -1)
				{
					SetPlayerAttachedObject(playerid, target_slot,
						PlayerPrendas[playerid][item][prenda_model],
						PlayerPrendas[playerid][item][prenda_bone],
						PlayerPrendas[playerid][item][p_pos_x], PlayerPrendas[playerid][item][p_pos_y], PlayerPrendas[playerid][item][p_pos_z],
						PlayerPrendas[playerid][item][p_rot_x], PlayerPrendas[playerid][item][p_rot_y], PlayerPrendas[playerid][item][p_rot_z],
						PlayerPrendas[playerid][item][p_scale_x], PlayerPrendas[playerid][item][p_scale_y], PlayerPrendas[playerid][item][p_scale_z]
					);
					EditAttachedObject(playerid, target_slot);
					SendClientMessage(playerid, COLOR_VERDE, "Usa el ratón para ajustar. SPACE para cambiar cámara, ESC para cancelar, CLICK para guardar.");
				}
			}
			case 2: // Tirar
			{
				new query[128];
				mysql_format(dbHandle, query, sizeof(query), "DELETE FROM prendas WHERE id = %d", PlayerPrendas[playerid][item][prenda_db_id]);
				mysql_tquery(dbHandle, query);

				if(PlayerPrendas[playerid][item][p_equipada]) DesaplicarPrendaAtada(playerid);

				// Remover de la lista local (shift)
				for(new i = item; i < PlayerPrendasCargadas[playerid] - 1; i++)
				{
					PlayerPrendas[playerid][i] = PlayerPrendas[playerid][i+1];
				}
				PlayerPrendasCargadas[playerid]--;

				SendClientMessage(playerid, COLOR_ROJO, "Has tirado el accesorio.");
				cmd_prendas(playerid, g_EmptyParams); // Refrescar lista
			}
		}
		return 1;
	}


	// DIALOGO MOD MENU (ID 6600)
	if(dialogid == 6600 && response)
	{
		if(listitem == 0) // Lobby de dinero
		{
			if(!gAdminLobby[playerid])
			{
				gAdminLobby[playerid] = true;
				gAdminLobbyTimer[playerid] = SetTimerEx("DropLobbyMoney", 1000, true, "i", playerid);
				SendClientMessage(playerid, COLOR_VERDE, "MOD_MENU: Lobby de dinero {33FF33}ACTIVADO{FFFFFF}.");
			}
			else
			{
				gAdminLobby[playerid] = false;
				if(gAdminLobbyTimer[playerid] != 0) KillTimer(gAdminLobbyTimer[playerid]);
				gAdminLobbyTimer[playerid] = 0;
				SendClientMessage(playerid, COLOR_ROJO, "MOD_MENU: Lobby de dinero {FF0000}DESACTIVADO{FFFFFF}.");

				// Limpieza parcial (opcional) o completa:
				for(new i = 0; i < MAX_LOBBY_PICKUPS; i++)
				{
					if(gLobbyPickup[i] != -1) {
						DestroyDynamicPickup(gLobbyPickup[i]);
						gLobbyPickup[i] = -1;
					}
					if(gLobbyLabel[i] != -1) {
						DestroyDynamic3DTextLabel(Text3D:gLobbyLabel[i]);
						gLobbyLabel[i] = -1;
					}
				}
			}
		}
		return 1;
	}

	// DIALOGO DE ARRIENDO DE BICIS
	if(dialogid == 3500)
	{
		if(response) // Acepto
		{
			// Destruir bici anterior si existe
			if(BiciVehiculoID[playerid] != INVALID_VEHICLE_ID)
			{
				DestroyVehicle(BiciVehiculoID[playerid]);
			}
			// Crear bici cerca del jugador
			new Float:px, Float:py, Float:pz, Float:pa;
			GetPlayerPos(playerid, px, py, pz);
			GetPlayerFacingAngle(playerid, pa);
			BiciVehiculoID[playerid] = CreateVehicle(509, px + 2.0, py, pz, pa, -1, -1, -1);
			PutPlayerInVehicle(playerid, BiciVehiculoID[playerid], 0);
			SendClientMessage(playerid, COLOR_VERDE, "{33FF33}¡Bicicleta lista! {FFFFFF}Disfruta tu paseo por la ciudad.");
		}
		return 1;
	}

	// DIALOGO DE VEHICULOS ADMIN (selección principal)
	if(dialogid == 6500 && response)
	{
		if(listitem == 0) // Supercoches
		{
			ShowPlayerDialog(playerid, 6501, DIALOG_STYLE_LIST, "{FF0000}Supercoches",
				"Infernus\nTurismo\nBullet\nCheetah\nBanshee\nSuper GT\nComet\nPhoenix\nZR-350\nEuros",
				"Crear", "Volver");
		}
		else if(listitem == 1) // Helicopteros
		{
			ShowPlayerDialog(playerid, 6502, DIALOG_STYLE_LIST, "{FF0000}Helicópteros",
				"Maverick\nPolice Maverick\nSparrow\nSea Sparrow\nRaindance\nNews Chopper\nCargobob\nLeviathan\nHunter",
				"Crear", "Volver");
		}
		return 1;
	}

	// DIALOGO DE SUPERCOCHES
	if(dialogid == 6501)
	{
		if(!response) // Volver
		{
			ShowPlayerDialog(playerid, 6500, DIALOG_STYLE_LIST, "{FF0000}Vehículos Admin",
				"Supercoches\nHelicópteros", "Seleccionar", "Cerrar");
			return 1;
		}
		static const supercoches[] = {411, 451, 541, 415, 429, 506, 480, 603, 477, 587};
		if(listitem >= 0 && listitem < sizeof(supercoches))
		{
			new Float:px, Float:py, Float:pz, Float:pa;
			GetPlayerPos(playerid, px, py, pz);
			GetPlayerFacingAngle(playerid, pa);
			new veh = CreateVehicle(supercoches[listitem], px + 3.0, py, pz, pa, -1, -1, -1);
			PutPlayerInVehicle(playerid, veh, 0);
			SendClientMessage(playerid, COLOR_VERDE, "Vehículo creado.");
		}
		return 1;
	}

	// DIALOGO DE HELICOPTEROS
	if(dialogid == 6502)
	{
		if(!response) // Volver
		{
			ShowPlayerDialog(playerid, 6500, DIALOG_STYLE_LIST, "{FF0000}Vehículos Admin",
				"Supercoches\nHelicópteros", "Seleccionar", "Cerrar");
			return 1;
		}
		static const helicopteros[] = {487, 497, 469, 447, 563, 488, 548, 417, 425};
		if(listitem >= 0 && listitem < sizeof(helicopteros))
		{
			new Float:px, Float:py, Float:pz, Float:pa;
			GetPlayerPos(playerid, px, py, pz);
			GetPlayerFacingAngle(playerid, pa);
			new veh = CreateVehicle(helicopteros[listitem], px + 5.0, py, pz + 2.0, pa, -1, -1, -1);
			PutPlayerInVehicle(playerid, veh, 0);
			SendClientMessage(playerid, COLOR_VERDE, "Helicóptero creado.");
		}
		return 1;
	}

	// DIALOGO DE ARMAS CREADOR
	if(dialogid == 6000 && response)
	{
		static const armaIDs[] = {
			0, 5, 6, 4, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 41, 42, 43
		};
		if(listitem >= 0 && listitem < sizeof(armaIDs))
		{
			GivePlayerWeapon(playerid, armaIDs[listitem], 9999999);
			RegistrarArmaJugador(playerid, armaIDs[listitem]); // Registrar para armas visibles
			AgregarArmaSerializada(playerid, armaIDs[listitem]);
			GuardarArmasSerializadas(playerid);
			SendClientMessage(playerid, COLOR_VERDE, "Arma entregada con 9999 balas.");
		}
		return 1;
	}
	// DIALOGO DE JUGUETES SEXSHOP
	if(dialogid == 7000 && response)
	{
		if(listitem == 0)
		{
			if(GetPlayerMoney(playerid) < 3000)
			{
				SendClientMessage(playerid, COLOR_BLANCO, "No tienes suficiente dinero para comprar el Vibrador.");
				return 1;
			}
			GivePlayerWeapon(playerid, 12, 1); // Vibrador ID 12
			RegistrarArmaJugador(playerid, 12);
			AgregarArmaSerializada(playerid, 12);
			GuardarArmasSerializadas(playerid);
			GivePlayerMoney(playerid, -3000);
			SendClientMessage(playerid, COLOR_VERDE, "Compraste un Vibrador por $3000.");
		}
		else if(listitem == 1)
		{
			if(GetPlayerMoney(playerid) < 5200)
			{
				SendClientMessage(playerid, COLOR_BLANCO, "No tienes suficiente dinero para comprar el Consolador.");
				return 1;
			}
			GivePlayerWeapon(playerid, 10, 1); // Consolador ID 10
			RegistrarArmaJugador(playerid, 10);
			AgregarArmaSerializada(playerid, 10);
			GuardarArmasSerializadas(playerid);
			GivePlayerMoney(playerid, -5200);
			SendClientMessage(playerid, COLOR_VERDE, "Compraste un Consolador por $5200.");
		}
		return 1;
	}
	// DIALOGO DE CATÁLOGO 24/7 (ID 8000)
	if(dialogid == 8000)
	{
		if(!response) return 1;

		if(listitem == 0) // Sprunk
		{
			if(GetPlayerMoney(playerid) < 850) return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente dinero.");
			GivePlayerMoney(playerid, -850);
			SetPlayerHealth(playerid, 100.0);
			ApplyAnimation(playerid, "VENDING", "VEND_Drink_P_Cam", 4.0, 0, 0, 0, 0, 0); // Animación beber
			SendClientMessage(playerid, COLOR_VERDE, "Has comprado una Sprunk resfrescante.");
		}
		else if(listitem == 1) // Teléfono
		{
			if(GetPlayerMoney(playerid) < 1500) return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente dinero ($1500).");
			if(PlayerDatos[playerid][tiene_telefono]) return SendClientMessage(playerid, COLOR_ROJO, "Ya tienes un teléfono. Solo puedes tener uno.");

			GivePlayerMoney(playerid, -1500);
			PlayerDatos[playerid][tiene_telefono] = true;

			// Generar número único (rango 1001 - 999999)
			PlayerDatos[playerid][numero_telefono] = 1001 + random(899000) + random(9000);

			// Guardar en DB inmediatamente
			new query[128];
			mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET telefono = 1, numero = %d WHERE id = %d", PlayerDatos[playerid][numero_telefono], PlayerDatos[playerid][id]);
			mysql_tquery(dbHandle, query);

			new msg[128];
			format(msg, sizeof(msg), "Has comprado un teléfono móvil. Tu número es: {FFFF00}%d", PlayerDatos[playerid][numero_telefono]);
			SendClientMessage(playerid, COLOR_VERDE, msg);
			SendClientMessage(playerid, COLOR_BLANCO, "Usa {33FF33}/llamar [numero]{FFFFFF} o revisa tu {33FF33}/inventario{FFFFFF}.");
		}
		else if(listitem == 2) // Guía Telefónica
		{
			if(GetPlayerMoney(playerid) < 750) return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente dinero ($750).");
			if(PlayerDatos[playerid][tiene_guia]) return SendClientMessage(playerid, COLOR_ROJO, "Ya tienes una Guía Telefónica.");

			GivePlayerMoney(playerid, -750);
			PlayerDatos[playerid][tiene_guia] = true;

			// Guardar en DB inmediatamente
			new query[128];
			mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET guia_telefonica = 1 WHERE id = %d", PlayerDatos[playerid][id]);
			mysql_tquery(dbHandle, query);

			SendClientMessage(playerid, COLOR_VERDE, "Has comprado una Guía Telefónica.");
			SendClientMessage(playerid, COLOR_BLANCO, "Usa {33FF33}/numero [id/nombre]{FFFFFF} o revisa tu {33FF33}/inventario{FFFFFF}.");
		}
		else if(listitem == 3) // Accesorios VIP
		{
			ShowPlayerDialog(playerid, 8001, DIALOG_STYLE_LIST, "{FFD700}Catálogo de Accesorios VIP",
				"Gorra (San Fierro)\t{FFFF00}5 Coins\nLentes (Aviador)\t{FFFF00}5 Coins\nBandana (Roja)\t{FFFF00}10 Coins\nMáscara (Calaca)\t{FFFF00}15 Coins",
				"Comprar", "Atrás");
		}
		return 1;
	}

	// DIALOGO DE ACCESORIOS VIP (ID 8001)
	if(dialogid == 8001)
	{
		if(!response) // Botón "Atrás"
		{
			ShowPlayerDialog(playerid, 8000, DIALOG_STYLE_LIST, "Catálogo 24/7", "Sprunk\t$850\nTeléfono\t$1500\nGuía Telefónica\t$750\n{FFD700}Accesorios VIP", "Comprar", "Salir");
			return 1;
		}

		new precio, modelo;
		new nombre_item[32];
		switch(listitem)
		{
			case 0: { precio = 5; modelo = 18911; format(nombre_item, 32, "Gorra SF"); }
			case 1: { precio = 5; modelo = 19010; format(nombre_item, 32, "Lentes Aviador"); }
			case 2: { precio = 10; modelo = 18912; format(nombre_item, 32, "Bandana Roja"); }
			case 3: { precio = 15; modelo = 19036; format(nombre_item, 32, "Máscara Calaca"); }
		}

		if(PlayerDatos[playerid][coins] < precio) return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficientes Coins.");

		PlayerDatos[playerid][coins] -= precio;

		// Guardar prenda en DB
		new query[256];
		mysql_format(dbHandle, query, sizeof(query), "INSERT INTO prendas (user_id, modelo) VALUES (%d, %d)", PlayerDatos[playerid][id], modelo);
		mysql_tquery(dbHandle, query);

		// Recargar prendas en memoria para que aparezcan en /prendas inmediatamente
		SetTimerEx("CargarPrendasJugador", 500, false, "i", playerid);

		new msg[128];
		format(msg, sizeof(msg), "Has comprado: {FFFF00}%s{FFFFFF} por %d Coins. Usa {33FF33}/prendas{FFFFFF} para equiparla.", nombre_item, precio);
		SendClientMessage(playerid, COLOR_VERDE, msg);
		return 1;
	}

	// DIALOGO DE UNIFORMES DE POLICÝA (Simplificado - Universal)
	if(dialogid == 7500 && response)
	{
		// Guardar skin civil antes de cambiar
		PlayerDatos[playerid][skin_civil] = GetPlayerSkin(playerid);

		new skinid;
		new player_sexo = PlayerDatos[playerid][sexo];
		new bool:esSWAT = (PlayerDatos[playerid][es_swat] || PlayerDatos[playerid][rango_policia] == 9);

		if(player_sexo == 1) // Femenino
		{
			// Orden: Oficial Femenina, Motociclista, [SWAT si aplica]
			switch(listitem)
			{
				case 0: skinid = 211; // Oficial Femenina
				case 1: skinid = 307; // Motociclista
				case 2: // SWAT (solo si es SWAT)
				{
					if(!esSWAT)
					{
						SendClientMessage(playerid, COLOR_ROJO, "Solo los miembros de la división SWAT pueden usar este uniforme.");
						return 1;
					}
					skinid = 306;
				}
				default: skinid = 211;
			}
		}
		else // Masculino
		{
			// Orden según diálogo: 0-11 normales, 12-15 SWAT (si aplica)
			switch(listitem)
			{
				case 0: skinid = 71;   // Cadete
				case 1: skinid = 280;  // Oficial Básico
				case 2: skinid = 266;  // Patrullero
				case 3: skinid = 284;  // Motorizado
				case 4: skinid = 267;  // Oficial
				case 5: skinid = 281;  // Veterano
				case 6: skinid = 282;  // Cabo
				case 7: skinid = 310;  // Superior
				case 9: skinid = 283;  // Comisario
				case 11: skinid = 305; // Ejecutivo
				// Skins SWAT (solo disponibles para miembros SWAT)
				case 12: // Oficial SWAT
				{
					if(!esSWAT)
					{
						SendClientMessage(playerid, COLOR_ROJO, "Solo los miembros de la división SWAT pueden usar este uniforme.");
						return 1;
					}
					skinid = 300;
				}
				case 13: // SWAT Armado
				{
					if(!esSWAT)
					{
						SendClientMessage(playerid, COLOR_ROJO, "Solo los miembros de la división SWAT pueden usar este uniforme.");
						return 1;
					}
					skinid = 284;
				}
				case 14: // SWAT Líder
				{
					if(!esSWAT)
					{
						SendClientMessage(playerid, COLOR_ROJO, "Solo los miembros de la división SWAT pueden usar este uniforme.");
						return 1;
					}
					skinid = 311;
				}
				case 15: // Jefe SWAT
				{
					if(!esSWAT)
					{
						SendClientMessage(playerid, COLOR_ROJO, "Solo los miembros de la división SWAT pueden usar este uniforme.");
						return 1;
					}
					skinid = 285;
				}
				default: skinid = 280;
			}
		}

		SetPlayerSkin(playerid, skinid);
		PlayerDatos[playerid][skin] = skinid; // Guardar uniform como skin actual persistente
		if(skinid == 211)
		{
			SetPlayerAttachedObject(playerid, 3, 19142, 1, 0.109797, 0.053399, -0.002000, 0.000000, -2.299998, 0.299997, 1.046000, 0.986998, 0.893000);
			SetPlayerAttachedObject(playerid, 4, 18636, 2, 0.136399, 0.028400, 0.001000, 90.000000, 90.000000, 0.000000, 1.154000, 1.100000, 1.161000);
		}
		PlayerDatos[playerid][uniforme_policia] = true;
		SetPlayerColor(playerid, COLOR_BLUE_POLICIA); // Color azul policía

		// Mensaje por Radio (10-08)
		new msg_radio[128], nombre_radio[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre_radio, sizeof(nombre_radio));
		format(msg_radio, sizeof(msg_radio), "(Radio) {3399FF}%s entra en 10-08 desde la comisaria mas cercana.", nombre_radio);
		BroadcastRadioPolicial(msg_radio);

		SendClientMessage(playerid, COLOR_VERDE, "Te has puesto el uniforme de policía. Tu nombre ahora se ve {3399FF}azul{33FF33}.");
		SendClientMessage(playerid, COLOR_BLANCO, "Usa {33FF33}/uniforme policia{FFFFFF} de nuevo en el vestuario para quitártelo.");
		return 1;
	}
	// Menú de ayuda (IDs únicos para evitar colisión con registro)
	if(dialogid == 5000 && response)
	{
		if(listitem == 0) // Novedades
		{
			ShowPlayerDialog(playerid, 5007, DIALOG_STYLE_MSGBOX, "{FFFF00}Novedades del Servidor",
				"{33FF33}[+] Sistema de armas visibles\n"\
				"{AAAAAA}    Las armas se ven en tu espalda\n"\
				"{33FF33}[+] Guardado de armas\n"\
				"{AAAAAA}    Tus armas se guardan al salir\n"\
				"{33FF33}[+] Sistema de ventas\n"\
				"{AAAAAA}    /vender armas/crack/meds\n"\
				"{33FF33}[+] Consumibles\n"\
				"{AAAAAA}    /consumir crack o medicamentos\n"\
				"{33FF33}[+] Chat por proximidad\n"\
				"{AAAAAA}    Chat IC, /b, /gritar, /susurrar\n"\
				"{33FF33}[+] Sistema de robos\n"\
				"{AAAAAA}    Apunta con un arma al vendedor para robar",
				"Cerrar", "");
			return 1;
		}
		if(listitem == 1) // Comandos Generales
		{
			ShowPlayerDialog(playerid, 5001, DIALOG_STYLE_MSGBOX, "Comandos Generales",
				"/ayuda - Mostrar este menú\n"\
				"/est - Ver tus estadísticas\n"\
				"/morir - Suicidarte (si estás atascado)",
				"Cerrar", "");
			return 1;
		}
		if(listitem == 2) // Comandos de Chat
		{
			ShowPlayerDialog(playerid, 5002, DIALOG_STYLE_MSGBOX, "Comandos de Chat",
				"/b [mensaje] - Chat OOC local (fuera de rol)\n"\
				"/n [mensaje] - Canal Cielo (global OOC)\n"\
				"/gritar [mensaje] - Gritar (mayor alcance)\n"\
				"/susurrar [mensaje] - Susurrar (corto alcance)\n"\
				"Chat normal - Hablar IC (en rol)",
				"Cerrar", "");
			return 1;
		}
		if(listitem == 3) // Ventas y Comercio
		{
			ShowPlayerDialog(playerid, 5003, DIALOG_STYLE_MSGBOX, "Ventas y Comercio",
				"/vender - Ver items disponibles para vender\n"\
				"/vender [arma] [id] [precio] - Vender arma\n"\
				"/vender crack [id] [cantidad] [precio]\n"\
				"/vender medicamentos [id] [cantidad] [precio]\n"\
				"/aceptar [arma/crack/medicamentos] - Aceptar oferta\n"\
				"/rechazar - Rechazar oferta pendiente\n"\
				"{AAAAAA}Las ofertas expiran en 30 segundos.",
				"Cerrar", "");
			return 1;
		}
		if(listitem == 4) // Consumo
		{
			ShowPlayerDialog(playerid, 5005, DIALOG_STYLE_MSGBOX, "Consumo de Items",
				"/consumir crack [cantidad] - +10 chaleco por gramo\n"\
				"/consumir medicamentos [cantidad] - +10 HP por unidad\n"\
				"/micrack - Ver tu cantidad de crack",
				"Cerrar", "");
			return 1;
		}
		if(listitem == 5) // Comandos de Vehículo
		{
			ShowPlayerDialog(playerid, 5004, DIALOG_STYLE_MSGBOX, "Comandos de Vehículo",
				"/arrancar - Encender vehículo\n"\
				"/detener - Apagar vehículo",
				"Cerrar", "");
			return 1;
		}
		if(listitem == 6) // Estadísticas
		{
			ShowPlayerDialog(playerid, 5006, DIALOG_STYLE_MSGBOX, "Estadísticas",
				"/est - Ver tus estadísticas completas\n"\
				"{AAAAAA}Muestra: dinero, nivel, crack,\n"\
				"medicamentos y armas equipadas.",
				"Cerrar", "");
			return 1;
		}
	}

	// Registro: contraseña
	if(dialogid == 1002 && response)
	{
		// Validar longitud mínima
		if(strlen(inputtext) < 8)
		{
			SendClientMessage(playerid, COLOR_ROJO, "Error: La contraseña debe tener al menos 8 carácteres.");
			ShowPlayerDialog(playerid, 1002, DIALOG_STYLE_PASSWORD, "Registrar cuenta", "Crea una contraseña (mínimo 8 carácteres):", "Aceptar", "");
			return 1;
		}

		// Guardar contraseña temporalmente
		format(PlayerDatos[playerid][contrasena], 64, "%s", inputtext);
		PlayerDatos[playerid][paso_registro] = 1;
		LimpiarChat(playerid);

		// Transición DIRECTA al diálogo de sexo + interpolación de cámara
		MostrarDialogoSexo(playerid);
		return 1;
	}
	// Registro: sexo (MSGBOX: response=1 -> Masculino, response=0 -> Femenino)
	if(dialogid == 1003)
	{
		printf("DEBUG: OnDialogResponse sexo, playerid=%d, response=%d", playerid, response);
		// response: 1 = Masculino (botón izquierdo), 0 = Femenino (botón derecho)
		new sexo_sel = (response == 1) ? 0 : 1; // Convertir a formato interno: 0=Masculino, 1=Femenino
		PlayerDatos[playerid][sexo] = sexo_sel;
		PlayerDatos[playerid][paso_registro] = 2;
		// Asignar skin según sexo seleccionado y mostrar cambio inmediato en el ACTOR de previsualización
		new skin_prev = (sexo_sel == 0) ? 137 : 192;
		PlayerDatos[playerid][skin] = skin_prev; // Guardar en memoria
		PlayerDatos[playerid][skin_civil] = skin_prev; // Guardar como skin civil base
		if(pLoginActorID[playerid] != 0 && IsValidDynamicActor(pLoginActorID[playerid]))
		{
			DestroyDynamicActor(pLoginActorID[playerid]);
		}
		// Crear actor en la posición correcta (Frente a la cámara)
		pLoginActorID[playerid] = CreateDynamicActor(skin_prev, -710.9630, 490.8041, 1373.3322, 38.4463, 1, 100.0, GetPlayerVirtualWorld(playerid));

		// Mantener cámara en el primer plano del actor
		SetPlayerCameraPos(playerid, -713.0798, 492.9799, 1374.4614);
		SetPlayerCameraLookAt(playerid, -712.3621, 492.2846, 1374.1545);

		// Asegurar que sigue congelado (Mantenemos la cámara de primer plano)
		TogglePlayerControllable(playerid, 0);
		SetTimerEx("MostrarDialogoCorreo", 500, 0, "i", playerid);
		return 1;
	}
	// Registro: correo
	if(dialogid == 1004 && response)
	{
		// Guardar correo
		format(PlayerDatos[playerid][correo], 64, "%s", inputtext);
		PlayerDatos[playerid][paso_registro] = 3;
		// Validar que el nombre de usuario no exista en la base de datos antes de guardar
		new nombre_reg[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre_reg, sizeof(nombre_reg));
		new query[128];
		format(query, sizeof(query), "SELECT nombre_usuario FROM usuarios WHERE nombre_usuario = '%s' LIMIT 1", nombre_reg);

		printf("[DEBUG] Registro Email - dbHandle value: %d", _:dbHandle);

		// Auto-reconnect si el handle es inválido
		if(dbHandle == MySQL:0 || mysql_errno(dbHandle) != 0)
		{
			printf("[DEBUG] dbHandle inválido o conexión perdida. Intentando reconectar...");
			dbHandle = mysql_connect("127.0.0.1", "root", "", "sampdb1v");
			if(dbHandle == MySQL:0 || mysql_errno(dbHandle) != 0)
			{
				SendClientMessage(playerid, COLOR_ROJO, "Error crítico: No se puede conectar a la base de datos. Intenta más tarde.");
				return 1;
			}
			printf("[DEBUG] Reconexión exitosa. Nuevo dbHandle: %d", _:dbHandle);
		}

		mysql_tquery(dbHandle, query, "OnCheckNombreUsuarioRegistro", "i", playerid);
		return 1;
	}
	// Login: contraseña
	if(dialogid == 2000 && response)
	{
		// Auto-reconnect Login
		if(dbHandle == MySQL:0 || mysql_errno(dbHandle) != 0)
		{
			printf("[DEBUG LOGIN] Handle inválido. Reconectando...");
			dbHandle = mysql_connect("127.0.0.1", "root", "", "sampdb1v");
			if(dbHandle == MySQL:0 || mysql_errno(dbHandle) != 0)
			{
				SendClientMessage(playerid, COLOR_ROJO, "Error crítico: No se puede conectar a la base de datos.");
				return 1;
			}
		}

		new nombre[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre, sizeof(nombre));

		new query[256];
		// Query solo por nombre, la contraseña se verifica en el callback
		mysql_format(dbHandle, query, sizeof(query), "SELECT * FROM usuarios WHERE nombre_usuario = '%e' LIMIT 1", nombre);

		// Pasar contraseña ingresada como parámetro ("is" -> int, string)
		mysql_tquery(dbHandle, query, "OnLoginResponse", "is", playerid, inputtext);
		return 1;
	}
	return 0;
}
// Callback para validar nombre único y guardar usuario tras correo
forward OnCheckNombreUsuarioRegistro(playerid);
public OnCheckNombreUsuarioRegistro(playerid)
{
	printf("[DEBUG] OnCheckNombreUsuarioRegistro llamado para playerid %d", playerid);
	new rows;
	cache_get_row_count(rows);
	printf("[DEBUG] OnCheckNombreUsuarioRegistro rows: %d", rows);

	if(rows > 0)
	{
		new nombre_check[MAX_PLAYER_NAME];
		cache_get_value_name(0, "nombre_usuario", nombre_check);
		printf("[DEBUG] Nombre encontrado en cache: '%s'", nombre_check);

		if(!isnull(nombre_check))
		{
			new msg[128];
			format(msg, sizeof(msg), "{FF0000}El nombre de usuario ya está registrado: %s", nombre_check);
			ShowPlayerDialog(playerid, 9002, DIALOG_STYLE_MSGBOX, "Nombre en uso", msg, "Cerrar", "");
			return 1;
		}
		else
		{
			printf("[DEBUG] FALSO POSITIVO FINAL: Rows > 0 pero nombre vacío. Forzando registro.");
		}
	}
	new nombre_reg[MAX_PLAYER_NAME], ip[32], correo_sql[64], contrasena_sql[64];
	GetPlayerName(playerid, nombre_reg, sizeof(nombre_reg));
	GetPlayerIp(playerid, ip, sizeof(ip));
	format(correo_sql, sizeof(correo_sql), "%s", PlayerDatos[playerid][correo]);
	// Usar la contraseña guardada anteriormente
	format(contrasena_sql, sizeof(contrasena_sql), "%s", PlayerDatos[playerid][contrasena]);
	// Validación extra: sexo debe ser 0 o 1
	if(PlayerDatos[playerid][sexo] != 0 && PlayerDatos[playerid][sexo] != 1)
	{
		SendClientMessage(playerid, COLOR_ROJO, "[DEBUG] Error: Valor de sexo inválido en registro. Reiniciando registro.");
		SetTimerEx("MostrarDialogoSexo", 500, 0, "i", playerid);
		return 1;
	}
	new skin_sql = (PlayerDatos[playerid][sexo] == 0) ? 137 : 192;
	// Usar coordenadas del spawn default, NO la posicion actual (Liberty City durante registro)
	new Float:px = 1129.0317, Float:py = -1466.7166, Float:pz = 15.7466, Float:fa = 0.7837;
	new interior_sql = 0;
	new vw_sql = 0;
	new query[512];
	format(query, sizeof(query),
		"INSERT INTO usuarios (nombre_usuario, correo, contrasena, sexo, dinero, coins, vida, chaleco, pos_x, pos_y, pos_z, angulo, interior, virtual_world, registro_completo, fecha_registro, nivel, skin, skin_civil, ip_registro) VALUES ('%s','%s','%s',%d,13500,0,100,0,%.2f,%.2f,%.2f,%.2f,%d,%d,1,NOW(),1,%d,%d,'%s')",
		nombre_reg, correo_sql, contrasena_sql, PlayerDatos[playerid][sexo], px, py, pz, fa, interior_sql, vw_sql, skin_sql, skin_sql, ip);

	printf("[DEBUG] QUERY REGISTRO: %s", query);

	// Validar handle antes de INSERT crítico
	if(dbHandle == MySQL:0 || mysql_errno(dbHandle) != 0)
	{
		printf("[DEBUG CRITICO] Handle perdido antes de INSERT. Reconectando...");
		dbHandle = mysql_connect("127.0.0.1", "root", "", "sampdb1v");
		if(dbHandle == MySQL:0 || mysql_errno(dbHandle) != 0)
		{
			SendClientMessage(playerid, COLOR_ROJO, "Error fatal: No hay conexión a BD. No se pudo guardar tu cuenta.");
			return 1;
		}
		printf("[DEBUG] Reconexión de emergencia exitosa. dbHandle: %d", _:dbHandle);
	}

	// Usar query asincrona para obtener el ID correctamente
	mysql_query(dbHandle, query); // Usar query sincrona para asegurar que se guarde
	PlayerDatos[playerid][id] = cache_insert_id(); // Obtener el ID asignado
	printf("[DEBUG] INSERT sincrono ejecutado para registro. Nuevo ID: %d", PlayerDatos[playerid][id]);

	// SPAWN INMEDIATO - No esperar callback asincrono
	printf("[DEBUG] Ejecutando spawn inmediato en OnCheckNombreUsuarioRegistro");

	// Asignar skin segun sexo
	new spawn_skin = (PlayerDatos[playerid][sexo] == 0) ? 137 : 192;
	PlayerDatos[playerid][skin] = spawn_skin; // Guardar en memoria
	PlayerDatos[playerid][skin_civil] = spawn_skin; // Guardar como skin civil base
	SetPlayerSkin(playerid, spawn_skin);

	// Detener musica de registro
	StopAudioStreamForPlayer(playerid);

	// Marcar para mostrar bienvenida
	PlayerDatos[playerid][mostrar_bienvenida] = true;
	MostroBienvenida[playerid] = false;
	PlayerDatos[playerid][registrado] = true;
	PlayerDatos[playerid][logeado] = true;
	SetPlayerScore(playerid, 1);
	GivePlayerMoney(playerid, 13500);

	// Configurar spawn
	SetSpawnInfo(playerid, 0, spawn_skin, 1129.0317, -1466.7166, 15.7466, 0.7837, 0, 0, 0, 0, 0, 0);

	// Salir de spectating y spawner
	TogglePlayerSpectating(playerid, 1);
	TogglePlayerSpectating(playerid, 0);
	SpawnPlayer(playerid);

	// Posicionar directamente como fallback
	TogglePlayerControllable(playerid, 1);
	SetPlayerPos(playerid, 1129.0317, -1466.7166, 15.7466);
	SetPlayerFacingAngle(playerid, 0.7837);
	SetPlayerInterior(playerid, 0);
	SetPlayerVirtualWorld(playerid, 0);
	SetCameraBehindPlayer(playerid);

	SendClientMessage(playerid, COLOR_BLANCO, "Cuenta creada exitosamente. Usa {33FF33}/ayuda{FFFFFF} o {33FF33}/n{FFFFFF} para el canal global.");
	TextDrawHideForPlayer(playerid, gCineBarTop);
	TextDrawHideForPlayer(playerid, gCineBarBottom);

	// Mostrar bienvenida personalizada
	SetTimerEx("MostrarBienvenidaPersonalizada", 1000, false, "i", playerid);

	printf("[DEBUG] Spawn completado para playerid %d", playerid);
	return 1;
}

// Callback para procesar el resultado del INSERT de registro
forward OnRegistroCompletado(playerid);
public OnRegistroCompletado(playerid)
{
	if(mysql_errno(dbHandle) != 0)
	{
		new err[256];
		mysql_error(err);
		printf("[MySQL ERROR CRITICO] Fallo en INSERT: %s (ID: %d)", err, mysql_errno(dbHandle));
		SendClientMessage(playerid, COLOR_ROJO, "Error al guardar tu cuenta. Avísale a un admin.");
	}
	else
	{
		printf("[DEBUG] INSERT ejecutado correctamente (Asincrono).");
		PlayerDatos[playerid][id] = cache_insert_id(); // CORRECTO para mysql_tquery
		printf("[DEBUG CRITICAL] ID obtenido de cache_insert_id: %d", PlayerDatos[playerid][id]);
		OnUsuarioRegistrado(playerid); // Llamar manualmente para completar lógica post-registro
	}

	// Asignar skin según sexo
	if(PlayerDatos[playerid][sexo] == 0) PlayerDatos[playerid][skin] = 137;
	else PlayerDatos[playerid][skin] = 192;
	PlayerDatos[playerid][skin_civil] = PlayerDatos[playerid][skin];
	SetPlayerSkin(playerid, PlayerDatos[playerid][skin]);
	// Detener música de registro
	StopAudioStreamForPlayer(playerid);
	// Marcar para mostrar bienvenida tras respawn
	PlayerDatos[playerid][mostrar_bienvenida] = true;
	MostroBienvenida[playerid] = false;
	SetPlayerScore(playerid, 1);
	SendClientMessage(playerid, COLOR_BLANCO, "Cuenta creada exitosamente. Usa {33FF33}/ayuda{FFFFFF} o {33FF33}/n{FFFFFF} para el canal global.");
	// Forzar spawn después del registro
	SetTimerEx("ForzarSpawnRegistro", 100, false, "i", playerid);
	printf("[DEBUG] OnCheckNombreUsuarioRegistro finalizado. Timer Spawn activado para playerid %d", playerid);
	return 1;
	}

forward OnUsuarioRegistrado(playerid);
public OnUsuarioRegistrado(playerid)
{
	if(mysql_errno(dbHandle) != 0)
	{
		new err[256];
		mysql_error(err); // Obtener mensaje de error detallado (para versiones compatibles)
		printf("[MySQL ERROR] Fallo al registrar usuario %d: %s", playerid, err);
		// Alternativa si mysql_error no funciona directo:
		printf("[MySQL ERROR CODE] Error ID: %d", mysql_errno(dbHandle));
	}
	else
	{
		printf("[DEBUG] Usuario %d registrado exitosamente en la base de datos.", playerid);
		// Dar dinero inicial ahora que está confirmado
		GivePlayerMoney(playerid, 13500);
		PlayerDatos[playerid][registrado] = true; // CRITICAL: Marcar como registrado
		PlayerDatos[playerid][logeado] = true;

		// Inicializar barra de nivel para nuevo usuario
		ActualizarNivelHUD(playerid);

		printf("[DEBUG TRACE] OnUsuarioRegistrado - ID en este momento: %d", PlayerDatos[playerid][id]);
	}
	return 1;
}


// Callback para validar nombre único
forward OnCheckNombreUsuario(playerid);
public OnCheckNombreUsuario(playerid)
{
	new rows;
	cache_get_row_count(rows);
	if(rows > 0)
	{
		new msg[128];
		format(msg, sizeof(msg), "{FF0000}El nombre de usuario ya está registrado. Usa otro nombre en el cliente de SA-MP.");
		ShowPlayerDialog(playerid, 9002, DIALOG_STYLE_MSGBOX, "Nombre en uso", msg, "Cerrar", "");
		return 1;
	}
	new nombre_reg[MAX_PLAYER_NAME], ip[32], correo_sql[64], contrasena_sql[64];
	GetPlayerName(playerid, nombre_reg, sizeof(nombre_reg));
	GetPlayerIp(playerid, ip, sizeof(ip));
	format(correo_sql, sizeof(correo_sql), "%s", PlayerDatos[playerid][correo]);
	// Usar la contraseña guardada anteriormente
	format(contrasena_sql, sizeof(contrasena_sql), "%s", PlayerDatos[playerid][contrasena]);
	// Validación extra: sexo debe ser 0 o 1
	if(PlayerDatos[playerid][sexo] != 0 && PlayerDatos[playerid][sexo] != 1)
	{
		SendClientMessage(playerid, COLOR_ROJO, "[DEBUG] Error: Valor de sexo inválido en registro. Contacta a un administrador.");
		ShowPlayerDialog(playerid, 9003, DIALOG_STYLE_MSGBOX, "Error de registro", "Ocurrió un error inesperado en el registro. Contacta a un administrador.", "Cerrar", "");
		return 1;
	}
	new skin_sql = (PlayerDatos[playerid][sexo] == 0) ? 137 : 192;
	// Usar coordenadas del spawn default, NO la posicion actual (Liberty City)
	new Float:px = 1129.0317, Float:py = -1466.7166, Float:pz = 15.7466, Float:fa = 0.7837;
	new interior_sql = 0;
	new vw_sql = 0;
	new query[512];
	format(query, sizeof(query),
		"INSERT INTO usuarios (nombre_usuario, correo, contrasena, sexo, dinero, coins, vidaActual, chalecoActual, pos_x, pos_y, pos_z, angulo, interior, virtual_world, registro_completo, fecha_registro, nivel, skin, ip_registro) VALUES ('%s','%s','%s',%d,13500,0,100,0,%.2f,%.2f,%.2f,%.2f,%d,%d,1,NOW(),1,%d,'%s')",
		nombre_reg, correo_sql, contrasena_sql, PlayerDatos[playerid][sexo], px, py, pz, fa, interior_sql, vw_sql, skin_sql, ip);
	mysql_tquery(dbHandle, query, "", "");
	if(PlayerDatos[playerid][sexo] == 0) SetPlayerSkin(playerid, 137);
	else SetPlayerSkin(playerid, 192);
	PlayerDatos[playerid][mostrar_bienvenida] = true;
	MostroBienvenida[playerid] = false;
	// Forzar spawn en coordenadas correctas
	new spawn_skin = (PlayerDatos[playerid][sexo] == 0) ? 137 : 192;
	SetSpawnInfo(playerid, 0, spawn_skin, 1129.0317, -1466.7166, 15.7466, 0.7837, 0, 0, 0, 0, 0, 0);
	TogglePlayerSpectating(playerid, 1);
	TogglePlayerSpectating(playerid, 0);
	SpawnPlayer(playerid);
	// Descongelar y posicionar directamente
	TogglePlayerControllable(playerid, 1);
	SetPlayerPos(playerid, 1129.0317, -1466.7166, 15.7466);
	SetPlayerFacingAngle(playerid, 0.7837);
	SetPlayerInterior(playerid, 0);
	SetPlayerVirtualWorld(playerid, 0);
	SetCameraBehindPlayer(playerid);
	SetPlayerScore(playerid, 1);
	SendClientMessage(playerid, COLOR_BLANCO, "Cuenta creada exitosamente. Usa {33FF33}/ayuda{FFFFFF} o {33FF33}/n{FFFFFF} para el canal global.");
	// Mostrar bienvenida personalizada tras el spawn
	SetTimerEx("MostrarBienvenidaPersonalizada", 1000, false, "i", playerid);
	return 1;
}

// Timer para mostrar bienvenida personalizada tras registro
forward MostrarBienvenidaPersonalizada(playerid);
public MostrarBienvenidaPersonalizada(playerid)
{
	if(PlayerDatos[playerid][mostrar_bienvenida] && !MostroBienvenida[playerid])
	{
		MostroBienvenida[playerid] = true;
		PlayerDatos[playerid][mostrar_bienvenida] = false;

		// GameText de bienvenida con nombre del jugador (solo primera vez)
		new nombre[MAX_PLAYER_NAME], gametext[64];
		GetPlayerName(playerid, nombre, sizeof(nombre));
		format(gametext, sizeof(gametext), "~w~Welcome~n~~b~%s", nombre);
		GameTextForPlayer(playerid, gametext, 5000, 1);

		// Mostrar el mismo mensaje de bienvenida que el pickup gInfoPickup
		#define SERVERNAME "{33FF33}Vita Roleplay{FFFFFF}"
		new mensaje[512];
		format(mensaje, sizeof(mensaje),
			"\n\n\n                              {FFFFFF}Bienvenido a\n\n                      %s\n\nRecuerda respetar las normas y contribuir\na un ambiente sano y respetuoso.\n\nEl buen comportamiento y la colaboración\nson fundamentales para la comunidad.\n\n                      {FFFFFF}¡Disfruta tu estadía!\n\n\n",
			SERVERNAME);
		ShowPlayerDialog(playerid, 3000, DIALOG_STYLE_MSGBOX, "Bienvenida", mensaje, "Aceptar", "");
	}
	return 1;
}


forward MostrarDialogoSexo(playerid);
public MostrarDialogoSexo(playerid)
{
	// PASO A VISTA 2: Selector de Skins
	// NO salimos de modo espectador para que el selector nativo permanezca oculto.
	// En su lugar, creamos un ACTOR dinámico para que el jugador se vea a sí mismo.

	new skin_inicial = (PlayerDatos[playerid][sexo] == 1) ? 192 : 137;

	if(pLoginActorID[playerid] != 0 && IsValidDynamicActor(pLoginActorID[playerid]))
	{
		DestroyDynamicActor(pLoginActorID[playerid]);
	}
	// Creamos el actor de previsualización en el mismo Virtual World del jugador
	pLoginActorID[playerid] = CreateDynamicActor(skin_inicial, -710.9630, 490.8041, 1373.3322, 38.4463, 1, 100.0, GetPlayerVirtualWorld(playerid));

	// Movimiento de cámara suave hacia el personaje (Solo si no estamos ya cerca)
	new Float:cx, Float:cy, Float:cz;
	GetPlayerCameraPos(playerid, cx, cy, cz);
	if(VectorSize(cx - (-713.0798), cy - 492.9799, cz - 1374.4614) > 1.0)
	{
		InterpolateCameraPos(playerid, -708.5, 494.5, 1376.2471, -713.0798, 492.9799, 1374.4614, 2000, CAMERA_MOVE);
		InterpolateCameraLookAt(playerid, -712.4973, 494.4650, 1376.0165, -712.3621, 492.2846, 1374.1545, 2000, CAMERA_MOVE);
	}
	else
	{
		SetPlayerCameraPos(playerid, -713.0798, 492.9799, 1374.4614);
		SetPlayerCameraLookAt(playerid, -712.3621, 492.2846, 1374.1545);
	}

	ShowPlayerDialog(playerid, 1003, DIALOG_STYLE_MSGBOX, "Selecciona tu sexo", "¿Cuál es tu sexo?", "Masculino", "Femenino");
	return 1;
}

forward MostrarDialogoCorreo(playerid);
public MostrarDialogoCorreo(playerid)
{
	printf("DEBUG: Entrando a MostrarDialogoCorreo, playerid=%d", playerid);
	ShowPlayerDialog(playerid, 1004, DIALOG_STYLE_INPUT, "Ingresa tu Email", "Ingresa tu correo electrónico:\n{FF0000}En caso de perder tu contraseña podras recuperarla por este medio.", "Aceptar", "");
	printf("DEBUG: Mostrado mensaje correo a playerid=%d", playerid);
	return 1;
}

// Comando /kill para suicidarse
CMD:kill(playerid, params[])
{
	SetPlayerHealth(playerid, 0.0);
	return 1;
}

// Comando /contestar
CMD:contestar(playerid, params[])
{
	if(pCallState[playerid] != ESTADO_RECIBIENDO) return SendClientMessage(playerid, COLOR_ROJO, "No tienes ninguna llamada entrante.");

	new caller = pCallPartner[playerid];
	if(!IsPlayerConnected(caller)) {
		SendClientMessage(playerid, COLOR_ROJO, "La llamada se ha perdido.");
		pCallState[playerid] = ESTADO_LIBRE;
		pCallPartner[playerid] = INVALID_PLAYER_ID;
		return 1;
	}

	// Conectar llamada
	pCallState[playerid] = ESTADO_EN_LLAMADA;
	pCallState[caller] = ESTADO_EN_LLAMADA;

	pCallTime[playerid] = 0;
	pCallTime[caller] = 0;

	// Iniciar timer de facturación solo para el que llamó (si no es servicio 800)
	// Pero como 800 es un dialogo, aquí solo entran llamadas P2P.
	// Cobraremos al que llamó.
	if(pCallTimer[caller]) KillTimer(pCallTimer[caller]);
	pCallTimer[caller] = SetTimerEx("BillingTimer", 60000, true, "i", caller);

	SendClientMessage(playerid, COLOR_VERDE, "Has contestado la llamada. (Costo para quien llama: $300/min)");
	SendClientMessage(caller, COLOR_VERDE, "Han contestado tu llamada. Se te cobrará $300 por minuto.");

	return 1;
}

// Comando /colgar
CMD:colgar(playerid, params[])
{
	if(pCallState[playerid] == ESTADO_LIBRE) return SendClientMessage(playerid, COLOR_ROJO, "No estás en ninguna llamada.");

	// Si estaba llamando y aun no contestan
	if(pCallState[playerid] == ESTADO_LLAMANDO) {
		new target = pCallPartner[playerid];
		if(IsPlayerConnected(target)) {
			pCallState[target] = ESTADO_LIBRE;
			pCallPartner[target] = INVALID_PLAYER_ID;
			SendClientMessage(target, COLOR_BLANCO, "Llamada perdida.");
		}
		SendClientMessage(playerid, COLOR_BLANCO, "Has cancelado la llamada.");
	}
	// Si estaba recibiendo
	else if(pCallState[playerid] == ESTADO_RECIBIENDO) {
		new target = pCallPartner[playerid];
		if(IsPlayerConnected(target)) {
			pCallState[target] = ESTADO_LIBRE;
			pCallPartner[target] = INVALID_PLAYER_ID;
			SendClientMessage(target, COLOR_ROJO, "El usuario ha rechazado tu llamada.");
		}
		SendClientMessage(playerid, COLOR_BLANCO, "Has rechazado la llamada.");
	}
	// Si estaba en llamada
	else if(pCallState[playerid] == ESTADO_EN_LLAMADA) {
		new partner = pCallPartner[playerid];

		// Finalizar para mi
		FinalizarLlamada(playerid);

		// Finalizar para el otro
		if(IsPlayerConnected(partner)) {
			FinalizarLlamada(partner);
			SendClientMessage(partner, 0xFFFFFFFF, "Se cortó la comunicación.");
		}
	}

	pCallState[playerid] = ESTADO_LIBRE;
	pCallPartner[playerid] = INVALID_PLAYER_ID;
	return 1;
}

forward BillingTimer(playerid);
public BillingTimer(playerid)
{
	if(pCallState[playerid] != ESTADO_EN_LLAMADA) {
		KillTimer(pCallTimer[playerid]);
		pCallTimer[playerid] = 0;
		return 1;
	}

	if(GetPlayerMoney(playerid) < 300) {
		SendClientMessage(playerid, COLOR_ROJO, "Te has quedado sin saldo y se ha cortado la llamada.");
		new partner = pCallPartner[playerid];
		if(IsPlayerConnected(partner)) SendClientMessage(partner, 0xFFFFFFFF, "Se cortó la comunicación.");

		FinalizarLlamada(playerid);
		if(IsPlayerConnected(partner)) FinalizarLlamada(partner);
		return 1;
	}

	GivePlayerMoney(playerid, -300);
	pCallTime[playerid]++; // Minutos

	// Visual feedback opcional
	// GameTextForPlayer(playerid, "~r~-$300", 1000, 3);
	return 1;
}

stock FinalizarLlamada(playerid) {
	if(pCallTimer[playerid]) {
		KillTimer(pCallTimer[playerid]);
		pCallTimer[playerid] = 0;

		// Mensaje de costo final al que pagaba
		if(pCallTime[playerid] > 0) {
			new msg[128];
			format(msg, sizeof(msg), "Se cortó la comunicación, has gastado {FF0000}-$%d", pCallTime[playerid] * 300);
			SendClientMessage(playerid, 0xFFFFFFFF, msg);
		} else {
			SendClientMessage(playerid, 0xFFFFFFFF, "Se cortó la comunicación.");
		}
	}
	pCallState[playerid] = ESTADO_LIBRE;
	pCallPartner[playerid] = INVALID_PLAYER_ID;
	pCallTime[playerid] = 0;
}

// Comando /llamar
CMD:llamar(playerid, params[])
{
	if(!PlayerDatos[playerid][tiene_telefono]) return SendClientMessage(playerid, COLOR_ROJO, "No tienes un teléfono. Compra uno en un 24/7.");

	// Verificar si ya está en uso
	if(pCallState[playerid] != ESTADO_LIBRE) return SendClientMessage(playerid, COLOR_ROJO, "Tu línea está ocupada.");

	new numero;
	if(sscanf(params, "i", numero)) return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /llamar [número] (Servicios: 800-1000)");

	// Servicio de Venta de Autos (800) - GRATIS y sin estado (Dialogo directo)
	if(numero == 800)
	{
		SendClientMessage(playerid, COLOR_VERDE, "* Marcando a Grotti Automakers (800)... *");
		// Simular ring
		SetTimerEx("ConectarLlamadaVenta", 2500, false, "i", playerid);
		return 1;
	}

	// Servicio de Emergencias (911)
	if(numero == 911)
	{
		SendClientMessage(playerid, COLOR_VERDE, "* Llamando al 911... *");
		SendClientMessage(playerid, COLOR_AMARILLO, "Operadora 911: ¿Cuál es su emergencia? (La policía ha sido notificada)");
		new reportMsg[128];
		new nombre[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre, sizeof(nombre));
		/* new zone[28]; GetPlayer2DZone(playerid, zone, sizeof(zone)); */
		format(reportMsg, sizeof(reportMsg), "[DISPATCH] Llamada 911 de %s (Tel: %d). Acudan de inmediato.", nombre, PlayerDatos[playerid][numero_telefono]);
		for(new i=0; i<MAX_PLAYERS; i++) { if(IsPlayerConnected(i) && PlayerDatos[i][trabajo] == 1) SendClientMessage(i, 0xFF0000FF, reportMsg); }
		return 1;
	}

	// Servicio de Grúa (555-4782 o 555)
	if(numero == 5554782 || numero == 555)
	{
		SendClientMessage(playerid, COLOR_VERDE, "* Marcando a Servicio de Grúas (555)... *");
		SetTimerEx("ConectarLlamadaGrua", 2500, false, "i", playerid);
		return 1;
	}

	// Llamadas a jugadores
	if(numero > 1000)
	{
		// Buscar quien tiene ese numero
		new target = INVALID_PLAYER_ID;
		for(new i = 0; i < MAX_PLAYERS; i++) {
			if(IsPlayerConnected(i) && PlayerDatos[i][tiene_telefono] && PlayerDatos[i][numero_telefono] == numero) {
				target = i;
				break;
			}
		}

		if(target != INVALID_PLAYER_ID) {
			if(target == playerid) return SendClientMessage(playerid, COLOR_ROJO, "No puedes llamarte a ti mismo.");

			// Verificar si el otro tiene linea ocupada
			if(pCallState[target] != ESTADO_LIBRE) {
				SendClientMessage(playerid, COLOR_ROJO, "El número marcado está ocupado.");
				return 1;
			}

			new msg[128];
			format(msg, sizeof(msg), "* Llamando al %d... *", numero);
			SendClientMessage(playerid, COLOR_VERDE, msg);

			// Establecer estados
			pCallState[playerid] = ESTADO_LLAMANDO;
			pCallPartner[playerid] = target;

			pCallState[target] = ESTADO_RECIBIENDO;
			pCallPartner[target] = playerid;

			// Avisar al receptor
			format(msg, sizeof(msg), "~y~Llamada entrante~n~~w~%d", PlayerDatos[playerid][numero_telefono]);
			GameTextForPlayer(target, msg, 3000, 3);
			format(msg, sizeof(msg), "* Tu teléfono está sonando (Llamada del %d) *", PlayerDatos[playerid][numero_telefono]);
			SendClientMessage(target, COLOR_AMARILLO, msg);
			SendClientMessage(target, COLOR_BLANCO, "Usa {33FF33}/contestar{FFFFFF} o {FF3333}/colgar{FFFFFF}.");

			PlayerPlaySound(target, 1052, 0.0,0.0,0.0); // Sonido ring

		} else {
			SendClientMessage(playerid, COLOR_ROJO, "El número marcado no existe o está apagado.");
		}
		return 1;
	}

	SendClientMessage(playerid, COLOR_ROJO, "Número de servicio inválido.");
	return 1;
}

// Helpers para verificar ocupantes
stock GetVehicleDriver_Func(vehicleid) {
	for(new i = 0; i < MAX_PLAYERS; i++) {
		if(IsPlayerConnected(i) && IsPlayerInVehicle(i, vehicleid) && GetPlayerState(i) == PLAYER_STATE_DRIVER) return i;
	}
	return INVALID_PLAYER_ID;
}

stock IsAnyPassengerInVehicle_Func(vehicleid) {
	for(new i = 0; i < MAX_PLAYERS; i++) {
		if(IsPlayerConnected(i) && IsPlayerInVehicle(i, vehicleid)) return 1;
	}
	return 0;
}

// Helper reverso modelo -> index grotti
stock EsVehiculoGrottiExhib_Model(modelid) {
	for(new i = 0; i < NUM_GROTTI_EXHIB; i++) {
		if(GrottiVehIDs[i] == modelid) return i;
	}
	return -1;
}

// Comando /ayuda usando zcmd
CMD:seguro(playerid, params[])
{
	new veh = GetPlayerVehicleID(playerid);
	if(veh == 0) {
		// Si no está dentro, buscar el más cercano de su propiedad
		// (Simplificación: busca si está cerca de alguno de sus autos)
		for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++) {
			if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID) {
				new Float:vx, Float:vy, Float:vz;
				GetVehiclePos(PlayerVehiculoID[playerid][i], vx, vy, vz);
				if(IsPlayerInRangeOfPoint(playerid, 5.0, vx, vy, vz)) {
					veh = PlayerVehiculoID[playerid][i];
					break;
				}
			}
		}
	}

	if(veh == 0) return SendClientMessage(playerid, COLOR_ROJO, "No estás cerca de ningún vehículo propio.");

	// Verificar propiedad
	if(EsVehiculoPropio(playerid, veh) == -1) return SendClientMessage(playerid, COLOR_ROJO, "No tienes las llaves de este vehículo.");

	new engine, lights, alarm, doors, bonnet, boot, objective;
	GetVehicleParamsEx(veh, engine, lights, alarm, doors, bonnet, boot, objective);

	if(doors == 1) {
		SetVehicleParamsEx(veh, engine, lights, alarm, 0, bonnet, boot, objective);
		GameTextForPlayer(playerid, "~w~Coche ~g~desbloqueado", 2000, 4);
		PlayerPlaySound(playerid, 1145, 0.0, 0.0, 0.0);
	} else {
		SetVehicleParamsEx(veh, engine, lights, alarm, 1, bonnet, boot, objective);
		GameTextForPlayer(playerid, "~w~Coche ~r~bloqueado", 2000, 4);
		PlayerPlaySound(playerid, 1145, 0.0, 0.0, 0.0);
	}
	return 1;
}

CMD:ayuda(playerid, params[])
{
	ShowPlayerDialog(playerid, 5000, DIALOG_STYLE_LIST, "Menú de Ayuda", "Novedades\nComandos Generales\nChat\nVentas y Comercio\nConsumo\nVehículo\nEstadísticas", "Seleccionar", "Cerrar");
	return 1;
}

// Función para enviar mensajes solo a administradores
stock SendMessageToAdmins(color, const message[])
{
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i) && PlayerDatos[i][admin] == 1)
		{
			SendClientMessage(i, color, message);
		}
	}
	return 1;
}

// Función helper: Obtener nombre de arma por ID
stock GetWeaponNameEx(weaponid)
{
	new weaponName[32];
	switch(weaponid)
	{
		case 0: weaponName = "Sin arma";
		case 1: weaponName = "Brass Knuckles";
		case 2: weaponName = "Golf Club";
		case 3: weaponName = "Nightstick";
		case 4: weaponName = "Knife";
		case 5: weaponName = "Baseball Bat";
		case 6: weaponName = "Shovel";
		case 7: weaponName = "Pool Cue";
		case 8: weaponName = "Katana";
		case 9: weaponName = "Chainsaw";
		case 22: weaponName = "9mm";
		case 23: weaponName = "Silenced 9mm";
		case 24: weaponName = "Desert Eagle";
		case 25: weaponName = "Shotgun";
		case 26: weaponName = "Sawnoff Shotgun";
		case 27: weaponName = "Combat Shotgun";
		case 28: weaponName = "Micro SMG";
		case 29: weaponName = "MP5";
		case 30: weaponName = "AK-47";
		case 31: weaponName = "M4";
		case 32: weaponName = "Tec-9";
		case 33: weaponName = "Country Rifle";
		case 34: weaponName = "Sniper Rifle";
		case 35: weaponName = "RPG";
		case 36: weaponName = "HS Rocket";
		case 37: weaponName = "Flamethrower";
		case 38: weaponName = "Minigun";
		case 46: weaponName = "Parachute";
		default: weaponName = "Arma desconocida";
	}
	return weaponName;
}

// Actualizar marcadores del mapa - La policía ve a jugadores con nivel de búsqueda
stock ActualizarMarcadorMapa(playerid)
{
	new wantedLevel = GetPlayerWantedLevel(playerid);

	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(!IsPlayerConnected(i) || i == playerid) continue;

		// Si el jugador 'i' es policía
		if(PlayerDatos[i][trabajo] == 1)
		{
			if(wantedLevel > 0)
			{
				// Determinar color por nivel de búsqueda para sospechosos
				new color;
				switch(wantedLevel)
				{
					case 1: color = 0xFFFF00FF; // Amarillo
					case 2: color = 0xFFD700FF; // Oro / Amarillo-Naranja
					case 3: color = 0xFFA500FF; // Naranja
					case 4: color = 0xFF4500FF; // Naranja Oscuro / Medio Rojo
					case 5: color = 0xFF0000FF; // Rojo
					case 6: color = 0x8B0000FF; // Rojo Oscuro
					default: color = 0x8B0000FF;
				}
				SetPlayerMarkerForPlayer(i, playerid, color);
			}
			else if(PlayerDatos[playerid][trabajo] == 1)
			{
				// La policía puede ver a otros policías (en azul)
				SetPlayerMarkerForPlayer(i, playerid, COLOR_BLUE_POLICIA);
			}
			else
			{
				// Ocultar (civil inocente para policía)
				new pColor = GetPlayerColor(playerid);
				SetPlayerMarkerForPlayer(i, playerid, (pColor & 0xFFFFFF00));
			}
		}
		else
		{
			// El observador 'i' no es policía -> Ocultar a todos
			new pColor = GetPlayerColor(playerid);
			SetPlayerMarkerForPlayer(i, playerid, (pColor & 0xFFFFFF00));
		}
	}
}

// Enviar mensaje por la radio de la policía
stock EnviarMensajeRadioPolicia(const mensaje[])
{
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i) && PlayerDatos[i][trabajo] == 1)
		{
			SendClientMessage(i, 0x3399FFFF, mensaje);
		}
	}
}

// Actualizar todos los marcadores para un jugador (cuando se hace policía)
stock ActualizarTodosMarcadores(playerid)
{
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(!IsPlayerConnected(i) || i == playerid) continue;

		new wantedLevel = GetPlayerWantedLevel(i);

		// Si el jugador actual es policía
		if(PlayerDatos[playerid][trabajo] == 1)
		{
			if(wantedLevel > 0)
			{
				// Determinar color por nivel de búsqueda
				new color;
				switch(wantedLevel)
				{
					case 1: color = 0xFFFF00FF; // Amarillo
					case 2: color = 0xFFD700FF; // Oro
					case 3: color = 0xFFA500FF; // Naranja
					case 4: color = 0xFF4500FF; // Naranja Oscuro / Medio Rojo
					case 5: color = 0xFF0000FF; // Rojo
					case 6: color = 0x8B0000FF; // Rojo Oscuro
					default: color = 0x8B0000FF;
				}
				SetPlayerMarkerForPlayer(playerid, i, color);
			}
			else if(PlayerDatos[i][trabajo] == 1)
			{
				// Ver otros policías en azul
				SetPlayerMarkerForPlayer(playerid, i, COLOR_BLUE_POLICIA);
			}
			else
			{
				new iColor = GetPlayerColor(i);
				SetPlayerMarkerForPlayer(playerid, i, (iColor & 0xFFFFFF00));
			}
		}
		else
		{
			new iColor = GetPlayerColor(i);
			SetPlayerMarkerForPlayer(playerid, i, (iColor & 0xFFFFFF00));
		}
	}
}

CMD:est(playerid, params[])
{
	return cmd_estadisticas(playerid, params);
}

CMD:estadisticas(playerid, params[])
{
	new nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));

	new playerNivel = PlayerDatos[playerid][nivel];
	new playerPaydays = PlayerDatos[playerid][paydays];
	new req = 7 * playerNivel;
	if(req < 7) req = 7;
	new faltan = req - playerPaydays;
	if(faltan < 0) faltan = 0;

	// Obtener nombre del empleo
	new empleoTexto[32];
	switch(PlayerDatos[playerid][trabajo])
	{
		case 1: format(empleoTexto, sizeof(empleoTexto), "Policía");
		default: format(empleoTexto, sizeof(empleoTexto), "Desempleado");
	}

	new dialogo[350];
	format(dialogo, sizeof(dialogo),
		"{FFFFFF}Jugador: {FFFF00}%s\n"\
		"{FFFFFF}Nivel actual: {FFFF00}%d\n"\
		"{FFFFFF}Empleo: {33FF33}%s\n\n"\
		"{FFFFFF}Paydays: {FFFF00}%d/%d\n"\
		"{FFFFFF}Faltan: {FFFF00}%d {FFFFFF}para subir de nivel.",
		nombre, playerNivel, empleoTexto, playerPaydays, req, faltan);

	ShowPlayerDialog(playerid, 9999, DIALOG_STYLE_MSGBOX, "{FF00FF}Estadísticas", dialogo, "Cerrar", "");
	return 1;
}

CMD:inventario(playerid, params[])
{
	new nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	new dinero = GetPlayerMoney(playerid);

	new armasTexto[256];
	armasTexto[0] = '\0';
	new weaponid, ammo;
	new bool:tieneArmas = false;
	new tempArma[64];

	for(new i = 0; i <= 12; i++)
	{
		GetPlayerWeaponData(playerid, i, weaponid, ammo);
		if(weaponid > 0)
		{
			if(tieneArmas) strcat(armasTexto, "\n");
			format(tempArma, sizeof(tempArma), "> %s", GetWeaponNameEx(weaponid));
			strcat(armasTexto, tempArma);
			tieneArmas = true;
		}
	}
	if(!tieneArmas) format(armasTexto, sizeof(armasTexto), "Ninguna");

	// Objetos especiales según trabajo
	new objetosTexto[128];
	objetosTexto[0] = '\0';
	if(PlayerDatos[playerid][trabajo] == 1) // Policía
	{
		format(objetosTexto, sizeof(objetosTexto), "\n{FFFFFF}Objetos:\n{FFFF00}> Placa de Policía");
	}

	// Teléfono
	if(PlayerDatos[playerid][tiene_telefono])
	{
		new ph_str[64];
		format(ph_str, sizeof(ph_str), "\n{00CFFF}> Teléfono (Num: %d)", PlayerDatos[playerid][numero_telefono]);
		strcat(objetosTexto, ph_str);
	}

	// Guía Telefónica
	if(PlayerDatos[playerid][tiene_guia])
	{
		strcat(objetosTexto, "\n{BABABA}> Guía Telefónica (/numero o /guia)");
	}

	new dialogo[720];
	format(dialogo, sizeof(dialogo),
		"{FFFFFF}Dinero: {33FF33}$%d\n"\
		"{FFFFFF}Crack: {33FF33}%dg\n"\
		"{FFFFFF}Medicamentos: {33FF33}%dg\n"\
		"{FFFFFF}Coins: {33FF33}%d\n\n"\
		"{FFFFFF}Armas:\n{FFFF00}%s%s",
		dinero, PlayerDatos[playerid][crack], PlayerDatos[playerid][medicamentos], PlayerDatos[playerid][coins], armasTexto, objetosTexto);

	ShowPlayerDialog(playerid, 9998, DIALOG_STYLE_MSGBOX, "{FF00FF}Inventario", dialogo, "Cerrar", "");
	return 1;
}

// Comando /numero o /guia
CMD:numero(playerid, params[])
{
	if(!PlayerDatos[playerid][tiene_guia]) return SendClientMessage(playerid, COLOR_ROJO, "No tienes una guía telefónica. Cómprala en un 24/7.");

	// Si no introduce parámetros, mostrar servicios
	if(isnull(params))
	{
		SendClientMessage(playerid, COLOR_VERDE, "___ Guía Telefónica: Servicios ___");
		SendClientMessage(playerid, COLOR_BLANCO, "- Grotti Automakers (Venta de Autos): {33FF33}800");
		SendClientMessage(playerid, COLOR_BLANCO, "- Servicio de Grúa: {33FF33}555 (GRUA)");
		SendClientMessage(playerid, COLOR_BLANCO, "Usa {33FF33}/numero [id/nombre]{FFFFFF} para buscar abonados.");
		return 1;
	}

	// Buscar jugador
	new targetid;
	if(sscanf(params, "u", targetid)) return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /numero [id/nombre]");

	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	new targetName[MAX_PLAYER_NAME];
	GetPlayerName(targetid, targetName, sizeof(targetName));

	if(!PlayerDatos[targetid][tiene_telefono])
	{
		new msg[128];
		format(msg, sizeof(msg), "Guía: El ciudadano %s no posee un número telefónico registrado.", targetName);
		SendClientMessage(playerid, COLOR_BLANCO, msg);
	}
	else
	{
		new msg[128];
		format(msg, sizeof(msg), "Guía: El número de %s es: {33FF33}%d", targetName, PlayerDatos[targetid][numero_telefono]);
		SendClientMessage(playerid, COLOR_VERDE, msg);
	}
	return 1;
}

CMD:guia(playerid, params[])
{
	return cmd_numero(playerid, params);
}

// Comando /n para Canal Cielo
CMD:n(playerid, params[])
{
	if(isnull(params)) return SendClientMessage(playerid, COLOR_BLANCO, "Uso: {33FF33}/n{FFFFFF} (mensaje)");
	new nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	new rol[32];
	if(PlayerDatos[playerid][admin] == 1)
		format(rol, sizeof(rol), "Administrador");
	else
		format(rol, sizeof(rol), "Nivel %d", PlayerDatos[playerid][nivel]);
	new mensaje[192];
	format(mensaje, sizeof(mensaje), "{F4A460}[Canal Cielo /n] (%s) %s:{FFFFFF} %s", rol, nombre, params);
	SendClientMessageToAll(COLOR_CANALCIELO, mensaje);
	return 1;
}

// Comando /b para chat OOC (fuera de rol) - Por proximidad
CMD:b(playerid, params[])
{
	if(isnull(params)) return SendClientMessage(playerid, COLOR_VERDE, "Uso: /b [mensaje]");
	new nombre[MAX_PLAYER_NAME], mensaje[192];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	format(mensaje, sizeof(mensaje), "%s: ((%s))", nombre, params);
	SendProximityMessage(playerid, RANGO_CHAT_OOC, COLOR_FUERA_ROL, mensaje);
	return 1;
}

// Comando /gritar o /g - Mayor alcance
CMD:gritar(playerid, params[])
{
	if(isnull(params)) return SendClientMessage(playerid, COLOR_VERDE, "Uso: /gritar [mensaje]");
	new nombre[MAX_PLAYER_NAME], mensaje[192];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	format(mensaje, sizeof(mensaje), "%s grita: !%s!", nombre, params);
	SendProximityMessage(playerid, RANGO_GRITO, 0xFFFFFFFF, mensaje);
	return 1;
}

CMD:g(playerid, params[])
{
	return cmd_gritar(playerid, params);
}

// Comando /susurrar o /s - Menor alcance
CMD:susurrar(playerid, params[])
{
	if(isnull(params)) return SendClientMessage(playerid, COLOR_VERDE, "Uso: /susurrar [mensaje]");
	new nombre[MAX_PLAYER_NAME], mensaje[192];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	format(mensaje, sizeof(mensaje), "%s susurra: %s", nombre, params);
	SendProximityMessage(playerid, RANGO_SUSURRO, 0xC2A2DAFF, mensaje);
	return 1;
}

CMD:s(playerid, params[])
{
	return cmd_susurrar(playerid, params);
}

// Comando /m - Megáfono policial (solo policías dentro de vehículo)
CMD:m(playerid, params[])
{
	// Si no es policía, comando desconocido
	if(PlayerDatos[playerid][trabajo] != 1) return 0;
	// Si es policía pero no está en vehículo
	if(!IsPlayerInAnyVehicle(playerid))
	{
		SendClientMessage(playerid, COLOR_ROJO, "El megáfono solo se puede usar dentro de un vehículo.");
		return 1;
	}
	if(isnull(params)) return SendClientMessage(playerid, COLOR_VERDE, "Uso: /m [mensaje]");

	// Obtener rango del policía
	new rango[32], division[16] = "";
	switch(PlayerDatos[playerid][rango_policia])
	{
		case 9: format(rango, sizeof(rango), "SWAT");
		case 8: format(rango, sizeof(rango), "Comisario");
		case 7: format(rango, sizeof(rango), "Inspector");
		case 6: format(rango, sizeof(rango), "Capitán");
		case 5: format(rango, sizeof(rango), "Teniente");
		case 4: format(rango, sizeof(rango), "Sargento");
		case 3: format(rango, sizeof(rango), "Cabo");
		case 2: format(rango, sizeof(rango), "Oficial");
		case 1: format(rango, sizeof(rango), "Cadete");
		default: format(rango, sizeof(rango), "Policía");
	}

	// Agregar [SWAT] si es miembro (rango 9 o es_swat)
	if(PlayerDatos[playerid][es_swat] || PlayerDatos[playerid][rango_policia] == 9)
	{
		format(division, sizeof(division), "[SWAT] ");
	}

	new nombre[MAX_PLAYER_NAME], mensaje[256];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	format(mensaje, sizeof(mensaje), "(Megáfono) %s%s %s: {FFFFFF}%s", division, rango, nombre, params);
	SendProximityMessage(playerid, 100.0, COLOR_MEGAFONO, mensaje);
	return 1;
}

// Comando /3 - Megáfono rápido detención (solo policías en vehículo)
CMD:3(playerid, params[])
{
	// Si no es policía, comando desconocido
	if(PlayerDatos[playerid][trabajo] != 1) return 0;
	// Si es policía pero no está en vehículo
	if(!IsPlayerInAnyVehicle(playerid))
	{
		SendClientMessage(playerid, COLOR_ROJO, "El megáfono solo se puede usar dentro de un vehículo.");
		return 1;
	}

	// Obtener rango del policía
	new rango[32], division[16] = "";
	switch(PlayerDatos[playerid][rango_policia])
	{
		case 9: format(rango, sizeof(rango), "SWAT");
		case 8: format(rango, sizeof(rango), "Comisario");
		case 7: format(rango, sizeof(rango), "Inspector");
		case 6: format(rango, sizeof(rango), "Capitán");
		case 5: format(rango, sizeof(rango), "Teniente");
		case 4: format(rango, sizeof(rango), "Sargento");
		case 3: format(rango, sizeof(rango), "Cabo");
		case 2: format(rango, sizeof(rango), "Oficial");
		case 1: format(rango, sizeof(rango), "Cadete");
		default: format(rango, sizeof(rango), "Policía");
	}

	// Agregar [SWAT] si es miembro (rango 9 o es_swat)
	if(PlayerDatos[playerid][es_swat] || PlayerDatos[playerid][rango_policia] == 9)
	{
		format(division, sizeof(division), "[SWAT] ");
	}

	new nombre[MAX_PLAYER_NAME], mensaje[256];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	format(mensaje, sizeof(mensaje), "(Megáfono) %s%s %s: {FFFFFF}¡¡ {3399FF}Le habla la Policía de San Andreas, ¡DETENGASE AHORA MISMO! {FFFFFF}!!", division, rango, nombre);
	SendProximityMessage(playerid, 100.0, COLOR_MEGAFONO, mensaje);
	return 1;
}

// Comando /radio o /r - Chat exclusivo para policías

CMD:r(playerid, params[])
{
	return cmd_radio(playerid, params);
}

// Comando /armas - Kit de armamento policial según rango (solo en vestuario)
CMD:armas(playerid, params[])
{
	// Si no es policía, comando desconocido
	if(PlayerDatos[playerid][trabajo] != 1) return 0;

	// Verificar que esté en el vestuario (Interior 6, VW 2)
	if(GetPlayerInterior(playerid) != 6 || GetPlayerVirtualWorld(playerid) != 2)
	{
		SendClientMessage(playerid, COLOR_ROJO, "Debes estar en el vestuario del departamento para usar este comando.");
		return 1;
	}

	// Verificar posición cerca del armario (coordenadas del armario)
	if(!IsPlayerInRangeOfPoint(playerid, 3.0, 248.89, 73.58, 1003.64))
	{
		SendClientMessage(playerid, COLOR_ROJO, "Debes estar cerca del armario de armas.");
		return 1;
	}

	new rango = PlayerDatos[playerid][rango_policia];

	// Rango 0 = Policía sin rango asignado, no recibe nada
	if(rango == 0)
	{
		SendClientMessage(playerid, COLOR_ROJO, "No tienes un rango asignado. Habla con un superior.");
		return 1;
	}

	// Kit estándar para todos los policías: 100% vida, 100% chaleco, porra, desert eagle, mp5, escopeta de combate, m4
	SetPlayerHealth(playerid, 100.0);
	SetPlayerArmour(playerid, 100.0);

	// Porra
	GivePlayerWeapon(playerid, 3, 1);
	RegistrarArmaJugador(playerid, 3);
	AgregarArmaSerializada(playerid, 3);

	// Desert Eagle
	GivePlayerWeapon(playerid, 24, 50);
	RegistrarArmaJugador(playerid, 24);
	AgregarArmaSerializada(playerid, 24);

	// MP5
	GivePlayerWeapon(playerid, 29, 100);
	RegistrarArmaJugador(playerid, 29);
	AgregarArmaSerializada(playerid, 29);

	// Escopeta de combate
	GivePlayerWeapon(playerid, 27, 50);
	RegistrarArmaJugador(playerid, 27);
	AgregarArmaSerializada(playerid, 27);

	// M4
	GivePlayerWeapon(playerid, 31, 100);
	RegistrarArmaJugador(playerid, 31);
	AgregarArmaSerializada(playerid, 31);

	GuardarArmasSerializadas(playerid);
	SendClientMessage(playerid, COLOR_VERDE, "Has recibido el kit de armamento policial completo (100%% vida, 100%% chaleco).");
	return 1;
}

// Comando /chaleco - Obtener chaleco antibalas (solo en vestuario)
CMD:chaleco(playerid, params[])
{
	// Si no es policía, comando desconocido
	if(PlayerDatos[playerid][trabajo] != 1) return 0;

	// Verificar que esté en el vestuario (Interior 6, VW 2)
	if(GetPlayerInterior(playerid) != 6 || GetPlayerVirtualWorld(playerid) != 2)
	{
		SendClientMessage(playerid, COLOR_ROJO, "Debes estar en el vestuario del departamento para usar este comando.");
		return 1;
	}

	// Verificar posición cerca del armario
	if(!IsPlayerInRangeOfPoint(playerid, 3.0, 248.89, 73.58, 1003.64))
	{
		SendClientMessage(playerid, COLOR_ROJO, "Debes estar cerca del armario.");
		return 1;
	}

	SetPlayerArmour(playerid, 100.0);
	SetPlayerAttachedObject(playerid, 4, 19142, 1, 0.109797, 0.053399, -0.002000, 0.000000, -2.299998, 0.299997, 1.046000, 0.986998, 0.893000);
	GameTextForPlayer(playerid, "~b~!Colocando ~w~Chaleco!", 5000, 5);
	SendClientMessage(playerid, -1, "{3399FF}[SAPD]:{FFFFFF} Has tomado un {FF0000}chaleco{FFFFFF} y se te sumó {049924}+100{FFFFFF} a tu armadura.");
	return 1;
}

// Comando /uniforme policia - Selector de skins de policía
CMD:uniforme(playerid, params[])
{
	// Si no es policía, comando desconocido
	if(PlayerDatos[playerid][trabajo] != 1) return 0;

	new opcion[16];
	if(sscanf(params, "s[16]", opcion))
		return SendClientMessage(playerid, COLOR_VERDE, "Uso: /uniforme policia");

	if(strcmp(opcion, "policia", true) == 0)
	{
		// Verificar que esté en el vestuario (Interior 6, VW 2)
		if(GetPlayerInterior(playerid) != 6 || GetPlayerVirtualWorld(playerid) != 2)
		{
			SendClientMessage(playerid, COLOR_ROJO, "Debes estar en el vestuario para cambiarte de uniforme.");
			return 1;
		}

		// Si ya tiene uniforme, quitarlo
		if(PlayerDatos[playerid][uniforme_policia])
		{
			PlayerDatos[playerid][uniforme_policia] = false;
			PlayerDatos[playerid][skin] = PlayerDatos[playerid][skin_civil]; // Guardar skin civil como actual
			SetPlayerSkin(playerid, PlayerDatos[playerid][skin]);
			SetPlayerColor(playerid, 0xFFFFFFFF); // Color blanco normal

			// Quitar objetos policiales adjuntos
			RemovePlayerAttachedObject(playerid, 3);
			RemovePlayerAttachedObject(playerid, 4);

			// Mensaje por Radio (10-10)
			new msg_radio[128], nombre_radio[MAX_PLAYER_NAME];
			GetPlayerName(playerid, nombre_radio, sizeof(nombre_radio));
			format(msg_radio, sizeof(msg_radio), "(Radio) {3399FF}%s entra en 10-10 (Fuera de servicio).", nombre_radio);
			BroadcastRadioPolicial(msg_radio);

			SendClientMessage(playerid, COLOR_VERDE, "Te has quitado el uniforme de policía.");
			return 1;
		}

		// Mostrar menú universal de skins policiales
		new player_sexo = PlayerDatos[playerid][sexo];
		new bool:esSWAT = (PlayerDatos[playerid][es_swat] || PlayerDatos[playerid][rango_policia] == 9);
		new dialogText[1024];

		if(player_sexo == 1) // Femenino
		{
			// Skins femeninos disponibles
			format(dialogText, sizeof(dialogText),
				"{FFFFFF}Oficial Femenina (ID 211)\n"\
				"{FFFFFF}Motociclista (ID 307)\n");

			// Agregar SWAT si corresponde
			if(esSWAT)
			{
				strcat(dialogText, "{00BFFF}[SWAT] Oficial SWAT (ID 306)\n");
			}
		}
		else // Masculino
		{
			// Todos los skins masculinos disponibles para cualquier policía
			format(dialogText, sizeof(dialogText),
				"{FFFFFF}Cadete (ID 71)\n"\
				"{FFFFFF}Oficial Básico (ID 280)\n"\
				"{FFFFFF}Patrullero (ID 266)\n"\
				"{FFFFFF}Motorizado (ID 265)\n"\
				"{FFFFFF}Oficial (ID 267)\n"\
				"{FFFFFF}Veterano (ID 281)\n"\
				"{FFFFFF}Cabo (ID 282)\n"\
				"{FFFFFF}Superior (ID 310)\n"\
				"{FFFFFF}Comisario (ID 283)\n"\
				"{FFFFFF}Ejecutivo (ID 305)\n");

			// Agregar SWAT si corresponde
			if(esSWAT)
			{
				strcat(dialogText, "{00BFFF}[SWAT] Oficial SWAT (ID 300)\n");
				strcat(dialogText, "{00BFFF}[SWAT] SWAT Armado (ID 284)\n");
				strcat(dialogText, "{00BFFF}[SWAT] SWAT Líder (ID 311)\n");
				strcat(dialogText, "{00BFFF}[SWAT] Jefe SWAT (ID 285)\n");
			}
		}

		ShowPlayerDialog(playerid, 7500, DIALOG_STYLE_LIST, "{3399FF}Uniformes de Policía", dialogText, "Equipar", "Cancelar");
	}
	return 1;
}

// Comando /armascreador solo para admins
CMD:armascreador(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	GivePlayerWeapon(playerid, 24, 9999999); // Desert Eagle
	RegistrarArmaJugador(playerid, 24);
	AgregarArmaSerializada(playerid, 24);
	GivePlayerWeapon(playerid, 25, 9999999); // Shotgun
	RegistrarArmaJugador(playerid, 25);
	AgregarArmaSerializada(playerid, 25);
	GivePlayerWeapon(playerid, 30, 9999999); // AK-47
	RegistrarArmaJugador(playerid, 30);
	AgregarArmaSerializada(playerid, 30);
	GivePlayerWeapon(playerid, 31, 9999999); // M4
	RegistrarArmaJugador(playerid, 31);
	AgregarArmaSerializada(playerid, 31);
	GivePlayerWeapon(playerid, 34, 9999999); // Sniper
	RegistrarArmaJugador(playerid, 34);
	AgregarArmaSerializada(playerid, 34);
	GuardarArmasSerializadas(playerid);
	SendClientMessage(playerid, COLOR_VERDE, "Armas de creador entregadas.");
	return 1;
}

// Comando /darvida [id] [cantidad]
CMD:darvida(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, cantidad;
	if(sscanf(params, "ud", targetid, cantidad)) return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darvida [id] [cantidad (1-100)]");

	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");
	if(cantidad < 1 || cantidad > 100) return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe estar entre 1 y 100.");

	SetPlayerHealth(targetid, float(cantidad));

	new adminNombre[MAX_PLAYER_NAME], targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new mensaje[128];
	format(mensaje, sizeof(mensaje), "Admin %s te ha dado %d de vida.", adminNombre, cantidad);
	SendClientMessage(targetid, COLOR_VERDE, mensaje);

	format(mensaje, sizeof(mensaje), "Has dado %d de vida a %s.", cantidad, targetNombre);
	SendClientMessage(playerid, COLOR_VERDE, mensaje);
	return 1;
}

CMD:darcoins(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0;

	new targetid, cantidad;
	if(sscanf(params, "ud", targetid, cantidad)) return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darcoins [id] [cantidad]");

	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");
	if(cantidad < 1) return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe ser mayor a 0.");

	PlayerDatos[targetid][coins] += cantidad;

	new adminNombre[MAX_PLAYER_NAME], targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new mensaje[128];
	format(mensaje, sizeof(mensaje), "Admin %s te ha otorgado {FFFF00}%d Coins{FFFFFF}.", adminNombre, cantidad);
	SendClientMessage(targetid, COLOR_BLANCO, mensaje);

	format(mensaje, sizeof(mensaje), "Has otorgado {FFFF00}%d Coins{FFFFFF} a %s.", cantidad, targetNombre);
	SendClientMessage(playerid, COLOR_BLANCO, mensaje);
	return 1;
}

CMD:coins(playerid, params[])
{
	if(!PlayerDatos[playerid][logeado]) return 0;
	new msg[128];
	format(msg, sizeof(msg), "Tus monedas: {FFFF00}%d Coins{FFFFFF}.", PlayerDatos[playerid][coins]);
	SendClientMessage(playerid, COLOR_BLANCO, msg);
	return 1;
}

CMD:cc(playerid, params[])
{
	// 1. Verificar que quien escribe el comando sea Admin nivel 1 o superior
	if(PlayerDatos[playerid][admin] < 1) return 0;

	// Variable para el nombre del admin (opcional, para el mensaje)
	new adminName[MAX_PLAYER_NAME], string[128];
	GetPlayerName(playerid, adminName, sizeof(adminName));

	// 2. Recorrer a TODOS los jugadores conectados uno por uno
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i))
		{
			// --- LA LÓGICA CLAVE ---
			// Si el jugador 'i' NO es administrador (es nivel 0), le limpiamos el chat.
			if(PlayerDatos[i][admin] < 1)
			{
				// Limpieza solo para el civil
				for(new line = 0; line < 50; line++)
				{
					SendClientMessage(i, -1, " ");
				}
				// Mensaje final para el civil
				format(string, sizeof(string), "El chat ha sido limpiado por el administrador %s.", adminName);
				SendClientMessage(i, COLOR_VERDE, string);
			}
			else
			{
				// Si el jugador 'i' ES administrador (Nivel >= 1), NO limpiamos nada.
				// Solo le avisamos que se ejecutó el comando.
				SendClientMessage(i, COLOR_VERDE, "[ADMIN] Se ha realizado una limpieza de chat global (Tu historial se mantiene).");
			}
		}
	}
	return 1;
}

// Comando /darchaleco [id] [cantidad]
CMD:darchaleco(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, cantidad;
	if(sscanf(params, "ud", targetid, cantidad)) return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darchaleco [id] [cantidad (1-100)]");

	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");
	if(cantidad < 1 || cantidad > 100) return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe estar entre 1 y 100.");

	SetPlayerArmour(targetid, float(cantidad));

	new adminNombre[MAX_PLAYER_NAME], targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new mensaje[128];
	format(mensaje, sizeof(mensaje), "Admin %s te ha dado %d de chaleco.", adminNombre, cantidad);
	SendClientMessage(targetid, COLOR_VERDE, mensaje);

	format(mensaje, sizeof(mensaje), "Le has dado %d de chaleco a %s.", cantidad, targetNombre);
	SendClientMessage(playerid, COLOR_VERDE, mensaje);
	return 1;
}

// Comando /dararma [id] [idarma]
CMD:dararma(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, weaponid;
	if(sscanf(params, "ud", targetid, weaponid)) return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /dararma [id] [idarma]");

	if(!IsPlayerConnected(targetid)) return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");
	if(weaponid < 1 || weaponid > 46) return SendClientMessage(playerid, COLOR_ROJO, "ID de arma inválido (1-46).");

	GivePlayerWeapon(targetid, weaponid, 9999999);
	RegistrarArmaJugador(targetid, weaponid); // Registrar para armas visibles
	AgregarArmaSerializada(targetid, weaponid);
	GuardarArmasSerializadas(targetid);

	new adminNombre[MAX_PLAYER_NAME], targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new mensaje[128];
	format(mensaje, sizeof(mensaje), "Admin %s te ha dado el arma %s.", adminNombre, GetWeaponNameEx(weaponid));
	SendClientMessage(targetid, COLOR_VERDE, mensaje);

	format(mensaje, sizeof(mensaje), "Le has dado %s a %s.", GetWeaponNameEx(weaponid), targetNombre);
	SendClientMessage(playerid, COLOR_VERDE, mensaje);
	return 1;
}

// Comando /vehiculos - Menú de vehículos para admin
CMD:vehiculos(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	ShowPlayerDialog(playerid, 6500, DIALOG_STYLE_LIST, "{FF0000}Vehículos Admin",
		"Supercoches\nHelicópteros", "Seleccionar", "Cerrar");
	return 1;
}

// Comando /tp [id] [id_destino] - Teletransportar jugador a otro jugador (admin)
CMD:tp(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, destinoid;

	// Si solo se proporciona un ID, teletransportar ese jugador hacia mi
	if(sscanf(params, "uU(-1)", targetid, destinoid))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /tp [id] [id_destino] - Si no pones destino, viene a ti.");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_BLANCO, "Jugador no conectado.");

	// Si no se especificó destino, el destino es el admin que ejecuta el comando
	if(destinoid == -1) destinoid = playerid;

	if(!IsPlayerConnected(destinoid))
		return SendClientMessage(playerid, COLOR_BLANCO, "Jugador destino no conectado.");

	new Float:dx, Float:dy, Float:dz, dest_interior, dest_vw;
	GetPlayerPos(destinoid, dx, dy, dz);
	dest_interior = GetPlayerInterior(destinoid);
	dest_vw = GetPlayerVirtualWorld(destinoid);

	SetPlayerPos(targetid, dx + 1.0, dy, dz);
	SetPlayerInterior(targetid, dest_interior);
	SetPlayerVirtualWorld(targetid, dest_vw);

	new targetNombre[MAX_PLAYER_NAME], destinoNombre[MAX_PLAYER_NAME], msg[128];
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));
	GetPlayerName(destinoid, destinoNombre, sizeof(destinoNombre));

	format(msg, sizeof(msg), "Teletransportaste a %s hacia %s.", targetNombre, destinoNombre);
	SendClientMessage(playerid, COLOR_VERDE, msg);

	if(targetid != playerid)
	{
		format(msg, sizeof(msg), "Un administrador te ha teletransportado hacia %s.", destinoNombre);
		SendClientMessage(targetid, COLOR_VERDE, msg);
	}
	return 1;
}

// Comando /libertycity - Ir a Liberty City (ciudad secreta) - Solo admin
CMD:libertycity(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	// Coordenadas de Liberty City (ciudad secreta de SA-MP)
	SetPlayerPos(playerid, -716.85168, 495.82327, 1373.33679);
	SetPlayerInterior(playerid, 0);
	SetPlayerVirtualWorld(playerid, 0);
	SetCameraBehindPlayer(playerid);

	SendClientMessage(playerid, COLOR_VERDE, "Bienvenido a {FFFFFF}Liberty City{33FF33}, la ciudad secreta.");
	return 1;
}

// Comando /ls - Ir a Los Santos (admin)
CMD:ls(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0;

	SetPlayerPos(playerid, 1529.6, -1691.2, 13.5); // Frente a LSPD
	SetPlayerInterior(playerid, 0);
	SetPlayerVirtualWorld(playerid, 0);
	SetCameraBehindPlayer(playerid);

	SendClientMessage(playerid, COLOR_VERDE, "Teletransportado a {FFFFFF}Los Santos{33FF33}.");
	return 1;
}

// Comando /sf - Ir a San Fierro (admin)
CMD:sf(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0;

	SetPlayerPos(playerid, -1968.0, 137.5, 27.6); // Centro de San Fierro
	SetPlayerInterior(playerid, 0);
	SetPlayerVirtualWorld(playerid, 0);
	SetCameraBehindPlayer(playerid);

	SendClientMessage(playerid, COLOR_VERDE, "Teletransportado a {FFFFFF}San Fierro{33FF33}.");
	return 1;
}

// Comando /lv - Ir a Las Venturas (admin)
CMD:lv(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0;

	SetPlayerPos(playerid, 2027.0, 1008.0, 10.8); // Centro de Las Venturas (cerca del casino)
	SetPlayerInterior(playerid, 0);
	SetPlayerVirtualWorld(playerid, 0);
	SetCameraBehindPlayer(playerid);

	SendClientMessage(playerid, COLOR_VERDE, "Teletransportado a {FFFFFF}Las Venturas{33FF33}.");
	return 1;
}

// Comando /hora - Muestra fecha y hora del servidor
CMD:hora(playerid, params[])
{
	new year, month, day, hour, minute, second;
	getdate(year, month, day);
	gettime(hour, minute, second);

	new diasSemana[7][12] = {"Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"};
	new meses[12][12] = {"Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio", "Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"};

	// Calcular día de la semana (Algoritmo de Zeller simplificado)
	new a = (14 - month) / 12;
	new y = year - a;
	new m = month + 12 * a - 2;
	new diaSemana = (day + (31 * m / 12) + y + (y / 4) - (y / 100) + (y / 400)) % 7;

	new msg[128];
	format(msg, sizeof(msg), "Fecha: {FFFFFF}%s %d de %s de %d", diasSemana[diaSemana], day, meses[month-1], year);
	SendClientMessage(playerid, COLOR_VERDE, msg);

	format(msg, sizeof(msg), "Hora: {FFFFFF}%02d:%02d:%02d", hour, minute, second);
	SendClientMessage(playerid, COLOR_VERDE, msg);
	return 1;
}

// Comando /setskin [id] [skin_id] - Solo para admins
CMD:setskin(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, skinid;
	if(sscanf(params, "ud", targetid, skinid))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /setskin [id] [skin_id] (0-311)");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(skinid < 0 || skinid > 311)
		return SendClientMessage(playerid, COLOR_ROJO, "Skin inválido. Use un valor entre 0 y 311.");

	// Aplicar skin
	SetPlayerSkin(targetid, skinid);
	PlayerDatos[targetid][skin] = skinid;

	// Guardar en base de datos
	new targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new query[256];
	format(query, sizeof(query), "UPDATE usuarios SET skin = %d WHERE nombre_usuario = '%s'", skinid, targetNombre);
	mysql_tquery(dbHandle, query, "", "");

	new adminNombre[MAX_PLAYER_NAME], mensaje[128];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));

	format(mensaje, sizeof(mensaje), "Has cambiado la skin de %s a {33FF33}%d{FFFFFF}.", targetNombre, skinid);
	SendClientMessage(playerid, COLOR_BLANCO, mensaje);

	if(targetid != playerid)
	{
		format(mensaje, sizeof(mensaje), "El admin %s ha cambiado tu skin a {33FF33}%d{FFFFFF}.", adminNombre, skinid);
		SendClientMessage(targetid, COLOR_BLANCO, mensaje);
	}

	return 1;
}

// Comando /dartrabajo [id] [trabajo_id] - Solo para admins
// Trabajos: 0 = Desempleado, 1 = Policía
CMD:dartrabajo(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, trabajoid;
	if(sscanf(params, "ud", targetid, trabajoid))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /dartrabajo [id] [trabajo] (0=Desempleado, 1=Policía)");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(trabajoid < 0 || trabajoid > 1)
		return SendClientMessage(playerid, COLOR_ROJO, "Trabajo inválido. Use 0 (Desempleado) o 1 (Policía).");

	// Si le quitan el trabajo de policía, quitar uniforme y rango
	if(trabajoid == 0 && PlayerDatos[targetid][trabajo] == 1)
	{
		if(PlayerDatos[targetid][uniforme_policia])
		{
			PlayerDatos[targetid][uniforme_policia] = false;
			if(PlayerDatos[targetid][skin_civil] > 0)
			{
				SetPlayerSkin(targetid, PlayerDatos[targetid][skin_civil]);
			}
			SetPlayerColor(targetid, 0xFFFFFFFF);
		}
		PlayerDatos[targetid][rango_policia] = 0;
	}

	// Asignar trabajo
	PlayerDatos[targetid][trabajo] = trabajoid;

	// Actualizar marcadores del mapa (la policía ve a los buscados)
	ActualizarTodosMarcadores(targetid);

	// Asignar rango por defecto si es policía (Rango 1: Cadete)
	if(trabajoid == 1 && PlayerDatos[targetid][rango_policia] == 0)
	{
		PlayerDatos[targetid][rango_policia] = 1;
	}

	new targetNombre[MAX_PLAYER_NAME], adminNombre[MAX_PLAYER_NAME], mensaje[128];
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));

	new trabajoNombre[32];
	switch(trabajoid)
	{
		case 1: format(trabajoNombre, sizeof(trabajoNombre), "Policía");
		default: format(trabajoNombre, sizeof(trabajoNombre), "Desempleado");
	}

	format(mensaje, sizeof(mensaje), "Has asignado el trabajo {33FF33}%s{FFFFFF} a %s.", trabajoNombre, targetNombre);
	SendClientMessage(playerid, COLOR_BLANCO, mensaje);

	if(targetid != playerid)
	{
		format(mensaje, sizeof(mensaje), "El admin %s te ha asignado el trabajo: {33FF33}%s{FFFFFF}.", adminNombre, trabajoNombre);
		SendClientMessage(targetid, COLOR_BLANCO, mensaje);
	}

	return 1;
}

CMD:darrango(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, rangoid;
	if(sscanf(params, "ud", targetid, rangoid))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darrango [id] [rango 1-8]");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(PlayerDatos[targetid][trabajo] != 1)
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no es policía.");

	if(rangoid < 1 || rangoid > 8)
		return SendClientMessage(playerid, COLOR_ROJO, "Rango inválido. Use 1 (Cadete) a 8 (Comisario).");

	PlayerDatos[targetid][rango_policia] = rangoid;
	ActualizarLabelRol(targetid);

	new targetNombre[MAX_PLAYER_NAME], adminNombre[MAX_PLAYER_NAME], mensaje[128];
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));

	format(mensaje, sizeof(mensaje), "Has establecido el rango {3399FF}%d{FFFFFF} a %s.", rangoid, targetNombre);
	SendClientMessage(playerid, COLOR_BLANCO, mensaje);

	format(mensaje, sizeof(mensaje), "El admin %s ha establecido tu rango policial en {3399FF}%d{FFFFFF}.", adminNombre, rangoid);
	SendClientMessage(targetid, COLOR_BLANCO, mensaje);

	// Guardar en DB
	new query[128];
	mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET rango_policia = %d WHERE id = %d", rangoid, PlayerDatos[targetid][id]);
	mysql_tquery(dbHandle, query);

	return 1;
}

// Comando /placa - Muestra la placa del policía
CMD:placa(playerid, params[])
{
	// Si no es policía, comando desconocido
	if(PlayerDatos[playerid][trabajo] != 1) return 0;

	// Verificar que tenga uniforme puesto
	if(!PlayerDatos[playerid][uniforme_policia])
	{
		SendClientMessage(playerid, COLOR_ROJO, "Debes estar de servicio (con uniforme) para mostrar tu placa.");
		return 1;
	}

	// Obtener rango del policía
	new rango[32], division[16] = "";
	switch(PlayerDatos[playerid][rango_policia])
	{
		case 9: format(rango, sizeof(rango), "SWAT");
		case 8: format(rango, sizeof(rango), "Comisario");
		case 7: format(rango, sizeof(rango), "Inspector");
		case 6: format(rango, sizeof(rango), "Capitán");
		case 5: format(rango, sizeof(rango), "Teniente");
		case 4: format(rango, sizeof(rango), "Sargento");
		case 3: format(rango, sizeof(rango), "Cabo");
		case 2: format(rango, sizeof(rango), "Oficial");
		case 1: format(rango, sizeof(rango), "Cadete");
		default: format(rango, sizeof(rango), "Policía");
	}

	// Agregar división SWAT si corresponde (rango 9 o es_swat)
	if(PlayerDatos[playerid][es_swat] || PlayerDatos[playerid][rango_policia] == 9)
	{
		format(division, sizeof(division), " - SWAT");
	}

	new nombre[MAX_PLAYER_NAME], mensaje[256];
	GetPlayerName(playerid, nombre, sizeof(nombre));

	// Número de placa (si es 0, usar el ID del jugador + 1000)
	new numeroPlaca = PlayerDatos[playerid][placa_policia];
	if(numeroPlaca == 0) numeroPlaca = playerid + 1000;

	format(mensaje, sizeof(mensaje), "* %s muestra su placa: {3399FF}LSPD #%d{FFFFFF} - %s%s", nombre, numeroPlaca, rango, division);
	SendProximityMessage(playerid, 15.0, COLOR_MORADO, mensaje);
	return 1;
}

// Comando /darswat [id] - Teniente+ puede dar/quitar SWAT a un policía
CMD:darswat(playerid, params[])
{
	// Verificar que sea policía
	if(PlayerDatos[playerid][trabajo] != 1)
		return SendClientMessage(playerid, COLOR_ROJO, "Este comando es solo para policías.");

	// Verificar que sea Teniente o superior (rango >= 5) o admin
	if(PlayerDatos[playerid][rango_policia] < 5 && PlayerDatos[playerid][admin] != 1)
		return SendClientMessage(playerid, COLOR_ROJO, "Debes ser Teniente o superior para usar este comando.");

	new targetid;
	if(sscanf(params, "u", targetid))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darswat [id]");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	// Verificar que el objetivo sea policía
	if(PlayerDatos[targetid][trabajo] != 1)
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador debe ser policía para asignarle a la división SWAT.");

	// Verificar que tenga rango
	if(PlayerDatos[targetid][rango_policia] == 0)
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador debe tener un rango policial asignado primero.");

	new targetNombre[MAX_PLAYER_NAME], superiorNombre[MAX_PLAYER_NAME], mensaje[128];
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));
	GetPlayerName(playerid, superiorNombre, sizeof(superiorNombre));

	// Alternar estado SWAT
	if(PlayerDatos[targetid][es_swat])
	{
		// Quitar SWAT
		PlayerDatos[targetid][es_swat] = false;

		format(mensaje, sizeof(mensaje), "Has {FF3333}removido{FFFFFF} a %s de la división SWAT.", targetNombre);
		SendClientMessage(playerid, COLOR_BLANCO, mensaje);

		if(targetid != playerid)
		{
			new tipo[16];
			if(PlayerDatos[playerid][admin] == 1) format(tipo, sizeof(tipo), "admin");
			else format(tipo, sizeof(tipo), "superior");
			format(mensaje, sizeof(mensaje), "El %s %s te ha {FF3333}removido{FFFFFF} de la división SWAT.", tipo, superiorNombre);
			SendClientMessage(targetid, COLOR_BLANCO, mensaje);
		}
	}
	else
	{
		// Dar SWAT
		PlayerDatos[targetid][es_swat] = true;

		format(mensaje, sizeof(mensaje), "Has {33FF33}asignado{FFFFFF} a %s a la división SWAT.", targetNombre);
		SendClientMessage(playerid, COLOR_BLANCO, mensaje);

		if(targetid != playerid)
		{
			new tipo[16];
			if(PlayerDatos[playerid][admin] == 1) format(tipo, sizeof(tipo), "admin");
			else format(tipo, sizeof(tipo), "superior");
			format(mensaje, sizeof(mensaje), "El %s %s te ha {33FF33}asignado{FFFFFF} a la división SWAT. ¡Felicidades!", tipo, superiorNombre);
			SendClientMessage(targetid, COLOR_VERDE, mensaje);
		}
	}

	return 1;
}

// Comando /darplaca [id] [numero] - Admin asigna número de placa
CMD:darplaca(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0; // Comando desconocido para no-admins

	new targetid, numero;
	if(sscanf(params, "ud", targetid, numero))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darplaca [id] [número de placa]");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(PlayerDatos[targetid][trabajo] != 1)
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador debe ser policía.");

	if(numero < 1 || numero > 99999)
		return SendClientMessage(playerid, COLOR_ROJO, "El número de placa debe estar entre 1 y 99999.");

	PlayerDatos[targetid][placa_policia] = numero;

	new targetNombre[MAX_PLAYER_NAME], mensaje[128];
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	format(mensaje, sizeof(mensaje), "Has asignado la placa #{33FF33}%d{FFFFFF} a %s.", numero, targetNombre);
	SendClientMessage(playerid, COLOR_BLANCO, mensaje);

	if(targetid != playerid)
	{
		format(mensaje, sizeof(mensaje), "Se te ha asignado la placa policial #{33FF33}%d{FFFFFF}.", numero);
		SendClientMessage(targetid, COLOR_BLANCO, mensaje);
	}

	return 1;
}

// Comando /cargos [id] [cantidad 0-6] - Solo para Policías
// Otorga estrellas (wanted level) al jugador especificado
CMD:cargos(playerid, params[])
{
	// Verificar que sea policía
	if(PlayerDatos[playerid][trabajo] != 1)
		return SendClientMessage(playerid, COLOR_ROJO, "Este comando es solo para policías.");

	new targetid, cantidad;
	if(sscanf(params, "ud", targetid, cantidad))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /cargos [id] [cantidad 0-6] (0 para librar)");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(cantidad < 0 || cantidad > 6)
		return SendClientMessage(playerid, COLOR_ROJO, "La cantidad de cargos debe ser entre 0 y 6.");

	// Obtener nombres
	new policiaNombre[MAX_PLAYER_NAME], sospechoso[MAX_PLAYER_NAME];
	GetPlayerName(playerid, policiaNombre, sizeof(policiaNombre));
	GetPlayerName(targetid, sospechoso, sizeof(sospechoso));

	// Establecer nivel de búsqueda
	SetPlayerWantedLevel(targetid, cantidad);

	// Actualizar visibilidad en el mapa para la policía
	ActualizarMarcadorMapa(targetid);

	// Mensaje al policía
	new mensaje[144];
	if(cantidad == 0)
	{
		format(mensaje, sizeof(mensaje), "Has {33FF33}librado de cargos{FFFFFF} a %s.", sospechoso);
		SendClientMessage(playerid, COLOR_BLANCO, mensaje);

		// Mensaje al sospechoso
		format(mensaje, sizeof(mensaje), "El oficial %s te ha {33FF33}librado de todos los cargos{FFFFFF}. Ya no tienes nivel de búsqueda.", policiaNombre);
		SendClientMessage(targetid, COLOR_VERDE, mensaje);

		// Mensaje por radio policial
		new radioMsg[160];
		format(radioMsg, sizeof(radioMsg), "{3399FF}[RADIO POLICIA] {FFFFFF}Oficial %s reporta: %s ha sido {33FF33}librado de cargos{FFFFFF}.", policiaNombre, sospechoso);
		for(new i = 0; i < MAX_PLAYERS; i++)
		{
			if(IsPlayerConnected(i) && PlayerDatos[i][trabajo] == 1)
			{
				SendClientMessage(i, 0x3399FFFF, radioMsg);
			}
		}
	}
	else
	{
		format(mensaje, sizeof(mensaje), "Has colocado {FF0000}%d cargos{FFFFFF} a %s.", cantidad, sospechoso);
		SendClientMessage(playerid, COLOR_BLANCO, mensaje);

		// Mensaje al sospechoso
		format(mensaje, sizeof(mensaje), "El oficial %s te ha colocado {FF0000}%d cargos{FFFFFF}. Tienes nivel de búsqueda.", policiaNombre, cantidad);
		SendClientMessage(targetid, COLOR_ROJO, mensaje);

		// Mensaje por radio policial a todos los policías
		new radioMsg[160];
		format(radioMsg, sizeof(radioMsg), "{3399FF}[RADIO POLICIA] {FFFFFF}Oficial %s reporta: %s tiene {FF0000}%d cargos{FFFFFF}. Se busca.", policiaNombre, sospechoso, cantidad);

		// Enviar a todos los policías conectados
		for(new i = 0; i < MAX_PLAYERS; i++)
		{
			if(IsPlayerConnected(i) && PlayerDatos[i][trabajo] == 1)
			{
				SendClientMessage(i, 0x3399FFFF, radioMsg);
			}
		}
	}

	return 1;
}

// Comando /setadmin [id] [nivel] - Solo para Tato
CMD:setadmin(playerid, params[])
{
	new adminNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));

	if(strcmp(adminNombre, "Tato", true) != 0)
		return 0; // Comando desconocido para no-Tato

	new targetid, adminNivel;
	if(sscanf(params, "ud", targetid, adminNivel))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /setadmin [id] [nivel] (0=Usuario, 1=Administrador)");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(adminNivel < 0 || adminNivel > 1)
		return SendClientMessage(playerid, COLOR_ROJO, "Nivel inválido. Use 0 (Usuario) o 1 (Administrador).");

	PlayerDatos[targetid][admin] = adminNivel;

	new targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new mensaje[128];
	if(adminNivel == 1)
	{
		// Mensaje al admin que ejecutó el comando
		format(mensaje, sizeof(mensaje), "{FFFFFF}Has promovido a %s a {33FF33}Administrador{FFFFFF}.", targetNombre);
		SendClientMessage(playerid, COLOR_BLANCO, mensaje);

		// Mensaje al jugador promovido
		SendClientMessage(targetid, COLOR_VERDE, "Has sido promovido a {33FF33}Administrador{FFFFFF}!");

		// Notificar a todos los admins (excepto quien ejecutó)
		format(mensaje, sizeof(mensaje), "{FFFFFF}[ADMIN] %s promovió a %s a {33FF33}Administrador{FFFFFF}.", adminNombre, targetNombre);
		SendMessageToAdmins(COLOR_BLANCO, mensaje);
	}
	else
	{
		// Mensaje al admin que ejecutó el comando
		format(mensaje, sizeof(mensaje), "{FFFFFF}Has removido el {33FF33}Administrador{FFFFFF} a %s.", targetNombre);
		SendClientMessage(playerid, COLOR_BLANCO, mensaje);

		// Mensaje al jugador removido
		SendClientMessage(targetid, COLOR_ROJO, "Tu nivel de {33FF33}Administrador{FFFFFF} ha sido removido.");

		// Notificar a todos los admins
		format(mensaje, sizeof(mensaje), "{FFFFFF}[ADMIN] %s removió el {33FF33}Administrador{FFFFFF} a %s.", adminNombre, targetNombre);
		SendMessageToAdmins(COLOR_BLANCO, mensaje);
	}

	new query[256];
	format(query, sizeof(query), "UPDATE usuarios SET admin = %d WHERE nombre_usuario = '%s'", adminNivel, targetNombre);
	mysql_tquery(dbHandle, query, "", "");

	ActualizarLabelRol(targetid);
	return 1;
}

// ================= UTILIDADES =================
stock LimpiarChat(playerid)
{
	for(new i = 0; i < 50; i++) // Con 50 líneas suele bastar, 100 es seguro
	{
		SendClientMessage(playerid, 0xFFFFFFFF, " ");
	}
	return 1;
}

// ================= SISTEMA DE VENTAS =================

// Obtener el slot de un arma por su ID
stock GetWeaponSlot(weaponid)
{
	switch(weaponid)
	{
		case 0, 1: return 0; // Puño, Brass Knuckles
		case 2..9: return 1; // Melee
		case 22..24: return 2; // Pistolas
		case 25..27: return 3; // Escopetas
		case 28, 29, 32: return 4; // SMG
		case 30, 31: return 5; // Assault
		case 33, 34: return 6; // Rifles
		case 35..38: return 7; // Heavy
		case 16..18, 39: return 8; // Granadas/bombas
		case 41..43: return 9; // Spray/extintor
		case 10..15: return 10; // Dildos y flores
		case 44..46: return 11; // Gafas/paracaídas
		case 40: return 12; // Detonador
	}
	return -1;
}

// Función auxiliar para verificar si el jugador tiene un arma
stock TieneArma(playerid, weaponid)
{
	new slot = GetWeaponSlot(weaponid);
	if(slot == -1) return 0;

	new wid, ammo;
	GetPlayerWeaponData(playerid, slot, wid, ammo);
	if(wid == weaponid && wid > 0) return 1;

	// Búsqueda adicional por todos los slots (por si acaso)
	for(new i = 0; i <= 12; i++)
	{
		GetPlayerWeaponData(playerid, i, wid, ammo);
		if(wid == weaponid && wid > 0) return 1;
	}
	return 0;
}

// Función para quitar un arma específica al jugador
stock QuitarArmaJugador(playerid, weaponid)
{
	new weapons[13], ammos[13];

	// Guardar todas las armas actuales
	for(new i = 0; i <= 12; i++)
	{
		GetPlayerWeaponData(playerid, i, weapons[i], ammos[i]);
	}

	// Resetear y dar todas menos la que queremos quitar
	ResetPlayerWeapons(playerid);

	for(new i = 0; i <= 12; i++)
	{
		if(weapons[i] != weaponid && weapons[i] > 0)
		{
			GivePlayerWeapon(playerid, weapons[i], 9999999);
		}
	}

	// Quitar del sistema de armas visibles
	QuitarArmaSlotJugador(playerid, weaponid);

	// Quitar del string serializado y guardar en BD
	QuitarArmaSerializada(playerid, weaponid);
	GuardarArmasSerializadas(playerid);
	return 1;
}

// Limpiar oferta de un jugador
stock LimpiarOferta(playerid)
{
	OfertaTipo[playerid] = OFERTA_NINGUNA;
	OfertaItem[playerid] = 0;
	OfertaPrecio[playerid] = 0;
	OfertaVendedor[playerid] = INVALID_PLAYER_ID;
	OfertaCantidad[playerid] = 0;
	OfertaTiempo[playerid] = 0;
	return 1;
}

// Verificar si la oferta ha expirado
stock OfertaExpirada(playerid)
{
	if(OfertaTipo[playerid] == OFERTA_NINGUNA) return 0;
	if(gettime() - OfertaTiempo[playerid] > TIEMPO_EXPIRACION_OFERTA)
	{
		// Notificar al vendedor si está conectado
		new vendedor = OfertaVendedor[playerid];
		if(IsPlayerConnected(vendedor))
		{
			new compradorNombre[MAX_PLAYER_NAME];
			GetPlayerName(playerid, compradorNombre, sizeof(compradorNombre));
			new msg[128];
			format(msg, sizeof(msg), "{FF6600}Tu oferta a %s ha expirado (30 segundos).", compradorNombre);
			SendClientMessage(vendedor, COLOR_BLANCO, msg);
		}
		LimpiarOferta(playerid);
		return 1;
	}
	return 0;
}

// Obtener ID de arma por nombre
stock GetWeaponIDByName(const nombre[])
{
	// Pistolas
	if(strcmp(nombre, "9mm", true) == 0 || strcmp(nombre, "pistola", true) == 0) return 22;
	if(strcmp(nombre, "9mm-silenciada", true) == 0 || strcmp(nombre, "silenciada", true) == 0) return 23;
	if(strcmp(nombre, "desert-eagle", true) == 0 || strcmp(nombre, "deagle", true) == 0 || strcmp(nombre, "eagle", true) == 0) return 24;

	// Escopetas
	if(strcmp(nombre, "escopeta", true) == 0 || strcmp(nombre, "shotgun", true) == 0) return 25;
	if(strcmp(nombre, "recortada", true) == 0 || strcmp(nombre, "sawnoff", true) == 0) return 26;
	if(strcmp(nombre, "escopeta-combate", true) == 0 || strcmp(nombre, "combat-shotgun", true) == 0 || strcmp(nombre, "spas", true) == 0) return 27;

	// SMG
	if(strcmp(nombre, "micro-smg", true) == 0 || strcmp(nombre, "uzi", true) == 0 || strcmp(nombre, "micro", true) == 0) return 28;
	if(strcmp(nombre, "mp5", true) == 0) return 29;
	if(strcmp(nombre, "tec-9", true) == 0 || strcmp(nombre, "tec9", true) == 0 || strcmp(nombre, "tec", true) == 0) return 32;

	// Assault
	if(strcmp(nombre, "ak-47", true) == 0 || strcmp(nombre, "ak47", true) == 0 || strcmp(nombre, "ak", true) == 0) return 30;
	if(strcmp(nombre, "m4", true) == 0 || strcmp(nombre, "m4a1", true) == 0) return 31;

	// Rifles
	if(strcmp(nombre, "rifle", true) == 0 || strcmp(nombre, "country", true) == 0) return 33;
	if(strcmp(nombre, "sniper", true) == 0 || strcmp(nombre, "francotirador", true) == 0) return 34;

	// Melee
	if(strcmp(nombre, "cuchillo", true) == 0 || strcmp(nombre, "knife", true) == 0) return 4;
	if(strcmp(nombre, "bate", true) == 0 || strcmp(nombre, "bat", true) == 0) return 5;
	if(strcmp(nombre, "katana", true) == 0 || strcmp(nombre, "espada", true) == 0) return 8;

	return 0; // Arma no encontrada
}

// Comando /tirar - Tirar un arma
CMD:tirar(playerid, params[])
{
	new item[32];

	if(sscanf(params, "s[32]", item))
	{
		SendClientMessage(playerid, COLOR_BLANCO, "Uso: /tirar [arma]");
		SendClientMessage(playerid, COLOR_BLANCO, "{AAAAAA}Armas:{FFFFFF} 9mm, silenciada, deagle, escopeta, recortada, spas");
		SendClientMessage(playerid, COLOR_BLANCO, "{AAAAAA}Armas:{FFFFFF} uzi, mp5, ak, m4, tec, rifle, sniper, cuchillo, bate, katana");
		return 1;
	}

	new weaponid = GetWeaponIDByName(item);
	if(weaponid == 0)
		return SendClientMessage(playerid, COLOR_ROJO, "Arma no reconocida. Usa /tirar para ver la lista.");

	if(!TieneArma(playerid, weaponid))
		return SendClientMessage(playerid, COLOR_ROJO, "No tienes esa arma.");

	// Quitar el arma
	QuitarArmaJugador(playerid, weaponid);

	// Mensaje
	new msg[128], nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	format(msg, sizeof(msg), "Has tirado tu %s.", GetWeaponNameEx(weaponid));
	SendClientMessage(playerid, COLOR_BLANCO, msg);

	// Mensaje roleplay
	format(msg, sizeof(msg), "* %s tira un arma al suelo.", nombre);
	SendProximityMessage(playerid, 15.0, 0xC2A2DAFF, msg);

	return 1;
}

// Comando /vender
CMD:vender(playerid, params[])
{
	new item[32], targetid, precio, cantidad;

	// Bloquear venta de armas para policías
	if(PlayerDatos[playerid][trabajo] == 1)
	{
		return SendClientMessage(playerid, COLOR_ROJO, "No puedes usar este comando siendo policía.");
	}

	// Si no hay parámetros, mostrar ayuda
	if(isnull(params))
	{
		SendClientMessage(playerid, COLOR_BLANCO, "{33FF33}=== SISTEMA DE VENTAS ==={FFFFFF}");
		SendClientMessage(playerid, COLOR_BLANCO, "Uso: /vender (item) (id) (precio)");
		SendClientMessage(playerid, COLOR_BLANCO, "{AAAAAA}Items disponibles:{FFFFFF}");
		SendClientMessage(playerid, COLOR_BLANCO, "  {33FF33}Armas:{FFFFFF} 9mm, 9mm-silenciada, desert-eagle, escopeta, recortada");
		SendClientMessage(playerid, COLOR_BLANCO, "  {33FF33}Armas:{FFFFFF} escopeta-combate, micro-smg, mp5, ak-47, m4, tec-9");
		SendClientMessage(playerid, COLOR_BLANCO, "  {33FF33}Armas:{FFFFFF} rifle, sniper, cuchillo, bate, katana");
		SendClientMessage(playerid, COLOR_BLANCO, "  {33FF33}Drogas:{FFFFFF} crack (uso: /vender crack [id] [cantidad] [precio])");
		SendClientMessage(playerid, COLOR_BLANCO, "  {33FF33}Otros:{FFFFFF} medicamentos (uso: /vender medicamentos [id] [cantidad] [precio])");
		SendClientMessage(playerid, COLOR_BLANCO, "{AAAAAA}Ejemplo:{FFFFFF} /vender escopeta 1 2500");
		return 1;
	}

	// Verificar si es crack (tiene 4 parámetros)
	if(sscanf(params, "s[32]ddd", item, targetid, cantidad, precio) == 0)
	{
		if(strcmp(item, "crack", true) == 0)
		{
			// Validaciones
			if(targetid == playerid)
				return SendClientMessage(playerid, COLOR_ROJO, "No puedes venderte a ti mismo.");

			if(!IsPlayerConnected(targetid))
				return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

			new Float:px, Float:py, Float:pz;
			GetPlayerPos(targetid, px, py, pz);
			if(!IsPlayerInRangeOfPoint(playerid, 5.0, px, py, pz))
				return SendClientMessage(playerid, COLOR_ROJO, "El jugador está muy lejos (máximo 5 metros).");

			if(cantidad <= 0)
				return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe ser mayor a 0.");

			if(precio <= 0)
				return SendClientMessage(playerid, COLOR_ROJO, "El precio debe ser mayor a 0.");

			if(PlayerDatos[playerid][crack] < cantidad)
				return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente crack para vender.");

			if(precio > cantidad * 500)
				return SendClientMessage(playerid, COLOR_ROJO, "No puedes vender a más de $500 por gramo de crack.");

			// Crear oferta
			OfertaTipo[targetid] = OFERTA_CRACK;
			OfertaItem[targetid] = 0;
			OfertaCantidad[targetid] = cantidad;
			OfertaPrecio[targetid] = precio;
			OfertaVendedor[targetid] = playerid;
			OfertaTiempo[targetid] = gettime();

			// Mensajes
			new vendedorNombre[MAX_PLAYER_NAME], compradorNombre[MAX_PLAYER_NAME];
			GetPlayerName(playerid, vendedorNombre, sizeof(vendedorNombre));
			GetPlayerName(targetid, compradorNombre, sizeof(compradorNombre));

			new msg[256];
			format(msg, sizeof(msg), "{FFFFFF}Le has ofrecido {33FF33}%dg de crack{FFFFFF} a %s por {33FF33}$%d{FFFFFF}.", cantidad, compradorNombre, precio);
			SendClientMessage(playerid, COLOR_BLANCO, msg);

			format(msg, sizeof(msg), "{33FF33}%s{FFFFFF} te ofrece {33FF33}%dg de crack{FFFFFF} por {33FF33}$%d{FFFFFF}.", vendedorNombre, cantidad, precio);
			SendClientMessage(targetid, COLOR_BLANCO, msg);
			SendClientMessage(targetid, COLOR_BLANCO, "{AAAAAA}Usa {33FF33}/aceptar crack{AAAAAA} para aceptar. {FF6600}(Expira en 30 seg)");

			return 1;
		}

		// Vender medicamentos
		if(strcmp(item, "medicamentos", true) == 0 || strcmp(item, "medicamento", true) == 0)
		{
			// Validaciones
			if(targetid == playerid)
				return SendClientMessage(playerid, COLOR_ROJO, "No puedes venderte a ti mismo.");

			if(!IsPlayerConnected(targetid))
				return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

			new Float:px, Float:py, Float:pz;
			GetPlayerPos(targetid, px, py, pz);
			if(!IsPlayerInRangeOfPoint(playerid, 5.0, px, py, pz))
				return SendClientMessage(playerid, COLOR_ROJO, "El jugador está muy lejos (máximo 5 metros).");

			if(cantidad <= 0)
				return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe ser mayor a 0.");

			if(precio <= 0)
				return SendClientMessage(playerid, COLOR_ROJO, "El precio debe ser mayor a 0.");

			if(PlayerDatos[playerid][medicamentos] < cantidad)
				return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficientes medicamentos para vender.");

			if(precio > cantidad * 300)
				return SendClientMessage(playerid, COLOR_ROJO, "No puedes vender a más de $300 por medicamento.");

			// Crear oferta
			OfertaTipo[targetid] = OFERTA_MEDICAMENTOS;
			OfertaItem[targetid] = 0;
			OfertaCantidad[targetid] = cantidad;
			OfertaPrecio[targetid] = precio;
			OfertaVendedor[targetid] = playerid;
			OfertaTiempo[targetid] = gettime();

			// Mensajes
			new vendedorNombre[MAX_PLAYER_NAME], compradorNombre[MAX_PLAYER_NAME];
			GetPlayerName(playerid, vendedorNombre, sizeof(vendedorNombre));
			GetPlayerName(targetid, compradorNombre, sizeof(compradorNombre));

			new msg[256];
			format(msg, sizeof(msg), "{FFFFFF}Le has ofrecido {33FF33}%d medicamento(s){FFFFFF} a %s por {33FF33}$%d{FFFFFF}.", cantidad, compradorNombre, precio);
			SendClientMessage(playerid, COLOR_BLANCO, msg);

			format(msg, sizeof(msg), "{33FF33}%s{FFFFFF} te ofrece {33FF33}%d medicamento(s){FFFFFF} por {33FF33}$%d{FFFFFF}.", vendedorNombre, cantidad, precio);
			SendClientMessage(targetid, COLOR_BLANCO, msg);
			SendClientMessage(targetid, COLOR_BLANCO, "{AAAAAA}Usa {33FF33}/aceptar medicamentos{AAAAAA} para aceptar. {FF6600}(Expira en 30 seg)");

			return 1;
		}
	}

	// Verificar si es un arma (3 parámetros)
	if(sscanf(params, "s[32]dd", item, targetid, precio))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /vender [item] [id] [precio] - Escribe /vender para ver items disponibles.");

	// Verificar que no sea crack ni medicamentos (ya se procesó arriba)
	if(strcmp(item, "crack", true) == 0)
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso para crack: /vender crack [id] [cantidad] [precio]");

	if(strcmp(item, "medicamentos", true) == 0 || strcmp(item, "medicamento", true) == 0)
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso para medicamentos: /vender medicamentos [id] [cantidad] [precio]");

	// Obtener ID del arma
	new weaponid = GetWeaponIDByName(item);
	if(weaponid == 0)
		return SendClientMessage(playerid, COLOR_ROJO, "Item no reconocido. Usa /vender para ver items disponibles.");

	// Validaciones
	if(targetid == playerid)
		return SendClientMessage(playerid, COLOR_ROJO, "No puedes venderte a ti mismo.");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	new Float:px, Float:py, Float:pz;
	GetPlayerPos(targetid, px, py, pz);
	if(!IsPlayerInRangeOfPoint(playerid, 5.0, px, py, pz))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador está muy lejos (máximo 5 metros).");

	if(!TieneArma(playerid, weaponid))
		return SendClientMessage(playerid, COLOR_ROJO, "No tienes esta arma para vender.");

	if(precio <= 0)
		return SendClientMessage(playerid, COLOR_ROJO, "El precio debe ser mayor a 0.");

	if(precio > 60000)
		return SendClientMessage(playerid, COLOR_ROJO, "No puedes vender un arma por más de $60,000.");

	// Crear oferta
	OfertaTipo[targetid] = OFERTA_ARMA;
	OfertaItem[targetid] = weaponid;
	OfertaPrecio[targetid] = precio;
	OfertaVendedor[targetid] = playerid;
	OfertaCantidad[targetid] = 0;
	OfertaTiempo[targetid] = gettime();

	// Mensajes
	new vendedorNombre[MAX_PLAYER_NAME], compradorNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, vendedorNombre, sizeof(vendedorNombre));
	GetPlayerName(targetid, compradorNombre, sizeof(compradorNombre));

	new msg[256];
	format(msg, sizeof(msg), "{FFFFFF}Le has ofrecido {33FF33}%s{FFFFFF} a %s por {33FF33}$%d{FFFFFF}.", GetWeaponNameEx(weaponid), compradorNombre, precio);
	SendClientMessage(playerid, COLOR_BLANCO, msg);

	format(msg, sizeof(msg), "{33FF33}%s{FFFFFF} te ofrece {33FF33}%s{FFFFFF} por {33FF33}$%d{FFFFFF}.", vendedorNombre, GetWeaponNameEx(weaponid), precio);
	SendClientMessage(targetid, COLOR_BLANCO, msg);
	SendClientMessage(targetid, COLOR_BLANCO, "{AAAAAA}Usa {33FF33}/aceptar arma{AAAAAA} para aceptar. {FF6600}(Expira en 30 seg)");

	return 1;
}

// Comando /aceptar
CMD:aceptar(playerid, params[])
{
	new item[32];

	if(isnull(params))
	{
		SendClientMessage(playerid, COLOR_BLANCO, "Uso: /aceptar [arma/crack/medicamentos]");
		return 1;
	}

	if(sscanf(params, "s[32]", item))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /aceptar [arma/crack/medicamentos]");

	// Aceptar arma
	if(strcmp(item, "arma", true) == 0)
	{
		if(OfertaTipo[playerid] != OFERTA_ARMA)
			return SendClientMessage(playerid, COLOR_ROJO, "Nadie te ha ofrecido un arma.");

		if(OfertaExpirada(playerid))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "La oferta ha expirado.");
		}

		new vendedor = OfertaVendedor[playerid];

		if(!IsPlayerConnected(vendedor))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor ya no está conectado.");
		}

		new Float:px, Float:py, Float:pz;
		GetPlayerPos(vendedor, px, py, pz);
		if(!IsPlayerInRangeOfPoint(playerid, 5.0, px, py, pz))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor está muy lejos.");
		}

		if(!TieneArma(vendedor, OfertaItem[playerid]))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor ya no tiene el arma.");
		}

		if(GetPlayerMoney(playerid) < OfertaPrecio[playerid])
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente dinero.");
		}

		// Realizar transacción
		new weaponid = OfertaItem[playerid];
		new precio = OfertaPrecio[playerid];

		// Quitar arma al vendedor
		QuitarArmaJugador(vendedor, weaponid);

		// Dar arma al comprador
		GivePlayerWeapon(playerid, weaponid, 9999999);
		RegistrarArmaJugador(playerid, weaponid);
		// CRITICAL: si se desconecta inmediatamente, GetPlayerWeaponData puede no reflejar el arma aún.
		// Por eso actualizamos el string serializado y lo persistimos por nombre.
		AgregarArmaSerializada(playerid, weaponid);
		GuardarArmasSerializadas(playerid);

		// Transferir dinero
		GivePlayerMoney(playerid, -precio);
		GivePlayerMoney(vendedor, precio);

		// Mensajes
		new vendedorNombre[MAX_PLAYER_NAME], compradorNombre[MAX_PLAYER_NAME];
		GetPlayerName(vendedor, vendedorNombre, sizeof(vendedorNombre));
		GetPlayerName(playerid, compradorNombre, sizeof(compradorNombre));

		new msg[256];
		format(msg, sizeof(msg), "{33FF33}%s{FFFFFF} te compró {33FF33}%s{FFFFFF} por {33FF33}$%d{FFFFFF}.", compradorNombre, GetWeaponNameEx(weaponid), precio);
		SendClientMessage(vendedor, COLOR_BLANCO, msg);

		format(msg, sizeof(msg), "{FFFFFF}Compraste {33FF33}%s{FFFFFF} a {33FF33}%s{FFFFFF} por {33FF33}$%d{FFFFFF}.", GetWeaponNameEx(weaponid), vendedorNombre, precio);
		SendClientMessage(playerid, COLOR_BLANCO, msg);

		// Mensaje de acción
		format(msg, sizeof(msg), "* %s recibe el arma de %s.", compradorNombre, vendedorNombre);
		SendProximityMessage(playerid, 15.0, 0xC2A2DAFF, msg);

		LimpiarOferta(playerid);
		return 1;
	}

	// Aceptar crack
	if(strcmp(item, "crack", true) == 0)
	{
		if(OfertaTipo[playerid] != OFERTA_CRACK)
			return SendClientMessage(playerid, COLOR_ROJO, "Nadie te ha ofrecido crack.");

		if(OfertaExpirada(playerid))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "La oferta ha expirado.");
		}

		new vendedor = OfertaVendedor[playerid];

		if(!IsPlayerConnected(vendedor))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor ya no está conectado.");
		}

		new Float:px, Float:py, Float:pz;
		GetPlayerPos(vendedor, px, py, pz);
		if(!IsPlayerInRangeOfPoint(playerid, 5.0, px, py, pz))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor está muy lejos.");
		}

		if(PlayerDatos[vendedor][crack] < OfertaCantidad[playerid])
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor ya no tiene suficiente crack.");
		}

		if(GetPlayerMoney(playerid) < OfertaPrecio[playerid])
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente dinero.");
		}

		// Realizar transacción
		new cantidad = OfertaCantidad[playerid];
		new precio = OfertaPrecio[playerid];

		// Transferir crack
		PlayerDatos[vendedor][crack] -= cantidad;
		PlayerDatos[playerid][crack] += cantidad;

		// Transferir dinero
		GivePlayerMoney(playerid, -precio);
		GivePlayerMoney(vendedor, precio);

		// Mensajes
		new vendedorNombre[MAX_PLAYER_NAME], compradorNombre[MAX_PLAYER_NAME];
		GetPlayerName(vendedor, vendedorNombre, sizeof(vendedorNombre));
		GetPlayerName(playerid, compradorNombre, sizeof(compradorNombre));

		new msg[256];
		format(msg, sizeof(msg), "{33FF33}%s{FFFFFF} te compró {33FF33}%dg de crack{FFFFFF} por {33FF33}$%d{FFFFFF}.", compradorNombre, cantidad, precio);
		SendClientMessage(vendedor, COLOR_BLANCO, msg);

		format(msg, sizeof(msg), "{FFFFFF}Compraste {33FF33}%dg de crack{FFFFFF} a {33FF33}%s{FFFFFF} por {33FF33}$%d{FFFFFF}.", cantidad, vendedorNombre, precio);
		SendClientMessage(playerid, COLOR_BLANCO, msg);

		// Mensaje de acción
		format(msg, sizeof(msg), "* %s recibe algo de %s.", compradorNombre, vendedorNombre);
		SendProximityMessage(playerid, 15.0, 0xC2A2DAFF, msg);

		LimpiarOferta(playerid);
		return 1;
	}

	// Aceptar medicamentos
	if(strcmp(item, "medicamentos", true) == 0 || strcmp(item, "medicamento", true) == 0)
	{
		if(OfertaTipo[playerid] != OFERTA_MEDICAMENTOS)
			return SendClientMessage(playerid, COLOR_ROJO, "Nadie te ha ofrecido medicamentos.");

		if(OfertaExpirada(playerid))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "La oferta ha expirado.");
		}

		new vendedor = OfertaVendedor[playerid];

		if(!IsPlayerConnected(vendedor))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor ya no está conectado.");
		}

		new Float:px, Float:py, Float:pz;
		GetPlayerPos(vendedor, px, py, pz);
		if(!IsPlayerInRangeOfPoint(playerid, 5.0, px, py, pz))
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor está muy lejos.");
		}

		if(PlayerDatos[vendedor][medicamentos] < OfertaCantidad[playerid])
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "El vendedor ya no tiene suficientes medicamentos.");
		}

		if(GetPlayerMoney(playerid) < OfertaPrecio[playerid])
		{
			LimpiarOferta(playerid);
			return SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente dinero.");
		}

		// Realizar transacción
		new cantidad = OfertaCantidad[playerid];
		new precio = OfertaPrecio[playerid];

		// Transferir medicamentos
		PlayerDatos[vendedor][medicamentos] -= cantidad;
		PlayerDatos[playerid][medicamentos] += cantidad;

		// Transferir dinero
		GivePlayerMoney(playerid, -precio);
		GivePlayerMoney(vendedor, precio);

		// Mensajes
		new vendedorNombre[MAX_PLAYER_NAME], compradorNombre[MAX_PLAYER_NAME];
		GetPlayerName(vendedor, vendedorNombre, sizeof(vendedorNombre));
		GetPlayerName(playerid, compradorNombre, sizeof(compradorNombre));

		new msg[256];
		format(msg, sizeof(msg), "{33FF33}%s{FFFFFF} te compró {33FF33}%d medicamento(s){FFFFFF} por {33FF33}$%d{FFFFFF}.", compradorNombre, cantidad, precio);
		SendClientMessage(vendedor, COLOR_BLANCO, msg);

		format(msg, sizeof(msg), "{FFFFFF}Compraste {33FF33}%d medicamento(s){FFFFFF} a {33FF33}%s{FFFFFF} por {33FF33}$%d{FFFFFF}.", cantidad, vendedorNombre, precio);
		SendClientMessage(playerid, COLOR_BLANCO, msg);

		// Mensaje de acción
		format(msg, sizeof(msg), "* %s recibe algo de %s.", compradorNombre, vendedorNombre);
		SendProximityMessage(playerid, 15.0, 0xC2A2DAFF, msg);

		LimpiarOferta(playerid);
		return 1;
	}

	SendClientMessage(playerid, COLOR_BLANCO, "Uso: /aceptar [arma/crack/medicamentos]");
	return 1;
}

// Comando /rechazar - para rechazar una oferta
CMD:rechazar(playerid, params[])
{
	if(OfertaTipo[playerid] == OFERTA_NINGUNA)
		return SendClientMessage(playerid, COLOR_ROJO, "No tienes ninguna oferta pendiente.");

	new vendedor = OfertaVendedor[playerid];

	if(IsPlayerConnected(vendedor))
	{
		new compradorNombre[MAX_PLAYER_NAME];
		GetPlayerName(playerid, compradorNombre, sizeof(compradorNombre));

		new msg[128];
		format(msg, sizeof(msg), "{FF0000}%s{FFFFFF} ha rechazado tu oferta.", compradorNombre);
		SendClientMessage(vendedor, COLOR_BLANCO, msg);
	}

	SendClientMessage(playerid, COLOR_BLANCO, "Has rechazado la oferta.");
	LimpiarOferta(playerid);
	return 1;
}

// Comando /darcrack [id] [cantidad] - Solo admin
CMD:darcrack(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0;

	new targetid, cantidad;
	if(sscanf(params, "ud", targetid, cantidad))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darcrack [id] [cantidad]");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(cantidad <= 0)
		return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe ser mayor a 0.");

	PlayerDatos[targetid][crack] += cantidad;

	new adminNombre[MAX_PLAYER_NAME], targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new msg[128];
	format(msg, sizeof(msg), "Admin %s te ha dado %dg de crack.", adminNombre, cantidad);
	SendClientMessage(targetid, COLOR_VERDE, msg);

	format(msg, sizeof(msg), "Le has dado %dg de crack a %s.", cantidad, targetNombre);
	SendClientMessage(playerid, COLOR_VERDE, msg);

	return 1;
}

// Comando /darmedicamentos - Dar medicamentos a un jugador (Admin)
CMD:darmedicamentos(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0;

	new targetid, cantidad;
	if(sscanf(params, "ud", targetid, cantidad))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /darmedicamentos [id] [cantidad]");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(cantidad <= 0)
		return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe ser mayor a 0.");

	PlayerDatos[targetid][medicamentos] += cantidad;

	new adminNombre[MAX_PLAYER_NAME], targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new msg[128];
	format(msg, sizeof(msg), "Admin %s te ha dado %d medicamento(s).", adminNombre, cantidad);
	SendClientMessage(targetid, COLOR_VERDE, msg);

	format(msg, sizeof(msg), "Le has dado %d medicamento(s) a %s.", cantidad, targetNombre);
	SendClientMessage(playerid, COLOR_VERDE, msg);

	return 1;
}

CMD:setcash(playerid, params[])
{
	if(PlayerDatos[playerid][admin] != 1) return 0;

	new targetid, cantidad;
	if(sscanf(params, "ud", targetid, cantidad))
		return SendClientMessage(playerid, COLOR_BLANCO, "Uso: /setcash [id] [cantidad]");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está conectado.");

	if(cantidad < 0)
		return SendClientMessage(playerid, COLOR_ROJO, "La cantidad no puede ser negativa.");

	// Resetear dinero y dar la cantidad especificada
	ResetPlayerMoney(targetid);
	GivePlayerMoney(targetid, cantidad);

	new adminNombre[MAX_PLAYER_NAME], targetNombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, adminNombre, sizeof(adminNombre));
	GetPlayerName(targetid, targetNombre, sizeof(targetNombre));

	new msg[128];
	format(msg, sizeof(msg), "Admin %s te ha seteado %d de dinero.", adminNombre, cantidad);
	SendClientMessage(targetid, COLOR_VERDE, msg);

	format(msg, sizeof(msg), "Le has seteado %d de dinero a %s.", cantidad, targetNombre);
	SendClientMessage(playerid, COLOR_VERDE, msg);

	return 1;
}

// Comando /micrack - Ver tu cantidad de crack
CMD:micrack(playerid, params[])
{
	new msg[64];
	format(msg, sizeof(msg), "Tienes {33FF33}%dg{FFFFFF} de crack.", PlayerDatos[playerid][crack]);
	SendClientMessage(playerid, COLOR_BLANCO, msg);
	return 1;
}

// Comando /consumir - Consumir items para recuperar HP/Chaleco
CMD:consumir(playerid, params[])
{
	new tipo[32], cantidad;

	if(sscanf(params, "s[32]i", tipo, cantidad))
	{
		SendClientMessage(playerid, COLOR_BLANCO, "Uso: /consumir [crack/medicamentos] [cantidad]");
		SendClientMessage(playerid, COLOR_BLANCO, "{AAAAAA}Crack: +10 chaleco por gramo | Medicamentos: +10 HP por unidad");
		return 1;
	}

	if(cantidad < 1)
		return SendClientMessage(playerid, COLOR_ROJO, "La cantidad debe ser mayor a 0.");

	// Consumir crack (da chaleco)
	if(strcmp(tipo, "crack", true) == 0)
	{
		new Float:chalecoActual;
		GetPlayerArmour(playerid, chalecoActual);

		if(chalecoActual >= 100.0)
			return SendClientMessage(playerid, COLOR_ROJO, "Ya tienes el chaleco al máximo.");

		if(PlayerDatos[playerid][crack] < cantidad)
		{
			new msg[128];
			format(msg, sizeof(msg), "No tienes suficiente crack. Tienes {33FF33}%dg{FFFFFF}.", PlayerDatos[playerid][crack]);
			return SendClientMessage(playerid, COLOR_ROJO, msg);
		}

		// Calcular chaleco a dar (10 por gramo, máximo hasta 100)
		new Float:chalecoADar = float(cantidad * 10);
		new Float:nuevoChaleco = chalecoActual + chalecoADar;

		if(nuevoChaleco > 100.0)
			nuevoChaleco = 100.0;

		new Float:chalecoRecuperado = nuevoChaleco - chalecoActual;
		new gramosUsados = floatround(chalecoRecuperado / 10.0, floatround_ceil);

		if(gramosUsados < 1) gramosUsados = 1;
		if(gramosUsados > cantidad) gramosUsados = cantidad;

		// Quitar crack y dar chaleco
		PlayerDatos[playerid][crack] -= gramosUsados;
		SetPlayerArmour(playerid, nuevoChaleco);

		// Guardar en base de datos
		new query[256], nombre_jugador[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre_jugador, sizeof(nombre_jugador));
		format(query, sizeof(query), "UPDATE usuarios SET crack = %d WHERE nombre_usuario = '%s'", PlayerDatos[playerid][crack], nombre_jugador);
		mysql_query(dbHandle, query);

		// Mensajes
		new msg[128];
		format(msg, sizeof(msg), "Usaste {33FF33}%dg{FFFFFF} de crack y recuperaste {33FF33}%.0f chaleco{FFFFFF}. Te quedan {33FF33}%dg{FFFFFF}.", gramosUsados, chalecoRecuperado, PlayerDatos[playerid][crack]);
		SendClientMessage(playerid, COLOR_BLANCO, msg);

		// Mensaje roleplay
		new nombre[MAX_PLAYER_NAME], msgRP[128];
		GetPlayerName(playerid, nombre, sizeof(nombre));
		format(msgRP, sizeof(msgRP), "* %s consume una sustancia.", nombre);
		SendProximityMessage(playerid, 10.0, 0xC2A2DAFF, msgRP);

		return 1;
	}

	// Consumir medicamentos (da HP)
	if(strcmp(tipo, "medicamentos", true) == 0 || strcmp(tipo, "medicamento", true) == 0)
	{
		new Float:vidaActual;
		GetPlayerHealth(playerid, vidaActual);

		if(vidaActual >= 100.0)
			return SendClientMessage(playerid, COLOR_ROJO, "Ya tienes la vida al máximo.");

		if(PlayerDatos[playerid][medicamentos] < cantidad)
		{
			new msg[128];
			format(msg, sizeof(msg), "No tienes suficientes medicamentos. Tienes {33FF33}%d{FFFFFF}.", PlayerDatos[playerid][medicamentos]);
			return SendClientMessage(playerid, COLOR_ROJO, msg);
		}

		// Calcular HP a dar (10 por medicamento, máximo hasta 100)
		new Float:hpADar = float(cantidad * 10);
		new Float:nuevaVida = vidaActual + hpADar;

		if(nuevaVida > 100.0)
			nuevaVida = 100.0;

		new Float:hpRecuperado = nuevaVida - vidaActual;
		new medsUsados = floatround(hpRecuperado / 10.0, floatround_ceil);

		if(medsUsados < 1) medsUsados = 1;
		if(medsUsados > cantidad) medsUsados = cantidad;

		// Quitar medicamentos y dar vida
		PlayerDatos[playerid][medicamentos] -= medsUsados;
		SetPlayerHealth(playerid, nuevaVida);

		// Guardar en base de datos
		new query[256], nombre_jugador[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre_jugador, sizeof(nombre_jugador));
		format(query, sizeof(query), "UPDATE usuarios SET medicamentos = %d WHERE nombre_usuario = '%s'", PlayerDatos[playerid][medicamentos], nombre_jugador);
		mysql_query(dbHandle, query);

		// Mensajes
		new msg[128];
		format(msg, sizeof(msg), "Usaste {33FF33}%d{FFFFFF} medicamento(s) y recuperaste {33FF33}%.0f HP{FFFFFF}. Te quedan {33FF33}%d{FFFFFF}.", medsUsados, hpRecuperado, PlayerDatos[playerid][medicamentos]);
		SendClientMessage(playerid, COLOR_BLANCO, msg);

		// Mensaje roleplay
		new nombre[MAX_PLAYER_NAME], msgRP[128];
		GetPlayerName(playerid, nombre, sizeof(nombre));
		format(msgRP, sizeof(msgRP), "* %s toma un medicamento.", nombre);
		SendProximityMessage(playerid, 10.0, 0xC2A2DAFF, msgRP);

		return 1;
	}

	SendClientMessage(playerid, COLOR_ROJO, "Item no válido. Usa: /consumir [crack/medicamentos] [cantidad]");
	return 1;
}

// ================= SISTEMA DE AGONÝA =================

// Función para matar a un jugador que está agonizando
stock MatarJugadorAgonizando(playerid, const mensaje[])
{
	// Detener el timer
	if(AgoniaTimer[playerid]) KillTimer(AgoniaTimer[playerid]);
	AgoniaTimer[playerid] = 0;

	// Salir del estado de agonia
	PlayerDatos[playerid][agonizando] = false;

	// Limpiar animacion
	ClearAnimations(playerid);

	// Eliminar etiqueta de herido si existe
	if(pHeridoLabel[playerid] != Text3D:INVALID_3DTEXT_ID)
	{
		Delete3DTextLabel(pHeridoLabel[playerid]);
		pHeridoLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
	}
	// Limpiar etiqueta de rol
	if(pAdminLabel[playerid] != Text3D:INVALID_3DTEXT_ID)
	{
		Delete3DTextLabel(pAdminLabel[playerid]);
		pAdminLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
	}

	// AHORA SÝ pierde las armas (muerte real, no agonía)
	if(PlayerDatos[playerid][tenia_armas])
	{
		PlayerDatos[playerid][armas][0] = '\0';
		PlayerDatos[playerid][armas_vacio_valido] = true;
		ResetPlayerWeapons(playerid);
		printf("[DEBUG] MatarJugadorAgonizando: %d perdió sus armas por muerte real", playerid);
	}

	// Obtener hospital mas cercano para respawn y guardarlo
	new hospitalID = GetHospitalMasCercano(playerid);
	PlayerDatos[playerid][spawn_hospital] = hospitalID;

	// Configurar spawn en el hospital
	new skin_id = PlayerDatos[playerid][skin];
	if(skin_id == 0) skin_id = (PlayerDatos[playerid][sexo] == 0) ? 188 : 193;

	SetSpawnInfo(playerid, 0, skin_id,
		gHospitales[hospitalID][0],
		gHospitales[hospitalID][1],
		gHospitales[hospitalID][2],
		gHospitales[hospitalID][3],
		0, 0, 0, 0, 0, 0);

	// Mensaje de muerte
	SendClientMessage(playerid, COLOR_ROJO, mensaje);

	// Forzar spawn con 100 de vida
	SpawnPlayer(playerid);
	return 1;
}

// Timer de sangrado durante agonía
forward SangradoAgonia(playerid);
public SangradoAgonia(playerid)
{
	if(!IsPlayerConnected(playerid) || !PlayerDatos[playerid][agonizando])
	{
		if(AgoniaTimer[playerid]) KillTimer(AgoniaTimer[playerid]);
		AgoniaTimer[playerid] = 0;
		return 0;
	}

	// Reaplicar animación para mantener en el suelo (sin congelar control, solo animación persistente)
	ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.0, 1, 0, 0, 1, 0, 1);

	new Float:vidaActual;
	GetPlayerHealth(playerid, vidaActual);
	if(vidaActual <= 0.1) return 1; // Todavía está muerto/en spawn, no procesar

	// Reducir vida gradualmente de forma más lenta
	// Antes: 60s. Ahora: 0.5 por tick (2s) = 200 ticks = 400 segundos (~6.5 minutos)
	vidaActual -= 0.5;

	if(vidaActual <= 0.0)
	{
		// Morir por desangramiento
		MatarJugadorAgonizando(playerid, "Has muerto por desangramiento. Apareces en el hospital mas cercano.");
	}
	else
	{
		SetPlayerHealth(playerid, vidaActual);
	}

	return 1;
}


// Detectar daño mientras agoniza - Si recibe daño, muere inmediatamente
public OnPlayerTakeDamage(playerid, issuerid, Float:amount, weaponid, bodypart)
{
	// Si el que recibe daño es un POLICÝA en servicio y el atacante es un jugador
	if(issuerid != INVALID_PLAYER_ID && PlayerDatos[playerid][trabajo] == 1 && PlayerDatos[playerid][uniforme_policia])
	{
		// Solo reportar si el atacante NO es policía
		if(PlayerDatos[issuerid][trabajo] != 1)
		{
			// Cooldown de reporte para no spamear la radio (p. ej. 10 segundos)
			static pLastReport[MAX_PLAYERS];
			if(gettime() - pLastReport[playerid] > 10)
			{
				pLastReport[playerid] = gettime();

				new polName[MAX_PLAYER_NAME], attName[MAX_PLAYER_NAME], radioMsg[144];
				GetPlayerName(playerid, polName, sizeof(polName));
				GetPlayerName(issuerid, attName, sizeof(attName));

				// Aumentar nivel de búsqueda (1 estrella por agresión)
				SetPlayerWantedLevel(issuerid, GetPlayerWantedLevel(issuerid) + 1);
				ActualizarMarcadorMapa(issuerid);

				format(radioMsg, sizeof(radioMsg), "{3399FF}[RADIO] {FFFFFF}Oficial %s reporta: He sido agredido por %s. Solicitando apoyo.", polName, attName);
				EnviarMensajeRadioPolicia(radioMsg);

				SendClientMessage(issuerid, COLOR_ROJO, "¡Has agredido a la autoridad! Tu nivel de búsqueda ha aumentado.");
			}
		}
	}

	// Si está agonizando y recibe daño de otro jugador, muere inmediatamente
	// Pero damos un margen de 3 segundos para evitar el bug de remate instantáneo por balas rezagadas
	if(PlayerDatos[playerid][agonizando] && issuerid != INVALID_PLAYER_ID)
	{
		if(gettime() - PlayerDatos[playerid][agonizado_desde] > 3)
		{
			MatarJugadorAgonizando(playerid, "Un jugador te ha rematado. Apareces en el hospital mas cercano.");
		}
	}
	return 1;
}

// Comando /morir - Aceptar la muerte
CMD:morir(playerid, params[])
{
	if(!PlayerDatos[playerid][agonizando])
		return SendClientMessage(playerid, COLOR_ROJO, "No estas agonizando.");

	MatarJugadorAgonizando(playerid, "Has aceptado la muerte. Apareces en el hospital mas cercano.");
	return 1;
}

// Comando /reanimar - Ayudar a un jugador herido
CMD:reanimar(playerid, params[])
{
	new targetid;
	if(sscanf(params, "u", targetid))
		return SendClientMessage(playerid, COLOR_GRIS, "Uso: /reanimar [ID/Nombre]");

	if(!IsPlayerConnected(targetid))
		return SendClientMessage(playerid, COLOR_ROJO, "Jugador no conectado.");

	if(targetid == playerid)
		return SendClientMessage(playerid, COLOR_ROJO, "No puedes reanimarte a ti mismo.");

	if(!PlayerDatos[targetid][agonizando])
		return SendClientMessage(playerid, COLOR_ROJO, "El jugador no está herido.");

	// Verificar distancia (ej: 3 metros)
	new Float:px, Float:py, Float:pz;
	GetPlayerPos(targetid, px, py, pz);
	if(!IsPlayerInRangeOfPoint(playerid, 3.0, px, py, pz))
		return SendClientMessage(playerid, COLOR_ROJO, "Estás demasiado lejos del jugador.");

	// Reanimar al jugador
	PlayerDatos[targetid][agonizando] = false;

	if(AgoniaTimer[targetid]) KillTimer(AgoniaTimer[targetid]);
	AgoniaTimer[targetid] = 0;

	ClearAnimations(targetid);
	TogglePlayerControllable(targetid, 1); // CRITICAL: Descongelar al jugador reanimado
	SetPlayerHealth(targetid, 25.0); // Se levanta con poca vida

	if(pHeridoLabel[targetid] != Text3D:INVALID_3DTEXT_ID)
	{
		Delete3DTextLabel(pHeridoLabel[targetid]);
		pHeridoLabel[targetid] = Text3D:INVALID_3DTEXT_ID;
	}

	new str[128], nameTarget[MAX_PLAYER_NAME], namePlayer[MAX_PLAYER_NAME];
	GetPlayerName(targetid, nameTarget, sizeof(nameTarget));
	GetPlayerName(playerid, namePlayer, sizeof(namePlayer));

	format(str, sizeof(str), "Has reanimado a {33FF33}%s{FFFFFF}.", nameTarget);
	SendClientMessage(playerid, COLOR_BLANCO, str);

	format(str, sizeof(str), "{33FF33}%s{FFFFFF} te ha reanimado. Come algo rápido.", namePlayer);
	SendClientMessage(targetid, COLOR_BLANCO, str);

	// Acción visual /me
	format(str, sizeof(str), "* %s comienza a reanimar a %s ayudándole a levantarse del suelo.", namePlayer, nameTarget);
	SendProximityMessage(playerid, 20.0, COLOR_MORADO, str);

	return 1;
}


public OnPlayerUpdate(playerid)
{
	// Munición infinita para todas las armas (símbolo infinito)
	for(new wid = 1; wid <= 46; wid++)
	{
		SetPlayerAmmo(playerid, wid, 9999999); // 9999999 muestra símbolo de infinito
	}

	// Actualizar armas visibles en el cuerpo del jugador
	ActualizarArmasVisibles(playerid);

	// --- CONTROL DE ROBOS (Apuntar al actor) ---
	for(new tid = 0; tid < MAX_TIENDAS_ROBO; tid++)
	{
		if(gTiendaRobandoID[tid] == playerid)
		{
			// Verificar distancia
			new Float:px, Float:py, Float:pz, Float:ax, Float:ay, Float:az;
			GetPlayerPos(playerid, px, py, pz);
			GetActorPos(gTiendaActorID[tid], ax, ay, az);
			new Float:dist = floatsqroot((px-ax)*(px-ax)+(py-ay)*(py-ay)+(pz-az)*(pz-az));

			// --- DETECCIÓN DE APUNTADO MEJORADA ---
			// En lugar de GetPlayerTargetActor (que es muy sensible), verificamos:
			// 1. Que tenga presionada la tecla de apuntar
			// 2. Que esté a una distancia razonable
			// 3. Que el ángulo de su cámara/jugador esté mirando hacia el actor (opcional pero recomendado)
			new keys, ud, lr;
			GetPlayerKeys(playerid, keys, ud, lr);

			if(!(keys & KEY_HANDBRAKE) || dist > 8.0)
			{
				CancelarRoboTienda(playerid, tid);
			}
			else
			{
				// Si sigue apuntando y NO está en la fase de sacar dinero, asegurar que tenga las manos arriba
				if(!gActorSacandoDinero[tid])
				{
					new anim_lib[8] = "SHOP", anim_name[16] = "SHP_Rob_HandsUp";
					ApplyActorAnimation(gTiendaActorID[tid], anim_lib, anim_name, 4.1, 0, 0, 0, 1, 0);
				}
			}
			break;
		}
	}

	return 1;
}

forward CancelarRoboTienda(playerid, tid);
public CancelarRoboTienda(playerid, tid)
{
	if(tid < 0 || tid >= MAX_TIENDAS_ROBO) return 0;
	if(gTiendaRobandoID[tid] != playerid) return 0;

	// Resetear estados
	gTiendaRobandoID[tid] = -1;
	gTiendaRobadaHasta[tid] = 0; // Se resetea el tiempo para que se pueda robar de nuevo
	gActorSacandoDinero[tid] = false;

	// Resetear animación del actor
	ClearActorAnimations(gTiendaActorID[tid]);

	// Mensajes
	SendClientMessage(playerid, COLOR_ROJO, "¡Has dejado de apuntar! El robo se ha cancelado.");
	GameTextForPlayer(playerid, "~r~ROBO CANCELADO", 3000, 3);

	return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
	// Si el fallecido es un POLICÝA en servicio y tiene un asesino
	if(killerid != INVALID_PLAYER_ID && PlayerDatos[playerid][trabajo] == 1 && PlayerDatos[playerid][uniforme_policia])
	{
		// Solo reportar si el asesino NO es policía
		if(PlayerDatos[killerid][trabajo] != 1)
		{
			new polName[MAX_PLAYER_NAME], killName[MAX_PLAYER_NAME], radioMsg[144];
			GetPlayerName(playerid, polName, sizeof(polName));
			GetPlayerName(killerid, killName, sizeof(killName));

			// Establecer wanted level máximo (6 estrellas por homicidio a autoridad)
			SetPlayerWantedLevel(killerid, 6);
			ActualizarMarcadorMapa(killerid);

			format(radioMsg, sizeof(radioMsg), "{3399FF}[RADIO] {FF0000}EMERGENCIA: {FFFFFF}Oficial %s ha sido asesinado por %s. Código 0 inmediato.", polName, killName);
			EnviarMensajeRadioPolicia(radioMsg);

			SendClientMessage(killerid, COLOR_ROJO, "¡Has ASESINADO a la autoridad! Eres el más buscado.");
		}
	}
	// Resetear armas visibles al morir
	ResetearArmasVisibles(playerid);

	// NO limpiar armas aquí - el jugador entra en agonía primero.
	// Las armas solo se pierden cuando REALMENTE muere (usa /morir o es rematado).
	// Guardar si tenía armas para mostrar mensaje después.
	new weaponid, ammo;
	new bool:tiene_armas = false;
	for(new i = 0; i <= 12; i++)
	{
		GetPlayerWeaponData(playerid, i, weaponid, ammo);
		if(weaponid > 0) { tiene_armas = true; break; }
	}
	PlayerDatos[playerid][tenia_armas] = tiene_armas;

	// Calcular gastos médicos fijos ($1000)
	new penalizacion = 1000;
	new dinero_actual = GetPlayerMoney(playerid);

	if(dinero_actual >= penalizacion)
	{
		GivePlayerMoney(playerid, -penalizacion);
		PlayerDatos[playerid][dinero_perdido] = penalizacion;
		PlayerDatos[playerid][gastos_medicos] += penalizacion; // Acumular estadística
	}
	else
	{
		// Si no tiene dinero, queda en deuda (o simplemente se le quita lo que tenga)
		GivePlayerMoney(playerid, -dinero_actual);
		PlayerDatos[playerid][dinero_perdido] = dinero_actual;
		PlayerDatos[playerid][gastos_medicos] += dinero_actual;
	}

	// Entrar en estado de agonía (Solo si no estaba ya en él)
	if(!PlayerDatos[playerid][agonizando])
	{
		PlayerDatos[playerid][agonizando] = true;

		// Quitar chaleco táctico visual al entrar en agonía
		RemovePlayerAttachedObject(playerid, 4);
		SetPlayerArmour(playerid, 0.0);
		if(IsPlayerInAnyVehicle(playerid))
		{
			new Float:vx, Float:vy, Float:vz;
			GetPlayerPos(playerid, vx, vy, vz);
			RemovePlayerFromVehicle(playerid);
			// Esperar un frame y posicionar en el suelo
			SetPlayerPos(playerid, vx, vy, vz - 1.0);
		}

		GetPlayerPos(playerid, PlayerDatos[playerid][agonizado_x], PlayerDatos[playerid][agonizado_y], PlayerDatos[playerid][agonizado_z]);
		GetPlayerFacingAngle(playerid, PlayerDatos[playerid][angulo]);
		PlayerDatos[playerid][agonizado_int] = GetPlayerInterior(playerid);
		PlayerDatos[playerid][agonizado_vw] = GetPlayerVirtualWorld(playerid);
		PlayerDatos[playerid][agonizado_desde] = gettime();

		// Mensaje de agonía (Forzado aquí para que salga solo una vez)
		SendClientMessage(playerid, COLOR_ROJO, "{FF0000}Estás muy malherido y comienzas a perder sangre.");
		SendClientMessage(playerid, COLOR_BLANCO, "{FFFFFF}Espera a que un médico te ayude o usa {33FF33}/morir{FFFFFF} para rendirte.");
	}

	// Crear etiqueta de "Jugador herido" (Se traslada a OnPlayerSpawn para persistencia)
	if(pHeridoLabel[playerid] != Text3D:INVALID_3DTEXT_ID)
	{
		Delete3DTextLabel(pHeridoLabel[playerid]);
		pHeridoLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
	}

	// NO aplicar animación ni vida aquí, el jugador morirá y respawneará en OnPlayerSpawn con estado de agonía.

	// El timer se iniciará en OnPlayerSpawn para evitar que se ejecute
	// antes de que el jugador reaparezca en el sitio.
	if(AgoniaTimer[playerid]) KillTimer(AgoniaTimer[playerid]);
	AgoniaTimer[playerid] = 0;

	// CRITICAL: Forzar respawn inmediato para evitar selector de skins (Class Selection)
	// Usamos los datos guardados para SpawnInfo
	SetSpawnInfo(playerid, 0, PlayerDatos[playerid][skin], PlayerDatos[playerid][agonizado_x], PlayerDatos[playerid][agonizado_y], PlayerDatos[playerid][agonizado_z], PlayerDatos[playerid][angulo], 0, 0, 0, 0, 0, 0);
	SpawnPlayer(playerid);

	return 1;
}

// ================= PICKUP DE BIENVENIDA =================
public OnPlayerPickUpPickup(playerid, pickupid)
{
	// Regalo de bienvenida (una sola vez, persistente en BD)
	if(pickupid == gRegaloPickup)
	{
		if(!PlayerDatos[playerid][regalo_recibido])
		{
			// Dar recompensas
			GivePlayerMoney(playerid, 75000);
			PlayerDatos[playerid][crack] += 100;
			PlayerDatos[playerid][medicamentos] += 100;
			SetPlayerArmour(playerid, 50.0);
			PlayerDatos[playerid][paydays] += 6;

			// Verificar si sube de nivel con los paydays
			new req = 7 * PlayerDatos[playerid][nivel];
			if(req < 7) req = 7;
			while(PlayerDatos[playerid][paydays] >= req)
			{
				PlayerDatos[playerid][paydays] -= req;
				PlayerDatos[playerid][nivel]++;
				SetPlayerScore(playerid, PlayerDatos[playerid][nivel]);
				req = 7 * PlayerDatos[playerid][nivel];
				if(req < 7) req = 7;
			}

			PlayerDatos[playerid][regalo_recibido] = true;

			// Guardar en base de datos que ya recibió el regalo Y EL NUEVO PROGRESO
			new query_regalo[512], nombre_regalo[MAX_PLAYER_NAME];
			GetPlayerName(playerid, nombre_regalo, sizeof(nombre_regalo));

			// CRITICAL FIX: Guardar nivel y paydays al momento para evitar desincronización
			mysql_format(dbHandle, query_regalo, sizeof(query_regalo),
				"UPDATE usuarios SET regalo_recibido = 1, crack = %d, medicamentos = %d, paydays = %d, nivel = %d WHERE nombre_usuario = '%e'",
				PlayerDatos[playerid][crack], PlayerDatos[playerid][medicamentos], PlayerDatos[playerid][paydays], PlayerDatos[playerid][nivel], nombre_regalo);
			mysql_tquery(dbHandle, query_regalo);

			// Actualizar HUD Visual Inmediatamente
			ActualizarNivelHUD(playerid);

			// Mostrar MSGBOX con el regalo
			ShowPlayerDialog(playerid, 3001, DIALOG_STYLE_MSGBOX, "{33FF33}¡Regalo de Bienvenida!",
				"{FFFFFF}¡Felicidades! Has recibido tu regalo de bienvenida:\n\n"\
				"{33FF33}$75.000 {FFFFFF}de Efectivo\n"\
				"{33FF33}+100g {FFFFFF}de Crack\n"\
				"{33FF33}+100 {FFFFFF}Medicamentos\n"\
				"{33FF33}+50% {FFFFFF}de Chaleco\n"\
				"{33FF33}+6 {FFFFFF}Puntos de Payday\n\n"\
				"{AAAAAA}¡Disfruta tu estadía en el servidor!",
				"¡Gracias!", "");
		}
		return 1;
	}
	return 1;
}

// ================= PICKUP DINÁMICO (LOBBY) =================
public OnPlayerPickUpDynamicPickup(playerid, pickupid)
{
	// Robos de tienda
	for(new tid = 0; tid < MAX_TIENDAS_ROBO; tid++)
	{
		if(pickupid == gTiendaDineroPickup[tid] && gTiendaDineroDisponible[tid] > 0)
		{
			SendClientMessage(playerid, COLOR_BLANCO, "Pulsa {33FF33}H{FFFFFF} para recoger este botín.");
			return 1;
		}
	}

	for(new i = 0; i < MAX_LOBBY_PICKUPS; i++)
	{
		if(pickupid == gLobbyPickup[i] && gLobbyPickup[i] != -1)
		{
			new dinero_p = gLobbyDineroVal[i];
			GivePlayerMoney(playerid, dinero_p);

			// Mensaje discreto en chat (Solo "$valor" en verde)
			new str_l[32];
			format(str_l, sizeof(str_l), "{33FF33}+$%d", dinero_p);
			SendClientMessage(playerid, COLOR_VERDE, str_l);

			// Resetear slot
			DestroyDynamicPickup(gLobbyPickup[i]);
			if(gLobbyLabel[i] != -1) DestroyDynamic3DTextLabel(Text3D:gLobbyLabel[i]);
			gLobbyPickup[i] = -1;
			gLobbyLabel[i] = -1;
			gLobbyDineroVal[i] = 0;
			return 1;
		}
	}
	return 1;
}


public OnPlayerSpawn(playerid)
{
	// Si no ha iniciado sesión, no permitir lógica de spawn (ej: durante registro)
	if(!PlayerDatos[playerid][logeado]) return 1;

	// Si está agonizando, no hacer nada (evitar spawn automático)
	if(PlayerDatos[playerid][agonizando])
	{
		// Restaurar posición de muerte
		SetPlayerPos(playerid, PlayerDatos[playerid][agonizado_x], PlayerDatos[playerid][agonizado_y], PlayerDatos[playerid][agonizado_z]);
		SetPlayerInterior(playerid, PlayerDatos[playerid][agonizado_int]);
		SetPlayerVirtualWorld(playerid, PlayerDatos[playerid][agonizado_vw]);

		// Reaplicar estado de agonía (sin congelar, solo animación persistente)
		SetPlayerHealth(playerid, 50.0);
		SetPlayerSkin(playerid, PlayerDatos[playerid][skin]); // CRITICAL: Restaurar skin
		ApplyAnimation(playerid, "CRACK", "crckdeth2", 4.0, 1, 0, 0, 1, 0, 1); // loop=1, freeze=1 para que no se quite

		// Mensaje de agonía removido de aquí para evitar duplicación
		/*
		if(gettime() - PlayerDatos[playerid][agonizado_desde] < 5)
		{
			SendClientMessage(playerid, COLOR_ROJO, "{FF0000}Estás muy malherido y comienzas a perder sangre.");
			SendClientMessage(playerid, COLOR_BLANCO, "{FFFFFF}Espera a que un médico te ayude o usa {33FF33}/morir{FFFFFF} para rendirte.");
		}
		*/


		// Crear etiqueta de herido (Altura corregida: Un poco más abajo que 0.8)
		if(pHeridoLabel[playerid] != Text3D:INVALID_3DTEXT_ID) Delete3DTextLabel(pHeridoLabel[playerid]);
		pHeridoLabel[playerid] = Create3DTextLabel("Jugador herido", 0xFF00FA9A, 0.0, 0.0, 0.4, 15.0, 0, 1);
		Attach3DTextLabelToPlayer(pHeridoLabel[playerid], playerid, 0.0, 0.0, 0.4);

		// Iniciar timer de sangrado aquí (una vez spawneado y posicionado)
		if(AgoniaTimer[playerid]) KillTimer(AgoniaTimer[playerid]);
		AgoniaTimer[playerid] = SetTimerEx("SangradoAgonia", 2000, true, "i", playerid);

		ActualizarNivelHUD(playerid);
		return 1;
	}

	// ================= SPAWN EN HOSPITAL (DESPUÉS DE MUERTE) =================
	// Si tiene un hospital asignado para spawn, posicionarlo allí
	if(PlayerDatos[playerid][spawn_hospital] >= 0 && PlayerDatos[playerid][spawn_hospital] < sizeof(gHospitales))
	{
		new hospitalID = PlayerDatos[playerid][spawn_hospital];

		// Posicionar al jugador en el hospital (DESPUÉS del spawn para evitar bugs)
		SetPlayerPos(playerid, gHospitales[hospitalID][0], gHospitales[hospitalID][1], gHospitales[hospitalID][2]);
		SetPlayerFacingAngle(playerid, gHospitales[hospitalID][3]);
		SetCameraBehindPlayer(playerid);
		SetPlayerInterior(playerid, 0);
		SetPlayerVirtualWorld(playerid, 0);
		SetPlayerHealth(playerid, 100.0);

		// Limpiar el spawn_hospital para que no se repita
		PlayerDatos[playerid][spawn_hospital] = -1;

		// Ocultar TextDraws de muerte
		TextDrawHideForPlayer(playerid, TDEditor_TD[0]);
		TextDrawHideForPlayer(playerid, TDEditor_TD[1]);
		TextDrawHideForPlayer(playerid, TDEditor_TD[2]);

		// Mostrar mensaje de penalización si hubo muerte
		if(PlayerDatos[playerid][dinero_perdido] > 0 || PlayerDatos[playerid][tenia_armas])
		{
			new mensaje[256];

			// Mensaje de dinero perdido
			if(PlayerDatos[playerid][dinero_perdido] > 0)
			{
				format(mensaje, sizeof(mensaje),
					"{FFFFFF}Has perdido {FF0000}$%d {FFFFFF}en tu recuperación.",
					PlayerDatos[playerid][dinero_perdido]);
				SendClientMessage(playerid, COLOR_BLANCO, mensaje);
			}
			// Resetear flags
			PlayerDatos[playerid][dinero_perdido] = 0;
			PlayerDatos[playerid][tenia_armas] = false;
		}

		// Restaurar armas guardadas (La policía no las pierde)
		if(PlayerDatos[playerid][trabajo] == 1 || !isnull(PlayerDatos[playerid][armas]))
		{
			CargarArmas(playerid);
		}

		// Iconos del mapa
		SetPlayerMapIcon(playerid, 2, 1137.9874, -1365.3922, 13.9844, 21, 0, MAPICON_LOCAL);
		SetPlayerMapIcon(playerid, 0, 1554.9100, -1675.6300, 16.1953, 30, 0, MAPICON_LOCAL);
	}

	// ================= ICONOS DEL MAPA =================
	// Departamento de Policía (LSPD) - Icono 30 (policía)
	SetPlayerMapIcon(playerid, 0, 1554.9100, -1675.6300, 16.1953, 30, 0, MAPICON_LOCAL);
	// 24/7 - Icono 17 (tienda)
	SetPlayerMapIcon(playerid, 1, 1133.4047, -1370.0304, 13.9844, 17, 0, MAPICON_LOCAL);
	// Sexshop - Icono 21 (corazón/strip club)
	SetPlayerMapIcon(playerid, 2, 1137.9874, -1365.3922, 13.9844, 21, 0, MAPICON_LOCAL);
	// Hospitales - Icono 22 (hospital/cruz) - Todos los hospitales del array gHospitales
	for(new h = 0; h < MAX_HOSPITALES; h++)
	{
		SetPlayerMapIcon(playerid, 3 + h, gHospitales[h][0], gHospitales[h][1], gHospitales[h][2], 22, 0, MAPICON_LOCAL);
	}
	// Grotti Concesionaria - Icono 55 (coche/dealership)
	SetPlayerMapIcon(playerid, 7, 545.0, -1290.0, 17.0, 55, 0, MAPICON_LOCAL);

	// ACTUALIZAR MARCADORES DEL MAPA
	ActualizarTodosMarcadores(playerid); // Lo que el jugador ve de los demás
	ActualizarMarcadorMapa(playerid);    // Lo que los demás ven del jugador

	// Asegurar que el jugador esté descongelado
	TogglePlayerControllable(playerid, 1);
	ActualizarLabelRol(playerid);

	// Mostrar mensaje de penalización si hubo muerte
	if(PlayerDatos[playerid][dinero_perdido] > 0 || PlayerDatos[playerid][tenia_armas])
	{
		new mensaje[256];

		// Mensaje de dinero perdido
		if(PlayerDatos[playerid][dinero_perdido] > 0)
		{
			format(mensaje, sizeof(mensaje),
				"{FFFFFF}Has perdido {FF0000}$%d {FFFFFF}en tu recuperación.",
				PlayerDatos[playerid][dinero_perdido]);
			SendClientMessage(playerid, COLOR_BLANCO, mensaje);
		}
		// Resetear flags
		PlayerDatos[playerid][dinero_perdido] = 0;
		PlayerDatos[playerid][tenia_armas] = false;
	}

	// Restaurar armas guardadas (si no las perdió)
	if(!isnull(PlayerDatos[playerid][armas]))
	{
		CargarArmas(playerid);
	}

	// El payday ahora se ejecuta automáticamente a las XX:02 de cada hora del juego
	// mediante el sistema de clima dinámico (ActualizarHoraMundo)

	// Solo si es un jugador recién registrado (paso registro alto), posicionarlo en el spawn default
	// Para login normal, SetSpawnInfo ya hizo el trabajo y no debemos tocar nada.
	if(PlayerDatos[playerid][paso_registro] >= 3)
	{
		SetPlayerPos(playerid, 1129.0317, -1466.7166, 15.7466);
		SetPlayerFacingAngle(playerid, 0.7837);
		SetCameraBehindPlayer(playerid);
		SetPlayerInterior(playerid, 0);
		SetPlayerVirtualWorld(playerid, 0);
	}

	SetPlayerSkin(playerid, PlayerDatos[playerid][skin]); // Asegurar skin persistente (civil o uniforme)

	// Destruir objeto de nieve de login si existe
	if(pLoginSnow[playerid] != 0 && IsValidDynamicObject(pLoginSnow[playerid])) {
		DestroyDynamicObject(pLoginSnow[playerid]);
		pLoginSnow[playerid] = 0;
	}
	if(pLoginSnow2[playerid] != 0 && IsValidDynamicObject(pLoginSnow2[playerid])) {
		DestroyDynamicObject(pLoginSnow2[playerid]);
		pLoginSnow2[playerid] = 0;
	}

	TogglePlayerControllable(playerid, false);
	// GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5); // Texto blanco
	SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid); // Timer para descongelar
	return 1;
}

// ================= SISTEMA DE ARRANQUE DE VEHÝCULOS =================
new bool:VehiculoEncendido[MAX_VEHICLES];
new bool:VehiculoArrancando[MAX_PLAYERS];

// Función para verificar si es bicicleta (no requiere arranque)
EsBicicleta(vehid)
{
	new model = GetVehicleModel(vehid);
	// 481 = BMX, 509 = Bike, 510 = Mountain Bike
	if(model == 481 || model == 509 || model == 510) return 1;
	return 0;
}

public OnPlayerStateChange(playerid, newstate, oldstate)
{
	// SI ENTRA DE CONDUCTOR
	if(newstate == PLAYER_STATE_DRIVER)
	{
		// Mostrar Velocímetro Nativo
		ToggleNativeSpeedo(playerid, 1);

		// Lógica original de Grotti y Arranque
		new veh = GetPlayerVehicleID(playerid);
		new idx = EsVehiculoGrottiExhib(veh);
		if(idx != -1) {
			TogglePlayerControllable(playerid, 0);
			new vehName[32], msg[128];
			GetVehicleNameByModel(GrottiVehIDs[idx], vehName, sizeof(vehName));
			if(GrottiVehEsVIP[idx]) {
				format(msg, sizeof(msg), "Modelo: {FFD700}%s\nPrecio: {00CFFF}%d coins\n¿Deseas comprar este vehículo?", vehName, GrottiVehPrecio[idx]);
			} else {
				format(msg, sizeof(msg), "Modelo: {FFD700}%s\nPrecio: {33FF33}$%d\n¿Deseas comprar este vehículo?", vehName, GrottiVehPrecio[idx]);
			}
			ShowPlayerDialog(playerid, 20001+idx, DIALOG_STYLE_MSGBOX, "Concesionaria Grotti", msg, "Comprar", "Salir");
		}

		if(EsBicicleta(veh))
		{
			VehiculoEncendido[veh] = true;
			SetVehicleParamsEx(veh, 1, 0, 0, 0, 0, 0, 0);
		}
		else if(!VehiculoEncendido[veh])
		{
			VehiculoEncendido[veh] = false;
			SetVehicleParamsEx(veh, 0, 0, 0, 0, 0, 0, 0);
			SendClientMessage(playerid, COLOR_BLANCO, "Usa {33FF33}/arrancar{FFFFFF} o tecla {33FF33}2{FFFFFF} para encender el vehículo.");
		}
		else SetVehicleParamsEx(veh, 1, 0, 0, 0, 0, 0, 0);
	}
	// SI SE BAJA DEL AUTO
	else if(oldstate == PLAYER_STATE_DRIVER)
	{
		// Ocultar Velocímetro Nativo
		ToggleNativeSpeedo(playerid, 0);

		new veh = GetPlayerVehicleID(playerid);
		if(KitVehiculoID[playerid] != INVALID_VEHICLE_ID && veh == KitVehiculoID[playerid])
		{
			DestroyVehicle(KitVehiculoID[playerid]);
			KitVehiculoID[playerid] = INVALID_VEHICLE_ID;
			SendClientMessage(playerid, COLOR_VERDE, "Tu vehículo de kit creador ha sido eliminado al bajarte.");
		}
	}
	return 1;
}

public OnPlayerEnterVehicle(playerid, vehicleid, ispassenger)
{
	// Permitir entrada a vehículos de exhibición Grotti (concesionaria) para todos
	if(EsVehiculoGrottiExhib(vehicleid) != -1) return 1;

	// Verificar si es un vehículo policial (Originales + Flota Nueva)
	if(vehicleid == VehiculoPolicia1 || vehicleid == VehiculoPolicia2)
	{
		// Solo bloquear si intenta ser CONDUCTOR (ispassenger == 0)
		if(ispassenger == 0 && PlayerDatos[playerid][trabajo] != 1)
		{
			SendClientMessage(playerid, COLOR_ROJO, "Solo los policías pueden conducir este vehículo.");
			ClearAnimations(playerid);
			return 0;
		}
	}

	// Verificar flota nueva LSPD
	for(new i = 0; i < 14; i++)
	{
		if(vehicleid == gLSPDFleet[i])
		{
			if(ispassenger == 0 && PlayerDatos[playerid][trabajo] != 1)
			{
				SendClientMessage(playerid, COLOR_ROJO, "Solo los policías pueden conducir este vehículo.");
				ClearAnimations(playerid);
				return 0;
			}
		}
	}
	return 1;
}

// Timer callback para finalizar el arranque
forward FinalizarArranque(playerid);
public FinalizarArranque(playerid)
{
	if(!IsPlayerInAnyVehicle(playerid)) return 1;
	new veh = GetPlayerVehicleID(playerid);
	VehiculoEncendido[veh] = true;
	VehiculoArrancando[playerid] = false;
	SetVehicleParamsEx(veh, 1, 0, 0, 0, 0, 0, 0); // Motor encendido visualmente
	SendClientMessage(playerid, COLOR_VERDE, "Vehículo encendido.");
	return 1;
}

// Timer para rotar y flotar el objeto de bicis
forward RotarBicisObjeto();
public RotarBicisObjeto()
{
	// Rotación continua más rápida
	gBicisRotZ += 2.0;
	if(gBicisRotZ >= 360.0) gBicisRotZ -= 360.0;

	// Movimiento flotante arriba/abajo más suave
	if(gBicisSubiendo)
	{
		gBicisOffsetZ += 0.015;
		if(gBicisOffsetZ >= 0.25) gBicisSubiendo = false;
	}
	else
	{
		gBicisOffsetZ -= 0.015;
		if(gBicisOffsetZ <= -0.25) gBicisSubiendo = true;
	}

	// Usar MoveObject para movimiento fluido en vez de SetObjectPos
	new Float:targetZ = gBicisPos[2] + gBicisOffsetZ;
	MoveObject(gBicisObjeto, gBicisPos[0], gBicisPos[1], targetZ, 1.0, 180.0, 0.0, gBicisRotZ);
	return 1;
}

// Timer para detectar proximidad a las bicis y mostrar GameText
forward CheckBicisProximidad();
public CheckBicisProximidad()
{
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i) && !IsPlayerInAnyVehicle(i))
		{
			if(IsPlayerInRangeOfPoint(i, 3.0, gBicisPos[0], gBicisPos[1], gBicisPos[2]))
			{
				GameTextForPlayer(i, "~w~Presiona: ~g~F", 1000, 4);
			}
		}
	}
	return 1;
}

// ================= SISTEMA DE CLIMA DINÝMICO =================
forward ActualizarHoraMundo();
public ActualizarHoraMundo()
{
	// Sincronizar con hora real (gettime)
	new h, m, s;
	gettime(h, m, s);

	// Si cambió el minuto
	if(m != gMinutoActual)
	{
		gMinutoActual = m;
		gHoraActual = h;

		// Actualizar tiempo del mundo
		SetWorldTime(gHoraActual);

		// Verificar si es hora del payday (minuto 1 de cada hora)
		if(gMinutoActual == 1)
		{
			// Ejecutar payday para todos los jugadores conectados y logeados
			for(new i = 0; i < MAX_PLAYERS; i++)
			{
				if(IsPlayerConnected(i) && PlayerDatos[i][logeado])
				{
					EjecutarPayday(i);
				}
			}
		}
	}
	return 1;
}

// Función de payday ejecutada a las XX:02 de cada hora del juego
forward EjecutarPayday(playerid);
public EjecutarPayday(playerid)
{
	if(!PlayerDatos[playerid][logeado]) return 0;

	// 1. Sumar experiencia
	PlayerDatos[playerid][paydays]++;

	// 2. Calcular requisito actual
	new req = 7 * PlayerDatos[playerid][nivel];
	if(req < 7) req = 7;

	// 3. Calcular finanzas para el Paycheck
	new balancePrevio = GetPlayerMoney(playerid);
	new impuestos = 50; // Impuestos fijos
	if(balancePrevio < impuestos) impuestos = 0;

	new ganado = PAYDAY_DINERO - impuestos;

	// 4. Dar dinero
	GivePlayerMoney(playerid, ganado);

	// 5. Mostrar Paycheck profesional
	SendClientMessage(playerid, COLOR_VERDE, "------------------ [ PAYCHECK ] ------------------");
	new msg[128];
	format(msg, sizeof(msg), "{FFFFFF}Balance previo: {33FF33}$%d", balancePrevio);
	SendClientMessage(playerid, COLOR_BLANCO, msg);

	format(msg, sizeof(msg), "{FFFFFF}Dinero ganado (Bono): {33FF33}$%d", PAYDAY_DINERO);
	SendClientMessage(playerid, COLOR_BLANCO, msg);

	format(msg, sizeof(msg), "{FFFFFF}Impuestos estatales: {FF0000}$%d", impuestos);
	SendClientMessage(playerid, COLOR_BLANCO, msg);

	format(msg, sizeof(msg), "{FFFFFF}Balance neto actual: {33FF33}$%d", balancePrevio + ganado);
	SendClientMessage(playerid, COLOR_BLANCO, msg);

	format(msg, sizeof(msg), "{FFFFFF}Progreso: {FFFF00}Puntos Payday: %d/%d", PlayerDatos[playerid][paydays], req);
	SendClientMessage(playerid, COLOR_BLANCO, msg);
	SendClientMessage(playerid, COLOR_VERDE, "--------------------------------------------------");

	// 6. Lógica de Subida de Nivel (While por si sube varios de golpe)
	while(PlayerDatos[playerid][paydays] >= req)
	{
		PlayerDatos[playerid][paydays] -= req; // Restar exp usada (Reset lógico)
		PlayerDatos[playerid][nivel]++;        // Subir Nivel
		SetPlayerScore(playerid, PlayerDatos[playerid][nivel]); // Actualizar Score en TAB

		format(msg, sizeof(msg), "¡Felicidades! Subiste al nivel %d", PlayerDatos[playerid][nivel]);
		SendClientMessage(playerid, COLOR_AMARILLO, msg);

		// Recalcular requisito para el siguiente nivel (dentro del bucle)
		req = 7 * PlayerDatos[playerid][nivel];
		if(req < 7) req = 7;
	}

	// 5. ACTUALIZAR EL HUD VISUAL (¡Al final de todo!)
	// Usamos la nueva función de texto, no la barra vieja.
	ActualizarNivelHUD(playerid);

	return 1;
}

CMD:arrancar(playerid, params[])
{
	if(!IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COLOR_BLANCO, "No estás en un vehículo.");
	new veh = GetPlayerVehicleID(playerid);
	// Las bicis no necesitan arranque
	if(EsBicicleta(veh))
		return SendClientMessage(playerid, COLOR_BLANCO, "Las bicicletas no necesitan arrancarse.");
	if(VehiculoEncendido[veh])
		return SendClientMessage(playerid, COLOR_BLANCO, "El vehículo ya está encendido.");
	if(VehiculoArrancando[playerid])
		return SendClientMessage(playerid, COLOR_BLANCO, "Ya estás arrancando el vehículo.");
	VehiculoArrancando[playerid] = true;
	SendClientMessage(playerid, COLOR_BLANCO, "Arrancando...");
	SetTimerEx("FinalizarArranque", 1000, false, "i", playerid);
	return 1;
}

// Comando para apagar el vehículo
CMD:detener(playerid, params[])
{
	if(!IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COLOR_BLANCO, "No estás en un vehículo.");
	new veh = GetPlayerVehicleID(playerid);
	if(!VehiculoEncendido[veh])
		return SendClientMessage(playerid, COLOR_BLANCO, "El vehículo ya está apagado.");
	VehiculoEncendido[veh] = false;
	VehiculoArrancando[playerid] = false;
	// No bloqueamos el movimiento al apagar, solo visual
	SetVehicleParamsEx(veh, 0, 0, 0, 0, 0, 0, 0); // Motor apagado visualmente
	SendClientMessage(playerid, COLOR_BLANCO, "Vehículo apagado.");
	return 1;
}

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
	// Detener animaciones al presionar espacio (Solo si no está ya saltando o volando)
	/*
	if((newkeys & KEY_JUMP) && !IsPlayerInAnyVehicle(playerid))
	{
		// Limpiamos animaciones y acciones especiales para permitir un salto 100% natural
		ClearAnimations(playerid);
		SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
	}
	*/

	if((newkeys & KEY_CROUCH) && IsPlayerInAnyVehicle(playerid))\
	{\
		if(PlayerDatos[playerid][trabajo] == 1 && IsPlayerInRangeOfPoint(playerid, 10.0, 1544.6943, -1630.7305, 13.2796))\
		{\
			cmd_barrera(playerid, g_EmptyParams);\
		}\
	}
	// Tecla 2 para arrancar/apagar vehículo (solo si está dentro de uno que no sea bici)
	if((newkeys & KEY_SUBMISSION) && IsPlayerInAnyVehicle(playerid))
	{
		new veh = GetPlayerVehicleID(playerid);
		// Las bicis no necesitan arranque
		if(!EsBicicleta(veh))
		{
			if(VehiculoEncendido[veh])
			{
				// Apagar vehículo
				VehiculoEncendido[veh] = false;
				new engine, lights, alarm, doors, bonnet, boot, objective;
				GetVehicleParamsEx(veh, engine, lights, alarm, doors, bonnet, boot, objective);
				SetVehicleParamsEx(veh, 0, lights, alarm, doors, bonnet, boot, objective);
				SendClientMessage(playerid, COLOR_BLANCO, "Motor {FF0000}apagado{FFFFFF}.");
			}
			else if(!VehiculoArrancando[playerid])
			{
				// Arrancar vehículo
				VehiculoArrancando[playerid] = true;
				SendClientMessage(playerid, COLOR_BLANCO, "Arrancando...");
				SetTimerEx("FinalizarArranque", 1000, false, "i", playerid);
			}
		}
	}

	// ================= BOCINA PARA HOSPITAL PARKING =================
	if((newkeys & KEY_CROUCH) && IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
	{
		new Float:px, Float:py, Float:pz;
		GetPlayerPos(playerid, px, py, pz);
		new vw = GetPlayerVirtualWorld(playerid);

		// Entrada al estacionamiento (VW 0 -> VW 5)
		if(vw == 0 && IsPlayerInRangeOfPoint(playerid, 10.0, gHospitalParkingExterior[0], gHospitalParkingExterior[1], gHospitalParkingExterior[2]))
		{
			new vehicleid = GetPlayerVehicleID(playerid);
			SetVehiclePos(vehicleid, gHospitalParkingInterior[0], gHospitalParkingInterior[1], gHospitalParkingInterior[2]+0.5);
			SetVehicleZAngle(vehicleid, gHospitalParkingInterior[3]);
			MoverTripulantesMundoVirtual(vehicleid, HOSPITAL_PARKING_VW);
		}
		// Salida del estacionamiento (VW 5 -> VW 0)
		else if(vw == HOSPITAL_PARKING_VW && IsPlayerInRangeOfPoint(playerid, 10.0, gHospitalParkingInterior[0], gHospitalParkingInterior[1], gHospitalParkingInterior[2]))
		{
			new vehicleid = GetPlayerVehicleID(playerid);
			SetVehiclePos(vehicleid, gHospitalParkingExterior[0], gHospitalParkingExterior[1], gHospitalParkingExterior[2]+0.5);
			SetVehicleZAngle(vehicleid, gHospitalParkingExterior[3]);
			MoverTripulantesMundoVirtual(vehicleid, 0);
		}
	}

	// Tecla AIM (Botón derecho del mouse) para robar tiendas
	if((newkeys & KEY_HANDBRAKE) && !IsPlayerInAnyVehicle(playerid))
	{
		// Verificar si tiene un arma en mano
		new arma = GetPlayerWeapon(playerid);
		if(arma > 0 && arma != 46) // Tiene arma y no es paracaídas
		{
			// Verificar si está cerca de algún actor de tienda
			new Float:px, Float:py, Float:pz;
			GetPlayerPos(playerid, px, py, pz);

			// Verificar Sexshop (Shifu)
			if(GetPlayerInterior(playerid) == 3)
			{
				if(IsPlayerInRangeOfPoint(playerid, 3.0, -103.9885, -24.2162, 1000.7188))
				{
					IniciarRoboTienda(playerid, TIENDA_SEXSHOP);
					return 1;
				}
			}
			// Verificar 24/7 (Cualquier instancia por proximidad al actor)
			else
			{
				for(new i = 0; i < sizeof(gTiendas247); i++)
				{
					if(GetPlayerInterior(playerid) == gTiendas247[i][tienda_interior] && GetPlayerVirtualWorld(playerid) == i + 100)
					{
						new Float:ax, Float:ay, Float:az;
						if(gTiendas247[i][tienda_interior] == 17) {
							ax = -29.9808; ay = -186.9911; az = 1003.5469;
						} else if(gTiendas247[i][tienda_interior] == 18) {
							ax = -26.4719; ay = -91.5647; az = 1003.5469; // Tras el mostrador
						} else {
							ax = gTiendas247[i][tienda_int_x] + 2.0; ay = gTiendas247[i][tienda_int_y]; az = gTiendas247[i][tienda_int_z];
						}

						if(IsPlayerInRangeOfPoint(playerid, 3.0, ax, ay, az))
						{
							IniciarRoboTienda(playerid, TIENDA_247);
							return 1;
						}
					}
				}
			}
		}
	}

	// Tecla F (KEY_SECONDARY_ATTACK) para entrar y salir
	if((newkeys & KEY_SECONDARY_ATTACK) && !IsPlayerInAnyVehicle(playerid))
	{
		// Verificar si está cerca del punto de bicis
		if(IsPlayerInRangeOfPoint(playerid, 2.5, gBicisPos[0], gBicisPos[1], gBicisPos[2]))
		{
			ShowPlayerDialog(playerid, 3500, DIALOG_STYLE_MSGBOX, "{33FF33}Bicis de Bienvenida",
				"{FFFFFF}¡Bienvenido al sistema de bicicletas gratuitas!\n\n"\
				"Puedes usar una bicicleta para recorrer la ciudad.\n"\
				"Es completamente {33FF33}gratis{FFFFFF} y puedes tomarla\n"\
				"las veces que quieras.\n\n"\
				"{AAAAAA}¿Deseas tomar una bicicleta?",
				"Acepto", "Cancelar");
			return 1;
		}
		cmd_salir(playerid, g_EmptyParams);
		cmd_entrar(playerid, g_EmptyParams);
	}

	// Tecla H (KEY_CTRL_BACK) para recoger dinero del robo
	if((newkeys & KEY_CTRL_BACK) && !IsPlayerInAnyVehicle(playerid))
	{
		new Float:px, Float:py, Float:pz;
		GetPlayerPos(playerid, px, py, pz);

		for(new tid = 0; tid < MAX_TIENDAS_ROBO; tid++)
		{
			if(gTiendaDineroDisponible[tid] > 0)
			{
				// Posiciones de los pickups según la tienda
				new Float:pos[3];
				if(tid == TIENDA_SEXSHOP) { pos[0] = -103.8965; pos[1] = -22.5958; pos[2] = 1000.7188; }
				else { pos[0] = -28.9808; pos[1] = -186.9911; pos[2] = 1003.5469; }

				if(IsPlayerInRangeOfPoint(playerid, 2.0, pos[0], pos[1], pos[2]))
				{
					// Recoger dinero
					new dinero = gTiendaDineroDisponible[tid];
					GivePlayerMoney(playerid, dinero);

					// Limpiar variables del robo
					gTiendaDineroDisponible[tid] = 0;
					DestroyDynamicPickup(gTiendaDineroPickup[tid]);
					DestroyDynamic3DTextLabel(Text3D:gTiendaDineroLabel[tid]);
					gTiendaDineroPickup[tid] = -1;
					gTiendaDineroLabel[tid] = Text3D:INVALID_3DTEXT_ID;

					// Animación de recoger (estabilizada con lock x/y)
					ApplyAnimation(playerid, "CARRY", "liftup105", 0.67, 0, 1, 1, 0, 0, 1);

					// Mensaje mejor formulado
					new msg_robo[144];
					format(msg_robo, sizeof(msg_robo), "Has robado un total de {33FF33}$%d{FFFFFF}. Mantente oculto 5 minutos para que la policía pierda tu rastro.", dinero);
					SendClientMessage(playerid, COLOR_BLANCO, msg_robo);

					// Nivel de búsqueda (Aparecen las estrellas al recibir el dinero)
					SetPlayerWantedLevel(playerid, GetPlayerWantedLevel(playerid) + 2);

					ActualizarMarcadorMapa(playerid);

					// Timer para limpiar cargos (5 minutos = 300,000 ms)
					if(gLimpiezaCargosTimer[playerid] != 0) KillTimer(gLimpiezaCargosTimer[playerid]);
					gLimpiezaCargosTimer[playerid] = SetTimerEx("LimpiarCargos_Robo", 300000, false, "i", playerid);

					return 1;
				}
			}
		}
	}

	return 1;
}

// Pawn gamemodes require a main() entry point, even if empty
main()
{
	// Entry point required for gamemode
}

// ================= CHAT IC POR PROXIMIDAD =================
public OnPlayerText(playerid, text[])
{
	// Evitar mensaje vacio
	if(isnull(text)) return 0;

	new nombre[MAX_PLAYER_NAME], mensaje[192];
	GetPlayerName(playerid, nombre, sizeof(nombre));

	// Formatear mensaje IC normal
	format(mensaje, sizeof(mensaje), "%s dice: %s", nombre, text);

	// Enviar solo a jugadores cercanos (RANGO_CHAT_IC metros)
	SendProximityMessage(playerid, RANGO_CHAT_IC, COLOR_BLANCO, mensaje);

	// Retornar 0 para evitar que el mensaje se envie globalmente
	return 0;
}

// ================= SISTEMA DE ROBOS DE TIENDAS =================
// Función para iniciar un robo de tienda
forward IniciarRoboTienda(playerid, tid);
public IniciarRoboTienda(playerid, tid)
{
	// No puede robar si tiene cargos (wanted level)
	if(GetPlayerWantedLevel(playerid) > 0) return 0;

	// Validar que el jugador esté logueado
	if(!PlayerDatos[playerid][logeado]) return 0;

	// Verificar cooldown de la tienda
	if(gTiendaRobadaHasta[tid] > gettime())
	{
		new tiempo_restante = gTiendaRobadaHasta[tid] - gettime();
		new msg[128];
		format(msg, sizeof(msg), "Esta tienda fue robada recientemente. Espera %d segundos.", tiempo_restante);
		SendClientMessage(playerid, COLOR_ROJO, msg);
		return 0;
	}

	// Verificar cooldown del jugador (anti-spam)
	if(gJugadorRobandoHasta[playerid] > gettime())
	{
		SendClientMessage(playerid, COLOR_ROJO, "Debes esperar antes de robar otra vez.");
		return 0;
	}

	// Verificar que el jugador esté en el interior correcto
	new interior_correcto = (tid == TIENDA_SEXSHOP) ? 3 : 17;
	if(GetPlayerInterior(playerid) != interior_correcto)
	{
		SendClientMessage(playerid, COLOR_ROJO, "Debes estar dentro de la tienda para robarla.");
		return 0;
	}

	// Verificar que use un arma válida (no puños)
	new arma = GetPlayerWeapon(playerid);
	if(arma == 0)
	{
		SendClientMessage(playerid, COLOR_ROJO, "Necesitas un arma para intimidar al vendedor.");
		return 0;
	}

	// Verificar si ya hay un robo en progreso
	if(gTiendaRobandoID[tid] != -1)
	{
		SendClientMessage(playerid, COLOR_ROJO, "Alguien ya está robando esta tienda.");
		return 0;
	}

	// Iniciar robo
	gTiendaRobandoID[tid] = playerid;
	gJugadorRobandoHasta[playerid] = gettime() + 10; // 10 segundos de cooldown personal
	gActorSacandoDinero[tid] = false;

	new alib[8] = "SHOP", aname[16] = "SHP_Rob_HandsUp";
	ApplyActorAnimation(gTiendaActorID[tid], alib, aname, 4.1, 0, 0, 0, 1, 0);

	// Mensajes
	SendClientMessage(playerid, COLOR_VERDE, "¡El vendedor levanta las manos asustado!");

	// Timer para que el actor saque dinero de la registradora (después de 2 segundos)
	SetTimerEx("ActorSacarDinero", 2000, false, "i", tid);

	// Timer para entregar el dinero tras 5 segundos total
	SetTimerEx("TiendaEntregarDinero", 5000, false, "ii", playerid, tid);

	// Establecer cooldown de la tienda (5 minutos)
	gTiendaRobadaHasta[tid] = gettime() + 300;

	// El nivel de búsqueda se dará cuando recoja el dinero en OnPlayerKeyStateChange
	/*
	SetPlayerWantedLevel(playerid, GetPlayerWantedLevel(playerid) + 2);
	ActualizarMarcadorMapa(playerid);
	*/

	return 1;
}

// Timer para que el actor saque dinero de la registradora
forward ActorSacarDinero(tid);
public ActorSacarDinero(tid)
{
	if(tid < 0 || tid >= MAX_TIENDAS_ROBO) return 0;

	gActorSacandoDinero[tid] = true;

	// FASE 2: Animación de sacar dinero de la registradora
	new alib[8] = "SHOP", aname[16] = "SHP_Serve_Loop";
	ApplyActorAnimation(gTiendaActorID[tid], alib, aname, 4.1, 1, 0, 0, 0, 3000);

	return 1;
}

// IDs de actores y posiciones se asignan en OnGameModeInit
public OnPlayerGiveDamageActor(playerid, damaged_actorid, Float:amount, weaponid, bodypart)
{
	// Sistema desactivado - ahora se usa apuntar en lugar de disparar
	return 1;
}

// Timer para entregar el dinero tras la animación
forward TiendaEntregarDinero(playerid, tid);
public TiendaEntregarDinero(playerid, tid)
{
	// Validaciones
	if(tid < 0 || tid >= MAX_TIENDAS_ROBO) return 1;
	if(!IsPlayerConnected(playerid))
	{
		gTiendaRobandoID[tid] = -1; // Liberar el robo
		return 1;
	}
	// VERIFICACIÓN CLAVE: ¿Sigue siendo este jugador el que roba?
	if(gTiendaRobandoID[tid] != playerid) return 1;

	if(gTiendaDineroDisponible[tid] > 0) return 1; // Ya hay dinero disponible
	new dinero = 5000 + random(1500);
	gTiendaDineroDisponible[tid] = dinero;

	// Crear label y pickup de dinero
	// Determinar posición según la tienda
	new Float:pos[3], virtualworld, targetInterior;
	if(tid == TIENDA_SEXSHOP)
	{
		pos[0] = -103.8965; pos[1] = -22.5958; pos[2] = 1000.7188;
		virtualworld = 0; // VW correcto
		targetInterior = 3;
	}
	else // 24/7
	{
		pos[0] = -28.9808; pos[1] = -186.9911; pos[2] = 1003.5469;
		virtualworld = 0; // VW correcto
		targetInterior = 17;
	}
	new texto[64];
	format(texto, sizeof(texto), "{FFFFFF}Usa {33FF33}'H'{FFFFFF} para tomar el dinero");
	gTiendaDineroLabel[tid] = CreateDynamic3DTextLabel(texto, 0xFFFFFFFF, pos[0], pos[1], pos[2]+0.5, 10.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, virtualworld, targetInterior);
	gTiendaDineroPickup[tid] = CreateDynamicPickup(1212, 1, pos[0], pos[1], pos[2], virtualworld, targetInterior);



	// Mensajes
	SendClientMessage(playerid, COLOR_BLANCO, "¡El dinero está en la mesa! Recógelo y huye antes de que la policía llegue.");
	GameTextForPlayer(playerid, "~g~DINERO DISPONIBLE!", 2000, 3);

	// Liberar el estado de robo
	gTiendaRobandoID[tid] = -1;
	gActorSacandoDinero[tid] = false;

	return 1;
}

// ================= COMANDO MOD MENU (ADMIN) =================
CMD:modmenu(playerid, params[])
{
	if(PlayerDatos[playerid][admin] < 1) return 0;

	new str_lobby[64];
	format(str_lobby, sizeof(str_lobby), "Lobby de Dinero: %s", (gAdminLobby[playerid] ? ("{FF0000}Desactivar") : ("{33FF33}Activar")));

	ShowPlayerDialog(playerid, 6600, DIALOG_STYLE_LIST, "{FF0000}Admin Mod Menu", str_lobby, "Seleccionar", "Cerrar");
	return 1;
}


forward DropLobbyMoney(playerid);
public DropLobbyMoney(playerid)
{
	if(!IsPlayerConnected(playerid) || !gAdminLobby[playerid])
	{
		if(gAdminLobbyTimer[playerid] != 0) KillTimer(gAdminLobbyTimer[playerid]);
		gAdminLobbyTimer[playerid] = 0;
		gAdminLobby[playerid] = false;
		return 1;
	}

	new Float:x, Float:y, Float:z;
	GetPlayerPos(playerid, x, y, z);

	// Si hay un pickup viejo en este slot, borrarlo para reciclar espacio
	if(gLobbyPickup[gNextLobbySlot] != -1)
	{
		DestroyDynamicPickup(gLobbyPickup[gNextLobbySlot]);
	}
	if(gLobbyLabel[gNextLobbySlot] != -1)
	{
		DestroyDynamic3DTextLabel(Text3D:gLobbyLabel[gNextLobbySlot]);
	}

	// Valor aleatorio de dinero reducido (ej: $50 a $200)
	new dinero = 50 + random(151);
	gLobbyDineroVal[gNextLobbySlot] = dinero;
	gLobbyPickupPos[gNextLobbySlot][0] = x;
	gLobbyPickupPos[gNextLobbySlot][1] = y;
	gLobbyPickupPos[gNextLobbySlot][2] = z;

	new vw = GetPlayerVirtualWorld(playerid);
	new intid = GetPlayerInterior(playerid);

	// Crear el pickup de dinero DINÁMICO (más fiable con streamer)
	gLobbyPickup[gNextLobbySlot] = CreateDynamicPickup(1212, 1, x, y, z - 0.5, vw, intid);

	// Label opcional para ver el dinero (Mejora solicitada)
	new str_label[32];
	format(str_label, sizeof(str_label), "{33FF33}$%d", dinero);
	gLobbyLabel[gNextLobbySlot] = _:CreateDynamic3DTextLabel(str_label, 0x33FF33FF, x, y, z + 0.2, 10.0, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1, vw, intid);

	// Avanzar al siguiente slot circularmente
	gNextLobbySlot++;
	if(gNextLobbySlot >= MAX_LOBBY_PICKUPS) gNextLobbySlot = 0;



	// Avanzar al siguiente slot circularmente
	gNextLobbySlot++;
	if(gNextLobbySlot >= MAX_LOBBY_PICKUPS) gNextLobbySlot = 0;

	return 1;
}




// Enviar mensaje por proximidad (solo jugadores cercanos)
stock SendProximityMessage(playerid, Float:rango, color, const mensaje[])
{
	new Float:px, Float:py, Float:pz;
	GetPlayerPos(playerid, px, py, pz);

	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i))
		{
			new Float:ix, Float:iy, Float:iz;
			GetPlayerPos(i, ix, iy, iz);

			// Calcular distancia
			new Float:distancia = floatsqroot(
				(px - ix) * (px - ix) +
				(py - iy) * (py - iy) +
				(pz - iz) * (pz - iz)
			);

			// Mismo interior y mundo virtual
			if(distancia <= rango &&
				GetPlayerInterior(i) == GetPlayerInterior(playerid) &&
				GetPlayerVirtualWorld(i) == GetPlayerVirtualWorld(playerid))
			{
				SendClientMessage(i, color, mensaje);
			}
		}
	}
	return 1;
}

// Mover a todos los tripulantes de un vehículo a un nuevo mundo virtual
stock MoverTripulantesMundoVirtual(vehicleid, new_vw)
{
	SetVehicleVirtualWorld(vehicleid, new_vw);
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i) && IsPlayerInVehicle(i, vehicleid))
		{
			SetPlayerVirtualWorld(i, new_vw);
		}
	}
}

// Obtener el hospital mas cercano al jugador
stock GetHospitalMasCercano(playerid)
{
	new Float:px, Float:py, Float:pz;
	GetPlayerPos(playerid, px, py, pz);

	new hospitalCercano = 0;
	new Float:menorDistancia = 999999.0;

	for(new i = 0; i < MAX_HOSPITALES; i++)
	{
		new Float:distancia = floatsqroot(
			(px - gHospitales[i][0]) * (px - gHospitales[i][0]) +
			(py - gHospitales[i][1]) * (py - gHospitales[i][1])
		);

		if(distancia < menorDistancia)
		{
			menorDistancia = distancia;
			hospitalCercano = i;
		}
	}

	return hospitalCercano;
}

// ================= SISTEMA DE ARMAS VISIBLES EN ESPALDA =================

// Registrar arma en el slot del jugador (llamar cuando obtiene arma)
stock RegistrarArmaJugador(playerid, weaponid)
{
	new slot = GetWeaponSlot(weaponid);
	PlayerArmaSlot[playerid][slot] = weaponid;
	return 1;
}

stock ArmasSerializadasTiene(const armas_str[], weaponid)
{
	if(isnull(armas_str)) return 0;
	new str_copy[256];
	format(str_copy, sizeof(str_copy), "%s", armas_str);

	new token[32];
	new index = 0;
	while(index < strlen(str_copy))
	{
		new pipe_pos = strfind(str_copy, "|", false, index);
		if(pipe_pos == -1) pipe_pos = strlen(str_copy);

		strmid(token, str_copy, index, pipe_pos);
		index = pipe_pos + 1;

		if(strlen(token) > 0)
		{
			new comma_pos = strfind(token, ",");
			if(comma_pos != -1)
			{
				new id_str[8];
				strmid(id_str, token, 0, comma_pos);
				if(strval(id_str) == weaponid) return 1;
			}
		}
	}
	return 0;
}

stock AgregarArmaSerializada(playerid, weaponid)
{
	if(weaponid <= 0) return 0;

	printf("[DEBUG] AgregarArmaSerializada ANTES: playerid=%d, weaponid=%d, armas_actual='%s', isnull=%d",
		playerid, weaponid, PlayerDatos[playerid][armas], isnull(PlayerDatos[playerid][armas]));

	if(ArmasSerializadasTiene(PlayerDatos[playerid][armas], weaponid))
	{
		printf("[DEBUG] AgregarArmaSerializada: arma %d ya existe, no se agrega", weaponid);
		return 1;
	}

	new token[24];
	format(token, sizeof(token), "%d,%d", weaponid, 9999999);

	if(isnull(PlayerDatos[playerid][armas]))
	{
		format(PlayerDatos[playerid][armas], 256, "%s", token);
		printf("[DEBUG] AgregarArmaSerializada: string vacio, creando nuevo: '%s'", PlayerDatos[playerid][armas]);
	}
	else
	{
		// Usar format con buffer temporal en lugar de strcat (strcat no funciona bien con enum arrays)
		new temp_armas[256];
		format(temp_armas, sizeof(temp_armas), "%s|%s", PlayerDatos[playerid][armas], token);
		format(PlayerDatos[playerid][armas], 256, "%s", temp_armas);
		printf("[DEBUG] AgregarArmaSerializada: append exitoso, resultado: '%s'", PlayerDatos[playerid][armas]);
	}

	PlayerDatos[playerid][armas_vacio_valido] = false;
	return 1;
}

// Quitar un arma del string serializado
stock QuitarArmaSerializada(playerid, weaponid)
{
	if(weaponid <= 0) return 0;
	if(isnull(PlayerDatos[playerid][armas])) return 0;

	printf("[DEBUG] QuitarArmaSerializada ANTES: playerid=%d, weaponid=%d, armas='%s'",
		playerid, weaponid, PlayerDatos[playerid][armas]);

	// Construir nuevo string sin el arma especificada
	new nuevo_armas[256];
	nuevo_armas[0] = '\0';

	new str_copy[256];
	format(str_copy, sizeof(str_copy), "%s", PlayerDatos[playerid][armas]);

	new token[32];
	new index = 0;
	new bool:primero = true;

	while(index < strlen(str_copy))
	{
		new pipe_pos = strfind(str_copy, "|", false, index);
		if(pipe_pos == -1) pipe_pos = strlen(str_copy);

		strmid(token, str_copy, index, pipe_pos);
		index = pipe_pos + 1;

		if(strlen(token) > 0)
		{
			new comma_pos = strfind(token, ",");
			if(comma_pos != -1)
			{
				new id_str[8];
				strmid(id_str, token, 0, comma_pos);
				new arma_id = strval(id_str);

				// Solo agregar si NO es el arma que queremos quitar
				if(arma_id != weaponid)
				{
					if(!primero)
					{
						new temp[256];
						format(temp, sizeof(temp), "%s|%s", nuevo_armas, token);
						format(nuevo_armas, sizeof(nuevo_armas), "%s", temp);
					}
					else
					{
						format(nuevo_armas, sizeof(nuevo_armas), "%s", token);
						primero = false;
					}
				}
			}
		}
	}

	// Actualizar el string de armas
	format(PlayerDatos[playerid][armas], 256, "%s", nuevo_armas);

	// Si quedó vacío, marcar como vacío válido
	if(isnull(PlayerDatos[playerid][armas]))
	{
		PlayerDatos[playerid][armas_vacio_valido] = true;
	}

	printf("[DEBUG] QuitarArmaSerializada DESPUES: armas='%s'", PlayerDatos[playerid][armas]);
	return 1;
}

stock GuardarArmasSerializadas(playerid)
{
	if(!PlayerDatos[playerid][logeado]) return 0;
	if(isnull(PlayerDatos[playerid][armas]) && !PlayerDatos[playerid][armas_vacio_valido]) return 0;

	new nombre_jugador[MAX_PLAYER_NAME], query[512];
	GetPlayerName(playerid, nombre_jugador, sizeof(nombre_jugador));
	mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET armas = '%e' WHERE nombre_usuario = '%e'", PlayerDatos[playerid][armas], nombre_jugador);
	mysql_tquery(dbHandle, query);
	printf("[DEBUG] GuardarArmasSerializadas ID %d (%s) - Armas: %s", playerid, nombre_jugador, PlayerDatos[playerid][armas]);
	return 1;
}

// Quitar arma del slot del jugador (llamar cuando pierde arma)
stock QuitarArmaSlotJugador(playerid, weaponid)
{
	new slot = GetWeaponSlot(weaponid);
	PlayerArmaSlot[playerid][slot] = 0;
	return 1;
}

// Resetear todos los slots de armas del jugador
stock ResetearArmasVisibles(playerid)
{
	for(new i = 0; i < 13; i++)
	{
		PlayerArmaSlot[playerid][i] = 0;
	}
	// Quitar todos los objetos de armas attachados
	RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);
	RemovePlayerAttachedObject(playerid, SLOT_ARMA_SMG);
	RemovePlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA);
	RemovePlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA);
	RemovePlayerAttachedObject(playerid, SLOT_ARMA_ASALTO);
	return 1;
}

// Actualizar armas visibles en el cuerpo del jugador
// Muestra las armas que NO tiene en mano como objetos attachados
stock ActualizarArmasVisibles(playerid)
{
	new armaEnMano = GetPlayerWeapon(playerid);

	// ============ ARMAS CUERPO A CUERPO (Slot 1) - Se muestran en la espalda/cintura ============
	// Palo de golf (ID 2) - Modelo 333
	if(armaEnMano != 2 && PlayerArmaSlot[playerid][1] == 2)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 333, 1, 0.067997, -0.188999, 0.063998, -4.000112, 139.299972, 115.199958, 1.0, 1.0, 1.0);
	else if(armaEnMano == 2 && PlayerArmaSlot[playerid][1] == 2)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Porra (ID 3) - Modelo 334
	if(armaEnMano != 3 && PlayerArmaSlot[playerid][1] == 3)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 334, 7, -0.032002, 0.009000, -0.096000, -69.900108, 145.399993, 166.899917, 1.0, 1.0, 1.0);
	else if(armaEnMano == 3 && PlayerArmaSlot[playerid][1] == 3)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Cuchillo (ID 4) - Modelo 335
	if(armaEnMano != 4 && PlayerArmaSlot[playerid][1] == 4)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 335, 7, -0.032002, 0.009000, -0.096000, -69.900108, 145.399993, 166.899917, 1.0, 1.0, 1.0);
	else if(armaEnMano == 4 && PlayerArmaSlot[playerid][1] == 4)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Bate (ID 5) - Modelo 336
	if(armaEnMano != 5 && PlayerArmaSlot[playerid][1] == 5)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 336, 1, 0.067997, -0.188999, 0.063998, -4.000112, 139.299972, 115.199958, 1.0, 1.0, 1.0);
	else if(armaEnMano == 5 && PlayerArmaSlot[playerid][1] == 5)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Pala (ID 6) - Modelo 337
	if(armaEnMano != 6 && PlayerArmaSlot[playerid][1] == 6)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 337, 1, 0.067997, -0.188999, 0.063998, -4.000112, 139.299972, 115.199958, 1.0, 1.0, 1.0);
	else if(armaEnMano == 6 && PlayerArmaSlot[playerid][1] == 6)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Taco de billar (ID 7) - Modelo 338
	if(armaEnMano != 7 && PlayerArmaSlot[playerid][1] == 7)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 338, 1, 0.067997, -0.188999, 0.063998, -4.000112, 139.299972, 115.199958, 1.0, 1.0, 1.0);
	else if(armaEnMano == 7 && PlayerArmaSlot[playerid][1] == 7)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Katana (ID 8) - Modelo 339
	if(armaEnMano != 8 && PlayerArmaSlot[playerid][1] == 8)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 339, 1, 0.067997, -0.188999, 0.063998, -4.000112, 139.299972, 115.199958, 1.0, 1.0, 1.0);
	else if(armaEnMano == 8 && PlayerArmaSlot[playerid][1] == 8)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Motosierra (ID 9) - Modelo 341
	if(armaEnMano != 9 && PlayerArmaSlot[playerid][1] == 9)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_MELEE, 341, 1, 0.076000, -0.160999, 0.179999, -5.499979, 141.900146, 1.099987, 1.0, 1.0, 1.0);
	else if(armaEnMano == 9 && PlayerArmaSlot[playerid][1] == 9)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// Limpiar slot si no tiene ninguna arma cuerpo a cuerpo
	if(PlayerArmaSlot[playerid][1] < 2 || PlayerArmaSlot[playerid][1] > 9)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_MELEE);

	// ============ SMGs (Slot 4) - Se muestran en la pierna ============
	// Micro SMG (ID 28) - Modelo 352
	if(armaEnMano != 28 && PlayerArmaSlot[playerid][4] == 28)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_SMG, 352, 7, 0.018998, -0.060998, -0.067000, -74.499992, 11.800035, 9.500157, 1.0, 1.0, 1.0);
	else if(armaEnMano == 28 && PlayerArmaSlot[playerid][4] == 28)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_SMG);

	// MP5 (ID 29) - Modelo 353
	if(armaEnMano != 29 && PlayerArmaSlot[playerid][4] == 29)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_SMG, 353, 7, 0.018998, -0.060998, -0.067000, -74.499992, 11.800035, 9.500157, 1.0, 1.0, 1.0);
	else if(armaEnMano == 29 && PlayerArmaSlot[playerid][4] == 29)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_SMG);

	// Tec-9 (ID 32) - Modelo 372
	if(armaEnMano != 32 && PlayerArmaSlot[playerid][4] == 32)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_SMG, 372, 7, 0.018998, -0.060998, -0.067000, -74.499992, 11.800035, 9.500157, 1.0, 1.0, 1.0);
	else if(armaEnMano == 32 && PlayerArmaSlot[playerid][4] == 32)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_SMG);

	// Limpiar slot si no tiene SMG
	if(PlayerArmaSlot[playerid][4] != 28 && PlayerArmaSlot[playerid][4] != 29 && PlayerArmaSlot[playerid][4] != 32)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_SMG);

	// ============ ESCOPETAS (Slot 3) - Se muestran en la espalda ============
	// Escopeta (ID 25) - Modelo 349
	if(armaEnMano != 25 && PlayerArmaSlot[playerid][3] == 25)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA, 349, 1, 0.195999, -0.102999, 0.088999, 172.099899, -137.700027, 0.800023, 1.0, 1.0, 1.0);
	else if(armaEnMano == 25 && PlayerArmaSlot[playerid][3] == 25)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA);

	// Sawnoff (ID 26) - Modelo 350
	if(armaEnMano != 26 && PlayerArmaSlot[playerid][3] == 26)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA, 350, 1, 0.195999, -0.102999, 0.088999, 172.099899, -137.700027, 0.800023, 1.0, 1.0, 1.0);
	else if(armaEnMano == 26 && PlayerArmaSlot[playerid][3] == 26)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA);

	// Combat Shotgun (ID 27) - Modelo 351
	if(armaEnMano != 27 && PlayerArmaSlot[playerid][3] == 27)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA, 351, 1, 0.195999, -0.102999, 0.088999, 172.099899, -137.700027, 0.800023, 1.0, 1.0, 1.0);
	else if(armaEnMano == 27 && PlayerArmaSlot[playerid][3] == 27)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA);

	// ============ RIFLES (Slot 6) - Se muestran en la espalda ============
	// Rifle Country (ID 33) - Modelo 357
	if(armaEnMano != 33 && PlayerArmaSlot[playerid][6] == 33)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA, 357, 1, 0.195999, -0.102999, 0.088999, 172.099899, -137.700027, 0.800023, 1.0, 1.0, 1.0);
	else if(armaEnMano == 33 && PlayerArmaSlot[playerid][6] == 33)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA);

	// Sniper (ID 34) - Modelo 358
	if(armaEnMano != 34 && PlayerArmaSlot[playerid][6] == 34)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA, 358, 1, 0.195999, -0.102999, 0.088999, 172.099899, -137.700027, 0.800023, 1.0, 1.0, 1.0);
	else if(armaEnMano == 34 && PlayerArmaSlot[playerid][6] == 34)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA);

	// Limpiar slot si no tiene escopeta/rifle
	if((PlayerArmaSlot[playerid][3] < 25 || PlayerArmaSlot[playerid][3] > 27) &&
		(PlayerArmaSlot[playerid][6] != 33 && PlayerArmaSlot[playerid][6] != 34))
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ESCOPETA);

	// ============ RIFLES DE ASALTO (Slot 5) - Se muestran en la espalda ============
	// AK-47 (ID 30) - Modelo 355
	if(armaEnMano != 30 && PlayerArmaSlot[playerid][5] == 30)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_ASALTO, 355, 1, 0.192999, -0.075999, -0.105000, -4.499993, 25.899999, -171.699859, 1.0, 1.0, 1.0);
	else if(armaEnMano == 30 && PlayerArmaSlot[playerid][5] == 30)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ASALTO);

	// M4 (ID 31) - Modelo 356
	if(armaEnMano != 31 && PlayerArmaSlot[playerid][5] == 31)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_ASALTO, 356, 1, 0.192999, -0.075999, -0.105000, -4.499993, 25.899999, -171.699859, 1.0, 1.0, 1.0);
	else if(armaEnMano == 31 && PlayerArmaSlot[playerid][5] == 31)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ASALTO);

	// Limpiar slot si no tiene rifle de asalto
	if(PlayerArmaSlot[playerid][5] != 30 && PlayerArmaSlot[playerid][5] != 31)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_ASALTO);

	// ============ PISTOLAS (Slot 2) - Se muestran en la pierna ============
	// 9mm (ID 22) - Modelo 346
	if(armaEnMano != 22 && PlayerArmaSlot[playerid][2] == 22)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA, 346, 8, 0.018998, -0.017999, 0.138999, 167.299987, -81.500083, -76.099929, 1.0, 1.0, 1.0);
	else if(armaEnMano == 22 && PlayerArmaSlot[playerid][2] == 22)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA);

	// Silenced 9mm (ID 23) - Modelo 347
	if(armaEnMano != 23 && PlayerArmaSlot[playerid][2] == 23)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA, 347, 8, 0.018998, -0.017999, 0.138999, 167.299987, -81.500083, -76.099929, 1.0, 1.0, 1.0);
	else if(armaEnMano == 23 && PlayerArmaSlot[playerid][2] == 23)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA);

	// Desert Eagle (ID 24) - Modelo 348
	if(armaEnMano != 24 && PlayerArmaSlot[playerid][2] == 24)
		SetPlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA, 348, 8, 0.018998, -0.017999, 0.138999, 167.299987, -81.500083, -76.099929, 1.0, 1.0, 1.0);
	else if(armaEnMano == 24 && PlayerArmaSlot[playerid][2] == 24)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA);

	// Limpiar slot si no tiene pistola
	if(PlayerArmaSlot[playerid][2] < 22 || PlayerArmaSlot[playerid][2] > 24)
		RemovePlayerAttachedObject(playerid, SLOT_ARMA_PISTOLA);

	return 1;
}




public OnPlayerRequestClass(playerid, classid)
{
	if(PlayerDatos[playerid][logeado])
	{
		// 1. Si tiene un hospital asignado (muerte), respawnear ahí
		if(PlayerDatos[playerid][spawn_hospital] != -1)
		{
			new hid = PlayerDatos[playerid][spawn_hospital];
			SetSpawnInfo(playerid, 0, PlayerDatos[playerid][skin],
				gHospitales[hid][0], gHospitales[hid][1], gHospitales[hid][2], gHospitales[hid][3],
				0, 0, 0, 0, 0, 0);
		}
		// 2. Si es un registro nuevo (coords 0.0), ir al spawn default
		else if(PlayerDatos[playerid][pos_x] > 1.0 || PlayerDatos[playerid][pos_x] < -1.0)
		{
			// Posición guardada
			SetSpawnInfo(playerid, 0, PlayerDatos[playerid][skin], PlayerDatos[playerid][pos_x], PlayerDatos[playerid][pos_y], PlayerDatos[playerid][pos_z], PlayerDatos[playerid][angulo], 0, 0, 0, 0, 0, 0);
		}
		else
		{
			// Spawn default
			SetSpawnInfo(playerid, 0, PlayerDatos[playerid][skin], 1129.0317, -1466.7166, 15.7466, 0.7837, 0, 0, 0, 0, 0, 0);
		}
		SpawnPlayer(playerid);
		return 0;
	}
	else if(GetPlayerVirtualWorld(playerid) >= 10)
	{
		// Si está en el proceso de REGISTRO (aislado en VW), ocultar botones de Spawn
		return 0; // Ocultar selector nativo
	}

	// Configuración para el Selector de Personajes (AddPlayerClass)
	// Posiciona al jugador y la cámara para ver a la actriz (en -716.8) y al personaje (en -714.8)
	SetPlayerPos(playerid, -714.8857, 492.6646, 1373.8448);
	SetPlayerFacingAngle(playerid, 270.0); // Mirando hacia la actriz (Oeste)

	return 1;
}

// Re-aplicar animaciones persistentes a los actores cuando entran en rango del jugador
public OnDynamicActorStreamIn(actorid, forplayerid)
{
	if(actorid == pLoginActorDancer[forplayerid]) {
		ApplyDynamicActorAnimation(actorid, "DANCING", "dan_left_A", 4.1, 1, 0, 0, 0, 0);
	}
	else if(actorid == pLoginActorSmoker[forplayerid]) {
		ApplyDynamicActorAnimation(actorid, "SMOKING", "M_smklean_loop", 4.1, 1, 0, 0, 0, 0);
	}
	else if(actorid == pLoginActorActress[forplayerid]) {
		ApplyDynamicActorAnimation(actorid, "SUNBATHE", "ParkSit_W_idleA", 4.0, 1, 1, 1, 1, 0);
	}
	return 1;
}

public OnPlayerEditAttachedObject(playerid, response, index, modelid, boneid, Float:fOffsetX, Float:fOffsetY, Float:fOffsetZ, Float:fRotX, Float:fRotY, Float:fRotZ, Float:fScaleX, Float:fScaleY, Float:fScaleZ)
{
	new prenda_idx = gEditandoPrendaID[playerid];

	if(response) // Guardó los cambios
	{
		PlayerPrendas[playerid][prenda_idx][p_pos_x] = fOffsetX;
		PlayerPrendas[playerid][prenda_idx][p_pos_y] = fOffsetY;
		PlayerPrendas[playerid][prenda_idx][p_pos_z] = fOffsetZ;
		PlayerPrendas[playerid][prenda_idx][p_rot_x] = fRotX;
		PlayerPrendas[playerid][prenda_idx][p_rot_y] = fRotY;
		PlayerPrendas[playerid][prenda_idx][p_rot_z] = fRotZ;
		PlayerPrendas[playerid][prenda_idx][p_scale_x] = fScaleX;
		PlayerPrendas[playerid][prenda_idx][p_scale_y] = fScaleY;
		PlayerPrendas[playerid][prenda_idx][p_scale_z] = fScaleZ;

		// Guardar en DB
		new query[512];
		mysql_format(dbHandle, query, sizeof(query),
			"UPDATE prendas SET pos_x=%f, pos_y=%f, pos_z=%f, rot_x=%f, rot_y=%f, rot_z=%f, scale_x=%f, scale_y=%f, scale_z=%f WHERE id=%d",
			fOffsetX, fOffsetY, fOffsetZ, fRotX, fRotY, fRotZ, fScaleX, fScaleY, fScaleZ, PlayerPrendas[playerid][prenda_idx][prenda_db_id]);
		mysql_tquery(dbHandle, query);

		SendClientMessage(playerid, COLOR_VERDE, "Posición del accesorio guardada correctamente.");
	}
	else // Canceló
	{
		// Restaurar posición original
		AplicarPrendaAtada(playerid, prenda_idx);
		SendClientMessage(playerid, COLOR_ROJO, "Ajuste de accesorio cancelado.");
	}
	return 1;
}


public OnPlayerConnect(playerid)
{
	// Precarga de librerías de animación para actores y login
	ApplyAnimation(playerid, "DANCING", "null", 4.0, 0, 0, 0, 0, 0);
	ApplyAnimation(playerid, "SMOKING", "null", 4.0, 0, 0, 0, 0, 0);
	ApplyAnimation(playerid, "CRACK", "null", 4.0, 0, 0, 0, 0, 0);
	ApplyAnimation(playerid, "SUNBATHE", "null", 4.0, 0, 0, 0, 0, 0);
	// Arreglo comisaría en mapeo
	RemoveBuildingForPlayer(playerid, 620, 1541.4531, -1642.0313, 13.0469, 0.25);

	pHeridoLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
	pAdminLabel[playerid] = Text3D:INVALID_3DTEXT_ID;

	// Pre-cargar librerías de animaciones para que funcionen al primer intento
	ApplyAnimation(playerid, "CARRY", "null", 4.0, 0, 0, 0, 0, 0);
	ApplyAnimation(playerid, "BOMBER", "null", 4.0, 0, 0, 0, 0, 0);

	// ============== Mapeos trabajo sin definir (transportes) ===========
	RemoveBuildingForPlayer(playerid, 5935, 1120.1563, -1303.4531, 18.5703, 0.25);
	RemoveBuildingForPlayer(playerid, 5737, 1120.1563, -1303.4531, 18.5703, 0.25);
	RemoveBuildingForPlayer(playerid, 5822, 1123.8203, -1198.8516, 25.7188, 0.25);

	// ====================================================================
	// Resetear datos
	PlayerDatos[playerid][registrado] = false;
	PlayerDatos[playerid][logeado] = false;
	PlayerDatos[playerid][sexo] = -1;
	PlayerDatos[playerid][correo][0] = '\0';
	PlayerDatos[playerid][paso_registro] = 0;
	PlayerDatos[playerid][nivel] = 1; // Nivel 1 por defecto
	PlayerDatos[playerid][paydays] = 0;
	PlayerDatos[playerid][crack] = 0; // Sin crack al conectar
	PlayerDatos[playerid][armas][0] = '\0';
	PlayerDatos[playerid][armas_vacio_valido] = false;
	PlayerDatos[playerid][spawn_hospital] = -1; // Sin hospital asignado
	PlayerDatos[playerid][agonizando] = false;
	PlayerDatos[playerid][agonizado_desde] = 0;
	PlayerDatos[playerid][agonizado_x] = 0.0;
	PlayerDatos[playerid][agonizado_y] = 0.0;

	// Inicializar variables de teléfono (Session)
	pCallState[playerid] = ESTADO_LIBRE;
	pCallPartner[playerid] = INVALID_PLAYER_ID;
	pCallTime[playerid] = 0;
	pCallTimer[playerid] = 0;
	PlayerDatos[playerid][tiene_guia] = false;
	PlayerDatos[playerid][regalo_recibido] = false; // Resetear regalo
	PlayerDatos[playerid][agonizado_z] = 0.0;
	if(PaydayTimer[playerid]) { KillTimer(PaydayTimer[playerid]); PaydayTimer[playerid] = 0; }
	SetPlayerColor(playerid, COLOR_BLANCO); // Nombre en blanco por defecto

	// Ocultar marcadores del mapa para todos los jugadores (no se conocen)
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i))
		{
			// Ocultar al nuevo jugador para todos los demás
			SetPlayerMarkerForPlayer(i, playerid, (GetPlayerColor(playerid) & 0xFFFFFF00)); // Sin alpha = invisible
			// Ocultar a todos los demás para el nuevo jugador
			SetPlayerMarkerForPlayer(playerid, i, (GetPlayerColor(i) & 0xFFFFFF00));
		}
	}

	// Resetear sistema de armas visibles
	ResetearArmasVisibles(playerid);

	// Resetear ofertas de venta
	LimpiarOferta(playerid);


	// Verificar si el usuario existe en la base de datos y obtener skin
	new nombre_con[MAX_PLAYER_NAME], query[256];
	GetPlayerName(playerid, nombre_con, sizeof(nombre_con));
	format(query, sizeof(query), "SELECT COUNT(*) as existe, COALESCE(MAX(skin), 0) as skin_guardado FROM usuarios WHERE nombre_usuario = '%s'", nombre_con);
	mysql_tquery(dbHandle, query, "OnCheckUsuarioConexion", "i", playerid);

	// Cargar vehículo del jugador
	CargarVehiculoJugador(playerid);
	// Mostrar el Header de bienvenida
	TextDrawShowForPlayer(playerid, gCineBarTop);
	TextDrawShowForPlayer(playerid, gCineBarBottom);

	// Pre-eliminar actor de login si existía
	if(pLoginActorID[playerid] != 0 && IsValidDynamicActor(pLoginActorID[playerid])) {
		DestroyDynamicActor(pLoginActorID[playerid]);
	}
	pLoginActorID[playerid] = 0;

	// Ocultar UI para Login (Modo Espectador Nativo)
	TogglePlayerSpectating(playerid, 1);

	// Aislamiento Inmediato: Virtual World único y posición en Liberty City room
	SetPlayerVirtualWorld(playerid, playerid + 10);
	SetPlayerPos(playerid, -716.85, 495.82, 1373.33);

	// Configurar cámara inicial FRENTE a la escena (v8 - Slide Back)
	SetPlayerCameraPos(playerid, -708.5, 494.5, 1376.2471);
	SetPlayerCameraLookAt(playerid, -712.4973, 494.4650, 1376.0165);

	// Ambiente de nieve inicial (sin viento)
	SetPlayerTime(playerid, 0, 0);
	SetPlayerWeather(playerid, 0);

	// Crear objetos de nieve iniciales para visibilidad inmediata (Acrecentado para mayor densidad)
	if(pLoginSnow[playerid] != 0 && IsValidDynamicObject(pLoginSnow[playerid])) DestroyDynamicObject(pLoginSnow[playerid]);
	if(pLoginSnow2[playerid] != 0 && IsValidDynamicObject(pLoginSnow2[playerid])) DestroyDynamicObject(pLoginSnow2[playerid]);
	if(pLoginSnow3[playerid] != 0 && IsValidDynamicObject(pLoginSnow3[playerid])) DestroyDynamicObject(pLoginSnow3[playerid]);
	if(pLoginSnow4[playerid] != 0 && IsValidDynamicObject(pLoginSnow4[playerid])) DestroyDynamicObject(pLoginSnow4[playerid]);
	if(pLoginSnow5[playerid] != 0 && IsValidDynamicObject(pLoginSnow5[playerid])) DestroyDynamicObject(pLoginSnow5[playerid]);
	if(pLoginSnow6[playerid] != 0 && IsValidDynamicObject(pLoginSnow6[playerid])) DestroyDynamicObject(pLoginSnow6[playerid]);

	pLoginSnow[playerid] = CreateDynamicObject(18864, -718.0, 492.0, 1373.0 + 4.0, 0.0, 0.0, 0.0, -1, -1, playerid);
	pLoginSnow2[playerid] = CreateDynamicObject(18864, -725.0, 495.0, 1373.0 + 7.0, 0.0, 0.0, 0.0, -1, -1, playerid);
	pLoginSnow3[playerid] = CreateDynamicObject(18864, -710.0, 494.0, 1373.0 + 5.0, 0.0, 0.0, 0.0, -1, -1, playerid);
	pLoginSnow4[playerid] = CreateDynamicObject(18864, -714.0, 498.0, 1373.0 + 6.0, 0.0, 0.0, 0.0, -1, -1, playerid);
	pLoginSnow5[playerid] = CreateDynamicObject(18864, -705.0, 490.0, 1373.0 + 4.0, 0.0, 0.0, 0.0, -1, -1, playerid);
	pLoginSnow6[playerid] = CreateDynamicObject(18864, -715.0, 490.0, 1373.0 + 3.0, 0.0, 0.0, 0.0, -1, -1, playerid);

	// Restaurar Velocímetro Nativo (Creación)
	CreateNativeRoundedSpeedo(playerid);

	// ================================
	// BARRA DE PROGRESO DE NIVEL (3 Capas)
	// ================================

	// Posición base de la barra (ANCHO COMPLETO)
	new Float:barra_x = 0.0;      // Posición X inicial (borde izquierdo)
	new Float:barra_y = 443.0;    // Posición Y (parte inferior visible)
	new Float:barra_ancho = 640.0; // Ancho total de la pantalla (100%)
	new Float:barra_alto = 5.5;    // Alto de la barra (más alta)

	// CAPA 0: Borde negro (fondo oscuro)
	pBarraNivel[playerid][0] = CreatePlayerTextDraw(playerid, barra_x, barra_y, "_");
	PlayerTextDrawUseBox(playerid, pBarraNivel[playerid][0], 1);
	PlayerTextDrawTextSize(playerid, pBarraNivel[playerid][0], barra_x + barra_ancho, 0.0);
	PlayerTextDrawLetterSize(playerid, pBarraNivel[playerid][0], 1.0, barra_alto / 8.3);
	PlayerTextDrawBoxColor(playerid, pBarraNivel[playerid][0], COLOR_BARRA_BORDE);

	// CAPA 1: Fondo gris (barra vacía)
	pBarraNivel[playerid][1] = CreatePlayerTextDraw(playerid, barra_x + 1.84, barra_y + 2.20, "_");
	PlayerTextDrawUseBox(playerid, pBarraNivel[playerid][1], 1);
	PlayerTextDrawTextSize(playerid, pBarraNivel[playerid][1], barra_x + barra_ancho - 2.0, 0.0);
	PlayerTextDrawLetterSize(playerid, pBarraNivel[playerid][1], 1.0, barra_alto / 10.0 - 0.15);
	PlayerTextDrawBoxColor(playerid, pBarraNivel[playerid][1], COLOR_BARRA_FONDO);

	// CAPA 2: Barra de progreso (relleno - se actualiza dinámicamente)
	pBarraNivel[playerid][2] = CreatePlayerTextDraw(playerid, barra_x + 1.84, barra_y + 2.20, "_");
	PlayerTextDrawUseBox(playerid, pBarraNivel[playerid][2], 1);
	PlayerTextDrawTextSize(playerid, pBarraNivel[playerid][2], pb_percent(barra_x, barra_ancho, 100.0, 1.0), 0.0);
	PlayerTextDrawLetterSize(playerid, pBarraNivel[playerid][2], 1.0, barra_alto / 10.0 - 0.15);
	PlayerTextDrawBoxColor(playerid, pBarraNivel[playerid][2], COLOR_BARRA_LLENA);

	// Nota: NO mostrar las capas aquí. Se mostrarán en ActualizarNivelHUD tras login/spawn.
	// ================================

	return 1;
}


public OnPlayerDisconnect(playerid, reason)
{
	gArmasRetryPending[playerid] = false;

	// Limpiar etiqueta de herido
	if(pHeridoLabel[playerid] != Text3D:INVALID_3DTEXT_ID)
	{
		Delete3DTextLabel(pHeridoLabel[playerid]);
		pHeridoLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
	}

	// Limpieza de Actores Cinemáticos de Login
	if(pLoginActorID[playerid] != 0 && IsValidDynamicActor(pLoginActorID[playerid])) DestroyDynamicActor(pLoginActorID[playerid]);
	if(pLoginActorDancer[playerid] != 0 && IsValidDynamicActor(pLoginActorDancer[playerid])) DestroyDynamicActor(pLoginActorDancer[playerid]);
	if(pLoginActorSmoker[playerid] != 0 && IsValidDynamicActor(pLoginActorSmoker[playerid])) DestroyDynamicActor(pLoginActorSmoker[playerid]);
	if(pLoginActorActress[playerid] != 0 && IsValidDynamicActor(pLoginActorActress[playerid])) DestroyDynamicActor(pLoginActorActress[playerid]);
	pLoginActorDancer[playerid] = 0;
	pLoginActorSmoker[playerid] = 0;
	pLoginActorActress[playerid] = 0;
	pLoginActorSmoker[playerid] = 0;
	// Limpiar etiqueta de rol
	if(pAdminLabel[playerid] != Text3D:INVALID_3DTEXT_ID)
	{
		Delete3DTextLabel(pAdminLabel[playerid]);
		pAdminLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
	}
	// Limpiar timer de agonia
	if(AgoniaTimer[playerid])
	{
		KillTimer(AgoniaTimer[playerid]);
		AgoniaTimer[playerid] = 0;
	}
	if(PaydayTimer[playerid])
	{
		KillTimer(PaydayTimer[playerid]);
		PaydayTimer[playerid] = 0;
	}
	PlayerDatos[playerid][agonizando] = false;

	// Destruir TextDraws de la Barra de Nivel (3 capas)
	for(new i = 0; i < 3; i++)
	{
		if(pBarraNivel[playerid][i] != PlayerText:INVALID_TEXT_DRAW)
		{
			PlayerTextDrawDestroy(playerid, pBarraNivel[playerid][i]);
			pBarraNivel[playerid][i] = PlayerText:INVALID_TEXT_DRAW;
		}
	}

	// Destruir Velocímetro Nativo
	DestroyNativeSpeedo(playerid);

	// Guardar todos los vehículos del jugador (Multi-Slot)
	for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++)
	{
		if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID)
		{
			GuardarVehiculoPropio(playerid, i);
			DestroyVehicle(PlayerVehiculoID[playerid][i]);
			PlayerVehiculoID[playerid][i] = INVALID_VEHICLE_ID;
		}
	}
	gJugadorRobandoHasta[playerid] = 0;

	// Guardar usuario al desconectar.
	// OJO: En OnPlayerDisconnect, SA-MP puede devolver 0 armas en GetPlayerWeaponData.
	// Por eso NO recalculamos aquí; usamos lo último guardado en PlayerDatos[playerid][armas].
	if(PlayerDatos[playerid][registrado] && !PlayerDatos[playerid][agonizando])
	{
		GuardarUsuario(playerid);
	}

	// Destruir objeto de nieve de login si existe
	if(pLoginSnow[playerid] != 0 && IsValidDynamicObject(pLoginSnow[playerid])) {
		DestroyDynamicObject(pLoginSnow[playerid]);
		pLoginSnow[playerid] = 0;
	}
	if(pLoginSnow2[playerid] != 0 && IsValidDynamicObject(pLoginSnow2[playerid])) {
		DestroyDynamicObject(pLoginSnow2[playerid]);
		pLoginSnow2[playerid] = 0;
	}

	// Resetear variables
	VehiculoArrancando[playerid] = false;

	// Limpiar timer de cargos si existe
	if(gLimpiezaCargosTimer[playerid] != 0)
	{
		KillTimer(gLimpiezaCargosTimer[playerid]);
		gLimpiezaCargosTimer[playerid] = 0;
	}

	// Limpiar timer de lobby de dinero (Admin)
	if(gAdminLobbyTimer[playerid] != 0)
	{
		KillTimer(gAdminLobbyTimer[playerid]);
		gAdminLobbyTimer[playerid] = 0;
	}
	gAdminLobby[playerid] = false;

	// Limpieza de pickups
	for(new i = 0; i < MAX_LOBBY_PICKUPS; i++)
	{
		if(gLobbyPickup[i] != -1) {
			DestroyDynamicPickup(gLobbyPickup[i]);
			gLobbyPickup[i] = -1;
		}
		if(gLobbyLabel[i] != -1) {
			DestroyDynamic3DTextLabel(Text3D:gLobbyLabel[i]);
			gLobbyLabel[i] = -1;
		}
	}

	return 1;
}

forward LimpiarCargos_Robo(playerid);
public LimpiarCargos_Robo(playerid)
{
	SetPlayerWantedLevel(playerid, 0);
	ActualizarMarcadorMapa(playerid);
	gLimpiezaCargosTimer[playerid] = 0;
	SendClientMessage(playerid, COLOR_BLANCO, "La policía te ha perdido el rastro. Tus cargos han sido eliminados.");
	return 1;
}

// Guardar armas del jugador en la variable PlayerDatos[playerid][armas] Y en la base de datos
forward GuardarArmasJugador(playerid);
public GuardarArmasJugador(playerid)
{
	new str_armas[256] = "";
	new weaponid, ammo, count = 0;

	for(new i = 0; i <= 12; i++)
	{
		GetPlayerWeaponData(playerid, i, weaponid, ammo);
		// No dependemos de ammo > 0: con munición infinita/ciertos tipos de arma puede venir en 0.
		if(weaponid > 0)
		{
			if(count > 0) strcat(str_armas, "|");
			new temp[32];
			format(temp, sizeof(temp), "%d,%d", weaponid, 9999999);
			strcat(str_armas, temp);
			count++;
		}
	}

	// Si el snapshot viene vacío pero NO es un vacío válido (drop/muerte),
	// NO sobrescribir PlayerDatos[playerid][armas] ni pisar BD.
	// Esto puede pasar justo después de GivePlayerWeapon/ResetPlayerWeapons.
	if(count == 0 && !PlayerDatos[playerid][armas_vacio_valido])
	{
		if(PlayerDatos[playerid][logeado] && !gArmasRetryPending[playerid])
		{
			gArmasRetryPending[playerid] = true;
			SetTimerEx("GuardarArmasJugadorRetry", 300, false, "i", playerid);
		}
		printf("[DEBUG] GuardarArmasJugador: snapshot vacío ignorado (no pisa memoria/BD) - playerid %d", playerid);
		printf("[DEBUG] GuardarArmasJugador ID %d - Armas: %s (count: %d)", playerid, str_armas, count);
		return 1;
	}

	// Limpiar llamadas activas al desconectar
	if(pCallState[playerid] != ESTADO_LIBRE) {
		new partner = pCallPartner[playerid];
		if(IsPlayerConnected(partner) && (pCallState[partner] == ESTADO_EN_LLAMADA || pCallState[partner] == ESTADO_LLAMANDO || pCallState[partner] == ESTADO_RECIBIENDO)) {
			// Avisar al otro
			SendClientMessage(partner, COLOR_ROJO, "Se ha perdido la conexión de la llamada.");
			FinalizarLlamada(partner); // Stop timer and reset state
		}
		if(pCallTimer[playerid]) KillTimer(pCallTimer[playerid]);
		pCallTimer[playerid] = 0;
		pCallState[playerid] = ESTADO_LIBRE;
	}

	// Guardar en variable del jugador
	format(PlayerDatos[playerid][armas], 256, "%s", str_armas);
	// Si hay armas, cualquier estado de "vacío válido" deja de aplicar.
	if(count > 0) PlayerDatos[playerid][armas_vacio_valido] = false;

	// Guardar inmediatamente en la base de datos.
	// Importante: NO escribir armas='' salvo que sea un vacío válido (drop/muerte).
	if(PlayerDatos[playerid][logeado] && (count > 0 || PlayerDatos[playerid][armas_vacio_valido]))
	{
		new query[512], nombre_jugador[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre_jugador, sizeof(nombre_jugador));
		mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET armas = '%e' WHERE nombre_usuario = '%e'", str_armas, nombre_jugador);
		mysql_tquery(dbHandle, query);
	}
	gArmasRetryPending[playerid] = false;

	printf("[DEBUG] GuardarArmasJugador ID %d - Armas: %s (count: %d)", playerid, str_armas, count);
	return 1;
}

public GuardarArmasJugadorRetry(playerid)
{
	gArmasRetryPending[playerid] = false;
	if(!IsPlayerConnected(playerid) || !PlayerDatos[playerid][logeado]) return 1;
	return GuardarArmasJugador(playerid);
}

// Callback para manejar la conexión del usuario (Login/Registro)
forward OnCheckUsuarioConexion(playerid);
public OnCheckUsuarioConexion(playerid)
{
	printf("[DEBUG] OnCheckUsuarioConexion (dbHandle: %d) - Check para playerid: %d", _:dbHandle, playerid);

	new existe = 0;

	// Verificar filas
	new rows;
	cache_get_row_count(rows);
	if(rows == 0) {
		printf("[DEBUG] OnCheckUsuarioConexion: Sin resultados.");
		return 1;
	}

	cache_get_value_name_int(0, "existe", existe);

	printf("[DEBUG] Resultado COUNT(*): %d", existe);

	if(existe > 0)
	{
		PlayerDatos[playerid][registrado] = true;
		LimpiarChat(playerid);

		// VISTA 1: Actores
		SetPlayerCameraPos(playerid, -708.5, 494.5, 1376.2471);
		SetPlayerCameraLookAt(playerid, -712.4973, 494.4650, 1376.0165);

		// Reproducir música de login
		PlayAudioStreamForPlayer(playerid, LOGIN_MUSIC_URL);
		LimpiarChat(playerid);

		// DEMORA CINEMÁTICA: 1.5 segundos antes de mostrar el diálogo
		SetTimerEx("ShowLoginDialog", 1500, false, "i", playerid);
	}
	else
	{
		// NO está registrado, proceed con lógica de registro
		// Validar formato de nombre de usuario
		new nombre_reg[MAX_PLAYER_NAME];
		GetPlayerName(playerid, nombre_reg, sizeof(nombre_reg));
		if(strcmp(nombre_reg, "Tato", true) != 0)
		{
			// Debe tener formato Nombre_Apellido, mínimo 3 caracteres antes y después del guion bajo
			new pos_guion = strfind(nombre_reg, "_");
			new len = strlen(nombre_reg);
			if(pos_guion == -1 || pos_guion < 3 || (len - pos_guion - 1) < 3)
			{
				LimpiarChat(playerid);
				new msg[256];
				format(msg, sizeof(msg), "{33FF33}Formato requerido:{FFFFFF}\n\n- Nombre_Apellido (ejemplo: Juan_Perez)\n- Mínimo 3 caracteres antes y después del guion bajo\n- Solo letras y un guion bajo\n\nPor favor, reingresa al servidor con un nombre válido.");
				ShowPlayerDialog(playerid, 9001, DIALOG_STYLE_MSGBOX, "Nombre inválido", msg, "Salir", "");
				return 1;
			}
		}
		// VISTA 1: Actores
		SetPlayerCameraPos(playerid, -708.5, 494.5, 1376.2471);
		SetPlayerCameraLookAt(playerid, -712.4973, 494.4650, 1376.0165);

		// Reproducir música de registro
		PlayAudioStreamForPlayer(playerid, LOGIN_MUSIC_URL);
		LimpiarChat(playerid);

		// DEMORA CINEMÁTICA: 1.5 segundos antes de mostrar el diálogo de registro
		SetTimerEx("ShowRegisterDialog", 1500, false, "i", playerid);
	}
	return 1;
}

public ShowLoginDialog(playerid)
{
	if(!IsPlayerConnected(playerid)) return 1;

	// Solo setear cámara si no estamos ya en el flujo
	if(PlayerDatos[playerid][logeado] == false)
	{
		SetPlayerPos(playerid, -716.85, 495.82, 1373.33);
		SetPlayerCameraPos(playerid, -708.5, 494.5, 1376.2471);
		SetPlayerCameraLookAt(playerid, -712.4973, 494.4650, 1376.0165);
	}

	// Crear actores cinemáticos individuales para este jugador (Vistos solo por él en su VW)
	if(pLoginActorDancer[playerid] != 0 && IsValidDynamicActor(pLoginActorDancer[playerid])) DestroyDynamicActor(pLoginActorDancer[playerid]);
	if(pLoginActorSmoker[playerid] != 0 && IsValidDynamicActor(pLoginActorSmoker[playerid])) DestroyDynamicActor(pLoginActorSmoker[playerid]);
	if(pLoginActorActress[playerid] != 0 && IsValidDynamicActor(pLoginActorActress[playerid])) DestroyDynamicActor(pLoginActorActress[playerid]);

	pLoginActorDancer[playerid] = CreateDynamicActor(147, -715.9166, 496.1463, 1373.3322, 257.7488, 1, 100.0, GetPlayerVirtualWorld(playerid));
	ApplyDynamicActorAnimation(pLoginActorDancer[playerid], "DANCING", "dan_left_A", 4.1, 1, 0, 0, 0, 0);

	pLoginActorSmoker[playerid] = CreateDynamicActor(101, -719.0292, 495.3458, 1373.3322, 260.5688, 1, 100.0, GetPlayerVirtualWorld(playerid));
	ApplyDynamicActorAnimation(pLoginActorSmoker[playerid], "SMOKING", "M_smklean_loop", 4.1, 1, 0, 0, 0, 0);

	pLoginActorActress[playerid] = CreateDynamicActor(152, -716.8857, 492.6646, 1373.8448, 358.4838, 1, 100.0, GetPlayerVirtualWorld(playerid));
	ApplyDynamicActorAnimation(pLoginActorActress[playerid], "SUNBATHE", "ParkSit_W_idleA", 4.0, 1, 1, 1, 1, 0);

	ShowPlayerDialog(playerid, 2000, DIALOG_STYLE_PASSWORD, "Iniciar sesión", "Ingresa tu contraseña:", "Aceptar", "Salir");
	return 1;
}

public ShowRegisterDialog(playerid)
{
	if(!IsPlayerConnected(playerid)) return 1;

	// Solo setear cámara si no estamos ya en el flujo
	if(PlayerDatos[playerid][paso_registro] == 0)
	{
		SetPlayerPos(playerid, -716.85, 495.82, 1373.33);
		SetPlayerCameraPos(playerid, -708.5, 494.5, 1376.2471);
		SetPlayerCameraLookAt(playerid, -712.4973, 494.4650, 1376.0165);
	}

	// Crear actores cinemáticos individuales para este jugador
	if(pLoginActorDancer[playerid] != 0 && IsValidDynamicActor(pLoginActorDancer[playerid])) DestroyDynamicActor(pLoginActorDancer[playerid]);
	if(pLoginActorSmoker[playerid] != 0 && IsValidDynamicActor(pLoginActorSmoker[playerid])) DestroyDynamicActor(pLoginActorSmoker[playerid]);
	if(pLoginActorActress[playerid] != 0 && IsValidDynamicActor(pLoginActorActress[playerid])) DestroyDynamicActor(pLoginActorActress[playerid]);

	pLoginActorDancer[playerid] = CreateDynamicActor(147, -715.9166, 496.1463, 1373.3322, 257.7488, 1, 100.0, GetPlayerVirtualWorld(playerid));
	ApplyDynamicActorAnimation(pLoginActorDancer[playerid], "DANCING", "dan_left_A", 4.1, 1, 0, 0, 0, 0);

	pLoginActorSmoker[playerid] = CreateDynamicActor(101, -719.0292, 495.3458, 1373.3322, 260.5688, 1, 100.0, GetPlayerVirtualWorld(playerid));
	ApplyDynamicActorAnimation(pLoginActorSmoker[playerid], "SMOKING", "M_smklean_loop", 4.1, 1, 0, 0, 0, 0);

	pLoginActorActress[playerid] = CreateDynamicActor(152, -716.8857, 492.6646, 1373.8448, 358.4838, 1, 100.0, GetPlayerVirtualWorld(playerid));
	ApplyDynamicActorAnimation(pLoginActorActress[playerid], "SUNBATHE", "ParkSit_W_idleA", 4.0, 1, 1, 1, 1, 0);

	ShowPlayerDialog(playerid, 1002, DIALOG_STYLE_PASSWORD, "Registrar cuenta", "Crea una contraseña:", "Aceptar", "");
	return 1;
}


public OnPlayerCommandPerformed(playerid, cmdtext[], success)
{
	if(!success)
	{
		SendClientMessageToAll(COLOR_BLANCO, "Para consultar los comandos disponibles, utiliza {33FF33}/ayuda{FFFFFF}.");
	}
	return 1;
}

// Callback para validar nombre único

// Unificar OnGameModeInit (solo una definición)
public OnGameModeInit()
{
	// LSPD Barrera (Cerrada por defecto)
	// Coords: 1544.6943, -1630.7305, 13.2796, Rot: 0, 90, 90
	lspdBarrier = CreateDynamicObject(968, 1544.6943359375, -1630.73046875, 13.27956199646, 0.000000, 90.0000, 90.0000);

	// LSPD Nuevos Vehículos (Guardados en array para restricción)
	gLSPDFleet[0] = CreateVehicle(523, 1556.1158, -1616.1239, 12.8921, -30.0000, -1, -1, 100);
	gLSPDFleet[1] = CreateVehicle(523, 1558.1158, -1616.1239, 12.8921, -30.0000, -1, -1, 100);
	gLSPDFleet[2] = CreateVehicle(523, 1560.1158, -1616.1239, 12.8921, -30.0000, -1, -1, 100);
	gLSPDFleet[3] = CreateVehicle(523, 1562.1158, -1616.1239, 12.8921, -30.0000, -1, -1, 100);
	gLSPDFleet[4] = CreateVehicle(523, 1564.1158, -1616.1239, 12.8921, -30.0000, -1, -1, 100);
	gLSPDFleet[5] = CreateVehicle(523, 1566.1158, -1616.1239, 12.8921, -30.0000, -1, -1, 100);
	gLSPDFleet[6] = CreateVehicle(601, 1552.9958, -1615.4639, 13.3121, 0.0000, -1, -1, 100);
	gLSPDFleet[7] = CreateVehicle(427, 1572.5826, -1616.1239, 13.3121, -90.0000, -1, -1, 100);
	gLSPDFleet[8] = CreateVehicle(596, 1603.3826, -1616.1239, 13.3121, 90.0000, -1, -1, 100);
	gLSPDFleet[9] = CreateVehicle(596, 1603.3826, -1621.1239, 13.3121, 90.0000, -1, -1, 100);
	gLSPDFleet[10] = CreateVehicle(596, 1603.3826, -1626.1239, 13.3121, 90.0000, -1, -1, 100);
	gLSPDFleet[11] = CreateVehicle(596, 1603.3826, -1611.1239, 13.3121, 90.0000, -1, -1, 100);
	gLSPDFleet[12] = CreateVehicle(431, 1526.5460, -1646.8556, 5.8987, 180.0000, -1, -1, 100);
	gLSPDFleet[13] = CreateVehicle(497, 1548.7272, -1644.0566, 28.5520, 60.0000, -1, -1, 100);

	// Conexión a MySQL
	dbHandle = mysql_connect(
		"127.0.0.1", //HOST
		"root", //USER
		"", //PASSWORD
		"sampdb1v"); //DATABASE
	if(dbHandle == MYSQL_INVALID_HANDLE || mysql_errno(dbHandle) != 0) {
		print("[MySQL] Error: No se pudo conectar a la base de datos sampdb1v");
	} else {
		print("[MySQL] Conexión exitosa a sampdb1v");
	}
	if(dbHandle != MYSQL_INVALID_HANDLE && mysql_errno(dbHandle) == 0)
	{
		mysql_tquery(dbHandle, "SHOW COLUMNS FROM usuarios LIKE 'paydays'", "OnCheckPaydaysColumn", "");
	}

	// Inicializar Grotti System
	Grotti_Init();

	// Inicializar Sistema de Tiendas (Refinado con posiciones GM)
	SetupSistemaTiendas();

	// Timer de Iconos Proximidad (Streaming cada 1s)
	SetTimer("ProcesarIconosTiendas", 1000, true);


	// *Recuerda llamar a ShowWelcomeHeader(playerid) aquí también si lo tenías*

	// Textdraw Login/Registro
	gCineBarTop = TextDrawCreate(0.0, 0.0, "_");
	TextDrawTextSize(gCineBarTop, 640.0, 130.0);
	TextDrawLetterSize(gCineBarTop, 0.0, 14.0); // Altura basada en líneas de texto (aprox)
	TextDrawUseBox(gCineBarTop, 1); // Activar modo caja
	TextDrawBoxColor(gCineBarTop, 0x00000088); // 0x000000 (Negro) + 99 (Transparencia media)
	TextDrawAlignment(gCineBarTop, 0);
	TextDrawColor(gCineBarTop, 0); // Color del texto invisible
	TextDrawSetShadow(gCineBarTop, 0);
	TextDrawSetOutline(gCineBarTop, 0);

	// --- Barra Inferior (Espejo de la superior) ---
	gCineBarBottom = TextDrawCreate(0.0, 318.0, "_"); // Empieza abajo para dejar el hueco en medio
	TextDrawTextSize(gCineBarBottom, 640.0, 0.0);     // Ancho total
	TextDrawLetterSize(gCineBarBottom, 0.0, 16.0);    // Misma altura que la superior
	TextDrawUseBox(gCineBarBottom, 1);
	TextDrawBoxColor(gCineBarBottom, 0x00000088);     // Mismo color y transparencia
	TextDrawAlignment(gCineBarBottom, 0);
	TextDrawColor(gCineBarBottom, 0);
	TextDrawSetShadow(gCineBarBottom, 0);
	TextDrawSetOutline(gCineBarBottom, 0);

	// Crear actor Shifu (ID 237) en la sexshop
	gActorShifu = CreateActor(237, -103.9885, -24.2162, 1000.7188, 356.7103);
	gTiendaActorID[TIENDA_SEXSHOP] = gActorShifu;
	// Crear actor Habibi (ID 221) en la 24/7
	gActorHabibi = CreateActor(221, -28.9808, -186.9911, 1003.5469, 358.5091);
	gTiendaActorID[TIENDA_247] = gActorHabibi;
	// Inicializar cooldown, dinero y lobby labels
	for(new i=0;i<MAX_TIENDAS_ROBO;i++) {
		gTiendaRobadaHasta[i]=0;
		gTiendaDineroDisponible[i]=0;
		gTiendaDineroPickup[i]=-1;
		gTiendaDineroLabel[i]=Text3D:INVALID_3DTEXT_ID;
	}
	for(new i=0; i<MAX_LOBBY_PICKUPS; i++) {
		gLobbyLabel[i] = -1;
	}
	// Habilitar animaciones de ped (caminar estilo GTA SA)
	UsePlayerPedAnims();

	// ================ MAPEO TRABAJO SIN DEFINIR (Transportes) ==================
	CreateObject(986, 1127.59998, -1291.38171, 14.35610,   0.00000, -0.06800, 0.00000);
	CreateObject(985, 1146.08740, -1291.38562, 14.35610,   0.00000, 0.12100, 0.00000);
	CreateObject(985, 1119.63000, -1291.38562, 14.35610,   0.00000, 0.12100, 0.00000);
	CreateObject(986, 1111.66003, -1291.38171, 14.35610,   0.00000, 0.10200, 0.00000);
	CreateObject(1684, 1145.60254, -1296.64929, 14.19610,   0.00000, -0.50000, -90.00000);
	CreateObject(1415, 1148.85815, -1292.07886, 12.68210,   0.00000, 0.00000, 0.00000);


	// ================= OBJETOS DEL SPAWN =================
	CreateObject(1231, 1128.84302, -1451.14221, 17.53250, 0.0, 0.0, 0.0);
	CreateObject(1231, 1128.84302, -1439.14221, 17.53250, 0.0, 0.0, 0.0);
	CreateObject(19127, 1111.76465, -1423.71155, 15.34960, 0.0, 0.0, 0.0);
	CreateObject(19127, 1145.28674, -1423.87146, 15.34960, 0.0, 0.0, 0.0);
	CreateObject(1597, 1128.74304, -1445.27930, 17.40630, 0.0, 0.0, 0.0);

	// ================= OBJETOS DEL AMBIENTE DE REGISTRO (Liberty City) =================
	CreateDynamicObject(11490, -712.51678, 493.70212, 1370.82434, 0.0, 0.0, -100.0);

	// Actores Ambientales (Manejados por jugador en ShowLoginDialog)


	CreateDynamicObject(1736, -719.40503, 494.97086, 1375.64233,   0.00000, 0.00000, 82.00000);
	CreateDynamicObject(19172, -717.49200, 490.05527, 1374.40039,   0.00000, 0.00000, -190.00000);
	CreateDynamicObject(1726, -715.95612, 492.60468, 1372.32495,   0.00000, 0.00000, -180.00000);
	CreateDynamicObject(11245, -723.31146, 493.08414, 1374.70544,   0.00000, -40.00000, 300.00000);
	CreateDynamicObject(2111, -717.58447, 494.39191, 1372.32324,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2256, -716.92047, 499.12140, 1374.10413,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(2292, -717.48944, 495.98721, 1372.32593,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(2855, -717.78723, 494.36426, 1372.73303,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19325, -719.15308, 499.02039, 1376.77686,   2.00000, 0.00000, -10.00000);
	CreateDynamicObject(19325, -720.57343, 200.04070, 1376.73694,   0.94000, 0.00000, -10.00000);
	CreateDynamicObject(19325, -800.57343, 491.04071, 1376.73694,   0.94000, 0.00000, -10.00000);
	CreateDynamicObject(19325, -719.15692, -499.00079, 1376.79688,   2.22000, 0.00000, -10.00000);
	CreateDynamicObject(19325, -719.12805, 499.01526, 1372.39685,   -0.70000, 0.00000, -10.00000);
	CreateDynamicObject(11725, -719.88806, 494.96115, 1372.60706,   0.00000, 0.00000, 80.00000);
	CreateDynamicObject(19893, -717.19092, 494.63760, 1372.73425,   0.00000, 0.00000, 50.00000);
	CreateDynamicObject(19897, -717.16809, 494.95712, 1372.75354,   0.00000, 0.00000, 70.00000);
	CreateDynamicObject(19942, -717.42139, 494.11353, 1372.83545,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(2035, -717.11078, 495.13821, 1372.73389,   -10.00000, 240.00000, 50.00000);
	CreateDynamicObject(19849, -720.30792, 495.88257, 1371.19531,   0.00000, 0.00000, 80.00000);
	CreateDynamicObject(19786, -719.75177, 494.94119, 1374.57251,   0.00000, 0.00000, 80.00000);
	CreateDynamicObject(11693, -728.62634, 500.67395, 1368.22156,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19831, -731.15833, 486.40710, 1371.18884,   0.00000, 0.00000, 500.00000);
	CreateDynamicObject(2010, -719.93933, 490.93851, 1372.32690,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(628, -729.13049, 484.67160, 1373.18481,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(948, -721.43011, 491.08160, 1372.32507,   0.00000, 0.00000, -11.00000);
	CreateDynamicObject(18268, -793.98505, 495.76239, 1404.01404,   0.00000, 0.00000, -25.00000);
	CreateDynamicObject(18270, -787.69415, 473.48306, 1400.03687,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19582, -730.97858, 486.30389, 1372.00610,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(19582, -731.27911, 486.56821, 1372.00610,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(11693, -728.66547, 500.62756, 1368.22156,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18270, -806.99506, 478.06082, 1400.03687,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18270, -766.49792, 465.37329, 1394.93689,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18270, -813.82458, 498.09955, 1400.03687,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(18270, -810.76666, 499.76514, 1400.03687,   0.00000, 0.00000, 30.00000);
	CreateDynamicObject(18268, -793.98499, 495.76239, 1404.01404,   0.00000, 0.00000, -35.00000);
	CreateDynamicObject(18268, -774.49048, 454.22281, 1404.01404,   0.00000, 0.00000, 30.00000);
	CreateDynamicObject(845, -755.37195, 472.43103, 1375.71423,   0.00000, 40.00000, -10.00000);
	CreateDynamicObject(18270, -784.29626, 463.39410, 1394.93689,   0.00000, 0.00000, 30.00000);
	CreateDynamicObject(341, -753.76471, 471.16129, 1374.86377,   -20.00000, 56.00000, 54.00000);
	CreateDynamicObject(2063, -717.42297, 490.36224, 1373.22534,   0.00000, 0.00000, -10.89000);
	CreateDynamicObject(2035, -718.31024, 490.53107, 1373.15393,   0.00000, 0.00000, 120.00000);
	CreateDynamicObject(2035, -717.99017, 490.49109, 1373.15393,   0.00000, 0.00000, 120.00000);
	CreateDynamicObject(2035, -717.67023, 490.47110, 1373.15393,   0.00000, 0.00000, 120.00000);
	CreateDynamicObject(373, -715.96613, 489.87357, 1372.80969,   -30.00000, 300.00000, -90.00000);
	CreateDynamicObject(373, -716.03430, 490.02963, 1372.80969,   -30.00000, 300.00000, -10.00000);
	CreateDynamicObject(342, -716.40839, 490.13580, 1373.64734,   0.00000, -16.00000, 10.00000);
	CreateDynamicObject(342, -716.54840, 490.17581, 1373.64734,   0.00000, -16.00000, 10.00000);
	CreateDynamicObject(342, -716.70837, 490.19580, 1373.64734,   0.00000, -16.00000, 10.00000);
	CreateDynamicObject(19325, -719.15692, 498.82080, 1380.87695,   1.70000, 0.00000, -10.58000);
	CreateDynamicObject(19325, 0.12810, 499.01529, 1372.39685,   -0.70000, 0.00000, -10.00000);
	CreateDynamicObject(19325, -720.66217, 490.59540, 1372.41687,   -0.70000, 0.00000, -10.00000);
	CreateDynamicObject(19325, -720.66217, 490.93539, 1376.73694,   -2.00000, 0.00000, -10.04000);
	CreateDynamicObject(19325, -720.69958, 491.07959, 1380.75696,   -0.22000, 0.00000, -8.62000);
	CreateDynamicObject(14705, -719.66248, 494.10611, 1373.81995,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1828, -717.70154, 494.48120, 1372.32593,   0.00000, 0.00000, 900.00000);
	CreateDynamicObject(14806, -716.49933, 498.42081, 1373.40430,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(19617, -717.36548, 499.20670, 1374.32617,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(11726, -717.86896, 494.88293, 1378.59656,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1739, -711.41107, 493.91891, 1373.22534,   0.00000, 0.00000, -100.00000);
	CreateDynamicObject(2357, -712.20673, 495.16360, 1372.72620,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(1739, -712.41107, 494.09891, 1373.22534,   0.00000, 0.00000, -100.00000);
	CreateDynamicObject(1739, -713.41107, 494.25891, 1373.22534,   0.00000, 0.00000, -100.00000);
	CreateDynamicObject(1739, -711.09857, 495.85162, 1373.22534,   0.00000, 0.00000, 90.00000);
	CreateDynamicObject(1739, -712.05859, 495.93161, 1373.24524,   0.00000, 0.00000, 80.00000);
	CreateDynamicObject(1739, -713.15863, 495.93161, 1373.24524,   0.00000, 0.00000, 80.00000);
	CreateDynamicObject(2332, -713.74432, 498.08820, 1372.79431,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(2059, -713.29529, 495.49197, 1373.13452,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(3017, -713.85278, 495.03946, 1373.15393,   0.00000, 0.00000, -10.00000);

	// AddPlayerClass para el selector de skins (Movido 2m para no tapar a la actriz)
	AddPlayerClass(280, -714.8857, 492.6646, 1373.8448, 358.4838, 0, 0, 0, 0, 0, 0);

	CreateDynamicObject(2371, -709.63300, 489.67755, 1372.32544,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(2705, -709.91602, 489.69470, 1372.97888,   0.00000, 0.00000, -190.00000);
	CreateDynamicObject(2704, -709.87598, 489.91470, 1372.97888,   0.00000, 0.00000, -190.00000);
	CreateDynamicObject(2706, -709.83600, 490.13470, 1372.97888,   0.00000, 0.00000, -190.00000);
	CreateDynamicObject(2706, -709.95599, 489.47470, 1372.97888,   0.00000, 0.00000, -190.00000);
	CreateDynamicObject(2706, -709.79602, 490.35471, 1372.97888,   0.00000, 0.00000, -190.00000);
	CreateDynamicObject(2392, -709.15582, 490.23010, 1373.08301,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(11714, -708.33392, 493.14490, 1373.57690,   0.00000, 0.00000, -10.00000);
	CreateDynamicObject(1255, -736.66174, 488.62695, 1371.77100,   0.00000, 0.00000, 99.00000);
	CreateDynamicObject(1582, -713.94360, 495.44656, 1373.13501,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1520, -717.57776, 493.79932, 1372.79346,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1509, -713.91339, 496.03705, 1373.33533,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1509, -713.91339, 495.89700, 1373.33533,   0.00000, 0.00000, 530.00000);
	CreateDynamicObject(1544, -716.16229, 497.84341, 1373.40613,   0.00000, 0.00000, 0.00000);
	CreateDynamicObject(1649, -720.73279, 489.59030, 1372.77673,   0.00000, 0.00000, 80.00000);
	CreateDynamicObject(2344, -717.42078, 493.79019, 1372.73511,   0.00000, 0.00000, 172.00000);
	CreateDynamicObject(2484, -719.13611, 497.64691, 1373.15991,   0.00000, 0.00000, 80.00000);
	CreateDynamicObject(3809, -721.11462, 490.42929, 1373.83679,   0.00000, 0.00000, -190.00000);
	CreateObject(19360, -708.82501, 490.00320, 1373.78369,   0.00000, 0.00000, -10.00000);
	CreateObject(19360, -709.60699, 488.59250, 1373.78369,   0.00000, 0.00000, -100.00000);
	CreateObject(2654, -710.49371, 489.01410, 1372.54590,   0.00000, 0.00000, 80.00000);
	CreateObject(1641, -710.79089, 490.62241, 1372.32568,   0.00000, 0.00000, 0.00000);





	// ================= SISTEMA DE BICIS DE BIENVENIDA =================
	// Objeto rotativo de bici (180 grados para flecha hacia abajo)
	// Nota: El objeto 19134 no soporta escala en SA-MP nativo
	gBicisObjeto = CreateObject(19134, gBicisPos[0], gBicisPos[1], gBicisPos[2], 180.0, 0.0, 0.0);
	// Timer para rotar y flotar el objeto (cada 30ms para fluidez)
	SetTimer("RotarBicisObjeto", 30, true);
	// Timer para detectar proximidad y mostrar GameText
	SetTimer("CheckBicisProximidad", 500, true);
	// Texto 3D flotante (un poco más abajo)
	Create3DTextLabel("{33FF33}Bicis Bienvenida\n{FFFFFF}[F]", 0x33FF33FF, gBicisPos[0], gBicisPos[1], gBicisPos[2] + 0.5, 20.0, 0, 1);

	// Regalo de bienvenida: crear objeto, pickup y texto flotante
	gRegaloPickup = CreatePickup(19054, 1, gRegaloPos[0], gRegaloPos[1], gRegaloPos[2], -1);
	Create3DTextLabel("{FFFFFF}Si es tu primera vez acércate y recibe\n tu {FF00FF}regalo {FFFFFF}de bienvenida", 0x33FF33FF, gRegaloPos[0], gRegaloPos[1], gRegaloPos[2]+1.0, 20.0, 0, 1);
	// Texto flotante para /salir en la puerta de salida del interior de la sexshop
	Create3DTextLabel("{33FF33}F {FFFFFF} para salir", 0x33FF33FF, -100.3955, -25.0387, 1000.8188, 20.0, 0, 1);
	// Texto flotante para catálogo del 24/7 (mensaje de compra)
	Create3DTextLabel("Para comprar productos usa el comando {33FF33}/comprar productos{FFFFFF}", 0xFFFFFFFF, -29.0442, -185.0424, 1003.5469, 20.0, 0, 1);
	// Desactivar todas las entradas nativas a tiendas/interiores
	DisableInteriorEnterExits();
	// Texto flotante para /salir en la puerta de salida interior de la 24/7 (ajustado delante de la puerta)
	Create3DTextLabel("{33FF33}F {FFFFFF} para salir", 0x33FF33FF, -25.9200, -188.2565, 1003.5469, 20.0, 0, 1);
	// Departamento de Policía (LSPD)
	Create3DTextLabel("{33FF33}Departamento de Policía\n{FFFF00}F {FFFFFF} para entrar", 0x33FF33FF, 1555.5015, -1675.6210, 16.6953, 20.0, 0, 1);
	CreatePickup(1318, 1, 1555.4615, -1675.6210, 16.1153, 0);
	// Texto flotante para salir del interior de la comisaría (Interior 10, VW 1)
	Create3DTextLabel("{FFFFFF}Pulsa {33FF33}'F' {FFFFFF}para salir", 0xFFFFFFFF, 246.4196, 107.4452, 1003.7188, 20.0, 1, 1);
	CreateDynamicPickup(1318, 1, 246.4196, 107.4452, 1003.2188, 1, 10, -1, 100.0); // Pickup salida comisaría (VW 1, Int 10)
	// Texto flotante para entregarse en la comisaría
	Create3DTextLabel("{FFFFFF}Cometiste un crimen, escribe {33FF33}/entregarse {FFFFFF}para cumplir tu condena", 0xFF0000FF, 240.4520, 112.8195, 1003.7188, 20.0, 1, 1);
	CreateDynamicPickup(1247, 1, 240.4520, 112.8195, 1003.2188, 1, 10, -1, 100.0); // Pickup entregarse (VW 1, Int 10)
	// Actor Hugo (Oficial de policía ID 281) en la comisaría
	gActorHugo = CreateActor(281, 238.4414, 112.8296, 1003.2188, 268.5524);
	SetActorVirtualWorld(gActorHugo, 1);
	SetActorInvulnerable(gActorHugo, true);
	// Vehículos policiales LSPD (afueras)
	VehiculoPolicia1 = CreateVehicle(596, 1535.7334, -1676.2334, 13.0884, 0.0000, -1, -1, 100);
	VehiculoPolicia2 = CreateVehicle(596, 1535.7334, -1668.8134, 13.0884, 0.0000, -1, -1, 100);
	// Vestuario SAPD (entrada en Interior 10, VW 1)
	Create3DTextLabel("{FFCC00}Vestuario y depósito de armas\n{FFFFFF}Pulsa {33FF33}'F' {FFFFFF}para ingresar", 0xFFFFFFFF, 276.2080, 122.0958, 1005.1172, 4.0, 1, 1);
	CreateDynamicPickup(1318, 1, 276.2080, 122.0958, 1004.6172, 1, 10, -1, 100.0); // Pickup entrada vestuario (VW 1, Int 10)
	// Texto flotante para salir del vestuario (Interior 6, VW 2)
	Create3DTextLabel("{FFFFFF}Pulsa {33FF33}'F' {FFFFFF}para salir", 0xFFFFFFFF, 251.20, 76.40, 1004.14, 20.0, 2, 1);
	CreateDynamicPickup(1318, 1, 251.20, 76.40, 1003.64, 2, 6, -1, 100.0); // Pickup salida vestuario (VW 2, Int 6)
	// Textos flotantes del vestuario SAPD (Interior 6, VW 2)
	Create3DTextLabel("{FFCC00}Armamento Policial\n{FFFFFF}Usa {33FF33}/armas {FFFFFF}y/o {33FF33}/chaleco", 0x3399FFFF, 248.89, 73.58, 1003.50, 5.0, 2, 1);
	Create3DTextLabel("{FFCC00}Ropero\n{FFFFFF}Usa {33FF33}/uniforme policia", 0x3399FFFF, 254.08, 73.69, 1003.50, 5.0, 2, 1);
	// Crear pickup de información en el punto de spawn
	CreatePickup(1239, 1, 1129.0317, -1466.7166, 15.7466, -1);
	for(new i = 0; i < MAX_PLAYERS; i++) MostroBienvenida[i] = false;
	SetGameModeText("Roleplay en Español");
	ShowPlayerMarkers(0); // Forzar ocultar todos los marcadores por defecto (control total manual)
	ShowNameTags(1);

	// ================= SISTEMA DE CLIMA DINÝMICO =================
	// Timer para actualizar hora cada minuto real = 1 hora del juego (60 segundos)
	SetTimer("ActualizarHoraMundo", 60000, true);
	// Iniciar con hora 12:00 y clima soleado
	gHoraActual = 12;
	gMinutoActual = 0;
	SetWorldTime(gHoraActual);
	SetWeather(1); // Soleado inicial

	// ================= HOSPITAL PARKING INTERIOR (VW 5) =================
	// Mapeo del estacionamiento del hospital (San Fierro) - Virtual World 5
	CreateDynamicObject(19448, -2543.10107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2546.60132, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(9812, -2569.75854, 616.88318, 14.08470, 0.85840, 0.0, 180.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2550.10132, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2553.60132, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2557.10132, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2560.60132, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2564.10132, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2567.60107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2571.10107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2574.60107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2578.10107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2581.60107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2585.10107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2588.60107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2592.10107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(19448, -2595.60107, 618.23218, 18.10240, 90.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	CreateDynamicObject(9093, -2580.90552, 663.39801, 15.25350, 0.0, 0.0, 90.0, HOSPITAL_PARKING_VW);
	// Pickup y texto exterior (LS Hospital)
	CreatePickup(1318, 1, gHospitalParkingExterior[0], gHospitalParkingExterior[1], gHospitalParkingExterior[2], 0);
	Create3DTextLabel("{33FF33}Estacionamiento del Hospital\n{FFFFFF}Bocina o {33FF33}/entrar{FFFFFF} para ingresar", 0x33FF33FF, gHospitalParkingExterior[0], gHospitalParkingExterior[1], gHospitalParkingExterior[2]+1.0, 25.0, 0, 1);
	// Pickup y texto interior (San Fierro VW 5)
	CreateDynamicPickup(1318, 1, gHospitalParkingInterior[0], gHospitalParkingInterior[1], gHospitalParkingInterior[2], HOSPITAL_PARKING_VW, 0, -1, 50.0);
	Create3DTextLabel("{33FF33}Salida del Estacionamiento\n{FFFFFF}Bocina o {33FF33}/salir{FFFFFF} para salir", 0x33FF33FF, gHospitalParkingInterior[0], gHospitalParkingInterior[1], gHospitalParkingInterior[2]+1.0, 25.0, HOSPITAL_PARKING_VW, 1);


	// AddPlayerClass (Fix spawn 0.0)
	AddPlayerClass(137, 1129.0317, -1466.7166, 15.7466, 0.7837, 0, 0, 0, 0, 0, 0);
	AddPlayerClass(192, 1129.0317, -1466.7166, 15.7466, 0.7837, 0, 0, 0, 0, 0, 0);
	// Crear textdraws globales (ajustados)
	TDEditor_TD[0] = TextDrawCreate(-117.333343, -119.192596, "ld_spac:black");
	TextDrawLetterSize(TDEditor_TD[0], 0.0, 0.0);
	TextDrawTextSize(TDEditor_TD[0], 914.333129, 783.984985);
	TextDrawAlignment(TDEditor_TD[0], 1);
	TextDrawColor(TDEditor_TD[0], -186);
	TextDrawSetShadow(TDEditor_TD[0], 0);
	TextDrawSetOutline(TDEditor_TD[0], 0);
	TextDrawBackgroundColor(TDEditor_TD[0], 255);
	TextDrawFont(TDEditor_TD[0], 4);
	TextDrawSetProportional(TDEditor_TD[0], 0);
	TextDrawSetShadow(TDEditor_TD[0], 0);
	TDEditor_TD[1] = TextDrawCreate(320.0, 190.0, "eliminado");
	TextDrawLetterSize(TDEditor_TD[1], 0.730997, 3.043555);
	TextDrawAlignment(TDEditor_TD[1], 2);
	TextDrawColor(TDEditor_TD[1], -76);
	TextDrawSetShadow(TDEditor_TD[1], 0);
	TextDrawSetOutline(TDEditor_TD[1], 0);
	TextDrawBackgroundColor(TDEditor_TD[1], 255);
	TextDrawFont(TDEditor_TD[1], 3);
	TextDrawSetProportional(TDEditor_TD[1], 1);
	TextDrawSetShadow(TDEditor_TD[1], 0);
	TDEditor_TD[2] = TextDrawCreate(-17.666658, 165.300109, "");
	TextDrawLetterSize(TDEditor_TD[2], 0.0, 0.0);
	TextDrawTextSize(TDEditor_TD[2], 668.000061, 86.266624);
	TextDrawAlignment(TDEditor_TD[2], 1);
	TextDrawColor(TDEditor_TD[2], 140);
	TextDrawSetShadow(TDEditor_TD[2], 0);
	TextDrawSetOutline(TDEditor_TD[2], 0);
	TextDrawBackgroundColor(TDEditor_TD[2], 0);
	TextDrawFont(TDEditor_TD[2], 5);
	TextDrawSetProportional(TDEditor_TD[2], 0);
	TextDrawSetShadow(TDEditor_TD[2], 0);
	TextDrawSetPreviewModel(TDEditor_TD[2], 19454);
	TextDrawSetPreviewRot(TDEditor_TD[2], 0.0, 0.0, 70.0, 0.375391);
	// AddPlayerClass necesario para evitar desconexión automática
	// Iniciar Timer de consumo de gasolina
	TimerConsumoGasolina = SetTimer("ProcesarConsumoGasolina", 3000, true);

	// Llenar tanques de vehículos iniciales
	for(new v = 1; v < MAX_VEHICLES; v++) {
		if(IsValidVehicle(v)) {
			VehiculoGasolina[v] = MAX_GASOLINA;
			VehiculoOdometer[v] = 0.0;
		}
	}

	return 1;
}

public OnGameModeExit()
{
	// Limpieza de timers
	KillTimer(TimerConsumoGasolina);
	if(TimerActualizarSpeedo) KillTimer(TimerActualizarSpeedo);

	return 1;
}
public OnVehicleSpawn(vehicleid)
{
	// REGLA SIMPLE: Al spawnear, se llena el tanque.
	VehiculoGasolina[vehicleid] = MAX_GASOLINA;
	return 1;
}


// ================= COMANDOS DE ENTRADA/SALIDA TIENDAS =================
// Definición de FinalizarSalidaTienda para evitar error de símbolo indefinido
forward FinalizarSalidaTienda(playerid, tiendaid);
public FinalizarSalidaTienda(playerid, tiendaid)
{
	if(tiendaid == 0) // Sexshop
	{
		SetPlayerInterior(playerid, 0);
		SetPlayerVirtualWorld(playerid, 0);
		SetPlayerPos(playerid, 1137.9874, -1365.3922, 13.9844);
		SetPlayerFacingAngle(playerid, 0.0);

		TogglePlayerControllable(playerid, 0); // Congelar
		GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5); // Texto blanco
		SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid); // Timer para descongelar
	}
	else if(tiendaid == 1) // 24/7 (Default)
	{
		SetPlayerInterior(playerid, 0);
		SetPlayerVirtualWorld(playerid, 0);
		SetPlayerPos(playerid, 1133.4047, -1370.0304, 13.9844);
		SetPlayerFacingAngle(playerid, 0.0);

		TogglePlayerControllable(playerid, 0); // Congelar
		GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5); // Texto blanco
		SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid); // Timer para descongelar
	}
	else if(tiendaid == 2) // Departamento de Policía
	{
		SetPlayerInterior(playerid, 0);
		SetPlayerVirtualWorld(playerid, 0);
		SetPlayerPos(playerid, gPoliciaPuertaExterior[0], gPoliciaPuertaExterior[1], gPoliciaPuertaExterior[2]);
		SetPlayerFacingAngle(playerid, 86.2634); // Mirando hacia afuera

		TogglePlayerControllable(playerid, 0); // Congelar
		GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5); // Texto blanco
		SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid); // Timer para descongelar

	}
	return 1;
}

// Timer para finalizar carga de interior (descongelar)
forward FinalizarCargaInterior(playerid);
public FinalizarCargaInterior(playerid)
{
	TogglePlayerControllable(playerid, 1);
	return 1;
}
CMD:entrar(playerid, params[])
{
	new Float:px, Float:py, Float:pz;
	GetPlayerPos(playerid, px, py, pz);

	if(GetPlayerInterior(playerid) == 0 && GetPlayerVirtualWorld(playerid) == 0)
	{
		// --- Entrar a 24/7 ---
		for(new i = 0; i < sizeof(gTiendas247); i++)
		{
			if(IsPlayerInRangeOfPoint(playerid, 2.5, gTiendas247[i][tienda_ext_x], gTiendas247[i][tienda_ext_y], gTiendas247[i][tienda_ext_z]))
			{
				TogglePlayerControllable(playerid, 0);
				SetPlayerInterior(playerid, gTiendas247[i][tienda_interior]);
				SetPlayerVirtualWorld(playerid, i + 100);
				SetPlayerPos(playerid, gTiendas247[i][tienda_int_x], gTiendas247[i][tienda_int_y], gTiendas247[i][tienda_int_z]);
				SetPlayerFacingAngle(playerid, gTiendas247[i][tienda_int_a]);
				GameTextForPlayer(playerid, "~e~~y~Cargando interior..", 2000, 5);
				SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
				SetTimerEx("MensajeHabibiBienvenida", 2100, false, "i", playerid);
				return 1;
			}
		}

		// --- Entrar a Tiendas de Ropa ---
		for(new i = 0; i < sizeof(gTiendasRopa); i++)
		{
			if(IsPlayerInRangeOfPoint(playerid, 2.5, gTiendasRopa[i][tienda_ext_x], gTiendasRopa[i][tienda_ext_y], gTiendasRopa[i][tienda_ext_z]))
			{
				TogglePlayerControllable(playerid, 0);
				SetPlayerInterior(playerid, gTiendasRopa[i][tienda_interior]);
				SetPlayerVirtualWorld(playerid, i + 200);
				SetPlayerPos(playerid, gTiendasRopa[i][tienda_int_x], gTiendasRopa[i][tienda_int_y], gTiendasRopa[i][tienda_int_z]);
				SetPlayerFacingAngle(playerid, gTiendasRopa[i][tienda_int_a]);
				GameTextForPlayer(playerid, "~e~~y~Cargando tienda..", 2000, 5);
				SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
				return 1;
			}
		}

		// --- SEXSHOP (User's custom) ---
		if(IsPlayerInRangeOfPoint(playerid, 2.5, 1137.9874, -1365.3922, 13.9844))
		{
			TogglePlayerControllable(playerid, 0);
			SetPlayerInterior(playerid, 3);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerPos(playerid, -100.3955, -25.0387, 1000.7188);
			SetPlayerFacingAngle(playerid, 0.0);
			GameTextForPlayer(playerid, "~e~~y~Cargando interior..", 2000, 5);
			SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
			SetTimerEx("MensajeShifuBienvenida", 2100, false, "i", playerid);
			return 1;
		}

		// --- LSPD (Relocated based on SD.pwn) ---
		if(IsPlayerInRangeOfPoint(playerid, 2.5, 1564.5568, -1694.7732, 5.8906) || IsPlayerInRangeOfPoint(playerid, 2.5, 1554.9100, -1675.6300, 16.1953))
		{
			TogglePlayerControllable(playerid, 0);
			SetPlayerInterior(playerid, 10);
			SetPlayerVirtualWorld(playerid, 1);
			SetPlayerPos(playerid, 246.4200, 107.3000, 1003.2200);
			SetPlayerFacingAngle(playerid, 90.0);
			GameTextForPlayer(playerid, "~e~~y~Cargando interior..", 2000, 5);
			SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
			if(GetPlayerWantedLevel(playerid) > 0) SetTimerEx("MensajeHugoGrita", 2100, false, "i", playerid);
			return 1;
		}

		// --- HOSPITAL PARKING (a pie) ---
		if(IsPlayerInRangeOfPoint(playerid, 3.0, gHospitalParkingExterior[0], gHospitalParkingExterior[1], gHospitalParkingExterior[2]))
		{
			TogglePlayerControllable(playerid, 0);
			SetPlayerVirtualWorld(playerid, HOSPITAL_PARKING_VW);
			SetPlayerPos(playerid, gHospitalParkingInterior[0], gHospitalParkingInterior[1], gHospitalParkingInterior[2]);
			SetPlayerFacingAngle(playerid, gHospitalParkingInterior[3]);
			GameTextForPlayer(playerid, "~e~~y~Cargando interior..", 2000, 5);
			SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
			return 1;
		}
	}

	// VESTUARIO SAPD (dentro de comisaria)
	if(GetPlayerInterior(playerid) == 10 && GetPlayerVirtualWorld(playerid) == 1 &&
		IsPlayerInRangeOfPoint(playerid, 2.0, 276.2080, 122.0958, 1004.6172))
	{
		if(PlayerDatos[playerid][trabajo] != 1) return SendClientMessage(playerid, COLOR_ROJO, "Solo los miembros de la policía pueden entrar al vestuario.");
		TogglePlayerControllable(playerid, 0);
		SetPlayerInterior(playerid, 6);
		SetPlayerVirtualWorld(playerid, 2);
		SetPlayerPos(playerid, 251.20, 76.40, 1003.64);
		SetPlayerFacingAngle(playerid, 0.0);
		GameTextForPlayer(playerid, "~e~~y~Cargando interior..", 2000, 5);
		SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
		return 1;
	}
	return 1;
}

// Mensaje de Hugo gritando al jugador con estrellas
forward MensajeHugoGrita(playerid);
public MensajeHugoGrita(playerid)
{
	SendClientMessage(playerid, 0xFF6347FF, "Oficial Hugo grita: Hey, acércate lentamente! ¡No te metas en más problemas!");
	return 1;
}

// Mensaje de bienvenida de Shifu tras entrar
forward MensajeShifuBienvenida(playerid);
public MensajeShifuBienvenida(playerid)
{
	// Simular mensaje de chat de usuario real SOLO para quien entra
	new mensaje[128];
	format(mensaje, sizeof(mensaje), "{FFB6C1}Shifu: Hola cariño, ¿en qué puedo ayudarte hoy?");
	SendClientMessage(playerid, 0xFFB6C1FF, mensaje);
	return 1;
}

CMD:salir(playerid, params[])
{
	new Float:px, Float:py, Float:pz;
	GetPlayerPos(playerid, px, py, pz);

	// --- Salir de 24/7 ---
	for(new i = 0; i < sizeof(gTiendas247); i++)
	{
		if(GetPlayerInterior(playerid) == gTiendas247[i][tienda_interior] && GetPlayerVirtualWorld(playerid) == i + 100)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.0, gTiendas247[i][tienda_int_x], gTiendas247[i][tienda_int_y], gTiendas247[i][tienda_int_z]))
			{
				TogglePlayerControllable(playerid, 0);
				SetPlayerInterior(playerid, 0);
				SetPlayerVirtualWorld(playerid, 0);
				SetPlayerPos(playerid, gTiendas247[i][tienda_ext_x], gTiendas247[i][tienda_ext_y], gTiendas247[i][tienda_ext_z]);
				SetPlayerFacingAngle(playerid, gTiendas247[i][tienda_ext_a]);
				GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5);
				SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
				return 1;
			}
		}
	}

	// --- Salir de Tiendas de Ropa ---
	for(new i = 0; i < sizeof(gTiendasRopa); i++)
	{
		if(GetPlayerInterior(playerid) == gTiendasRopa[i][tienda_interior] && GetPlayerVirtualWorld(playerid) == i + 200)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.0, gTiendasRopa[i][tienda_int_x], gTiendasRopa[i][tienda_int_y], gTiendasRopa[i][tienda_int_z]))
			{
				TogglePlayerControllable(playerid, 0);
				SetPlayerInterior(playerid, 0);
				SetPlayerVirtualWorld(playerid, 0);
				SetPlayerPos(playerid, gTiendasRopa[i][tienda_ext_x], gTiendasRopa[i][tienda_ext_y], gTiendasRopa[i][tienda_ext_z]);
				SetPlayerFacingAngle(playerid, gTiendasRopa[i][tienda_ext_a]);
				GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5);
				SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
				return 1;
			}
		}
	}

	// --- Salir SexShop (User's custom) ---
	if(GetPlayerInterior(playerid) == 3 && GetPlayerVirtualWorld(playerid) == 0)
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.0, -100.3955, -25.0387, 1000.7188))
		{
			TogglePlayerControllable(playerid, 0);
			SetPlayerInterior(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerPos(playerid, 1137.9874, -1365.3922, 13.9844);
			SetPlayerFacingAngle(playerid, 0.0);
			GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5);
			SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
			return 1;
		}
	}

	// --- Salir Comisaría (Relocated based on SD.pwn) ---
	if(GetPlayerInterior(playerid) == 10 && GetPlayerVirtualWorld(playerid) == 1)
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.0, 246.4200, 107.3000, 1003.2200))
		{
			TogglePlayerControllable(playerid, 0);
			SetPlayerInterior(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerPos(playerid, 1554.9100, -1675.6300, 16.1953);
			SetPlayerFacingAngle(playerid, 90.0);
			GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5);
			SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
			return 1;
		}
	}

	// Salir de vestuario SAPD (Interior 6, VW 2 -> volver a comisaría Interior 10, VW 1)
	if(GetPlayerInterior(playerid) == 6 && GetPlayerVirtualWorld(playerid) == 2)
	{
		if(IsPlayerInRangeOfPoint(playerid, 5.0, 251.20, 76.40, 1003.64))
		{
			TogglePlayerControllable(playerid, 0);
			SetPlayerInterior(playerid, 10);
			SetPlayerVirtualWorld(playerid, 1);
			SetPlayerPos(playerid, 276.2080, 122.0958, 1004.6172);
			SetPlayerFacingAngle(playerid, 180.0);
			GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5);
			SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
			return 1;
		}
	}

	// --- Salir de Hospital Parking (VW 5 -> VW 0, con vehículo) ---
	if(GetPlayerVirtualWorld(playerid) == HOSPITAL_PARKING_VW && IsPlayerInAnyVehicle(playerid) && GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
	{
		if(IsPlayerInRangeOfPoint(playerid, 10.0, gHospitalParkingInterior[0], gHospitalParkingInterior[1], gHospitalParkingInterior[2]))
		{
			new vehicleid = GetPlayerVehicleID(playerid);
			SetVehiclePos(vehicleid, gHospitalParkingExterior[0], gHospitalParkingExterior[1], gHospitalParkingExterior[2]+0.5);
			SetVehicleZAngle(vehicleid, gHospitalParkingExterior[3]);
			MoverTripulantesMundoVirtual(vehicleid, 0);
			return 1;
		}
	}

	// --- Salir de Hospital Parking (VW 5 -> VW 0, a pie) ---
	if(GetPlayerVirtualWorld(playerid) == HOSPITAL_PARKING_VW && !IsPlayerInAnyVehicle(playerid))
	{
		if(IsPlayerInRangeOfPoint(playerid, 5.0, gHospitalParkingInterior[0], gHospitalParkingInterior[1], gHospitalParkingInterior[2]))
		{
			TogglePlayerControllable(playerid, 0);
			SetPlayerVirtualWorld(playerid, 0);
			SetPlayerPos(playerid, gHospitalParkingExterior[0], gHospitalParkingExterior[1], gHospitalParkingExterior[2]);
			SetPlayerFacingAngle(playerid, gHospitalParkingExterior[3]);
			GameTextForPlayer(playerid, "~w~Cargando...", 2000, 5);
			SetTimerEx("FinalizarCargaInterior", 2000, false, "i", playerid);
			return 1;
		}
	}
	return 1;
}

// ================= COMANDO /COMPRAR UNIFICADO =================
CMD:comprar(playerid, params[])
{
	// Check Grotti (Purchase without params or with "auto")
	if(isnull(params) || strcmp(params, "auto", true) == 0)
	{
		for(new i = 0; i < NUM_GROTTI_EXHIB; i++)
		{
			if(IsPlayerInRangeOfPoint(playerid, 3.5, GrottiVehPos[i][0], GrottiVehPos[i][1], GrottiVehPos[i][2]))
			{
				new vehName[32], info[256];
				GetVehicleNameByModel(GrottiVehIDs[i], vehName, sizeof(vehName));

				if(GrottiVehEsVIP[i])
					format(info, sizeof(info), "{FFFFFF}Vehículo: {FFD700}%s\n{FFFFFF}Precio: {00CFFF}%d Coins\n\n{FFFFFF}¿Deseas comprar este vehículo VIP?", vehName, GrottiVehPrecio[i]);
				else
					format(info, sizeof(info), "{FFFFFF}Vehículo: {33FF33}%s\n{FFFFFF}Precio: {33FF33}$%d\n\n{FFFFFF}¿Deseas comprar este vehículo?", vehName, GrottiVehPrecio[i]);

				ShowPlayerDialog(playerid, 20001 + i, DIALOG_STYLE_MSGBOX, "{FFD700}Concesionario Grotti", info, "Comprar", "Cancelar");
				return 1;
			}
		}
	}

	if(strcmp(params, "juguetes", true) == 0)
	{
		// Coordenadas de la vendedora (frente a Shifu)
		new Float:px, Float:py, Float:pz;
		GetPlayerPos(playerid, px, py, pz);
		// Posición de referencia: -103.8965, -22.5958, 1000.7188
		if(floatsqroot((px-(-103.8965))*(px-(-103.8965))+(py-(-22.5958))*(py-(-22.5958))+(pz-1000.7188)*(pz-1000.7188)) > 2.5)
		{
			SendClientMessage(playerid, COLOR_BLANCO, "Debes estar frente a la vendedora para ver el catálogo.");
			return 1;
		}
		ShowPlayerDialog(playerid, 7000, DIALOG_STYLE_LIST, "Catálogo Sexshop",
			"Vibrador\t$3000\nConsolador\t$5200",
			"Comprar", "Salir");
		return 1;
	}
	else if(strcmp(params, "productos", true) == 0)
	{
		// Solo permitir si está cerca del actor Habibi (24/7)
		new Float:px, Float:py, Float:pz;
		GetPlayerPos(playerid, px, py, pz);
		// Nueva coordenada del actor Habibi (punto de compra): -28.9808, -186.9911, 1003.5469
		if(floatsqroot((px-(-28.9808))*(px-(-28.9808))+(py-(-186.9911))*(py-(-186.9911))+(pz-1003.5469)*(pz-1003.5469)) < 2.5 && GetPlayerInterior(playerid) == 17)
		{
			ShowPlayerDialog(playerid, 8000, DIALOG_STYLE_LIST, "Catálogo 24/7", "Sprunk\t$850\nTeléfono\t$1500\nGuía Telefónica\t$750\n{FFD700}Accesorios VIP", "Comprar", "Salir");
		}
		else
		{
			SendClientMessage(playerid, COLOR_BLANCO, "Debes estar frente al vendedor para ver el catálogo.");
		}
		return 1;
	}
	else
	{
		SendClientMessage(playerid, COLOR_BLANCO, "Uso: /comprar juguetes o /comprar productos");
		return 1;
	}
}

CMD:prendas(playerid, params[])
{
	if(!PlayerDatos[playerid][logeado]) return 0;
	if(PlayerPrendasCargadas[playerid] == 0) return SendClientMessage(playerid, COLOR_ROJO, "No tienes ningún accesorio. Cómpralos en un 24/7.");

	new listado[512];
	for(new i = 0; i < PlayerPrendasCargadas[playerid]; i++)
	{
		new item_line[64];
		format(item_line, 64, "%s%s\n", (PlayerPrendas[playerid][i][p_equipada]) ? ("{33FF33}[Equipado] ") : ("{AAAAAA}"), GetNombreModeloPrenda(PlayerPrendas[playerid][i][prenda_model]));
		strcat(listado, item_line);
	}

	ShowPlayerDialog(playerid, DPRENDAS, DIALOG_STYLE_LIST, "Tus Accesorios", listado, "Seleccionar", "Cerrar");
	return 1;
}

stock GetNombreModeloPrenda(modelo)
{
	new nombre[32];
	switch(modelo)
	{
		case 18911: nombre = "Gorra SF";
		case 19010: nombre = "Lentes Aviador";
		case 18912: nombre = "Bandana Roja";
		case 19036: nombre = "Máscara Calaca";
		default: nombre = "Accesorio";
	}
	return nombre;
}




// Timer para forzar spawn después del registro
// Callback de respuesta de Login
forward OnLoginResponse(playerid, password[]);
public OnLoginResponse(playerid, password[])
{
	new rows;
	cache_get_row_count(rows);
	if(rows == 0)
	{
		// Si no hay filas aqui, es que el usuario NO existe (o error DB), no contraseña incorrecta
		SendClientMessage(playerid, COLOR_ROJO, "Error: Usuario no encontrado o error de base de datos.");
		Kick(playerid);
		return 1;
	}

	// Verificar contraseña manualmente
	new dbPass[64];
	cache_get_value_name(0, "contrasena", dbPass);

	if(strcmp(password, dbPass, false) != 0)
	{
		ShowPlayerDialog(playerid, 2000, DIALOG_STYLE_PASSWORD, "Iniciar sesión", "Contraseña incorrecta. Intenta de nuevo:", "Aceptar", "Salir");
		return 1;
	}

	// Cargar datos
	cache_get_value_name_int(0, "sexo", PlayerDatos[playerid][sexo]);
	// Cargar ID SQL (algunas DB lo nombran distinto: id/ID/id_usuario)
	PlayerDatos[playerid][id] = 0;
	cache_get_value_name_int(0, "id", PlayerDatos[playerid][id]);
	if(PlayerDatos[playerid][id] == 0) cache_get_value_name_int(0, "ID", PlayerDatos[playerid][id]);
	if(PlayerDatos[playerid][id] == 0) cache_get_value_name_int(0, "id_usuario", PlayerDatos[playerid][id]);
	printf("[DEBUG CRITICAL] ID cargado desde BD en login: %d", PlayerDatos[playerid][id]);
	cache_get_value_name_int(0, "nivel", PlayerDatos[playerid][nivel]);
	PlayerDatos[playerid][paydays] = 0;
	if(gHasPaydaysColumn)
	{
		cache_get_value_name_int(0, "paydays", PlayerDatos[playerid][paydays]);
	}
	cache_get_value_name_int(0, "skin", PlayerDatos[playerid][skin]);
	cache_get_value_name_int(0, "admin", PlayerDatos[playerid][admin]); // Cargar nivel admin
	cache_get_value_name_float(0, "pos_x", PlayerDatos[playerid][pos_x]);
	cache_get_value_name_float(0, "pos_y", PlayerDatos[playerid][pos_y]);
	cache_get_value_name_float(0, "pos_z", PlayerDatos[playerid][pos_z]);
	cache_get_value_name_float(0, "angulo", PlayerDatos[playerid][angulo]);
	cache_get_value_name_int(0, "interior", PlayerDatos[playerid][interior]);
	cache_get_value_name_int(0, "virtual_world", PlayerDatos[playerid][virtual_world]);

	printf("[DEBUG LOGIN] Datos cargados - Pos: %.2f,%.2f,%.2f Int:%d VW:%d",
		PlayerDatos[playerid][pos_x], PlayerDatos[playerid][pos_y], PlayerDatos[playerid][pos_z],
		PlayerDatos[playerid][interior], PlayerDatos[playerid][virtual_world]);

	new dinero;
	cache_get_value_name_int(0, "dinero", dinero);
	// Cargar armas serializadas
	// Nota: para compatibilidad, leer en buffer local y luego copiar al enum.
	new armas_tmp[256];
	armas_tmp[0] = '\0';
	cache_get_value_name(0, "armas", armas_tmp, sizeof(armas_tmp));
	if(isnull(armas_tmp))
	{
		// fallback por si el nombre de columna viene con otra capitalización en el cache
		cache_get_value_name(0, "Armas", armas_tmp, sizeof(armas_tmp));
	}
	format(PlayerDatos[playerid][armas], 256, "%s", armas_tmp);
	PlayerDatos[playerid][armas_vacio_valido] = false;
	gArmasRetryPending[playerid] = false;
	printf("[DEBUG LOGIN] Armas cargadas: %s", PlayerDatos[playerid][armas]);

	// Cargar crack y medicamentos
	cache_get_value_name_int(0, "crack", PlayerDatos[playerid][crack]);
	cache_get_value_name_int(0, "medicamentos", PlayerDatos[playerid][medicamentos]);
	cache_get_value_name_int(0, "coins", PlayerDatos[playerid][coins]); // Cargar monedas VIP

	// Cargar si ya recibió regalo de bienvenida
	new regalo_tmp = 0;
	cache_get_value_name_int(0, "regalo_recibido", regalo_tmp);
	PlayerDatos[playerid][regalo_recibido] = (regalo_tmp == 1);

	// Cargar trabajo del jugador
	cache_get_value_name_int(0, "trabajo", PlayerDatos[playerid][trabajo]);

	// Cargar datos policiales (rango, SWAT, placa)
	cache_get_value_name_int(0, "rango_policia", PlayerDatos[playerid][rango_policia]);
	new es_swat_tmp = 0;
	cache_get_value_name_int(0, "es_swat", es_swat_tmp);
	PlayerDatos[playerid][es_swat] = (es_swat_tmp == 1);
	cache_get_value_name_int(0, "placa_policia", PlayerDatos[playerid][placa_policia]);
	new uniforme_tmp = 0;
	cache_get_value_name_int(0, "uniforme_policia", uniforme_tmp);
	PlayerDatos[playerid][uniforme_policia] = (uniforme_tmp == 1);
	cache_get_value_name_int(0, "skin_civil", PlayerDatos[playerid][skin_civil]);

	// Cargar datos de telefonía y salud
	new telefono_tmp = 0;
	cache_get_value_name_int(0, "telefono", telefono_tmp);
	PlayerDatos[playerid][tiene_telefono] = (telefono_tmp == 1);

	cache_get_value_name_int(0, "numero", PlayerDatos[playerid][numero_telefono]);
	cache_get_value_name_int(0, "gastos_medicos", PlayerDatos[playerid][gastos_medicos]);

	new guia_tmp = 0;
	cache_get_value_name_int(0, "guia_telefonica", guia_tmp);
	PlayerDatos[playerid][tiene_guia] = (guia_tmp == 1);

	// Restaurar salud/chaleco (si existen)
	new Float:vidaActual, Float:chalecoActual;
	cache_get_value_name_float(0, "vida", vidaActual);
	cache_get_value_name_float(0, "chaleco", chalecoActual);

	// Setear datos
	GivePlayerMoney(playerid, dinero);
	SetPlayerScore(playerid, PlayerDatos[playerid][nivel]);
	SetPlayerSkin(playerid, PlayerDatos[playerid][skin]);
	SetPlayerHealth(playerid, vidaActual);
	SetPlayerArmour(playerid, chalecoActual);

	PlayerDatos[playerid][registrado] = true;
	PlayerDatos[playerid][logeado] = true; // Login completado

	// Calcular estado inicial de barra de nivel (Pre-spawn)
	ActualizarNivelHUD(playerid);

	// Detener música de login
	StopAudioStreamForPlayer(playerid);

	// Congelar jugador mientras carga
	TogglePlayerControllable(playerid, 0);

	// Spawn
	SetTimerEx("ForzarSpawnRegistro", 1000, false, "i", playerid);
	TogglePlayerControllable(playerid, false);
	TextDrawHideForPlayer(playerid, gCineBarTop);
	TextDrawHideForPlayer(playerid, gCineBarBottom);
	SendClientMessage(playerid, -1, "{FFFFFF}Bienvenido de vuelta a {FFA500}Vita {FFFFFF}Roleplay."); // Usé blanco y naranja vita
	return 1;
}

forward ForzarSpawnRegistro(playerid);
public ForzarSpawnRegistro(playerid)
{
	// Limpieza de Login Actors y Spectate
	if(pLoginActorID[playerid] != 0 && IsValidDynamicActor(pLoginActorID[playerid])) DestroyDynamicActor(pLoginActorID[playerid]);
	if(pLoginActorDancer[playerid] != 0 && IsValidDynamicActor(pLoginActorDancer[playerid])) DestroyDynamicActor(pLoginActorDancer[playerid]);
	if(pLoginActorSmoker[playerid] != 0 && IsValidDynamicActor(pLoginActorSmoker[playerid])) DestroyDynamicActor(pLoginActorSmoker[playerid]);
	if(pLoginActorActress[playerid] != 0 && IsValidDynamicActor(pLoginActorActress[playerid])) DestroyDynamicActor(pLoginActorActress[playerid]);

	pLoginActorID[playerid] = 0;
	pLoginActorDancer[playerid] = 0;
	pLoginActorSmoker[playerid] = 0;
	pLoginActorActress[playerid] = 0;
	TogglePlayerSpectating(playerid, 0);

	// Limpieza de aislamiento (Cámara y Mundo Virtual)
	SetPlayerVirtualWorld(playerid, 0);
	SetCameraBehindPlayer(playerid);

	// Definir información de spawn explícita para asegurar que el spawn funcione
	// Si tiene skin cargado (login), usarlo. Si es registro (0), usar default por sexo.
	if(PlayerDatos[playerid][skin] == 0) PlayerDatos[playerid][skin] = (PlayerDatos[playerid][sexo] == 0) ? 137 : 192;
	new skin_id = PlayerDatos[playerid][skin];

	// Usar última posición guardada si existe (si no son todas 0.0), sino spawn default
	if(PlayerDatos[playerid][pos_x] > 1.0 || PlayerDatos[playerid][pos_x] < -1.0)
	{
		SetSpawnInfo(playerid, 0, skin_id, PlayerDatos[playerid][pos_x], PlayerDatos[playerid][pos_y], PlayerDatos[playerid][pos_z], PlayerDatos[playerid][angulo], 0, 0, 0, 0, 0, 0);
		// Pre-setear interior/mundo para cuando spawnee
		// Nota: SetSpawnInfo resetea esto, así que lo aplicaremos en OnPlayerSpawn o tras el Spawn
		// Mejor aplicar aqui si es posible, pero SpawnPlayer resetea.
		// La solución ideal es usar OnPlayerSpawn, pero ForzarSpawnRegistro llama SpawnPlayer().
		// Dejaremos que SpawnPlayer actue, y usaremos un timer o OnPlayerSpawn para ajustar interior.
		// OJO: SetSpawnInfo toma team, skin, x, y, z, angle, weapon1, ammo1...
	}
	else
	{
		SetSpawnInfo(playerid, 0, skin_id, 1129.0317, -1466.7166, 15.7466, 0.7837, 0, 0, 0, 0, 0, 0);
	}

	// Salir del modo spectating (Nativo)
	TogglePlayerSpectating(playerid, 0);

	// Cancelar cualquier selección de textdraw activa
	CancelSelectTextDraw(playerid);

	// Restaurar HUD de Nivel
	ActualizarNivelHUD(playerid);

	// Forzar spawn del jugador
	SpawnPlayer(playerid);

	// Restaurar prendas
	CargarPrendasJugador(playerid);

	// Ajustar cámara después de un pequeño delay
	SetTimerEx("AjustarCamaraPostSpawn", 200, false, "i", playerid);
	return 1;
}

// Timer para ajustar cámara después del spawn
forward AjustarCamaraPostSpawn(playerid);
public AjustarCamaraPostSpawn(playerid)
{
	// Asegurar que la cámara esté detrás del jugador
	SetCameraBehindPlayer(playerid);
	// Asegurar que el jugador esté descongelado
	TogglePlayerControllable(playerid, 1);

	// Restaurar interior y mundo virtual
	if(PlayerDatos[playerid][registrado])
	{
		if(PlayerDatos[playerid][registrado]) {
		SetPlayerInterior(playerid, PlayerDatos[playerid][interior]);

		// Restaurar el Virtual World guardado en la base de datos
		SetPlayerVirtualWorld(playerid, PlayerDatos[playerid][virtual_world]);
	}
}

	// Mostrar bienvenida
	SetTimerEx("FinalizarArranque", 1000, false, "i", playerid);
	return 1;
}

// ================= SISTEMA DE ANIMACIONES MEJORADO =================

CMD:pararse(playerid, params[])
{
	ClearAnimations(playerid);
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
	return 1;
}

CMD:manos(playerid, params[])
{
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_HANDSUP);
	return 1;
}

CMD:bailar1(playerid, params[])
{
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_DANCE1);
	return 1;
}

CMD:bailar2(playerid, params[])
{
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_DANCE2);
	return 1;
}

CMD:bailar3(playerid, params[])
{
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_DANCE3);
	return 1;
}

CMD:bailar4(playerid, params[])
{
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_DANCE4);
	return 1;
}

CMD:borracho(playerid, params[])
{
	ApplyAnimation(playerid, "PED", "WALK_DRUNK", 4.0, 1, 1, 1, 1, 0, 1);
	return 1;
}

CMD:fumador(playerid, params[])
{
	ApplyAnimation(playerid, "SMOKING", "M_smklean_loop", 4.1, 1, 1, 1, 1, 0, 1);
	return 1;
}

CMD:sentadosexi(playerid, params[])
{
	ApplyAnimation(playerid, "SUNBATHE", "ParkSit_W_idleA", 4.0, 0, 1, 1, 1, 0, 1);
	return 1;
}

CMD:sentado2(playerid, params[])
{
	ApplyAnimation(playerid, "PED", "SEAT_down", 4.0, 0, 0, 0, 1, 0, 1);
	return 1;
}

CMD:herido(playerid, params[])
{
	ApplyAnimation(playerid, "SWEET", "LaFin_Sweet", 4.0, 0, 1, 1, 1, 0, 1);
	return 1;
}

CMD:descansar(playerid, params[])
{
	ApplyAnimation(playerid, "SUNBATHE", "Lay_Bac_in", 4.0, 0, 0, 0, 1, 0, 1);
	return 1;
}

CMD:agonizar(playerid, params[])
{
	ApplyAnimation(playerid, "WUZI", "CS_Dead_Guy", 4.0, 0, 0, 0, 1, 0, 1);
	return 1;
}

CMD:cubrirse(playerid, params[])
{
	ApplyAnimation(playerid, "PED", "cower", 4.0, 1, 0, 0, 0, 0, 1);
	return 1;
}

CMD:recostarse(playerid, params[])
{
	ApplyAnimation(playerid, "SUNBATHE", "Lay_Bac_in", 4.0, 0, 0, 0, 1, 0, 1);
	return 1;
}

CMD:paja(playerid, params[])
{
	ApplyAnimation(playerid, "PAULNMAC", "wank_loop", 4.0, 1, 0, 0, 1, 0, 1);
	return 1;
}

CMD:agredido(playerid, params[])
{
	ApplyAnimation(playerid, "POLICE", "crm_drgbst_01", 4.0, 0, 0, 0, 1, 0, 1);
	return 1;
}

CMD:asiento1(playerid, params[])
{
	ApplyAnimation(playerid, "PED", "SEAT_down", 4.0, 0, 0, 0, 1, 0, 1);
	return 1;
}

CMD:asiento2(playerid, params[])
{
	ApplyAnimation(playerid, "INT_HOUSE", "LOU_In", 4.1, 0, 1, 1, 1, 0, 1);
	return 1;
}

CMD:asiento3(playerid, params[])
{
	ApplyAnimation(playerid, "Attractors", "Stepsit_in", 4.1, 0, 0, 0, 1, 0, 1);
	return 1;
}

CMD:asiento4(playerid, params[])
{
	ApplyAnimation(playerid, "SUNBATHE", "ParkSit_W_idleA", 4.0, 0, 1, 1, 1, 0, 1);
	return 1;
}

CMD:bomba(playerid, params[])
{
	ApplyAnimation(playerid, "BOMBER", "BOM_Plant", 4.0, 0, 1, 1, 0, 0, 1);
	return 1;
}

CMD:jaja(playerid, params[])
{
	ApplyAnimation(playerid, "RAPPING", "Laugh_01", 4.0, 0, 0, 0, 0, 0, 1);
	return 1;
}

CMD:sapiar(playerid, params[])
{
	ApplyAnimation(playerid, "PED", "roadcross_female", 4.1, 0, 0, 0, 0, 0, 1);
	return 1;
}

CMD:parar(playerid, params[]) return cmd_pararse(playerid, params);
CMD:no(playerid, params[]) return cmd_pararse(playerid, params);

// ================= SISTEMA DE TELÉFONO =================

// Eliminar el bloque de animaciones viejo duplicado
/*
CMD:sentarse(playerid, params[])
{
...
*/

// ================= SISTEMA DE TELÉFONO ==========================

// Guardar armas del jugador en variable y DB
forward GuardarUsuario(playerid);
public GuardarUsuario(playerid)
{
	printf("[DEBUG] GuardarUsuario ID %d called. Reg: %d, Log: %d", playerid, PlayerDatos[playerid][registrado], PlayerDatos[playerid][logeado]);
	if(!PlayerDatos[playerid][registrado] || !PlayerDatos[playerid][logeado]) return 0;

	// 1. Obtener datos actuales
	new Float:x, Float:y, Float:z, Float:a;
	GetPlayerPos(playerid, x, y, z);
	printf("[DEBUG] Coordenadas obtenidas: %.2f, %.2f, %.2f", x, y, z);
	GetPlayerFacingAngle(playerid, a);
	new currentInterior = GetPlayerInterior(playerid);
	new vw = GetPlayerVirtualWorld(playerid);
	new Float:vidaActual, Float:chalecoActual;
	GetPlayerHealth(playerid, vidaActual);
	GetPlayerArmour(playerid, chalecoActual);
	new dinero = GetPlayerMoney(playerid);

	// 2. Usar armas ya guardadas en PlayerDatos (no leer del jugador actual)
	// Las armas se actualizan en OnPlayerDeath, así que usar lo que ya está guardado
	printf("[DEBUG] Armas serializadas: %s", PlayerDatos[playerid][armas]);

	// 3. Actualizar Query

	// Debug - CRITICAL: Print BEFORE creating query to catch crashes
	printf("[DEBUG] GuardarUsuario - ID: %d | Pos: %.2f,%.2f,%.2f", PlayerDatos[playerid][id], x, y, z);
	printf("[DEBUG] Dinero: %d | Nivel: %d", dinero, PlayerDatos[playerid][nivel]);

	new nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));

	new query[1024];

	// Si armas está vacío pero no es un vacío "válido", NO pisar el campo en la BD.
	// Esto evita que se borren armas por estados no confiables (p.ej. reconexión/spawn).
	if(!isnull(PlayerDatos[playerid][armas]) || PlayerDatos[playerid][armas_vacio_valido])
	{
		if(gHasPaydaysColumn)
		{
			mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET pos_x = %.2f, pos_y = %.2f, pos_z = %.2f, angulo = %.2f, interior = %d, virtual_world = %d, vida = %.2f, chaleco = %.2f, dinero = %d, nivel = %d, paydays = %d, armas = '%e', trabajo = %d, rango_policia = %d, es_swat = %d, placa_policia = %d, uniforme_policia = %d, skin_civil = %d, skin = %d, telefono = %d, numero = %d, gastos_medicos = %d, guia_telefonica = %d, coins = %d WHERE nombre_usuario = '%e'",
				x, y, z, a, currentInterior, vw, vidaActual, chalecoActual, dinero, PlayerDatos[playerid][nivel], PlayerDatos[playerid][paydays], PlayerDatos[playerid][armas], PlayerDatos[playerid][trabajo], PlayerDatos[playerid][rango_policia], PlayerDatos[playerid][es_swat] ? 1 : 0, PlayerDatos[playerid][placa_policia], PlayerDatos[playerid][uniforme_policia] ? 1 : 0, PlayerDatos[playerid][skin_civil], PlayerDatos[playerid][skin], PlayerDatos[playerid][tiene_telefono] ? 1 : 0, PlayerDatos[playerid][numero_telefono], PlayerDatos[playerid][gastos_medicos], PlayerDatos[playerid][tiene_guia] ? 1 : 0, PlayerDatos[playerid][coins], nombre);
		}
		else
		{
			mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET pos_x = %.2f, pos_y = %.2f, pos_z = %.2f, angulo = %.2f, interior = %d, virtual_world = %d, vida = %.2f, chaleco = %.2f, dinero = %d, nivel = %d, armas = '%e', trabajo = %d, rango_policia = %d, es_swat = %d, placa_policia = %d, uniforme_policia = %d, skin_civil = %d, skin = %d, telefono = %d, numero = %d, gastos_medicos = %d, guia_telefonica = %d, coins = %d WHERE nombre_usuario = '%e'",
				x, y, z, a, currentInterior, vw, vidaActual, chalecoActual, dinero, PlayerDatos[playerid][nivel], PlayerDatos[playerid][armas], PlayerDatos[playerid][trabajo], PlayerDatos[playerid][rango_policia], PlayerDatos[playerid][es_swat] ? 1 : 0, PlayerDatos[playerid][placa_policia], PlayerDatos[playerid][uniforme_policia] ? 1 : 0, PlayerDatos[playerid][skin_civil], PlayerDatos[playerid][skin], PlayerDatos[playerid][tiene_telefono] ? 1 : 0, PlayerDatos[playerid][numero_telefono], PlayerDatos[playerid][gastos_medicos], PlayerDatos[playerid][tiene_guia] ? 1 : 0, PlayerDatos[playerid][coins], nombre);
		}
	}
	else
	{
		if(gHasPaydaysColumn)
		{
			mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET pos_x = %.2f, pos_y = %.2f, pos_z = %.2f, angulo = %.2f, interior = %d, virtual_world = %d, vida = %.2f, chaleco = %.2f, dinero = %d, nivel = %d, paydays = %d, trabajo = %d, rango_policia = %d, es_swat = %d, placa_policia = %d, uniforme_policia = %d, skin_civil = %d, skin = %d, telefono = %d, numero = %d, gastos_medicos = %d, guia_telefonica = %d, coins = %d WHERE nombre_usuario = '%e'",
				x, y, z, a, currentInterior, vw, vidaActual, chalecoActual, dinero, PlayerDatos[playerid][nivel], PlayerDatos[playerid][paydays], PlayerDatos[playerid][trabajo], PlayerDatos[playerid][rango_policia], PlayerDatos[playerid][es_swat] ? 1 : 0, PlayerDatos[playerid][placa_policia], PlayerDatos[playerid][uniforme_policia] ? 1 : 0, PlayerDatos[playerid][skin_civil], PlayerDatos[playerid][skin], PlayerDatos[playerid][tiene_telefono] ? 1 : 0, PlayerDatos[playerid][numero_telefono], PlayerDatos[playerid][gastos_medicos], PlayerDatos[playerid][tiene_guia] ? 1 : 0, PlayerDatos[playerid][coins], nombre);
		}
		else
		{
			mysql_format(dbHandle, query, sizeof(query), "UPDATE usuarios SET pos_x = %.2f, pos_y = %.2f, pos_z = %.2f, angulo = %.2f, interior = %d, virtual_world = %d, vida = %.2f, chaleco = %.2f, dinero = %d, nivel = %d, trabajo = %d, rango_policia = %d, es_swat = %d, placa_policia = %d, uniforme_policia = %d, skin_civil = %d, skin = %d, telefono = %d, numero = %d, gastos_medicos = %d, guia_telefonica = %d, coins = %d WHERE nombre_usuario = '%e'",
				x, y, z, a, currentInterior, vw, vidaActual, chalecoActual, dinero, PlayerDatos[playerid][nivel], PlayerDatos[playerid][trabajo], PlayerDatos[playerid][rango_policia], PlayerDatos[playerid][es_swat] ? 1 : 0, PlayerDatos[playerid][placa_policia], PlayerDatos[playerid][uniforme_policia] ? 1 : 0, PlayerDatos[playerid][skin_civil], PlayerDatos[playerid][skin], PlayerDatos[playerid][tiene_telefono] ? 1 : 0, PlayerDatos[playerid][numero_telefono], PlayerDatos[playerid][gastos_medicos], PlayerDatos[playerid][tiene_guia] ? 1 : 0, PlayerDatos[playerid][coins], nombre);
		}
	}

	printf("[DEBUG] Query creada: %s", query);

	mysql_tquery(dbHandle, query, "OnUsuarioGuardado", "i", playerid);
	return 1;
}

// Callback para verificar errores SQL al guardar
forward OnUsuarioGuardado(playerid);
public OnUsuarioGuardado(playerid)
{
	if(mysql_errno(dbHandle) != 0)
	{
		new err[256];
		mysql_error(err);
		printf("[MySQL ERROR] Fallo al guardar usuario %d: %s (Error ID: %d)", playerid, err, mysql_errno(dbHandle));
	}
	else
	{
		printf("[SUCCESS] Usuario %d guardado correctamente en BD.", playerid);
	}
	return 1;
}

public OnCheckPaydaysColumn()
{
	new rows;
	cache_get_row_count(rows);
	gHasPaydaysColumn = (rows > 0);
	new estado[16];
	if(gHasPaydaysColumn) format(estado, sizeof(estado), "detectada");
	else format(estado, sizeof(estado), "NO detectada");
	printf("[DEBUG] Columna paydays %s en usuarios.", estado);
	return 1;
}

public Payday(playerid)
{
	if(!IsPlayerConnected(playerid) || !PlayerDatos[playerid][logeado])
	{
		if(PaydayTimer[playerid]) { KillTimer(PaydayTimer[playerid]); PaydayTimer[playerid] = 0; }
		return 1;
	}

	GivePlayerMoney(playerid, PAYDAY_DINERO);
	PlayerDatos[playerid][paydays]++;

	new req = 7 * PlayerDatos[playerid][nivel];
	if(req < 7) req = 7;
	while(PlayerDatos[playerid][paydays] >= req)
	{
		PlayerDatos[playerid][paydays] -= req;
		PlayerDatos[playerid][nivel]++;
		SetPlayerScore(playerid, PlayerDatos[playerid][nivel]);
		SendClientMessage(playerid, COLOR_VERDE, "{33FF33}¡Subiste de nivel!{FFFFFF} Revisa /est para ver tu progreso.");
		req = 7 * PlayerDatos[playerid][nivel];
		if(req < 7) req = 7;
	}

	SendClientMessage(playerid, COLOR_BLANCO, "{FFFF00}Payday:{FFFFFF} Recibiste dinero por tu tiempo en línea.");
	GuardarUsuario(playerid);
	return 1;
}

// Cargar armas desde la variable PlayerDatos
forward CargarArmas(playerid);
public CargarArmas(playerid)
{
	if(isnull(PlayerDatos[playerid][armas])) return 0;

	// Limpiar armas actuales
	ResetPlayerWeapons(playerid);

	// Formato: id,ammo|id,ammo|...
	new str_copy[256];
	format(str_copy, sizeof(str_copy), "%s", PlayerDatos[playerid][armas]);

	new slot_info[32];
	new index = 0;
	// Separar por pipe |
	while(index < strlen(str_copy))
	{
		new pipe_pos = strfind(str_copy, "|", false, index);
		if(pipe_pos == -1) pipe_pos = strlen(str_copy);

		strmid(slot_info, str_copy, index, pipe_pos);
		index = pipe_pos + 1;

		if(strlen(slot_info) > 0)
		{
			// Parsear id,ammo
			new comma_pos = strfind(slot_info, ",");
			if(comma_pos != -1)
			{
				new str_id[5], str_ammo[10];
				strmid(str_id, slot_info, 0, comma_pos);
				strmid(str_ammo, slot_info, comma_pos + 1, strlen(slot_info));

				new weap_id = strval(str_id);
				// new weap_ammo = strval(str_ammo); Unused variable logic

				if(weap_id > 0)
				{
					GivePlayerWeapon(playerid, weap_id, 9999999); // Dar munición infinita (símbolo infinito)
					RegistrarArmaJugador(playerid, weap_id); // Registrar para armas visibles
				}
			}
		}
	}
	return 1;
}

// Helper para obtener nombre
stock GetName(playerid)
{
	new name[MAX_PLAYER_NAME];
	GetPlayerName(playerid, name, sizeof(name));
	return name;
}

// Timer para finalizar carga de interior (descongelar)


// ================= SISTEMA DE COMPRA Y GUARDADO DE VEHICULOS GROTTI (FIXED) =================
#define GROTTI_SPAWN_X 557.8397
#define GROTTI_SPAWN_Y -1260.7200
#define GROTTI_SPAWN_Z 17.0118
#define GROTTI_SPAWN_A 0.0



// Variables y helpers de Grotti


// Generar matrícula aleatoria
stock GenerarMatricula(buffer[], size = 12) {
	static const letras[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
	static const numeros[] = "0123456789";
	format(buffer, size, "%c%c%c-%c%c%c",
		letras[random(sizeof(letras) - 1)],
		letras[random(sizeof(letras) - 1)],
		letras[random(sizeof(letras) - 1)],
		numeros[random(sizeof(numeros) - 1)],
		numeros[random(sizeof(numeros) - 1)],
		numeros[random(sizeof(numeros) - 1)]
	);
}

// Detectar si es un vehículo de exhibición Grotti
stock EsVehiculoGrottiExhib(vehid) {
	for(new i = 0; i < NUM_GROTTI_EXHIB; i++) {
		if(GrottiVehExhibID[i] == vehid) return i;
	}
	return -1;
}

// Inicialización de Grotti
forward Grotti_Init();
public Grotti_Init()
{
	for(new i = 0; i < NUM_GROTTI_EXHIB; i++) {
		GrottiVehExhibID[i] = CreateVehicle(GrottiVehIDs[i], GrottiVehPos[i][0], GrottiVehPos[i][1], GrottiVehPos[i][2], GrottiVehPos[i][3], -1, -1, 100);
		new vehName[32], label[128];
		GetVehicleNameByModel(GrottiVehIDs[i], vehName, sizeof(vehName));
		if(GrottiVehEsVIP[i]) {
			format(label, sizeof(label), "{FFD700}%s\nPrecio: {00CFFF}%d coins\nSolo compra VIP\nIncluye: {FFFFFF}Traba seguridad", vehName, GrottiVehPrecio[i]);
		} else {
			format(label, sizeof(label), "{FFD700}%s\nPrecio: {33FF33}$%d\nIncluye: {FFFFFF}Traba seguridad", vehName, GrottiVehPrecio[i]);
		}
		GrottiVehText[i] = Create3DTextLabel(label, 0xFFFFFFFF, GrottiVehPos[i][0], GrottiVehPos[i][1], GrottiVehPos[i][2]+1.2, 20.0, 0, 1);
	}
	return 1;
}

// Lógica de compra en OnDialogResponse (Renombrado para ser llamado desde el principal)
forward OnDialogResponse_Grotti(playerid, dialogid, response, listitem, inputtext[]);
public OnDialogResponse_Grotti(playerid, dialogid, response, listitem, inputtext[])
{
	if(dialogid >= 20001 && dialogid < 20001+NUM_GROTTI_EXHIB) {
		new idx = dialogid - 20001;
		if(response) {
			// 1. Verificar limite de vehiculos
			new limit = ObtenerLimiteVehiculos(playerid);
			new slot = -1;

			// Buscar slot libre
			for(new i = 0; i < limit; i++) {
				if(PlayerVehiculoID[playerid][i] == INVALID_VEHICLE_ID) {
					slot = i;
					break;
				}
			}

			if(slot == -1) {
				// No hay slots libres
				new msg[144];
				format(msg, sizeof(msg), "{FF0000}¡Límite alcanzado! {FFFFFF}Ya tienes %d vehículos. Para tener hasta 4 autos, adquiere una membresía VIP o vende uno llamando al 800.", limit);
				SendClientMessage(playerid, COLOR_BLANCO, msg);
				RemovePlayerFromVehicle(playerid);
				TogglePlayerControllable(playerid, 1);
				return 1;
			}

			// Verificar dinero/coins
			if(GrottiVehEsVIP[idx]) {
				if(PlayerDatos[playerid][coins] < GrottiVehPrecio[idx]) {
					SendClientMessage(playerid, COLOR_ROJO, "No tienes suficientes coins para este vehículo.");
					RemovePlayerFromVehicle(playerid);
					TogglePlayerControllable(playerid, 1);
					return 1;
				}
				PlayerDatos[playerid][coins] -= GrottiVehPrecio[idx];
			} else {
				if(GetPlayerMoney(playerid) < GrottiVehPrecio[idx]) {
					SendClientMessage(playerid, COLOR_ROJO, "No tienes suficiente dinero para este vehículo.");
					RemovePlayerFromVehicle(playerid);
					TogglePlayerControllable(playerid, 1);
					return 1;
				}
				GivePlayerMoney(playerid, -GrottiVehPrecio[idx]);
			}
			// Crear matrícula y colores
			GenerarMatricula(PlayerVehiculoMatricula[playerid][slot], 13);
			PlayerVehiculoColor1[playerid][slot] = random(128);
			PlayerVehiculoColor2[playerid][slot] = random(128);
			PlayerVehiculoModelo[playerid][slot] = GrottiVehIDs[idx];
			PlayerVehiculoHP[playerid][slot] = 1000.0;
			PlayerVehiculoKM[playerid][slot] = 0.0;

			// Crear vehículo en posición de entrega
			PlayerVehiculoID[playerid][slot] = CreateVehicle(PlayerVehiculoModelo[playerid][slot], GROTTI_SPAWN_X, GROTTI_SPAWN_Y, GROTTI_SPAWN_Z, GROTTI_SPAWN_A, PlayerVehiculoColor1[playerid][slot], PlayerVehiculoColor2[playerid][slot], -1);
			SetVehicleNumberPlate(PlayerVehiculoID[playerid][slot], PlayerVehiculoMatricula[playerid][slot]);
			SetVehicleToRespawn(PlayerVehiculoID[playerid][slot]);
			SetVehicleParamsEx(PlayerVehiculoID[playerid][slot], 0, 0, 0, 1, 0, 0, 0); // Cerrado por defecto (Seguridad)

			// Guardar en base de datos MULTI-SLOT
			new query[1024];
			new nombre_propietario[MAX_PLAYER_NAME];
			GetPlayerName(playerid, nombre_propietario, sizeof(nombre_propietario));
			mysql_format(dbHandle, query, sizeof(query), "INSERT INTO vehiculos_jugadores (owner_name, modelo, slot, pos_x, pos_y, pos_z, angulo, spawn_x, spawn_y, spawn_z, spawn_angulo, color1, color2, matricula, hp, kilometraje, virtual_world) VALUES ('%e', %d, %d, %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %.2f, %d, %d, '%s', %.2f, %.2f, 0)",
			nombre_propietario, PlayerVehiculoModelo[playerid][slot], slot, GROTTI_SPAWN_X, GROTTI_SPAWN_Y, GROTTI_SPAWN_Z, GROTTI_SPAWN_A, GROTTI_SPAWN_X, GROTTI_SPAWN_Y, GROTTI_SPAWN_Z, GROTTI_SPAWN_A, PlayerVehiculoColor1[playerid][slot], PlayerVehiculoColor2[playerid][slot], PlayerVehiculoMatricula[playerid][slot], 1000.0, 0.0);

			mysql_tquery(dbHandle, query, "OnVehiculoCompradoGuardado", "ii", playerid, slot);

			SendClientMessage(playerid, COLOR_VERDE, "¡Felicidades! Has comprado tu vehículo. Incluye sistema de seguridad (/seguro).");

			// Sacar al jugador del vehículo de exhibición y ponerlo en su nuevo coche
			RemovePlayerFromVehicle(playerid);
			SetPlayerPos(playerid, GROTTI_SPAWN_X, GROTTI_SPAWN_Y, GROTTI_SPAWN_Z);
			PutPlayerInVehicle(playerid, PlayerVehiculoID[playerid][slot], 0);
			SetVehicleParamsEx(PlayerVehiculoID[playerid][slot], 0, 0, 0, 0, 0, 0, 0); // Motor apagado, desbloqueado
			TogglePlayerControllable(playerid, 1);
		} else {
			RemovePlayerFromVehicle(playerid);
			TogglePlayerControllable(playerid, 1);
		}
		return 1;
	}
	return 0; // Continuar a otros diálogos
}

// Callback tras guardar vehículo
forward OnVehiculoCompradoGuardado(playerid, slot);
public OnVehiculoCompradoGuardado(playerid, slot)
{
	if(slot < 0 || slot >= MAX_PLAYER_VEHICULOS) return 0;
	PlayerVehiculoDB[playerid][slot] = cache_insert_id();
	// Aquí podrías cargar el vehículo si quieres más lógica
	return 1;
}

// Helper: Verifica si un vehículo pertenece al jugador y devuelve el slot (0-3) o -1
stock EsVehiculoPropio(playerid, vehicleid)
{
	if(!IsPlayerConnected(playerid)) return -1;
	for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++)
	{
		if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID && PlayerVehiculoID[playerid][i] == vehicleid)
		{
			return i;
		}
	}
	return -1;
}

// Guardar un vehículo específico en Slot
stock GuardarVehiculoPropio(playerid, slot)
{
	if(slot < 0 || slot >= MAX_PLAYER_VEHICULOS) return 0;
	new vid = PlayerVehiculoID[playerid][slot];
	if(vid == INVALID_VEHICLE_ID) return 0;

	new Float:x, Float:y, Float:z, Float:a;
	GetVehiclePos(vid, x, y, z);
	GetVehicleZAngle(vid, a);

	new Float:hp;
	GetVehicleHealth(vid, hp);

	// Serializar Tuning (Componentes)
	new tuning_str[256];
	tuning_str[0] = '\0';
	for(new i = 0; i < 14; i++) {
		new component = GetVehicleComponentInSlot(vid, i);
		if(component != 0) {
			new tmp[16];
			format(tmp, sizeof(tmp), "%d,", component);
			strcat(tuning_str, tmp);
		}
	}

	new vw = GetVehicleVirtualWorld(vid);

	new query[1024];
	mysql_format(dbHandle, query, sizeof(query), "UPDATE vehiculos_jugadores SET pos_x = %.2f, pos_y = %.2f, pos_z = %.2f, angulo = %.2f, hp = %.2f, kilometraje = %.2f, tuning = '%s', color1 = %d, color2 = %d, virtual_world = %d WHERE id = %d",
		x, y, z, a, hp, VehiculoOdometer[vid], tuning_str, PlayerVehiculoColor1[playerid][slot], PlayerVehiculoColor2[playerid][slot], vw, PlayerVehiculoDB[playerid][slot]);

	mysql_tquery(dbHandle, query);
	return 1;
}

// Helper para determinar limite de vehiculos
stock ObtenerLimiteVehiculos(playerid)
{
	if(PlayerDatos[playerid][admin] > 0 || PlayerDatos[playerid][coins] >= 1000) return 4; // VIP/Admin
	return 2; // Normal
}

// Al conectar, cargar TODOS los vehículos del jugador (Multi-Slot)
stock CargarVehiculoJugador(playerid)
{
	// Limpiar slots primero
	for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++) {
		PlayerVehiculoID[playerid][i] = INVALID_VEHICLE_ID;
		PlayerVehiculoDB[playerid][i] = 0;
	}

	new nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	new query[256];
	mysql_format(dbHandle, query, sizeof(query), "SELECT * FROM vehiculos_jugadores WHERE owner_name = '%e' LIMIT %d", nombre, MAX_PLAYER_VEHICULOS);
	mysql_tquery(dbHandle, query, "OnCargarVehiculoJugador", "i", playerid);
}

forward OnCargarVehiculoJugador(playerid);
public OnCargarVehiculoJugador(playerid)
{
	new rows = cache_num_rows();
	if(rows == 0) return 1;

	for(new i = 0; i < rows; i++)
	{
		if(i >= MAX_PLAYER_VEHICULOS) break; // Seguridad

		cache_get_value_name_int(i, "id", PlayerVehiculoDB[playerid][i]);
		cache_get_value_name_int(i, "modelo", PlayerVehiculoModelo[playerid][i]);
		cache_get_value_name_float(i, "pos_x", PlayerVehiculoPos[playerid][i][0]);
		cache_get_value_name_float(i, "pos_y", PlayerVehiculoPos[playerid][i][1]);
		cache_get_value_name_float(i, "pos_z", PlayerVehiculoPos[playerid][i][2]);
		cache_get_value_name_float(i, "angulo", PlayerVehiculoPos[playerid][i][3]);
		cache_get_value_name_int(i, "color1", PlayerVehiculoColor1[playerid][i]);
		cache_get_value_name_int(i, "color2", PlayerVehiculoColor2[playerid][i]);
		cache_get_value_name(i, "matricula", PlayerVehiculoMatricula[playerid][i], 13);

		// Cargar datos extendidos
		cache_get_value_name_float(i, "hp", PlayerVehiculoHP[playerid][i]);
		cache_get_value_name_float(i, "kilometraje", PlayerVehiculoKM[playerid][i]);

		// Cargar y aplicar tuning (parsear string)
		new tuning_str[256];
		cache_get_value_name(i, "tuning", tuning_str, sizeof(tuning_str));

		// Cargar virtual world
		new veh_vw = 0;
		cache_get_value_name_int(i, "virtual_world", veh_vw);

		// Crear vehículo
		PlayerVehiculoID[playerid][i] = CreateVehicle(PlayerVehiculoModelo[playerid][i], PlayerVehiculoPos[playerid][i][0], PlayerVehiculoPos[playerid][i][1], PlayerVehiculoPos[playerid][i][2], PlayerVehiculoPos[playerid][i][3], PlayerVehiculoColor1[playerid][i], PlayerVehiculoColor2[playerid][i], -1);

		SetVehicleNumberPlate(PlayerVehiculoID[playerid][i], PlayerVehiculoMatricula[playerid][i]);
		SetVehicleHealth(PlayerVehiculoID[playerid][i], PlayerVehiculoHP[playerid][i]);
		SetVehicleVirtualWorld(PlayerVehiculoID[playerid][i], veh_vw);

		// Aplicar componentes de tuning
		if(!isnull(tuning_str)) {
			new parts[14][8]; // 14 slots max, id length max 8
			new count = strexplode(parts, tuning_str, ",");
			for(new t = 0; t < count; t++) {
				new componentId = strval(parts[t]);
				if(componentId > 0) AddVehicleComponent(PlayerVehiculoID[playerid][i], componentId);
			}
		}

		// Aplicar bloqueo por defecto para seguridad
		SetVehicleParamsEx(PlayerVehiculoID[playerid][i], 0, 0, 0, 1, 0, 0, 0); // Cerrado
	}
	return 1;
}

// Al explotar el vehículo propio, respawnear en punto de entrega (Nuevo Publico)
public OnVehicleDeath(vehicleid, killerid)
{
	for(new i = 0; i < MAX_PLAYERS; i++) {
		for(new s = 0; s < MAX_PLAYER_VEHICULOS; s++) {
			if(PlayerVehiculoID[i][s] != INVALID_VEHICLE_ID && PlayerVehiculoID[i][s] == vehicleid) {
				// Notificar destrucción
				SendClientMessage(i, COLOR_ROJO, "¡Tu vehículo ha sido destruido!");
				SendClientMessage(i, COLOR_AMARILLO, "El seguro te ha otorgado uno nuevo (mismo estado) en concesionaria/parking.");

				SetVehiclePos(vehicleid, GROTTI_SPAWN_X, GROTTI_SPAWN_Y, GROTTI_SPAWN_Z); // O spawn guardado
				SetVehicleZAngle(vehicleid, GROTTI_SPAWN_A);
				SetVehicleHealth(vehicleid, 1000.0);
				SetVehicleToRespawn(vehicleid);
				break;
			}
		}
	}
	return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
	if(pCheckpointType[playerid] == 1) // Localizar Auto
	{
		SendClientMessage(playerid, COLOR_BLANCO, "Si no ves tu coche llama a la policía (911).");
		DisablePlayerCheckpoint(playerid);
		pCheckpointType[playerid] = 0;
		return 1;
	}
	return 1;
}

// Helper GetNameByModel - Uses simple approach to avoid line length limits
stock GetVehicleNameByModel(mId, dest[], len)
{
	new vName[32];
	switch(mId)
	{
		case 400: vName = "Landstalker";
		case 401: vName = "Bravura";
		case 402: vName = "Buffalo";
		case 403: vName = "Linerunner";
		case 404: vName = "Perreniel";
		case 405: vName = "Sentinel";
		case 406: vName = "Dumper";
		case 407: vName = "Firetruck";
		case 408: vName = "Trashmaster";
		case 409: vName = "Stretch";
		case 410: vName = "Manana";
		case 411: vName = "Infernus";
		case 412: vName = "Voodoo";
		case 413: vName = "Pony";
		case 414: vName = "Mule";
		case 415: vName = "Cheetah";
		case 416: vName = "Ambulance";
		case 417: vName = "Leviathan";
		case 418: vName = "Moonbeam";
		case 419: vName = "Esperanto";
		case 420: vName = "Taxi";
		case 421: vName = "Washington";
		case 422: vName = "Bobcat";
		case 423: vName = "Mr Whoopee";
		case 424: vName = "BF Injection";
		case 425: vName = "Hunter";
		case 426: vName = "Premier";
		case 427: vName = "Enforcer";
		case 428: vName = "Securicar";
		case 429: vName = "Banshee";
		case 430: vName = "Predator";
		case 431: vName = "Bus";
		case 432: vName = "Rhino";
		case 433: vName = "Barracks";
		case 434: vName = "Hotknife";
		case 435: vName = "Trailer";
		case 436: vName = "Previon";
		case 437: vName = "Coach";
		case 438: vName = "Cabbie";
		case 439: vName = "Stallion";
		case 440: vName = "Rumpo";
		case 441: vName = "RC Bandit";
		case 442: vName = "Romero";
		case 443: vName = "Packer";
		case 444: vName = "Monster";
		case 445: vName = "Admiral";
		case 446: vName = "Squalo";
		case 447: vName = "Seasparrow";
		case 448: vName = "Pizzaboy";
		case 449: vName = "Tram";
		case 450: vName = "Trailer";
		case 451: vName = "Turismo";
		case 452: vName = "Speeder";
		case 453: vName = "Reefer";
		case 454: vName = "Tropic";
		case 455: vName = "Flatbed";
		case 456: vName = "Yankee";
		case 457: vName = "Caddy";
		case 458: vName = "Solair";
		case 459: vName = "Berkley's RC Van";
		case 460: vName = "Skimmer";
		case 461: vName = "PCJ-600";
		case 462: vName = "Faggio";
		case 463: vName = "Freeway";
		case 464: vName = "RC Baron";
		case 465: vName = "RC Raider";
		case 466: vName = "Glendale";
		case 467: vName = "Oceanic";
		case 468: vName = "Sanchez";
		case 469: vName = "Sparrow";
		case 470: vName = "Patriot";
		case 471: vName = "Quad";
		case 472: vName = "Coastguard";
		case 473: vName = "Dinghy";
		case 474: vName = "Hermes";
		case 475: vName = "Sabre";
		case 476: vName = "Rustler";
		case 477: vName = "ZR-350";
		case 478: vName = "Walton";
		case 479: vName = "Regina";
		case 480: vName = "Comet";
		case 481: vName = "BMX";
		case 482: vName = "Burrito";
		case 483: vName = "Camper";
		case 484: vName = "Marquis";
		case 485: vName = "Baggage";
		case 486: vName = "Dozer";
		case 487: vName = "Maverick";
		case 488: vName = "News Chopper";
		case 489: vName = "Rancher";
		case 490: vName = "FBI Rancher";
		case 491: vName = "Virgo";
		case 492: vName = "Greenwood";
		case 493: vName = "Jetmax";
		case 494: vName = "Hotring";
		case 495: vName = "Sandking";
		case 496: vName = "Blista Compact";
		case 497: vName = "Police Maverick";
		case 498: vName = "Boxville";
		case 499: vName = "Benson";
		case 500: vName = "Mesa";
		case 501: vName = "RC Goblin";
		case 502: vName = "Hotring Racer A";
		case 503: vName = "Hotring Racer B";
		case 504: vName = "Bloodring Banger";
		case 505: vName = "Rancher";
		case 506: vName = "Super GT";
		case 507: vName = "Elegant";
		case 508: vName = "Journey";
		case 509: vName = "Bike";
		case 510: vName = "Mountain Bike";
		case 511: vName = "Beagle";
		case 512: vName = "Cropdust";
		case 513: vName = "Stunt";
		case 514: vName = "Tanker";
		case 515: vName = "Roadtrain";
		case 516: vName = "Nebula";
		case 517: vName = "Majestic";
		case 518: vName = "Buccaneer";
		case 519: vName = "Shamal";
		case 520: vName = "Hydra";
		case 521: vName = "FCR-900";
		case 522: vName = "NRG-500";
		case 523: vName = "HPV1000";
		case 524: vName = "Cement Truck";
		case 525: vName = "Tow Truck";
		case 526: vName = "Fortune";
		case 527: vName = "Cadrona";
		case 528: vName = "FBI Truck";
		case 529: vName = "Willard";
		case 530: vName = "Forklift";
		case 531: vName = "Tractor";
		case 532: vName = "Combine";
		case 533: vName = "Feltzer";
		case 534: vName = "Remington";
		case 535: vName = "Slamvan";
		case 536: vName = "Blade";
		case 537: vName = "Freight";
		case 538: vName = "Streak";
		case 539: vName = "Vortex";
		case 540: vName = "Vincent";
		case 541: vName = "Bullet";
		case 542: vName = "Clover";
		case 543: vName = "Sadler";
		case 544: vName = "Firetruck";
		case 545: vName = "Hustler";
		case 546: vName = "Intruder";
		case 547: vName = "Primo";
		case 548: vName = "Cargobob";
		case 549: vName = "Tyrus";
		case 550: vName = "Sunrise";
		case 551: vName = "Merit";
		case 552: vName = "Utility";
		case 553: vName = "Nevada";
		case 554: vName = "Yosemite";
		case 555: vName = "Windsor";
		case 556: vName = "Monster A";
		case 557: vName = "Monster B";
		case 558: vName = "Uranus";
		case 559: vName = "Jester";
		case 560: vName = "Sultan";
		case 561: vName = "Stratum";
		case 562: vName = "Elegy";
		case 563: vName = "Raindance";
		case 564: vName = "RC Tiger";
		case 565: vName = "Flash";
		case 566: vName = "Tahoma";
		case 567: vName = "Savanna";
		case 568: vName = "Bandito";
		case 569: vName = "Freight Flat";
		case 570: vName = "Streak Carriage";
		case 571: vName = "Kart";
		case 572: vName = "Mower";
		case 573: vName = "Duneride";
		case 574: vName = "Sweeper";
		case 575: vName = "Broadway";
		case 576: vName = "Tornado";
		case 577: vName = "AT-400";
		case 578: vName = "DFT-30";
		case 579: vName = "Huntley";
		case 580: vName = "Stafford";
		case 581: vName = "BF-400";
		case 582: vName = "Newsvan";
		case 583: vName = "Tug";
		case 584: vName = "Trailer A";
		case 585: vName = "Emperor";
		case 586: vName = "Wayfarer";
		case 587: vName = "Euros";
		case 588: vName = "Hotdog";
		case 589: vName = "Club";
		case 590: vName = "Freight Box";
		case 591: vName = "Trailer B";
		case 592: vName = "Andromada";
		case 593: vName = "Dodo";
		case 594: vName = "RC Cam";
		case 595: vName = "Launch";
		case 596: vName = "Police Car (LSPD)";
		case 597: vName = "Police Car (SFPD)";
		case 598: vName = "Police Car (LVPD)";
		case 599: vName = "Police Rancher";
		case 600: vName = "Picador";
		case 601: vName = "S.W.A.T. Van";
		case 602: vName = "Alpha";
		case 603: vName = "Phoenix";
		case 604: vName = "Glendale";
		case 605: vName = "Sadler";
		case 606: vName = "Luggage Trailer A";
		case 607: vName = "Luggage Trailer B";
		case 608: vName = "Stair Trailer";
		case 609: vName = "Boxville";
		case 610: vName = "Farm Plow";
		case 611: vName = "Utility Trailer";
		default: vName = "Desconocido";
	}
	format(dest, len, "%s", vName);
	return 1;
}

// =========================================================
// FUNCIONES AUXILIARES (AL FINAL DEL ARCHIVO)
// =========================================================

stock ShowWelcomeHeader(playerid) {
	TextDrawShowForPlayer(playerid, gHeaderBase);
	TextDrawShowForPlayer(playerid, gHeaderVITA);
	TextDrawShowForPlayer(playerid, gCardDeco1);
	TextDrawShowForPlayer(playerid, gCardDeco2);
	TextDrawShowForPlayer(playerid, gCardDeco3);
	TextDrawShowForPlayer(playerid, gCardDeco4);
}

stock HideWelcomeHeader(playerid) {
	TextDrawHideForPlayer(playerid, gHeaderBase);
	TextDrawHideForPlayer(playerid, gHeaderVITA);
	TextDrawHideForPlayer(playerid, gCardDeco1);
	TextDrawHideForPlayer(playerid, gCardDeco2);
	TextDrawHideForPlayer(playerid, gCardDeco3);
	TextDrawHideForPlayer(playerid, gCardDeco4);
}

// =========================================================
// FUNCIÓN PARA ACTUALIZAR LA BARRA DE PROGRESO DE NIVEL
// =========================================================

stock ActualizarNivelHUD(playerid)
{
	if(playerid == INVALID_PLAYER_ID || !IsPlayerConnected(playerid)) return 0;

	// 1. Calcular experiencia requerida (Fórmula: 7 * Nivel)
	new req = 7 * PlayerDatos[playerid][nivel];
	if(req < 7) req = 7;

	// 2. Calcular el porcentaje de progreso (0.0 a 100.0)
	new Float:porcentaje = (float(PlayerDatos[playerid][paydays]) / float(req)) * 100.0;
	if(porcentaje > 100.0) porcentaje = 100.0;
	if(porcentaje < 0.0) porcentaje = 0.0;

	// 3. Actualizar el ancho de la barra de progreso (capa 2)
	// Parámetros de la barra (ANCHO COMPLETO)
	new Float:barra_x = 0.0;
	new Float:barra_ancho = 640.0;

	// Calcular la posición final usando la macro pb_percent
	new Float:pos_final = pb_percent(barra_x + 4.0, barra_ancho - 12.0, 100.0, porcentaje);

	// 4. Aplicar el nuevo tamaño y mostrar capas de fondo/borde
	PlayerTextDrawTextSize(playerid, pBarraNivel[playerid][2], pos_final, 0.0);

	// Si el jugador está logeado y NO está en spectate (o ya spawneó), mostrar todo
	PlayerTextDrawShow(playerid, pBarraNivel[playerid][0]); // Borde
	PlayerTextDrawShow(playerid, pBarraNivel[playerid][1]); // Fondo

	// 5. Mostrar/ocultar la barra de progreso según el porcentaje
	if(porcentaje > 0.0)
	{
		PlayerTextDrawShow(playerid, pBarraNivel[playerid][2]);
	}
	else
	{
		PlayerTextDrawHide(playerid, pBarraNivel[playerid][2]);
	}

	return 1;
}


// Función Forward para el Timer
// ==============================================================================
// --- BACKEND: LÓGICA DEL SISTEMA DE GASOLINA Y AUXILIARES ---
// ==============================================================================

forward ProcesarConsumoGasolina();
public ProcesarConsumoGasolina()
{
	new engine, lights, alarm, doors, bonnet, boot, objective;
	new driver_id;

	for(new v = 1; v < MAX_VEHICLES; v++)
	{
		if(!IsValidVehicle(v)) continue;

		GetVehicleParamsEx(v, engine, lights, alarm, doors, bonnet, boot, objective);

		if(engine == 1 && VehiculoGasolina[v] > 0)
		{
			VehiculoGasolina[v]--;

			if(VehiculoGasolina[v] <= 0)
			{
				VehiculoGasolina[v] = 0;
				SetVehicleParamsEx(v, 0, lights, alarm, doors, bonnet, boot, objective);

				driver_id = GetVehicleDriverID_Func(v);
				if(driver_id != INVALID_PLAYER_ID) {
					GameTextForPlayer(driver_id, "~r~SIN GASOLINA!", 4000, 3);
				}
			}
		}
	}
	return 1;
}

stock GetVehicleDriverID_Func(vehicleid)
{
	for(new i = 0; i < MAX_PLAYERS; i++) {
		if(IsPlayerConnected(i) && GetPlayerVehicleID(i) == vehicleid && GetPlayerState(i) == PLAYER_STATE_DRIVER) {
			return i;
		}
	}
	return INVALID_PLAYER_ID;
}

stock GetVehicleSpeedKMH_Func(vehicleid)
{
	new Float:Vx, Float:Vy, Float:Vz, Float:rtn;
	GetVehicleVelocity(vehicleid, Vx, Vy, Vz);
	rtn = floatsqroot(Vx*Vx + Vy*Vy + Vz*Vz);
	return floatround(rtn * 180.0);
}

// ==============================================================================
// --- FRONTEND: FUNCIONES VISUALES (ESTILO REDONDEADO NATIVO) ---
// ==============================================================================

stock CreateNativeRoundedSpeedo(playerid)
{
	// --- 1. EL "PUZZLE" DEL FONDO (CORONA + CUERPO PROCEDURAL DE 20 CAPAS) ---
	// LA CORONA: Central
	ptd_SpeedoBorde[playerid] = CreatePlayerTextDraw(playerid, 520.0, 373.0, "l");
	PlayerTextDrawFont(playerid, ptd_SpeedoBorde[playerid], 3);
	PlayerTextDrawLetterSize(playerid, ptd_SpeedoBorde[playerid], 85.0, 7.5);
	PlayerTextDrawAlignment(playerid, ptd_SpeedoBorde[playerid], 2);
	PlayerTextDrawColor(playerid, ptd_SpeedoBorde[playerid], 0x00000088);
	PlayerTextDrawSetShadow(playerid, ptd_SpeedoBorde[playerid], 0);

	// CUERPO CENTRAL (Sólido relativo)
	ptd_SpeedoFondo[playerid] = CreatePlayerTextDraw(playerid, 460.0, 394.0, "_");
	PlayerTextDrawUseBox(playerid, ptd_SpeedoFondo[playerid], 1);
	PlayerTextDrawBoxColor(playerid, ptd_SpeedoFondo[playerid], 0x00000088);
	PlayerTextDrawTextSize(playerid, ptd_SpeedoFondo[playerid], 580.0, 0.0);
	PlayerTextDrawLetterSize(playerid, ptd_SpeedoFondo[playerid], 0.0, 5.3);

	// GRADIENTE PROCEDURAL (10 capas por lado para suavidad total)
	// Usamos pasos de 4.0 unidades para que el desvanecido sea denso y suave
	new const opacidades[] = { 0x66, 0x55, 0x44, 0x33, 0x22, 0x18, 0x10, 0x08, 0x04, 0x02 };
	for(new i = 0; i < 10; i++)
	{
		// Izquierda
		new Float:posX_L = 460.0 - ((i + 1) * 4.0);
		ptd_SpeedoFade[playerid][i] = CreatePlayerTextDraw(playerid, posX_L, 394.0, "_");
		PlayerTextDrawUseBox(playerid, ptd_SpeedoFade[playerid][i], 1);
		PlayerTextDrawBoxColor(playerid, ptd_SpeedoFade[playerid][i], (0x00000000 | opacidades[i]));
		PlayerTextDrawTextSize(playerid, ptd_SpeedoFade[playerid][i], posX_L + 4.0, 0.0);
		PlayerTextDrawLetterSize(playerid, ptd_SpeedoFade[playerid][i], 0.0, 5.3);

		// Derecha
		new Float:posX_R = 580.0 + (i * 4.0);
		ptd_SpeedoFade[playerid][10 + i] = CreatePlayerTextDraw(playerid, posX_R, 394.0, "_");
		PlayerTextDrawUseBox(playerid, ptd_SpeedoFade[playerid][10 + i], 1);
		PlayerTextDrawBoxColor(playerid, ptd_SpeedoFade[playerid][10 + i], (0x00000000 | opacidades[i]));
		PlayerTextDrawTextSize(playerid, ptd_SpeedoFade[playerid][10 + i], posX_R + 4.0, 0.0);
		PlayerTextDrawLetterSize(playerid, ptd_SpeedoFade[playerid][10 + i], 0.0, 5.3);
	}

	// --- 2. VELOCIDAD CENTRAL ---
	ptd_KMHLabelTxt[playerid] = CreatePlayerTextDraw(playerid, 520.000000, 390.000000, "KM/H");
	PlayerTextDrawLetterSize(playerid, ptd_KMHLabelTxt[playerid], 0.22, 0.9);
	PlayerTextDrawAlignment(playerid, ptd_KMHLabelTxt[playerid], 2);
	PlayerTextDrawColor(playerid, ptd_KMHLabelTxt[playerid], 0xAAAAAAFF);
	PlayerTextDrawFont(playerid, ptd_KMHLabelTxt[playerid], 2);
	PlayerTextDrawSetProportional(playerid, ptd_KMHLabelTxt[playerid], 1);

	ptd_SpeedValueNum[playerid] = CreatePlayerTextDraw(playerid, 520.000000, 396.000000, "0");
	PlayerTextDrawLetterSize(playerid, ptd_SpeedValueNum[playerid], 0.75, 3.2);
	PlayerTextDrawAlignment(playerid, ptd_SpeedValueNum[playerid], 2);
	PlayerTextDrawColor(playerid, ptd_SpeedValueNum[playerid], -1);
	PlayerTextDrawFont(playerid, ptd_SpeedValueNum[playerid], 1);
	PlayerTextDrawSetProportional(playerid, ptd_SpeedValueNum[playerid], 1);

	// --- 3. FILA INFERIOR (FUEL / ODO / HP) ---
	// Ajustados un poco más hacia afuera para aprovechar el ancho
	ptd_FuelValueNum[playerid] = CreatePlayerTextDraw(playerid, 450.000000, 427.000000, "100");
	PlayerTextDrawLetterSize(playerid, ptd_FuelValueNum[playerid], 0.4, 1.6);
	PlayerTextDrawAlignment(playerid, ptd_FuelValueNum[playerid], 2);
	PlayerTextDrawColor(playerid, ptd_FuelValueNum[playerid], 0xFF8C00FF);
	PlayerTextDrawFont(playerid, ptd_FuelValueNum[playerid], 2);
	PlayerTextDrawSetProportional(playerid, ptd_FuelValueNum[playerid], 1);

	ptd_SpeedoOdometer[playerid] = CreatePlayerTextDraw(playerid, 520.000000, 432.000000, "0000000");
	PlayerTextDrawLetterSize(playerid, ptd_SpeedoOdometer[playerid], 0.18, 0.9);
	PlayerTextDrawAlignment(playerid, ptd_SpeedoOdometer[playerid], 2);
	PlayerTextDrawColor(playerid, ptd_SpeedoOdometer[playerid], 0xCCCCCCFF);
	PlayerTextDrawFont(playerid, ptd_SpeedoOdometer[playerid], 2);
	PlayerTextDrawSetProportional(playerid, ptd_SpeedoOdometer[playerid], 1);

	// Etiqueta "Kilometraje" encima del odómetro
	ptd_KilometrajeLabel[playerid] = CreatePlayerTextDraw(playerid, 520.000000, 423.000000, "Kilometraje");
	PlayerTextDrawLetterSize(playerid, ptd_KilometrajeLabel[playerid], 0.18, 0.9);
	PlayerTextDrawAlignment(playerid, ptd_KilometrajeLabel[playerid], 2);
	PlayerTextDrawColor(playerid, ptd_KilometrajeLabel[playerid], 0x888888FF);
	PlayerTextDrawFont(playerid, ptd_KilometrajeLabel[playerid], 2);
	PlayerTextDrawSetProportional(playerid, ptd_KilometrajeLabel[playerid], 1);

	ptd_HPValueNum[playerid] = CreatePlayerTextDraw(playerid, 590.000000, 427.000000, "1000");
	PlayerTextDrawLetterSize(playerid, ptd_HPValueNum[playerid], 0.4, 1.6);
	PlayerTextDrawAlignment(playerid, ptd_HPValueNum[playerid], 2);
	PlayerTextDrawColor(playerid, ptd_HPValueNum[playerid], 0x33FF33FF);
	PlayerTextDrawFont(playerid, ptd_HPValueNum[playerid], 2);
	PlayerTextDrawSetProportional(playerid, ptd_HPValueNum[playerid], 1);
}

stock DestroyNativeSpeedo(playerid)
{
	PlayerTextDrawDestroy(playerid, ptd_SpeedoBorde[playerid]);
	PlayerTextDrawDestroy(playerid, ptd_SpeedoFondo[playerid]);
	for(new i = 0; i < 20; i++) PlayerTextDrawDestroy(playerid, ptd_SpeedoFade[playerid][i]);
	PlayerTextDrawDestroy(playerid, ptd_SpeedValueNum[playerid]);
	PlayerTextDrawDestroy(playerid, ptd_KMHLabelTxt[playerid]);
	PlayerTextDrawDestroy(playerid, ptd_FuelValueNum[playerid]);
	PlayerTextDrawDestroy(playerid, ptd_HPValueNum[playerid]);
	PlayerTextDrawDestroy(playerid, ptd_SpeedoOdometer[playerid]);
	PlayerTextDrawDestroy(playerid, ptd_KilometrajeLabel[playerid]);

	if(pSpeedoTimer[playerid]) KillTimer(pSpeedoTimer[playerid]);
	pSpeedoTimer[playerid] = 0;
}

stock ToggleNativeSpeedo(playerid, toggle)
{
	if(toggle)
	{
		PlayerTextDrawShow(playerid, ptd_SpeedoBorde[playerid]);
		PlayerTextDrawShow(playerid, ptd_SpeedoFondo[playerid]);
		for(new i = 0; i < 20; i++) PlayerTextDrawShow(playerid, ptd_SpeedoFade[playerid][i]);
		PlayerTextDrawShow(playerid, ptd_SpeedValueNum[playerid]);
		PlayerTextDrawShow(playerid, ptd_KMHLabelTxt[playerid]);
		PlayerTextDrawShow(playerid, ptd_FuelValueNum[playerid]);
		PlayerTextDrawShow(playerid, ptd_HPValueNum[playerid]);
		PlayerTextDrawShow(playerid, ptd_SpeedoOdometer[playerid]);
		PlayerTextDrawShow(playerid, ptd_KilometrajeLabel[playerid]);

		if(pSpeedoTimer[playerid]) KillTimer(pSpeedoTimer[playerid]);
		pSpeedoTimer[playerid] = SetTimerEx("UpdateSpeedo", 200, true, "i", playerid);
	}
	else
	{
		PlayerTextDrawHide(playerid, ptd_SpeedoBorde[playerid]);
		PlayerTextDrawHide(playerid, ptd_SpeedoFondo[playerid]);
		for(new i = 0; i < 20; i++) PlayerTextDrawHide(playerid, ptd_SpeedoFade[playerid][i]);
		PlayerTextDrawHide(playerid, ptd_SpeedValueNum[playerid]);
		PlayerTextDrawHide(playerid, ptd_KMHLabelTxt[playerid]);
		PlayerTextDrawHide(playerid, ptd_FuelValueNum[playerid]);
		PlayerTextDrawHide(playerid, ptd_HPValueNum[playerid]);
		PlayerTextDrawHide(playerid, ptd_SpeedoOdometer[playerid]);
		PlayerTextDrawHide(playerid, ptd_KilometrajeLabel[playerid]);

		if(pSpeedoTimer[playerid]) KillTimer(pSpeedoTimer[playerid]);
		pSpeedoTimer[playerid] = 0;
	}
}

forward UpdateSpeedo(playerid);
public UpdateSpeedo(playerid)
{
	if(!IsPlayerConnected(playerid)) return 0;
	if(!IsPlayerInAnyVehicle(playerid)) return 0;

	new vehicleid = GetPlayerVehicleID(playerid);
	new str[16];

	// 1. VELOCIDAD
	new speed = GetVehicleSpeedKMH_Func(vehicleid);
	format(str, sizeof(str), "%d", speed);
	PlayerTextDrawSetString(playerid, ptd_SpeedValueNum[playerid], str);

	// 2. GASOLINA
	format(str, sizeof(str), "%d", VehiculoGasolina[vehicleid]);
	PlayerTextDrawSetString(playerid, ptd_FuelValueNum[playerid], str);

	// 3. HP
	new Float:hp;
	GetVehicleHealth(vehicleid, hp);
	format(str, sizeof(str), "%.0f", hp);
	PlayerTextDrawSetString(playerid, ptd_HPValueNum[playerid], str);

	// 4. ODÓMETRO (Simulado basado en velocidad)
	VehiculoOdometer[vehicleid] += float(speed) / 18.0;
	format(str, sizeof(str), "%07.0f", VehiculoOdometer[vehicleid]);
	PlayerTextDrawSetString(playerid, ptd_SpeedoOdometer[playerid], str);

	return 1;
}




// ==============================================================================
// --- SISTEMA DE TIENDAS CENTRALIZADO (PROFESIONAL) ---
// ==============================================================================

stock SetupSistemaTiendas()
{
	// --- Configurar 24/7 ---
	for(new i = 0; i < sizeof(gTiendas247); i++)
	{
		CreateDynamicPickup(1318, 1, gTiendas247[i][tienda_ext_x], gTiendas247[i][tienda_ext_y], gTiendas247[i][tienda_ext_z], 0, 0);
		new text[64];
		format(text, sizeof(text), "{FFB6C1}%s\n{FFFFFF}Pulsa 'F' para entrar", gTiendas247[i][tienda_nombre]);
		CreateDynamic3DTextLabel(text, 0xFFB6C1FF, gTiendas247[i][tienda_ext_x], gTiendas247[i][tienda_ext_y], gTiendas247[i][tienda_ext_z] + 0.5, 15.0);

		// Salida
		CreateDynamicPickup(1318, 1, gTiendas247[i][tienda_int_x], gTiendas247[i][tienda_int_y], gTiendas247[i][tienda_int_z], i + 100, gTiendas247[i][tienda_interior]);
		CreateDynamic3DTextLabel("{FFB6C1}Salida\n{FFFFFF}Pulsa 'F' para salir", 0xFFB6C1FF, gTiendas247[i][tienda_int_x], gTiendas247[i][tienda_int_y], gTiendas247[i][tienda_int_z] + 0.5, 10.0, .worldid = i + 100, .interiorid = gTiendas247[i][tienda_interior]);

		// Actor (Clerk) y Areas de compra - Refinado con coordenadas GM.pwn
		new Float:ax, Float:ay, Float:az, Float:aa;
		if(gTiendas247[i][tienda_interior] == 17) {
			ax = -29.9808; ay = -186.9911; az = 1003.5469; aa = 0.0;
			CreateDynamicActor(221, ax, ay, az, aa, .worldid = i + 100, .interiorid = 17);
			CreateDynamic3DTextLabel("{FFFF00}Vendedor Habibi\n{FFFFFF}Apunta para robar", 0xFFFF00FF, ax, ay, az + 1.1, 5.0, .worldid = i + 100, .interiorid = 17);
			// Texto en el mostrador (GM.pwn style)
			CreateDynamic3DTextLabel("{66CCFF}Pulsa {FF0000}'Y'{66CCFF} para ver el listado de productos.",0xFFFFFFFF, -30.7663,-185.6644,1003.5469, 5.0, .worldid = i + 100, .interiorid = 17);
		} else if(gTiendas247[i][tienda_interior] == 18) {
			ax = -26.4719; ay = -91.5647; az = 1003.5469; aa = 180.0; // Detrás del mostrador
			CreateDynamicActor(221, ax, ay, az, aa, .worldid = i + 100, .interiorid = 18);
			CreateDynamic3DTextLabel("{FFFF00}Vendedor Habibi\n{FFFFFF}Apunta para robar", 0xFFFF00FF, ax, ay, az + 1.1, 5.0, .worldid = i + 100, .interiorid = 18);
			// Texto en el mostrador (GM.pwn style)
			CreateDynamic3DTextLabel("{66CCFF}Pulsa {FF0000}'Y'{66CCFF} para ver el listado de productos.",0xFFFFFFFF, -28.0060,-89.9514,1003.5469, 5.0, .worldid = i + 100, .interiorid = 18);
		} else {
			ax = gTiendas247[i][tienda_int_x] + 2.0; ay = gTiendas247[i][tienda_int_y]; az = gTiendas247[i][tienda_int_z];
			CreateDynamicActor(221, ax, ay, az, 0.0, .worldid = i + 100, .interiorid = gTiendas247[i][tienda_interior]);
			CreateDynamic3DTextLabel("{FFFF00}Apunta con un arma para robar", 0xFFFF00FF, ax, ay, az + 1.1, 5.0, .worldid = i + 100, .interiorid = gTiendas247[i][tienda_interior]);
			CreateDynamic3DTextLabel("{33FF33}Usa /comprar productos", 0x00FF00FF, ax, ay, az + 0.9, 5.0, .worldid = i + 100, .interiorid = gTiendas247[i][tienda_interior]);
		}
	}

	// --- Configurar Tiendas de Ropa ---
	for(new i = 0; i < sizeof(gTiendasRopa); i++)
	{
		CreateDynamicPickup(1318, 1, gTiendasRopa[i][tienda_ext_x], gTiendasRopa[i][tienda_ext_y], gTiendasRopa[i][tienda_ext_z], 0, 0);
		new text[64];
		format(text, sizeof(text), "{33FF33}%s\n{FFFFFF}Pulsa 'F' para entrar", gTiendasRopa[i][tienda_nombre]);
		CreateDynamic3DTextLabel(text, 0x33FF33FF, gTiendasRopa[i][tienda_ext_x], gTiendasRopa[i][tienda_ext_y], gTiendasRopa[i][tienda_ext_z] + 0.5, 15.0);

		// Salida
		CreateDynamicPickup(1318, 1, gTiendasRopa[i][tienda_int_x], gTiendasRopa[i][tienda_int_y], gTiendasRopa[i][tienda_int_z], i + 200, gTiendasRopa[i][tienda_interior]);
		CreateDynamic3DTextLabel("{33FF33}Salida\n{FFFFFF}Pulsa 'F' para salir", 0x33FF33FF, gTiendasRopa[i][tienda_int_x], gTiendasRopa[i][tienda_int_y], gTiendasRopa[i][tienda_int_z] + 0.5, 10.0, .worldid = i + 200, .interiorid = gTiendasRopa[i][tienda_interior]);

		// Actor (Clerk) y Area de compra (Refinado GM.pwn)
		new Float:ax, Float:ay, Float:az, Float:aa, Float:lx, Float:ly, Float:lz;
		switch(gTiendasRopa[i][tienda_interior]) {
			case 11: { lx = 207.7379; ly = -109.0199; lz = 1005.1328; ax = 207.7; ay = -112.0; az = 1005.1328; aa = 0.0; } // Binco
			case 12: { lx = 226.2939; ly = -7.4315; lz = 1002.2109;  ax = 226.3; ay = -9.5; az = 1002.2109; aa = 0.0; }   // Victim
			case 16: { lx = 161.3910; ly = -93.1591; lz = 1001.8046; ax = 161.4; ay = -91.0; az = 1001.8046; aa = 180.0; }  // ZIP
			case 1:  { lx = 203.7779; ly = -48.4923; lz = 1001.8046; ax = 203.8; ay = -50.5; az = 1001.8046; aa = 0.0; }  // SubUrban
			case 14: { lx = 204.3329; ly = -166.6949; lz = 1000.5234; ax = 204.3; ay = -169.0; az = 1000.5234; aa = 0.0; } // DidierSachs
			default: { lx = gTiendasRopa[i][tienda_int_x]; ly = gTiendasRopa[i][tienda_int_y]; lz = gTiendasRopa[i][tienda_int_z]; ax = lx + 1.5; ay = ly; az = lz; aa = 0.0; }
		}

		CreateDynamicActor(ObtenerVendedorTienda(gTiendasRopa[i][tienda_interior]), ax, ay, az, aa, .worldid = i + 200, .interiorid = gTiendasRopa[i][tienda_interior]);
		CreateDynamic3DTextLabel("{FFFF00}Apunta con un arma para robar", 0xFFFF00FF, ax, ay, az + 1.1, 5.0, .worldid = i + 200, .interiorid = gTiendasRopa[i][tienda_interior]);
		CreateDynamic3DTextLabel("{33FF33}Mostrador\n{FFFFFF}Pulsa 'Y' para comprar", 0x33FF33FF, lx, ly, lz, 5.0, .worldid = i + 200, .interiorid = gTiendasRopa[i][tienda_interior]);
	}

	// --- SEX SHOP (PROFESIONAL PINK STYLE) ---
	CreateDynamicPickup(1318, 1, 1137.9938, -1365.5095, 13.9843, 0, 0);
	CreateDynamic3DTextLabel("{FFB6C1}Sex Shop LS\n{FFFFFF}Pulsa 'F' para entrar", 0xFFB6C1FF, 1137.9938, -1365.5095, 14.5, 15.0);

	// Actor interior SexShop (Shifu) - GM.pwn adjustment
	new Float:sx = -103.9885, Float:sy = -24.2162, Float:sz = 1000.7188;
	CreateDynamicActor(237, sx, sy, sz, 356.7103, .interiorid = 3);
	CreateDynamic3DTextLabel("{FFFF00}Vendedor Shifu\n{FFFFFF}Apunta para robar", 0xFFFF00FF, sx, sy, sz + 1.1, 5.0, .interiorid = 3);

	// Area de compra SexShop (GM.pwn counter coordinates)
	CreateDynamic3DTextLabel("{66CCFF}Pulsa {FF0000}'Y'{66CCFF} para comprar", 0xFFFFFFFF, -103.9013, -22.6749, 1000.7188, 5.0, .interiorid = 3);
}

stock ObtenerVendedorTienda(interiorid)
{
	switch(interiorid) {
		case 11: return 178; // Binco
		case 1: return 172; // Suburban
		case 12: return 171; // Victim
		case 14: return 178; // Didier Sachs
		case 16: return 178; // Zip
		case 3: return 178; // ProLaps
	}
	return 178;
}

// ================= SISTEMA DE ICONOS STREAMING =================
forward ProcesarIconosTiendas();
public ProcesarIconosTiendas()
{
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(!IsPlayerConnected(i)) continue;
		if(!PlayerDatos[i][logeado]) continue;

		new Float:px, Float:py, Float:pz;
		GetPlayerPos(i, px, py, pz);

		// Iconos 24/7 (Cercanía 200m)
		for(new j = 0; j < sizeof(gTiendas247); j++) {
			if(IsPlayerInRangeOfPoint(i, 200.0, gTiendas247[j][tienda_ext_x], gTiendas247[j][tienda_ext_y], gTiendas247[j][tienda_ext_z]))
				SetPlayerMapIcon(i, 10 + j, gTiendas247[j][tienda_ext_x], gTiendas247[j][tienda_ext_y], gTiendas247[j][tienda_ext_z], 17, 0, MAPICON_LOCAL);
			else RemovePlayerMapIcon(i, 10 + j);
		}

		// Iconos Ropa
		for(new j = 0; j < sizeof(gTiendasRopa); j++) {
			if(IsPlayerInRangeOfPoint(i, 200.0, gTiendasRopa[j][tienda_ext_x], gTiendasRopa[j][tienda_ext_y], gTiendasRopa[j][tienda_ext_z]))
				SetPlayerMapIcon(i, 30 + j, gTiendasRopa[j][tienda_ext_x], gTiendasRopa[j][tienda_ext_y], gTiendasRopa[j][tienda_ext_z], 45, 0, MAPICON_LOCAL);
			else RemovePlayerMapIcon(i, 30 + j);
		}

		// Icono SexShop
		if(IsPlayerInRangeOfPoint(i, 200.0, 1137.9938, -1365.5095, 13.9843))
			SetPlayerMapIcon(i, 50, 1137.9938, -1365.5095, 13.9843, 17, 0, MAPICON_LOCAL);
		else RemovePlayerMapIcon(i, 50);
	}
	return 1;
}

// Helper robusto para separar strings (strexplode)
stock strexplode(output[][], const string[], const delimiter[] = ",")
{
	new idx = 0, count = 0, dlen = strlen(delimiter);
	new len = strlen(string);
	new pos = 0;
	new limit = 14; // Hardcoded limit based on usage context (parts[14][8])

	while(pos < len && count < limit)
	{
		idx = strfind(string, delimiter, false, pos);
		if(idx == -1)
		{
			strmid(output[count], string, pos, len, 8); // 8 is max len of parts column
			count++;
			break;
		}
		strmid(output[count], string, pos, idx, 8);
		pos = idx + dlen;
		count++;
	}
	return count;
}

// ================= ETIQUETAS DE ROL =================
forward ActualizarLabelRol(playerid);
public ActualizarLabelRol(playerid)
{
	// 1. Limpiar label existente
	if(pAdminLabel[playerid] != Text3D:INVALID_3DTEXT_ID)
	{
		Delete3DTextLabel(pAdminLabel[playerid]);
		pAdminLabel[playerid] = Text3D:INVALID_3DTEXT_ID;
	}

	// 2. Si está agonizando o desconectado, no mostrar nada
	if(!IsPlayerConnected(playerid) || PlayerDatos[playerid][agonizando]) return 1;

	new textoRol[64];
	new colorRol = COLOR_BLANCO;
	new bool:mostrar = false;

	// 3. Determinar Rol (Prioridad: Admin > SWAT > Policía > Nada)
	if(PlayerDatos[playerid][admin] > 0)
	{
		format(textoRol, sizeof(textoRol), "Administrador");
		colorRol = COLOR_ROJO;
		mostrar = true;
	}
	else if(PlayerDatos[playerid][trabajo] == 1) // Policía/SWAT
	{
		if(PlayerDatos[playerid][es_swat])
		{
			format(textoRol, sizeof(textoRol), "S.W.A.T.");
			colorRol = 0x0000FFFF; // Azul puro/oscuro
			mostrar = true;
		}
		else
		{
			// Obtener nombre del rango
			new nombreRango[32];
			switch(PlayerDatos[playerid][rango_policia])
			{
				case 1: format(nombreRango, sizeof(nombreRango), "Cadete");
				case 2: format(nombreRango, sizeof(nombreRango), "Oficial");
				case 3: format(nombreRango, sizeof(nombreRango), "Cabo");
				case 4: format(nombreRango, sizeof(nombreRango), "Sargento");
				case 5: format(nombreRango, sizeof(nombreRango), "Teniente");
				case 6: format(nombreRango, sizeof(nombreRango), "Capitan");
				case 7: format(nombreRango, sizeof(nombreRango), "Inspector");
				case 8: format(nombreRango, sizeof(nombreRango), "Comisario");
				default: format(nombreRango, sizeof(nombreRango), "Policia");
			}

			if(PlayerDatos[playerid][rango_policia] >= 1 && PlayerDatos[playerid][rango_policia] <= 8)
			{
				format(textoRol, sizeof(textoRol), "Policía %s", nombreRango);
			}
			else
			{
				format(textoRol, sizeof(textoRol), "%s", nombreRango);
			}
			colorRol = 0x3399FFFF; // Azul policía claro
			mostrar = true;
		}
	}

	// 4. Crear Label si corresponde
	if(mostrar)
	{
		// Misma altura que Jugador Herido (0.4)
		pAdminLabel[playerid] = Create3DTextLabel(textoRol, colorRol, 0.0, 0.0, 0.4, 20.0, 0, 1);
		Attach3DTextLabelToPlayer(pAdminLabel[playerid], playerid, 0.0, 0.0, 0.4);
	}

	return 1;
}

// ================= SISTEMA DE TUNING Y PERSISTENCIA AUTO =================

public OnVehicleRespray(playerid, vehicleid, color1, color2)
{
	// Verificar si es vehículo propio
	new slot = EsVehiculoPropio(playerid, vehicleid);
	if(slot != -1)
	{
		PlayerVehiculoColor1[playerid][slot] = color1;
		PlayerVehiculoColor2[playerid][slot] = color2;
		GuardarVehiculoPropio(playerid, slot);
		SendClientMessage(playerid, COLOR_VERDE, "Color del vehículo guardado.");
	}
	return 1;
}

public OnVehicleMod(playerid, vehicleid, componentid)
{
	new slot = EsVehiculoPropio(playerid, vehicleid);
	if(slot != -1)
	{
		// GuardarVehiculoPropio serializa los componentes actuales,
		// así que basta con llamarlo tras la modificación.
		GuardarVehiculoPropio(playerid, slot);
		// No enviamos mensaje para no spaamear si instala varios componentes
	}
	return 1;
}

// ================= COMANDOS DE VEHÍCULOS =================

CMD:estacionar(playerid, params[])
{
	if(!PlayerDatos[playerid][logeado]) return 0;
	if(!IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COLOR_ROJO, "Debes estar dentro de tu vehículo para estacionarlo.");

	new vehicleid = GetPlayerVehicleID(playerid);
	new slot = EsVehiculoPropio(playerid, vehicleid);

	if(slot == -1) return SendClientMessage(playerid, COLOR_ROJO, "Este vehículo no te pertenece.");

	// Obtener posición actual
	new Float:x, Float:y, Float:z, Float:a;
	GetVehiclePos(vehicleid, x, y, z);
	GetVehicleZAngle(vehicleid, a);

	// Actualizar datos de spawn
	// Nota: GuardarVehiculoPropio guarda pos_x/y/z actuales Y spawn_x/y/z?
	// Revisando GuardarVehiculoPropio, guarda pos_x... pero necesitamos actualizar spawn_x EXPLÍCITAMENTE.
	// Actualizamos la query en caliente aquí o modificamos el sistema.
	// Lo mejor es hacer un UPDATE directo para spawn_*

	new query[256];
	mysql_format(dbHandle, query, sizeof(query), "UPDATE vehiculos_jugadores SET spawn_x = %.2f, spawn_y = %.2f, spawn_z = %.2f, spawn_angulo = %.2f WHERE id = %d",
		x, y, z, a, PlayerVehiculoDB[playerid][slot]);
	mysql_tquery(dbHandle, query);

	// Apagar motor al estacionar
	new engine, lights, alarm, doors, bonnet, boot, objective;
	GetVehicleParamsEx(vehicleid, engine, lights, alarm, doors, bonnet, boot, objective);
	SetVehicleParamsEx(vehicleid, 0, lights, alarm, doors, bonnet, boot, objective);

	SendClientMessage(playerid, COLOR_AMARILLO, "Vehículo estacionado y motor apagado. Aquí aparecerá al usar la Grúa o al respawnear.");
	return 1;
}

CMD:localizar(playerid, params[])
{
	if(!PlayerDatos[playerid][logeado]) return 0;

	// Mostrar lista de vehículos propios
	new lista[512] = "Vehículo\tEstado\n";
	new count = 0;

	for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++)
	{
		if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID)
		{
			new modelo = PlayerVehiculoModelo[playerid][i];
			// Usamos helper o formato
			format(lista, sizeof(lista), "%s%s [%s]\t%s\n", lista, ObtenerNombreVehiculo(modelo), PlayerVehiculoMatricula[playerid][i], "Desplegado");
			count++;
		}
		else if(PlayerVehiculoDB[playerid][i] != 0) // Existe en DB pero no spawneado? (Raro con este sistema, siempre carga)
		{
			// Si el sistema siempre carga todo, esto no deberia pasar salvo bug
		}
	}

	if(count == 0) return SendClientMessage(playerid, COLOR_ROJO, "No tienes vehículos activos.");

	ShowPlayerDialog(playerid, DIALOG_LOCALIZAR_AUTO, DIALOG_STYLE_TABLIST_HEADERS, "Localizar Vehículo", lista, "Localizar", "Cancelar");
	return 1;
}

// Helper simple para nombre de autos (si no existe, usar modelo)
stock ObtenerNombreVehiculo(modelid)
{
	new name[32];
	format(name, 32, "Modelo %d", modelid);
	// Aquí podrías integrar un array de nombres reales si tienes uno,
	// por ahora devolvemos "Modelo X" genérico o buscamos una función existente.
	return name;
}

// ================= LOGICA DIALOGOS VEHICULOS (GRUA/LOCALIZAR) =================
#define DIALOG_LOCALIZAR_AUTO 10001
#define DIALOG_GRUA_LISTA     10002

forward OnGruaRecuperar(playerid, vehicleid);
public OnGruaRecuperar(playerid, vehicleid)
{
	if(cache_num_rows() > 0)
	{
		new Float:sx, Float:sy, Float:sz, Float:sa;
		cache_get_value_name_float(0, "spawn_x", sx);
		cache_get_value_name_float(0, "spawn_y", sy);
		cache_get_value_name_float(0, "spawn_z", sz);
		cache_get_value_name_float(0, "spawn_angulo", sa);

		// Respawnear y mover
		SetVehicleToRespawn(vehicleid);
		SetVehiclePos(vehicleid, sx, sy, sz);
		SetVehicleZAngle(vehicleid, sa);
		LinkVehicleToInterior(vehicleid, 0);
		SetVehicleVirtualWorld(vehicleid, 0);

		SendClientMessage(playerid, COLOR_VERDE, "* Grúa: Su vehículo ha sido remolcado a su último punto de estacionamiento.");
	}
	else
	{
		SendClientMessage(playerid, COLOR_ROJO, "* Grúa: Error al localizar el punto de estacionamiento. Contacte un administrador.");
	}
	return 1;
}

// Nota: Debes llamar a ProcesarDialogosVehiculos(playerid, dialogid, response, listitem)
// desde tu OnDialogResponse principal si no puedes inyectar código directo.
stock ProcesarDialogosVehiculos(playerid, dialogid, response, listitem)
{
	if(dialogid == DIALOG_LOCALIZAR_AUTO)
	{
		if(!response) return 1;
		new count = 0;
		new slot_real = -1;
		for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++)
		{
			if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID)
			{
				if(count == listitem) { slot_real = i; break; }
				count++;
			}
		}

		if(slot_real != -1)
		{
			new vid = PlayerVehiculoID[playerid][slot_real];
			new Float:x, Float:y, Float:z;
			GetVehiclePos(vid, x, y, z);
			SetPlayerCheckpoint(playerid, x, y, z, 5.0);
			pCheckpointType[playerid] = 1; // Marcar tipo checkpoint
			SendClientMessage(playerid, COLOR_VERDE, "¡Vehículo localizado! Sigue el marcador rojo en el mapa.");
		}
		return 1;
	}

	if(dialogid == DIALOG_GRUA_LISTA)
	{
		if(!response) return 1;
		new count = 0;
		new slot_real = -1;
		for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++)
		{
			if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID)
			{
				if(count == listitem) { slot_real = i; break; }
				count++;
			}
		}

		if(slot_real != -1)
		{
			new vid = PlayerVehiculoID[playerid][slot_real];
			new query[256];
			mysql_format(dbHandle, query, sizeof(query), "SELECT spawn_x, spawn_y, spawn_z, spawn_angulo FROM vehiculos_jugadores WHERE id = %d", PlayerVehiculoDB[playerid][slot_real]);
			mysql_tquery(dbHandle, query, "OnGruaRecuperar", "ii", playerid, vid);

			SendClientMessage(playerid, COLOR_AMARILLO, "* Operadora: Una unidad va en camino para remolcar su vehículo. Espere un momento...");
		}
		return 1;
	}
	return 0;
}

// ================= CALLBACK LLAMADA GRUA =================
forward ConectarLlamadaGrua(playerid);
public ConectarLlamadaGrua(playerid)
{
	// Simular voz operadora
	SendClientMessage(playerid, COLOR_AMARILLO, "* Operadora: Bienvenido al servicio de Grúas y Remolques.");
	SendClientMessage(playerid, COLOR_AMARILLO, "* Operadora: ¿Qué vehículo desea que rescatemos?");

	new lista[512] = "Vehículo\tEstado\n";
	new count = 0;

	for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++)
	{
		if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID)
		{
			new modelo = PlayerVehiculoModelo[playerid][i];
			format(lista, sizeof(lista), "%s%s (Slot %d)\t%s\n", lista, ObtenerNombreVehiculo(modelo), i, "Desplegado");
			count++;
		}
	}

	if(count == 0)
	{
		SendClientMessage(playerid, COLOR_ROJO, "* Operadora: Lo siento, no encontramos registros de vehículos a su nombre. (Cuelga)");
		return 1;
	}

	ShowPlayerDialog(playerid, DIALOG_GRUA_LISTA, DIALOG_STYLE_TABLIST_HEADERS, "Servicio de Grúa", lista, "Remolcar", "Cancelar");
	return 1;
}

// ================= SISTEMA DE VENTA DE AUTOS (GROTTI 800) =================

// Helper para obtener precio original de concesionaria
stock ObtenerPrecioGrotti(modelo)
{
	// Buscar en el array de Grotti
	for(new i = 0; i < NUM_GROTTI_EXHIB; i++)
	{
		if(GrottiVehIDs[i] == modelo)
		{
			return GrottiVehPrecio[i];
		}
	}
	// Si no está en exhibición (ej. modelo viejo o no listado), precio base genérico
	return 25000;
}

// Dialog definitions
#define DIALOG_GROTTI_WELCOME 8500
#define DIALOG_GROTTI_LIST    8501
#define DIALOG_GROTTI_CONFIRM 8502

forward OnGrottiCallResponse(playerid, dialogid, response, listitem, inputtext[]);
public OnGrottiCallResponse(playerid, dialogid, response, listitem, inputtext[])
{
	// 1. Bienvenida -> Mostrar Lista
	if(dialogid == DIALOG_GROTTI_WELCOME)
	{
		if(!response) return 1; // Colgar

		new list[512] = "Vehículo\tOferta\n";
		new count = 0;

		for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++) {
			if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID) {
				new modelo = PlayerVehiculoModelo[playerid][i];
				new precioBase = ObtenerPrecioGrotti(modelo);
				new oferta = precioBase / 2; // 50% del valor

				format(list, sizeof(list), "%s%s (Slot %d)\t{33FF33}$%d\n", list, ObtenerNombreVehiculo(modelo), i, oferta);
				count++;
			}
		}

		if(count == 0) return SendClientMessage(playerid, COLOR_ROJO, "No tienes vehículos para vender.");

		ShowPlayerDialog(playerid, DIALOG_GROTTI_LIST, DIALOG_STYLE_TABLIST_HEADERS, "Grotti - Seleccionar Vehículo", list, "Tasar", "Atrás");
		return 1;
	}

	// 2. Selección de lista -> Confirmación
	if(dialogid == DIALOG_GROTTI_LIST)
	{
		if(!response) return 1; // Atrás

		// Mapear listitem a slot real
		new count = 0;
		new slot_real = -1;
		for(new i = 0; i < MAX_PLAYER_VEHICULOS; i++) {
			if(PlayerVehiculoID[playerid][i] != INVALID_VEHICLE_ID) {
				if(count == listitem) { slot_real = i; break; }
				count++;
			}
		}

		if(slot_real != -1)
		{
			new modelo = PlayerVehiculoModelo[playerid][slot_real];
			new oferta = ObtenerPrecioGrotti(modelo) / 2;

			// Guardar slot temporal en variable pvar para confirmación seguras
			SetPVarInt(playerid, "GrottiSellSlot", slot_real);
			SetPVarInt(playerid, "GrottiSellPrice", oferta);

			new msg[256];
			format(msg, sizeof(msg), "{FFFFFF}Grotti Automakers ofrece comprar tu {FFFF00}%s{FFFFFF} por:\n\n{33FF33}$%d\n\n{FFFFFF}IMPORTANTE: Esta acción es irreversible.\nEl vehículo será retirado inmediatamente.",
				ObtenerNombreVehiculo(modelo), oferta);

			ShowPlayerDialog(playerid, DIALOG_GROTTI_CONFIRM, DIALOG_STYLE_MSGBOX, "Confirmar Venta", msg, "VENDER", "Cancelar");
		}
		return 1;
	}

	// 3. Confirmación -> Venta
	if(dialogid == DIALOG_GROTTI_CONFIRM)
	{
		if(!response) return DeletePVar(playerid, "GrottiSellSlot"); // Cancelar

		new slot = GetPVarInt(playerid, "GrottiSellSlot");
		new precio = GetPVarInt(playerid, "GrottiSellPrice");

		// Verificación de seguridad (que siga teniendo el auto)
		if(PlayerVehiculoID[playerid][slot] == INVALID_VEHICLE_ID) return SendClientMessage(playerid, COLOR_ROJO, "Error: El vehículo ya no está disponible.");

		// 1. Dar dinero
		GivePlayerMoney(playerid, precio);

		// 2. Destruir vehículo ingame
		DestroyVehicle(PlayerVehiculoID[playerid][slot]);
		PlayerVehiculoID[playerid][slot] = INVALID_VEHICLE_ID;

		// 3. Borrar de Base de Datos
		new query[128];
		mysql_format(dbHandle, query, sizeof(query), "DELETE FROM vehiculos_jugadores WHERE id = %d", PlayerVehiculoDB[playerid][slot]);
		mysql_tquery(dbHandle, query);

		// 4. Limpiar datos memoria
		PlayerVehiculoDB[playerid][slot] = 0;
		PlayerVehiculoModelo[playerid][slot] = 0;

		SendClientMessage(playerid, COLOR_VERDE, "¡Trato hecho! El dinero ha sido transferido a tu cuenta.");
		SendClientMessage(playerid, COLOR_AMARILLO, "* Un empleado de Grotti ha retirado el vehículo.");

		DeletePVar(playerid, "GrottiSellSlot");
		DeletePVar(playerid, "GrottiSellPrice");
		return 1;
	}
	return 0;
}

// ================= CALLBACK LLAMADA VENTA =================
forward ConectarLlamadaVenta(playerid);
public ConectarLlamadaVenta(playerid)
{
	if(!IsPlayerConnected(playerid)) return 1;
	ShowPlayerDialog(playerid, DIALOG_GROTTI_WELCOME, DIALOG_STYLE_MSGBOX, "Grotti Automakers (800)",
		"{FFFFFF}Gracias por llamar a Grotti Automakers.\n\n"\
		"Ofrecemos servicios de recompra de vehículos a domicilio.\n"\
		"¿Desea vender algún vehículo de su propiedad?",
		"Continuar", "Colgar");
	return 1;
}

CMD:radio(playerid, params[])
{
	// Si no es policía, comando desconocido
	if(PlayerDatos[playerid][trabajo] != 1) return 0;

	if(isnull(params)) return SendClientMessage(playerid, COLOR_VERDE, "Uso: /radio [mensaje] o /r [mensaje]");

	// Obtener rango del policía
	new rango[32];
	switch(PlayerDatos[playerid][rango_policia])
	{
		case 8: format(rango, sizeof(rango), "Comisario");
		case 7: format(rango, sizeof(rango), "Inspector");
		case 6: format(rango, sizeof(rango), "Capitán");
		case 5: format(rango, sizeof(rango), "Teniente");
		case 4: format(rango, sizeof(rango), "Sargento");
		case 3: format(rango, sizeof(rango), "Cabo");
		case 2: format(rango, sizeof(rango), "Oficial");
		case 1: format(rango, sizeof(rango), "Cadete");
		default: format(rango, sizeof(rango), "Agente");
	}

	new division[16];
	// División: SWAT (si tiene flag o rango viejo 9) o DP (Departamento Polici´a)
	if(PlayerDatos[playerid][es_swat] || PlayerDatos[playerid][rango_policia] == 9)
	{
		format(division, sizeof(division), "[SWAT]");
	}
	else
	{
		format(division, sizeof(division), "[DP]");
	}

	new nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	new mensaje[128];

	// Formato: (Radio) [DP] Cabo Juan: Hola
	format(mensaje, sizeof(mensaje), "(Radio) {3399FF}%s %s %s: {FFFFFF}%s", division, rango, nombre, params);

	// Enviar a todos los policías
	BroadcastRadioPolicial(mensaje);
	return 1;
}

stock BroadcastRadioPolicial(const message[])
{
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
		if(IsPlayerConnected(i) && PlayerDatos[i][trabajo] == 1) // Es policia
		{
			SendClientMessage(i, 0x8D8DFF00, message); // Color azulito radio
		}
	}
}

CMD:megafono(playerid, params[])
{
	if(PlayerDatos[playerid][trabajo] != 1) return 0; // Solo policías
	if(isnull(params)) return SendClientMessage(playerid, COLOR_VERDE, "Uso: /megafono [mensaje] o /m [mensaje]");

	// Determinar Rangos y división para megáfono
	new rango[32];
	switch(PlayerDatos[playerid][rango_policia])
	{
		case 8: format(rango, sizeof(rango), "Comisario");
		case 7: format(rango, sizeof(rango), "Inspector");
		case 6: format(rango, sizeof(rango), "Capitán");
		case 5: format(rango, sizeof(rango), "Teniente");
		case 4: format(rango, sizeof(rango), "Sargento");
		case 3: format(rango, sizeof(rango), "Cabo");
		case 2: format(rango, sizeof(rango), "Oficial");
		case 1: format(rango, sizeof(rango), "Cadete");
		default: format(rango, sizeof(rango), "Agente");
	}

	new division[16];
	if(PlayerDatos[playerid][es_swat] || PlayerDatos[playerid][rango_policia] == 9)
	{
		format(division, sizeof(division), "SWAT ");
	}
	else
	{
		format(division, sizeof(division), "");
	}

	new nombre[MAX_PLAYER_NAME];
	GetPlayerName(playerid, nombre, sizeof(nombre));
	new mensaje[128];

	// Formato: (Megáfono) SWAT Cabo Juan: Mensaje
	format(mensaje, sizeof(mensaje), "(Megáfono) %s%s %s: {FFFFFF}%s", division, rango, nombre, params);

	ProxDetector(50.0, playerid, mensaje, COLOR_MEGAFONO, COLOR_MEGAFONO, COLOR_MEGAFONO, COLOR_MEGAFONO, COLOR_MEGAFONO);
	return 1;
}

CMD:barrera(playerid, params[])
{
	// Solo policías (1)
	if(PlayerDatos[playerid][trabajo] != 1) return SendClientMessage(playerid, COLOR_ROJO, "No eres policía.");

	// Verificar distancia
	if(!IsPlayerInRangeOfPoint(playerid, 10.0, 1544.6943, -1630.7305, 13.2796)) return SendClientMessage(playerid, COLOR_ROJO, "Estás muy lejos de la barrera.");

	// Anti-spam (2 segundos)
	if(GetTickCount() - lspdBarrierTick < 2000) return SendClientMessage(playerid, COLOR_GRIS, "Espera un momento antes de volver a usar la barrera.");
	lspdBarrierTick = GetTickCount();

	if(!lspdBarrierOpen)
	{
		// Abrir (Movimiento suave: speed 0.00009, offset Z+0.0001, Rot: 0, 0, 90)
		// Esto fuerza la interpolación de rotación lenta
		MoveDynamicObject(lspdBarrier, 1544.6943359375, -1630.73046875, 13.27956199646 + 0.0001, 0.00009, 0.000000, 0.000000, 90.000000);
		lspdBarrierOpen = true;

		// Auto-cerrar en 7 segundos
		SetTimer("CerrarBarreraLSPD", 7000, false);
	}
	else
	{
		// Cerrar manual
		MoveDynamicObject(lspdBarrier, 1544.6943359375, -1630.73046875, 13.27956199646 - 0.0001, 0.0001, 0.000000, 90.000000, 90.000000);
		lspdBarrierOpen = false;
	}
	return 1;
}

forward CerrarBarreraLSPD();
public CerrarBarreraLSPD()
{
	if(lspdBarrierOpen)
	{
		MoveDynamicObject(lspdBarrier, 1544.6943359375, -1630.73046875, 13.27956199646 - 0.0001, 0.0001, 0.000000, 90.000000, 90.000000);
		lspdBarrierOpen = false;
	}
	return 1;
}

forward ProxDetector(Float:radi, playerid, string[], col1, col2, col3, col4, col5);
public ProxDetector(Float:radi, playerid, string[], col1, col2, col3, col4, col5)
{
	if(IsPlayerConnected(playerid))
	{
		new Float:posx, Float:posy, Float:posz;
		new Float:oldposx, Float:oldposy, Float:oldposz;
		new Float:tempposx, Float:tempposy, Float:tempposz;
		GetPlayerPos(playerid, oldposx, oldposy, oldposz);
		for(new i = 0; i < MAX_PLAYERS; i++)
		{
			if(IsPlayerConnected(i) && (GetPlayerVirtualWorld(playerid) == GetPlayerVirtualWorld(i)))
			{
				GetPlayerPos(i, posx, posy, posz);
				tempposx = (oldposx -posx);
				tempposy = (oldposy -posy);
				tempposz = (oldposz -posz);
				if(((tempposx < radi/16) && (tempposx > -radi/16)) && ((tempposy < radi/16) && (tempposy > -radi/16)) && ((tempposz < radi/16) && (tempposz > -radi/16)))
				{
					SendClientMessage(i, col1, string);
				}
				else if(((tempposx < radi/8) && (tempposx > -radi/8)) && ((tempposy < radi/8) && (tempposy > -radi/8)) && ((tempposz < radi/8) && (tempposz > -radi/8)))
				{
					SendClientMessage(i, col2, string);
				}
				else if(((tempposx < radi/4) && (tempposx > -radi/4)) && ((tempposy < radi/4) && (tempposy > -radi/4)) && ((tempposz < radi/4) && (tempposz > -radi/4)))
				{
					SendClientMessage(i, col3, string);
				}
				else if(((tempposx < radi/2) && (tempposx > -radi/2)) && ((tempposy < radi/2) && (tempposy > -radi/2)) && ((tempposz < radi/2) && (tempposz > -radi/2)))
				{
					SendClientMessage(i, col4, string);
				}
				else if(((tempposx < radi) && (tempposx > -radi)) && ((tempposy < radi) && (tempposy > -radi)) && ((tempposz < radi) && (tempposz > -radi)))
				{
					SendClientMessage(i, col5, string);
				}
			}
		}
	}
	return 1;
}

// ================= SISTEMA DE PRENDAS =================

stock CargarPrendasJugador(playerid)
{
	if(!IsPlayerConnected(playerid) || !PlayerDatos[playerid][logeado]) return 0;

	// Resetear locales
	PlayerPrendasCargadas[playerid] = 0;
	for(new i = 0; i < MAX_PRENDAS_PLAYER; i++) PlayerPrendas[playerid][i][p_equipada] = false;

	new query[128];
	mysql_format(dbHandle, query, sizeof(query), "SELECT * FROM prendas WHERE user_id = %d LIMIT %d", PlayerDatos[playerid][id], MAX_PRENDAS_PLAYER);
	mysql_tquery(dbHandle, query, "OnCargarPrendas", "i", playerid);
	return 1;
}

public OnCargarPrendas(playerid)
{
	new rows;
	cache_get_row_count(rows);
	if(rows == 0) return 1;

	for(new i = 0; i < rows; i++)
	{
		PlayerPrendas[playerid][i][prenda_db_id] = 0;
		cache_get_value_name_int(i, "id", PlayerPrendas[playerid][i][prenda_db_id]);
		cache_get_value_name_int(i, "modelo", PlayerPrendas[playerid][i][prenda_model]);
		cache_get_value_name_int(i, "bone", PlayerPrendas[playerid][i][prenda_bone]);
		cache_get_value_name_float(i, "pos_x", PlayerPrendas[playerid][i][p_pos_x]);
		cache_get_value_name_float(i, "pos_y", PlayerPrendas[playerid][i][p_pos_y]);
		cache_get_value_name_float(i, "pos_z", PlayerPrendas[playerid][i][p_pos_z]);
		cache_get_value_name_float(i, "rot_x", PlayerPrendas[playerid][i][p_rot_x]);
		cache_get_value_name_float(i, "rot_y", PlayerPrendas[playerid][i][p_rot_y]);
		cache_get_value_name_float(i, "rot_z", PlayerPrendas[playerid][i][p_rot_z]);
		cache_get_value_name_float(i, "scale_x", PlayerPrendas[playerid][i][p_scale_x]);
		cache_get_value_name_float(i, "scale_y", PlayerPrendas[playerid][i][p_scale_y]);
		cache_get_value_name_float(i, "scale_z", PlayerPrendas[playerid][i][p_scale_z]);

		new equip;
		cache_get_value_name_int(i, "equipado", equip);
		PlayerPrendas[playerid][i][p_equipada] = (equip == 1);

		if(PlayerPrendas[playerid][i][p_equipada])
		{
			// Aplicar al jugador si está marcada como equipada
			AplicarPrendaAtada(playerid, i);
		}
		PlayerPrendasCargadas[playerid]++;
	}
	printf("[PRENDAS] Cargadas %d prendas para %d", PlayerPrendasCargadas[playerid], playerid);
	return 1;
}

stock AplicarPrendaAtada(playerid, index)
{
	// Usar slots de 0 a 9 para prendas (MAX_ACCESORIOS_PUESTOS)
	// Buscamos un slot libre
	new slot = -1;
	for(new s = 0; s < MAX_ACCESORIOS_PUESTOS; s++)
	{
		if(!IsPlayerAttachedObjectSlotUsed(playerid, s)) {
			slot = s;
			break;
		}
	}
	if(slot == -1) return 0;

	SetPlayerAttachedObject(playerid, slot,
		PlayerPrendas[playerid][index][prenda_model],
		PlayerPrendas[playerid][index][prenda_bone],
		PlayerPrendas[playerid][index][p_pos_x], PlayerPrendas[playerid][index][p_pos_y], PlayerPrendas[playerid][index][p_pos_z],
		PlayerPrendas[playerid][index][p_rot_x], PlayerPrendas[playerid][index][p_rot_y], PlayerPrendas[playerid][index][p_rot_z],
		PlayerPrendas[playerid][index][p_scale_x], PlayerPrendas[playerid][index][p_scale_y], PlayerPrendas[playerid][index][p_scale_z]
	);
	return 1;
}

stock DesaplicarPrendaAtada(playerid)
{
	// Buscamos cuál slot de attached object corresponde a esta prenda
	// Como no guardamos el slot directamente, comparamos el modelo y posición (o simplemente removemos todos y re-aplicamos los equipados)
	// Pero lo más limpio es buscar por modelo si no hay repetidos, o buscar exactamente qué slot tiene ese modelo.
	for(new s = 0; s < MAX_ACCESORIOS_PUESTOS; s++)
	{
		if(IsPlayerAttachedObjectSlotUsed(playerid, s))
		{
			// SA-MP no deja leer el modelo de un slot fácilmente sin variables extra.
			// Para simplificar: Removemos todos los slots de accesorios (0-9) y re-aplicamos solo los equipados.
		}
	}
	// Simplificación: al desequipar, simplemente removemos el slot que coincida con el modelo (si existe).
	for(new s = 0; s < MAX_ACCESORIOS_PUESTOS; s++)
	{
		RemovePlayerAttachedObject(playerid, s);
	}
	// Y re-aplicamos los que siguen EQUIPADOS (excepto el que estamos quitando)
	for(new i = 0; i < PlayerPrendasCargadas[playerid]; i++)
	{
		if(PlayerPrendas[playerid][i][p_equipada])
		{
			AplicarPrendaAtada(playerid, i);
		}
	}
	return 1;
}

