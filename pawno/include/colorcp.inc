#include <a_samp>
#include <somex>
#include <streamer>

#define MAX_CCP 100
#define function%1(%2)          forward %1(%2); public%1(%2)

enum E_COLOR_CP
{
	Float:c_x,
	Float:c_y,
	Float:c_z,
	colors,
	object,
	Float:c_dist,
	mapmarker,
	map,
	inte,
	vw,
	bool:cp_created
};
new CCPInfo[MAX_CCP][E_COLOR_CP], CCPID = -1, ActiveCCP[MAX_PLAYERS] = -1,
	bool:streamedc[MAX_PLAYERS][MAX_CCP], bool:ccp_entered[MAX_PLAYERS][MAX_CCP],
 	bool:enough[MAX_CCP]
;

/*
native CreatePlayerColorCP(playerid = -1, Float:cp_x, Float:cp_y, Float:cp_z, color = 0, Float:distance = 100.0);
native IsValidColorCP(checkpointid);
native GetTotalAllColorCP();
*/

stock GetTotalAllColorCP()
{
	new cp_id = CCPID+1;
	return cp_id;
}

stock CreatePlayerColorCP(marker = 1, interior = -1, world = -1, Float:x, Float:y, Float:z, color = 0, Float:distance = 100.0)
{
	if(CCPID > MAX_CCP) return print("[colorcp.inc]: Cannot create more color checkpoints!");
	CCPID++;
	CCPInfo[CCPID][c_x] = x;
	CCPInfo[CCPID][c_y] = y;
	CCPInfo[CCPID][c_z] = z-1;
	CCPInfo[CCPID][colors] = color;
	CCPInfo[CCPID][cp_created] = true;
	CCPInfo[CCPID][mapmarker] = marker;
	CCPInfo[CCPID][inte] = interior;
	CCPInfo[CCPID][vw] = world;
	if(marker == 1)
	{
	    if(color == 0) CCPInfo[CCPID][map] = CreateDynamicMapIcon(x, y, z, 0, 0xFF000099, world, interior, -1, distance);
	    else if(color == 1) CCPInfo[CCPID][map] = CreateDynamicMapIcon(x, y, z, 0, 0xFF800099, world, interior, -1, distance);
	    else if(color == 2) CCPInfo[CCPID][map] = CreateDynamicMapIcon(x, y, z, 0, 0xFFFF0099, world, interior, -1, distance);
        else if(color == 3) CCPInfo[CCPID][map] = CreateDynamicMapIcon(x, y, z, 0, 0x33CC3399, world, interior, -1, distance);
		else if(color == 4) CCPInfo[CCPID][map] = CreateDynamicMapIcon(x, y, z, 0, 0x0080FF99, world, interior, -1, distance);
	}
	CCPInfo	[CCPID][c_dist] = distance;
    CCPInfo[CCPID][object] = CreateObject(1317, x, y, z-1, 0.0, 0.0, 0.0, distance);
    if(color == 0) SetObjectMaterialEx(CCPInfo[CCPID][object], 0, 18646, "matcolours", "red-4", 0xFF000099);
	else if(color == 1) SetObjectMaterialEx(CCPInfo[CCPID][object], 0, 18646, "matcolours", "orange", 0xFF800099);
	else if(color == 2) SetObjectMaterialEx(CCPInfo[CCPID][object], 0, 18646, "matcolours", "yellow", 0xFFFF0099);
	else if(color == 3) SetObjectMaterialEx(CCPInfo[CCPID][object], 0, 18646, "matcolours", "green", 0x33CC3399);
	else if(color == 4) SetObjectMaterialEx(CCPInfo[CCPID][object], 0, 18646, "matcolours", "blue", 0x0080FF99);
	return CCPID;
}

stock IsValidColorCP(checkpointid)
{
	if(CCPInfo[checkpointid][cp_created] == true) return true;
	    else
			return false;
}

#if defined FILTERSCRIPT

public OnFilterScriptInit()
{
    SetTimer("CCPUpdate", 150, true);
    return CallLocalFunction("colorcp_OnFilterScriptInit", "");
}
#if defined _ALS_OnFilterScriptInit
        #undef OnFilterScriptInit
#else
        #define _ALS_OnFilterScriptInit
#endif

#define OnFilterScriptInit colorcp_OnFilterScriptInit
forward colorcp_OnFilterScriptInit();

#else

public OnGameModeInit()
{
    SetTimer("CCPUpdate", 150, true);
    return CallLocalFunction("colorcp_OnGameModeInit", "");
}
#if defined _ALS_OnGameModeInit
        #undef OnGameModeInit
#else
        #define _ALS_OnGameModeInit
#endif

#define OnGameModeInit colorcp_OnGameModeInit
forward colorcp_OnGameModeInit();

#endif

