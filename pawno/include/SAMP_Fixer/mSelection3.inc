#include <a_samp>

forward OnPlayerModelSelection(playerid, response, listid, modelid);
forward OnPlayerModelSelectionEx(playerid, response, extraid, modelid);

#define mS_TOTAL_ITEMS         	1000
#define mS_TOTAL_ROT_ZOOM		100
#define mS_TOTAL_LISTS			20
#define mS_CUSTOM_MAX_ITEMS		20

new gCustomList3[MAX_PLAYERS][mS_CUSTOM_MAX_ITEMS];

#define mS_INVALID_LISTID3		mS_TOTAL_LISTS
#define mS_CUSTOM_LISTID3		(mS_TOTAL_LISTS+1)



#define mS_CANCEL_TEXT3   "o"

#define mS_SELECTION_ITEMS	  21
#define mS_ITEMS_PER_LINE3    2

#define mS_DIALOG_BASE_X5   250.000000
#define mS_DIALOG_BASE_Y5   113.000000

#define mS_DIALOG_WIDTH3    398.000000
#define mS_DIALOG_HEIGHT3   69.000000

#define mS_SPRITE_DIM_X3    72.0
#define mS_SPRITE_DIM_Y3    72.0

#define mS_DIALOG_BASE_X4   226.250000
#define mS_DIALOG_BASE_Y4   85.000000

new PlayerText:gHeaderTextDrawId3[MAX_PLAYERS];
new PlayerText:gBackgroundTextDrawId3[MAX_PLAYERS];
new PlayerText:gCancelButtonTextDrawId3[MAX_PLAYERS];
new PlayerText:gSelectionItems3[MAX_PLAYERS][mS_SELECTION_ITEMS];
new gSelectionItems3Tag[MAX_PLAYERS][mS_SELECTION_ITEMS];
new gItemAt3[MAX_PLAYERS];

#define mS_LIST_START			0
#define mS_LIST_END				1
new gLists3[mS_TOTAL_LISTS][2];

#define mS_ITEM_MODEL			0
#define mS_ITEM_ROT_ZOOM_ID 	1
new gItemList3[mS_TOTAL_ITEMS][2];

new Float:gRotZoom3[mS_TOTAL_ROT_ZOOM][4];
new gItemAmount3 = 0;
new gListAmount3 = 0;
new gRotZoom3Amount = 0;

stock mS_GetNumberOfPages3(ListID)
{
	new ItemAmount = mS_GetAmountOfListItems3(ListID);
	if((ItemAmount >= mS_SELECTION_ITEMS) && (ItemAmount % mS_SELECTION_ITEMS) == 0)
	{
		return (ItemAmount / mS_SELECTION_ITEMS);
	}
	else return (ItemAmount / mS_SELECTION_ITEMS) + 1;
}

stock mS_GetNumberOfPages3Ex3(playerid)
{
	new ItemAmount = mS_GetAmountOfListItems3Ex3(playerid);
	if((ItemAmount >= mS_SELECTION_ITEMS) && (ItemAmount % mS_SELECTION_ITEMS) == 0)
	{
		return (ItemAmount / mS_SELECTION_ITEMS);
	}
	else return (ItemAmount / mS_SELECTION_ITEMS) + 1;
}

stock mS_GetAmountOfListItems3(ListID)
{
	return (gLists3[ListID][mS_LIST_END] - gLists3[ListID][mS_LIST_START])+1;
}

stock mS_GetAmountOfListItems3Ex3(playerid)
{
	return GetPVarInt(playerid, "mS_custom_item_amount");
}

stock mS_GetPlayerCurrentListID3(playerid)
{
	if(GetPVarInt(playerid, "mS_list_active3") == 1) return GetPVarInt(playerid, "mS_list_id3");
	else return mS_INVALID_LISTID3;
}

