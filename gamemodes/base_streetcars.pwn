// =============================================================================
//                          The cars parked in the streets
// =============================================================================
// The police yards are placed from inside the game; the streets are not, and a
// city with nothing parked in it is a city nobody walks through. This is the
// same idea as base_pdcars.pwn, without the stations: stand where a car should
// be, facing the way it should face, and say so. A row goes down in one line.
//
// They live in freeroam for now. When Void says where they belong in Cops and
// Robbers, SC_WORLD is the one number that moves the whole fleet.

#define SC_FILE             "street_cars.txt"
#define SC_STAFF_LEVEL      8
#define SC_MAX              1000
// Only the fallback for a row written before cars carried their own world.
#define SC_WORLD            0       // freeroam; 20 is Cops and Robbers
#define SC_AHEAD            2.8     // in front of you, never on top of you
#define SC_RESPAWN          120     // seconds before an abandoned one goes back

#define DIALOG_SC_CAT       4730
#define DIALOG_SC_MODEL     4731

// -----------------------------------------------------------------------------
//                        what there is to choose from
// -----------------------------------------------------------------------------
// Model ids only. The names come from the gamemode's own table, so a car named
// here is named the same way it is named everywhere else.

#define SC_CATS             10

new const gScCatName[SC_CATS][] =
{
    "Sport", "Bikes", "Sedans", "Industrial", "Trucks", "Off-Road", "Helicopter",
    "Lowriders", "Vans", "Service"
};

// A word each, so the list says what the category is for rather than only what
// is in it.
new const gScCatWhat[SC_CATS][] =
{
    "fast and light",
    "two wheels, and the pedal ones",
    "ordinary traffic; the streets need these most",
    "working vehicles for yards and sites",
    "the big rigs, for the highways",
    "for the desert and the hills",
    "the civilian Maverick and the Sparrow",
    "the ones that sit low; good outside a bar",
    "deliveries, campers and work vans",
    "a taxi, a bus, a tow truck -- what a street really has"
};

new const gScSport[]  = {402, 411, 415, 429, 439, 451, 475, 477, 480, 494, 496, 502, 506, 533, 541,
                         555, 558, 559, 560, 562, 565, 587, 589, 602, 603};
new const gScBikes[]  = {448, 461, 462, 463, 468, 471, 481, 509, 510, 521, 522, 581, 586};
new const gScSedans[] = {401, 404, 405, 410, 419, 421, 426, 436, 442, 445, 458, 466, 467, 474, 479,
                         491, 492, 507, 516, 517, 518, 526, 527, 529, 540, 542, 546, 547, 549, 550,
                         551, 561, 566, 567, 580, 585, 604};
new const gScIndus[]  = {408, 414, 428, 456, 483, 498, 499, 524, 532, 552, 574, 578, 609};
new const gScTrucks[] = {403, 443, 455, 514, 515};
// The Dune sat under Trucks, where nobody looking for a desert toy would find
// it.
new const gScOff[]    = {400, 422, 424, 444, 470, 489, 495, 500, 505, 568, 573, 579};
new const gScHeli[]   = {469, 487};
new const gScLow[]    = {412, 534, 535, 536, 575, 576};
new const gScVans[]   = {413, 418, 440, 459, 482, 508, 543, 554, 582, 600, 605};
new const gScServ[]   = {420, 431, 437, 438, 525, 572, 588};

// How many of each, so one loop can walk any of them.
stock Sc_CatSize(c)
{
    switch(c)
    {
        case 0: return sizeof(gScSport);
        case 1: return sizeof(gScBikes);
        case 2: return sizeof(gScSedans);
        case 3: return sizeof(gScIndus);
        case 4: return sizeof(gScTrucks);
        case 5: return sizeof(gScOff);
        case 6: return sizeof(gScHeli);
        case 7: return sizeof(gScLow);
        case 8: return sizeof(gScVans);
        case 9: return sizeof(gScServ);
    }
    return 0;
}

stock Sc_CatModel(c, i)
{
    switch(c)
    {
        case 0: return gScSport[i];
        case 1: return gScBikes[i];
        case 2: return gScSedans[i];
        case 3: return gScIndus[i];
        case 4: return gScTrucks[i];
        case 5: return gScOff[i];
        case 6: return gScHeli[i];
        case 7: return gScLow[i];
        case 8: return gScVans[i];
        case 9: return gScServ[i];
    }
    return 0;
}

