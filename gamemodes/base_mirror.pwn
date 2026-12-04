// =============================================================================
//              The freeroam cars, seen from inside Cops and Robbers
// =============================================================================
// Street cars and police cars are placed in freeroam, which is virtual world
// zero. Cops and Robbers is played in world twenty. A SA-MP vehicle lives in
// exactly one world, so a car parked on a corner in freeroam is not on that
// corner in the round -- the street is empty, and everything Void places has
// to be placed twice.
//
// This puts a copy of each one in world twenty so it does not have to be.
//
// It copies a city at a time rather than all of them. There are 415 street
// cars and 178 police cars, and the server already loads 1120 vehicles out of
// a hard ceiling of 2000 -- copying every one would leave under three hundred
// ids for houses, private vehicles and every other minigame, and running out
// of vehicle ids is a failure that does not announce itself. It kills the
// enclosing function silently, which is how the fuel gauge and the mechanic
// ring were lost for a day.
//
// The round is only ever in one city, so the other three cities' copies would
// be scenery nobody can reach. Only the city being played is mirrored, and the
// copies are rebuilt when the round moves.

#define MIR_MAX             400     // copies alive at once; one city's worth

// Vehicle ids never to spend on copies. Private vehicles, /lcar, the houses
// and every minigame come out of the same pool, and they matter more than a
// parked civilian car being visible in the round.
#define MIR_RESERVE         200

// =============================================================================
// copy, or move
// =============================================================================
// Copying costs a vehicle id per car and there are not enough: 1742 of the
// 2000 are already spoken for, mostly by the old xSF map cars that are staying.
// So there is a second way of doing this, and it costs nothing at all.
//
//   MIR_BOTH  the cars stand in freeroam and a copy of each stands in the
//             round. What Void wants while he is still placing them, and what
//             the reserve limits to about sixty.
//
//   MIR_CNR   the cars themselves are moved into the round. Every one of them
//             arrives, no id is spent, and they are gone from freeroam. This
//             is the finished state -- "we can take them out of freeroam when
//             they are done" -- available as a switch rather than as a job.
#define MIR_BOTH            0
#define MIR_CNR             1

#define MIR_MODE_FILE       "car_mirror.txt"

new gMirMode = MIR_BOTH;

stock Mir_ModeSave()
{
    new File:f = fopen(MIR_MODE_FILE, io_write), line[16];

    if(!f) return 0;

    format(line, sizeof(line), "%d\r\n", gMirMode);

    fwrite(f, line);
    fclose(f);
    return 1;
}

stock Mir_ModeLoad()
{
    new File:f = fopen(MIR_MODE_FILE, io_read), line[16];

    if(!f) return 0;

    if(fread(f, line)) gMirMode = strval(line);

    fclose(f);

    if(gMirMode != MIR_CNR) gMirMode = MIR_BOTH;

    return 1;
}

new gMirCar[MIR_MAX];               // the copies, so they can be taken away again
new gMirN;

// Every car the round should be able to see, rebuilt from scratch. Cheap
// enough at once every thirty minutes, and there is no state to get wrong.
stock Mir_Clear()
{
    for(new i = 0; i < gMirN; i++)
    {
        if(gMirCar[i] < 1) continue;

        Keep_Forget(gMirCar[i]);

        DestroyVehicle(gMirCar[i]);
        gMirCar[i] = 0;
    }

    gMirN = 0;
    return 1;
}

stock Mir_Add(model, Float:x, Float:y, Float:z, Float:a, bool:siren)
{
    if(gMirN >= MIR_MAX) return 0;

    // Counted per car rather than once, because every copy moves the number.
    if(Mir_Alive() + MIR_RESERVE >= MAX_VEHICLES) return 0;

    if(model < 400 || model > 611) return 0;

    new v = CreateVehicle(model, x, y, z, a, -1, -1, -1, siren ? (1) : (0));

    if(v < 1 || v >= MAX_VEHICLES)
    {
        printf("[MIRROR] the pool refused model %d at %.0f %.0f (id %d).", model, x, y, v);
        return 0;
    }

    SetVehicleVirtualWorld(v, 20);
    LinkVehicleToInterior(v, 0);

    Keep_Mark(v);

    gMirCar[gMirN++] = v;
    return v;
}

// Called at start-up and every time the round changes city.
stock Mir_Alive()
{
    new n = 0;

    for(new v = 1; v < MAX_VEHICLES; v++) if(IsValidVehicle(v)) n++;

    return n;
}

// Puts the cars Void placed where the mode says they belong. Only his -- the
// old xSF map cars are created elsewhere and are not touched by any of this.
stock Mir_PlaceOriginals()
{
    new world = (gMirMode == MIR_CNR) ? (20) : (0), moved = 0;

    for(new i = 0; i < gScN; i++)
    {
        if(gScCity[i] != -1) continue;      // already the round's own
        if(gScCar[i] < 1) continue;

        gScWorld[i] = world;

        SetVehicleVirtualWorld(gScCar[i], world);
        moved++;
    }

    Sc_Save();
    return moved;
}

