//
//
//			FUNCIONES UTILES - RECOPILADO POR GROVE4L
//
// 			Fuentes:
// 			-------
//          		- PawnoScripting.com
//          		- forum.sa-mp.com
//          		- snoob-community.wikispaces.com
//          		- Otros GameModes


// 			Creadores:
// 			---------
//          		  - GROVE4L
//          		  - MrDeath537
//          		  - Zamaroth
//          		  - Gantzyo
//          		  - _Epsilon_
//          		  - snoob
//          		  - Donya
//          		  - Flávio Toribio
//          		  - RyDeR`
//          		  - Otros



/* 		[--] LISTA DE FUNCIONES [--]	*/



/*
NombreEx(playerid)
Limpiar(playerid,lineas)
JugadoresCerca(jugador,jugadorcerca,Rango = 5)
Crash(playerid)
MandarMe(playerid,Mensaje[128],Color = 0xC2A2DAAA, Rango = 20)
EstaNadando(playerid)
EsNumero(snumeral[])
TieneTag(playerid,TagStr[])
IsPlayerInRangeOfObject(playerid, objeto, rango)
ObtenerMasVida(playa1,playa2)
DetectarSpam(SPAM[])
SetPlayerMoney(playerid, CDinero)
HasName(playerid,name[])
EsUnAvion(modelo)
EsUnHelicoptero(modelo)
EsUnBarco(modelo)
OnlinePlayers()
GetVehicleSpeed(vehicleid, speed)
SetVehicleSpeed(vehicleid, speed)
ConvertirVelocidad(Float:X, Float:Y, Float:Z)
SEGUNDOS(numero) (numero * 1000)
MINUTOS(numero) (numero * 60000)
HORAS(numero) (numero * 3600000)
GetClosestVehicle(playerid, Float: distancia)
RGBA(Rojo, Verde, Azul, Trans)
GetClosestPlayer(except,Float: radius = 99999.9999)
GetAllHere(playerid)
getdist(Float:x1,Float:y1,Float:x2,Float:y2)
GetPosFaInFrontOfPlayer(playerid, Float:OffDist, &Float:Pxx, &Float:Pyy, &Float:Pzz, &Float:Fa)
GetHighestNumber(...)
hexstr(string[])
IsPointInPolygon(Float: point_X, Float: point_Y, { Float, _ }: ...)
GetVehicleSize(modelID, Float: size_X, Float: size_Y, Float: size_Z)
GetXYInFrontOfPlayer(playerid, Float:x, Float:y, Float:distance)
RandomEx(min, max)
Encrypt(string[])
*/

#include <a_samp>

//////////////////////////////////////////////
// CREADOS POR GROVE4L

stock NombreEx(playerid)
{
    new string[24];
    GetPlayerName(playerid,string,24);
    new str[24];
    strmid(str,string,0,strlen(string),24);
    for(new i = 0; i < MAX_PLAYER_NAME; i++)
    {
        if (str[i] == '_') str[i] = ' ';
    }
    return str;
}

stock Limpiar(playerid,lineas)
{
	if(IsPlayerConnected(playerid))
	{
		for(new l = 0; l < lineas; l++)
		{
			SendClientMessage(playerid, -1," ");
		}
	}
}

stock JugadoresCerca(jugador,jugadorcerca,Rango = 5)
{
	static Float:PJC[3];
	GetPlayerPos(jugadorcerca,PJC[0],PJC[1],PJC[2]);
	if(IsPlayerInRangeOfPoint(jugador,Rango,PJC[0],PJC[1],PJC[2])) return 1;
	return 0;
}

stock Crash(playerid) return GameTextForPlayer(playerid,"~g~~Crash!",1000,3);

stock MandarMe(playerid,Mensaje[128],Color = 0xC2A2DAAA, Rango = 20)
{
	static Float:PME[3];
    GetPlayerPos(playerid, PME[0],PME[1],PME[2]);
	for(new i = 0; i < GetMaxPlayers(); i ++)
	{
	    if(IsPlayerConnected(i))
	    {
		    if(IsPlayerInRangeOfPoint(i,Rango,PME[0],PME[1],PME[2]))
		    {
		        if(GetPlayerInterior(i) == GetPlayerInterior(playerid))
		        {
		            SendClientMessage(i,Color,Mensaje);
		        }
		    }
		}
	}
}

