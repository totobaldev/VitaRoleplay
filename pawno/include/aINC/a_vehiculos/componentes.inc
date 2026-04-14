/*******************************************************************************

			a_vehiculos : componentes : > include
		--------------------------

	Descripción
		funciones referentes a los componentes de los vehículos
	Agradecimientos
	    > SA-MP Team <			contribuir a SA-MP
		> Kalcor <          	creación de SA-MP
		> ITB CompuPhase <      creación de PAWN
	Créditos
	    DesingMyCry/Alparkom - Código; inicio del script y finalización del mismo

*******************************************************************************/

#if defined _a_veh_comp_included
	#endinput
#endif
#define _a_veh_comp_included

//||		Definidos importantes
#define MIN_COMPONENT_ID 1000 // ID mínimo de los componentes de los vehículos
#define MAX_COMPONENT_ID 1193 // ID máximo de los componentes para vehículos
#define CAR_COMPONENTS ((MAX_COMPONENT_ID-MIN_COMPONENT_ID)+1) // Cantidad total de componentes para vehículos
#define CAR_COMPONENT_TYPES 14 // Cantidad de tipos de componentes
#define MAX_CAR_COMPONENTS_PER_TYPE 18 // Máximo de componentes que se podrán almacenar por tipo (siempre será igual)