// Every vehicle that is not a street car, a police car or a copy, with its
// model, so "everything else" stops being a number and becomes a list.
stock Mir_Unknown()
{
    new count[612], total = 0;

    for(new v = 1; v < MAX_VEHICLES; v++)
    {
        if(!IsValidVehicle(v)) continue;

        new bool:known = false;

        for(new i = 0; i < gScN; i++) if(gScCar[i] == v) { known = true; break; }

        if(!known) for(new i = 0; i < gPdcLooseN; i++) if(gPdcLooseCar[i] == v) { known = true; break; }
        if(!known) for(new i = 0; i < gMirN; i++) if(gMirCar[i] == v) { known = true; break; }

        if(known) continue;

        new m = GetVehicleModel(v);

        if(m >= 400 && m <= 611) count[m]++;

        total++;
    }

    printf("[VEH] %d vehicles belong to nothing placed here. The commonest:", total);

    // Ten passes over a small array beats sorting it.
    for(new pass = 0; pass < 10; pass++)
    {
        new best = -1, bn = 0;

        for(new m = 400; m <= 611; m++) if(count[m] > bn) bn = count[m], best = m;

        if(best == -1) break;

        printf("[VEH]   model %d x%d", best, bn);
        count[best] = 0;
    }
    return total;
}

stock Mir_Build()
{
    // Copies away, cars back in freeroam. What puts a car in the round now is
    // /carstocnr <city>, which moves the car itself rather than making a
    // second one.
    Mir_Clear();

    gMirMode = MIR_BOTH;

    Mir_PlaceOriginals();

    new alive = Mir_Alive();

    printf("[VEH] %d vehicles, %d ids free of %d.", alive, MAX_VEHICLES - alive, MAX_VEHICLES);

    return 0;
}

// Kept for the counting it does, which is the only way to see what is filling
// the vehicle pool.
stock Mir_BuildOld()
{
    Mir_Clear();
    Mir_PlaceOriginals();
    Mir_Unknown();

    // Moved rather than copied: every car is in the round already and there is
    // nothing to duplicate.
    if(gMirMode == MIR_CNR)
    {
        printf("[MIRROR] the placed cars are in the round themselves. %d vehicles, %d free.",
            Mir_Alive(), MAX_VEHICLES - Mir_Alive());

        return 0;
    }

    new made = 0, skipped = 0, before = Mir_Alive();

    printf("[MIRROR] %d vehicles exist before copying; the ceiling is %d.", before, MAX_VEHICLES);

    // -- the loose police cars ------------------------------------------------
    for(new i = 0; i < gPdcLooseN; i++)
    {
        if(CnrCityAt(gPdcLoose[i][0], gPdcLoose[i][1]) != gCnrCity) continue;

        // Same rule as the original: a Cheetah in police colours is given a
        // siren, a real police car already has one.
        if(Mir_Add(gPdcLooseModel[i], gPdcLoose[i][0], gPdcLoose[i][1],
            gPdcLoose[i][2] + PdcLift(gPdcLooseModel[i]), gPdcLoose[i][3],
            !PdcHasSiren(gPdcLooseModel[i]))) made++;
        else skipped++;
    }

    // -- the street cars ------------------------------------------------------
    for(new i = 0; i < gScN; i++)
    {
        // A car already assigned to a city is part of the round's own set and
        // steps into world twenty by itself. Only the freeroam ones are copied.
        if(gScCity[i] != -1) continue;
        if(gScWorld[i] != 0) continue;

        if(CnrCityAt(gScAt[i][0], gScAt[i][1]) != gCnrCity) continue;

        if(Mir_Add(gScModel[i], gScAt[i][0], gScAt[i][1], gScAt[i][2], gScAt[i][3], false)) made++;
        else skipped++;
    }

    printf("[MIRROR] %d cars copied into CnR, %d left out. %d vehicles now, %d free.",
        made, skipped, Mir_Alive(), MAX_VEHICLES - Mir_Alive());

    return made;
}

// -----------------------------------------------------------------------------

// Placing one in freeroam should put it in the round straight away rather than
// at the next city change -- otherwise "it did not work" is the first thing
// anybody says, and they would be right for half an hour.
stock Mir_One(model, Float:x, Float:y, Float:z, Float:a, bool:siren)
{
    if(CnrCityAt(x, y) != gCnrCity) return 0;

    return Mir_Add(model, x, y, z, a, siren);
}