stock EstaNadando(playerid)
{
	new anim = GetPlayerAnimationIndex(playerid);
	if (((anim >=  1538) && (anim <= 1542)) || (anim == 1544) || (anim == 1250) || (anim == 1062)) return 1;
	return 0;
}

stock EsNumero(snumeral[])
{
	for(new n = 0; n < strlen(snumeral); n++)
	{
		if(snumeral[n] == '1' || snumeral[n] == '2' || snumeral[n] ==  '3' || snumeral[n] ==  '4' || snumeral[n] ==  '5' || snumeral[n] ==  '6' || snumeral[n] ==  '7' || snumeral[n] ==  '8' || snumeral[n] ==  '9' || snumeral[n] ==  '0') return 1;
	}
	return 0;
}

stock TieneTag(playerid,TagStr[])
{
    new string[MAX_PLAYER_NAME];
    GetPlayerName(playerid,string,MAX_PLAYER_NAME);
    if(strfind(string, TagStr, true) != -1) return 1;
    return 0;
}

stock IsPlayerInRangeOfObject(playerid, objeto, rango)
{
    new Float:PO[3];
    GetObjectPos(objeto,PO[0],PO[1],PO[2]);
    if(IsPlayerInRangeOfPoint(playerid, rango, PO[0],PO[1],PO[2])) return 1;
    return 0;
}

stock ObtenerMasVida(playa1,playa2)
{
    new Float:VidaJ[2];
	VidaJ[0] = GetPlayerHealth(playa1);
    VidaJ[1] = GetPlayerHealth(playa2);
    if(VidaJ[0] > VidaJ[1])
    {
        return playa1;
	}
	if(VidaJ[0] < VidaJ[1])
	{
        return playa2;
	}
	if(VidaJ[0] == VidaJ[1])
	{
        if(playa1 > playa2)
        {
            return playa1;
		}
		else
		{
            return playa2;
		}
	}
}

stock DetectarSpam(SPAM[])
{
    new SSPAM;
    new CUENTAP,CUENTAN,CUENTAW,CUENTADP,CUENTAGB;
	for(SSPAM = 0; SSPAM < strlen(SPAM); SSPAM ++)
	{
	    if(SPAM[SSPAM] == '.') CUENTAP ++;
	    if(SPAM[SSPAM] == '0' || SPAM[SSPAM] == '1' || SPAM[SSPAM] == '2' || SPAM[SSPAM] == '3' || SPAM[SSPAM] == '4' || SPAM[SSPAM] == '5' || SPAM[SSPAM] == '6' || SPAM[SSPAM] == '7' || SPAM[SSPAM] == '8' || SPAM[SSPAM] == '9') CUENTAN ++; //Cuenta los Numeros
	    if(SPAM[SSPAM] == 'w' || SPAM[SSPAM] == 'W') CUENTAW ++;
	    if(SPAM[SSPAM] == ':') CUENTADP ++;
	    if(SPAM[SSPAM] == '_') CUENTAGB ++;
	}
 	if(CUENTAP >= 3 && CUENTAN >= 4) return 1;
 	if(CUENTAW >= 3) return 1;
 	if(CUENTAN >= 3) return 1;
 	if(CUENTAGB >= 2 && CUENTAN >= 3) return 1;
 	if(strfind(SPAM, ".com", true) != -1 || strfind(SPAM, ".com.ar", true) != -1 || strfind(SPAM, ".org", true) != -1 || strfind(SPAM, ".net", true) != -1 || strfind(SPAM, ".es", true) != -1 || strfind(SPAM, ".tk", true) != -1) return 1;
 	if(CUENTADP >= 1 && CUENTAN >= 4) return 1;
 	return 0;
}

stock SetPlayerMoney(playerid, CDinero)
{
	ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, CDinero);
}

//////////////////////////////////////////////
// CREADOS POR MrDeath537

stock GetVehicleSpeed(vehicleid, speed)
{
    new Float:X, Float:Y, Float:Z;
    GetVehicleVelocity(vehicleid, X, Y, Z);
    speed = ConvertirVelocidad(X, Y, Z);
}

