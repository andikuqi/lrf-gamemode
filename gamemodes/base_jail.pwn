// =============================================================================
//                          The cells, and the way down to them
// =============================================================================
// Where an arrested man lands was a set of numbers compiled into JailPlayer --
// one cell, in one interior, for four stations. It is placed from inside the
// game now, like everything else here: stand in the cell and say so.
//
// And each station gets a ring somewhere down its corridor, marked Jails, that
// takes a cop down to them. Void builds the door with /b; this is the ring that
// stands in front of it.

#define JAIL_FILE           "jail.txt"
#define JAIL_STAFF_LEVEL    8
#define JAIL_CP_SIZE        1.6

// Said by every command that will take a distance instead of your feet.
#define JAIL_FAR_BAD        "Between nothing and forty metres ahead."

// x, y, z, angle, interior, world -- where the cells are.
new Float:gJailAt[6] = {197.5662, 175.4800, 1004.0, 360.0, 3.0, 92.0};

// The way down, one per station.
new Float:gJailDoor[PD_CITIES][6];

// The way out of the cells: one arrow, inside the room.
new Float:gJailOut[3];
new gJailOutPU = -1;

// Where the prisoners sit, where a man walks out after his time, and where he
// comes up after breaking out. All six numbers each: position, angle, interior
// and world, because two of them are inside a room the game does not know.
new Float:gJailCells[6];
new Float:gJailFree[6];
new Float:gJailEsc[6];

// The same two, per city. The round decides which is used, so a man let out
// walks back into the game instead of into an empty map.
new Float:gJailFreeC[PD_CITIES][6];
new Float:gJailEscC[PD_CITIES][6];

// Numbered cells. A row is one spot; several rows may carry the same number,
// and one is picked at random so that two men taken at once are not put in the
// same square foot.
#define JAIL_CELL_MAX       200
#define JAIL_SIDES          6       // cops, robbers, swat, drugs, guns, lawyers

new const gJailSideName[JAIL_SIDES][] =
{
    "cops", "robbers", "swat", "drugs", "guns", "lawyers"
};

new Float:gJailCell[JAIL_CELL_MAX][6];
new gJailCellNo[JAIL_CELL_MAX];      // which cell this spot belongs to
new gJailCellN;

// Which cell number each side is put in. -1 means nobody has said.
new gJailSideCell[JAIL_SIDES] = {-1, -1, -1, -1, -1, -1};

// A station's own arrangement. -1 means it has none and the prison's stands.
new gJailSideCellC[PD_CITIES][JAIL_SIDES];

// Which cell a side goes to in a given city.
stock Jail_SideCell(city, side)
{
    if(city >= 0 && city < PD_CITIES && gJailSideCellC[city][side] >= 0)
        return gJailSideCellC[city][side];

    return gJailSideCell[side];
}
// What to type for each city, so the list is also the instructions.
new const gJailCityShort[PD_CITIES][] = { "ls", "sf", "lv", "desert" };

new gJailDoorCP[PD_CITIES];
new Text3D:gJailDoorLbl[PD_CITIES];

// -----------------------------------------------------------------------------
//                   the escape siren, heard at every station
// -----------------------------------------------------------------------------
// It used to ring seventy metres round the spot the man went over the wall and
// nowhere else, which meant the only people who heard it were the ones already
// looking at him. An escape is news in Los Santos, San Fierro, Las Venturas and
// the desert alike, so it rings at every station door as well -- and it rings
// for about fifteen seconds rather than six, then stops.
//
// Here rather than in base_arrest, because that file is included first and the
// station doors are declared in this one.

#define JAIL_ALARM_RINGS    8       // two seconds apart: about fifteen seconds

forward Jail_AlarmAll(Float:x, Float:y, Float:z, world, left);
public Jail_AlarmAll(Float:x, Float:y, Float:z, world, left)
{
    if(left <= 0) return 1;

    foreach(new i : Player)
    {
        if(InDM[i] != 13) continue;

        new bool:hears = false;

        // Where he got out, for whoever was standing there.
        if(GetPlayerVirtualWorld(i) == world
            && IsPlayerInRangeOfPoint(i, JAIL_ALARM_RANGE, x, y, z)) hears = true;

        // And every station in the round, wherever the man listening is.
        if(!hears) for(new cc = 0; cc < PD_CITIES; cc++)
        {
            if(gJailDoor[cc][2] == 0.0) continue;    // no door set for that city

            if(IsPlayerInRangeOfPoint(i, JAIL_ALARM_RANGE,
                gJailDoor[cc][0], gJailDoor[cc][1], gJailDoor[cc][2]))
            {
                hears = true;
                break;
            }
        }

        if(hears) PlayerPlaySound(i, JAIL_ALARM_SOUND, x, y, z);
    }

    SetTimerEx("Jail_AlarmAll", 2000, false, "ffffi", x, y, z, world, left - 1);
    return 1;
}

// One of the three six-number spots, written only if it has been set.
stock Jail_SaveSpot(File:f, const name[], const Float:at[6])
{
    if(at[2] == 0.0) return 0;

    new line[140];

    format(line, sizeof(line), "%s %f %f %f %f %f %f\r\n", name,
        at[0], at[1], at[2], at[3], at[4], at[5]);

    fwrite(f, line);
    return 1;
}

