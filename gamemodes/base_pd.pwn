// =============================================================================
//                     The police stations, three ways in
// =============================================================================
// These are the interiors San Andreas ships with, not rooms built out of
// objects -- so there is nothing to stream and nothing to keep out of anybody's
// way. The station is already there; all that is missing is doors.
//
// Three per city, because a police station is not a shop: the front counter,
// the garage the cars come out of, and the roof where the helicopter lands.
// All three lead into the same room, and leaving puts you back at the one you
// came in by.

#define PD_CITIES           4
#define PD_DOORS            3       // front, garage, roof
#define PD_FILE             "pd_doors.txt"
#define PD_STAFF_LEVEL      8
#define PD_WORLD_BASE       710     // one world per city, so they never mix
#define PD_GOTO             8902    // the station list, to stand at one

new const gPdCityName[PD_CITIES][] = { "Los Santos", "San Fierro", "Las Venturas", "The Desert" };
new const gPdDoorName[PD_DOORS][]  = { "front", "garage", "roof" };

// What the marker says over itself. The command names stay short; the sign
// does not have to.
new const gPdDoorSign[PD_DOORS][]  = { "Entrance", "Garage", "Rooftop" };

// Where the game keeps each station, and which of its interiors it is.
new const gPdInterior[PD_CITIES] = { 6, 10, 3, 1 };
new const Float:gPdInside[PD_CITIES][4] =
{
    {246.6695,  65.8039, 1003.6406, 270.0},     // Los Santos
    {246.0688, 108.9703, 1003.2188, 270.0},     // San Fierro
    {238.2997, 143.0537, 1003.0234,   0.4},     // Las Venturas
    {683.7800, 2542.8300, -93.6000,    0.0}     // the desert, under the sand
};

new Float:gPdDoor[PD_CITIES][PD_DOORS][4];   // and the way it faces
new gPdDoorPU[PD_CITIES][PD_DOORS];      // the blue marker in the street
new Text3D:gPdDoorLbl[PD_CITIES][PD_DOORS];
new gPdDoorIcon[PD_CITIES][PD_DOORS];
new gPdSign[PD_CITIES][PD_DOORS][24];   // what the marker says, when told

// x, y, z, angle, interior, world -- the last two so a spot can be anywhere,
// not only in the station's own room.
new Float:gPdExit[PD_CITIES][PD_DOORS][6];
new Float:gPdArrive[PD_CITIES][PD_DOORS][6];
new Float:gPdOut[PD_CITIES][PD_DOORS][6];       // and where walking out puts you
new gPdExitPU[PD_CITIES][PD_DOORS];

// -----------------------------------------------------------------------------

stock PdErr(playerid, const text[])
{
    SendClientMessage(playerid, COLOR_GREY, text);
    return 1;
}

stock PD_Save()
{
    new File:f = fopen(PD_FILE, io_write), line[110];

    if(!f) return 0;

    for(new c = 0; c < PD_CITIES; c++)
    {
        for(new d = 0; d < PD_DOORS; d++)
        {
            if(gPdDoor[c][d][2] == 0.0) continue;

            format(line, sizeof(line), "door %d %d %f %f %f %f\r\n", c, d,
                gPdDoor[c][d][0], gPdDoor[c][d][1], gPdDoor[c][d][2], gPdDoor[c][d][3]);
            fwrite(f, line);
        }

        for(new d = 0; d < PD_DOORS; d++)
        {
            if(!isnull(gPdSign[c][d]))
        {
            format(line, sizeof(line), "sign %d %d %s\r\n", c, d, gPdSign[c][d]);
            fwrite(f, line);
        }

        if(gPdExit[c][d][2] == 0.0) continue;

            format(line, sizeof(line), "exit %d %d %f %f %f %f %f %f\r\n", c, d,
                gPdExit[c][d][0], gPdExit[c][d][1], gPdExit[c][d][2], gPdExit[c][d][3],
                gPdExit[c][d][4], gPdExit[c][d][5]);
            fwrite(f, line);

            if(gPdOut[c][d][2] != 0.0)
            {
                format(line, sizeof(line), "away %d %d %f %f %f %f %f %f\r\n", c, d,
                    gPdOut[c][d][0], gPdOut[c][d][1], gPdOut[c][d][2], gPdOut[c][d][3],
                    gPdOut[c][d][4], gPdOut[c][d][5]);
                fwrite(f, line);
            }

            if(gPdArrive[c][d][2] == 0.0) continue;

            format(line, sizeof(line), "come %d %d %f %f %f %f %f %f\r\n", c, d,
                gPdArrive[c][d][0], gPdArrive[c][d][1], gPdArrive[c][d][2], gPdArrive[c][d][3],
                gPdArrive[c][d][4], gPdArrive[c][d][5]);
            fwrite(f, line);
        }
    }

    fclose(f);
    return 1;
}