// Thins one over-represented model down to a number, and only touches cars
// that belong to nothing this server placed -- the street cars, the police
// cars and anything a player owns are all left alone.
CMD:thinfleet(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new model, keep;

    if(sscanf(params, "dd", model, keep))
        return Usage(playerid, "/thinfleet <model> <how many to keep>  -  e.g. /thinfleet 411 80");

    if(model < 400 || model > 611) return Error(playerid, "Vehicle models run from 400 to 611.");
    if(keep < 0 || keep > 400) return Error(playerid, "Keep between none and four hundred of them.");

    new seen = 0, gone = 0;

    for(new v = 1; v < MAX_VEHICLES; v++)
    {
        if(!IsValidVehicle(v)) continue;
        if(GetVehicleModel(v) != model) continue;

        // Anything this server placed, or anybody is sitting in, is not the
        // fleet and is not touched.
        new bool:ours = false;

        for(new i = 0; i < gScN; i++) if(gScCar[i] == v) { ours = true; break; }

        if(!ours) for(new i = 0; i < gPdcLooseN; i++) if(gPdcLooseCar[i] == v) { ours = true; break; }
        if(!ours) for(new i = 0; i < gMirN; i++) if(gMirCar[i] == v) { ours = true; break; }

        if(!ours)
            foreach(new p : Player) if(GetPlayerVehicleID(p) == v) { ours = true; break; }

        if(ours) continue;

        seen++;

        if(seen <= keep) continue;

        DestroyVehicle(v);
        gone++;
    }

    new t[210];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"of model "YELLOW_E"%d "WHITE_E"removed, "YELLOW_E"%d "WHITE_E"kept. "GREY_E"%d ids free now. They all come back on a restart.",
        gone, model, (seen < keep) ? (seen) : (keep), MAX_VEHICLES - Mir_Alive());

    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[VEH] %s thinned model %d: %d removed, %d free.", pName[playerid], model, gone, MAX_VEHICLES - Mir_Alive());

    return 1;
}

CMD:vehcount(playerid)
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new alive = 0, street = 0, police = 0, copies = 0, other = 0;

    for(new v = 1; v < MAX_VEHICLES; v++)
    {
        if(!IsValidVehicle(v)) continue;

        alive++;

        new bool:known = false;

        for(new i = 0; i < gScN; i++) if(gScCar[i] == v) { street++; known = true; break; }

        if(!known)
            for(new i = 0; i < gPdcLooseN; i++) if(gPdcLooseCar[i] == v) { police++; known = true; break; }

        if(!known)
            for(new i = 0; i < gMirN; i++) if(gMirCar[i] == v) { copies++; known = true; break; }

        if(!known) other++;
    }

    new t[200];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d"WHITE_E" of "YELLOW_E"%d"WHITE_E" vehicles. "GREY_E"street "WHITE_E"%d"GREY_E", police "WHITE_E"%d"GREY_E", copies "WHITE_E"%d"GREY_E", everything else "WHITE_E"%d"GREY_E".",
        alive, MAX_VEHICLES, street, police, copies, other);

    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[VEH] %d alive: street %d, police %d, copies %d, other %d.",
        alive, street, police, copies, other);

    return 1;
}

CMD:carsto(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new where[12];

    if(sscanf(params, "s[12]", where))
    {
        new u[190];

        format(u, sizeof(u), "/carsto <both/cnr>  -  currently "YELLOW_E"%s",
            (gMirMode == MIR_CNR) ? ("cnr") : ("both"));

        Usage(playerid, "/carsto <both/cnr>  -  where the cars you placed live");

        return SendClientMessage(playerid, COLOR_GREY, u);
    }

    #pragma unused where

    SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"Use "YELLOW_E"/carstocnr <ls/sf/lv/desert>"WHITE_E" instead.");

    SendClientMessage(playerid, COLOR_GREY,
        ""GREY_E"It hands that city's cars to the round properly -- the car itself moves,");

    SendClientMessage(playerid, COLOR_GREY,
        ""GREY_E"so it costs nothing and it is in freeroam again when the round leaves.");

    return SendClientMessage(playerid, COLOR_GREY,
        ""GREY_E"See "WHITE_E"/carcities"GREY_E" for what each city has, and "WHITE_E"/carstofr"GREY_E" to take them back.");

    Mir_ModeSave();

    new made = Mir_Build(), t[200];

    if(gMirMode == MIR_CNR)
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Every car you placed is now in Cops and Robbers "GREY_E"and gone from freeroam. "YELLOW_E"%d "GREY_E"vehicle ids free.",
            MAX_VEHICLES - Mir_Alive());
    else
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Back in freeroam, with "YELLOW_E"%d "WHITE_E"copied into the round. "GREY_E"The rest did not fit -- see /carsto cnr.", made);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:mirrorcars(playerid)
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new made = Mir_Build(), t[170];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"freeroam cars are in Cops and Robbers. "GREY_E"Rebuilt whenever the map moves.", made);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