stock Jail_Save()
{
    new File:f = fopen(JAIL_FILE, io_write), line[130];

    if(!f) return 0;

    format(line, sizeof(line), "cells %f %f %f %f %f %f\r\n",
        gJailAt[0], gJailAt[1], gJailAt[2], gJailAt[3], gJailAt[4], gJailAt[5]);

    fwrite(f, line);

    if(gJailOut[2] != 0.0)
    {
        format(line, sizeof(line), "out %f %f %f\r\n", gJailOut[0], gJailOut[1], gJailOut[2]);
        fwrite(f, line);
    }

    Jail_SaveSpot(f, "cells2", gJailCells);

    for(new i = 0; i < gJailCellN; i++)
    {
        format(line, sizeof(line), "cell %d %f %f %f %f %f %f\r\n", gJailCellNo[i],
            gJailCell[i][0], gJailCell[i][1], gJailCell[i][2],
            gJailCell[i][3], gJailCell[i][4], gJailCell[i][5]);

        fwrite(f, line);
    }

    for(new sd = 0; sd < JAIL_SIDES; sd++)
    {
        if(gJailSideCell[sd] < 0) continue;

        format(line, sizeof(line), "cellfor %s %d\r\n", gJailSideName[sd], gJailSideCell[sd]);
        fwrite(f, line);
    }

    for(new c = 0; c < PD_CITIES; c++)
        for(new sd = 0; sd < JAIL_SIDES; sd++)
        {
            if(gJailSideCellC[c][sd] < 0) continue;

            format(line, sizeof(line), "sidec %d %s %d\r\n", c, gJailSideName[sd], gJailSideCellC[c][sd]);
            fwrite(f, line);
        }
    Jail_SaveSpot(f, "free", gJailFree);
    Jail_SaveSpot(f, "esc", gJailEsc);

    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gJailFreeC[c][2] != 0.0)
        {
            format(line, sizeof(line), "freec %d %f %f %f %f %f %f\r\n", c,
                gJailFreeC[c][0], gJailFreeC[c][1], gJailFreeC[c][2],
                gJailFreeC[c][3], gJailFreeC[c][4], gJailFreeC[c][5]);

            fwrite(f, line);
        }

        if(gJailEscC[c][2] != 0.0)
        {
            format(line, sizeof(line), "escc %d %f %f %f %f %f %f\r\n", c,
                gJailEscC[c][0], gJailEscC[c][1], gJailEscC[c][2],
                gJailEscC[c][3], gJailEscC[c][4], gJailEscC[c][5]);

            fwrite(f, line);
        }
    }

    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gJailDoor[c][2] == 0.0) continue;

        format(line, sizeof(line), "door %d %f %f %f %f %f %f\r\n", c,
            gJailDoor[c][0], gJailDoor[c][1], gJailDoor[c][2],
            gJailDoor[c][3], gJailDoor[c][4], gJailDoor[c][5]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock Jail_Rebuild()
{
    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gJailDoorCP[c] != -1) { DestroyDynamicCP(gJailDoorCP[c]); gJailDoorCP[c] = -1; }

        if(gJailDoorLbl[c] != Text3D:INVALID_3DTEXT_ID)
        {
            DestroyDynamic3DTextLabel(gJailDoorLbl[c]);
            gJailDoorLbl[c] = Text3D:INVALID_3DTEXT_ID;
        }

        if(gJailDoor[c][2] == 0.0) continue;

        // In the world and interior it was set in -- these are inside a
        // station, which is a world of its own.
        gJailDoorCP[c] = CreateDynamicCP(gJailDoor[c][0], gJailDoor[c][1], gJailDoor[c][2],
            JAIL_CP_SIZE, floatround(gJailDoor[c][5]), floatround(gJailDoor[c][4]), -1, 30.0);

        gJailDoorLbl[c] = CreateDynamic3DTextLabel("Jails", 0xFFFFFFFF,
            gJailDoor[c][0], gJailDoor[c][1], gJailDoor[c][2] + 0.9, 12.0,
            INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0,
            floatround(gJailDoor[c][5]), floatround(gJailDoor[c][4]));
    }
    if(gJailOutPU != -1) { DestroyDynamicPickup(gJailOutPU); gJailOutPU = -1; }

    // The yellow arrow, in the cells own world and interior.
    if(gJailOut[2] != 0.0)
        // The same arrow the venues use, so a way out looks like a way out
        // wherever you meet one.
        gJailOutPU = CreateDynamicPickup(VEN_ARROW, 1, gJailOut[0], gJailOut[1], gJailOut[2],
            floatround(gJailAt[5]), floatround(gJailAt[4]), -1, 30.0);

    return 1;
}

