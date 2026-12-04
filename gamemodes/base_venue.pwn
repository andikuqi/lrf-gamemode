// =============================================================================
//                     Doors into the rooms the game already has
// =============================================================================
// San Andreas ships with casinos, shops, restaurants and clubs, and Las
// Venturas has doors into all of them. The other two cities have the same
// buildings and no way in, because the mode was only ever played in one city.
//
// Nothing here builds a room. Every one of them already exists; what is missing
// is a doorstep in Los Santos or San Fierro that leads to it. So this is three
// positions and a name: where the door is, where you arrive, and where the way
// out stands. All three are set by standing on them.
//
// Doors that carry the same name are the same place. Three Cluckin' Bells in
// three cities are one room reached from three streets, so the inside is set
// once and every door that shares the name is finished with it. That is what
// makes filling out two more cities a matter of walking to a door and typing
// the name, with nothing to set up afterwards.

#define VEN_MAX             150     // worlds 800-949; houses start at 1000
#define VEN_FILE            "venues.txt"

// Cops and Robbers. The doors, their names and their dots exist here and
// nowhere else; freeroam has no use for a clothes shop.
#define VEN_WORLD           20
#define VEN_STAFF_LEVEL     8
#define VEN_WORLD_BASE      800
// The marker the gamemode already uses on a door -- the PD, the gun den and
// the drug den all have this one, so a shop having it too reads as a door.
#define VEN_DOOR_MARK       19607
#define VEN_ARROW           1318    // the yellow way out
#define VEN_CP_SIZE         1.6     // the red ring outside
// Icon 0 is the plain dot, and the only icon the colour argument applies to.
// Yellow, because that is what the sex shops are marked with.
#define VEN_DOT_COLOUR      0xFFFF00FF
#define VEN_ROB_FILE        "venue_rob.txt"
#define VEN_ROB_SIZE        1.4
#define VEN_ROB_SECONDS     60      // banks take 40; see cmd_rob

new Float:gVenRob[VEN_MAX][3];      // the till, per room, 0 where there is none
new gVenRobCP[VEN_MAX];

#define VEN_ICON_RANGE      250.0
#define VEN_PAGE            25      // rows per page; a dialog holds about 4000 bytes

enum e_Venue
{
    vName[28],

    Float:vDoor[4],             // x, y, z, angle -- out in the city
    Float:vIn[5],               // x, y, z, angle, interior
    Float:vOut[3],              // where the arrow stands inside

    vIcon,                      // what it looks like on the radar

    vDoorCP,
    vDoorPU,
    vMapIcon,
    vOutPU,
    Text3D:vLabel
};

new gVen[VEN_MAX][e_Venue];
new gVenN;

// San Andreas has an icon for most of these already. Guessing from the name
// costs nothing and is right nearly every time; /setvenueicon fixes the rest.
stock Ven_IconFor(const name[])
{
    if(strfind(name, "Ammu", true) != -1) return 6;
    if(strfind(name, "Cluckin", true) != -1) return 14;
    if(strfind(name, "Burger", true) != -1) return 10;
    if(strfind(name, "PIZZA", true) != -1) return 29;
    if(strfind(name, "Clothes", true) != -1) return 45;
    if(strfind(name, "laps", true) != -1) return 45;
    if(strfind(name, "Binco", true) != -1) return 45;
    if(strfind(name, "BET", true) != -1) return 33;
    if(strfind(name, "Club", true) != -1) return 48;
    if(strfind(name, "Pig Pen", true) != -1) return 48;
    if(strfind(name, "Bottle", true) != -1) return 49;
    if(strfind(name, "Ring", true) != -1) return 17;
    if(strfind(name, "24/7", true) != -1) return 17;

    if(strfind(name, "Hospital", true) != -1) return 22;
    if(strfind(name, "City Hall", true) != -1) return 36;
    if(strfind(name, "Casino", true) != -1) return 25;
    if(strfind(name, "Sex", true) != -1) return 21;
    if(strfind(name, "Pawn", true) != -1) return 37;
    if(strfind(name, "Electronic", true) != -1) return 47;
    if(strfind(name, "Mechanic", true) != -1) return 27;
    if(strfind(name, "Sachs", true) != -1) return 45;
    if(strfind(name, "Victim", true) != -1) return 45;
    if(strfind(name, "Urban", true) != -1) return 45;

    return 1;   // a plain white square for anything unrecognised
}

// The first door with this name owns the room; the rest borrow it.
// Which door owns the room this one opens onto.
//
// The name is the usual answer: every Cluckin' Bell is the same shop inside.
// But the four City Halls have four different names and one room between them,
// and until now that meant four separate ways out of the same place -- set one
// and the other three were still unfinished.
//
// So the room itself counts as well. Two doors landing on the same spot in the
// same interior are two doors into one room, whatever they are called, and the
// way out belongs to the room.
stock Ven_Group(i)
{
    for(new g = 0; g < i; g++)
    {
        if(!strcmp(gVen[g][vName], gVen[i][vName], true)) return g;

        // Same arrival, same interior -- the same room by any name.
        if(gVen[i][vIn][2] == 0.0 || gVen[g][vIn][2] == 0.0) continue;
        if(gVen[g][vIn][4] != gVen[i][vIn][4]) continue;

        if(VectorSize(gVen[g][vIn][0] - gVen[i][vIn][0],
                      gVen[g][vIn][1] - gVen[i][vIn][1],
                      gVen[g][vIn][2] - gVen[i][vIn][2]) < 0.5) return g;
    }

    return i;
}

