// =============================================================================
//                     Vehicles that stand on the map with a name
// =============================================================================
// The Horror House cars are written into the gamemode: a model, a position, a
// plate and a label, decided once and compiled in. This does the same thing
// from inside the game, so a car can be put down for somebody without a
// recompile -- and, unlike a spawned car, it is still there after a restart.
//
// It is not a private vehicle. Nobody owns it in the sense /scar means; the
// name on it says who it was put there for, and anybody can drive it.

#define SV_LIST_DIALOG      8891    // the list of them
#define SV_MAX              60      // more than this and the map is a car park
#define SV_STAFF_LEVEL      8

new gSvVeh[SV_MAX];                 // the vehicle, 0 in an unused slot
new gSvRow[SV_MAX];                 // its row in the database
new Text3D:gSvLabel[SV_MAX];
new gSvName[SV_MAX][MAX_PLAYER_NAME + 1];
new gSvColour[SV_MAX];              // the colour they wore when it was placed
new gSvCount;

// -----------------------------------------------------------------------------

stock SV_Err(playerid, const text[])
{
    SendClientMessage(playerid, COLOR_GREY, text);
    return 1;
}

// The plate is the first eight letters of the name: a number plate has no room
// for more, and the label underneath carries the whole of it anyway.
stock SV_Decorate(slot)
{
    new plate[9], label[MAX_PLAYER_NAME + 40];

    strmid(plate, gSvName[slot], 0, 8, sizeof(plate));
    SetVehicleNumberPlate(gSvVeh[slot], plate);

    // A player colour is RGBA; a label tag wants the RGB of it.
    format(label, sizeof(label), "{%06x}%s's\n"WHITE_E"Vehicle",
        (gSvColour[slot] >>> 8) & 0xFFFFFF, gSvName[slot]);

    gSvLabel[slot] = CreateDynamic3DTextLabel(label, -1, 0.0, 0.0, 0.0, 100.0,
        .attachedvehicle = gSvVeh[slot]);
    return 1;
}

stock SV_Free(slot)
{
    if(gSvLabel[slot] != Text3D:0)
    {
        DestroyDynamic3DTextLabel(gSvLabel[slot]);
        gSvLabel[slot] = Text3D:0;
    }

    if(gSvVeh[slot]) DestroyVehicle(gSvVeh[slot]);

    gSvVeh[slot] = 0;
    gSvRow[slot] = 0;
    gSvColour[slot] = 0;
    gSvName[slot][0] = EOS;
    return 1;
}

stock SV_SlotOfVehicle(vehicleid)
{
    for(new i = 0; i < gSvCount; i++)
        if(gSvVeh[i] == vehicleid) return i;

    return -1;
}

// Everything on the map, put back the way it was written down.
stock SV_Load()
{
    new q[160];

    for(new i = 0; i < gSvCount; i++) SV_Free(i);
    gSvCount = 0;

    format(q, sizeof(q), "SELECT * FROM static_vehicles ORDER BY sv_id LIMIT %d", SV_MAX);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows && gSvCount < SV_MAX; i++)
    {
        new slot = gSvCount;

        cache_get_field_content(i, "ownername", gSvName[slot], g_SQL_handle, sizeof(gSvName[]));

        gSvRow[slot] = cache_get_field_content_int(i, "sv_id");
        gSvColour[slot] = cache_get_field_content_int(i, "namecolor");

        gSvVeh[slot] = CreateVehicle(
            cache_get_field_content_int(i, "model"),
            cache_get_field_content_float(i, "x"),
            cache_get_field_content_float(i, "y"),
            cache_get_field_content_float(i, "z"),
            cache_get_field_content_float(i, "a"),
            cache_get_field_content_int(i, "col1"),
            cache_get_field_content_int(i, "col2"),
            -1);

        if(!gSvVeh[slot]) continue;

        SetVehicleVirtualWorld(gSvVeh[slot], cache_get_field_content_int(i, "world"));
        SV_Decorate(slot);

        gSvCount++;
    }

    printf("[STATICV] %d vehicles placed.", gSvCount);
    return gSvCount;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

