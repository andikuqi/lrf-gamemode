// =============================================================================
//                        The cars behind each station
// =============================================================================
// Las Venturas had a yard full of police vehicles written into the gamemode as
// fixed coordinates, and the other three stations had nothing. So the yard is
// a thing you place instead: stand where the first car should be, facing the
// way they should face, and say so. The rest are parked in a line from there.
//
// They live in world 20, which is Cops and Robbers -- the same world the
// station doors are drawn in. A police Maverick sitting in freeroam is a
// helicopter anybody can take.

#define PDC_FILE            "pd_garages.txt"

// Which world the police vehicles live in. 0 is freeroam, where they can be
// seen and driven while the yards are being laid out; 20 is Cops and Robbers,
// which is where they belong once that is done. One number, both fleets.
// Cops and Robbers. A police car is a Cops and Robbers thing; in freeroam it
// is a car nobody may drive standing on a corner.
#define PDC_WORLD           20

// Where they sit while the round is in another city. Nobody is ever in this
// world, so they are simply not in the game until their city comes round.
#define PDC_WAITING         9210

// The city a loose car stands in, worked out from where it was parked.
stock PdcCityOf(Float:x, Float:y) return CnrCityAt(x, y);

// Where a car should be right now: in the round, or waiting for its turn.
stock PdcWorldFor(city)
{
    if(city < 0) return PDC_WORLD;      // outside all four; always in the round

    return (city == gCnrCity) ? (PDC_WORLD) : (PDC_WAITING);
}

// Cars are put down in front of you, not on top of you. Standing inside one as
// it appears is what was denting every last car placed.
#define PDC_AHEAD           2.8
#define PDC_STAFF_LEVEL     8
#define PDC_PER_ROW         5       // then it starts a second row behind
#define PDC_GAP             4.2     // metres between cars across a row
#define PDC_ROW_GAP         6.5     // and between the rows

// What each station keeps. The first three are that city's own patrol car; the
// rest are the same everywhere.
new const gPdcModel[][] =
{
    {596},      // LSPD          -- replaced per city below
    {596},
    {598},
    {490},      // FBI Rancher
    {415},      // Cheetah
    {411},      // Infernus
    {523},      // HPV1000, the police bike
    {497},      // Police Maverick
    {599}       // Ranger, the police jeep
};

// The patrol car each city drives: Los Santos, San Fierro, Las Venturas, and
// the desert, which borrows Las Venturas'.
new const gPdcPatrol[PD_CITIES] = {596, 597, 598, 598};

// A bike sits lower and takes less room than a car, so both numbers follow the
// model rather than being one figure for everything.
stock PdcIsBike(model)
{
    switch(model)
    {
        case 448, 461, 462, 463, 468, 471, 509, 510, 521, 522, 523, 581, 586: return 1;
    }
    return 0;
}

// GetPlayerPos gives the middle of the player, about a metre above the ground
// -- which is why /addbank and /setpddoor both take a metre off before they
// save. The same metre comes off here, and then each kind is put back up by as
// much as its own middle sits above the road: a police car about seven tenths,
// a bike about half that.
stock Float:PdcLift(model) return PdcIsBike(model) ? (-0.55) : (-0.30);

// The twelve the game already fitted with lights. Everything else put in the
// rows -- Cheetah, Infernus, Bullet, whatever comes next -- has to be given a
// siren, and is given exactly one.
stock bool:PdcHasSiren(model)
{
    switch(model)
    {
        case 407, 416, 427, 490, 523, 528, 544, 596, 597, 598, 599, 601: return true;
    }
    return false;
}
stock Float:PdcGap(model) return PdcIsBike(model) ? (1.6) : (4.2);

new Float:gPdcAt[PD_CITIES][4];         // x, y, z, angle -- 0 means not placed
new gPdcCar[PD_CITIES][sizeof(gPdcModel)];