stock PD_Rebuild()
{
    for(new c = 0; c < PD_CITIES; c++)
    {
        for(new d = 0; d < PD_DOORS; d++)
        {
            if(gPdDoorPU[c][d] != -1) { DestroyDynamicPickup(gPdDoorPU[c][d]); gPdDoorPU[c][d] = -1; }

            if(gPdDoorLbl[c][d] != Text3D:INVALID_3DTEXT_ID)
            {
                DestroyDynamic3DTextLabel(gPdDoorLbl[c][d]);
                gPdDoorLbl[c][d] = Text3D:INVALID_3DTEXT_ID;
            }

            if(gPdDoorIcon[c][d] != -1)
            {
                DestroyDynamicMapIcon(gPdDoorIcon[c][d]);
                gPdDoorIcon[c][d] = -1;
            }

            // On the radar for Cops and Robbers only, the same as the door
            // itself -- the front one, so three stations are not nine marks.
            if(d == 0 && gPdDoor[c][d][2] != 0.0)
                gPdDoorIcon[c][d] = CreateDynamicMapIcon(
                    gPdDoor[c][d][0], gPdDoor[c][d][1], gPdDoor[c][d][2],
                    30, 0, 20, -1, -1, 400.0, MAPICON_GLOBAL);

            // Cops and Robbers only. A station door means nothing to a
            // freeroam player, and a marker that does nothing is worse than none.
            if(gPdDoor[c][d][2] != 0.0)
            {
                gPdDoorPU[c][d] = CreateDynamicPickup(19607, 1,
                    gPdDoor[c][d][0], gPdDoor[c][d][1], gPdDoor[c][d][2],
                    20, -1, -1, 40.0);
            }

            // Over the cone, white, close enough to read only when you are
            // near enough to use it.
            if(gPdDoor[c][d][2] != 0.0)
                gPdDoorLbl[c][d] = CreateDynamic3DTextLabel(
                    isnull(gPdSign[c][d]) ? (gPdDoorSign[d]) : (gPdSign[c][d]), 0xFFFFFFFF,
                    gPdDoor[c][d][0], gPdDoor[c][d][1], gPdDoor[c][d][2] + 1.9, 14.0,
                    INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, 20);
        }

        for(new d = 0; d < PD_DOORS; d++)
        {
            if(gPdExitPU[c][d] != -1) { DestroyDynamicPickup(gPdExitPU[c][d]); gPdExitPU[c][d] = -1; }

            // Each way out stands inside the station, in that city's own world.
            if(gPdExit[c][d][2] != 0.0)
            {
                gPdExitPU[c][d] = CreateDynamicPickup(1318, 1,
                    gPdExit[c][d][0], gPdExit[c][d][1], gPdExit[c][d][2],
                    floatround(gPdExit[c][d][5]), floatround(gPdExit[c][d][4]), -1, 20.0);
            }
        }
    }

    return 1;
}

