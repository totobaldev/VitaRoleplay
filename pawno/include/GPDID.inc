/************************************************************
 * GetPlayerDialogID(playerid) With Anti-Dialog Hack! V2.1	*
 * Credits: wups			  								*
 ************************************************************/

// include
#include <a_samp>


// defines
#if defined _GPDID
	#endinput
#endif
#define _GPDID

#if !defined isnull // credits Y_Less
	#define isnull(%1) \
		((!(%1[0])) || (((%1[0]) == '\1') && (!(%1[1]))))
#endif
// The main function:
#define GPDID GetPlayerDialogID
#define GetPlayerDialogID(%0) (GetPVarInt(%0,"P_DIALOGID"))

// variables

static
	bool:GPD_ODR;

#define _INC_CENTER_DIALOG // For other includes


static const stock letters[ ] [ ] = 
{
	// Uppercase
	{ 'A' , 12},
	{ 'B' , 11}, 
	{ 'C' , 11},  
	{ 'D' , 11},  
	{ 'E' , 10},  
	{ 'F' ,  9},  
	{ 'G' , 12},  
	{ 'H' , 11},  
	{ 'I' ,  4},  
	{ 'J' ,  9},  
	{ 'K' , 12}, 
	{ 'L' ,  9}, 
	{ 'M' , 13},  
	{ 'N' , 11},  
	{ 'O' , 12},  
	{ 'P' , 10},  
	{ 'Q' , 12},  
	{ 'R' , 12},  
	{ 'S' , 10},  
	{ 'T' , 10},  
	{ 'U' , 11},  
	{ 'V' , 11},  
	{ 'W' , 15},  
 	{ 'X' , 12},  
	{ 'Y' , 12},  
	{ 'Z' , 10}, 

	// Lowercase
	{ 'a' ,  9}, 
	{ 'b' ,  9}, 
	{ 'c' ,  8}, 
	{ 'd' ,  9}, 
	{ 'e' ,  9}, 
	{ 'f' ,  8}, 
	{ 'g' ,  9}, 
	{ 'h' ,  9}, 
	{ 'i' ,  4}, 
	{ 'j' ,  5}, 
	{ 'k' ,  9}, 
	{ 'l' ,  4}, 
	{ 'm' , 12}, 
	{ 'n' ,  9}, 
	{ 'o' ,  9}, 
	{ 'p' ,  9}, 
	{ 'q' ,  9}, 
	{ 'r' ,  7}, 
	{ 's' ,  8}, 
	{ 't' ,  7}, 
	{ 'u' ,  9}, 
	{ 'v' , 11}, 
	{ 'w' , 13}, 
	{ 'x' , 11}, 
	{ 'y' ,  9}, 
	{ 'z' ,  8},

	// Numbers
	{ '1' ,  7},
	{ '2' ,  9},
	{ '3' ,  9},
	{ '4' ,  9},
	{ '5' ,  9},
	{ '6' ,  9},
	{ '7' ,  9},
	{ '8' ,  9},
	{ '9' ,  9},
	{ '0' ,  9},

	// Special characters
	{ '!' ,  4},
	{ '"' ,  8}, 
	{ '$' ,  9}, 
	{ '%' , 14}, 
	{ '&' , 12}, 
	{ '/' ,  6}, 
	{ '(' ,  6}, 
	{ ')' ,  6}, 
	{ '=' , 10}, 
	{ '?' , 10}, 
	{ '+' , 10}, 
	{ '\'',  4}, 
	{ '[' ,  6}, 
	{ ']' ,  6}, 
	{ '-' ,  6}, 
	{ '.' ,  4}, 
	{ ',' ,  4},
	{ '|' ,  4},
	{ '_' , 10},
	{ '#' ,  9},
	{ '^' , 10},
	{ '~' , 10},
	{ ' ' ,  3}
};

#define MAX_LINES 	(100)


// forwards
// forward OnPlayerDialogChange(playerid,lastdialog,newdialog);
// I don't think this is needed.

// Functions

// ShowPlayerDialog
stock GPD_ShowPlayerDialog(playerid,dialogid,style,caption[],info[],button1[],button2[])
{
	#if defined _ALS_ShowPlayerDialog
	#undef ShowPlayerDialog
#else
	#define _ALS_ShowPlayerDialog
#endif


	SetPVarInt(playerid,"P_DIALOGID",dialogid);
	return ShowPlayerDialog(playerid,dialogid,style,caption,info,button1,button2);
}

#define ShowPlayerDialog GPD_ShowPlayerDialog



// OnPlayerKeyStateChange
public OnDialogResponse(playerid,dialogid,response,listitem,inputtext[])
{
	dialogid=GetPVarInt(playerid,"P_DIALOGID");
	SetPVarInt(playerid,"P_DIALOGID",-1);
	return (GPD_ODR)?CallLocalFunction("GPD_OnDialogResponse","iiiis",playerid,dialogid,response,listitem,(((isnull(inputtext)) ? ("\1\0"):(inputtext)))):0;
}
#if defined _ALS_OnDialogResponse
	#undef OnDialogResponse
#else
	#define _ALS_OnDialogResponse
#endif
#define OnDialogResponse GPD_OnDialogResponse
forward GPD_OnDialogResponse(playerid,dialogid,response,listitem,inputtext[]);


#if !defined FILTERSCRIPT
	// OnGameModeInit
	public OnGameModeInit()
	{
		GPD_ODR = (funcidx("GPD_OnDialogResponse") != -1);
		return (funcidx("GPD_OnGameModeInit") != -1)?CallLocalFunction("GPD_OnGameModeInit",""):1;
	}
	#if defined _ALS_OnGameModeInit
		#undef OnGameModeInit
	#else
		#define _ALS_OnGameModeInit
	#endif
	#define OnGameModeInit GPD_OnGameModeInit
	forward GPD_OnGameModeInit();
#else
	// OnFilterScriptInit
	public OnFilterScriptInit()
	{
		GPD_ODR = (funcidx("GPD_OnDialogResponse") != -1);
		return (funcidx("GPD_OnFilterScriptInit") != -1)?CallLocalFunction("GPD_OnFilterScriptInit",""):1;
	}
	#if defined _ALS_OnFilterScriptInit
		#undef OnFilterScriptInit
	#else
		#define _ALS_OnFilterScriptInit
	#endif
	#define OnFilterScriptInit GPD_OnFilterScriptInit
	forward GPD_OnFilterScriptInit();
#endif


// The end.
