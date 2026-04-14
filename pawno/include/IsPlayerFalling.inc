// IsPlayerFalling.inc
//
// Author: Krusher
//
// sa-mp.com: http://forum.sa-mp.com/member.php?u=213574
// sa-mp.ro: https://www.sa-mp.ro/profile/19546-krusher/
// mail:	krusheradv@gmail.com		
// skype:	lparkedy@hotmail.com
// website: 
//
// you are allowed to edit this script
// you are not allowed to sell this script
//
// Please, don't remove the credits
// =======================================================================================
#if defined _IsPlayerFalling_included
	#endinput
#endif
#define _IsPlayerFalling_included


stock IsPlayerFalling(playerid)
{
	if(GetPlayerAnimationIndex(playerid) == 1195 || GetPlayerAnimationIndex(playerid) == 1197 || GetPlayerAnimationIndex(playerid) == 1133 || GetPlayerAnimationIndex(playerid) == 1130)
	{
		new Float:Z;
		GetPlayerVelocity(playerid, Z, Z, Z);
		if(Z != 0)
		{
			return 1;
		}
	}
	return 0;
}