stock Jail_Load()
{
    new File:f = fopen(JAIL_FILE, io_read), line[140];

    gJailCellN = 0;

    for(new c = 0; c < PD_CITIES; c++)
    {
        gJailDoorCP[c] = -1;
        gJailDoorLbl[c] = Text3D:INVALID_3DTEXT_ID;

        for(new i = 0; i < 6; i++) gJailDoor[c][i] = 0.0;
    }

    for(new c = 0; c < PD_CITIES; c++)
        for(new sd = 0; sd < JAIL_SIDES; sd++) gJailSideCellC[c][sd] = -1;

    new doors = 0;

    if(f)
    {
        while(fread(f, line))
        {
            new what[8], rest[120];

            // A lone "s" takes the whole line, not the first word -- so the
            // rest is asked for even though only the word is wanted here.
            if(sscanf(line, "s[8]S()[120]", what, rest)) continue;

            if(!strcmp(what, "cell", true))
            {
                if(gJailCellN >= JAIL_CELL_MAX) continue;

                new no; new Float:d[6];

                if(sscanf(rest, "dffffff", no, d[0], d[1], d[2], d[3], d[4], d[5])) continue;

                gJailCellNo[gJailCellN] = no;

                for(new k = 0; k < 6; k++) gJailCell[gJailCellN][k] = d[k];

                gJailCellN++;
            }
            else if(!strcmp(what, "sidec", true))
            {
                new c, sd[12], no;

                if(sscanf(rest, "ds[12]d", c, sd, no)) continue;
                if(c < 0 || c >= PD_CITIES) continue;

                for(new k = 0; k < JAIL_SIDES; k++)
                    if(!strcmp(sd, gJailSideName[k], true)) gJailSideCellC[c][k] = no;
            }
            else if(!strcmp(what, "cellfor", true))
            {
                new sd[12], no;

                if(sscanf(rest, "s[12]d", sd, no)) continue;

                for(new k = 0; k < JAIL_SIDES; k++)
                    if(!strcmp(sd, gJailSideName[k], true)) gJailSideCell[k] = no;
            }
            else if(!strcmp(what, "cells2", true))
            {
                sscanf(rest, "ffffff", gJailCells[0], gJailCells[1], gJailCells[2],
                    gJailCells[3], gJailCells[4], gJailCells[5]);
            }
            else if(!strcmp(what, "freec", true) || !strcmp(what, "escc", true))
            {
                new c; new Float:d[6];

                if(sscanf(rest, "dffffff", c, d[0], d[1], d[2], d[3], d[4], d[5])) continue;
                if(c < 0 || c >= PD_CITIES) continue;

                if(what[0] == 'f') for(new k = 0; k < 6; k++) gJailFreeC[c][k] = d[k];
                else for(new k = 0; k < 6; k++) gJailEscC[c][k] = d[k];
            }
            else if(!strcmp(what, "free", true))
            {
                sscanf(rest, "ffffff", gJailFree[0], gJailFree[1], gJailFree[2],
                    gJailFree[3], gJailFree[4], gJailFree[5]);
            }
            else if(!strcmp(what, "esc", true))
            {
                sscanf(rest, "ffffff", gJailEsc[0], gJailEsc[1], gJailEsc[2],
                    gJailEsc[3], gJailEsc[4], gJailEsc[5]);
            }
            else if(!strcmp(what, "out", true))
            {
                sscanf(line, "s[8]fff", what, gJailOut[0], gJailOut[1], gJailOut[2]);
            }
            else if(!strcmp(what, "cells", true))
            {
                sscanf(line, "s[8]ffffff", what,
                    gJailAt[0], gJailAt[1], gJailAt[2], gJailAt[3], gJailAt[4], gJailAt[5]);
            }
            else if(!strcmp(what, "door", true))
            {
                // Into a spare row first. Reading into row 0 and moving it
                // afterwards meant the second door overwrote the first before
                // it was moved, and Los Santos quietly lost its way down.
                new c; new Float:d[6];

                if(sscanf(rest, "dffffff", c, d[0], d[1], d[2], d[3], d[4], d[5])) continue;
                if(c < 0 || c >= PD_CITIES) continue;

                for(new k = 0; k < 6; k++) gJailDoor[c][k] = d[k];

                doors++;
            }
        }
        fclose(f);
    }

    Jail_Rebuild();

    printf("[JAIL] %d ways down, %d cell spots.", doors, gJailCellN);
    return doors;
}

// Any of the four spots, in the world and interior it was set in.
stock Jail_Move(playerid, const Float:at[6])
{
    if(at[2] == 0.0) return 0;

    SetPlayerInterior(playerid, floatround(at[4]));
    SetPlayerVirtualWorld(playerid, floatround(at[5]));

    SetPlayerPosition(playerid, at[0], at[1], at[2], at[3], floatround(at[4]));

    SetPlayerVirtualWorld(playerid, floatround(at[5]));

    // The round's fence does not reach the cells. A man arrested in the city
    // is still carrying a boundary the size of that city, and the cells sit at
    // (265, 77, 1001) -- nowhere near it -- so the game shouted STAY WITHIN
    // THE WORLD BOUNDARIES at him for every second he was held, and again in
    // every interior he passed through.
    //
    // Half a second, because the teleport above has not reached the client
    // yet and a fence drawn around where he *was* is the same bug again.
    SetTimerEx("Jail_BoundsBack", 500, false, "i", playerid);
    return 1;
}

// Wherever he has just been put, that is what the fence is set to.
forward Jail_BoundsBack(playerid);
public Jail_BoundsBack(playerid)
{
    if(!IsPlayerConnected(playerid)) return;

    // Indoors there is no boundary at all: every interior lies far outside
    // every city rectangle.
    if(GetPlayerInterior(playerid) != 0)
    {
        SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);
        return;
    }

    if(GetPlayerVirtualWorld(playerid) == 20 && CnrSideOf(playerid) != -1)
        CnrApplyBounds(playerid);
    else
        SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);
}

// The cop walking down: the room he arrives in.
stock Jail_Put(playerid) return Jail_Move(playerid, gJailAt);

// An arrested man: the cells themselves, which are not the same room.
stock Jail_PutCell(playerid)
{
    if(!Jail_Move(playerid, gJailCells)) return Jail_Move(playerid, gJailAt);

    return 1;
}

// Out after serving, and out after breaking out.
// A moment after the spawn, so whatever the ordinary spawn does is
// already done and does not put him back on the street.
forward Jail_BackInCell(playerid);
public Jail_BackInCell(playerid)
{
    if(!IsPlayerConnected(playerid)) return;
    if(pJail[playerid] <= 0) return;

    // A sentence belongs to the man who was arrested. A policeman carrying
    // one left over from an earlier life was being put in his own cells by
    // his own side -- so his is cleared instead of served.
    if(GetPVarInt(playerid, "Cop") != 0)
    {
        pJail[playerid] = 0;
        Arr_JailHudHide(playerid);
        return;
    }

    // He is in the round whether he asked to be or not: the clock does
    // not stop for a man who logs out.
    InDM[playerid] = 13;
    SetPVarInt(playerid, "Robber", 1);

    Jail_PutCell(playerid);
}

stock Jail_PutFree(playerid)
{
    // He comes out inside the station, and the way out of a station is an
    // arrow that only answers to somebody it thinks walked in. A man released
    // from the cells never did, so the arrow ignored him and he could stand
    // on it for as long as he liked. As far as the door is concerned he is
    // inside the station now, because he is.
    SetPVarInt(playerid, "PdInside", gCnrCity + 1);
    SetPVarInt(playerid, "PdCity", gCnrCity + 1);
    SetPVarInt(playerid, "PdBackWorld", 20);

    // Indoors has no city rectangle. Without this the round's bounds push him
    // back through the door he is trying to use.
    SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);

    if(Jail_Move(playerid, gJailFreeC[gCnrCity])) return 1;

    return Jail_Move(playerid, gJailFree);
}