stock Pdc_Save()
{
    new File:f = fopen(PDC_FILE, io_write), line[100];

    if(!f) return 0;

    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gPdcAt[c][2] == 0.0) continue;

        format(line, sizeof(line), "%d %f %f %f %f\r\n",
            c, gPdcAt[c][0], gPdcAt[c][1], gPdcAt[c][2], gPdcAt[c][3]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

// Destroys what is there and parks the whole yard again. Cheap enough to call
// whenever the spot moves.
stock Pdc_Build(city)
{
    if(city < 0 || city >= PD_CITIES) return 0;

    for(new i = 0; i < sizeof(gPdcModel); i++)
    {
        if(VehOk(gPdcCar[city][i])) { DestroyVehicle(gPdcCar[city][i]); gPdcCar[city][i] = 0; }
    }

    if(gPdcAt[city][2] == 0.0) return 0;

    new Float:a = gPdcAt[city][3];

    // Across the row is ninety degrees off the way the cars face; back from it
    // is the way they came.
    new Float:rx = floatcos(a, degrees), Float:ry = floatsin(a, degrees);
    new Float:bx = floatsin(a, degrees), Float:by = -floatcos(a, degrees);

    for(new i = 0; i < sizeof(gPdcModel); i++)
    {
        new col = i % PDC_PER_ROW, row = i / PDC_PER_ROW;
        new model = (i < 3) ? (gPdcPatrol[city]) : (gPdcModel[i][0]);

        new Float:x = gPdcAt[city][0] + rx * (PDC_GAP * float(col)) + bx * (PDC_ROW_GAP * float(row));
        new Float:y = gPdcAt[city][1] + ry * (PDC_GAP * float(col)) + by * (PDC_ROW_GAP * float(row));

        // The 1 on the end is the siren. It cannot be added later.
        gPdcCar[city][i] = CreateVehicle(model, x, y, gPdcAt[city][2] + PdcLift(model), a, 0, 1, -1,
            PdcHasSiren(model) ? (0) : (1));

        if(VehOk(gPdcCar[city][i]))
        {
            SetVehicleVirtualWorld(gPdcCar[city][i], PdcWorldFor(city));
            LinkVehicleToInterior(gPdcCar[city][i], 0);

            Keep_Mark(gPdcCar[city][i]);
        }
    }
    return 1;
}

stock Pdc_Load()
{
    new File:f = fopen(PDC_FILE, io_read), line[100];
    new c, Float:x, Float:y, Float:z, Float:a, read = 0;

    for(new i = 0; i < PD_CITIES; i++)
        for(new j = 0; j < sizeof(gPdcModel); j++) gPdcCar[i][j] = 0;

    if(f)
    {
        while(fread(f, line))
        {
            if(sscanf(line, "dffff", c, x, y, z, a)) continue;
            if(c < 0 || c >= PD_CITIES) continue;

            gPdcAt[c][0] = x, gPdcAt[c][1] = y, gPdcAt[c][2] = z, gPdcAt[c][3] = a;
            read++;
        }
        fclose(f);
    }

    new built = 0;
    for(new i = 0; i < PD_CITIES; i++) if(Pdc_Build(i)) built++;

    printf("[PDCARS] %d yards read, %d parked (%d cars each).", read, built, sizeof(gPdcModel));
    return read;
}

// -----------------------------------------------------------------------------

CMD:setpdgarage(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    if(sscanf(params, "s[8]", city))
        return Usage(playerid, "/setpdgarage <ls/sf/lv/desert>  -  stand where the first car goes, facing the way out");

    new c = PD_CityFromName(city);
    if(c == -1) return Usage(playerid, "/setpdgarage <ls/sf/lv/desert>");

    GetPlayerPos(playerid, gPdcAt[c][0], gPdcAt[c][1], gPdcAt[c][2]);
    GetPlayerFacingAngle(playerid, gPdcAt[c][3]);

    Pdc_Save();
    Pdc_Build(c);

    new t[210];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"yard is here -- "YELLOW_E"%d "WHITE_E"vehicles, five to a row. "GREY_E"They show in Cops and Robbers.",
        gPdCityName[c], sizeof(gPdcModel));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:pdcars(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    // No city named means all of them, which is what you want after a crash or
    // a night of somebody driving them into the sea.
    if(sscanf(params, "s[8]", city))
    {
        new n = 0;
        for(new c = 0; c < PD_CITIES; c++) if(Pdc_Build(c)) n++;

        new t[150];
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Parked the yards again -- "YELLOW_E"%d "WHITE_E"of "YELLOW_E"%d "WHITE_E"stations have one.", n, PD_CITIES);

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    new c = PD_CityFromName(city);
    if(c == -1) return Usage(playerid, "/pdcars [ls/sf/lv/desert]");

    if(!Pdc_Build(c)) return Error(playerid, "That station has no yard yet. /setpdgarage there first.");

    new t[140];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"yard is parked again.", gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:pdgarages(playerid)
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new s[700], row[110], Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"Station\tWhere\tDistance\n");

    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gPdcAt[c][2] == 0.0)
        {
            format(row, sizeof(row), ""WHITE_E"%s\t"GREY_E"not placed\t-\n", gPdCityName[c]);
        }
        else
        {
            format(row, sizeof(row), ""WHITE_E"%s\t"GREY_E"%.0f %.0f\t%.0fm\n",
                gPdCityName[c], gPdcAt[c][0], gPdcAt[c][1],
                VectorSize(px - gPdcAt[c][0], py - gPdcAt[c][1], pz - gPdcAt[c][2]));
        }

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Police yards", s, "Close", "");
}