stock SetVehicleSpeed(vehicleid, speed)
{
    new Float:X, Float:Y, Float:Z, velocidad, Float:mediaX, Float:mediaY;
    GetVehicleVelocity(vehicleid, X, Y, Z);
    GetVehicleSpeed(vehicleid, velocidad);
    mediaX = (velocidad / X);
    mediaY = (velocidad / Y);
    SetVehicleVelocity(vehicleid, (speed / mediaX), (speed / mediaY), Z);
}

stock ConvertirVelocidad(Float:X, Float:Y, Float:Z)
{
    new speed = floatround((floatmul(floatsqroot(floatpower(X, 2.0) + floatpower(Y, 2.0) + floatpower(Z, 2.0)), 100.0) / 0.4463), floatround_floor);
    return speed;
}

stock SEGUNDOS(numero) (numero * 1000)
stock MINUTOS(numero) (numero * 60000)
stock HORAS(numero) (numero * 3600000)

stock GetClosestVehicle(playerid, Float: distancia)
{
	new
		Float: fVeh[3],
		Float: fPos[3],
		iPos,
		iClosest = -1,
		Float: fClosest = 99999,
		Float: fDist
		;
	GetPlayerPos(playerid, fPos[0], fPos[1], fPos[2]);
	for( ; iPos < MAX_VEHICLES; iPos ++)
	{
		GetVehiclePos(iPos, fVeh[0], fVeh[1], fVeh[2]);
		if(IsPlayerInRangeOfPoint(playerid, distancia, fVeh[0], fVeh[1], fVeh[2]))
		{
			fDist = floatsqroot(floatpower(fVeh[0] - fPos[0], 2) + floatpower(fVeh[1] - fPos[1], 2) + floatpower(fVeh[2] - fPos[2], 2));
			if (fDist < fClosest)
			{
				fClosest = fDist;
				iClosest = iPos;
			}
		}
	}
	return iClosest;
	}

//////////////////////////////////////////////
// CREADOS POR Zamaroth

stock RGBA(Rojo, Verde, Azul, Trans) return (Rojo * 16777216) + (Verde * 65536) + (Azul * 256) + Trans;


//////////////////////////////////////////////
// CREADOS POR Gantzyo

stock HasName(playerid,name[])
{
	new 123_name[24];
	GetPlayerName(playerid,123_name,24);
	if(!strcmp(123_name, name))return 1;
	return 0;
}

stock EsUnAvion(modelo)
{
	if(modelo==520||modelo==476||modelo==593||modelo==553||modelo==513||modelo==512||modelo==577||modelo==592||modelo==511||modelo==539||modelo==464||modelo==460||modelo==519) return 1;
	return 0;
}
stock EsUnHelicoptero(modelo)
{
	if(modelo==548||modelo==425||modelo==417||modelo==487||modelo==497||modelo==563||modelo==501||modelo==465||modelo==447||modelo==469||modelo==488) return 1;
	return 0;
}
stock EsUnBarco(modelo)
{
	if(modelo==472||modelo==473||modelo==493||modelo==595||modelo==484||modelo==430||modelo==453||modelo==452||modelo==446||modelo==454) return 1;
	return 0;
}
stock OnlinePlayers()
{
	new a;
	for(new i=0;i<MAX_PLAYERS;i++)
	{
		if(IsPlayerConnected(i)) a++;
	}
	return a;
}


//////////////////////////////////////////////
// CREADOS POR _Epsilon_

stock GetClosestPlayer(except,Float: radius = 99999.9999)
{
    new Float:dis[2],e[2];
    e[0] = INVALID_PLAYER_ID;
    dis[0] = radius;
    for (e[1]=0;e[1]<MAX_PLAYERS;e[1]++)
        if(IsPlayerConnected(e[1]) && e[1] != except)
            dis[1] = floatsqroot(floatpower(floatabs(floatsub(GetPos(e[1],1),GetPos(except,1))),2)+floatpower(floatabs(floatsub(GetPos(e[1],2),GetPos(except,2))),2)+floatpower(floatabs(floatsub(GetPos(e[1],3),GetPos(except,3))),2));
            if(dis[1]< dis[0])
            {
                dis[0] = dis[1];
                e[0] = e[1];
            }
    return e[0];
}
//////////////////////////////////////////////
// CREADOS POR snoob