stock PlayerText:mS_CreateMPTextDraw3(playerid, modelindex, Float:Xpos, Float:Ypos, Float:Xrot, Float:Yrot, Float:Zrot, Float:mZoom, Float:width, Float:height, bgcolor)
{
    new PlayerText:txtPlayerSprite = CreatePlayerTextDraw(playerid, Xpos, Ypos, "");
    PlayerTextDrawFont(playerid, txtPlayerSprite, TEXT_DRAW_FONT_MODEL_PREVIEW);
    PlayerTextDrawColor(playerid, txtPlayerSprite, 0xFFFFFFFF);
    PlayerTextDrawBackgroundColor(playerid, txtPlayerSprite, bgcolor);
    PlayerTextDrawTextSize(playerid, txtPlayerSprite, width, height);
    PlayerTextDrawSetPreviewModel(playerid, txtPlayerSprite, modelindex);
    PlayerTextDrawSetPreviewRot(playerid,txtPlayerSprite, Xrot, Yrot, Zrot, mZoom);
    PlayerTextDrawSetSelectable(playerid, txtPlayerSprite, 1);
    PlayerTextDrawShow(playerid,txtPlayerSprite);
    return txtPlayerSprite;
}

stock PlayerText:mS_CreatePlayerBGTextDraw3(playerid, Float:Xpos, Float:Ypos, Float:Width, Float:Height, bgcolor)
{
	new PlayerText:txtBackground = CreatePlayerTextDraw(playerid, Xpos, Ypos,"                    ~n~");
    PlayerTextDrawLetterSize(playerid, txtBackground, 0.519999, 18.899991);
    PlayerTextDrawTextSize(playerid, txtBackground, Width, Height);
    
    PlayerTextDrawUseBox(playerid, txtBackground, 1);
    PlayerTextDrawBoxColor(playerid, txtBackground, bgcolor);
	PlayerTextDrawFont(playerid, txtBackground, 0);
	PlayerTextDrawSetShadow(playerid, txtBackground, 0);
    PlayerTextDrawSetOutline(playerid, txtBackground, 0);
    PlayerTextDrawColor(playerid, txtBackground,-1);
   	PlayerTextDrawBackgroundColor(playerid, txtBackground, bgcolor);
    PlayerTextDrawShow(playerid, txtBackground);
    return txtBackground;
}

stock PlayerText:mS_CreatePlayerDialogButton3(playerid, Float:Xpos, Float:Ypos, Float:Width, Float:Height, button_text[])
{
 	new PlayerText:txtInit;
    txtInit = CreatePlayerTextDraw(playerid, Xpos, Ypos, button_text);
	PlayerTextDrawLetterSize(playerid, txtInit, 0.340000, 1.000000);
    PlayerTextDrawColor(playerid, txtInit, -973078273);
	PlayerTextDrawUseBox(playerid, txtInit, 1);
   	PlayerTextDrawBoxColor(playerid, txtInit, 0x000000000);
   	PlayerTextDrawBackgroundColor(playerid, txtInit, 255);
	PlayerTextDrawFont(playerid, txtInit, 1);
	PlayerTextDrawSetShadow(playerid, txtInit, 0);
    PlayerTextDrawSetOutline(playerid, txtInit, 1);
	PlayerTextDrawSetSelectable(playerid, txtInit, 1);
    PlayerTextDrawAlignment(playerid, txtInit, 2);
    PlayerTextDrawTextSize(playerid, txtInit, Height, Width);
    PlayerTextDrawShow(playerid, txtInit);
    PlayerTextDrawSetProportional(playerid, txtInit, 0);
    return txtInit;
}

stock PlayerText:mS_CreatePlayerHeaderTextDraw3(playerid, Float:Xpos, Float:Ypos, header_text[])
{
	new PlayerText:txtInit;
   	txtInit = CreatePlayerTextDraw(playerid, Xpos, Ypos, header_text);
   	PlayerTextDrawUseBox(playerid, txtInit, 0);
	PlayerTextDrawLetterSize(playerid, txtInit, 0.3, 1.0);
	PlayerTextDrawFont(playerid, txtInit, 1);
	PlayerTextDrawSetShadow(playerid, txtInit, 0);
    PlayerTextDrawSetOutline(playerid, txtInit, 1);
    PlayerTextDrawColor(playerid, txtInit, 0xFFFFFFFF);
    PlayerTextDrawShow(playerid, txtInit);
    return txtInit;
}