//||		Información acerca de los componentes disponibles (todos, sin importar la compatibilidad de los vehículos)
enum _@en@veh_@components
{
	_@veh_@componentid, // ID del componente
	_@veh_@name[32 char], // Nombre del componente
	_@veh_@type, // Tipo o slot del componente
	_@veh_@compatibles[(NATIVE_VEHICLE_MODELS/32)+1], // IDs de los vehículos que son compatibles con el componente
}
new stock _@veh_components[CAR_COMPONENTS][_@en@veh_@components] =
{
	{1000,		!"Pro Spoiler",					CARMODTYPE_SPOILER,						{0x200030, 0x0, 0x12000000, 0x100000, 0x80000, 0x20000000, 0x0}},
	{1001,		!"Win Spoiler",					CARMODTYPE_SPOILER,						{0x4108422, 0x90, 0x1, 0x80400001, 0x641002, 0x2100000, 0x800}},
	{1002,		!"Drag Spoiler",				CARMODTYPE_SPOILER,						{0x40010, 0x0, 0x2000001, 0x300001, 0x840000, 0x0, 0x0}},
	{1003,		!"Alpha Spoiler",				CARMODTYPE_SPOILER,						{0x4108402, 0x90, 0x8000001, 0x600001, 0xE80002, 0x2000000, 0x0}},
	{1004,		!"Champ Scoop",					CARMODTYPE_HOOD,						{0x4100002, 0x0, 0x12004000, 0x100000, 0x441000, 0x20000000, 0x100}},
	{1005,		!"Fury Scoop",					CARMODTYPE_HOOD,						{0x4100002, 0x0, 0x12004000, 0x400000, 0xC00000, 0x20000000, 0x100}},
	{1006,		!"Roof Scoop",					CARMODTYPE_ROOF,						{0x4040002, 0x10, 0x12002001, 0x400001, 0xC41002, 0x22100000, 0x900}},
	{1007,		!"Right Sideskirt",				CARMODTYPE_SIDESKIRT,					{0x408412, 0x90, 0x8002001, 0x80700001, 0x241002, 0x22100000, 0x900}},
	{1008,		!"Nitro 5 times",				CARMODTYPE_NITRO,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1009,		!"Nitro 2 times",				CARMODTYPE_NITRO,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1010,		!"Nitro 10 times",				CARMODTYPE_NITRO,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1011,		!"Race Scoop",					CARMODTYPE_HOOD,						{0x0, 0x0, 0x1, 0x1, 0x200002, 0x0, 0x0}},
	{1012,		!"Worx Scoop",					CARMODTYPE_HOOD,						{0x0, 0x0, 0x4000, 0x0, 0x200002, 0x0, 0x0}},
	{1013,		!"Round Fog",					CARMODTYPE_LAMPS,						{0x400413, 0x90, 0x2004000, 0x400010, 0x0, 0x22000000, 0x100}},
	{1014,		!"Champ Spoiler",				CARMODTYPE_SPOILER,						{0x200020, 0x0, 0x8000000, 0x80000000, 0x4000, 0x0, 0x0}},
	{1015,		!"Race Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x80100000, 0x4000, 0x0, 0x0}},
	{1016,		!"Worx Spoiler",				CARMODTYPE_SPOILER,						{0x240010, 0x0, 0x12000000, 0x300000, 0x880000, 0x20000000, 0x0}},
	{1017,		!"Left Sideskirt",				CARMODTYPE_SIDESKIRT,					{0x408412, 0x90, 0x8002001, 0x80700001, 0x241002, 0x22100000, 0x900}},
	{1018,		!"Upswept Exhaust",				CARMODTYPE_EXHAUST,						{0x208021, 0x0, 0xA002000, 0x80700000, 0xEC5002, 0x22100000, 0x900}},
	{1019,		!"Twin Exhaust",				CARMODTYPE_EXHAUST,						{0x4708433, 0x10, 0xA002001, 0x300011, 0xEC5002, 0x2000000, 0x800}},
	{1020,		!"Large Exhaust",				CARMODTYPE_EXHAUST,						{0x640433, 0x10, 0xA006001, 0x80700011, 0xE85002, 0x22100000, 0x900}},
	{1021,		!"Medium Exhaust",				CARMODTYPE_EXHAUST,						{0x4740431, 0x10, 0x8006000, 0x80100010, 0x884000, 0x0, 0x0}},
	{1022,		!"Small Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x10, 0x4000, 0x0, 0x0, 0x0, 0x100}},
	{1023,		!"Fury Spoiler",				CARMODTYPE_SPOILER,						{0x208420, 0x80, 0x8000001, 0x600001, 0xE41002, 0x2100000, 0x800}},
	{1024,		!"Square Fog",					CARMODTYPE_LAMPS,						{0x401, 0x0, 0x2004000, 0x10, 0x41000, 0x20000000, 0x800}},
	{1025,		!"Offroad",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1026,		!"Right Alien Sideskirt",		CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1027,		!"Left Alien Sideskirt",		CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1028,		!"Alien Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1029,		!"X-Flow Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1030,		!"Left X-Flow",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1031,		!"Right X-Flow",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1032,		!"Alien Roof Vent",				CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1033,		!"X-Flow Roof Vent",			CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1034,		!"Alien Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1035,		!"X-Flow Roof Vent",			CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1036,		!"Right Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1037,		!"X-Flow Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1038,		!"Alien Roof Vent",				CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1039,		!"Left X-Flow",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1040,		!"Left Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1041,		!"Right X-Flow",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1042,		!"Right Chrome",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1043,		!"Slamin Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1044,		!"Chrome Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1045,		!"X-Flow",						CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1046,		!"Alien Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1047,		!"Right Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1048,		!"Right X-Flow",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1049,		!"Alien Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1050,		!"X-Flow Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1051,		!"Left Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1052,		!"Left X-Flow",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1053,		!"X-Flow Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1054,		!"Alien Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1055,		!"Alien Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1056,		!"Right Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1057,		!"Right X-Flow",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1058,		!"Alien Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1059,		!"X-Flow Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1060,		!"X-Flow Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1061,		!"X-Flow Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1062,		!"Left Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1063,		!"Left X-Flow",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1064,		!"Alien Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1065,		!"Alien Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1066,		!"X-Flow Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1067,		!"Alien Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1068,		!"X-Flow Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1069,		!"Right Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1070,		!"Right X-Flow",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1071,		!"Left Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1072,		!"Left X-Flow",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1073,		!"Shadow",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1074,		!"Mega",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1075,		!"Rishine",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1076,		!"Wires",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1077,		!"Classic",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1078,		!"Twist",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1079,		!"Cutter",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1080,		!"Switch",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1081,		!"Grove",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1082,		!"Import",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1083,		!"Dollar",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1084,		!"Trance",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1085,		!"Atomic",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1086,		!"Stereo",						CARMODTYPE_STEREO,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}},
	{1087,		!"Hydraulics",					CARMODTYPE_HYDRAULICS,					{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1088,		!"Alien Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1089,		!"X-Flow Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1090,		!"Right Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1091,		!"X-Flow Roof",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1092,		!"Alien Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1093,		!"Left X-Flow",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1094,		!"Left Alien",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1095,		!"Right X-Flow",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1096,		!"Ahab",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1097,		!"Virtual",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1098,		!"Access",						CARMODTYPE_WHEELS,						{0xBDFDFFFF, 0xF8C3FFF, 0xDE6DEC4D, 0xF07C1FDD, 0xFDEFF1FF, 0xBBDDF9E7, 0xFFFF4}},
	{1099,		!"Left Chrome",					CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1100,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1101,		!"Left Chrome Flames",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1102,		!"Left Chrome Strip",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1103,		!"Convertible",					CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1104,		!"Chrome",						CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1105,		!"Slamin",						CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1106,		!"Right Chrome Arches",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1107,		!"Left Chrome Strip",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1108,		!"Right Chrome Strip",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1109,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1110,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1111,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}},
	{1112,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x0, 0x0, 0x0}},
	{1113,		!"Chrome Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1114,		!"Slamin Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1115,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1116,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1117,		!"Chrome",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1118,		!"Right Chrome Trim",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1119,		!"Right Wheelcovers",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1120,		!"Left Chroe Trim",				CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1121,		!"Left Wheelcovers",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x80, 0x0, 0x0}},
	{1122,		!"Rigt Chrome Flames",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1123,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1124,		!"Left Chrome Arches",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1125,		!"",							-1,										{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1126,		!"Chrome Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1127,		!"Slamin Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1128,		!"Vinyl Hardtop",				CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1129,		!"Chrome Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1130,		!"Hardtop Roof",				CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1131,		!"Softtop Roof",				CARMODTYPE_ROOF,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1132,		!"Slamin Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1133,		!"Right Chrome Strip",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1134,		!"Right Chrome Strip",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}},
	{1135,		!"Slamin Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}},
	{1136,		!"Chrome Exhaust",				CARMODTYPE_EXHAUST,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}},
	{1137,		!"Left Chrome Strip",			CARMODTYPE_SIDESKIRT,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}},
	{1138,		!"Alien Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1139,		!"X-Flow Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1140,		!"X-Flow",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1141,		!"Alien",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1142,		!"Left Oval",					CARMODTYPE_VENT_LEFT,					{0x2, 0x80, 0x8000001, 0x600001, 0x6C1000, 0x2000000, 0x800}},
	{1143,		!"Right Oval",					CARMODTYPE_VENT_RIGHT,					{0x2, 0x80, 0x8000001, 0x600001, 0x6C1000, 0x2000000, 0x800}},
	{1144,		!"Left Square",					CARMODTYPE_VENT_LEFT,					{0x2, 0x80, 0x8000000, 0x600000, 0x645000, 0x22000000, 0x800}},
	{1145,		!"Right Square",				CARMODTYPE_VENT_RIGHT,					{0x0, 0x80, 0x8000000, 0x600000, 0x645000, 0x22000000, 0x800}},
	{1146,		!"X-Flow Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1147,		!"Alien Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1148,		!"X-Flow",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1149,		!"Alien",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1150,		!"Alien",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1151,		!"X-Flow",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1152,		!"X-Flow",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1153,		!"Alien",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x20, 0x0}},
	{1154,		!"Alien",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1155,		!"Alien",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1156,		!"X-Flow",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1157,		!"X-Flow",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x2, 0x0}},
	{1158,		!"X-Flow Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1159,		!"Alien",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1160,		!"Alien",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1161,		!"X-Flow",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1162,		!"Alien Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1163,		!"X-Flow Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1164,		!"Alien Spoiler",				CARMODTYPE_SPOILER,						{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1165,		!"X-Flow",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1166,		!"Alien",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1167,		!"X-Flow",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1168,		!"Alien",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x40000000, 0x0, 0x0}},
	{1169,		!"Alien",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1170,		!"X-Flow",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x1, 0x1, 0x0}},
	{1171,		!"Alien",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1172,		!"X-Flow",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x4, 0x0}},
	{1173,		!"X-Flow",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x80000000, 0x0, 0x0}},
	{1174,		!"Chrome",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1175,		!"Slamin",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1176,		!"Chrome",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1177,		!"Slamin",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x8000, 0x0}},
	{1178,		!"Slamin",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1179,		!"Chrome",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1180,		!"Chrome",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1181,		!"Slamin",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1182,		!"Chrome",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1183,		!"Slamin",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1184,		!"Chrome",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x100, 0x0, 0x0}},
	{1185,		!"Slamin",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x40, 0x0, 0x0}},
	{1186,		!"Slamin",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1187,		!"Chrome",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1188,		!"Slamin",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1189,		!"Chrome",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x80, 0x0}},
	{1190,		!"Slamin",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}},
	{1191,		!"Chrome",						CARMODTYPE_FRONT_BUMPER,				{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}},
	{1192,		!"Chrome",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}},
	{1193,		!"Slamin",						CARMODTYPE_REAR_BUMPER,					{0x0, 0x0, 0x0, 0x0, 0x0, 0x10000, 0x0}}
};