stock PD_Load()
{
    new File:f = fopen(PD_FILE, io_read), line[110], what[8];
    new c, d, Float:x, Float:y, Float:z, Float:a, Float:it, Float:wd, read = 0;

    for(new i = 0; i < PD_CITIES; i++)
        for(new j = 0; j < PD_DOORS; j++)
        {
            gPdDoorPU[i][j] = -1;
            gPdDoorLbl[i][j] = Text3D:INVALID_3DTEXT_ID;
            gPdDoorIcon[i][j] = -1;
            gPdSign[i][j][0] = EOS;
            gPdDoor[i][j][2] = 0.0;

            gPdExitPU[i][j] = -1;
            gPdExit[i][j][2] = 0.0;
            gPdArrive[i][j][2] = 0.0;
            gPdOut[i][j][2] = 0.0;
        }

    if(f)
    {
        while(fread(f, line))
        {
            // Doors written before the facing was kept have three numbers,
            // and are read back with an angle of zero.
            a = 0.0;

            if((!sscanf(line, "s[8]ddffff", what, c, d, x, y, z, a)
                || !sscanf(line, "s[8]ddfff", what, c, d, x, y, z))
                && !strcmp(what, "door", true))
            {
                if(c < 0 || c >= PD_CITIES || d < 0 || d >= PD_DOORS) continue;

                gPdDoor[c][d][0] = x, gPdDoor[c][d][1] = y, gPdDoor[c][d][2] = z, gPdDoor[c][d][3] = a;
                read++;
                continue;
            }

            new word[24];

            if(!sscanf(line, "s[8]ddS()[24]", what, c, d, word) && !strcmp(what, "sign", true))
            {
                if(c < 0 || c >= PD_CITIES || d < 0 || d >= PD_DOORS) continue;

                format(gPdSign[c][d], 24, "%s", word);
                read++;
                continue;
            }

            // Lines written before a spot could be anywhere carry four
            // numbers, and mean the station's own room.
            a = 0.0, it = -1.0, wd = -1.0;

            if((!sscanf(line, "s[8]ddffffff", what, c, d, x, y, z, a, it, wd)
                || !sscanf(line, "s[8]ddffff", what, c, d, x, y, z, a)
                || !sscanf(line, "s[8]ddfff", what, c, d, x, y, z))
                && (!strcmp(what, "exit", true) || !strcmp(what, "come", true)
                    || !strcmp(what, "away", true)))
            {
                if(c < 0 || c >= PD_CITIES || d < 0 || d >= PD_DOORS) continue;

                if(it < 0.0) it = float(gPdInterior[c]);
                if(wd < 0.0) wd = float(PD_WORLD_BASE + c);

                if(!strcmp(what, "exit", true))
                {
                    gPdExit[c][d][0] = x, gPdExit[c][d][1] = y, gPdExit[c][d][2] = z;
                    gPdExit[c][d][3] = a, gPdExit[c][d][4] = it, gPdExit[c][d][5] = wd;
                }
                else if(!strcmp(what, "away", true))
                {
                    gPdOut[c][d][0] = x, gPdOut[c][d][1] = y, gPdOut[c][d][2] = z;
                    gPdOut[c][d][3] = a, gPdOut[c][d][4] = it, gPdOut[c][d][5] = wd;
                }
                else
                {
                    gPdArrive[c][d][0] = x, gPdArrive[c][d][1] = y, gPdArrive[c][d][2] = z;
                    gPdArrive[c][d][3] = a, gPdArrive[c][d][4] = it, gPdArrive[c][d][5] = wd;
                }
                read++;
            }
        }
        fclose(f);
    }

    PD_Rebuild();

    printf("[PD] %d door and exit positions read back.", read);
    return read;
}

// -----------------------------------------------------------------------------

// The boundary goes back on a short delay, after the teleport has landed --
// applied on the same tick it would be measured against the old position.
forward PD_BoundsBack(playerid);
public PD_BoundsBack(playerid)
{
    if(!IsPlayerConnected(playerid)) return;
    if(InDM[playerid] != 13) return;

    CnrApplyBounds(playerid);
}