stock mS_DestroyPlayerMPs3(playerid)
{
	new x=0;
	while(x != mS_SELECTION_ITEMS)
	{
	    if(gSelectionItems3[playerid][x] != PlayerText:INVALID_TEXT_DRAW)
		{
			PlayerTextDrawDestroy(playerid, gSelectionItems3[playerid][x]);
			gSelectionItems3[playerid][x] = PlayerText:INVALID_TEXT_DRAW;
		}
		x++;
	}
}


stock mS_ShowPlayerMPs3(playerid)
{
	new bgcolor = GetPVarInt(playerid, "mS_previewBGcolor");
    new x=0;
	new Float:BaseX = mS_DIALOG_BASE_X4;
	new Float:BaseY = mS_DIALOG_BASE_Y4 - (mS_SPRITE_DIM_Y3 * 0.33);
	new linetracker = 0;

	new mS_listID = mS_GetPlayerCurrentListID3(playerid);
	if(mS_listID == mS_CUSTOM_LISTID3)
	{
		new itemat = (GetPVarInt(playerid, "mS_list_page") * mS_SELECTION_ITEMS);
		new Float:rotzoom[4];
		rotzoom[0] = GetPVarFloat(playerid, "mS_custom_Xrot");
		rotzoom[1] = GetPVarFloat(playerid, "mS_custom_Yrot");
		rotzoom[2] = GetPVarFloat(playerid, "mS_custom_Zrot");
		rotzoom[3] = GetPVarFloat(playerid, "mS_custom_Zoom");
		new itemamount = mS_GetAmountOfListItems3Ex3(playerid);
		mS_DestroyPlayerMPs3(playerid);

		while(x != mS_SELECTION_ITEMS && itemat < (itemamount))
		{
			if(linetracker == 0)
			{
				BaseX = mS_DIALOG_BASE_X4 + 25.0;
				BaseY += mS_SPRITE_DIM_Y3 + 1.0;
			}
			gSelectionItems3[playerid][x] =					mS_CreateMPTextDraw3(playerid, gCustomList3[playerid][itemat], BaseX, BaseY, rotzoom[0], rotzoom[1], rotzoom[2], rotzoom[3], mS_SPRITE_DIM_X3, mS_SPRITE_DIM_Y3, bgcolor);
			gSelectionItems3Tag[playerid][x] = gCustomList3[playerid][itemat];
			BaseX += mS_SPRITE_DIM_X3 + 1.0;
			linetracker++;
			if(linetracker == mS_ITEMS_PER_LINE3) linetracker = 0;
			itemat++;
			x++;
		}
	}
	else
	{
		new itemat = (gLists3[mS_listID][mS_LIST_START] + (GetPVarInt(playerid, "mS_list_page") * mS_SELECTION_ITEMS));
		mS_DestroyPlayerMPs3(playerid);

		while(x != mS_SELECTION_ITEMS && itemat < (gLists3[mS_listID][mS_LIST_END]+1))
		{
			if(linetracker == 0)
			{
				BaseX = mS_DIALOG_BASE_X4 + 25.0;
				BaseY += mS_SPRITE_DIM_Y3 + 1.0;
			}
			new rzID = gItemList3[itemat][mS_ITEM_ROT_ZOOM_ID];
			if(rzID > -1) gSelectionItems3[playerid][x] =	mS_CreateMPTextDraw3(playerid, gItemList3[itemat][mS_ITEM_MODEL], BaseX, BaseY, gRotZoom3[rzID][0], gRotZoom3[rzID][1], gRotZoom3[rzID][2], gRotZoom3[rzID][3], mS_SPRITE_DIM_X3, mS_SPRITE_DIM_Y3, bgcolor);
			else gSelectionItems3[playerid][x] =			mS_CreateMPTextDraw3(playerid, gItemList3[itemat][mS_ITEM_MODEL], BaseX, BaseY, 0.0, 0.0, 0.0, 1.0, mS_SPRITE_DIM_X3, mS_SPRITE_DIM_Y3, bgcolor);
			gSelectionItems3Tag[playerid][x] = gItemList3[itemat][mS_ITEM_MODEL];
			BaseX += mS_SPRITE_DIM_X3 + 1.0;
			linetracker++;
			if(linetracker == mS_ITEMS_PER_LINE3) linetracker = 0;
			itemat++;
			x++;
		}
	}
}