stock Jail_PutEscaped(playerid)
{
    new ok = Jail_Move(playerid, gJailEscC[gCnrCity]);

    if(!ok) ok = Jail_Move(playerid, gJailEsc);

    // The round's world, not the one recorded against the escape spot. That
    // spot is placed with /setjailescape and remembers whichever world the
    // staff member happened to be standing in -- so a man came over the wall
    // invisible to everybody, and everybody invisible to him.
    //
    // Done here rather than in Jail_Move: that one also puts men INTO the
    // cells, and the cells have a world of their own that is right as it is.
    if(ok && InDM[playerid] == 13) SetPlayerVirtualWorld(playerid, 20);

    return ok;
}

// Called when the round moves to another city. Everybody still serving time
// is put in the new city's cells; the clock is not touched, so a man with
// forty seconds left still has forty seconds.
forward Jail_OnCityChanged();
public Jail_OnCityChanged()
{
    new moved = 0;

    foreach(new i : Player)
    {
        if(pJail[i] <= 0) continue;

        // Cuffed in the back of a car is not in a cell yet -- moving him would
        // take him out of the arrest that is still happening.
        if(GetPVarInt(i, "Cuffed")) continue;

        if(!Jail_PutInCell(i)) continue;

        SendClientMessage(i, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"Moved to this city's cells. "GREY_E"Your time carries over.");

        moved++;
    }

    if(moved) printf("[JAIL] %d prisoner(s) moved with the map.", moved);

    return 1;
}

// A cop walking into the ring goes down to have a look at them.
stock Jail_OnCP(playerid, checkpointid)
{
    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gJailDoorCP[c] == -1 || checkpointid != gJailDoorCP[c]) continue;

        if(GetPVarInt(playerid, "Cop") == 0)
            return Error(playerid, "The cells are for the police.");

        // Which door he came down by, so the arrow puts him back at it.
        SetPVarInt(playerid, "JailCameBy", c + 1);

        Jail_Put(playerid);

        SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "GREY_E"Down in the cells. "WHITE_E"The arrow"GREY_E" takes you back up.");

        return 1;
    }
    return 0;
}

// -----------------------------------------------------------------------------

CMD:setjailspawn(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:far;

    if(sscanf(params, "F(0.0)", far))
        return Usage(playerid, "/setjailspawn [metres ahead]  -  stand there, or look at it and say how far");

    if(far < 0.0 || far > 40.0) return Error(playerid, JAIL_FAR_BAD);

    Jail_SetSpot(playerid, gJailAt, far);

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The cells are here. "GREY_E"Interior %d, world %d. Everybody arrested lands on this spot.",
        floatround(gJailAt[4]), floatround(gJailAt[5]));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:setjaildoor(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    if(sscanf(params, "s[8]", city))
        return Usage(playerid, "/setjaildoor <ls/sf/lv/desert>  -  stand at the door inside the station");

    new c = PD_CityFromName(city);

    if(c == -1) return Usage(playerid, "/setjaildoor <ls/sf/lv/desert>");

    GetPlayerPos(playerid, gJailDoor[c][0], gJailDoor[c][1], gJailDoor[c][2]);
    GetPlayerFacingAngle(playerid, gJailDoor[c][3]);

    gJailDoor[c][4] = float(GetPlayerInterior(playerid));
    gJailDoor[c][5] = float(GetPlayerVirtualWorld(playerid));

    Jail_Save();
    Jail_Rebuild();

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The way down to the cells in the "YELLOW_E"%s "WHITE_E"station is here.",
        gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:jailhere(playerid)
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    Jail_Put(playerid);

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "GREY_E"This is where the arrested land.");
}


// Walking into the arrow. Prisoners are not let out by it -- they are serving
// time, and the arrow is a door, not a pardon.
stock Jail_OnPickup(playerid, pickupid)
{
    if(gJailOutPU == -1 || pickupid != gJailOutPU) return 0;

    if(pJail[playerid] > 0)
    {
        // Nothing on the screen. The cell door not opening is the answer.
        return 1;
    }

    new c = GetPVarInt(playerid, "JailCameBy") - 1;

    // Back to the door he came down by, or the first one set if he arrived
    // here some other way.
    if(c < 0 || c >= PD_CITIES || gJailDoor[c][2] == 0.0)
    {
        c = -1;

        for(new i = 0; i < PD_CITIES; i++)
            if(gJailDoor[i][2] != 0.0) { c = i; break; }
    }

    if(c == -1) return Error(playerid, "There is no way back up set yet.");

    DeletePVar(playerid, "JailCameBy");

    new Float:a = gJailDoor[c][3];

    SetPlayerInterior(playerid, floatround(gJailDoor[c][4]));

    // The round's world, not the door's. The world recorded against a jail
    // door is whichever one the staff member who placed it was standing in,
    // and a man released into that walks out invisible to Cops and Robbers
    // and the round invisible to him -- which is what happened to Zentrix.
    new rworld = (InDM[playerid] == 13) ? (20) : (floatround(gJailDoor[c][5]));

    SetPlayerVirtualWorld(playerid, rworld);

    // A step off the ring, so it does not send him straight back down.
    SetPlayerPosition(playerid,
        gJailDoor[c][0] + floatsin(a, degrees) * 2.0,
        gJailDoor[c][1] - floatcos(a, degrees) * 2.0,
        gJailDoor[c][2], a + 180.0, floatround(gJailDoor[c][4]));

    SetPlayerVirtualWorld(playerid, rworld);
    return 1;
}