// -----------------------------------------------------------------------------
//                          cars put down one at a time
// -----------------------------------------------------------------------------
// Separate from the yard on purpose: the yard is one spot and a set list, these
// are anywhere and any number, including four of the same model in a row.

#define PDC_LOOSE_MAX       300
#define PDC_LOOSE_FILE      "pd_cars.txt"

new Float:gPdcLoose[PDC_LOOSE_MAX][4];
new gPdcLooseModel[PDC_LOOSE_MAX];
new gPdcLooseCar[PDC_LOOSE_MAX];

// The city a car has been told it belongs to, which beats where it stands.
// -1 means nobody has said, and the position decides.
new gPdcLooseSaid[PDC_LOOSE_MAX] = {-1, ...};
new gPdcLooseN;

stock PdcLoose_Save()
{
    new File:f = fopen(PDC_LOOSE_FILE, io_write), line[110];

    if(!f) return 0;

    for(new i = 0; i < gPdcLooseN; i++)
    {
        // The sixth number is the city it was told it belongs to, or -1 for
        // "wherever it stands". Without it every restart undid /pdcarstocnr.
        format(line, sizeof(line), "%d %f %f %f %f %d\r\n", gPdcLooseModel[i],
            gPdcLoose[i][0], gPdcLoose[i][1], gPdcLoose[i][2], gPdcLoose[i][3],
            gPdcLooseSaid[i]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

// Builds a single one, so adding or removing never disturbs the rest.
// Called when the round changes city. Every police car steps into the world
// or out of it depending on whether its own city is the one being played.
stock Pdc_ApplyWorlds()
{
    new moved = 0, inround = 0, waiting = 0, elsewhere = 0;

    for(new c = 0; c < PD_CITIES; c++)
    {
        for(new i = 0; i < sizeof(gPdcModel); i++)
        {
            if(!VehOk(gPdcCar[c][i])) continue;

            SetVehicleVirtualWorld(gPdcCar[c][i], PdcWorldFor(c));
            moved++;
        }
    }

    for(new i = 0; i < gPdcLooseN; i++)
    {
        if(!VehOk(gPdcLooseCar[i])) continue;

        SetVehicleVirtualWorld(gPdcLooseCar[i], PdcLooseWorld(i));

        moved++;
    }

    // Counted from the vehicles themselves, not from what we meant to set.
    for(new c = 0; c < PD_CITIES; c++)
        for(new i = 0; i < sizeof(gPdcModel); i++)
        {
            if(!VehOk(gPdcCar[c][i])) continue;

            new w = GetVehicleVirtualWorld(gPdcCar[c][i]);

            if(w == PDC_WORLD) inround++;
            else if(w == PDC_WAITING) waiting++;
            else elsewhere++;
        }

    for(new i = 0; i < gPdcLooseN; i++)
    {
        if(!VehOk(gPdcLooseCar[i])) continue;

        new w = GetVehicleVirtualWorld(gPdcLooseCar[i]);

        if(w == PDC_WORLD) inround++;
        else if(w == PDC_WAITING) waiting++;
        else elsewhere++;
    }

    // Ids that now hold a different vehicle than the one we made.
    new stolen = 0;

    for(new i = 0; i < gPdcLooseN; i++)
    {
        if(!VehOk(gPdcLooseCar[i])) continue;

        if(GetVehicleModel(gPdcLooseCar[i]) != gPdcLooseModel[i]) stolen++;
    }

    printf("[PDCARS] %d moved. In the round %d, waiting %d, somewhere else %d. City is %d. Ids taken by something else: %d.",
        moved, inround, waiting, elsewhere, gCnrCity, stolen);

    return moved;
}

// Told beats stood-in. Every place that puts a loose car into a world asks
// this, so /pdcarstocnr survives a rebuild as well as a restart.
stock PdcLooseWorld(i)
{
    if(gPdcLooseSaid[i] != -1) return PdcWorldFor(gPdcLooseSaid[i]);

    return PdcWorldFor(PdcCityOf(gPdcLoose[i][0], gPdcLoose[i][1]));
}

forward PdcWorldTick();
public PdcWorldTick()
{
    new moved = 0;

    for(new i = 0; i < gPdcLooseN; i++)
    {
        if(!VehOk(gPdcLooseCar[i])) continue;

        new want = PdcLooseWorld(i);

        // Only the ones that have drifted, so this is a handful of calls and
        // usually none at all.
        if(GetVehicleVirtualWorld(gPdcLooseCar[i]) == want) continue;

        SetVehicleVirtualWorld(gPdcLooseCar[i], want);
        moved++;
    }

    for(new c = 0; c < PD_CITIES; c++)
        for(new k = 0; k < sizeof(gPdcModel); k++)
        {
            if(!VehOk(gPdcCar[c][k])) continue;

            new want = PdcWorldFor(c);

            if(GetVehicleVirtualWorld(gPdcCar[c][k]) == want) continue;

            SetVehicleVirtualWorld(gPdcCar[c][k], want);
            moved++;
        }

    // Only worth a line when something had actually gone astray, and then it
    // is the evidence for whatever did it.
    if(moved) printf("[PDCARS] %d had drifted out of their world and were put back.", moved);

    return moved;
}

stock PdcLoose_One(i)
{
    if(VehOk(gPdcLooseCar[i])) { DestroyVehicle(gPdcLooseCar[i]); gPdcLooseCar[i] = 0; }

    gPdcLooseCar[i] = CreateVehicle(gPdcLooseModel[i],
        gPdcLoose[i][0], gPdcLoose[i][1], gPdcLoose[i][2] + PdcLift(gPdcLooseModel[i]), gPdcLoose[i][3], 0, 1, -1,
        PdcHasSiren(gPdcLooseModel[i]) ? (0) : (1));

    if(VehOk(gPdcLooseCar[i]))
    {
        SetVehicleVirtualWorld(gPdcLooseCar[i], PdcLooseWorld(i));
        LinkVehicleToInterior(gPdcLooseCar[i], 0);

        Keep_Mark(gPdcLooseCar[i]);
    }
    return gPdcLooseCar[i];
}

stock PdcLoose_Build()
{
    for(new i = 0; i < PDC_LOOSE_MAX; i++)
    {
        if(VehOk(gPdcLooseCar[i])) { DestroyVehicle(gPdcLooseCar[i]); gPdcLooseCar[i] = 0; }

        if(i >= gPdcLooseN) continue;

        gPdcLooseCar[i] = CreateVehicle(gPdcLooseModel[i],
            gPdcLoose[i][0], gPdcLoose[i][1], gPdcLoose[i][2] + PdcLift(gPdcLooseModel[i]), gPdcLoose[i][3], 0, 1, -1,
            PdcHasSiren(gPdcLooseModel[i]) ? (0) : (1));

        if(VehOk(gPdcLooseCar[i]))
        {
            SetVehicleVirtualWorld(gPdcLooseCar[i], PdcLooseWorld(i));
            LinkVehicleToInterior(gPdcLooseCar[i], 0);

            Keep_Mark(gPdcLooseCar[i]);
        }
    }
    return gPdcLooseN;
}

stock PdcLoose_Load()
{
    new File:f = fopen(PDC_LOOSE_FILE, io_read), line[110];

    gPdcLooseN = 0;

    for(new i = 0; i < PDC_LOOSE_MAX; i++) gPdcLooseCar[i] = 0;

    if(f)
    {
        while(fread(f, line) && gPdcLooseN < PDC_LOOSE_MAX)
        {
            new model, Float:x, Float:y, Float:z, Float:a, said;

            // The city is optional, so a file written before this still reads.
            if(sscanf(line, "dffffD(-1)", model, x, y, z, a, said)) continue;

            gPdcLooseModel[gPdcLooseN] = model;
            gPdcLoose[gPdcLooseN][0] = x, gPdcLoose[gPdcLooseN][1] = y;
            gPdcLoose[gPdcLooseN][2] = z, gPdcLoose[gPdcLooseN][3] = a;
            gPdcLooseSaid[gPdcLooseN] = (said >= 0 && said < PD_CITIES) ? (said) : (-1);

            gPdcLooseN++;
        }
        fclose(f);
    }

    new made = PdcLoose_Build(), real = 0;

    for(new i = 0; i < gPdcLooseN; i++)
        if(VehOk(gPdcLooseCar[i]) && gPdcLooseCar[i] != INVALID_VEHICLE_ID) real++;

    // If these two disagree the vehicle pool refused them, which is the one
    // thing that looks exactly like nothing happening.
    printf("[PDCARS] %d single cars asked for, %d actually made.", made, real);

    Pdc_ApplyWorlds();
    return gPdcLooseN;
}

CMD:pdcarstocnr(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    if(sscanf(params, "s[8]", city))
        return Usage(playerid, "/pdcarstocnr <ls/sf/lv/desert>  -  every police car inside that city joins its round");

    new c = PD_CityFromName(city);

    if(c == -1) return Usage(playerid, "/pdcarstocnr <ls/sf/lv/desert>");

    new took = 0, already = 0;

    for(new i = 0; i < gPdcLooseN; i++)
    {
        if(!VehOk(gPdcLooseCar[i])) continue;

        if(gPdcLooseSaid[i] == c) { already++; continue; }

        // Inside that city's bounds, or already filed under it by position.
        if(CnrCityAt(gPdcLoose[i][0], gPdcLoose[i][1]) != c) continue;

        gPdcLooseSaid[i] = c;
        took++;
    }

    Pdc_ApplyWorlds();
    PdcLoose_Save();

    new t[220];

    if(!took && !already)
        return Error(playerid, "No police cars are standing inside that city.");

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"police cars belong to "YELLOW_E"%s"WHITE_E". "GREY_E"%d were already. They are in the world while the round is there.",
        took + already, gPdCityName[c], already);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:addpdcar(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gPdcLooseN >= PDC_LOOSE_MAX) return Error(playerid, "That is as many single cars as there is room for.");

    new model;

    if(sscanf(params, "d", model))
        return Usage(playerid, "/addpdcar <model>  -  596 LSPD, 597 SFPD, 598 LVPD, 490 FBI, 523 bike, 497 heli, 599 ranger");

    if(model < 400 || model > 611) return Error(playerid, "Vehicle models run from 400 to 611.");

    new Float:px, Float:py, Float:pz, Float:pa;

    GetPlayerPos(playerid, px, py, pz);
    GetPlayerFacingAngle(playerid, pa);

    // In front of you, facing the same way you are.
    gPdcLoose[gPdcLooseN][0] = px - floatsin(pa, degrees) * PDC_AHEAD;
    gPdcLoose[gPdcLooseN][1] = py + floatcos(pa, degrees) * PDC_AHEAD;
    gPdcLoose[gPdcLooseN][2] = pz;
    gPdcLoose[gPdcLooseN][3] = pa;
    gPdcLooseModel[gPdcLooseN] = model;

    PdcLoose_One(gPdcLooseN);

    gPdcLooseN++;

    PdcLoose_Save();

    new t[190];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Car "YELLOW_E"%d "WHITE_E"is a "YELLOW_E"%d "WHITE_E"here. "GREY_E"Say it again for another of the same.",
        gPdcLooseN, model);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:delpdcar(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/delpdcar <number from /pdcarlist>");
    if(n < 1 || n > gPdcLooseN) return Error(playerid, "There is no car with that number.");

    n--;

    // Just this one.
    if(VehOk(gPdcLooseCar[n])) { DestroyVehicle(gPdcLooseCar[n]); gPdcLooseCar[n] = 0; }

    // The vehicle ids move down with everything else, so the rest are left
    // standing exactly where they are.
    for(new i = n; i < gPdcLooseN - 1; i++)
    {
        gPdcLoose[i][0] = gPdcLoose[i + 1][0];
        gPdcLoose[i][1] = gPdcLoose[i + 1][1];
        gPdcLoose[i][2] = gPdcLoose[i + 1][2];
        gPdcLoose[i][3] = gPdcLoose[i + 1][3];
        gPdcLooseModel[i] = gPdcLooseModel[i + 1];
        gPdcLooseCar[i] = gPdcLooseCar[i + 1];
    }

    gPdcLooseCar[gPdcLooseN - 1] = 0;
    gPdcLooseN--;

    PdcLoose_Save();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That car is gone.");
}

CMD:pdcarlist(playerid)
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gPdcLooseN) return Error(playerid, "No single cars yet. /addpdcar <model>");

    new s[1400], row[110], Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"#\tModel\tWhere\tDistance\n");

    for(new i = 0; i < gPdcLooseN; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d\t"GREY_E"%d\t"WHITE_E"%.0f %.0f\t"GREY_E"%.0fm\n",
            i + 1, gPdcLooseModel[i], gPdcLoose[i][0], gPdcLoose[i][1],
            VectorSize(px - gPdcLoose[i][0], py - gPdcLoose[i][1], pz - gPdcLoose[i][2]));

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Single police cars", s, "Close", "");
}