CMD:addstaticv(playerid, params[])
{
    if(pAdmin[playerid] < SV_STAFF_LEVEL)
        return SV_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new target, model;

    if(sscanf(params, "ud", target, model))
        return Usage(playerid, "/addstaticv <player> <model 400-611>");

    if(target == INVALID_PLAYER_ID)
        return SV_Err(playerid, ""RED_E"Server: "GREY_E"That player is not connected.");

    if(model < 400 || model > 611)
        return SV_Err(playerid, ""RED_E"Server: "GREY_E"A vehicle model runs from 400 to 611.");

    if(gSvCount >= SV_MAX)
        return SV_Err(playerid, ""RED_E"Server: "GREY_E"There is no room for another static vehicle.");

    // Where you are standing is where it goes, facing the way you face.
    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    new slot = gSvCount, q[400];

    format(gSvName[slot], sizeof(gSvName[]), "%s", pName[target]);
    gSvColour[slot] = GetPlayerColor(target);

    gSvVeh[slot] = CreateVehicle(model, x, y, z, a, 0, 0, -1);
    if(!gSvVeh[slot]) return SV_Err(playerid, ""RED_E"Server: "GREY_E"The server has no vehicle slots left.");

    SetVehicleVirtualWorld(gSvVeh[slot], GetPlayerVirtualWorld(playerid));
    SV_Decorate(slot);

    // Written down blocking, because the id it gives back is what /delstaticv
    // has to match on later.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "INSERT INTO static_vehicles (ownername, model, x, y, z, a, col1, col2, world, namecolor, created) \
         VALUES ('%e', %d, %f, %f, %f, %f, 0, 0, %d, %d, UNIX_TIMESTAMP())",
        gSvName[slot], model, x, y, z, a, GetPlayerVirtualWorld(playerid), gSvColour[slot]);

    mysql_query(g_SQL_handle, q, true);
    gSvRow[slot] = cache_insert_id();

    if(!gSvRow[slot])
        printf("[STATICV] the vehicle for %s was not written down!", gSvName[slot]);

    gSvCount++;

    new t[144];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Static vehicle "YELLOW_E"%d "WHITE_E"(model %d) placed for "YELLOW_E"%s"WHITE_E".",
        gSvVeh[slot], model, gSvName[slot]);
    SendClientMessage(playerid, COLOR_GREY, t);

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s has placed a vehicle on the map with your name on it.", pName[playerid]);
    SendClientMessage(target, COLOR_GREY, t);
    return 1;
}

// Takes one away for good, map and database both.
CMD:delstaticv(playerid, params[])
{
    if(pAdmin[playerid] < SV_STAFF_LEVEL)
        return SV_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new vehicleid;

    if(sscanf(params, "d", vehicleid))
        return Usage(playerid, "/delstaticv <vehicle id>  -  see /staticv");

    new slot = SV_SlotOfVehicle(vehicleid);
    if(slot == -1) return SV_Err(playerid, ""RED_E"Server: "GREY_E"That is not a static vehicle.");

    new q[100];
    format(q, sizeof(q), "DELETE FROM static_vehicles WHERE sv_id=%d", gSvRow[slot]);
    mysql_query(g_SQL_handle, q, true);

    new t[110];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The static vehicle for "YELLOW_E"%s "WHITE_E"is gone.", gSvName[slot]);

    SV_Free(slot);

    // The list is packed, so the last one fills the hole.
    gSvCount--;
    if(slot != gSvCount)
    {
        gSvVeh[slot] = gSvVeh[gSvCount];
        gSvRow[slot] = gSvRow[gSvCount];
        gSvColour[slot] = gSvColour[gSvCount];
        gSvLabel[slot] = gSvLabel[gSvCount];
        format(gSvName[slot], sizeof(gSvName[]), "%s", gSvName[gSvCount]);

        gSvVeh[gSvCount] = 0;
        gSvLabel[gSvCount] = Text3D:0;
    }

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:staticv(playerid)
{
    if(pAdmin[playerid] < SV_STAFF_LEVEL)
        return SV_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    if(!gSvCount) return SV_Err(playerid, ""RED_E"Server: "GREY_E"There are no static vehicles on the map.");

    new s[1400], row[110];

    strcat(s, ""GREY_E"Vehicle\tModel\tFor\tDistance\n");

    new Float:px, Float:py, Float:pz, Float:vx, Float:vy, Float:vz;
    GetPlayerPos(playerid, px, py, pz);

    for(new i = 0; i < gSvCount; i++)
    {
        GetVehiclePos(gSvVeh[i], vx, vy, vz);

        format(row, sizeof(row), ""WHITE_E"%d\t"YELLOW_E"%d\t{%06x}%s\t"GREY_E"%.0fm\n",
            gSvVeh[i], GetVehicleModel(gSvVeh[i]),
            (gSvColour[i] >>> 8) & 0xFFFFFF, gSvName[i],
            VectorSize(px - vx, py - vy, pz - vz));

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, SV_LIST_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Static Vehicles", s, "Go to", "Close");
}

// Picking a row puts you next to it, which is the only reason to look at the
// list in the first place.
stock SV_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid != SV_LIST_DIALOG) return 0;
    if(!response) return 1;

    if(listitem < 0 || listitem >= gSvCount) return 1;

    new Float:x, Float:y, Float:z;
    GetVehiclePos(gSvVeh[listitem], x, y, z);

    SetPlayerPos(playerid, x + 2.0, y + 2.0, z);
    SetPlayerVirtualWorld(playerid, GetVehicleVirtualWorld(gSvVeh[listitem]));
    SetPlayerInterior(playerid, 0);

    GameTextForPlayer(playerid, "~g~THERE IT IS", 2000, 3);
    return 1;
}