//||		Información acerca de los modelos referente a los componentes activos en SA-MP
enum _@en@veh_@componentmodels
{
	_@veh_@compatibles[CAR_COMPONENT_TYPES*(MAX_CAR_COMPONENTS_PER_TYPE+1)], // Componentes de los vehículos de acuerdo a su tipo (tipo de componente)
}
new stock _@veh_componentmodels[NATIVE_VEHICLE_MODELS][_@en@veh_@componentmodels];

//||		Pinturas de los vehículos
enum _@en@veh_@pintura
{
	_@veh_@pinturaInfo, // Color 1 | Color 2 | Paintjob ID (actual)
}
new stock _@veh_pinturaInfo[MAX_VEHICLES][_@en@veh_@pintura];

//||		Paintjobs compatibles con los modelos de vehículos nativos de SA-MP
#define MAX_VEHICLE_MODEL_PAINTJOBID 3 // ID máximo de los paintjobs que se pueden establecer en los modelos (no puede superar los 32 bits)
new stock _@veh_paintjobs[NATIVE_VEHICLE_MODELS] =
{
	0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0,
	0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0,
	0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b1,
	0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0,
	0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b111, 0b111, 0b111, 0b0, 0b0,
	0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b111, 0b111, 0b111, 0b111, 0b111, 0b0, 0b0,
	0b111, 0b0, 0b111, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b11, 0b111, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0,
	0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0, 0b0
};

/*

	Función
		isValidCarComponent
	Descripción
		saber si un componente es válido o no (existe o no)
	Parámetros
		- componentid
			ID del componente que se comprobará
	Retorno
		- falso si el componente no existe
		- verdadero si es un componente válido
	Nota
		si el componente no tiene nombre, retornará falso

*/
stock isValidCarComponent(componentid)
{
	// El ID del componente no está entre el los números máximos disponibles
	if(!(MIN_COMPONENT_ID <= componentid <= MAX_COMPONENT_ID)) return false;

	// Obtener la celda que ocupa el componente en la variable
	#define celda (componentid-MIN_COMPONENT_ID)

	// El componente no tiene un nombre válido, por lo que no es válido
	if(!_@veh_components[celda][_@veh_@name][0]) return false;

	// Todo correcto, el componente es válido (existe)
	return true;

	//
	#undef celda
}

/*

	Función
		isValidCarComponentType
	Descripción
		un tipo de componente es válido o no
	Parámetros
		- type
			ID (o slot) del tipo de componente que se quiere saber si existe o no
	Retorno
		- falso si el tipo no existe
		- verdadero si es un tipo existente

*/
stock isValidCarComponentType(type)
{
	// El tipo debe estar entre 0 y CAR_COMPONENT_TYPES-1
	return (-1 < type < CAR_COMPONENT_TYPES);
}