// -----------------------------------------------------------------------------

stock Ven_Err(playerid, const text[])
{
    SendClientMessage(playerid, COLOR_GREY, text);
    return 1;
}

stock Ven_Save()
{
    new File:f = fopen(VEN_FILE, io_write), line[220];

    if(!f) return 0;

    for(new i = 0; i < gVenN; i++)
    {
        format(line, sizeof(line), "%f %f %f %f %f %f %f %f %f %f %f %f %d %s\r\n",
            gVen[i][vDoor][0], gVen[i][vDoor][1], gVen[i][vDoor][2], gVen[i][vDoor][3],
            gVen[i][vIn][0], gVen[i][vIn][1], gVen[i][vIn][2], gVen[i][vIn][3], gVen[i][vIn][4],
            gVen[i][vOut][0], gVen[i][vOut][1], gVen[i][vOut][2],
            gVen[i][vIcon], gVen[i][vName]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock Ven_Rebuild()
{
    for(new i = 0; i < VEN_MAX; i++)
    {
        if(gVen[i][vDoorCP] != -1) { DestroyDynamicCP(gVen[i][vDoorCP]); gVen[i][vDoorCP] = -1; }
        if(gVen[i][vDoorPU] != -1) { DestroyDynamicPickup(gVen[i][vDoorPU]); gVen[i][vDoorPU] = -1; }
        if(gVen[i][vMapIcon] != -1) { DestroyDynamicMapIcon(gVen[i][vMapIcon]); gVen[i][vMapIcon] = -1; }
        if(gVen[i][vOutPU] != -1) { DestroyDynamicPickup(gVen[i][vOutPU]); gVen[i][vOutPU] = -1; }

        if(gVen[i][vLabel] != Text3D:INVALID_3DTEXT_ID)
        {
            DestroyDynamic3DTextLabel(gVen[i][vLabel]);
            gVen[i][vLabel] = Text3D:INVALID_3DTEXT_ID;
        }

        if(i >= gVenN) continue;

        // The door belongs to Cops and Robbers and to nothing else. In
        // freeroam these are a radar full of dots nobody can use: the tills,
        // the robberies and the police that answer them are all in world 20.
        if(gVen[i][vDoor][2] != 0.0)
        {
            gVen[i][vDoorCP] = CreateDynamicCP(
                gVen[i][vDoor][0], gVen[i][vDoor][1], gVen[i][vDoor][2] + 1.0,
                VEN_CP_SIZE, VEN_WORLD, -1, -1, 40.0);

            gVen[i][vLabel] = CreateDynamic3DTextLabel(gVen[i][vName], 0xFFFFFFFF,
                gVen[i][vDoor][0], gVen[i][vDoor][1], gVen[i][vDoor][2] + 1.9, 16.0,
                INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, VEN_WORLD);

            if(gVen[i][vIcon] > 0)
                gVen[i][vMapIcon] = CreateDynamicMapIcon(
                    gVen[i][vDoor][0], gVen[i][vDoor][1], gVen[i][vDoor][2],
                    gVen[i][vIcon], VEN_DOT_COLOUR, VEN_WORLD, -1, -1, VEN_ICON_RANGE, MAPICON_LOCAL);
        }

        // The way out stands inside, once per room rather than once per door.
        //
        // Except where the game already has one. Several of these rooms came
        // with their own arrow on the doorway, and a second one two metres
        // away at the spot you arrive on is just clutter. Where the game has
        // an arrow, that is the way out, and this only remembers where it is.
        if(gVen[i][vOut][2] != 0.0 && Ven_Group(i) == i)
        {
            new Float:ex, Float:ey, Float:ez;

            if(Exits_NearAny(gVen[i][vOut][0], gVen[i][vOut][1], gVen[i][vOut][2], ex, ey, ez))
            {
                gVen[i][vOut][0] = ex, gVen[i][vOut][1] = ey, gVen[i][vOut][2] = ez;
            }
            else gVen[i][vOutPU] = CreateDynamicPickup(VEN_ARROW, 1,
                gVen[i][vOut][0], gVen[i][vOut][1], gVen[i][vOut][2],
                VEN_WORLD_BASE + i, floatround(gVen[i][vIn][4]), -1, 40.0);
        }
    }
    return 1;
}

stock Ven_Load()
{
    new File:f = fopen(VEN_FILE, io_read), line[220];

    gVenN = 0;

    for(new i = 0; i < VEN_MAX; i++)
    {
        gVen[i][vDoorCP] = -1;
        gVen[i][vDoorPU] = -1;
        gVen[i][vMapIcon] = -1;
        gVen[i][vOutPU] = -1;
        gVen[i][vLabel] = Text3D:INVALID_3DTEXT_ID;
    }

    if(f)
    {
        while(fread(f, line) && gVenN < VEN_MAX)
        {
            new Float:d[4], Float:in[5], Float:o[3], icon, nm[28];

            // With an icon, or without it for anything written before there
            // was one. Read into temporaries either way: sscanf fills its
            // outputs as it goes and leaves the mess behind when it fails.
            if(!sscanf(line, "ffffffffffffdS()[28]",
                d[0], d[1], d[2], d[3], in[0], in[1], in[2], in[3], in[4],
                o[0], o[1], o[2], icon, nm))
            {
            }
            else if(!sscanf(line, "ffffffffffffS()[28]",
                d[0], d[1], d[2], d[3], in[0], in[1], in[2], in[3], in[4],
                o[0], o[1], o[2], nm))
            {
                icon = Ven_IconFor(nm);
            }
            else continue;

            for(new k = 0; k < 4; k++) gVen[gVenN][vDoor][k] = d[k];
            for(new k = 0; k < 5; k++) gVen[gVenN][vIn][k] = in[k];
            for(new k = 0; k < 3; k++) gVen[gVenN][vOut][k] = o[k];

            gVen[gVenN][vIcon] = icon;
            format(gVen[gVenN][vName], 28, "%s", nm);

            gVenN++;
        }
        fclose(f);
    }

    Ven_Rebuild();

    // A probe, not a feature: the rings are reported to be created, so either
    // the streamer refused them or something else is taking the one slot the
    // client has. This says which.
    new made = 0, bad = 0;

    for(new i = 0; i < gVenN; i++)
    {
        if(gVen[i][vDoor][2] == 0.0) continue;

        if(gVen[i][vDoorCP] == INVALID_STREAMER_ID || gVen[i][vDoorCP] == -1)
        {
            bad++;
            printf("[VENPROBE] %s got no ring (id %d).", gVen[i][vName], _:gVen[i][vDoorCP]);
        }
        else made++;
    }

    printf("[VENPROBE] %d rings made, %d refused. Streamer holds %d checkpoints, cap %d.",
        made, bad, Streamer_GetUpperBound(STREAMER_TYPE_CP), Streamer_GetMaxItems(STREAMER_TYPE_CP));

    printf("[VENUES] %d doors.", gVenN);
    return gVenN;
}

// -----------------------------------------------------------------------------

// One step along the way somebody is already looking.
//
// A door's position is where the ring is, and the ring is the thing you leave
// by -- so arriving on it means standing in the doorway with the exit live
// under your feet. A metre forward is inside the room, facing in.
//
// Facing angle 0 is north in San Andreas, so forward is (-sin, +cos).
stock Float:Door_StepX(Float:x, Float:a, Float:d = 1.0) return x - floatsin(a, degrees) * d;
stock Float:Door_StepY(Float:y, Float:a, Float:d = 1.0) return y + floatcos(a, degrees) * d;

stock Ven_Enter(playerid, i)
{
    if(i < 0 || i >= gVenN) return 0;

    new g = Ven_Group(i);   // the door may be one of several into one room

    if(gVen[g][vIn][2] == 0.0) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"This place is not finished yet.");

    // Which door they came in by. Ven_OnNear will not use it again until they
    // have stepped away from it, or leaving would drop them on the doorstep
    // and be read as walking in.
    SetPVarInt(playerid, "VenDoorArm", i + 1);

    // Where they were standing, so the way out brings them back to it rather
    // than to whichever door the venue was first built for.
    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // One step back from where he stood, turned away from the door. It was
    // two, which put him far enough out to look like he had been shoved.
    SetPVarFloat(playerid, "VenBackX", x + floatsin(a, degrees) * 1.0);
    SetPVarFloat(playerid, "VenBackY", y - floatcos(a, degrees) * 1.0);
    SetPVarFloat(playerid, "VenBackZ", z);
    SetPVarFloat(playerid, "VenBackA", a + 180.0);
    SetPVarInt(playerid, "VenBackWorld", GetPlayerVirtualWorld(playerid));
    SetPVarInt(playerid, "VenIn", i + 1);

    // Robbable, unless it is the lawyers' building. 900 and up is a venue, and
    // GetStoreName reads the name back out of it.
    if(strfind(gVen[g][vName], "City Hall", true) == -1)
        SetPVarInt(playerid, "InStore", 900 + g);

    SetPlayerVirtualWorld(playerid, VEN_WORLD_BASE + g);
    // The 0 at the end is freezeplayer: send the room ahead of them, but do
    // not hold them still for it. A position set on a frozen player is undone
    // by the client's next sync.
    Streamer_UpdateEx(playerid, gVen[g][vIn][0], gVen[g][vIn][1], gVen[g][vIn][2],
        VEN_WORLD_BASE + g, floatround(gVen[g][vIn][4]), -1, -1, 0);

    // The fence comes down BEFORE he moves, not after.
    //
    // Cops and Robbers fences each round into its city, and every one of these
    // rooms is where the game keeps its interiors -- a thousand metres outside
    // that fence. Opening it afterwards left a gap in which his client held
    // the city's box and he was standing well outside it, and it shouted STAY
    // WITHIN WORLD BOUNDARIES at a man walking through a door.
    CnrApplyBounds(playerid);

    // A step past the ring, facing the way the ring faces -- into the room.
    SetPlayerPosition(playerid,
        Door_StepX(gVen[g][vIn][0], gVen[g][vIn][3]),
        Door_StepY(gVen[g][vIn][1], gVen[g][vIn][3]),
        gVen[g][vIn][2], gVen[g][vIn][3], floatround(gVen[g][vIn][4]));

    SetPlayerVirtualWorld(playerid, VEN_WORLD_BASE + g);

    SetPVarInt(playerid, "VenDeaf", gettime() + 2);
    DeletePVar(playerid, "VenArmed");
    return 1;
}

// Half a second after the way out, when he is where he thinks he is.
forward Ven_BoundsBack(playerid);
public Ven_BoundsBack(playerid)
{
    if(!IsPlayerConnected(playerid)) return;

    // Open, and nothing more. Arr_BoundsTick asks twice before it hands
    // anybody a box and never hands one to a man standing outside it, so
    // leaving a venue opens the bounds and lets that tick put them back when
    // he is really where the server thinks he is.
    //
    // Half a second was not always enough: the client is still arriving, the
    // box lands around somewhere he has left, and he is told to stay inside it.
    // So this now goes through the one place every other door goes through,
    // which opens the fence and leaves the drawing to the tick.
    CnrApplyBounds(playerid);
}

stock Ven_Leave(playerid)
{
    if(!GetPVarInt(playerid, "VenIn")) return 0;

    SetPlayerVirtualWorld(playerid, GetPVarInt(playerid, "VenBackWorld"));

    SetPlayerPosition(playerid,
        GetPVarFloat(playerid, "VenBackX"),
        GetPVarFloat(playerid, "VenBackY"),
        GetPVarFloat(playerid, "VenBackZ"),
        GetPVarFloat(playerid, "VenBackA"));

    DeletePVar(playerid, "VenIn");
    SetPVarInt(playerid, "InStore", 0);

    // Back behind the round's fence, if that is where they came from -- but
    // not in this frame. The teleport above has not reached the client yet,
    // so putting a city-sized box around a man still standing at interior
    // coordinates is what made the game shout STAY WITHIN WORLD BOUNDARIES
    // at everybody walking out of a shop.
    SetTimerEx("Ven_BoundsBack", 500, false, "i", playerid);

    DeletePVar(playerid, "VenBackWorld");

    SetPVarInt(playerid, "VenDeaf", gettime() + 2);
    return 1;
}

// Some of these rooms came with a red ring of their own on the doorway, put
// there long before any of this and wired to a way out that lands in Las
// Venturas. Standing in the 24/7 you are half a metre from one, so you arrive
// and are thrown across the state before you have seen the shop.
//
// While somebody is inside a venue, a ring that close to the way out is the
// way out, and it takes them back to the door they used. Rings anywhere else
// in the room -- a shop menu, a counter -- are left alone.
stock Ven_OnExitCP(playerid, checkpointid)
{
    if(!GetPVarInt(playerid, "VenIn")) return 0;

    new i = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);
    new Float:x, Float:y, Float:z;

    if(!Streamer_GetFloatData(STREAMER_TYPE_CP, checkpointid, E_STREAMER_X, x)) return 0;

    Streamer_GetFloatData(STREAMER_TYPE_CP, checkpointid, E_STREAMER_Y, y);
    Streamer_GetFloatData(STREAMER_TYPE_CP, checkpointid, E_STREAMER_Z, z);

    if(VectorSize(x - gVen[i][vOut][0], y - gVen[i][vOut][1], z - gVen[i][vOut][2]) > 5.0) return 0;

    // Swallowed either way. Letting it fall through to the code that has always
    // handled this ring is exactly what threw people to Las Venturas the moment
    // they walked in, because on arrival they are standing on it and not yet
    // clear of it.
    if(gettime() >= GetPVarInt(playerid, "VenDeaf") && GetPVarInt(playerid, "VenArmed"))
        Ven_Leave(playerid);

    return 1;
}

// The way in is a checkpoint, the way out a pickup, so they arrive here by two
// different roads.
stock Ven_OnCP(playerid, checkpointid)
{
    if(gettime() < GetPVarInt(playerid, "VenDeaf")) return 0;

    for(new i = 0; i < gVenN; i++)
        if(gVen[i][vDoorCP] != -1 && checkpointid == gVen[i][vDoorCP]) return Ven_Enter(playerid, i);

    return 0;
}

stock Ven_OnPickup(playerid, pickupid)
{
    if(gettime() < GetPVarInt(playerid, "VenDeaf")) return 0;

    for(new i = 0; i < gVenN; i++)
    {
        if(gVen[i][vOutPU] == -1 || pickupid != gVen[i][vOutPU]) continue;

        // In the game's own rooms you arrive on the doorway and the way out is
        // the doorway, so the arrow is standing under your feet the moment you
        // walk in. It waits until you have gone somewhere else first.
        if(!GetPVarInt(playerid, "VenArmed")) return 1;

        return Ven_Leave(playerid);
    }
    return 0;
}

// Called every tick for players who are inside one, which is a handful at most.
forward Ven_OnNear(playerid);

stock Ven_OnUpdate(playerid)
{
    if(!GetPVarInt(playerid, "VenIn")) return Ven_OnNear(playerid);
    if(GetPVarInt(playerid, "VenArmed")) return 0;

    new i = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    if(VectorSize(x - gVen[i][vOut][0], y - gVen[i][vOut][1], z - gVen[i][vOut][2]) > 4.0)
        SetPVarInt(playerid, "VenArmed", 1);

    return 0;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

CMD:addvenue(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");
    if(gVenN >= VEN_MAX) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no room for another one.");

    new name[28];

    if(sscanf(params, "S()[28]", name))
        return Usage(playerid, "/addvenue <name>  -  the door goes where you stand");

    new i = gVenN;

    GetPlayerPos(playerid, gVen[i][vDoor][0], gVen[i][vDoor][1], gVen[i][vDoor][2]);
    GetPlayerFacingAngle(playerid, gVen[i][vDoor][3]);

    gVen[i][vDoor][2] -= 1.0;       // down to the floor they are standing on

    format(gVen[i][vName], 28, "%s", name);
    gVen[i][vIcon] = Ven_IconFor(name);
    gVenN++;

    Ven_Save();
    Ven_Rebuild();

    new t[170];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"is door "YELLOW_E"%d"GREY_E". Now go inside and use "WHITE_E"/setvenuein %d"GREY_E".",
        name, gVenN, gVenN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Standing where players should arrive -- in the room the game already has,
// reached however you like: the interior menu, a teleport, anything.
CMD:setvenuein(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/setvenuein <number from /venues>");
    if(n < 1 || n > gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no venue with that number.");

    n--;

    new Float:x, Float:y, Float:z, Float:a, shared = 0;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // Every door of this room leads to this same spot from now on -- by name
    // where they share one, and by the room itself where they do not, which is
    // how the three casinos and the four City Halls hold together.
    //
    // Who is in the group is worked out first: writing the new arrival is what
    // would otherwise take them out of it halfway through the loop.
    new group[VEN_MAX], gn = 0, g = Ven_Group(n);

    for(new i = 0; i < gVenN; i++)
        if(Ven_Group(i) == g) group[gn++] = i;

    for(new k = 0; k < gn; k++)
    {
        new i = group[k];

        gVen[i][vIn][0] = x, gVen[i][vIn][1] = y, gVen[i][vIn][2] = z;
        gVen[i][vIn][3] = a;
        gVen[i][vIn][4] = float(GetPlayerInterior(playerid));

        shared++;
    }

    Ven_Save();
    Ven_Rebuild();

    new t[200];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"lets you in here, interior %d%s. Now "WHITE_E"/setvenueout %d"GREY_E" at the way out.",
        gVen[n][vName], GetPlayerInterior(playerid),
        (shared > 1) ? (" -- and so do the other doors by that name") : (""), n + 1);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:setvenueout(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/setvenueout <number from /venues>");
    if(n < 1 || n > gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no venue with that number.");

    n--;

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    new g = Ven_Group(n);

    for(new i = 0; i < gVenN; i++)
    {
        if(Ven_Group(i) != g) continue;

        gVen[i][vOut][0] = x, gVen[i][vOut][1] = y, gVen[i][vOut][2] = z;
    }

    Ven_Save();
    Ven_Rebuild();

    new t[140];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"is finished. Walk into its door and see.", gVen[n][vName]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// A way in for whoever is building it, without walking to the door.
CMD:venuein(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/venuein <number from /venues>");
    if(n < 1 || n > gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no venue with that number.");

    return Ven_Enter(playerid, n - 1);
}

CMD:venueout(playerid)
{
    if(!GetPVarInt(playerid, "VenIn")) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not inside one.");
    return Ven_Leave(playerid);
}

CMD:venues(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");
    if(!gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"None yet. Stand at a door and use /addvenue.");

    new page;

    if(sscanf(params, "d", page)) page = 1;

    new pages = (gVenN + VEN_PAGE - 1) / VEN_PAGE;

    if(page < 1) page = 1;
    if(page > pages) page = pages;

    new first = (page - 1) * VEN_PAGE, last = first + VEN_PAGE;

    if(last > gVenN) last = gVenN;

    new s[1600], row[150], Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"#\tName\tRoom\tDone\tDistance\n");

    for(new i = first; i < last; i++)
    {
        new g = Ven_Group(i);

        format(row, sizeof(row), ""WHITE_E"%d\t%s\t%s\t%s%s\t"GREY_E"%.0fm\n", i + 1, gVen[i][vName],
            (g == i) ? (""GREY_E"own") : (""LG_E"shared"),
            (gVen[g][vIn][2] != 0.0) ? ("{00FF00}in ") : (""GREY_E"in "),
            (gVen[g][vOut][2] != 0.0) ? ("{00FF00}out") : (""GREY_E"out"),
            VectorSize(px - gVen[i][vDoor][0], py - gVen[i][vDoor][1], pz - gVen[i][vDoor][2]));

        strcat(s, row);
    }

    new title[90];
    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Venues "GREY_E"(%d of %d, page %d of %d)", last - first, gVenN, page, pages);

    if(pages > 1) strcat(s, ""GREY_E"\t\t\t\t/venues <page>");

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Close", "");
}
CMD:delvenue(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/delvenue <number from /venues>");
    if(n < 1 || n > gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no venue with that number.");

    n--;
    gVenN--;

    // The last one fills the hole, so the numbering stays packed.
    if(n != gVenN) gVen[n] = gVen[gVenN];

    Ven_Save();
    Ven_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That door is gone.");
}

// A name is not a label here -- it decides which room the door opens into, so
// correcting one is how a door is joined to a room that already exists.
CMD:venuename(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new n, name[28];

    if(sscanf(params, "dS()[28]", n, name))
        return Usage(playerid, "/venuename <number from /venues> <new name>");

    if(n < 1 || n > gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no venue with that number.");

    n--;

    new old[28];
    format(old, sizeof(old), "%s", gVen[n][vName]);
    format(gVen[n][vName], 28, "%s", name);

    Ven_Save();
    Ven_Rebuild();

    new g = Ven_Group(n), t[200];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"is now "WHITE_E"%s"GREY_E". %s",
        old, name,
        (g != n) ? ("It shares the room the other doors by that name use.") : ("It has a room of its own."));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// The radar icon. San Andreas has sixty-odd of them and the guess from the
// name is only a guess.
CMD:setvenueicon(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new n, icon;

    if(sscanf(params, "dd", n, icon))
        return Usage(playerid, "/setvenueicon <number from /venues> <icon 0-63, 0 for none>");

    if(n < 1 || n > gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no venue with that number.");
    if(icon < 0 || icon > 63) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"Icons run from 0 to 63.");

    n--;
    gVen[n][vIcon] = icon;

    Ven_Save();
    Ven_Rebuild();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"shows icon "YELLOW_E"%d "GREY_E"on the radar.", gVen[n][vName], icon);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Setting the way out overwrites whatever was there, so a wrong one is easy to
// correct -- but there was no way to have none at all while deciding where it
// belongs. This takes the arrow away and leaves the room without one; /venueout
// still gets a staff member back out while they look around.
CMD:clearvenueout(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/clearvenueout <number from /venues>  -  takes the arrow away");
    if(n < 1 || n > gVenN) return Ven_Err(playerid, ""RED_E"Server: "GREY_E"There is no venue with that number.");

    n--;

    for(new i = 0; i < gVenN; i++)
    {
        if(strcmp(gVen[i][vName], gVen[n][vName], true)) continue;

        gVen[i][vOut][0] = 0.0, gVen[i][vOut][1] = 0.0, gVen[i][vOut][2] = 0.0;
    }

    Ven_Save();
    Ven_Rebuild();

    new t[190];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"has no way out now. Stand where you want it and use "WHITE_E"/setvenueout %d"GREY_E"; "WHITE_E"/venueout "GREY_E"gets you out meanwhile.",
        gVen[n][vName], n + 1);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// Walking into a door, worked out from where the player is rather than from
// which ring the client chose to draw. See the note above Ven_OnUpdate.
stock Ven_OnNear(playerid)
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    new blocked = GetPVarInt(playerid, "VenDoorArm") - 1;

    for(new i = 0; i < gVenN; i++)
    {
        if(gVen[i][vDoor][2] == 0.0) continue;

        // Cheap first: this runs on every update for every player, and all but
        // one door is far away every time.
        new Float:dx = x - gVen[i][vDoor][0];

        if(dx > 4.0 || dx < -4.0) continue;

        new Float:dy = y - gVen[i][vDoor][1];

        if(dy > 4.0 || dy < -4.0) continue;

        new Float:d = VectorSize(dx, dy, z - (gVen[i][vDoor][2] + 1.0));

        if(d > VEN_CP_SIZE)
        {
            // Far enough from the door they came out of to be let in again.
            if(i == blocked && d > VEN_CP_SIZE + 2.0) SetPVarInt(playerid, "VenDoorArm", 0);
            continue;
        }

        if(i == blocked) continue;

        return Ven_Enter(playerid, i);
    }
    return 0;
}


// Take another door's room, and keep your own name.
CMD:venuecopy(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n, from;

    if(sscanf(params, "dd", n, from))
        return Usage(playerid, "/venuecopy <door> <door to take the room from>  -  see /venues");

    if(n < 1 || n > gVenN) return Error(playerid, "There is no door with that number.");
    if(from < 1 || from > gVenN) return Error(playerid, "There is no door with that number to copy from.");
    if(n == from) return Error(playerid, "That is the same door.");

    n--, from--;

    // The room the other door actually uses, which may be a third door's -- so
    // copying from any door of a chain gives the same answer.
    new src = Ven_Group(from);

    if(gVen[src][vIn][2] == 0.0) return Error(playerid, "That door has no room to copy.");

    for(new i = 0; i < 5; i++) gVen[n][vIn][i] = gVen[src][vIn][i];
    for(new i = 0; i < 3; i++) gVen[n][vOut][i] = gVen[src][vOut][i];

    Ven_Save();
    Ven_Rebuild();

    new t[200];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"now opens onto the same room as "WHITE_E"%s"GREY_E", and keeps its own name.",
        gVen[n][vName], gVen[src][vName]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// A shop door in the city Cops and Robbers is being played in, or 0 if that
// city has none. Used for robbers, who are meant to start scattered through the
// city rather than on a spawn of their own.
stock Ven_PlaceInCity(playerid)
{
    new list[VEN_MAX], n = 0;

    for(new i = 0; i < gVenN; i++)
    {
        if(gVen[i][vDoor][2] == 0.0) continue;

        // The same box the round uses for its world bounds.
        if(gVen[i][vDoor][0] < gCnrBounds[gCnrCity][1] || gVen[i][vDoor][0] > gCnrBounds[gCnrCity][0]) continue;
        if(gVen[i][vDoor][1] < gCnrBounds[gCnrCity][3] || gVen[i][vDoor][1] > gCnrBounds[gCnrCity][2]) continue;

        list[n++] = i;
    }

    if(!n) return 0;

    new i = list[random(n)];

    // Near the shop rather than at it: eight to eighteen metres out, in some
    // direction. The door is what makes it a street; standing on it would put
    // them back inside on the first step.
    new Float:a = float(random(360));
    new Float:d = 8.0 + float(random(10));

    SetPlayerPosition(playerid,
        gVen[i][vDoor][0] - floatsin(a, degrees) * d,
        gVen[i][vDoor][1] + floatcos(a, degrees) * d,
        gVen[i][vDoor][2] + 1.0,
        a + 180.0);

    return 1;
}


// The name of the venue a player is standing in, for the cop radio. Returns 0
// when they are not in one, so the caller can fall back to its own list.
stock Ven_StoreName(playerid, name[], len = sizeof(name))
{
    new mark = GetPVarInt(playerid, "InStore");

    if(mark < 900) return 0;

    mark -= 900;

    if(mark < 0 || mark >= gVenN) return 0;

    format(name, len, "%s", gVen[mark][vName]);
    return 1;
}


// -----------------------------------------------------------------------------
//                          the till you rob
// -----------------------------------------------------------------------------

stock VenRob_Save()
{
    new File:f = fopen(VEN_ROB_FILE, io_write), line[120];

    if(!f) return 0;

    for(new i = 0; i < gVenN; i++)
    {
        if(gVenRob[i][2] == 0.0) continue;

        format(line, sizeof(line), "%f %f %f %s\r\n",
            gVenRob[i][0], gVenRob[i][1], gVenRob[i][2], gVen[i][vName]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock VenRob_Rebuild()
{
    for(new i = 0; i < VEN_MAX; i++)
    {
        if(gVenRobCP[i] != -1) { DestroyDynamicCP(gVenRobCP[i]); gVenRobCP[i] = -1; }

        if(i >= gVenN || gVenRob[i][2] == 0.0) continue;

        // In the room's own world, so it is only there for whoever is inside.
        gVenRobCP[i] = CreateDynamicCP(gVenRob[i][0], gVenRob[i][1], gVenRob[i][2],
            VEN_ROB_SIZE, VEN_WORLD_BASE + i, -1, -1, 40.0);
    }
    return 1;
}

stock VenRob_Load()
{
    new File:f = fopen(VEN_ROB_FILE, io_read), line[140];

    for(new i = 0; i < VEN_MAX; i++)
    {
        gVenRobCP[i] = -1;
        gVenRob[i][0] = 0.0, gVenRob[i][1] = 0.0, gVenRob[i][2] = 0.0;
    }

    new read = 0;

    if(f)
    {
        while(fread(f, line))
        {
            new Float:x, Float:y, Float:z, name[28];

            if(sscanf(line, "fffs[28]", x, y, z, name)) continue;

            // Back onto whichever door owns that name's room now.
            for(new i = 0; i < gVenN; i++)
            {
                if(strcmp(gVen[i][vName], name, true)) continue;
                if(Ven_Group(i) != i) continue;

                gVenRob[i][0] = x, gVenRob[i][1] = y, gVenRob[i][2] = z;
                read++;
                break;
            }
        }
        fclose(f);
    }

    VenRob_Rebuild();

    printf("[VENROB] %d tills.", read);
    return read;
}

// The ring under the player, or -1. Only the room they are actually in.
stock VenRob_Under(playerid)
{
    if(!GetPVarInt(playerid, "VenIn")) return -1;

    new g = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);

    if(gVenRob[g][2] == 0.0) return -1;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    if(VectorSize(x - gVenRob[g][0], y - gVenRob[g][1], z - gVenRob[g][2]) > VEN_ROB_SIZE)
        return -1;

    return g;
}

#define VENROB_REACH        2.2     // how close counts as standing at it

// Which shop till he is standing at, or -1. By position alone, so it holds for
// a man who walked in, teleported in, or was put there by a command.
stock VenRob_TillHere(playerid)
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    for(new i = 0; i < gVenN; i++)
    {
        if(gVenRob[i][2] == 0.0) continue;

        if(VectorSize(x - gVenRob[i][0], y - gVenRob[i][1], z - gVenRob[i][2]) <= VENROB_REACH)
            return i;
    }
    return -1;
}

// 1 is a shop till, 2 is a bank counter, 0 is neither. Both take H.
// The store number the federal bank robbery is filed under. Below 900 so it
// is not mistaken for a venue, and nothing else uses it.
#define VENROB_FEDERAL      800

stock VenRob_AtTill(playerid)
{
    if(GetPVarInt(playerid, "Robber") == 0) return 0;
    if(InDM[playerid] != 13) return 0;
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return 0;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    for(new i = 0; i < gVenN; i++)
    {
        if(gVenRob[i][2] == 0.0) continue;

        if(VectorSize(x - gVenRob[i][0], y - gVenRob[i][1], z - gVenRob[i][2]) <= VENROB_REACH)
            return 1;
    }

    // The one with the vault. Three is the federal bank, two is an ordinary
    // counter, one is a shop till.
    if(gSfbRob[2] != 0.0
        && VectorSize(x - gSfbRob[0], y - gSfbRob[1], z - gSfbRob[2]) <= VENROB_REACH) return 3;

    if(gCbRob[2] != 0.0
        && VectorSize(x - gCbRob[0], y - gCbRob[1], z - gCbRob[2]) <= VENROB_REACH) return 2;

    if(gB2Rob[2] != 0.0
        && VectorSize(x - gB2Rob[0], y - gB2Rob[1], z - gB2Rob[2]) <= VENROB_REACH) return 2;

    return 0;
}

stock VenRob_OnCP(playerid, checkpointid)
{
    for(new i = 0; i < gVenN; i++)
    {
        if(gVenRobCP[i] == -1 || checkpointid != gVenRobCP[i]) continue;

        return 1;
    }
    return 0;
}

// Nothing to let go of any more; the answer is worked out from where he is
// standing. Kept so the callback that calls it does not have to change.
stock VenRob_OnLeaveCP(playerid)
{
    return 1;
#pragma unused playerid
}

// The prompt, in the same grey box as everything else, for as long as he is
// standing on the ring rather than once when he steps onto it.
stock VenRob_OnUpdate(playerid)
{
    new at = VenRob_AtTill(playerid);

    if(!at) return 0;
    if(GetPVarInt(playerid, "Robber") == 0) return 0;

    Deal_Prompt(playerid, "Press H to Start a Robbery", 4000000 + at);

    return 1;
}

// H on the till. Everything the robbery does -- the wanted level, the cop
// radio, the payout -- is the one that was already there; only how long it
// takes is set here.
stock VenRob_OnKey(playerid, newkeys)
{
    if(!(newkeys & (KEY_CTRL_BACK | KEY_SUBMISSION))) return 0;

    // A shop till or a bank counter -- both are robbed the same way now, and
    // VenRob_Under only ever knew about the shops.
    new till = VenRob_AtTill(playerid);

    if(!till) return 0;

    // One federal bank per city, per player. It lifts when the round moves,
    // which is what makes the next city worth waiting for.
    if(till == 3 && !Pay_FedAllowed(playerid))
    {
        Deal_PromptHide(playerid);

        return Error(playerid, "Cannot rob till next city.");
    }

    // The key has already checked. This is what tells the command so, rather
    // than making it work the answer out a second time.
    SetPVarInt(playerid, "TillPress", 1);

    // And what is being robbed comes from the counter under his hand, not from
    // a flag the door sets. Without this a man who arrived any other way was
    // told to go and stand at the till he was already standing at.
    if(GetPVarInt(playerid, "InStore") == 0)
    {
        new g = VenRob_TillHere(playerid);

        if(till == 3) SetPVarInt(playerid, "InStore", VENROB_FEDERAL);
        else SetPVarInt(playerid, "InStore", (g == -1) ? (90) : (900 + g));
    }

    // What it was before the command ran. A robbery already under way has to
    // come out of this untouched.
    new before = RobberyCount[playerid];

    Rob_Perform(playerid);

    DeletePVar(playerid, "TillPress");

    // Only when this press is what started it. This line used to run every
    // time, so leaning on H held a robbery open for as long as you liked --
    // the gate refused the press, said ALREADY ROBBING, and then the clock
    // went back to the start regardless.
    // This used to set sixty seconds flat, over whatever the gamemode had just
    // worked out -- and since every bank is a venue, every bank got sixty. The
    // clock is decided in one place now and this defers to what the gamemode
    // put there.
    #pragma unused before

    return 1;
}

CMD:setvenuerob(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!GetPVarInt(playerid, "VenIn")) return Error(playerid, "Go inside the venue first, and stand at the till.");

    new Float:up;

    // /setvenuerob -1 drops it a metre, for a room whose floor is not where the
    // game stands you on it.
    if(sscanf(params, "F(0.0)", up)) up = 0.0;

    new g = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);

    GetPlayerPos(playerid, gVenRob[g][0], gVenRob[g][1], gVenRob[g][2]);

    gVenRob[g][2] += up;

    VenRob_Save();
    VenRob_Rebuild();

    new t[190];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The till of "YELLOW_E"%s "WHITE_E"is here. "GREY_E"Every door of that name uses it. Too high? "WHITE_E"/setvenuerob -1"GREY_E".",
        gVen[g][vName]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:delvenuerob(playerid)
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!GetPVarInt(playerid, "VenIn")) return Error(playerid, "Go inside the venue whose till you want gone.");

    new g = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);

    gVenRob[g][0] = 0.0, gVenRob[g][1] = 0.0, gVenRob[g][2] = 0.0;

    VenRob_Save();
    VenRob_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That till is gone.");
}


// Move a door up or down without replacing it. The ring and the sign both hang
// off the door's height, so this is what corrects a sign that floats.
CMD:venuez(playerid, params[])
{
    if(pAdmin[playerid] < VEN_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n; new Float:up;

    if(sscanf(params, "df", n, up))
        return Usage(playerid, "/venuez <door> <metres, - to lower>  -  see /venues");

    if(n < 1 || n > gVenN) return Error(playerid, "There is no door with that number.");
    if(up < -20.0 || up > 20.0) return Error(playerid, "Twenty metres either way is the most.");

    n--;

    gVen[n][vDoor][2] += up;

    Ven_Save();
    Ven_Rebuild();

    new t[190];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"moved to "YELLOW_E"%.2f"GREY_E". Its ring and sign moved with it.",
        gVen[n][vName], gVen[n][vDoor][2]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