function CCPUpdate()
{
	for(new i = 0; i < MAX_PLAYERS; i++)
	{
	    if(!IsPlayerConnected(i)) continue;
	    ActiveCCP[i] = -1;
		for(new x = 0; x < CCPID+1; x++)
		{
		    if(!IsValidColorCP(x)) continue;
			if(IsPlayerInRangeOfPoint(i, 2.0, CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z]) && CCPInfo[x][cp_created] == true && ccp_entered[i][x] == false)
			{
			    SetPVarInt(i, "ColorCPID", x);
				CallLocalFunction("OnPlayerEnterColorCP", "dd", i, x);
				ccp_entered[i][x] = true;
			    continue;
			}
			else if(!IsPlayerInRangeOfPoint(i, 2.0, CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z]) && CCPInfo[x][cp_created] == true && ccp_entered[i][x] == true)
			{
				CallLocalFunction("OnPlayerExitColorCP", "dd", i, GetPVarInt(i, "ColorCPID"));
				ccp_entered[i][x] = false;
			    continue;
			}
			if(IsPlayerInRangeOfPoint(i, CCPInfo[x][c_dist], CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z]) && CCPInfo[x][cp_created] == true && enough[x] == false)
		    {
		        DestroyPlayerObject(i, CCPInfo[x][object]);
		        CCPInfo[x][object] = CreateObject(1317, CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z], 0.0, 0.0, 0.0, CCPInfo[x][c_dist]);
				if(CCPInfo[x][mapmarker] == 1)
				{
				    if(CCPInfo[x][colors] == 0) CCPInfo[CCPID][map] = CreateDynamicMapIcon(CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z], 0, 0xFF000099, CCPInfo[CCPID][inte], CCPInfo[CCPID][vw], -1, CCPInfo[x][c_dist]);
				    else if(CCPInfo[x][colors] == 1) CCPInfo[CCPID][map] = CreateDynamicMapIcon(CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z], 0, 0xFF800099, CCPInfo[CCPID][inte], CCPInfo[CCPID][vw], -1, CCPInfo[x][c_dist]);
				    else if(CCPInfo[x][colors] == 2) CCPInfo[CCPID][map] = CreateDynamicMapIcon(CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z], 0, 0xFFFF0099, CCPInfo[CCPID][inte], CCPInfo[CCPID][vw], -1, CCPInfo[x][c_dist]);
                    else if(CCPInfo[x][colors] == 3) CCPInfo[CCPID][map] = CreateDynamicMapIcon(CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z], 0, 0x33CC3399, CCPInfo[CCPID][inte], CCPInfo[CCPID][vw], -1, CCPInfo[x][c_dist]);
                    else if(CCPInfo[x][colors] == 4) CCPInfo[CCPID][map] = CreateDynamicMapIcon(CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z], 0, 0x0080FF99, CCPInfo[CCPID][inte], CCPInfo[CCPID][vw], -1, CCPInfo[x][c_dist]);
				}
				if(CCPInfo[x][colors] == 0) SetObjectMaterialEx(CCPInfo[x][object], 0, 18646, "matcolours", "red-4", 0xFF000099);
				else if(CCPInfo[x][colors] == 1) SetObjectMaterialEx(CCPInfo[x][object], 0, 18646, "matcolours", "orange", 0xFF800099);
				else if(CCPInfo[x][colors] == 2) SetObjectMaterialEx(CCPInfo[x][object], 0, 18646, "matcolours", "yellow", 0xFFFF0099);
                else if(CCPInfo[x][colors] == 3) SetObjectMaterialEx(CCPInfo[x][object], 0, 18646, "matcolours", "green", 0x33CC3399);
                else if(CCPInfo[x][colors] == 4) SetObjectMaterialEx(CCPInfo[x][object], 0, 18646, "matcolours", "blue", 0x0080FF99);
				ActiveCCP[i] = x;
				enough[x] = true;
				if(streamedc[i][x] == false)
				{
				    CallLocalFunction("OnPlayerColorCPStreamIn", "dd", i, x);
				    streamedc[i][x] = true;
				}
				continue;
			}
		    else if(!IsPlayerInRangeOfPoint(i, CCPInfo[x][c_dist], CCPInfo[x][c_x], CCPInfo[x][c_y], CCPInfo[x][c_z]) && CCPInfo[x][cp_created] == true && enough[x] == true)
		    {
		        DestroyPlayerObject(i, CCPInfo[x][object]);
		        enough[x] = false;
				if(streamedc[i][x] == true)
				{
				    CallLocalFunction("OnPlayerColorCPStreamOut", "dd", i, x);
				    streamedc[i][x] = false;
				}
				continue;
			}
		}
	}
}

forward OnPlayerEnterColorCP(playerid, checkpointid);
forward OnPlayerExitColorCP(playerid, checkpointid);
forward OnPlayerColorCPStreamIn(playerid, checkpointid);
forward OnPlayerColorCPStreamOut(playerid, checkpointid);