// The numbers, because a model id is not something anybody should have to
// remember. Everything Void listed, and nothing else.
CMD:pdmodels(playerid)
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new s[900];

    strcat(s, ""GREY_E"Vehicle\tID\n");
    strcat(s, ""WHITE_E"LSPD\t"YELLOW_E"596\n");
    strcat(s, ""WHITE_E"SFPD\t"YELLOW_E"597\n");
    strcat(s, ""WHITE_E"LVPD\t"YELLOW_E"598\n");
    strcat(s, ""WHITE_E"PD Jeep (Ranger)\t"YELLOW_E"599\n");
    strcat(s, ""WHITE_E"Police bike (HPV1000)\t"YELLOW_E"523\n");
    strcat(s, ""WHITE_E"FBI Jeep (Rancher)\t"YELLOW_E"490\n");
    strcat(s, ""WHITE_E"PD Helicopter (Maverick)\t"YELLOW_E"497\n");
    strcat(s, ""WHITE_E"SWAT van (Enforcer)\t"YELLOW_E"427\n");
    strcat(s, ""WHITE_E"SWAT tank (S.W.A.T.)\t"YELLOW_E"601\n");
    strcat(s, ""WHITE_E"FBI Truck\t"YELLOW_E"528\n");
    strcat(s, ""WHITE_E"Cheetah\t"YELLOW_E"415\n");
    strcat(s, ""WHITE_E"Infernus\t"YELLOW_E"411\n");

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Police vehicle ids", s, "Close", "");
}