/*

	Función
		getCarComponentName
	Descripción
		obtener el nombre de un componente
	Parámetros
		- componentid
			ID del componente del cual se obtendrá su nombre
		- name[]
			contenedora donde se guardará el nombre del componente
		- size
			tamaño máximo que tiene la variable enviada en el parámetro "name[]"
	Retorno
		- verdadero si se guardó correctamente
		- falso si ocurrió algun error (como que el componente no existe)
	Nota
		si el componente no tiene nombre, retornará falso

*/
stock getCarComponentName(componentid, name[], size = sizeof name)
{
	// El componente no es válido
	if(!isValidCarComponent(componentid)) return false;

	// Obtener la celda que ocupa el componente en la variable
	#define celda (componentid-MIN_COMPONENT_ID)

	// Obtiene el nombre del componente
	strunpack(name, _@veh_components[celda][_@veh_@name], size);

	// Se guardó correctamente
	return true;

	//
	#undef celda
}

/*

	Función
		isCarComponentModelCompatible
	Descripción
		verificar si un componente es compatible con un modelo de vehículo
	Parámetros
		- modelid
			modelo al cual se le atribuirá el componente
		- componentid
			ID del componente que se desea comprobar
	Retorno
		- falso si ocurrió algun problema (modelo o componente ingresado inválido) o son incompatibles
		- verdadero si son compatibles
	Nota
		funciona con modelos creados con "createVehicleModel" obteniendo el modelo base del cual se creó

*/
stock isCarComponentModelCompatible(modelid, componentid)
{
	// El componente es inválido
	if(!isValidCarComponent(componentid)) return false;

	// Obtenemos el modelo real del vehículo
	new vehBase = getVehicleModelBase(modelid);

	// El modelo ingresado es inválido
	if(vehBase == INVALID_VEHICLE_MODEL) return false;

	// Obtener la celda que ocupa el componente en la variable
	#define celdaComponente (componentid-MIN_COMPONENT_ID)

	// Celda que ocupa el modelo
	new celdaModelo = vehBase-MIN_NATIVE_VEHICLE_MODEL;

	// Número de bit que está ocupando el modelo en la variable
	new bit = celdaModelo%32;

	return
		((_@veh_components[celdaComponente][_@veh_@compatibles][celdaModelo/32] >> bit) & 0x01);

	//
	#undef celdaComponente
}

/*

	Función
		getCarComponentType
	Descripción
		obtiene el tipo de componente
	Parámetros
		- componentid
			ID del componente al cual se le va a sustraer el tipo
	Retorno
		- -1 si es un componente inválido
		- ID del tipo de componente

*/
stock getCarComponentType(componentid)
{
	// El componente es inválido
	if(!isValidCarComponent(componentid)) return -1;

	// Obtener la celda que ocupa el componente en la variable
	#define celdaComponente (componentid-MIN_COMPONENT_ID)

	// Devuelve el tipo de componente que es
	return _@veh_components[celdaComponente][_@veh_@type];

	//
	#undef celdaComponente
}

/*

	Función
		getCarComponentModelCompatibles
	Descripción
		obtener todos los modelos de vehículos compatibles con un componente
	Parámetros
		- componentid
			ID del componente que se verificará en los modelos de vehículos
	Retorno
		- 0 si el componente es inválido
		- cantidad de modelos encontrados compatibles con el componente
	Nota
		solo busca entre modelos nativos de SA-MP

*/
stock getCarComponentModelCompatibles(componentid, modelids[], size = sizeof modelids)
{
	// El componente es inválido
	if(!isValidCarComponent(componentid)) return 0;

	// Conteo de los modelos compatibles con ese componente
	new compatibles;

	// Recorrido por todos los modelos de vehículos nativos
	for(new modelid = MIN_NATIVE_VEHICLE_MODEL; modelid <= MAX_NATIVE_VEHICLE_MODEL; modelid++)
	{
		// El modelo actual del recorrido del bucle, no es compatible con el componente
		if(!isCarComponentCompatible(modelid, componentid)) continue;

		// El tamaño de la variable no permite seguir guardando mas modelos
		if(compatibles >= size) break;

		// Guarda el modelo en la variable enviada por los parámetros de la función
		modelids[compatibles++] = modelid;
	}

	// Devuelve la cantidad de modelos compatibles con dicho componente
	return compatibles;
}

/*

	Función
		getCarComponentModelType
	Descripción
		obtener los componentes compatibles con un modelo de vehículo de acuerdo al tipo (de componente)
	Parámetros
		- modelid
			modelo de vehículo del cual se obtendrán sus componentes compatibles
		- type
			tipo (o slot) de componentes que se buscarán
		- componentids[]
			variable contenedora donde se almacenarán los componentes encontrados de dicho "type"
		- size
			tamaño máximo que podrán soportar en cuanto a cantidad de componentes encontrados
	Retorno
		- 0 si el modelo no existe, el tipo es inválido o no se encontradon componentes de ese tipo compatibles con el modelo
		- cantidad de componentes de ese tipo, compatibles con el modelo

*/
stock getCarComponentModelType(modelid, type, componentids[], size = sizeof componentids)
{
	// Obtenemos el modelo real del vehículo
	new vehBase = getVehicleModelBase(modelid);

	// El modelo ingresado es inválido
	if(vehBase == INVALID_VEHICLE_MODEL) return 0;

	// El tipo de componente es inválido
	if(!isValidCarComponentType(type)) return 0;

	//
	new
		celdaModelo = vehBase-MIN_NATIVE_VEHICLE_MODEL, // Celda que ocupa el modelo
		compatibles = _@veh_componentmodels[celdaModelo][_@veh_@compatibles][(type*MAX_CAR_COMPONENTS_PER_TYPE)+MAX_CAR_COMPONENTS_PER_TYPE], // Número de componentes que corresponden al tipo, y al modelo
		guardados; // Cantidad de componentes que se han pasado a la variable

	// Recorrido por todos los componentes del tipo y de este modelo
	for(new i = 0; i < compatibles; i++)
	{
		// Calcula el ID del componente
		#define componentid _@veh_componentmodels[celdaModelo][_@veh_@compatibles][(type*MAX_CAR_COMPONENTS_PER_TYPE)+i+1]

		// El tamaño de la variable no permite seguir guardando mas modelos
		if(guardados >= size) break;

		// Guarda el modelo en la variable enviada por los parámetros de la función
		componentids[guardados++] = componentid;

		//
		#undef componentid
	}

	// Devuelve la cantidad de componentes de este tipo que son válidas para ese modelo
	return compatibles;
}

