enum E_SAMP_AC_INFO
{
	SAMP_FUNC[100],
	SAMP_LAGG[100],
	SAMP_WARN[100],
	SAMP_FIX_WORLD,
	SAMP_TIMER,
	SAMP_TICK,
	SAMP_PING,
	SAMP_USE_SPAWN,
	SAMP_GTC_SPAWN,
	SAMP_FIX_SPAWN,
	SAMP_FIX_POSITION,		
	SAMP_FIX_BRAKE,
	SAMP_FIX_SPEED,
	SAMP_LAST_SPEED,
	SAMP_USE_WEAPON,
	SAMP_SET_WEAPON,
	SAMP_GTC_WEAPON,
	SAMP_USE_REPORT,	
	SAMP_ID_VEHICLE,
	SAMP_SET_VEHICLE,
	SAMP_USE_VEHICLE,
	SAMP_GTC_VEHICLE,
	SAMP_ID_SEAT,
	SAMP_WEAPON[13],
	SAMP_AMMOUT[13],
	SAMP_TIC_WEAPON,
	SAMP_FIX_WEAPON,
	Float:	SAMP_POS_X,
	Float:	SAMP_POS_Y,
	Float:  SAMP_POS_Z,
	Float:  SAMP_POS_SX,
	Float:  SAMP_POS_SY,
	Float:  SAMP_POS_SZ,
	Float:  SAMP_SPEED_X,
	Float:  SAMP_SPEED_Y,
	Float:  SAMP_SPEED_Z,
	Float: 	SAMP_FIX_TELEPORT,
}
new SERVER_INFO[MAX_PLAYERS][E_SAMP_AC_INFO];


public OnPlayerUpdate(playerid)
{
	SERVER_INFO[playerid][SAMP_TICK] = GetTickCount();
	return true;
}

#if defined _ALS_OnPlayerUpdate
	#undef OnPlayerUpdate
#else
	#define _ALS_OnPlayerUpdate
#endif
#define OnPlayerUpdate ac_OnPlayerUpdate
#if defined ac_OnPlayerUpdate
	forward ac_OnPlayerUpdate(playerid);
#endif

public OnPlayerDeath(playerid, killerid, reason)
{
	SERVER_INFO[playerid][SAMP_FIX_BRAKE] = SERVER_INFO[playerid][SAMP_TICK] + 3000;
	return 1;
}

#if defined _ALS_OnPlayerDeath
	#undef OnPlayerDeath
#else
	#define _ALS_OnPlayerDeath
#endif
#define OnPlayerDeath ac_OnPlayerDeath
#if defined ac_OnPlayerDeath
	forward ac_OnPlayerDeath(playerid, killerid, reason);
#endif

public OnPlayerSpawn(playerid)
{
    if(SERVER_INFO[playerid][SAMP_FIX_POSITION] == 1)
    {
        SERVER_INFO[playerid][SAMP_FUNC][0] = 1;
		SERVER_INFO[playerid][SAMP_WARN][0] = 1;
		SERVER_INFO[playerid][SAMP_FIX_POSITION] = 0;
    }
	return true;
}

#if defined _ALS_OnPlayerSpawn
	#undef OnPlayerSpawn
#else
	#define _ALS_OnPlayerSpawn
#endif
#define OnPlayerSpawn ac_OnPlayerSpawn
#if defined ac_OnPlayerSpawn
	forward ac_OnPlayerSpawn(playerid);
#endif

public OnPlayerConnect(playerid)
{
    
	for(new i = 99; i >= 0; i --)
	{
	    SERVER_INFO[playerid][SAMP_FUNC][i] = 1;
	    SERVER_INFO[playerid][SAMP_LAGG][i] = 1;
	    SERVER_INFO[playerid][SAMP_WARN][i] = 1;
	}

	SERVER_INFO[playerid][SAMP_USE_WEAPON] = 1;
	
	SERVER_INFO[playerid][SAMP_FIX_WORLD] =
	SERVER_INFO[playerid][SAMP_SET_WEAPON] =
	SERVER_INFO[playerid][SAMP_USE_SPAWN] = 0;
	
	SERVER_INFO[playerid][SAMP_FIX_SPEED] = 0;
	SERVER_INFO[playerid][SAMP_FIX_TELEPORT] = 0.0;
	
	
	SERVER_INFO[playerid][SAMP_TIMER] = SetTimerEx("SAMP_AC_SECOND_TIMER", 1000, true, "i", playerid);
	return 1;
}

#if defined _ALS_OnPlayerConnect
	#undef OnPlayerConnect
#else
	#define _ALS_OnPlayerConnect
#endif
#define OnPlayerConnect ac_OnPlayerConnect
#if defined ac_OnPlayerConnect
	forward ac_OnPlayerConnect(playerid);
#endif

public OnPlayerDisconnect(playerid, reason)
{
	KillTimer(SERVER_INFO[playerid][SAMP_TIMER]);
	return true;
}

#if defined _ALS_OnPlayerDisconnect
	#undef OnPlayerDisconnect
#else
	#define _ALS_OnPlayerDisconnect
#endif
#define OnPlayerDisconnect ac_OnPlayerDisconnect
#if defined ac_OnPlayerDisconnect
	forward ac_OnPlayerDisconnect(playerid, reason);