stock Sc_CatFromName(const what[])
{
    for(new c = 0; c < SC_CATS; c++)
        if(!strcmp(what, gScCatName[c], true)) return c;

    // "off" and "offroad" for the one with the hyphen in it.
    if(!strcmp(what, "off", true) || !strcmp(what, "offroad", true)) return 5;
    if(!strcmp(what, "heli", true) || !strcmp(what, "maverick", true)) return 6;
    if(!strcmp(what, "low", true) || !strcmp(what, "lowrider", true)) return 7;
    if(!strcmp(what, "van", true)) return 8;

    return -1;
}

// Which category a model belongs to, for the listing.
stock Sc_CatOf(model)
{
    for(new c = 0; c < SC_CATS; c++)
        for(new i = 0, n = Sc_CatSize(c); i < n; i++)
            if(Sc_CatModel(c, i) == model) return c;

    return -1;
}

// -----------------------------------------------------------------------------
//                          where each one is standing
// -----------------------------------------------------------------------------

new Float:gScAt[SC_MAX][4];         // x, y, z, angle
new gScModel[SC_MAX];
new gScCar[SC_MAX];
new gScN;

// Is this one of the cars standing about in the city?
//
// Asked by the crime radio: taking one of these is theft, and taking a VIP
// car, a police car or anything another system made is not. Answering from
// the list of cars this file actually placed means nothing else can be
// reported by mistake.
stock Sc_IsStreetCar(vehicleid)
{
    if(vehicleid == INVALID_VEHICLE_ID) return 0;

    for(new i = 0; i < gScN; i++)
        if(gScCar[i] == vehicleid) return 1;

    return 0;
}

// A bike sits lower than a car and takes less room. The same two figures the
// police yards use, for the same reason.
stock Sc_IsBike(model)
{
    switch(model)
    {
        case 448, 461, 462, 463, 468, 471, 481, 509, 510, 521, 522, 523, 581, 586: return 1;
    }
    return 0;
}

// GetPlayerPos gives the middle of a standing man, about a metre off the road.
stock Float:Sc_Lift(model) return Sc_IsBike(model) ? (-0.55) : (-0.30);
stock Float:Sc_Gap(model) return Sc_IsBike(model) ? (1.6) : (4.2);

// Which world each car stands in, alongside where it stands.
new gScWorld[SC_MAX];

// And which city of the round it belongs to. -1 is a car that is not part of
// Cops and Robbers at all, which is every car until it is given a city.
new gScCity[SC_MAX];

// Somewhere for a city's cars to wait while the round is elsewhere. Nobody is
// ever in this world, so nobody ever sees them.
#define SC_WAITING_WORLD    9200

// Where a car should be right now.
stock Sc_WorldFor(i)
{
    if(gScCity[i] < 0) return gScWorld[i];

    return (gScCity[i] == gCnrCity) ? (20) : (SC_WAITING_WORLD);
}

// Called when the round changes city: the outgoing city's cars step out of the
// world and the incoming city's step into it. Nothing is created or destroyed,
// so a car somebody drove into a wall stays where he left it.
stock Sc_ApplyWorlds()
{
    new moved = 0;

    for(new i = 0; i < gScN; i++)
    {
        if(gScCar[i] < 1 || gScCity[i] < 0) continue;

        SetVehicleVirtualWorld(gScCar[i], Sc_WorldFor(i));
        moved++;
    }
    return moved;
}

// What to call it in a message, so the number means something.
stock Sc_WorldName(world, out[], len)
{
    if(world == 0) format(out, len, "freeroam");
    else if(world == 20) format(out, len, "Cops and Robbers");
    else format(out, len, "world %d", world);

    return 1;
}