// A whole row at once: from where you stand, out to your right, every one
// facing the way you are facing.
CMD:addpdrow(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new model, count, Float:gap;

    if(sscanf(params, "ddF(-1.0)", model, count, gap))
        return Usage(playerid, "/addpdrow <model> <how many> [gap, 4.2m]  -  stand at the first, facing the way they should face");

    if(model < 400 || model > 611) return Error(playerid, "Vehicle models run from 400 to 611.");
    if(count < 1 || count > 20) return Error(playerid, "Between one and twenty at a time.");
    // Not given means whatever suits that model: a metre and a half for a bike,
    // four for a car.
    if(gap < 0.0) gap = PdcGap(model);

    if(gap < 1.0 || gap > 30.0) return Error(playerid, "A gap between one and thirty metres.");

    if(gPdcLooseN + count > PDC_LOOSE_MAX)
        return Error(playerid, "That would be more single cars than there is room for.");

    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // The row starts in front of you, for the same reason a single one does.
    x -= floatsin(a, degrees) * PDC_AHEAD;
    y += floatcos(a, degrees) * PDC_AHEAD;

    // To the right of where you are facing, which is the way a row of cars in
    // a yard is parked.
    new Float:rx = floatcos(a, degrees), Float:ry = floatsin(a, degrees);

    for(new i = 0; i < count; i++)
    {
        gPdcLoose[gPdcLooseN][0] = x + rx * (gap * float(i));
        gPdcLoose[gPdcLooseN][1] = y + ry * (gap * float(i));
        gPdcLoose[gPdcLooseN][2] = z;
        gPdcLoose[gPdcLooseN][3] = a;
        gPdcLooseModel[gPdcLooseN] = model;

        PdcLoose_One(gPdcLooseN);
        gPdcLooseN++;
    }

    PdcLoose_Save();

    new t[200];
    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"of model "YELLOW_E"%d"WHITE_E", in a row from here. "GREY_E"Wrong way round? "WHITE_E"/delpdrow %d"GREY_E".",
        count, model, count);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Takes back the last few, for when the row went the wrong way.
