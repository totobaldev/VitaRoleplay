#include <a_http>
#include <a_json>


#define Funcion:%1(%2) forward %1(%2); public %1(%2)

forward ResultadoProxy(playerid);

Funcion:ObtenerProxy(playerid) 
{
    if(!IsPlayerNPC(playerid))
    {
	    new string[60];
	    new s_ip[16];
	    GetPlayerIp(playerid, s_ip, 16);
		format(string, sizeof(string), "185.225.139.195/lookup.php?ip=%s",s_ip);
		HTTP(playerid, HTTP_GET, string, "", "RespuestaProxy");
	}
	return 1;
}

Funcion:RespuestaProxy(index, response_code, data[])
{
	if(index >= 0)
	{
		if(response_code == 200)
		{
            new JSONNode:response = json_parse_string(data), JSONArray:results, string[128];
		    results = json_get_array(response, "results");
            for(new i = 0; i < json_array_count(results); i++)
            {
                new JSONNode:node = json_array_at(results, i);

                json_get_string(node, t_Pais, sizeof(t_Pais), "country");
                json_get_string(node, PlayerInfo[playerid][pCiudad], sizeof(PlayerInfo[playerid][pCiudad]), "region");
                json_get_string(node, g_ISP[playerid], sizeof(g_ISP[playerid]), "i_provider");
                UsandoVPN[playerid] = json_get_int(node, "proxy");
               
            }
		}
	}
}