CMD:setjailexit(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:far;

    if(sscanf(params, "F(0.0)", far))
        return Usage(playerid, "/setjailexit [metres ahead]  -  stand there, or look at it and say how far");

    if(far < 0.0 || far > 40.0) return Error(playerid, JAIL_FAR_BAD);

    GetPlayerPos(playerid, gJailOut[0], gJailOut[1], gJailOut[2]);

    if(far > 0.0)
    {
        new Float:cx, Float:cy, Float:cz, Float:fx, Float:fy, Float:fz;

        GetPlayerCameraPos(playerid, cx, cy, cz);
        GetPlayerCameraFrontVector(playerid, fx, fy, fz);

        gJailOut[0] = cx + fx * far;
        gJailOut[1] = cy + fy * far;
    }

    Jail_Save();
    Jail_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"The way out of the cells is here. "GREY_E"It puts a cop back at the door he came down by.");
}


// -----------------------------------------------------------------------------
//                          the other three spots
// -----------------------------------------------------------------------------

stock Jail_SetSpot(playerid, Float:at[6], Float:far = 0.0)
{
    GetPlayerPos(playerid, at[0], at[1], at[2]);
    GetPlayerFacingAngle(playerid, at[3]);

    at[4] = float(GetPlayerInterior(playerid));
    at[5] = float(GetPlayerVirtualWorld(playerid));

    // Looking through the bars rather than standing behind them.
    if(far > 0.0)
    {
        new Float:cx, Float:cy, Float:cz, Float:fx, Float:fy, Float:fz;

        GetPlayerCameraPos(playerid, cx, cy, cz);
        GetPlayerCameraFrontVector(playerid, fx, fy, fz);

        at[0] = cx + fx * far;
        at[1] = cy + fy * far;
        // at[2] is left alone: the floor you are on, not the one you can see.
    }

    Jail_Save();
    return 1;
}


CMD:setjailcells(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:far;

    if(sscanf(params, "F(0.0)", far))
        return Usage(playerid, "/setjailcells [metres ahead]  -  stand in them, or look in and say how far");

    if(far < 0.0 || far > 40.0) return Error(playerid, JAIL_FAR_BAD);

    Jail_SetSpot(playerid, gJailCells, far);

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"The cells are here. "GREY_E"Everybody arrested lands on this spot.");
}

CMD:setjailrelease(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    new Float:far;

    if(sscanf(params, "s[8]F(0.0)", city, far))
        return Usage(playerid, "/setjailrelease <ls/sf/lv/desert> [metres ahead]  -  where a man walks out in that city");

    new c = PD_CityFromName(city);

    if(c == -1) return Usage(playerid, "/setjailrelease <ls/sf/lv/desert> [metres ahead]");
    if(far < 0.0 || far > 40.0) return Error(playerid, JAIL_FAR_BAD);

    Jail_SetSpot(playerid, gJailFreeC[c], far);

    new t[170];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Released in "YELLOW_E"%s "WHITE_E"here. "GREY_E"Time served in that city puts him on this spot.",
        gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:setjailescape(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    new Float:far;

    if(sscanf(params, "s[8]F(0.0)", city, far))
        return Usage(playerid, "/setjailescape <ls/sf/lv/desert> [metres ahead]  -  where a break-out comes up in that city");

    new c = PD_CityFromName(city);

    if(c == -1) return Usage(playerid, "/setjailescape <ls/sf/lv/desert> [metres ahead]");
    if(far < 0.0 || far > 40.0) return Error(playerid, JAIL_FAR_BAD);

    Jail_SetSpot(playerid, gJailEscC[c], far);

    new t[170];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Break-outs in "YELLOW_E"%s "WHITE_E"come up here.",
        gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:deljaildoor(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    if(sscanf(params, "s[8]", city))
        return Usage(playerid, "/deljaildoor <ls/sf/lv/desert/all>  -  takes the Jails ring out of that station");

    if(!strcmp(city, "all", true))
    {
        for(new c = 0; c < PD_CITIES; c++)
            for(new k = 0; k < 6; k++) gJailDoor[c][k] = 0.0;

        Jail_Save();
        Jail_Rebuild();

        return SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"Every Jails ring is gone. "GREY_E"Nobody is stopped in a corridor any more.");
    }

    new c = PD_CityFromName(city);

    if(c == -1) return Usage(playerid, "/deljaildoor <ls/sf/lv/desert/all>");
    if(gJailDoor[c][2] == 0.0) return Error(playerid, "That station has no ring to take out.");

    for(new k = 0; k < 6; k++) gJailDoor[c][k] = 0.0;

    Jail_Save();
    Jail_Rebuild();

    new t[150];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The Jails ring in "YELLOW_E"%s "WHITE_E"is gone.", gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:jailspots(playerid)
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new s[1400], row[160];

    strcat(s, ""GREY_E"Spot\tWhere\tSet with\n");

    format(row, sizeof(row), ""WHITE_E"Cop arrives\t"GREY_E"%.0f %.0f\t/setjailspawn\n", gJailAt[0], gJailAt[1]);
    strcat(s, row);

    format(row, sizeof(row), ""WHITE_E"Cells\t"GREY_E"%.0f %.0f\t/setjailcells\n", gJailCells[0], gJailCells[1]);
    strcat(s, row);

    format(row, sizeof(row), ""WHITE_E"Way out arrow\t"GREY_E"%.0f %.0f\t/setjailexit\n", gJailOut[0], gJailOut[1]);
    strcat(s, row);

    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gJailFreeC[c][2] == 0.0)
            format(row, sizeof(row), ""WHITE_E"Released, %s\t"RED_E"not set\t"GREY_E"/setjailrelease %s\n", gPdCityName[c], gJailCityShort[c]);
        else
            format(row, sizeof(row), ""WHITE_E"Released, %s\t"GREY_E"%.0f %.0f\t/setjailrelease %s\n", gPdCityName[c], gJailFreeC[c][0], gJailFreeC[c][1], gJailCityShort[c]);

        strcat(s, row);

        if(gJailEscC[c][2] == 0.0)
            format(row, sizeof(row), ""WHITE_E"Escaped, %s\t"RED_E"not set\t"GREY_E"/setjailescape %s\n", gPdCityName[c], gJailCityShort[c]);
        else
            format(row, sizeof(row), ""WHITE_E"Escaped, %s\t"GREY_E"%.0f %.0f\t/setjailescape %s\n", gPdCityName[c], gJailEscC[c][0], gJailEscC[c][1], gJailCityShort[c]);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Jail", s, "Close", "");
}