stock GetAllHere(playerid)
{
    new Float:Dpos[4];
    GetPlayerPos(playerid, Dpos[0], Dpos[1], Dpos[2]);
    new Dtotal;
    for (new i = 0; i<MAX_PLAYERS; i++) if(IsPlayerConnected(i)) Dtotal++;
    new Float:Dangle = floatdiv(360.0, Dtotal);

    new Dtick;
    new Dint = GetPlayerInterior(playerid);
    for (new i = 0; i<MAX_PLAYERS; i++)
    {

        if(i == playerid) continue;
        if(IsPlayerConnected(i))
        {
            TogglePlayerControllable(i, false);
            new Float:opp = (Dtick) ? (-Dpos[3]) : (Dpos[3]);
            SetPlayerPos(i,
                Dpos[0]+4.5*floatsin(opp,degrees),
                Dpos[1]+4.5*floatcos(opp,degrees),
                Dpos[2]);
            SetPlayerInterior(playerid, Dint);
            SetPlayerFacingAngle(i, floatsub(360.0, Dangle));

            SetPlayerCameraPos(i,
                Dpos[0]+7.5*floatsin(opp,degrees),
                Dpos[1]+7.5*floatcos(opp,degrees),
                Dpos[2]+5);

            SetPlayerCameraLookAt(i, Dpos[0], Dpos[1], Dpos[2]);

            Dpos[3] += Dangle;

            if(Dtick) Dtick = 0;
            else Dtick++;
        }

    }
	SetTimer("FreeThemAll",5000,0);
    return 1;
}
forward FreeThemAll();
public FreeThemAll()
{
    for (new i = 0; i<MAX_PLAYERS; i++)
    {
        if(IsPlayerConnected(i))
        {
            TogglePlayerControllable(i, true);
            SetCameraBehindPlayer(i);
        }
    }
    return 1;
}

stock getdist(Float:x1,Float:y1,Float:x2,Float:y2)
{
    new Float:xdist, Float:ydist, Float:distance; 

    if(x1 < x2) xdist = x1 - x2;
    else xdist = x2 - x1;
    if(y1 < y2) ydist = y1 - y2;
    else ydist = y2 - y1;
    distance = floatsqroot(floatpower(xdist,2.0) + floatpower(ydist,2.0));
    return distance ; 
}

stock GetPosFaInFrontOfPlayer(playerid, Float:OffDist, &Float:Pxx, &Float:Pyy, &Float:Pzz, &Float:Fa)
{
  if(!IsPlayerConnected(playerid)) return 0;
  new
	    Float:playerpos[3],
	    Float:FacingA;
  GetPlayerPos(playerid, playerpos[0], playerpos[1], playerpos[2]);
  GetPlayerFacingAngle(playerid, FacingA);
  Pxx = (playerpos[0] + OffDist * floatsin(-FacingA,degrees));
  Pyy = (playerpos[1] + OffDist * floatcos(-FacingA,degrees));
  Pzz = playerpos[2];
  Fa = (FacingA > 180) ? (FacingA - 180) : (FacingA + 180);
  return 1;
}

//////////////////////////////////////////////
// CREADOS POR Donya

stock GetHighestNumber(...)
{
    new c_Num = cellmin, numArgs = numargs();
    for(new i = 0; i < numArgs; i++)
        if(getarg(i) > c_Num) c_Num = getarg(i);
    return c_Num;
}

//////////////////////////////////////////////
// CREADOS POR Flávio Toribio

stock hexstr(string[])
{
	new ret, val, i;
	if(string[0] == '0' && (string[1] == 'x' || string[1] == 'X')) i = 2;
	while(string[i])
	{
		ret <<= 4;
		val = string[i++] - '0';
		if(val > 0x09) val -= 0x07;
		if(val > 0x0F) val -= 0x20;
		if(val < 0x01) continue;
		if(val < 0x10) ret += val;
	}
	return ret;
}

