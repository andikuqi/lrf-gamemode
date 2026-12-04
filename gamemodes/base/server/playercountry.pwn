#include <YSI/y_hooks>
#include <a_http>


forward OnLookupComplete(playerid, country[], region[], city[]);

#if !defined MAX_COUNTRY_NAME
	#define MAX_COUNTRY_NAME    (32)
#endif

enum e_LookupData {
	// Packed string containing the name of the country.
	e_LookupCountry[MAX_COUNTRY_NAME char],
	
	// Packed string containing the name of the region.
	e_LookupRegion[MAX_COUNTRY_NAME char],

	// Packed string containing the name of the city.
	e_LookupCity[MAX_COUNTRY_NAME char]
};

static
	g_asLookupData[MAX_PLAYERS][e_LookupData]
;

hook OnPlayerConnect(playerid)
{
	new
	    string[64]
	;
		
    strpack(g_asLookupData[playerid][e_LookupCountry], "Unknown", MAX_COUNTRY_NAME char);
    strpack(g_asLookupData[playerid][e_LookupRegion], "Unknown", MAX_COUNTRY_NAME char);
    strpack(g_asLookupData[playerid][e_LookupCity], "Unknown", MAX_COUNTRY_NAME char);

	GetPlayerIp(playerid, string, sizeof(string));

	if (!IsPlayerNPC(playerid) && strcmp(string, "127.0.0.1") != 0)
	{
	    // Insert the domain at the beginning of the IP.
		strins(string, "www.ip-api.com/csv/", 0);
		
		// Send the lookup request.
		HTTP(playerid, HTTP_GET, string, "", "HTTP_OnLookupResponse");
		
	}

}
stock split(const strsrc[], strdest[][], delimiter)
{
    new i, li;
    new aNum;
    new len;
    while(i <= strlen(strsrc))
    {
        if(strsrc[i] == delimiter || i == strlen(strsrc))
        {
            len = strmid(strdest[aNum], strsrc, li, i, 128);
            strdest[aNum][len] = 0;
            li = i+1;
            aNum++;
        }
        i++;
    }
    return 1;
}
forward HTTP_OnLookupResponse(index, response, data[]);
public HTTP_OnLookupResponse(index, response, data[])
{

	if (!IsPlayerConnected(index))
	{
		return 0;
	}
	else if (response == 200)
	{
		new dest[24][128];
		split(data,dest,',');
	    //CallLocalFunction("OnLookupComplete", "dsss", index, dest[0][1], dest[0][4], dest[0][10]);

	    // Pack the data for later use.
	    strpack(g_asLookupData[index][e_LookupCountry], dest[1], MAX_COUNTRY_NAME char);
	    strpack(g_asLookupData[index][e_LookupRegion], dest[5], MAX_COUNTRY_NAME char);
	    strpack(g_asLookupData[index][e_LookupCity], dest[10], MAX_COUNTRY_NAME char);
			
		
	}
	return 0;
}

// The column, and the load. One small query at login rather than widening the
// big account SELECT, which is a long comma-separated string that has broken
// before when something was added to the middle of it.
stock Ctry_Install()
{
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN country_shown VARCHAR(43) NOT NULL DEFAULT ''", false);
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN isp_shown VARCHAR(64) NOT NULL DEFAULT ''", false);
    return 1;
}

stock Ctry_OnLogin(playerid)
{
    new q[160];

    DeletePVar(playerid, "CountryShown");
    DeletePVar(playerid, "IspShown");

    if(pRegID[playerid] < 1) return 0;

    format(q, sizeof(q), "SELECT country_shown, isp_shown FROM players WHERE reg_id=%d LIMIT 1", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() < 1) return 0;

    new shown[44];

    shown[0] = EOS;
    cache_get_field_content(0, "country_shown", shown, g_SQL_handle, sizeof(shown));

    if(shown[0] != EOS) SetPVarString(playerid, "CountryShown", shown);

    new isp[65];

    isp[0] = EOS;
    cache_get_field_content(0, "isp_shown", isp, g_SQL_handle, sizeof(isp));

    if(isp[0] != EOS) SetPVarString(playerid, "IspShown", isp);

    return 1;
}