#endif

forward SAMP_AC_SECOND_TIMER(playerid);
public SAMP_AC_SECOND_TIMER(playerid)
{
	SERVER_INFO[playerid][SAMP_PING] = GetPlayerPing(playerid);
	return true;
}

const PACKET_PLAYER 		= 207;
const RPC_SET_POS 			= 12;
const RPC_SET_POS_FIND_Z 	= 13;
const RPC_SET_WORLD			= 50;

IPacket:PACKET_PLAYER(playerid, BitStream:bs)
{
	new RAKNET_ONFOOT_PACKET;
	new RAKNET_ONFOOT[PR_OnFootSync];	

	BS_ReadUint8(bs, RAKNET_ONFOOT_PACKET);
	BS_ReadOnFootSync(bs, RAKNET_ONFOOT);
	
	SERVER_INFO[playerid][SAMP_POS_X] = RAKNET_ONFOOT[PR_position][0];
	SERVER_INFO[playerid][SAMP_POS_Y] = RAKNET_ONFOOT[PR_position][1];
	SERVER_INFO[playerid][SAMP_POS_Z] = RAKNET_ONFOOT[PR_position][2];

	if(SERVER_INFO[playerid][SAMP_FUNC][0] == 0)
	{
		if(IsPlayerInRangeOfPoint(playerid, 100.0, SERVER_INFO[playerid][SAMP_POS_SX], SERVER_INFO[playerid][SAMP_POS_SY], SERVER_INFO[playerid][SAMP_POS_SZ]))
		{
			SERVER_INFO[playerid][SAMP_FUNC][0] = 1;
			SERVER_INFO[playerid][SAMP_WARN][0] = 1;
		}
		else if(SERVER_INFO[playerid][SAMP_TICK] > (SERVER_INFO[playerid][SAMP_LAGG][0] + 5000) + SERVER_INFO[playerid][SAMP_PING])
		{
			SendClientMessageToAll(-1,"asd");
		}
	}	
	if(SERVER_INFO[playerid][SAMP_FUNC][0] != 0 && SERVER_INFO[playerid][SAMP_FUNC][1] != 0 && SERVER_INFO[playerid][SAMP_FUNC][2] != 0)
	{
		if(SERVER_INFO[playerid][SAMP_TICK] > SERVER_INFO[playerid][SAMP_FIX_BRAKE] + SERVER_INFO[playerid][SAMP_PING] && SERVER_INFO[playerid][SAMP_TICK] > SERVER_INFO[playerid][SAMP_FIX_WORLD] + 500)
		{
			new Float: SAMP_AC_DISTANCE = GetPlayerDistanceFromPoint(playerid, SERVER_INFO[playerid][SAMP_POS_X], SERVER_INFO[playerid][SAMP_POS_Y], SERVER_INFO[playerid][SAMP_POS_Z]);		
			if(SAMP_AC_DISTANCE > 35.0 && SERVER_INFO[playerid][SAMP_FIX_TELEPORT] > -95)
			{
				if(GetPlayerSurfingVehicleID(playerid) == 0xFFFF && GetPlayerSurfingObjectID(playerid) == 0xFFFF)
				{
					SendClientMessageToAll(-1,"Teleport");
				}
			}
			SERVER_INFO[playerid][SAMP_FIX_TELEPORT] = SERVER_INFO[playerid][SAMP_POS_Z];
		}
	}
    return 1;
}

ORPC:RPC_SET_POS(playerid, BitStream:CELL_BYTE)
{
	if(playerid == -1) return true;
	BS_ReadFloat(CELL_BYTE, SERVER_INFO[playerid][SAMP_POS_SX]);
    BS_ReadFloat(CELL_BYTE, SERVER_INFO[playerid][SAMP_POS_SY]);
    BS_ReadFloat(CELL_BYTE, SERVER_INFO[playerid][SAMP_POS_SZ]);
	
	SERVER_INFO[playerid][SAMP_FUNC][0] = SERVER_INFO[playerid][SAMP_WARN][0] = 0;
	SERVER_INFO[playerid][SAMP_LAGG][0] = SERVER_INFO[playerid][SAMP_TICK];
	return true;
}

ORPC:RPC_SET_POS_FIND_Z(playerid, BitStream: CELL_BYTE)
{
	if(playerid == -1) return true;
	BS_ReadFloat(CELL_BYTE, SERVER_INFO[playerid][SAMP_POS_SX]);
    BS_ReadFloat(CELL_BYTE, SERVER_INFO[playerid][SAMP_POS_SY]);
    BS_ReadFloat(CELL_BYTE, SERVER_INFO[playerid][SAMP_POS_SZ]);
	
	SERVER_INFO[playerid][SAMP_FUNC][0] = SERVER_INFO[playerid][SAMP_WARN][0] = 0;
	SERVER_INFO[playerid][SAMP_LAGG][0] = SERVER_INFO[playerid][SAMP_TICK];
	return true;
}

IRPC:RPC_SET_WORLD(playerid, BitStream:bs)
{
	if(playerid == -1) return true;
	
	SERVER_INFO[playerid][SAMP_FIX_WORLD] = SERVER_INFO[playerid][SAMP_TICK] + 500;
    return true;
}