stock ShowModelSelectionMenu3(playerid, ListID, header_text[], dialogBGcolor = 0x555555555, previewBGcolor = 0x555555555 , tdSelectionColor = 0xFF0000FF0)
{
	if(!(0 <= ListID < mS_TOTAL_LISTS && gLists3[ListID][mS_LIST_START] != gLists3[ListID][mS_LIST_END])) return 0;
	mS_DestroySelectionMenu3(playerid);
	SetPVarInt(playerid, "mS_list_page", 0);
	SetPVarInt(playerid, "mS_list_id3", ListID);
	SetPVarInt(playerid, "mS_list_active3", 1);
	SetPVarInt(playerid, "mS_list_time", GetTickCount());

    gBackgroundTextDrawId3[playerid] =		mS_CreatePlayerBGTextDraw3(playerid, mS_DIALOG_BASE_X5, mS_DIALOG_BASE_Y5, mS_DIALOG_WIDTH3, mS_DIALOG_HEIGHT3, dialogBGcolor);
    gHeaderTextDrawId3[playerid]	=		mS_CreatePlayerHeaderTextDraw3(playerid, mS_DIALOG_BASE_X5, mS_DIALOG_BASE_Y5 + 10.0, header_text);
    gCancelButtonTextDrawId3[playerid] =	mS_CreatePlayerDialogButton3(playerid, mS_DIALOG_WIDTH3 - 5.000000, mS_DIALOG_BASE_Y5 - 2.000000, 50.0, 16.0, mS_CANCEL_TEXT3);

	SetPVarInt(playerid, "mS_previewBGcolor", previewBGcolor);
    mS_ShowPlayerMPs3(playerid);

	SelectTextDraw(playerid, tdSelectionColor);
	return 1;
}

stock ShowModelSelectionMenuEx3(playerid, items_array[], item_amount, header_text[], extraid, Float:Xrot = 0.0, Float:Yrot = 0.0, Float:Zrot = 0.0, Float:mZoom = 1.0, dialogBGcolor = 0x4A5A6BBB, previewBGcolor = 0x88888899 , tdSelectionColor = 0xFFFF00AA)
{
	mS_DestroySelectionMenu3(playerid);
	if(item_amount > mS_CUSTOM_MAX_ITEMS)
	{
		item_amount = mS_CUSTOM_MAX_ITEMS;
		print("-mSelection- WARNING: Too many items given to \"ShowModelSelectionMenuEx3\", increase \"mS_CUSTOM_MAX_ITEMS\" to fix this");
	}
	if(item_amount > 0)
	{
		for(new i=0;i<item_amount;i++)
		{
			gCustomList3[playerid][i] = items_array[i];
		}
		SetPVarInt(playerid, "mS_list_page", 0);
		SetPVarInt(playerid, "mS_list_id3", mS_CUSTOM_LISTID3);
		SetPVarInt(playerid, "mS_list_active3", 1);
		SetPVarInt(playerid, "mS_list_time", GetTickCount());

		SetPVarInt(playerid, "mS_custom_item_amount", item_amount);
		SetPVarFloat(playerid, "mS_custom_Xrot", Xrot);
		SetPVarFloat(playerid, "mS_custom_Yrot", Yrot);
		SetPVarFloat(playerid, "mS_custom_Zrot", Zrot);
		SetPVarFloat(playerid, "mS_custom_Zoom", mZoom);
		SetPVarInt(playerid, "mS_custom_extraid", extraid);


		gBackgroundTextDrawId3[playerid] =		mS_CreatePlayerBGTextDraw3(playerid, mS_DIALOG_BASE_X5, mS_DIALOG_BASE_Y5, mS_DIALOG_WIDTH3, mS_DIALOG_HEIGHT3, dialogBGcolor);
		gHeaderTextDrawId3[playerid] 	=		mS_CreatePlayerHeaderTextDraw3(playerid, mS_DIALOG_BASE_X5, mS_DIALOG_BASE_Y5, header_text);
		gCancelButtonTextDrawId3[playerid] =	mS_CreatePlayerDialogButton3(playerid, mS_DIALOG_WIDTH3 - 5.000000, mS_DIALOG_BASE_Y5 - 2.000000, 50.0, 16.0, mS_CANCEL_TEXT3);

		SetPVarInt(playerid, "mS_previewBGcolor", previewBGcolor);
		mS_ShowPlayerMPs3(playerid);

		SelectTextDraw(playerid, tdSelectionColor);
		return 1;
	}
	return 0;
}