stock PD_Enter(playerid, city, door = -1, bool:fromdoor = true)
{
    if(city < 0 || city >= PD_CITIES) return 0;

    // Just walked out of it.
    if(fromdoor && gettime() < GetPVarInt(playerid, "PdDeaf")) return 0;

    // A station nobody has finished has no way out of it.
    if(fromdoor)
    {
        new ways = 0;
        for(new d = 0; d < PD_DOORS; d++) if(gPdExit[city][d][2] != 0.0) ways++;

        if(!ways) return PdErr(playerid, ""RED_E"Server: "GREY_E"This station is not open yet.");
    }

    SetPVarInt(playerid, "PdBackWorld", GetPlayerVirtualWorld(playerid));
    SetPVarInt(playerid, "PdInside", city + 1);
    SetPVarInt(playerid, "PdCity", city + 1);

    // The station is indoors, and indoors has no city boundary. Without this
    // the round's rectangle pushes him straight back out of the door.
    SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);

    // Where somebody said a player should appear, if anybody has -- in
    // whatever interior and world they were standing in when they said it.
    if(door != -1 && gPdArrive[city][door][2] != 0.0)
    {
        SetPlayerVirtualWorld(playerid, floatround(gPdArrive[city][door][5]));

        SetPlayerPosition(playerid,
            gPdArrive[city][door][0],
            gPdArrive[city][door][1],
            gPdArrive[city][door][2],
            gPdArrive[city][door][3], floatround(gPdArrive[city][door][4]));

        SetPlayerVirtualWorld(playerid, floatround(gPdArrive[city][door][5]));
        SetPVarInt(playerid, "PdDeafOut", gettime() + 2);
        return 1;
    }

    SetPlayerVirtualWorld(playerid, PD_WORLD_BASE + city);

    // Otherwise on any arrow the station has -- its own first.
    {
        new use = -1;

        if(door != -1 && gPdExit[city][door][2] != 0.0) use = door;
        else for(new d = 0; d < PD_DOORS; d++) if(gPdExit[city][d][2] != 0.0) { use = d; break; }

        if(use != -1)
            SetPlayerPosition(playerid,
                gPdExit[city][use][0],
                gPdExit[city][use][1],
                gPdExit[city][use][2],
                gPdExit[city][use][3], gPdInterior[city]);

        // And if the station has nothing set at all, the room's own doorway.
        else SetPlayerPosition(playerid, gPdInside[city][0], gPdInside[city][1], gPdInside[city][2],
            gPdInside[city][3], gPdInterior[city]);
    }

    SetPlayerVirtualWorld(playerid, PD_WORLD_BASE + city);

    // The arrow does not hear them for a moment, in case they landed near it.
    SetPVarInt(playerid, "PdDeafOut", gettime() + 2);
    return 1;
}

// Out of whichever door the arrow belongs to. A step clear of its ring, so the
// ring does not take them straight back in.
stock PD_Leave(playerid, city = -1, door = -1)
{
    if(!GetPVarInt(playerid, "PdInside")) return 0;

    SetPlayerVirtualWorld(playerid, GetPVarInt(playerid, "PdBackWorld"));

    // Where somebody said a player should come out, if anybody has.
    if(city != -1 && door != -1 && gPdOut[city][door][2] != 0.0)
    {
        // The world they came in from, not the one whoever set the spot was
        // standing in. A recorded world is only honoured when it is a private
        // one -- a room the exit was built inside.
        new world = floatround(gPdOut[city][door][5]);

        if(world < 100) world = GetPVarInt(playerid, "PdBackWorld");

        SetPlayerVirtualWorld(playerid, world);

        SetPlayerPosition(playerid,
            gPdOut[city][door][0], gPdOut[city][door][1], gPdOut[city][door][2],
            gPdOut[city][door][3], floatround(gPdOut[city][door][4]));

        SetPlayerVirtualWorld(playerid, world);
        SetPVarInt(playerid, "PdDeaf", gettime() + 2);
    }

    // Otherwise a couple of steps out along the way the door was set from.
    else if(city != -1 && door != -1 && gPdDoor[city][door][2] != 0.0)
    {
        new Float:a = gPdDoor[city][door][3];

        // One step out, not three. Two and a half metres is far enough to be
        // standing in whatever the ground does next -- which out in the desert
        // is a slope, and put them in it. A step keeps them on the doorstep the
        // door was set from, and the extra height lets them fall the last inch
        // rather than start below it.
        SetPlayerPosition(playerid,
            gPdDoor[city][door][0] - floatsin(a, degrees) * 1.2,
            gPdDoor[city][door][1] + floatcos(a, degrees) * 1.2,
            gPdDoor[city][door][2] + 1.3, a);

        // And the door does not hear them for a moment, or it would take them
        // straight back inside.
        SetPVarInt(playerid, "PdDeaf", gettime() + 2);
    }

    DeletePVar(playerid, "PdInside");
    DeletePVar(playerid, "PdBackWorld");

    // Here, at the end, rather than at the top: the six hundred milliseconds
    // used to start counting before he had been moved anywhere, so the city's
    // rectangle could arrive while the client still had him in the station.
    // CnrApplyBounds will wait on its own now if he is not out yet, but there
    // is no reason to start the clock before the teleport.
    if(InDM[playerid] == 13) SetTimerEx("PD_BoundsBack", 900, false, "i", playerid);

    return 1;
}