CMD:delpdrow(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new count;

    if(sscanf(params, "d", count)) return Usage(playerid, "/delpdrow <how many of the last ones>");
    if(count < 1 || count > gPdcLooseN) return Error(playerid, "There are not that many to take back.");

    // Only the ones being taken back.
    for(new i = gPdcLooseN - count; i < gPdcLooseN; i++)
    {
        if(VehOk(gPdcLooseCar[i])) { DestroyVehicle(gPdcLooseCar[i]); gPdcLooseCar[i] = 0; }
    }

    gPdcLooseN -= count;

    PdcLoose_Save();

    new t[140];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Took back the last "YELLOW_E"%d"WHITE_E". "GREY_E"%d left.", count, gPdcLooseN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// Everything placed within so many metres of where you stand. The quick way to
// undo a yard that came out wrong: stand in it, clear it, lay it again.
CMD:delpdnear(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:r;

    if(sscanf(params, "F(10.0)", r)) r = 10.0;
    if(r < 1.0 || r > 200.0) return Error(playerid, "A radius between one metre and two hundred.");

    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new gone = 0;

    // Backwards, so removing one does not move the ones still to be looked at.
    for(new i = gPdcLooseN - 1; i >= 0; i--)
    {
        if(VectorSize(px - gPdcLoose[i][0], py - gPdcLoose[i][1], pz - gPdcLoose[i][2]) > r) continue;

        if(VehOk(gPdcLooseCar[i])) { DestroyVehicle(gPdcLooseCar[i]); gPdcLooseCar[i] = 0; }

        for(new j = i; j < gPdcLooseN - 1; j++)
        {
            gPdcLoose[j][0] = gPdcLoose[j + 1][0];
            gPdcLoose[j][1] = gPdcLoose[j + 1][1];
            gPdcLoose[j][2] = gPdcLoose[j + 1][2];
            gPdcLoose[j][3] = gPdcLoose[j + 1][3];
            gPdcLooseModel[j] = gPdcLooseModel[j + 1];
            gPdcLooseCar[j] = gPdcLooseCar[j + 1];
        }

        gPdcLooseCar[gPdcLooseN - 1] = 0;
        gPdcLooseN--;
        gone++;
    }

    PdcLoose_Save();

    new t[190];
    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"taken out within "YELLOW_E"%.0f"WHITE_E"m. "GREY_E"%d police vehicles left in all.",
        gone, r, gPdcLooseN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// What is that. Points at the nearest vehicle and says its id, its model and
// which of the server's own lists it belongs to -- or none of them.
// Void calls this one /dl. Senior Admin rather than the eight it was: it only
// reads, and the people who need to know what a car is are the people already
// dealing with it.
CMD:dl(playerid, params[]) return cmd_whatveh(playerid, params);

CMD:whatveh(playerid, params[])
{
    if(pAdmin[playerid] < 6) return Error(playerid, "You are not authorized to use this command!");

    new Float:r;

    if(sscanf(params, "F(20.0)", r)) r = 20.0;

    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new best = 0, Float:bestd = r;

    for(new v = 1; v < MAX_VEHICLES; v++)
    {
        new Float:x, Float:y, Float:z;

        if(!GetVehiclePos(v, x, y, z)) continue;
        if(x == 0.0 && y == 0.0) continue;

        new Float:d = VectorSize(px - x, py - y, pz - z);

        if(d < bestd) bestd = d, best = v;
    }

    // Even a miss is worth something: where the player is standing is what
    // lets the search happen in the right part of the map next time.
    if(!best)
    {
        new e[190];

        format(e, sizeof(e), ""RED_E"Server: "GREY_E"No vehicle within %.0fm. You are at "WHITE_E"%.1f %.1f %.1f"GREY_E", world %d, interior %d.",
            r, px, py, pz, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));

        printf("[WHATVEH] %s found nothing within %.0fm at %.1f %.1f %.1f, world %d, interior %d.",
            pName[playerid], r, px, py, pz, GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));

        return SendClientMessage(playerid, COLOR_GREY, e);
    }

    // Which of ours, if any.
    new where[32];

    format(where, sizeof(where), "not one of ours");

    for(new i = 0; i < gPdcLooseN; i++)
        if(gPdcLooseCar[i] == best) format(where, sizeof(where), "a /addpdcar one, #%d", i + 1);

    for(new c = 0; c < PD_CITIES; c++)
        for(new i = 0; i < sizeof(gPdcModel); i++)
            if(gPdcCar[c][i] == best) format(where, sizeof(where), "in the %s yard", gPdCityName[c]);

    new Float:x, Float:y, Float:z, t[210];

    GetVehiclePos(best, x, y, z);

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"id "YELLOW_E"%d"WHITE_E", model "YELLOW_E"%d"WHITE_E", at "YELLOW_E"%.1f %.1f %.1f"WHITE_E" -- %s. "GREY_E"World %d.",
        best, GetVehicleModel(best), x, y, z, where, GetVehicleVirtualWorld(best));

    printf("[WHATVEH] id %d model %d at %.1f %.1f %.1f world %d -- %s", best, GetVehicleModel(best), x, y, z, GetVehicleVirtualWorld(best), where);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// -----------------------------------------------------------------------------