/*

	Función
		getVehiclePaintjobID
	Descripción
		obtener el ID de paintjob que se le estableció a un vehículo
	Parámetros
		- vehicleid
			ID del vehículo al cual se le consultará su paintjob
	Retorno
		- 3 si el vehículo no tiene un paintjob
		- ID del paintjob que tiene actualmente el vehículo
		- INVALID_VEHICLE_ID si el vehículo no existe

*/
stock getVehiclePaintjobID(vehicleid)
{
	// Vehículo inválido
	if(!IsValidVehicle(vehicleid)) return INVALID_VEHICLE_ID;

	// Devuelve el último paintjob establecido al vehículo
	return _@veh_pinturaInfo[vehicleid-1][_@veh_@pinturaInfo] >> 24 & 0xFF;
}

/*

	Función
		getVehicleColor
	Descripción
		obtener los colores de un vehículo
	Parámetros
		- vehicleid
			ID del vehículo del cual se obtendrán sus colores
		- &color1
			variable donde se guardará el color #1 del vehículo
		- &color2
			variable contenedora del color #2 que tiene actualmente el vehículo
	Retorno
		- falso si el vehículo es inválido
		- verdadero si se obtuvieron correctamente sus colores
	Nota
		si el vehículo tiene colores al azar (al crear el vehículo con CreateVehicle se le establecieron "-1")
		esta función retornará los mismos -1

*/
stock getVehicleColor(vehicleid, &color1, &color2)
{
	// Vehículo inválido
	if(!IsValidVehicle(vehicleid)) return false;

	// Guarda los colores en las variables
	color1 = (_@veh_pinturaInfo[vehicleid-1][_@veh_@pinturaInfo] >> 12 & 0xFFF) == 0xFFF ? -1 : _@veh_pinturaInfo[vehicleid-1][_@veh_@pinturaInfo] >> 12 & 0xFFF;
	color2 = (_@veh_pinturaInfo[vehicleid-1][_@veh_@pinturaInfo] >> 0 & 0xFFF) == 0xFFF ? -1 : _@veh_pinturaInfo[vehicleid-1][_@veh_@pinturaInfo] >> 0 & 0xFFF;

	// 
	return true;
}

/*

	Función
		isValidVehicleColor
	Descripción
		saber si un color (ID) es válido para un vehículo
	Parámetros
		- color
			ID del color
	Retorno
		- falso si el color es inválido
		- verdadero si el color es válido
	Nota
		-1 es válido como un color al azar

*/
stock isValidVehicleColor(color)
{
	// Devuelve si el color es válido o no (de los vehículos)
	return -1 <= color <= 255;
}