//////////////////////////////////////////////
// CREADOS POR RyDeR`

stock IsPointInPolygon(Float: point_X, Float: point_Y, { Float, _ }: ...)
{
	#define MAX_POINTS (32)

	new
		args_Total = numargs(),
		polygon_Sides = (args_Total - 2) / 2
		;
	if((args_Total - 2) & 0b1 || MAX_POINTS <= polygon_Sides || polygon_Sides < 3)
	return 0;

	new
		Float: polygon_Data[2][MAX_POINTS],
		cross_Total
		;
	#undef MAX_POINTS

	for(new i = 2, j; i < args_Total; i += 2, ++j)
	{
		polygon_Data[0][j] = Float: getarg(i);
		polygon_Data[1][j] = Float: getarg(i + 1);
	}
	for(new i, j = polygon_Sides - 1; i < polygon_Sides; j = i, ++i)
	{
		if(polygon_Data[1][i] < point_Y && polygon_Data[1][j] >= point_Y || polygon_Data[1][j] < point_Y && polygon_Data[1][i] >= point_Y)
		{
			if(polygon_Data[0][i] + (point_Y - polygon_Data[1][i]) / (polygon_Data[1][j] - polygon_Data[1][i]) * (polygon_Data[0][j] - polygon_Data[0][i]) < point_X)
			{
				cross_Total++;
			}
		}
	}
	return cross_Total & 0b1;
}