//                                  /rpv
// -----------------------------------------------------------------------------
// Somebody spawns a Shamal on top of eight people and flies it into them.
// This takes it away where it stands, without going anywhere near the panel.
//
//   /rpv            the nearest vehicle to you
//   /rpv <player>   the one he is in, which is the case that matters: a man
//                   driving at people is not standing next to you.
//
// Only vehicles a player spawned. The server's own cars -- the street, the
// dealerships, the police garages -- are left alone, because taking one of
// those away is a hole in the map until the next restart, and /respawnvehicles
// is the command for that.

// Did a player conjure this, or has it always been there? Only the first kind
// is taken away. A spawned car is one somebody asked for -- /v, or a private
// vehicle he owns -- and those are the ones that get flown at people.
stock Rpv_IsPlayerCar(v)
{
    foreach(new i : Player)
    {
        if(pSpawnVehicle[i] == v) return 1;
        if(PlayerVehicle[i][0] == v || PlayerVehicle[i][1] == v) return 1;
    }

    return 0;
}

CMD:rpv(playerid, params[])
{
    if(pAdmin[playerid] < PDC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new target = INVALID_PLAYER_ID, v = INVALID_VEHICLE_ID, who[32];

    // A name or an id, if one was given at all.
    if(!sscanf(params, "k<player_name>", target) && target != INVALID_PLAYER_ID)
    {
        if(!IsPlayerInAnyVehicle(target))
            return Error(playerid, "He is not in a vehicle.");

        v = GetPlayerVehicleID(target);

        format(who, sizeof(who), " (%s was in it)", pName[target]);
    }
    else
    {
        new Float:px, Float:py, Float:pz, Float:best = 30.0;

        GetPlayerPos(playerid, px, py, pz);

        for(new i = 1; i < MAX_VEHICLES; i++)
        {
            new Float:x, Float:y, Float:z;

            if(!GetVehiclePos(i, x, y, z)) continue;
            if(x == 0.0 && y == 0.0) continue;

            new Float:d = VectorSize(px - x, py - y, pz - z);

            if(d >= best) continue;

            best = d, v = i;
        }

        if(v == INVALID_VEHICLE_ID)
            return Error(playerid, "No vehicle within thirty metres. Name a player instead: /rpv <ID/name>.");
    }

    if(!IsValidVehicle(v)) return Error(playerid, "That is not a vehicle any more.");

    // The server's own cars stay. Destroying one leaves a gap in the street
    // until the next restart, and /respawnvehicles is the command for that.
    if(!Rpv_IsPlayerCar(v))
        return Error(playerid, "That is one of the server's own vehicles, not a spawned one. Leave it be.");

    new model = GetVehicleModel(v), t[160];

    // Anybody sitting in it is put out first, so nobody is left falling.
    foreach(new i : Player)
    {
        if(!IsPlayerInVehicle(i, v)) continue;

        RemovePlayerFromVehicle(i);
        Error(i, "An administrator has taken that vehicle away.");
    }

    DestroyVehicle(v);

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"Vehicle "WHITE_E"%d"GREY_E" (model %d) removed%s.",
        v, model, who);
    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[RPV] %s removed vehicle %d (model %d)%s.", pName[playerid], v, model, who);

    return 1;
}