// -----------------------------------------------------------------------------
//                          which cell, and whose
// -----------------------------------------------------------------------------

// Which side of the round a man is on. The flags are the ones the join code
// already sets; robbers carry 1, drug dealers 2 and gun dealers 3 in the same
// variable, which is why this is not a straight lookup.
stock Jail_SideOf(playerid)
{
    if(GetPVarInt(playerid, "Lawyer") != 0) return 5;

    new cop = GetPVarInt(playerid, "Cop");

    if(cop == 2) return 2;              // swat
    if(cop != 0) return 0;              // cops

    switch(GetPVarInt(playerid, "Robber"))
    {
        case 1: return 1;               // robbers
        case 2: return 3;               // drug dealers
        case 3: return 4;               // gun dealers
    }
    return -1;
}

// A spot in the cell that side belongs in, picked at random among the spots
// carrying that number. Returns 0 when there is none, so the caller can fall
// back to the single old spot.
stock Jail_CellCity(i)
{
    new world = floatround(gJailCell[i][5]);

    for(new c = 0; c < PD_CITIES; c++)
    {
        if(world != PD_WORLD_BASE + c) continue;
        if(floatround(gJailCell[i][4]) != gPdInterior[c]) continue;

        return c;
    }
    return -1;      // the prison, which belongs to no one station
}

stock Jail_PutInCell(playerid)
{
    new sd = Jail_SideOf(playerid);

    if(sd < 0 || sd >= JAIL_SIDES) return 0;

    // The station's own number where it has one, the prison's otherwise. They
    // are not the same number, so the shared spots are looked up under the
    // shared one -- cell 2 in the desert is not cell 2 in the prison.
    new no = Jail_SideCell(gCnrCity, sd), shareno = gJailSideCell[sd];

    if(no < 0 && shareno < 0) return 0;

    new pick[JAIL_CELL_MAX], n = 0, share[JAIL_CELL_MAX], sn = 0;

    for(new i = 0; i < gJailCellN; i++)
    {
        new cc = Jail_CellCity(i);

        if(cc == gCnrCity && gJailCellNo[i] == no) pick[n++] = i;
        else if(cc == -1 && gJailCellNo[i] == shareno) share[sn++] = i;
    }

    // Its own station first, the shared prison after.
    if(n) return Jail_Move(playerid, gJailCell[pick[random(n)]]);
    if(sn) return Jail_Move(playerid, gJailCell[share[random(sn)]]);

    return Jail_PutAnyCell(playerid);
}

// Anywhere in this station, whatever the room is numbered and whatever he was
// arrested as. This is the ordinary way in: /addjailspawn puts spots down and
// nothing has to be told who belongs in which of them.
stock Jail_PutAnyCell(playerid)
{
    new pick[JAIL_CELL_MAX], n = 0, share[JAIL_CELL_MAX], sn = 0;

    for(new i = 0; i < gJailCellN; i++)
    {
        new cc = Jail_CellCity(i);

        if(cc == gCnrCity) pick[n++] = i;
        else if(cc == -1) share[sn++] = i;
    }

    if(n) return Jail_Move(playerid, gJailCell[pick[random(n)]]);
    if(sn) return Jail_Move(playerid, gJailCell[share[random(sn)]]);

    return 0;
}

CMD:addjailcell(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gJailCellN >= JAIL_CELL_MAX) return Error(playerid, "That is as many cell spots as there is room for.");

    new no;

    new Float:far;

    if(sscanf(params, "dF(0.0)", no, far))
        return Usage(playerid, "/addjailcell <cell number> [metres ahead]  -  stand in it, or look into it and say how far");

    if(no < 1 || no > 99) return Error(playerid, "Cell numbers run from 1 to 99.");
    if(far < 0.0 || far > 40.0) return Error(playerid, "Between nothing and forty metres ahead.");

    Jail_SetSpot(playerid, gJailCell[gJailCellN]);

    // Looking through the bars: the spot goes out along the line of sight
    // rather than under your feet.
    if(far > 0.0)
    {
        new Float:cx, Float:cy, Float:cz, Float:fx, Float:fy, Float:fz;

        GetPlayerCameraPos(playerid, cx, cy, cz);
        GetPlayerCameraFrontVector(playerid, fx, fy, fz);

        gJailCell[gJailCellN][0] = cx + fx * far;
        gJailCell[gJailCellN][1] = cy + fy * far;

        // The floor is the one you are standing on, not the one you are
        // looking at -- a camera pointed slightly down would sink the spot.
        new Float:px, Float:py, Float:pz;

        GetPlayerPos(playerid, px, py, pz);
        gJailCell[gJailCellN][2] = pz;
    }
    gJailCellNo[gJailCellN] = no;
    gJailCellN++;

    Jail_Save();

    new t[200], n = 0;

    for(new i = 0; i < gJailCellN; i++) if(gJailCellNo[i] == no) n++;

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Cell "YELLOW_E"%d "WHITE_E"has "YELLOW_E"%d "WHITE_E"spot%s at "YELLOW_E"%.1f %.1f"WHITE_E". "GREY_E"Say it again for another; "WHITE_E"/jailtest %d"GREY_E" stands you in it.",
        no, n, (n == 1) ? ("") : ("s"),
        gJailCell[gJailCellN - 1][0], gJailCell[gJailCellN - 1][1], no);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// A room in the station you are standing in. The number is yours to organise
// with -- it is how a room is listed and how it is deleted -- and it has no
// effect on who lands where. Say it three or four times in the same room so
// two men arrested at once are not put on the same tile.
// Drops spot i and closes the gap. The order of the list means nothing --
// a man is put in a random one -- so the last is simply moved into the hole.
stock Jail_DropSpot(i)
{
    if(i < 0 || i >= gJailCellN) return 0;

    for(new k = i; k < gJailCellN - 1; k++)
    {
        gJailCellNo[k] = gJailCellNo[k + 1];

        for(new j = 0; j < 6; j++) gJailCell[k][j] = gJailCell[k + 1][j];
    }
    gJailCellN--;
    return 1;
}