stock GetVehicleSize(modelID, Float: size_X, Float: size_Y, Float: size_Z)
{
    static const
        Float: sizeData[212][3] =
        {
            { 2.32, 5.11, 1.63 }, { 2.56, 5.82, 1.71 }, { 2.41, 5.80, 1.52 }, { 3.15, 9.22, 4.17 },
            { 2.20, 5.80, 1.84 }, { 2.34, 6.00, 1.49 }, { 5.26, 11.59, 4.42 }, { 2.84, 8.96, 2.70 },
            { 3.11, 10.68, 3.91 }, { 2.36, 8.18, 1.52 }, { 2.25, 5.01, 1.79 }, { 2.39, 5.78, 1.37 },
            { 2.45, 7.30, 1.38 }, { 2.27, 5.88, 2.23 }, { 2.51, 7.07, 4.59 }, { 2.31, 5.51, 1.13 },
            { 2.73, 8.01, 3.40 }, { 5.44, 23.27, 6.61 }, { 2.56, 5.67, 2.14 }, { 2.40, 6.21, 1.40 },
            { 2.41, 5.90, 1.76 }, { 2.25, 6.38, 1.37 }, { 2.26, 5.38, 1.54 }, { 2.31, 4.84, 4.90 },
            { 2.46, 3.85, 1.77 }, { 5.15, 18.62, 5.19 }, { 2.41, 5.90, 1.76 }, { 2.64, 8.19, 3.23 },
            { 2.73, 6.28, 3.48 }, { 2.21, 5.17, 1.27 }, { 4.76, 16.89, 5.92 }, { 3.00, 12.21, 4.42 },
            { 4.30, 9.17, 3.88 }, { 3.40, 10.00, 4.86 }, { 2.28, 4.57, 1.72 }, { 3.16, 13.52, 4.76 },
            { 2.27, 5.51, 1.72 }, { 3.03, 11.76, 4.01 }, { 2.41, 5.82, 1.72 }, { 2.22, 5.28, 1.47 },
            { 2.30, 5.55, 2.75 }, { 0.87, 1.40, 1.01 }, { 2.60, 6.67, 1.75 }, { 4.15, 20.04, 4.42 },
            { 3.66, 6.01, 3.28 }, { 2.29, 5.86, 1.75 }, { 4.76, 17.02, 4.30 }, { 2.42, 14.80, 3.15 },
            { 0.70, 2.19, 1.62 }, { 3.02, 9.02, 4.98 }, { 3.06, 13.51, 3.72 }, { 2.31, 5.46, 1.22 },
            { 3.60, 14.56, 3.28 }, { 5.13, 13.77, 9.28 }, { 6.61, 19.04, 13.84 }, { 3.31, 9.69, 3.63 },
            { 3.23, 9.52, 4.98 }, { 1.83, 2.60, 2.72 }, { 2.41, 6.13, 1.47 }, { 2.29, 5.71, 2.23 },
            { 10.85, 13.55, 4.44 }, { 0.69, 2.46, 1.67 }, { 0.70, 2.19, 1.62 }, { 0.69, 2.42, 1.34 },
            { 1.58, 1.54, 1.14 }, { 0.87, 1.40, 1.01 }, { 2.52, 6.17, 1.64 }, { 2.52, 6.36, 1.66 },
            { 0.70, 2.23, 1.41 }, { 2.42, 14.80, 3.15 }, { 2.66, 5.48, 2.09 }, { 1.41, 2.00, 1.71 },
            { 2.67, 9.34, 4.86 }, { 2.90, 5.40, 2.22 }, { 2.43, 6.03, 1.69 }, { 2.45, 5.78, 1.48 },
            { 11.02, 11.28, 3.28 }, { 2.67, 5.92, 1.39 }, { 2.45, 5.57, 1.74 }, { 2.25, 6.15, 1.99 },
            { 2.26, 5.26, 1.41 }, { 0.70, 1.87, 1.32 }, { 2.33, 5.69, 1.87 }, { 2.04, 6.19, 2.10 },
            { 5.34, 26.20, 7.15 }, { 1.97, 4.07, 1.44 }, { 4.34, 7.84, 4.44 }, { 2.32, 15.03, 4.67 },
            { 2.32, 12.60, 4.65 }, { 2.53, 5.69, 2.14 }, { 2.92, 6.92, 2.14 }, { 2.30, 6.32, 1.28 },
            { 2.34, 6.17, 1.78 }, { 4.76, 17.82, 3.84 }, { 2.25, 6.48, 1.50 }, { 2.77, 5.44, 1.99 },
            { 2.27, 4.75, 1.78 }, { 2.32, 15.03, 4.65 }, { 2.90, 6.59, 4.28 }, { 2.64, 7.19, 3.75 },
            { 2.28, 5.01, 1.85 }, { 0.87, 1.40, 1.01 }, { 2.34, 5.96, 1.51 }, { 2.21, 6.13, 1.62 },
            { 2.52, 6.03, 1.64 }, { 2.53, 5.69, 2.14 }, { 2.25, 5.21, 1.16 }, { 2.56, 6.59, 1.62 },
            { 2.96, 8.05, 3.33 }, { 0.70, 1.89, 1.32 }, { 0.72, 1.74, 1.12 }, { 21.21, 21.19, 5.05 },
            { 11.15, 6.15, 2.99 }, { 8.69, 9.00, 2.23 }, { 3.19, 10.06, 3.05 }, { 3.54, 9.94, 3.42 },
            { 2.59, 6.23, 1.71 }, { 2.52, 6.32, 1.64 }, { 2.43, 6.00, 1.57 }, { 20.30, 19.29, 6.94 },
            { 8.75, 14.31, 2.16 }, { 0.69, 2.46, 1.67 }, { 0.69, 2.46, 1.67 }, { 0.69, 2.47, 1.67 },
            { 3.58, 8.84, 3.64 }, { 3.04, 6.46, 3.28 }, { 2.20, 5.40, 1.25 }, { 2.43, 5.71, 1.74 },
            { 2.54, 5.55, 2.14 }, { 2.38, 5.63, 1.86 }, { 1.58, 4.23, 2.68 }, { 1.96, 3.70, 1.66 },
            { 8.61, 11.39, 4.17 }, { 2.38, 5.42, 1.49 }, { 2.18, 6.26, 1.15 }, { 2.67, 5.48, 1.58 },
            { 2.46, 6.42, 1.29 }, { 3.32, 18.43, 5.19 }, { 3.26, 16.59, 4.94 }, { 2.50, 3.86, 2.55 },
            { 2.58, 6.07, 1.50 }, { 2.26, 4.94, 1.24 }, { 2.48, 6.40, 1.70 }, { 2.38, 5.73, 1.86 },
            { 2.80, 12.85, 3.89 }, { 2.19, 4.80, 1.69 }, { 2.56, 5.86, 1.66 }, { 2.49, 5.84, 1.76 },
            { 4.17, 24.42, 4.90 }, { 2.40, 5.53, 1.42 }, { 2.53, 5.88, 1.53 }, { 2.66, 6.71, 1.76 },
            { 2.65, 6.71, 3.55 }, { 28.73, 23.48, 7.38 }, { 2.68, 6.17, 2.08 }, { 2.00, 5.13, 1.41 },
            { 3.66, 6.36, 3.28 }, { 3.66, 6.26, 3.28 }, { 2.23, 5.25, 1.75 }, { 2.27, 5.48, 1.39 },
            { 2.31, 5.40, 1.62 }, { 2.50, 5.80, 1.78 }, { 2.25, 5.30, 1.50 }, { 3.39, 18.62, 4.71 },
            { 0.87, 1.40, 1.01 }, { 2.02, 4.82, 1.50 }, { 2.50, 6.46, 1.65 }, { 2.71, 6.63, 1.58 },
            { 2.71, 4.61, 1.41 }, { 3.25, 18.43, 5.03 }, { 3.47, 21.06, 5.19 }, { 1.57, 2.32, 1.58 },
            { 1.65, 2.34, 2.01 }, { 2.93, 7.38, 3.16 }, { 1.62, 3.84, 2.50 }, { 2.49, 5.82, 1.92 },
            { 2.42, 6.36, 1.85 }, { 62.49, 61.43, 34.95 }, { 3.15, 11.78, 2.77 }, { 2.47, 6.21, 2.55 },
            { 2.66, 5.76, 2.24 }, { 0.69, 2.46, 1.67 }, { 2.44, 7.21, 3.19 }, { 1.66, 3.66, 3.21 },
            { 3.54, 15.90, 3.40 }, { 2.44, 6.53, 2.05 }, { 0.69, 2.79, 1.96 }, { 2.60, 5.76, 1.45 },
            { 3.07, 8.61, 7.53 }, { 2.25, 5.09, 2.11 }, { 3.44, 18.39, 5.03 }, { 3.18, 13.63, 4.65 },
            { 44.45, 57.56, 18.43 }, { 12.59, 13.55, 3.56 }, { 0.50, 0.92, 0.30 }, { 2.84, 13.47, 2.21 },
            { 2.41, 5.90, 1.76 }, { 2.41, 5.90, 1.76 }, { 2.41, 5.78, 1.76 }, { 2.92, 6.15, 2.14 },
            { 2.40, 6.05, 1.55 }, { 3.07, 6.96, 3.82 }, { 2.31, 5.53, 1.28 }, { 2.64, 6.07, 1.42 },
            { 2.52, 6.17, 1.64 }, { 2.38, 5.73, 1.86 }, { 2.93, 3.38, 1.97 }, { 3.01, 3.25, 1.60 },
            { 1.45, 4.65, 6.36 }, { 2.90, 6.59, 4.21 }, { 2.48, 1.42, 1.62 }, { 2.13, 3.16, 1.83 }
        }
    ;
    if(400 <= modelID <= 611)
    {
        size_X = sizeData[modelID - 400][0];
        size_Y = sizeData[modelID - 400][1];
        size_Z = sizeData[modelID - 400][2];
        return 1;
    }
    return 0;
}

//////////////////////////////////////////////
////////// AUTOR DESCONOCIDO

stock GetXYInFrontOfPlayer(playerid, &Float:x, &Float:y, Float:distance)
{
	new Float:a;

	GetPlayerPos(playerid, x, y, a);
	GetPlayerFacingAngle(playerid, a);

	if (GetPlayerVehicleID(playerid)) {
	    GetVehicleZAngle(GetPlayerVehicleID(playerid), a);
	}

	x += (distance * floatsin(-a, degrees));
	y += (distance * floatcos(-a, degrees));
}

stock RandomEx(min, max)
{
    new randval = random(max - min) + min;
    return randval;
}

stock Encrypt(string[])
{
	for(new x=0; x < strlen(string); x++)
	{
		string[x] += (3^x) * (x % 15);
		if(string[x] > (0xff))
		{
			string[x] -= 256;
		}
	}
	return 1;
}