stock HideModelSelectionMenu3(playerid)
{
	mS_DestroySelectionMenu3(playerid);
	SetPVarInt(playerid, "mS_ignore_next_esc", 1);
	CancelSelectTextDraw(playerid);
	return 1;
}

stock mS_DestroySelectionMenu3(playerid)
{
	if(GetPVarInt(playerid, "mS_list_active3") == 1)
	{
		if(mS_GetPlayerCurrentListID3(playerid) == mS_CUSTOM_LISTID3)
		{
			DeletePVar(playerid, "mS_custom_Xrot");
			DeletePVar(playerid, "mS_custom_Yrot");
			DeletePVar(playerid, "mS_custom_Zrot");
			DeletePVar(playerid, "mS_custom_Zoom");
			DeletePVar(playerid, "mS_custom_extraid");
			DeletePVar(playerid, "mS_custom_item_amount");
		}
		DeletePVar(playerid, "mS_list_time");
		SetPVarInt(playerid, "mS_list_active3", 0);
		mS_DestroyPlayerMPs3(playerid);

		PlayerTextDrawDestroy(playerid, gHeaderTextDrawId3[playerid]);
		PlayerTextDrawDestroy(playerid, gBackgroundTextDrawId3[playerid]);
		PlayerTextDrawDestroy(playerid, gCancelButtonTextDrawId3[playerid]);

		gHeaderTextDrawId3[playerid] = PlayerText:INVALID_TEXT_DRAW;
		gBackgroundTextDrawId3[playerid] = PlayerText:INVALID_TEXT_DRAW;
		gCancelButtonTextDrawId3[playerid] = PlayerText:INVALID_TEXT_DRAW;
	}
}

public OnPlayerConnect(playerid)
{
    gHeaderTextDrawId3[playerid] = PlayerText:INVALID_TEXT_DRAW;
    gBackgroundTextDrawId3[playerid] = PlayerText:INVALID_TEXT_DRAW;
    gCancelButtonTextDrawId3[playerid] = PlayerText:INVALID_TEXT_DRAW;

    for(new x=0; x < mS_SELECTION_ITEMS; x++) {
        gSelectionItems3[playerid][x] = PlayerText:INVALID_TEXT_DRAW;
	}

	gItemAt3[playerid] = 0;

	return CallLocalFunction("MP_OPC3", "i", playerid);
}

#if defined _ALS_OnPlayerConnect
	#undef OnPlayerConnect
#else
	#define _ALS_OnPlayerConnect
#endif
#define OnPlayerConnect MP_OPC3

forward MP_OPC3(playerid);

public OnPlayerClickTextDraw(playerid, Text:clickedid)
{
   	if(GetPVarInt(playerid, "mS_ignore_next_esc") == 1)
	{
		SetPVarInt(playerid, "mS_ignore_next_esc", 0);
		return CallLocalFunction("MP_OPC3TD3", "ii", playerid, _:clickedid);
	}
   	if(GetPVarInt(playerid, "mS_list_active3") == 0) return CallLocalFunction("MP_OPC3TD3", "ii", playerid, _:clickedid);
	if(clickedid == Text:INVALID_TEXT_DRAW)
	{
		new listid = mS_GetPlayerCurrentListID3(playerid);
		if(listid == mS_CUSTOM_LISTID3)
		{
			new extraid = GetPVarInt(playerid, "mS_custom_extraid");
			mS_DestroySelectionMenu3(playerid);
			CallLocalFunction("OnPlayerModelSelectionEx", "dddd", playerid, 0, extraid, -1);
			PlayerPlaySound(playerid, 1085, 0.0, 0.0, 0.0);
            // Aqui
		}
		else
		{
			mS_DestroySelectionMenu3(playerid);
			CallLocalFunction("OnPlayerModelSelection", "dddd", playerid, 0, listid, -1);
			PlayerPlaySound(playerid, 1085, 0.0, 0.0, 0.0);
		}
        return 1;
	}
	return CallLocalFunction("MP_OPC3TD3", "ii", playerid, _:clickedid);
}