// Founder only. The shown country and nothing else -- the address and every
// record built on it stay exactly as they are.
CMD:setcountry(playerid, params[])
{
    if(pAdmin[playerid] != 10) return Error(playerid, "You are not authorized to use this command!");

    new target, name[44], isp[65];

    if(sscanf(params, "us[44]S()[65]", target, name, isp))
        return Usage(playerid, "/setcountry <ID/Name> <country or off> [isp]");

    if(target == INVALID_PLAYER_ID) return Error(playerid, "Player not connected!");
    if(pRegID[target] < 1) return Error(playerid, "That player is not registered.");

    new q[200], t[160];

    if(!strcmp(name, "off", true))
    {
        DeletePVar(target, "CountryShown");
        DeletePVar(target, "IspShown");

        mysql_format(g_SQL_handle, q, sizeof(q),
            "UPDATE players SET country_shown='', isp_shown='' WHERE reg_id=%d", pRegID[target]);
        MySQL_updateQuery(q);

        format(t, sizeof(t), ""RED_E"Server: "GREY_E"%s is shown by their real location again.", pName[target]);
        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    SetPVarString(target, "CountryShown", name);

    // A chosen country beside a real provider is worse than neither: the two
    // together say where he actually is.
    if(isp[0] != EOS)
    {
        SetPVarString(target, "IspShown", isp);

        mysql_format(g_SQL_handle, q, sizeof(q),
            "UPDATE players SET country_shown='%e', isp_shown='%e' WHERE reg_id=%d", name, isp, pRegID[target]);
    }
    else
    {
        mysql_format(g_SQL_handle, q, sizeof(q),
            "UPDATE players SET country_shown='%e' WHERE reg_id=%d", name, pRegID[target]);
    }

    MySQL_updateQuery(q);

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"%s is now shown as "WHITE_E"%s"GREY_E"%s.",
        pName[target], name, (isp[0] != EOS) ? (" with a chosen ISP") : (""));
    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[COUNTRY] %s(%d) set %s shown as %s", pName[playerid], playerid, pName[target], name);
    return 1;
}

stock GetPlayerCountry(playerid, country[], size = sizeof(country))
{
	// A country chosen for him comes first. Asked here rather than at each of
	// the screens that show one, so every screen honours it -- including the
	// ones written next year.
	if(IsPlayerConnected(playerid) && GetPVarType(playerid, "CountryShown") == PLAYER_VARTYPE_STRING)
	{
		new shown[44];

		GetPVarString(playerid, "CountryShown", shown, sizeof(shown));

		if(shown[0] != EOS)
		{
			strunpack(country, shown, size);
			format(country, size, "%s", shown);
			return 1;
		}
	}

	if (IsPlayerConnected(playerid))
		return strunpack(country, g_asLookupData[playerid][e_LookupCountry], size);

	else
	    strunpack(country, !"Unknown", size);

	return 0;
}

stock GetPlayerRegion(playerid, region[], size = sizeof(region))
{
	if (IsPlayerConnected(playerid))
		return strunpack(region, g_asLookupData[playerid][e_LookupRegion], size);

	else
	    strunpack(region, !"Unknown", size);
	    
	return 0;
}

// The ISP line in /ipinfo is drawn from this one, so the override is asked
// about here for the same reason it is asked about in GetPlayerCountry.
stock GetPlayerCity(playerid, city[], size = sizeof(city))
{
	if (IsPlayerConnected(playerid))
		return strunpack(city, g_asLookupData[playerid][e_LookupCity], size);

	else
	    strunpack(city, !"Unknown", size);
	    
	return 0;
}