stock Sc_Save()
{
    new File:f = fopen(SC_FILE, io_write), line[110];

    if(!f) return 0;

    for(new i = 0; i < gScN; i++)
    {
        format(line, sizeof(line), "%d %f %f %f %f %d %d\r\n", gScModel[i],
            gScAt[i][0], gScAt[i][1], gScAt[i][2], gScAt[i][3], gScWorld[i], gScCity[i]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

// One at a time, so adding or taking one away never disturbs the rest.
stock Sc_One(i)
{
    if(VehOk(gScCar[i])) { DestroyVehicle(gScCar[i]); gScCar[i] = 0; }

    // -1: never respawn on its own. A car left in the street stays in the
    // street, and a burnt one is put back by Keep_OnDeath at the moment it
    // burns rather than two minutes later.
    gScCar[i] = CreateVehicle(gScModel[i],
        gScAt[i][0], gScAt[i][1], gScAt[i][2] + Sc_Lift(gScModel[i]), gScAt[i][3],
        -1, -1, -1);

    if(VehOk(gScCar[i]))
    {
        SetVehicleVirtualWorld(gScCar[i], Sc_WorldFor(i));
        LinkVehicleToInterior(gScCar[i], 0);

        Keep_Mark(gScCar[i]);
    }
    return gScCar[i];
}

stock Sc_Build()
{
    for(new i = 0; i < SC_MAX; i++)
    {
        if(VehOk(gScCar[i])) { DestroyVehicle(gScCar[i]); gScCar[i] = 0; }

        if(i < gScN) Sc_One(i);
    }
    return gScN;
}

stock Sc_Load()
{
    new File:f = fopen(SC_FILE, io_read), line[110];

    gScN = 0;

    if(f)
    {
        while(fread(f, line) && gScN < SC_MAX)
        {
            new model, world, city; new Float:x, Float:y, Float:z, Float:a;

            // Both are optional: rows written before they existed are freeroam
            // cars belonging to no city, which is where they already were.
            if(sscanf(line, "dffffD(0)D(-1)", model, x, y, z, a, world, city)) continue;
            if(model < 400 || model > 611) continue;

            gScModel[gScN] = model;
            gScAt[gScN][0] = x;
            gScAt[gScN][1] = y;
            gScAt[gScN][2] = z;
            gScAt[gScN][3] = a;
            gScWorld[gScN] = world;
            gScCity[gScN] = (city >= 0 && city < CNR_CITIES) ? (city) : (-1);

            gScN++;
        }
        fclose(f);
    }

    Sc_Build();

    printf("[STREETCARS] %d parked.", gScN);
    return gScN;
}

// -----------------------------------------------------------------------------
//                                the commands
// -----------------------------------------------------------------------------

// Puts one down in front of a man, wherever the model came from -- the panel
// and the command both end up here.
stock Sc_Park(playerid, model)
{
    if(gScN >= SC_MAX) return Error(playerid, "That is as many street cars as there is room for.");
    if(model < 400 || model > 611) return Error(playerid, "Vehicle models run from 400 to 611.");

    new Float:px, Float:py, Float:pz, Float:pa;

    GetPlayerPos(playerid, px, py, pz);
    GetPlayerFacingAngle(playerid, pa);

    // In front of you, facing the way you are -- standing inside one as it
    // appears is what dents them.
    gScAt[gScN][0] = px - floatsin(pa, degrees) * SC_AHEAD;
    gScAt[gScN][1] = py + floatcos(pa, degrees) * SC_AHEAD;
    gScAt[gScN][2] = pz;
    gScAt[gScN][3] = pa;
    gScModel[gScN] = model;

    // The world you are standing in. On a Cops and Robbers spawn that is 20,
    // so the car is there for the round and nowhere else.
    gScWorld[gScN] = GetPlayerVirtualWorld(playerid);
    gScCity[gScN] = -1;

    if(!VehOk(Sc_One(gScN)))
    {
        // The row is not kept: a street car with no vehicle is a line in the
        // file that will never draw anything.
        return Error(playerid, "The server has no vehicle slots left. Free some with /thinfleet, then try again.");
    }

    gScN++;

    Sc_Save();

    new t[220], w[24];

    Sc_WorldName(gScWorld[gScN - 1], w, sizeof(w));

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"(%d) parked in "WHITE_E"%s"GREY_E". "WHITE_E"%d "GREY_E"altogether. "WHITE_E"/delstreetnear"GREY_E" if it sits wrong.",
        vehName[model - 400], model, w, gScN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:addstreetcar(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new model;

    if(sscanf(params, "d", model))
        return Usage(playerid, "/addstreetcar <model>  -  or just /carmodels and pick one");

    new r = Sc_Park(playerid, model);

    // No copy is made. /carstocnr moves the car itself into the round when its
    // city is being played, which is one vehicle instead of two.
    return r;
}

CMD:addstreetrow(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new model, count; new Float:gap;

    if(sscanf(params, "ddF(-1.0)", model, count, gap))
        return Usage(playerid, "/addstreetrow <model> <how many> [gap]  -  stand at the first, facing the way they should face");

    if(model < 400 || model > 611) return Error(playerid, "Vehicle models run from 400 to 611.");
    if(count < 1 || count > 20) return Error(playerid, "Between one and twenty at a time.");

    if(gap < 0.0) gap = Sc_Gap(model);
    if(gap < 1.0 || gap > 30.0) return Error(playerid, "A gap between one and thirty metres.");

    if(gScN + count > SC_MAX) return Error(playerid, "That would be more than there is room for.");

    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    x -= floatsin(a, degrees) * SC_AHEAD;
    y += floatcos(a, degrees) * SC_AHEAD;

    // To your right, which is how a kerb is parked.
    new Float:rx = floatcos(a, degrees), Float:ry = floatsin(a, degrees);

    for(new i = 0; i < count; i++)
    {
        gScAt[gScN][0] = x + rx * (gap * float(i));
        gScAt[gScN][1] = y + ry * (gap * float(i));
        gScAt[gScN][2] = z;
        gScAt[gScN][3] = a;
        gScModel[gScN] = model;
        gScWorld[gScN] = GetPlayerVirtualWorld(playerid);
        gScCity[gScN] = -1;

        Sc_One(gScN);
        gScN++;
    }

    Sc_Save();

    new t[210];

    new w[24];

    Sc_WorldName(GetPlayerVirtualWorld(playerid), w, sizeof(w));

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"%s "GREY_E"in a row from here, in "WHITE_E"%s"GREY_E". "WHITE_E"/delstreetrow %d"GREY_E" takes them back.",
        count, vehName[model - 400], w, count);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Takes one out by its number, and closes the gap behind it.
stock Sc_Remove(n)
{
    if(VehOk(gScCar[n])) { DestroyVehicle(gScCar[n]); gScCar[n] = 0; }

    for(new i = n; i < gScN - 1; i++)
    {
        gScWorld[i] = gScWorld[i + 1];
        gScCity[i] = gScCity[i + 1];
        gScAt[i][0] = gScAt[i + 1][0];
        gScAt[i][1] = gScAt[i + 1][1];
        gScAt[i][2] = gScAt[i + 1][2];
        gScAt[i][3] = gScAt[i + 1][3];
        gScModel[i] = gScModel[i + 1];
        gScCar[i] = gScCar[i + 1];
    }

    gScCar[gScN - 1] = 0;
    gScN--;
    return 1;
}

CMD:delstreetcar(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/delstreetcar <number from /streetcars>");
    if(n < 1 || n > gScN) return Error(playerid, "There is no street car with that number.");

    Sc_Remove(n - 1);
    Sc_Save();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That one is gone.");
}

// The last few, for when a row went the wrong way.
CMD:delstreetrow(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new count;

    if(sscanf(params, "d", count)) return Usage(playerid, "/delstreetrow <how many>  -  takes back the last few");
    if(count < 1 || count > gScN) return Error(playerid, "There are not that many.");

    for(new i = 0; i < count; i++) Sc_Remove(gScN - 1);

    Sc_Save();

    new t[140];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"taken back. "WHITE_E"%d "GREY_E"left in the streets.", count, gScN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// The nearest one, for when you can see the mistake but not its number.
CMD:delstreetnear(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:range;

    if(sscanf(params, "F(12.0)", range)) range = 12.0;

    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new best = -1; new Float:bestd = range;

    new world = GetPlayerVirtualWorld(playerid);

    for(new i = 0; i < gScN; i++)
    {
        if(Sc_WorldFor(i) != world) continue;

        new Float:d = VectorSize(px - gScAt[i][0], py - gScAt[i][1], pz - gScAt[i][2]);

        if(d < bestd) bestd = d, best = i;
    }

    if(best == -1) return Error(playerid, "Nothing of ours within that many metres of you, in this world.");

    new model = gScModel[best];

    Sc_Remove(best);
    Sc_Save();

    new t[150];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"taken away. "WHITE_E"%d "GREY_E"left.", vehName[model - 400], gScN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// What is parked, nearest first, so the numbers mean something where you stand.
CMD:streetcars(playerid)
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gScN) return Error(playerid, "Nothing parked yet. /addstreetcar puts the first one down.");

    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new s[3800], row[150], bool:listed[SC_MAX];

    strcat(s, ""GREY_E"No.\tWhat\tWhere\tHow far\n");

    // Near first, and only the closest thirty: a list of four hundred is not a
    // list, and the ones you are standing next to are the ones you meant.
    for(new shown = 0; shown < 30; shown++)
    {
        new best = -1; new Float:bestd = 99999.0;

        for(new i = 0; i < gScN; i++)
        {
            if(listed[i]) continue;

            new Float:d = VectorSize(px - gScAt[i][0], py - gScAt[i][1], pz - gScAt[i][2]);

            if(d < bestd) bestd = d, best = i;
        }

        if(best == -1) break;

        listed[best] = true;

        // The category was the third column; which world it is in matters
        // more, because that is what decides whether you can see it.
        new w[24];

        if(gScCity[best] >= 0) format(w, sizeof(w), "%s", gPdCityName[gScCity[best]]);
        else Sc_WorldName(gScWorld[best], w, sizeof(w));

        format(row, sizeof(row), ""WHITE_E"%d\t"GREY_E"%s\t%s\t%0.0fm\n",
            best + 1, vehName[gScModel[best] - 400], w, bestd);

        strcat(s, row);
    }

    format(row, sizeof(row), ""GREY_E"\t%d parked in all\t\t\n", gScN);
    strcat(s, row);

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Street cars", s, "Close", "");
}


// -----------------------------------------------------------------------------
//                            the panel, two clicks deep
// -----------------------------------------------------------------------------

stock Sc_ShowCats(playerid)
{
    new s[2400], row[300];

    strcat(s, ""GREY_E"Category\tModel ids\n");

    for(new c = 0; c < SC_CATS; c++)
    {
        new ids[240], one[8];

        ids[0] = EOS;

        for(new i = 0, n = Sc_CatSize(c); i < n; i++)
        {
            format(one, sizeof(one), "%s%d", (i) ? (" ") : (""), Sc_CatModel(c, i));
            strcat(ids, one, sizeof(ids));
        }

        format(row, sizeof(row), ""WHITE_E"%s\t"YELLOW_E"%s\n", gScCatName[c], ids);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, DIALOG_SC_CAT, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Vehicles", s, "Open", "Close");
}

stock Sc_ShowModels(playerid, c)
{
    SetPVarInt(playerid, "ScCat", c + 1);

    new s[3400], row[160], title[64];

    strcat(s, ""GREY_E"ID\tWhat\tA row of five\n");

    for(new i = 0, n = Sc_CatSize(c); i < n; i++)
    {
        new model = Sc_CatModel(c, i);

        format(row, sizeof(row), ""YELLOW_E"%d\t"WHITE_E"%s\t"GREY_E"/addstreetrow %d 5\n",
            model, vehName[model - 400], model);

        strcat(s, row);
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s", gScCatName[c]);

    return ShowPlayerDialog(playerid, DIALOG_SC_MODEL, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Park it", "Back");
}

stock Sc_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid == DIALOG_SC_CAT)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= SC_CATS) return 1;

        Sc_ShowModels(playerid, listitem);
        return 1;
    }

    if(dialogid == DIALOG_SC_MODEL)
    {
        new c = GetPVarInt(playerid, "ScCat") - 1;

        // The right-hand button goes back a step rather than closing, so
        // picking the wrong category costs one click.
        if(!response) return Sc_ShowCats(playerid);

        if(c < 0 || c >= SC_CATS) return 1;
        if(listitem < 0 || listitem >= Sc_CatSize(c)) return 1;

        if(pAdmin[playerid] < SC_STAFF_LEVEL) return 1;

        Sc_Park(playerid, Sc_CatModel(c, listitem));

        // Straight back to the same list: a street is filled by picking the
        // same car six times, not by reopening the panel six times.
        Sc_ShowModels(playerid, c);
        return 1;
    }
    return 0;
}

// Pick a category, pick a car. A name typed straight in still works.
CMD:carmodels(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new what[16];

    if(sscanf(params, "s[16]", what)) return Sc_ShowCats(playerid);

    new c = Sc_CatFromName(what);

    if(c == -1) return Usage(playerid, "/carmodels <Sport/Bikes/Sedans/Industrial/Trucks/Off-Road/Helicopter>  -  or /carmodels on its own");

    return Sc_ShowModels(playerid, c);
}


// Hands a city's worth of cars to Cops and Robbers. Everything standing in
// freeroam inside that city's edges goes; nothing outside them is touched, so
// four cities are laid out one at a time without ever naming a car.
CMD:carstocnr(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    if(sscanf(params, "s[8]", city))
        return Usage(playerid, "/carstocnr <ls/sf/lv/desert>  -  every freeroam car inside that city joins the round");

    new c = PD_CityFromName(city);

    if(c == -1) return Usage(playerid, "/carstocnr <ls/sf/lv/desert>");

    new took = 0;

    for(new i = 0; i < gScN; i++)
    {
        if(gScCity[i] >= 0) continue;               // already somebody's
        if(gScWorld[i] != 0) continue;              // not standing in freeroam

        if(gScAt[i][0] < gCnrBounds[c][1] || gScAt[i][0] > gCnrBounds[c][0]) continue;
        if(gScAt[i][1] < gCnrBounds[c][3] || gScAt[i][1] > gCnrBounds[c][2]) continue;

        gScCity[i] = c;
        took++;
    }

    if(!took) return Error(playerid, "No freeroam cars are standing inside that city.");

    Sc_Save();
    Sc_ApplyWorlds();

    new t[210];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"cars now belong to "YELLOW_E"%s "WHITE_E"in Cops and Robbers. "GREY_E"They are in the world only while the round is there.",
        took, gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// And back out again, for when a city was handed over too early.
CMD:carstofr(playerid, params[])
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new city[8];

    if(sscanf(params, "s[8]", city))
        return Usage(playerid, "/carstofr <ls/sf/lv/desert>  -  gives that city's cars back to freeroam");

    new c = PD_CityFromName(city);

    if(c == -1) return Usage(playerid, "/carstofr <ls/sf/lv/desert>");

    new gave = 0;

    for(new i = 0; i < gScN; i++)
    {
        if(gScCity[i] != c) continue;

        gScCity[i] = -1;
        gScWorld[i] = 0;
        gave++;
    }

    if(!gave) return Error(playerid, "That city has no cars of its own.");

    Sc_Save();

    for(new i = 0; i < gScN; i++)
        if(VehOk(gScCar[i])) SetVehicleVirtualWorld(gScCar[i], Sc_WorldFor(i));

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"cars back in freeroam.", gave);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// What each city has, and what is still waiting to be given to one.
CMD:carcities(playerid)
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new s[900], row[150], loose = 0, per[CNR_CITIES];

    for(new i = 0; i < gScN; i++)
    {
        if(gScCity[i] < 0) loose++;
        else per[gScCity[i]]++;
    }

    strcat(s, ""GREY_E"Where\tCars\tIn the world now\n");

    for(new c = 0; c < CNR_CITIES; c++)
    {
        format(row, sizeof(row), ""WHITE_E"%s\t"YELLOW_E"%d\t%s\n",
            gPdCityName[c], per[c],
            (c == gCnrCity) ? ("yes, the round is here") : ("waiting"));

        strcat(s, row);
    }

    format(row, sizeof(row), ""WHITE_E"Freeroam\t"YELLOW_E"%d\t"GREY_E"not in the round\n", loose);
    strcat(s, row);

    strcat(s, ""GREY_E"\t\t\n");
    strcat(s, ""WHITE_E"/carstocnr <city>\t"GREY_E"hands that city its cars\n");
    strcat(s, ""WHITE_E"/carstofr <city>\t"GREY_E"takes them back\n");

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Street cars", s, "Close", "");
}

// Puts the whole fleet back where it belongs, for when something has been
// driven into the sea and left there.
CMD:streetcarsreset(playerid)
{
    if(pAdmin[playerid] < SC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n = Sc_Build(), t[120];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"street cars parked again.", n);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