// The nearest spot to where you are standing, or -1.
stock Jail_NearestSpot(playerid, &Float:away)
{
    new Float:px, Float:py, Float:pz, best = -1;

    GetPlayerPos(playerid, px, py, pz);

    away = 9999.0;

    for(new i = 0; i < gJailCellN; i++)
    {
        // A spot in another world is not near you however close the numbers
        // look -- two interiors sit on top of each other.
        if(floatround(gJailCell[i][5]) != GetPlayerVirtualWorld(playerid)) continue;

        new Float:d = VectorSize(px - gJailCell[i][0], py - gJailCell[i][1], pz - gJailCell[i][2]);

        if(d >= away) continue;

        away = d;
        best = i;
    }
    return best;
}

// Takes away the one nearest you. This is what tidies up the rough spot placed
// from outside the bars once you have walked in and put a proper one down.
CMD:deljailspawn(playerid)
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:away, i = Jail_NearestSpot(playerid, away);

    if(i == -1) return Error(playerid, "No jail spot in this room at all.");
    if(away > 12.0) return Error(playerid, "The nearest jail spot is too far to be the one you mean.");

    new no = gJailCellNo[i], t[180];

    Jail_DropSpot(i);
    Jail_Save();

    new n = 0;

    for(new k = 0; k < gJailCellN; k++) if(gJailCellNo[k] == no) n++;

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Gone, "YELLOW_E"%.1fm "WHITE_E"away. "WHITE_E"Room "YELLOW_E"%d "WHITE_E"has "YELLOW_E"%d "WHITE_E"left.",
        away, no, n);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// =============================================================================
// the old prison, taken out
// =============================================================================
// Everything that belonged to the separate prison interior rather than to a
// station: the shared room spots, the room an arrested man used to land in,
// and the spot the police ring dropped a cop at.
//
// It refuses while any station is still empty, and that guard is the whole
// point of the command. Clear the prison before the four stations are done and
// an arrest in the unfinished one has nowhere to go -- which in SA-MP means
// the middle of the sea at nought, nought, nought.
CMD:clearprisonspawns(playerid)
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new missing[64], mn = 0;

    for(new c = 0; c < PD_CITIES; c++)
    {
        new n = 0;

        for(new i = 0; i < gJailCellN; i++) if(Jail_CellCity(i) == c) n++;

        if(n) continue;

        if(mn) strcat(missing, ", ");

        strcat(missing, gPdCityName[c]);
        mn++;
    }

    if(mn)
    {
        new w[190];

        format(w, sizeof(w), ""RED_E"Server: "WHITE_E"Not yet -- "YELLOW_E"%s "WHITE_E"%s no cells. "GREY_E"The prison is what catches an arrest there.",
            missing, (mn == 1) ? ("has") : ("have"));

        SendClientMessage(playerid, COLOR_GREY, w);
        return 1;
    }

    new gone = 0;

    for(new i = gJailCellN - 1; i >= 0; i--)
    {
        if(Jail_CellCity(i) != -1) continue;

        Jail_DropSpot(i);
        gone++;
    }

    for(new k = 0; k < 6; k++) { gJailCells[k] = 0.0; gJailAt[k] = 0.0; }

    Jail_Save();

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The prison is out. "YELLOW_E"%d "WHITE_E"shared spots gone. "GREY_E"Every arrest now lands in the station that made it.", gone);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:addjailspawn(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gJailCellN >= JAIL_CELL_MAX) return Error(playerid, "That is as many jail spots as there is room for.");

    new no;
    new Float:far;

    if(sscanf(params, "dF(0.0)", no, far))
        return Usage(playerid, "/addjailspawn <room number> [metres ahead]  -  stand in it, or look in and say how far");

    if(no < 1 || no > 99) return Error(playerid, "Room numbers run from 1 to 99.");
    if(far < 0.0 || far > 40.0) return Error(playerid, JAIL_FAR_BAD);

    Jail_SetSpot(playerid, gJailCell[gJailCellN], far);

    gJailCellNo[gJailCellN] = no;
    gJailCellN++;

    // Which station it landed in is read back from the spot rather than typed,
    // so it cannot disagree with where you were standing.
    new c = Jail_CellCity(gJailCellN - 1), t[200], n = 0;

    for(new i = 0; i < gJailCellN; i++)
        if(gJailCellNo[i] == no && Jail_CellCity(i) == c) n++;

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Room "YELLOW_E"%d "WHITE_E"in "YELLOW_E"%s "WHITE_E"has "YELLOW_E"%d "WHITE_E"spot%s. "GREY_E"Say it again for another; "WHITE_E"/jailspawns"GREY_E" lists them.",
        no, (c == -1) ? ("the prison") : (gPdCityName[c]), n, (n == 1) ? ("") : ("s"));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Which room numbers are taken, where, and how many spots each has.
CMD:jailspawns(playerid)
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gJailCellN < 1) return Error(playerid, "No jail spots have been set anywhere yet.");

    new list[1400], row[150];

    strcat(list, ""GREY_E"Station\tRoom\tSpots\n");

    // Once per station, once per room, counted rather than listed -- forty
    // spots is four rooms worth and a page of forty lines helps nobody.
    for(new c = -1; c < PD_CITIES; c++)
    {
        for(new no = 1; no <= 99; no++)
        {
            new n = 0;

            for(new i = 0; i < gJailCellN; i++)
                if(gJailCellNo[i] == no && Jail_CellCity(i) == c) n++;

            if(!n) continue;

            format(row, sizeof(row), ""WHITE_E"%s\t"YELLOW_E"%d\t%s%d\n",
                (c == -1) ? ("the prison") : (gPdCityName[c]), no,
                (n < 3) ? (RED_E) : (WHITE_E), n);

            if(strlen(list) < 1200) strcat(list, row);
        }
    }

    strcat(list, "\n"GREY_E"Red is under three spots -- two men arrested together can land\n");
    strcat(list, ""GREY_E"on the same tile. "WHITE_E"/addjailspawn <room>"GREY_E" in the same room adds one.");

    ShowPlayerDialog(playerid, 9715, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Jail spawns", list, "OK", "");
    return 1;
}