/*

	Función
		getVehicleColorRGBA
	Descripción
		obtener el color RGBA de acuerdo al ID del color de vehículo
	Parámetros
		- color
			ID del color
	Retorno
		- 0 si el color es inválido
		- color en formato RGBA que corresponde con el ID enviado en el parámetro "color"

*/
stock getVehicleColorRGBA(color)
{
	// Color inválido
	if(!isValidVehicleColor(color) || color == -1) return 0;

	// Lista de colores de los vehículos en formato RGBA
	static const colores[] =
	{
		// Colores de GTA San Andreas
		0x000000FF, 0xF5F5F5FF, 0x2A77A1FF, 0x840410FF, 0x263739FF, 0x86446EFF, 0xD78E10FF, 0x4C75B7FF, 0xBDBEC6FF, 0x5E7072FF,
		0x46597AFF, 0x656A79FF, 0x5D7E8DFF, 0x58595AFF, 0xD6DAD6FF, 0x9CA1A3FF, 0x335F3FFF, 0x730E1AFF, 0x7B0A2AFF, 0x9F9D94FF,
		0x3B4E78FF, 0x732E3EFF, 0x691E3BFF, 0x96918CFF, 0x515459FF, 0x3F3E45FF, 0xA5A9A7FF, 0x635C5AFF, 0x3D4A68FF, 0x979592FF,
		0x421F21FF, 0x5F272BFF, 0x8494ABFF, 0x767B7CFF, 0x646464FF, 0x5A5752FF, 0x252527FF, 0x2D3A35FF, 0x93A396FF, 0x6D7A88FF,
		0x221918FF, 0x6F675FFF, 0x7C1C2AFF, 0x5F0A15FF, 0x193826FF, 0x5D1B20FF, 0x9D9872FF, 0x7A7560FF, 0x989586FF, 0xADB0B0FF,
		0x848988FF, 0x304F45FF, 0x4D6268FF, 0x162248FF, 0x272F4BFF, 0x7D6256FF, 0x9EA4ABFF, 0x9C8D71FF, 0x6D1822FF, 0x4E6881FF,
		0x9C9C98FF, 0x917347FF, 0x661C26FF, 0x949D9FFF, 0xA4A7A5FF, 0x8E8C46FF, 0x341A1EFF, 0x6A7A8CFF, 0xAAAD8EFF, 0xAB988FFF,
		0x851F2EFF, 0x6F8297FF, 0x585853FF, 0x9AA790FF, 0x601A23FF, 0x20202CFF, 0xA4A096FF, 0xAA9D84FF, 0x78222BFF, 0x0E316DFF,
		0x722A3FFF, 0x7B715EFF, 0x741D28FF, 0x1E2E32FF, 0x4D322FFF, 0x7C1B44FF, 0x2E5B20FF, 0x395A83FF, 0x6D2837FF, 0xA7A28FFF,
		0xAFB1B1FF, 0x364155FF, 0x6D6C6EFF, 0x0F6A89FF, 0x204B6BFF, 0x2B3E57FF, 0x9B9F9DFF, 0x6C8495FF, 0x4D8495FF, 0xAE9B7FFF,
		0x406C8FFF, 0x1F253BFF, 0xAB9276FF, 0x134573FF, 0x96816CFF, 0x64686AFF, 0x105082FF, 0xA19983FF, 0x385694FF, 0x525661FF,
		0x7F6956FF, 0x8C929AFF, 0x596E87FF, 0x473532FF, 0x44624FFF, 0x730A27FF, 0x223457FF, 0x640D1BFF, 0xA3ADC6FF, 0x695853FF,
		0x9B8B80FF, 0x620B1CFF, 0x5B5D5EFF, 0x624428FF, 0x731827FF, 0x1B376DFF, 0xEC6AAEFF, 0x000000FF,
		// Colores por SA-MP
		0x177517FF, 0x210606FF, 0x125478FF, 0x452A0DFF, 0x571E1EFF, 0x010701FF, 0x25225AFF, 0x2C89AAFF, 0x8A4DBDFF, 0x35963AFF,
		0xB7B7B7FF, 0x464C8DFF, 0x84888CFF, 0x817867FF, 0x817A26FF, 0x6A506FFF, 0x583E6FFF, 0x8CB972FF, 0x824F78FF, 0x6D276AFF,
		0x1E1D13FF, 0x1E1306FF, 0x1F2518FF, 0x2C4531FF, 0x1E4C99FF, 0x2E5F43FF, 0x1E9948FF, 0x1E9999FF, 0x999976FF, 0x7C8499FF,
		0x992E1EFF, 0x2C1E08FF, 0x142407FF, 0x993E4DFF, 0x1E4C99FF, 0x198181FF, 0x1A292AFF, 0x16616FFF, 0x1B6687FF, 0x6C3F99FF,
		0x481A0EFF, 0x7A7399FF, 0x746D99FF, 0x53387EFF, 0x222407FF, 0x3E190CFF, 0x46210EFF, 0x991E1EFF, 0x8D4C8DFF, 0x805B80FF,
		0x7B3E7EFF, 0x3C1737FF, 0x733517FF, 0x781818FF, 0x83341AFF, 0x8E2F1CFF, 0x7E3E53FF, 0x7C6D7CFF, 0x020C02FF, 0x072407FF,
		0x163012FF, 0x16301BFF, 0x642B4FFF, 0x368452FF, 0x999590FF, 0x818D96FF, 0x99991EFF, 0x7F994CFF, 0x839292FF, 0x788222FF,
		0x2B3C99FF, 0x3A3A0BFF, 0x8A794EFF, 0x0E1F49FF, 0x15371CFF, 0x15273AFF, 0x375775FF, 0x060820FF, 0x071326FF, 0x20394BFF,
		0x2C5089FF, 0x15426CFF, 0x103250FF, 0x241663FF, 0x692015FF, 0x8C8D94FF, 0x516013FF, 0x090F02FF, 0x8C573AFF, 0x52888EFF,
		0x995C52FF, 0x99581EFF, 0x993A63FF, 0x998F4EFF, 0x99311EFF, 0x0D1842FF, 0x521E1EFF, 0x42420DFF, 0x4C991EFF, 0x082A1DFF,
		0x96821DFF, 0x197F19FF, 0x3B141FFF, 0x745217FF, 0x893F8DFF, 0x7E1A6CFF, 0x0B370BFF, 0x27450DFF, 0x071F24FF, 0x784573FF,
		0x8A653AFF, 0x732617FF, 0x319490FF, 0x56941DFF, 0x59163DFF, 0x1B8A2FFF, 0x38160BFF, 0x041804FF, 0x355D8EFF, 0x2E3F5BFF,
		0x561A28FF, 0x4E0E27FF, 0x706C67FF, 0x3B3E42FF, 0x2E2D33FF, 0x7B7E7DFF, 0x4A4442FF, 0x28344EFF
	};

	// Devuelve el color
	return colores[color];
}

