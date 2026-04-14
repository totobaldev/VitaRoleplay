native ConvertEmbedColor(const string[]);

stock Text3D:CE_Create3DTextLabel(const text[], color, Float:X, Float:Y, Float:Z, Float:DrawDistance, virtualworld = -1, testLOS = 0) {
	ConvertEmbedColor(text);
	new Text3D:ce_3dtextid Create3DTextLabel(text, color, X, Y, Z, DrawDistance, virtualworld, testLOS);
	return ce_3dtextid;
}

#if defined CreateDynamic3DTextLabel
	#if defined STREAMER_ENABLE_TAGS
		stock STREAMER_TAG_3D_TEXT_LABEL CE_CreateDynamic3DTextLabel(const text[], color, Float:x, Float:y, Float:z, Float:drawdistance, attachedplayer = INVALID_PLAYER_ID, attachedvehicle = INVALID_VEHICLE_ID, testlos = 0, worldid = -1, interiorid = -1, playerid = -1, Float:distance = 100.0)
		{
			ConvertEmbedColor(text);
			new STREAMER_TAG_3D_TEXT_LABEL ce_3dtextid = CreateDynamic3DTextLabel(text, color, x, y, z, drawdistance, attachedplayer, attachedvehicle, testlos, worldid, interiorid, playerid, distance);
	#else
		stock STREAMER_TAG_3D_TEXT_LABEL CE_CreateDynamic3DTextLabel(const text[], color, Float:x, Float:y, Float:z, Float:drawdistance, attachedplayer = INVALID_PLAYER_ID, attachedvehicle = INVALID_VEHICLE_ID, testlos = 0, worldid = -1, interiorid = -1, playerid = -1, Float:distance = 100.0)
		{
			ConvertEmbedColor(text);
			new  STREAMER_TAG_3D_TEXT_LABEL ce_3dtextid = CreateDynamic3DTextLabel(text, color, x, y, z, drawdistance, attachedplayer, attachedvehicle, testlos, worldid, interiorid, playerid, distance);
	#endif
		return ce_3dtextid;
	}
#endif

stock CE_SendClientMessage(playerid, color, const text[], {Float, _}:...)
{
	static
	    args,
	    str[144];

	if ((args = numargs()) == 3)
	{
		ConvertEmbedColor(text);	
	    SendClientMessage(playerid, color, text);
	}
	else
	{
		while (--args >= 3)
		{
			#emit LCTRL 5
			#emit LOAD.alt args
			#emit SHL.C.alt 2
			#emit ADD.C 12
			#emit ADD
			#emit LOAD.I
			#emit PUSH.pri
		}
		#emit PUSH.S text
		#emit PUSH.C 144
		#emit PUSH.C str
		#emit PUSH.S 8
		#emit SYSREQ.C format
		#emit LCTRL 5
		#emit SCTRL 4

		ConvertEmbedColor(str);
		SendClientMessage(playerid, color, str);

		#emit RETN
	}
	return 1;
}

stock CE_SendClientMessageToAll(color, const text[], {Float, _}:...)
{
	static
	    args,
	    str[144];

	if ((args = numargs()) == 2)
	{
		ConvertEmbedColor(text);
	    SendClientMessageToAll(color, text);
	}
	else
	{
		while (--args >= 2)
		{
			#emit LCTRL 5
			#emit LOAD.alt args
			#emit SHL.C.alt 2
			#emit ADD.C 12
			#emit ADD
			#emit LOAD.I
			#emit PUSH.pri
		}
		#emit PUSH.S text
		#emit PUSH.C 144
		#emit PUSH.C str
		#emit LOAD.S.pri 8
		#emit ADD.C 4
		#emit PUSH.pri
		#emit SYSREQ.C format
		#emit LCTRL 5
		#emit SCTRL 4

		ConvertEmbedColor(str);
		SendClientMessageToAll(color, str);

		#emit RETN
	}
	return 1;
}