CMD:setcellfor(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new sd[12], no, city[8];

    if(sscanf(params, "s[12]dS()[8]", sd, no, city))
        return Usage(playerid, "/setcellfor <cops/robbers/swat/drugs/guns/lawyers> <cell> [city]  -  no city means the prison");

    new k = -1;

    for(new i = 0; i < JAIL_SIDES; i++)
        if(!strcmp(sd, gJailSideName[i], true)) k = i;

    if(k == -1) return Usage(playerid, "/setcellfor <cops/robbers/swat/drugs/guns/lawyers> <cell> [city]");

    new c = -1;

    if(city[0] != EOS)
    {
        c = PD_CityFromName(city);

        if(c == -1) return Usage(playerid, "/setcellfor <side> <cell> <ls/sf/lv/desert>  -  or leave the city off for the prison");
    }

    if(c == -1) gJailSideCell[k] = no;
    else gJailSideCellC[c][k] = no;

    Jail_Save();

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"go to cell "YELLOW_E"%d "GREY_E"in the "YELLOW_E"%s"GREY_E".",
        gJailSideName[k], no, (c == -1) ? ("prison") : (gPdCityName[c]));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:jailcells(playerid)
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new s[1300], row[130];

    strcat(s, ""GREY_E"Side\tPrison cell\tSpots\tDesert cell\tSpots\n");

    for(new i = 0; i < JAIL_SIDES; i++)
    {
        if(gJailSideCell[i] < 0)
        {
            format(row, sizeof(row), ""WHITE_E"%s\t"RED_E"not set\t-\t-\t-\n", gJailSideName[i]);
            strcat(s, row);
            continue;
        }

        new shared = 0, own[PD_CITIES];

        for(new k = 0; k < gJailCellN; k++)
        {
            new cc = Jail_CellCity(k);

            if(cc == -1)
            {
                if(gJailCellNo[k] == gJailSideCell[i]) shared++;
            }
            else if(gJailCellNo[k] == Jail_SideCell(cc, i)) own[cc]++;
        }

        // Nothing of its own in the desert means an arrest there ends up in the
        // prison, which is a long way from the station that made it.
        format(row, sizeof(row), ""WHITE_E"%s\t"YELLOW_E"%d\t"GREY_E"%d\t%s%d\t%d\n",
            gJailSideName[i], gJailSideCell[i], shared,
            (own[3] == 0) ? (RED_E) : (YELLOW_E), Jail_SideCell(3, i), own[3]);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Cells", s, "Close", "");
}

CMD:deljailcell(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new no;

    if(sscanf(params, "d", no)) return Usage(playerid, "/deljailcell <cell number>  -  clears that cell where you are standing");

    // Cell 2 in the desert and cell 2 in the prison are different rooms. Only
    // the ones in the world you are standing in go, so clearing a station's
    // cells cannot empty the prison by accident.
    new here = -1, world = GetPlayerVirtualWorld(playerid);

    for(new c = 0; c < PD_CITIES; c++) if(world == PD_WORLD_BASE + c) here = c;

    new gone = 0;

    for(new i = gJailCellN - 1; i >= 0; i--)
    {
        if(gJailCellNo[i] != no) continue;
        if(Jail_CellCity(i) != here) continue;

        for(new k = i; k < gJailCellN - 1; k++)
        {
            gJailCellNo[k] = gJailCellNo[k + 1];

            for(new j = 0; j < 6; j++) gJailCell[k][j] = gJailCell[k + 1][j];
        }

        gJailCellN--;
        gone++;
    }

    Jail_Save();

    new t[150];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Cell "YELLOW_E"%d "WHITE_E"in the "YELLOW_E"%s"WHITE_E": "YELLOW_E"%d "WHITE_E"spot%s gone.",
        no, (here == -1) ? ("prison") : (gPdCityName[here]), gone, (gone == 1) ? ("") : ("s"));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// Puts you in a cell so you can see where you have put it. The only way to
// check a spot behind a door that does not open.
CMD:jailtest(playerid, params[])
{
    if(pAdmin[playerid] < JAIL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new no;

    if(sscanf(params, "d", no))
        return Usage(playerid, "/jailtest <room number>  -  stands you in it, in the station you are in");

    new here = -1, world = GetPlayerVirtualWorld(playerid);

    for(new c = 0; c < PD_CITIES; c++) if(world == PD_WORLD_BASE + c) here = c;

    new pick[JAIL_CELL_MAX], n = 0, any[JAIL_CELL_MAX], an = 0;

    for(new i = 0; i < gJailCellN; i++)
    {
        if(gJailCellNo[i] != no) continue;

        if(Jail_CellCity(i) == here) pick[n++] = i;
        else any[an++] = i;
    }

    // This station if it has that room. Somewhere else only if it has not,
    // because being shown the wrong station beats being shown nothing.
    if(!n && an)
    {
        for(new k = 0; k < an; k++) pick[k] = any[k];

        n = an;

        SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "GREY_E"This station has no room by that number. "WHITE_E"Showing another station's.");
    }

    if(!n) return Error(playerid, "No spot carries that number yet.");

    new i = pick[random(n)];

    Jail_Move(playerid, gJailCell[i]);

    new t[170];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Room "YELLOW_E"%d"WHITE_E", one of "YELLOW_E"%d "WHITE_E"spots. "GREY_E"Wrong? "WHITE_E"/deljailcell %d"GREY_E" here and place it again.",
        no, n, no);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