/*

	Función
		isVehicleModelPaintjobSupported
	Descripción
		obtener la compatibilidad de un paintjob con un modelo de vehículo
	Parámetros
		- modelid
			modelo del cual se verificará si el paintjob es compatible o no
		- paintjobid
			ID del paintjob que se verificará junto al "modelid"
	Retorno
		- falso si el paintjob no es compatible o el modelo ingresado es inválido
		- verdadero si el paintjob es soportado por el modelo

*/
stock isVehicleModelPaintjobSupported(modelid, paintjobid)
{
	// Obtenemos el modelo real del vehículo
	new vehBase = getVehicleModelBase(modelid);

	// El modelo ingresado es inválido
	if(vehBase == INVALID_VEHICLE_MODEL) return false;

	// Si ingresa un ID de paintjob que sobrepasa los 32 bits
	if(!(0 <= paintjobid <= MAX_VEHICLE_MODEL_PAINTJOBID)) return false;

	// Devuelve la compatibilidad del paintjob con el modelo de vehículo
	return ((_@veh_paintjobs[vehBase-MIN_NATIVE_VEHICLE_MODEL] >> paintjobid) & 0x1);
}

/*

	Función
		getVehicleModelPaintjobs
	Descripción
		obtener los IDs de todos los paintjobs compatibles con un modelo de vehículo
	Parámetros
		- modelid
			modelo del cual se obtendrán sus paintjobs
		- paintjobs[]
			variable contenedora donde se alojarán las compatibilidades de los paintjobs
		- size
			tamaño máximo que podrá soportar para los paintjobs compatibles
	Retorno
		- falso si el modelo ingresado es inválido
		- número de paintjobs compatibles con el modelo (si no hay paintjobs compatibles, retornará 0 que
			se puede interpretar como falso)

*/
stock getVehicleModelPaintjobs(modelid, paintjobs[], size = sizeof(paintjobs))
{
	// Obtenemos el modelo real del vehículo
	new vehBase = getVehicleModelBase(modelid);

	// El modelo ingresado es inválido
	if(vehBase == INVALID_VEHICLE_MODEL) return false;

	// Cantidad de paintjobs soportados
	new conteo;

	for(new bit = 0; bit <= MAX_VEHICLE_MODEL_PAINTJOBID; bit++)
	{
		// Verifica si el paintjob que representa a este bit, es soportado por el modelo o no
		new soportado = ((_@veh_paintjobs[vehBase-MIN_NATIVE_VEHICLE_MODEL] >> bit) & 0x1);

		// Si el paintjob es soportado, aumenta la cantidad de soportados para este modelo
		if(soportado) conteo++;

		// Si la variable ingresada para guardar las compatibilidades, soporta la celda
		if(bit < size)
			// Guarda la compatibilidad del paintjob sobre el modelo
			paintjobs[bit] = soportado;
	}

	// Devuelve la cantidad de paintjobs soportados por el modelo
	return conteo;
}

/*

	Función
		hook_aVeh@comp@ChangeVehiclePai
	Descripción
		cambiar el paintjob de un vehículo
	Parámetros
		- vehicleid
			ID del vehículo al cual se le cambiará el paintjob
		- paintjobid
			ID del paintjob que se le establecerá
	Retorno
		- falso si el vehículo o paintjob es inválido u ocurrió un problema y no se le cambió
		- verdadero si el paintjob fue establecido correctamente
	Nota
		solo se permite enviar en el parámetro "paintjobid" números que esten dentro de los 8 bits (0-255)

*/
stock hook_aVeh@comp@ChangeVehiclePai(vehicleid, paintjobid)
{
	// Paintjob inválido
	if(!(0 <= paintjobid <= MAX_VEHICLE_MODEL_PAINTJOBID)) return false;

	// Vehículo inválido
	if(!IsValidVehicle(vehicleid)) return false;

	// Le coloca el paintjob
	new retorno = ChangeVehiclePaintjob(vehicleid, paintjobid);

	// El vehículo no estaba creado por lo que no se le estableció el paintjob
	if(!retorno) return false;

	// Obtener los colores del vehículo
	new colores[2];	getVehicleColor(vehicleid, colores[0], colores[1]);

	// Guarda el paintjob que se le estableció
	_@veh_pinturaInfo[vehicleid-1][_@veh_@pinturaInfo] = ((paintjobid & 0xFF) << 24) | ((colores[0] & 0xFFF) << 12) | ((colores[1] & 0xFFF) << 0);

	//
	return retorno;
}

/*

	Función
		hook_aVeh@comp@ChangeVehicleCol
	Descripción
		cambiar los colores de un vehículo
	Parámetros
		- vehicleid
			ID del vehículo al cual se le cambiarán los colores
		- color1
			ID del color #1 que se le establecerá al vehículo
		- color2
			ID del color #2 que se le establecerá al vehículo
	Retorno
		- falso si el vehículo o los colores son inválidos, también cuando ocurre un problema al cambiar los colores
		- verdadero si el cambio fué exitoso
	Nota
		solo se permite enviar en el parámetro "paintjobid" números que esten dentro de los 8 bits (0-255)

*/
stock hook_aVeh@comp@ChangeVehicleCol(vehicleid, color1, color2)
{
	// Vehículo inválido
	if(!IsValidVehicle(vehicleid)) return false;

	// Si uno de los colores no es válido
	if(!isValidVehicleColor(color1) || !isValidVehicleColor(color2)) return false;

	// Le cambia el color al vehículo
	new retorno = ChangeVehicleColor(vehicleid, color1, color2);

	// No se le cambió el color
	if(!retorno) return false;

	// Guarda los colores del vehículo
	_@veh_pinturaInfo[vehicleid-1][_@veh_@pinturaInfo] = ((getVehiclePaintjobID(vehicleid) & 0xFF) << 24) | ((color1 & 0xFFF) << 12) | ((color2 & 0xFFF) << 0);

	//
	return retorno;
}

