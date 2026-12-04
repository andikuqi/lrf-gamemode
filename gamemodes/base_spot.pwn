// =============================================================================
//                      Places the whole server can go to
// =============================================================================
// /spos saves a spot for one man. This is the other half: a spot with a name
// that everybody shares, reached by typing the name.
//
// The name becomes the command. Stand somewhere, say /addspot ch1 Chill Spot 1,
// and from then on /ch1 takes anybody there and puts "Chill Spot 1" across
// their screen. Nothing has to be recompiled for the next one -- which is the
// whole point, because there is always a next one.
//
// It works by catching the command the dispatcher could not find. That is the
// only place a name invented at runtime can be answered, and it costs nothing:
// the lookup only runs on words that were about to be refused anyway.

#define SPOT_MAX            60
#define SPOT_STAFF_LEVEL    8
#define SPOT_FILE           "server_spots.txt"

new gSpotName[SPOT_MAX][24];        // what is typed, without the slash
new gSpotLabel[SPOT_MAX][48];       // what is shown on arrival
new Float:gSpotAt[SPOT_MAX][4];     // x, y, z, angle
new gSpotWorld[SPOT_MAX];
new gSpotInt[SPOT_MAX];
new gSpotN;

stock Spot_Find(const name[])
{
    for(new i = 0; i < gSpotN; i++)
        if(!strcmp(gSpotName[i], name, true)) return i;

    return -1;
}

stock Spot_Save()
{
    new File:f = fopen(SPOT_FILE, io_write), line[160];

    if(!f) return 0;

    for(new i = 0; i < gSpotN; i++)
    {
        // The label can hold spaces, so it goes last and takes the rest.
        format(line, sizeof(line), "%s %f %f %f %f %d %d %s\r\n",
            gSpotName[i], gSpotAt[i][0], gSpotAt[i][1], gSpotAt[i][2], gSpotAt[i][3],
            gSpotWorld[i], gSpotInt[i], gSpotLabel[i]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock Spot_Load()
{
    new File:f = fopen(SPOT_FILE, io_read), line[160];

    gSpotN = 0;

    if(!f) return 0;

    while(fread(f, line) && gSpotN < SPOT_MAX)
    {
        new nm[24], Float:x, Float:y, Float:z, Float:a, w, it, lb[48];

        if(sscanf(line, "s[24]ffffdds[48]", nm, x, y, z, a, w, it, lb)) continue;

        format(gSpotName[gSpotN], 24, "%s", nm);
        format(gSpotLabel[gSpotN], 48, "%s", lb);

        gSpotAt[gSpotN][0] = x;
        gSpotAt[gSpotN][1] = y;
        gSpotAt[gSpotN][2] = z;
        gSpotAt[gSpotN][3] = a;
        gSpotWorld[gSpotN] = w;
        gSpotInt[gSpotN] = it;

        gSpotN++;
    }

    fclose(f);

    printf("[SPOT] %d places loaded.", gSpotN);
    return gSpotN;
}

// -----------------------------------------------------------------------------

// Called from the unknown-command path with the word that was typed, minus the
// slash. Returns 1 if it was a place, and the caller says nothing further.
stock Spot_Try(playerid, const word[])
{
    new i = Spot_Find(word);

    if(i == -1) return 0;

    if(!CanPlayerTeleport(playerid)) return 1;

    SetPlayerVirtualWorld(playerid, gSpotWorld[i]);
    SetPlayerInterior(playerid, gSpotInt[i]);

    SetPlayerPos(playerid, gSpotAt[i][0], gSpotAt[i][1], gSpotAt[i][2]);
    SetPlayerFacingAngle(playerid, gSpotAt[i][3]);
    SetCameraBehindPlayer(playerid);

    // Across the top, in the game's heading face, with no fade.
    Spot_MSG(playerid, 3000, gSpotLabel[i]);

    return 1;
}

// -----------------------------------------------------------------------------
//                                  commands
// -----------------------------------------------------------------------------

CMD:addspot(playerid, params[])
{
    if(pAdmin[playerid] < SPOT_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gSpotN >= SPOT_MAX) return Error(playerid, "That is as many places as there is room for.");

    new nm[24], lb[48];

    if(sscanf(params, "s[24]s[48]", nm, lb))
        return Usage(playerid, "/addspot <command> <name shown>  -  e.g. /addspot ch1 Chill Spot 1");

    if(strlen(nm) < 2 || strlen(nm) > 20) return Error(playerid, "The command wants between two and twenty letters.");

    // A name that is already a command would be shadowed by the real one and
    // never reached, which looks exactly like this not working.
    new i = Spot_Find(nm);

    if(i == -1)
    {
        i = gSpotN++;
        format(gSpotName[i], 24, "%s", nm);
    }

    format(gSpotLabel[i], 48, "%s", lb);

    GetPlayerPos(playerid, gSpotAt[i][0], gSpotAt[i][1], gSpotAt[i][2]);
    GetPlayerFacingAngle(playerid, gSpotAt[i][3]);

    gSpotWorld[i] = GetPlayerVirtualWorld(playerid);
    gSpotInt[i] = GetPlayerInterior(playerid);

    Spot_Save();

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"/%s "GREY_E"now takes anybody to "WHITE_E"%s"GREY_E". "WHITE_E"/spots"GREY_E" lists them all.",
        gSpotName[i], gSpotLabel[i]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:delspot(playerid, params[])
{
    if(pAdmin[playerid] < SPOT_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new nm[24];

    if(sscanf(params, "s[24]", nm)) return Usage(playerid, "/delspot <command>");

    new i = Spot_Find(nm);

    if(i == -1) return Error(playerid, "There is no place by that name.");

    // The last one moves into the hole. Order means nothing here.
    for(new k = i; k < gSpotN - 1; k++)
    {
        format(gSpotName[k], 24, "%s", gSpotName[k + 1]);
        format(gSpotLabel[k], 48, "%s", gSpotLabel[k + 1]);

        for(new j = 0; j < 4; j++) gSpotAt[k][j] = gSpotAt[k + 1][j];

        gSpotWorld[k] = gSpotWorld[k + 1];
        gSpotInt[k] = gSpotInt[k + 1];
    }

    gSpotN--;

    Spot_Save();

    new t[130];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"/%s "GREY_E"is gone.", nm);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:spots(playerid)
{
    if(gSpotN < 1) return Error(playerid, "No places have been set yet.");

    new list[1200], row[110];

    strcat(list, ""GREY_E"Type\tPlace\n");

    for(new i = 0; i < gSpotN; i++)
    {
        format(row, sizeof(row), ""YELLOW_E"/%s\t"WHITE_E"%s\n", gSpotName[i], gSpotLabel[i]);

        if(strlen(list) < 1050) strcat(list, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Places", list, "Close", "");
}