#if defined _ALS_OnPlayerClickTextDraw
	#undef OnPlayerClickTextDraw
#else
	#define _ALS_OnPlayerClickTextDraw
#endif
#define OnPlayerClickTextDraw MP_OPC3TD3

forward MP_OPC3TD3(playerid, Text:clickedid);

public OnPlayerClickPlayerTextDraw(playerid, PlayerText:playertextid)
{
	if(GetPVarInt(playerid, "mS_list_active3") == 0 || (GetTickCount()-GetPVarInt(playerid, "mS_list_time")) < 200) return CallLocalFunction("MP_OPC3PTD", "ii", playerid, _:playertextid);
	if(playertextid == gCancelButtonTextDrawId3[playerid])
	{
		new listID = mS_GetPlayerCurrentListID3(playerid);
		if(listID == mS_CUSTOM_LISTID3)
		{
			new extraid = GetPVarInt(playerid, "mS_custom_extraid");
			HideModelSelectionMenu3(playerid);
			CallLocalFunction("OnPlayerModelSelectionEx", "dddd", playerid, 0, extraid, -1);
			PlayerPlaySound(playerid, 1085, 0.0, 0.0, 0.0);
		}
		else
		{
			HideModelSelectionMenu3(playerid);
			CallLocalFunction("OnPlayerModelSelection", "dddd", playerid, 0, listID, -1);
			PlayerPlaySound(playerid, 1085, 0.0, 0.0, 0.0);
		}
		return 1;
	}
	new x=0;
	while(x != mS_SELECTION_ITEMS)
	{
	    if(playertextid == gSelectionItems3[playerid][x])
		{
			new listID = mS_GetPlayerCurrentListID3(playerid);
			if(listID == mS_CUSTOM_LISTID3)
			{
				PlayerPlaySound(playerid, 1083, 0.0, 0.0, 0.0);
				new item_id = gSelectionItems3Tag[playerid][x];
				new extraid = GetPVarInt(playerid, "mS_custom_extraid");
				HideModelSelectionMenu3(playerid);
				CallLocalFunction("OnPlayerModelSelectionEx", "dddd", playerid, 1, extraid, item_id);
				return 1;
			}
			else
			{
				PlayerPlaySound(playerid, 1083, 0.0, 0.0, 0.0);
				new item_id = gSelectionItems3Tag[playerid][x];
				HideModelSelectionMenu3(playerid);
				CallLocalFunction("OnPlayerModelSelection", "dddd", playerid, 1, listID, item_id);
				return 1;
			}
		}
		x++;
	}

	return CallLocalFunction("MP_OPC3PTD", "ii", playerid, _:playertextid);
}

#if defined _ALS_OnPlayerClickPlayerTD
	#undef OnPlayerClickPlayerTextDraw
#else
	#define _ALS_OnPlayerClickPlayerTD
#endif
#define OnPlayerClickPlayerTextDraw MP_OPC3PTD