/*

	Función
		hook_aVeh@comp@CreateVehicle
	Descripción
		crear un vehículo
	Parámetros
		- vehicletype
			modelo del vehículo que se va a crear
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

*/
stock hook_aVeh@comp@CreateVehicle(vehicletype, Float:x, Float:y, Float:z, Float:rotation, color1, color2, respawn_delay, addsiren=0)
{
	// Modelo de vehículo no creado
	if(!isValidVehicleModel(vehicletype)) return INVALID_VEHICLE_ID;

	// Crea el vehículo
	new vehID = CreateVehicle(vehicletype, Float:x, Float:y, Float:z, Float:rotation, color1, color2, respawn_delay, addsiren);

	// No se creó
	if(vehID == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;

	// Guarda los datos del vehículo
	_@veh_pinturaInfo[vehID-1][_@veh_@pinturaInfo] = 0x3000000 | ((color1 & 0xFFF) << 12) | ((color2 & 0xFFF) << 0);

	// Devuelve el ID del vehículo
	return vehID;
}

/*

	Función
		hook_aVeh@comp@AddStaticVeh
	Descripción
		crear un vehículo
	Parámetros
		- modelid
			modelo del vehículo que se va a crear
		- Float:spawn_x
			posición X que tendrá el vehículo al momento de spawnear y respawnear
		- Float:spawn_y
			posición Y que tendrá el vehículo al momento de spawnear y respawnear
		- Float:spawn_z
			posición Z que tendrá el vehículo al momento de spawnear y respawnear
		- Float:z_angle
			ángulo que tendrá el vehículo al momento de spawnear y respawnear
		- color1
			color #1 del vehículo
		- color2
			color #2 del vehículo
	Retorno
		- INVALID_VEHICLE_ID si el vehículo no se creó
		- si el vehículo es creado, entonces devolverá su ID

*/
stock hook_aVeh@comp@AddStaticVeh(modelid, Float:spawn_x, Float:spawn_y, Float:spawn_z, Float:z_angle, color1, color2)
{
	// Modelo de vehículo no creado
	if(!isValidVehicleModel(modelid)) return INVALID_VEHICLE_ID;

	// Crea el vehículo
	new vehID = AddStaticVehicle(modelid, Float:spawn_x, Float:spawn_y, Float:spawn_z, Float:z_angle, color1, color2);

	// No se creó
	if(vehID == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;

	// Guarda los datos del vehículo
	_@veh_pinturaInfo[vehID-1][_@veh_@pinturaInfo] = ((0 & 0xFF) << 24) | ((color1 & 0xFFF) << 12) | ((color2 & 0xFFF) << 0);

	// Devuelve el ID del vehículo
	return vehID;
}

/*

	Función
		hook_aVeh@comp@AddStaticVehEx
	Descripción
		crear un vehículo
	Parámetros
		- modelid
			modelo del vehículo que se va a crear
		- Float:spawn_x
			posición X que tendrá el vehículo al momento de spawnear y respawnear
		- Float:spawn_y
			posición Y que tendrá el vehículo al momento de spawnear y respawnear
		- Float:spawn_z
			posición Z que tendrá el vehículo al momento de spawnear y respawnear
		- Float:z_angle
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

*/
stock hook_aVeh@comp@AddStaticVehEx(modelid, Float:spawn_x, Float:spawn_y, Float:spawn_z, Float:z_angle, color1, color2, respawn_delay, addsiren=0)
{
	// Modelo de vehículo no creado
	if(!isValidVehicleModel(modelid)) return INVALID_VEHICLE_ID;

	// Crea el vehículo
	new vehID = AddStaticVehicleEx(modelid, Float:spawn_x, Float:spawn_y, Float:spawn_z, Float:z_angle, color1, color2, respawn_delay, addsiren);

	// No se creó
	if(vehID == INVALID_VEHICLE_ID) return INVALID_VEHICLE_ID;

	// Guarda los datos del vehículo
	_@veh_pinturaInfo[vehID-1][_@veh_@pinturaInfo] = ((0 & 0xFF) << 24) | ((color1 & 0xFFF) << 12) | ((color2 & 0xFFF) << 0);

	// Devuelve el ID del vehículo
	return vehID;
}

// Incluye las acciones que ejecuta el "include" sobre el script que lo llama
#tryinclude <aINC\a_vehiculos\componentes\acciones>
#if !defined _a_veh_comp_ac_included
	// No se incluyó el archivo "acciones.inc"
	#error no se encuentra el archivo "acciones.inc" de "aINC\a_vehiculos\componentes\acciones.inc"
	#error las funciones de componentes de "a_vehiculos.inc" no pueden ejecutarse sin este archivo
#endif

// Cambio con las versiones nativas de SA-MP
#tryinclude "componentes/hooks.inc"
#if !defined _a_veh_comp_hooks_included
	// No se incluyó el archivo "hooks.inc"
	#error no se encuentra el archivo "hooks.inc" de "aINC\a_vehiculos\componentes\hooks.inc"
	#error las funciones de componentes de "a_vehiculos.inc" no pueden ejecutarse sin este archivo
#endif