// Both the doors and the arrows are pickups now, so one place answers for them.
stock PD_OnPickup(playerid, pickupid)
{
    for(new c = 0; c < PD_CITIES; c++)
    {
        for(new d = 0; d < PD_DOORS; d++)
        {
            if(gPdDoorPU[c][d] != -1 && pickupid == gPdDoorPU[c][d])
                return PD_Enter(playerid, c, d);

            if(gPdExitPU[c][d] != -1 && pickupid == gPdExitPU[c][d])
            {
                if(gettime() < GetPVarInt(playerid, "PdDeafOut")) return 1;
                return PD_Leave(playerid, c, d);
            }
        }
    }
    return 0;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

stock PD_CityFromName(const what[])
{
    if(!strcmp(what, "ls", true)) return 0;
    if(!strcmp(what, "sf", true)) return 1;
    if(!strcmp(what, "lv", true)) return 2;
    if(!strcmp(what, "desert", true) || !strcmp(what, "ds", true)) return 3;
    return -1;
}

stock PD_DoorFromName(const what[])
{
    for(new i = 0; i < PD_DOORS; i++)
        if(!strcmp(what, gPdDoorName[i], true)) return i;

    return -1;
}

CMD:setpddoor(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new city[8], door[10];

    if(sscanf(params, "s[8]s[10]", city, door))
        return Usage(playerid, "/setpddoor <ls/sf/lv/desert> <front/garage/roof>");

    new c = PD_CityFromName(city), d = PD_DoorFromName(door);

    if(c == -1 || d == -1)
        return Usage(playerid, "/setpddoor <ls/sf/lv/desert> <front/garage/roof>");

    GetPlayerPos(playerid, gPdDoor[c][d][0], gPdDoor[c][d][1], gPdDoor[c][d][2]);
    GetPlayerFacingAngle(playerid, gPdDoor[c][d][3]);

    gPdDoor[c][d][2] -= 1.0;    // down to the floor they are standing on

    PD_Save();
    PD_Rebuild();

    new t[140];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"door of the "YELLOW_E"%s "WHITE_E"station is here.",
        gPdDoorName[d], gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:pdinside(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new city[8];

    if(sscanf(params, "s[8]", city)) return Usage(playerid, "/pdinside <ls/sf/lv/desert>");

    new c = PD_CityFromName(city);
    if(c == -1) return Usage(playerid, "/pdinside <ls/sf/lv/desert>");

    PD_Enter(playerid, c, -1, false);

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Inside the station. "WHITE_E"/setpdexit"GREY_E" at the door, /pdout to leave.");
    return 1;
}

CMD:pdout(playerid)
{
    if(!GetPVarInt(playerid, "PdInside")) return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not inside a station.");
    return PD_Leave(playerid);
}

CMD:setpdexit(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new c = GetPVarInt(playerid, "PdCity") - 1;
    if(c < 0) return PdErr(playerid, ""RED_E"Server: "GREY_E"Use /pdinside <ls/sf/lv/desert> first, so I know which station you mean.");

    new door[10];

    if(sscanf(params, "s[10]", door))
        return Usage(playerid, "/setpdexit <front/garage/roof>  -  the way out to that door");

    new d = PD_DoorFromName(door);
    if(d == -1) return Usage(playerid, "/setpdexit <front/garage/roof>");

    GetPlayerPos(playerid, gPdExit[c][d][0], gPdExit[c][d][1], gPdExit[c][d][2]);
    GetPlayerFacingAngle(playerid, gPdExit[c][d][3]);

    gPdExit[c][d][4] = float(GetPlayerInterior(playerid));
    gPdExit[c][d][5] = float(GetPlayerVirtualWorld(playerid));

    PD_Save();
    PD_Rebuild();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The way out to the "YELLOW_E"%s "WHITE_E"door of the "YELLOW_E"%s "WHITE_E"station is here.",
        gPdDoorName[d], gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:pddoors(playerid)
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new s[700], row[120];

    strcat(s, ""GREY_E"City\tFront\tGarage\tRoof\n");

    // Each cell is the pair: the door in the street, and the arrow that leads
    // back to it.
    for(new c = 0; c < PD_CITIES; c++)
    {
        new cell[3][20];

        for(new d = 0; d < PD_DOORS; d++)
            format(cell[d], 20, "%s%s",
                (gPdDoor[c][d][2] != 0.0) ? ("{00FF00}in") : (""GREY_E"in"),
                (gPdExit[c][d][2] != 0.0) ? (" {00FF00}out") : (""GREY_E" out"));

        format(row, sizeof(row), ""WHITE_E"%s\t%s\t%s\t%s\n", gPdCityName[c],
            cell[0], cell[1], cell[2]);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, PD_GOTO, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Police stations "GREY_E"(click a city to stand at its front door)",
        s, "Go", "Close");
}

// Puts the caller on the exact spot a door is written down at, in world 20 --
// which is the only world any of them are drawn in.
stock PD_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid != PD_GOTO) return 0;
    if(!response) return 1;

    new c = listitem;
    if(c < 0 || c >= PD_CITIES) return 1;

    new d = -1;
    for(new i = 0; i < PD_DOORS; i++) if(gPdDoor[c][i][2] != 0.0) { d = i; break; }

    if(d == -1) return PdErr(playerid, ""RED_E"Server: "GREY_E"That station has no doors set.");

    SetPlayerVirtualWorld(playerid, 20);
    SetPlayerPosition(playerid, gPdDoor[c][d][0], gPdDoor[c][d][1], gPdDoor[c][d][2] + 1.0,
        gPdDoor[c][d][3]);
    SetPlayerVirtualWorld(playerid, 20);

    new t[160];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"door of "YELLOW_E"%s "GREY_E"is written down at %.1f %.1f %.1f. You are on it, in world 20.",
        gPdDoorName[d], gPdCityName[c], gPdDoor[c][d][0], gPdDoor[c][d][1], gPdDoor[c][d][2]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Stand where a player should appear, looking the way they should look, and
// say which door brings them there. Two doors can share one spot by naming it
// twice.
CMD:setpdarrive(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new c = GetPVarInt(playerid, "PdCity") - 1;
    if(c < 0) return PdErr(playerid, ""RED_E"Server: "GREY_E"Use /pdinside <ls/sf/lv/desert> first, so I know which station you mean.");

    new door[10];

    if(sscanf(params, "s[10]", door))
        return Usage(playerid, "/setpdarrive <front/garage/roof>  -  where that door lets you in");

    new d = PD_DoorFromName(door);
    if(d == -1) return Usage(playerid, "/setpdarrive <front/garage/roof>");

    GetPlayerPos(playerid, gPdArrive[c][d][0], gPdArrive[c][d][1], gPdArrive[c][d][2]);
    GetPlayerFacingAngle(playerid, gPdArrive[c][d][3]);

    gPdArrive[c][d][4] = float(GetPlayerInterior(playerid));
    gPdArrive[c][d][5] = float(GetPlayerVirtualWorld(playerid));

    PD_Save();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"door of the "YELLOW_E"%s "WHITE_E"station lets you in here.",
        gPdDoorName[d], gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Takes one arrow, one arrival or one door away again.
CMD:delpdexit(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new c = GetPVarInt(playerid, "PdCity") - 1, door[10];

    if(c < 0) return PdErr(playerid, ""RED_E"Server: "GREY_E"Use /pdinside <ls/sf/lv/desert> first, so I know which station you mean.");
    if(sscanf(params, "s[10]", door)) return Usage(playerid, "/delpdexit <front/garage/roof>");

    new d = PD_DoorFromName(door);
    if(d == -1) return Usage(playerid, "/delpdexit <front/garage/roof>");

    gPdExit[c][d][2] = 0.0;
    gPdArrive[c][d][2] = 0.0;

    PD_Save();
    PD_Rebuild();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"arrow of the "YELLOW_E"%s "WHITE_E"station is gone. "GREY_E"Its door now uses another.",
        gPdDoorName[d], gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:delpddoor(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new city[8], door[10];

    if(sscanf(params, "s[8]s[10]", city, door))
        return Usage(playerid, "/delpddoor <ls/sf/lv/desert> <front/garage/roof>");

    new c = PD_CityFromName(city), d = PD_DoorFromName(door);
    if(c == -1 || d == -1) return Usage(playerid, "/delpddoor <ls/sf/lv/desert> <front/garage/roof>");

    gPdDoor[c][d][2] = 0.0;

    PD_Save();
    PD_Rebuild();

    new t[140];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"door of the "YELLOW_E"%s "WHITE_E"station is gone.",
        gPdDoorName[d], gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Stand where a player should be standing when they walk out, looking the way
// they should look, and say which door put them there.
CMD:setpdout(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new c = GetPVarInt(playerid, "PdCity") - 1, door[10];

    if(c < 0) return PdErr(playerid, ""RED_E"Server: "GREY_E"Use /pdinside <ls/sf/lv/desert> first, so I know which station you mean.");
    if(sscanf(params, "s[10]", door))
        return Usage(playerid, "/setpdout <front/garage/roof>  -  where leaving by that door puts you");

    new d = PD_DoorFromName(door);
    if(d == -1) return Usage(playerid, "/setpdout <front/garage/roof>");

    GetPlayerPos(playerid, gPdOut[c][d][0], gPdOut[c][d][1], gPdOut[c][d][2]);
    GetPlayerFacingAngle(playerid, gPdOut[c][d][3]);

    gPdOut[c][d][4] = float(GetPlayerInterior(playerid));
    gPdOut[c][d][5] = float(GetPlayerVirtualWorld(playerid));

    PD_Save();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Leaving by the "YELLOW_E"%s "WHITE_E"door of the "YELLOW_E"%s "WHITE_E"station puts you here.",
        gPdDoorName[d], gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// What the marker over a door should say, for a station whose three ways in are
// not a front, a garage and a roof.
CMD:setpdsign(playerid, params[])
{
    if(pAdmin[playerid] < PD_STAFF_LEVEL)
        return PdErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new c = GetPVarInt(playerid, "PdCity") - 1, door[10], word[24];

    if(c < 0) return PdErr(playerid, ""RED_E"Server: "GREY_E"Use /pdinside <ls/sf/lv/desert> first, so I know which station you mean.");

    if(sscanf(params, "s[10]S()[24]", door, word))
        return Usage(playerid, "/setpdsign <front/garage/roof> <what it should say>");

    new d = PD_DoorFromName(door);
    if(d == -1) return Usage(playerid, "/setpdsign <front/garage/roof> <what it should say>");

    format(gPdSign[c][d], 24, "%s", word);

    PD_Save();
    PD_Rebuild();

    new t[160];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"door of the "YELLOW_E"%s "WHITE_E"station now reads "YELLOW_E"%s"WHITE_E".",
        gPdDoorName[d], gPdCityName[c], word);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