forward MP_OPC3PTD(playerid, PlayerText:playertextid);
stock LoadModelSelectionMenu3(f_name[])
{
	new File:f, str[75];
	format(str, sizeof(str), "%s", f_name);
	f = fopen(str, io_read);
	if( !f ) {
		printf("-mSelection- WARNING: Failed to load list: \"%s\"", f_name);
		return mS_INVALID_LISTID3;
	}

	if(gListAmount3 >= mS_TOTAL_LISTS)
	{
		printf("-mSelection- WARNING: Reached maximum amount of lists, increase \"mS_TOTAL_LISTS\"", f_name);
		return mS_INVALID_LISTID3;
	}
	new tmp_ItemAmount = gItemAmount3;


	new line[128], idxx;
	while(fread(f,line,sizeof(line),false))
	{
		if(tmp_ItemAmount >= mS_TOTAL_ITEMS)
		{
			printf("-mSelection- WARNING: Reached maximum amount of items, increase \"mS_TOTAL_ITEMS\"", f_name);
			break;
		}
		idxx = 0;
		if(!line[0]) continue;
		new mID = strval( mS_strtok3(line,idxx) );
		if(0 <= mID < 20000)
		{
			gItemList3[tmp_ItemAmount][mS_ITEM_MODEL] = mID;

			new tmp_mS_strtok3[20];
			new Float:mRotation[3], Float:mZoom = 1.0;
			new bool:useRotation = false;

			tmp_mS_strtok3 = mS_strtok3(line,idxx);
			if(tmp_mS_strtok3[0]) {
				useRotation = true;
				mRotation[0] = floatstr(tmp_mS_strtok3);
			}
			tmp_mS_strtok3 = mS_strtok3(line,idxx);
			if(tmp_mS_strtok3[0]) {
				useRotation = true;
				mRotation[1] = floatstr(tmp_mS_strtok3);
			}
			tmp_mS_strtok3 = mS_strtok3(line,idxx);
			if(tmp_mS_strtok3[0]) {
				useRotation = true;
				mRotation[2] = floatstr(tmp_mS_strtok3);
			}
			tmp_mS_strtok3 = mS_strtok3(line,idxx);
			if(tmp_mS_strtok3[0]) {
				useRotation = true;
				mZoom = floatstr(tmp_mS_strtok3);
			}
			if(useRotation)
			{
				new bool:foundRotZoom = false;
				for(new i=0; i < gRotZoom3Amount; i++)
				{
					if(gRotZoom3[i][0] == mRotation[0] && gRotZoom3[i][1] == mRotation[1] && gRotZoom3[i][2] == mRotation[2] && gRotZoom3[i][3] == mZoom)
					{
						foundRotZoom = true;
						gItemList3[tmp_ItemAmount][mS_ITEM_ROT_ZOOM_ID] = i;
						break;
					}
				}
				if(gRotZoom3Amount < mS_TOTAL_ROT_ZOOM)
				{
					if(!foundRotZoom)
					{
						gRotZoom3[gRotZoom3Amount][0] = mRotation[0];
						gRotZoom3[gRotZoom3Amount][1] = mRotation[1];
						gRotZoom3[gRotZoom3Amount][2] = mRotation[2];
						gRotZoom3[gRotZoom3Amount][3] = mZoom;
						gItemList3[tmp_ItemAmount][mS_ITEM_ROT_ZOOM_ID] = gRotZoom3Amount;
						gRotZoom3Amount++;
					}
				}
				else print("-mSelection- WARNING: Not able to save rotation/zoom information. Reached maximum rotation/zoom information count. Increase '#define mS_TOTAL_ROT_ZOOM' to fix the issue");
			}
			else gItemList3[tmp_ItemAmount][mS_ITEM_ROT_ZOOM_ID] = -1;
			tmp_ItemAmount++;
		}
	}
	if(tmp_ItemAmount > gItemAmount3)
	{
		gLists3[gListAmount3][mS_LIST_START] = gItemAmount3;
		gItemAmount3 = tmp_ItemAmount;
		gLists3[gListAmount3][mS_LIST_END] = (gItemAmount3-1);

		gListAmount3++;
		return (gListAmount3-1);
	}
	printf("-mSelection- WARNING: No Items found in file: %s", f_name);
	return mS_INVALID_LISTID3;
}
stock mS_strtok3(const string[], &index)
{
	new length = strlen(string);
	while ((index < length) && (string[index] <= ' '))
	{
		index++;
	}

	new offset = index;
	new result[20];
	while ((index < length) && (string[index] > ' ') && ((index - offset) < (sizeof(result) - 1)))
	{
		result[index - offset] = string[index];
		index++;
	}
	result[index - offset] = EOS;
	return result;
}
