// =============================================================================
//                      /scar and /lcar  -  saved vehicles
// =============================================================================
// Anything bought at /wang or /ottos lands here on its own. /scar lists them
// and lets each one be named, /lcar spawns one straight under the player.
//
// The old `vehicles` table cannot hold this: its slots are hardcoded columns
// (Model, Model_2, Model_3), so it stops at three. These live in
// player_vehicles, one row each.

#define SCAR_LIST           31000    // the list, opened by /scar
#define SCAR_NAME           31001    // rename one
#define SCAR_REPLACE        31002    // which of yours this one takes the place of
#define LCAR_LIST           31002    // the list, opened by /lcar
#define VSELL_WHERE         31021    // market, or back to the server
#define VSERVER_LIST        31022    // which one the server buys
#define VSERVER_ASK         31023    // for this much?
#define VSELL_LIST          31003    // the list, opened by /vsell
#define VSELL_NAME          31004    // what to call it on the market
#define VSELL_PRICE         31005    // what to ask for it
#define VMARKET_LIST        31006    // everything on sale

#define VMARKET_MAX_PRICE   3000000
#define VMARKET_PER_PAGE    10

new pMarketPage[MAX_PLAYERS];
new pMarketName[MAX_PLAYERS][48];

#define VUNSELL_LIST        31007    // which listing to pull
#define VUNSELL_ASK         31008    // are you sure
#define VASK_WHO            31009    // whose car
#define VASK_PICK           31010    // which of theirs
#define VASK_PRICE          31011    // what you offer
#define VASK_CONFIRM        31012    // send it?
#define VASK_INBOX          31013    // the owner's answer

#define VASK_FREE           3       // asks before the door shuts
#define VASK_WAIT_FIRST     300     // five minutes
#define VASK_WAIT_AGAIN     900     // and fifteen the next time

new pAskCount[MAX_PLAYERS];         // asks sent in this stretch
new pAskUntil[MAX_PLAYERS];         // locked out until this time
new pAskStrikes[MAX_PLAYERS];       // how many stretches they have burned
new pAskTarget[MAX_PLAYERS];        // who is being asked
new pAskPvid[MAX_PLAYERS];          // the car in question
new pAskPrice[MAX_PLAYERS];         // what was offered
new pAskFrom[MAX_PLAYERS];          // who asked the owner
new pAskRows[MAX_PLAYERS];          // listings shown in the pick panel

#define SCAR_MAX            20
#define CAR_GARAGE_MAX      20
#define SCAR_NAME_MAX       40

new pCarId[MAX_PLAYERS][SCAR_MAX];  // pv_id per displayed row
new pCarModel[MAX_PLAYERS][SCAR_MAX];
new pCarRows[MAX_PLAYERS];
new pCarPick[MAX_PLAYERS];          // row being renamed
new pCarVeh[MAX_PLAYERS];           // the one /lcar spawned, so it can be replaced
new pCarLoaded[MAX_PLAYERS];        // its pv_id, so an upgrade knows what to write to
new Text3D:pCarLabel[MAX_PLAYERS];
new pAskRowPv[MAX_PLAYERS][SCAR_MAX];

// Used by the purchase check, which lives in the main script.
stock Car_GarageFull(playerid)
{
    new gq[160], n = 0;

    if(pRegID[playerid] < 1) return 0;

    format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM player_vehicles WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) n = cache_get_field_content_int(0, "n");

    return (n >= CAR_GARAGE_MAX);
}

stock CarErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

stock CarModelName(model, out[], size)
{
    if(model < 400 || model > 611) return format(out, size, "Vehicle");
    return format(out, size, "%s", vehName[model - 400]);
}

// Called the moment a purchase completes, so the list fills itself.
stock Car_Remember(playerid, model, price = 0)
{
    new gq[256], count = 0, vname[32], label[64];

    if(pRegID[playerid] < 1) return 0;

    format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM player_vehicles WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) count = cache_get_field_content_int(0, "n");

    if(count >= SCAR_MAX)
    {
        new t[80];
        format(t, sizeof(t), "~y~YOUR GARAGE IS FULL: %d/%d", count, SCAR_MAX);
        GameTextForPlayer(playerid, t, 4000, 3);
        return 0;
    }

    CarModelName(model, vname, sizeof(vname));
    format(label, sizeof(label), "%s's Vehicle %s", pName[playerid], vname);

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "INSERT INTO player_vehicles (reg_id,model,name,bought_at,price) VALUES (%d,%d,'%e',%d,%d)",
        pRegID[playerid], model, label, gettime(), price);
    MySQL_updateQuery(gq);

    GameTextForPlayer(playerid, "~g~SAVED TO /SCAR", 3000, 3);
    return 1;
}

// Shared by both commands; which dialog it opens is the only difference.
// Which of the player's two private vehicle slots this is, or -1.
stock Car_PVSlotOf(playerid, vehid)
{
    if(vehid == 0) return -1;
    for(new id = 0; id < 2; id++)
    {
        if(PlayerVehicle[playerid][id] == vehid) return id;
    }
    return -1;
}

// Mod1 to Mod17 are consecutive single cell members, so one offset walks them.
stock Car_ModString(playerid, id, out[], size)
{
    new part[10];

    out[0] = EOS;
    for(new k = 0; k < 17; k++)
    {
        format(part, sizeof(part), "%s%d", (k == 0) ? ("") : (","), PlayerInfoVeh[playerid][id][Mod1 + k]);
        strcat(out, part, size);
    }
    return 1;
}

stock Car_UpdateFromPV(playerid, id, pvid)
{
    new gq[400], mods[140];

    if(pvid < 1) return 0;

    Car_ModString(playerid, id, mods, sizeof(mods));

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "UPDATE player_vehicles SET colour1=%d,colour2=%d,paintjob=%d,plate='%e',mods='%e' WHERE pv_id=%d",
        PlayerInfoVeh[playerid][id][Color1], PlayerInfoVeh[playerid][id][Color2],
        PlayerInfoVeh[playerid][id][PaintJob], PlayerInfoVeh[playerid][id][Plate], mods, pvid);
    return MySQL_updateQuery(gq);
}

// The newest saved row for a model, which is the one a purchase just made.
stock Car_RowForModel(playerid, model)
{
    new gq[200], id = 0;

    format(gq, sizeof(gq), "SELECT pv_id FROM player_vehicles WHERE reg_id=%d AND model=%d ORDER BY pv_id DESC LIMIT 1",
        pRegID[playerid], model);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) id = cache_get_field_content_int(0, "pv_id");
    return id;
}

// Called once the colour dialog is done, so the saved copy matches the real one.
stock Car_SyncPV(playerid, id)
{
    new pvid = Car_RowForModel(playerid, PlayerInfoVeh[playerid][id][Model]);
    if(pvid < 1) return 0;
    return Car_UpdateFromPV(playerid, id, pvid);
}

stock Car_ShowList(playerid, dialogid)
{
    new s[2400], row[160], gq[200], name[64], title[80];

    if(pRegID[playerid] < 1) return CarErr(playerid, "You must be logged in!");

    pCarRows[playerid] = 0;

    format(gq, sizeof(gq), "SELECT pv_id,model,name FROM player_vehicles WHERE reg_id=%d ORDER BY pv_id ASC LIMIT %d",
        pRegID[playerid], SCAR_MAX);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows; i++)
    {
        pCarId[playerid][i] = cache_get_field_content_int(i, "pv_id");
        pCarModel[playerid][i] = cache_get_field_content_int(i, "model");
        cache_get_field_content(i, "name", name, g_SQL_handle, sizeof(name));

        ParseColorTags(name, sizeof(name));
        format(row, sizeof(row), ""WHITE_E"%d. %s\n", i + 1, name);
        strcat(s, row);
    }
    pCarRows[playerid] = rows;

    // Empty slots stay on the list so the numbering matches /lcar (number).
    for(new i = rows; i < SCAR_MAX; i++)
    {
        format(row, sizeof(row), ""GREY_E"%d.\n", i + 1);
        if(strlen(s) < 2200) strcat(s, row);
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Saved Vehicles "GREY_E"(%d/%d)", rows, SCAR_MAX);

    if(dialogid == LCAR_LIST) ShowPlayerDialog(playerid, LCAR_LIST, DIALOG_STYLE_LIST, title, s, "Spawn", "Cancel");
    else if(dialogid == SCAR_LIST) ShowPlayerDialog(playerid, SCAR_LIST, DIALOG_STYLE_LIST, title, s, "Rename", "Cancel");
    else if(dialogid == SCAR_REPLACE) ShowPlayerDialog(playerid, SCAR_REPLACE, DIALOG_STYLE_LIST, title, s, "Replace", "Cancel");
    else ShowPlayerDialog(playerid, dialogid, DIALOG_STYLE_LIST, title, s, "Choose", "Cancel");
    return 1;
}

// Rebuilds the whole car: colours, paintjob, plate, every mod, and the label
// over the roof. Spawning only the model is what made a tuned car come back
// plain.
stock Car_SpawnById(playerid, pvid)
{
    new gq[260], mods[140], plate[16], vlabel[100];
    new model, c1, c2, pj;

    if(pvid < 1) return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

    // One car a life in the round. He could spawn one, leave it, and call
    // another -- so a chase became one man with an unlimited garage against
    // men with one each. Freeroam is untouched; having what you like is what
    // freeroam is for.
    if(InDM[playerid] == 13)
    {
        if(GetPVarInt(playerid, "CarUsedThisLife"))
        {
            GameTextForPlayer(playerid, "~g~YOU CAN LOAD YOUR CAR~n~~g~IN NEXT RESPAWN", 4000, 3);

            // 1, not 0. OnPlayerCommandText reads a command that answers 0 as
            // one it has never heard of, so refusing with 0 told the player he
            // had typed something that does not exist.
            return 1;
        }

        SetPVarInt(playerid, "CarUsedThisLife", 1);
    }

    format(gq, sizeof(gq), "SELECT model,colour1,colour2,paintjob,plate,mods,neon FROM player_vehicles WHERE pv_id=%d", pvid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() == 0) return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

    model = cache_get_field_content_int(0, "model");
    c1 = cache_get_field_content_int(0, "colour1");
    c2 = cache_get_field_content_int(0, "colour2");
    pj = cache_get_field_content_int(0, "paintjob");
    cache_get_field_content(0, "plate", plate, g_SQL_handle, sizeof(plate));
    cache_get_field_content(0, "mods", mods, g_SQL_handle, sizeof(mods));

    new neon = cache_get_field_content_int(0, "neon");

    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // Only one loaded car at a time, or the map fills up with copies.
    if(pCarVeh[playerid] != 0)
    {
        // Out of the old one first. Destroying a car from under a driver
        // leaves him falling where it stood.
        if(GetPlayerVehicleID(playerid) == pCarVeh[playerid])
            RemovePlayerFromVehicle(playerid);

        DestroyDynamic3DTextLabel(pCarLabel[playerid]);
        DestroyVehicle(pCarVeh[playerid]);
        pCarVeh[playerid] = 0;
    }

    // Whatever was stuck to the last car comes off before this one exists.
    // The siren and the neons are objects attached to a vehicle id, and SA-MP
    // hands those ids out again -- so a cop who called his own car drove away
    // with the police siren still on it, for good, because nothing had ever
    // taken it off.
    RemoveComponents(playerid, true);

    pCarVeh[playerid] = CreateVehicle(model, x + 2.0, y, z, a, c1, c2, -1);

    // This id may have been somebody else's car a minute ago, and the colour
    // note kept per id was never wiped when that one died. Drop whatever it
    // was carrying, then write down what this car actually is -- otherwise
    // /scar reads the old note back and saves the previous car's colour over
    // this row.
    VehForget(pCarVeh[playerid]);
    VehColourNote(pCarVeh[playerid], c1, c2);

    // 65535 comes back when the pool is full, and it is not a vehicle.
    if(!VehOk(pCarVeh[playerid]))
    {
        pCarVeh[playerid] = 0;

        printf("[LCAR] %s(%d) pv_id %d model %d: the vehicle pool refused it.",
            pName[playerid], playerid, pvid, model);

        return GameTextForPlayer(playerid, "~r~NO ROOM FOR ANOTHER CAR~n~~w~tell an admin", 5000, 3);
    }

    if(pj >= 0) VehPaint(pCarVeh[playerid], pj);
    if(!isnull(plate) && strcmp(plate, "*") != 0) SetVehicleNumberPlate(pCarVeh[playerid], plate);

    // The mods are stored in the order Mod1 to Mod17.
    new part[10], pos = 0, k = 0;
    while(mods[pos] != EOS && k < 17)
    {
        new len = 0;
        while(mods[pos] != EOS && mods[pos] != ',' && len < 9) part[len++] = mods[pos++];
        part[len] = EOS;
        if(mods[pos] == ',') pos++;

        new comp = strval(part);
        if(comp >= 1000 && comp <= 1193) AddVehicleComponent(pCarVeh[playerid], comp);
        k++;
    }

    SetVehicleVirtualWorld(pCarVeh[playerid], GetPlayerVirtualWorld(playerid));
    LinkVehicleToInterior(pCarVeh[playerid], GetPlayerInterior(playerid));

    // His own car, in cops and robbers, arrives at whatever his tier is worth
    // -- an Emperor's at 250%. A car taken off the street does not: that one
    // is ordinary until he spends a /vfix on it.
    if(VipInCnR(playerid) && pPremium[playerid] > 0)
        SetVehicleHealth(pCarVeh[playerid], 10.0 * float(VipFixPct(pPremium[playerid])));

    format(vlabel, sizeof(vlabel), "{%06x}%s's\n"WHITE_E"Vehicle", pColor[playerid], pName[playerid]);
    pCarLabel[playerid] = CreateDynamic3DTextLabel(vlabel, -1, 0.0, 0.0, 0.0, 30.0,
        INVALID_PLAYER_ID, pCarVeh[playerid], 0, -1, -1, -1, 45.0);

    PutPlayerInVehicle(playerid, pCarVeh[playerid], 0);

    // Written down when the seat is refused, and nothing said on screen: a man
    // going through his own list does not need to be stopped and told.
    if(GetPlayerVehicleID(playerid) != pCarVeh[playerid])
        printf("[LCAR] %s(%d) pv_id %d: car %d made, but the seat was refused (state %d).",
            pName[playerid], playerid, pvid, pCarVeh[playerid], GetPlayerState(playerid));

    // The tubes are per player and follow whatever they are driving, so they
    // are fitted after the player is actually in the seat.
    pCarLoaded[playerid] = pvid;
    if(neon > 0) NeonApply(playerid, pCarVeh[playerid], neon);

    // Anything hung on this car comes back out with it.
    VA_Load(playerid, pvid);

    GameTextForPlayer(playerid, "~g~VEHICLE LOADED", 3000, 3);
    return 1;
}

stock Car_Spawn(playerid, row)
{
    if(row < 0 || row >= pCarRows[playerid])
        return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

    return Car_SpawnById(playerid, pCarId[playerid][row]);
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------
// Everything fitted since the car was bought, read off the vehicle rather than
// out of a cache: the seventeen component slots as they stand, and whichever
// neon the driver is carrying.
//
// Only ever called for a vehicle the player owns, so nothing done to a street
// car can end up saved -- those go back to the map on the next respawn.
stock Car_SaveLive(playerid, pvid)
{
    new gq[300], mods[140], part[10], vehicleid = GetPlayerVehicleID(playerid);

    if(pvid < 1 || vehicleid < 1) return 0;

    mods[0] = EOS;
    for(new k = 0; k < 17; k++)
    {
        format(part, sizeof(part), "%s%d", (k == 0) ? ("") : (","), GetVehicleComponentInSlot(vehicleid, k));
        strcat(mods, part, sizeof(mods));
    }

    new c1 = VehColour1(vehicleid), c2 = VehColour2(vehicleid);

    // Never resprayed since it came out, so what is on the row already is
    // still what the car is wearing.
    if(c1 == -1)
    {
        mysql_format(g_SQL_handle, gq, sizeof(gq),
            "UPDATE player_vehicles SET mods='%e',neon=%d WHERE pv_id=%d",
            mods, GetPVarInt(playerid, "Neon"), pvid);
        return MySQL_updateQuery(gq);
    }

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "UPDATE player_vehicles SET mods='%e',neon=%d,colour1=%d,colour2=%d,paintjob=%d WHERE pv_id=%d",
        mods, GetPVarInt(playerid, "Neon"), c1, c2, VehPaintOf(vehicleid), pvid);
    return MySQL_updateQuery(gq);
}

// The car /lcar brought out, put away. Called from anywhere that a man stops
// being in freeroam -- a minigame is not the place for a private vehicle.
forward Car_DespawnOwn(playerid);
public Car_DespawnOwn(playerid)
{
    if(pCarVeh[playerid] == 0) return 0;

    DestroyVehicle(pCarVeh[playerid]);

    pCarVeh[playerid] = 0;
    pCarLoaded[playerid] = 0;

    return 1;
}

CMD:scar(playerid)
{
    if(pLogged[playerid] == false) return CarErr(playerid, "You must be logged in to use this!");

    new vehicleid = GetPlayerVehicleID(playerid);

    // Sitting in the car /lcar brought out? That one knows its own row, so
    // write straight to it and take the mods as the garage left them.
    if(vehicleid != 0 && vehicleid == pCarVeh[playerid] && pCarLoaded[playerid] > 0)
    {
        Car_SaveLive(playerid, pCarLoaded[playerid]);
        GameTextForPlayer(playerid, "~g~VEHICLE SAVED", 3000, 3);
        return Car_ShowList(playerid, SCAR_LIST);
    }

    // Sitting in one of your own cars? Take a fresh copy of how it looks now.
    new id = Car_PVSlotOf(playerid, vehicleid);

    // In a car that is not one of yours. Rather than a refusal, offer it in
    // place of one you already have -- that is what somebody sitting in a
    // better car and saying /scar is asking for.
    if(id == -1 && vehicleid != 0) return Car_ShowList(playerid, SCAR_REPLACE);

    if(id != -1)
    {
        new pvid = Car_RowForModel(playerid, PlayerInfoVeh[playerid][id][Model]);
        if(pvid > 0)
        {
            Car_UpdateFromPV(playerid, id, pvid);
            Car_SaveLive(playerid, pvid);
            GameTextForPlayer(playerid, "~g~VEHICLE SAVED", 3000, 3);
        }
    }

    return Car_ShowList(playerid, SCAR_LIST);
}

CMD:lcar(playerid, params[])
{
    if(pLogged[playerid] == false) return CarErr(playerid, "You must be logged in to use this!");

    new slot;

    // /lcar 5 goes straight to the fifth one without opening anything.
    if(!sscanf(params, "d", slot))
    {
        if(slot < 1 || slot > SCAR_MAX) return CarErr(playerid, "Use /lcar (1-20) or /lcar on its own!");

        new gq[200];
        format(gq, sizeof(gq), "SELECT pv_id FROM player_vehicles WHERE reg_id=%d ORDER BY pv_id ASC LIMIT 1 OFFSET %d",
            pRegID[playerid], slot - 1);
        mysql_query(g_SQL_handle, gq, true);

        if(cache_num_rows() == 0)
            return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

        return Car_SpawnById(playerid, cache_get_field_content_int(0, "pv_id"));
    }

    return Car_ShowList(playerid, LCAR_LIST);
}

// -----------------------------------------------------------------------------
//                              dialog plumbing
// -----------------------------------------------------------------------------
stock Car_ClearMarket(playerid)
{
    new gq[120];

    if(pRegID[playerid] < 1) return 0;

    format(gq, sizeof(gq), "DELETE FROM vehicle_market WHERE reg_id=%d", pRegID[playerid]);
    return MySQL_updateQuery(gq);
}

stock Car_OnConnect(playerid)
{
    pCarLoaded[playerid] = 0;
    pCarVeh[playerid] = 0;
    pCarRows[playerid] = 0;
    return 1;
}

// Taken away with the man who loaded it. Without this the car stands there for
// ever and its name goes to whoever is given that vehicle id next.
stock Car_OnDisconnect(playerid)
{
    if(pCarVeh[playerid] != 0)
    {
        DestroyDynamic3DTextLabel(pCarLabel[playerid]);
        DestroyVehicle(pCarVeh[playerid]);

        pCarVeh[playerid] = 0;
    }

    pCarLabel[playerid] = Text3D:-1;
    pCarLoaded[playerid] = 0;
    return 1;
}

// Half of what was paid. A car that came in before prices were recorded is
// worth nothing back, and the panel says so rather than quietly paying zero.
#define VSERVER_RATE        65      // percent of what was paid

stock Car_SellValue(pvid)
{
    new gq[160], price = 0;

    format(gq, sizeof(gq), "SELECT price FROM player_vehicles WHERE pv_id=%d", pvid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) price = cache_get_field_content_int(0, "price");

    return (price * VSERVER_RATE) / 100;
}

CMD:vsell(playerid)
{
    return ShowPlayerDialog(playerid, VSELL_WHERE, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"Sell Vehicle",
        ""WHITE_E"Sell in market\n"WHITE_E"Sell to the server", "Select", "Cancel");
}

CMD:vmarket(playerid) return Market_Show(playerid, 0);

CMD:vunsell(playerid)
{
    if(pRegID[playerid] < 1) return CarErr(playerid, "You must be logged in to use this!");

    new gq[160], n = 0;

    format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM vehicle_market WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) n = cache_get_field_content_int(0, "n");

    if(n < 1) return GameTextForPlayer(playerid, "~y~YOU HAVE NOTHING ON THE MARKET", 4000, 3);

    return ShowPlayerDialog(playerid, VUNSELL_ASK, DIALOG_STYLE_MSGBOX,
        ""ORANGE_E"server: "WHITE_E"Unsell Vehicle",
        ""WHITE_E"Are you sure you want to remove your car from market?", "Yes", "No");
}

#define VGIVE_LIST          31014    // which of yours to hand over
#define VGIVE_WHO           31015    // to whom
#define VGIVE_ASK           31016    // are you sure
#define VGIVE_INBOX         31017    // the receiver's answer

new pGiveFrom[MAX_PLAYERS];         // who is offering it
new pGivePvid[MAX_PLAYERS];         // and which car

CMD:vgive(playerid) return Car_ShowList(playerid, VGIVE_LIST);

// Freeroam is where a car can actually change hands: out of a minigame, out of
// a race, in the main world.
stock Car_InFreeroam(playerid)
{
    if(InDM[playerid] != 0) return 0;
    if(doingStunt[playerid] != 0) return 0;
    if(RaceParticipant[playerid] != 0) return 0;
    if(GetPlayerVirtualWorld(playerid) != 0) return 0;
    return 1;
}

CMD:vask(playerid, params[])
{
    if(pRegID[playerid] < 1) return CarErr(playerid, "You must be logged in to use this!");

    if(pAskUntil[playerid] > gettime())
    {
        new t[80], mins = ((pAskUntil[playerid] - gettime()) / 60) + 1;
        format(t, sizeof(t), "~y~YOU CAN ASK AGAIN IN %d MINUTES", mins);
        return GameTextForPlayer(playerid, t, 4000, 3);
    }

    new s[300];
    strcat(s, ""WHITE_E"Whose car do you want to buy?\n\n");
    strcat(s, ""GREY_E"Type their name or their id. They have to be\n");
    strcat(s, ""GREY_E"in freeroam and have a car on the market.");

    ShowPlayerDialog(playerid, VASK_WHO, DIALOG_STYLE_INPUT,
        ""ORANGE_E"server: "WHITE_E"Ask to Buy", s, "Next", "Close");
    return 1;
}

// Hands a row from one account to another: the row itself, its name, whatever
// is standing on the ground, and the label over it.
stock Car_Transfer(pvid, fromreg, toreg, toplayer)
{
    new gq[300], vname[32], label[64], model = 0;

    format(gq, sizeof(gq), "SELECT model FROM player_vehicles WHERE pv_id=%d AND reg_id=%d", pvid, fromreg);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() == 0) return 0;
    model = cache_get_field_content_int(0, "model");

    CarModelName(model, vname, sizeof(vname));
    format(label, sizeof(label), "%s's Vehicle %s", pName[toplayer], vname);

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "UPDATE player_vehicles SET reg_id=%d, name='%e' WHERE pv_id=%d", toreg, label, pvid);
    MySQL_updateQuery(gq);

    format(gq, sizeof(gq), "DELETE FROM vehicle_market WHERE pv_id=%d", pvid);
    MySQL_updateQuery(gq);

    // Whatever the seller stuck on it goes with the sale, not with the car.
    format(gq, sizeof(gq), "DELETE FROM vehicle_attach WHERE pv_id=%d", pvid);
    MySQL_updateQuery(gq);

    // If the old owner has it out, it goes with the ownership.
    foreach(new ii : Player)
    {
        if(pRegID[ii] != fromreg) continue;
        if(pCarLoaded[ii] != pvid) continue;

        DestroyDynamic3DTextLabel(pCarLabel[ii]);
        if(pCarVeh[ii] != 0) DestroyVehicle(pCarVeh[ii]);
        pCarVeh[ii] = 0;
        pCarLoaded[ii] = 0;
        break;
    }
    return 1;
}
CMD:vlivemarket(playerid) return Market_Show(playerid, 0);

// One page of what is for sale. The seller in their own colour, their id in
// white, the price in lime -- so the eye finds the number without reading the
// whole line.
stock Market_Show(playerid, page)
{
    new s[1800], row[220], gq[400], sname[MAX_PLAYER_NAME], mname[48];
    new title[80], scol, sid, shown = 0;

    if(page < 0) page = 0;

    format(gq, sizeof(gq),
        "SELECT m.market_name, m.price, m.reg_id, p.name AS seller FROM vehicle_market m LEFT JOIN players p ON p.reg_id = m.reg_id ORDER BY m.listed_at DESC LIMIT %d OFFSET %d",
        VMARKET_PER_PAGE, page * VMARKET_PER_PAGE);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    if(rows == 0 && page > 0) return Market_Show(playerid, page - 1);

    if(rows == 0)
    {
        pMarketPage[playerid] = 0;
        return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Vehicle Market",
            ""GREY_E"Nothing is for sale right now.", "Close", "");
    }

    for(new i = 0; i < rows; i++)
    {
        cache_get_field_content(i, "seller", sname, g_SQL_handle, sizeof(sname));
        cache_get_field_content(i, "market_name", mname, g_SQL_handle, sizeof(mname));

        new sreg = cache_get_field_content_int(i, "reg_id");

        // Their nick colour and player id if they are on, plain white if not.
        scol = 0xFFFFFF;
        sid = -1;
        foreach(new ii : Player)
        {
            if(pRegID[ii] != sreg) continue;
            scol = pColor[ii];
            sid = ii;
            break;
        }

        format(row, sizeof(row), "{%06x}%s"WHITE_E"(%d)  |  {32CD32}$%s  "WHITE_E"|  %s\n",
            scol, sname, sid, ToCurrency(cache_get_field_content_int(i, "price")), mname);

        if(strlen(s) + strlen(row) < sizeof(s) - 4)
        {
            strcat(s, row);
            shown++;
        }
    }

    pMarketPage[playerid] = page;

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Vehicle Market "GREY_E"(page %d)", page + 1);

    // A short page is the last one, so there is nothing to go forward to.
    if(shown < VMARKET_PER_PAGE)
        return ShowPlayerDialog(playerid, VMARKET_LIST, DIALOG_STYLE_MSGBOX, title, s, "Back", "");

    return ShowPlayerDialog(playerid, VMARKET_LIST, DIALOG_STYLE_MSGBOX, title, s, "Back", ">>");
}

stock Car_OnDialog(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == VGIVE_LIST)
    {
        if(!response) return 1;
        if(listitem >= pCarRows[playerid])
            return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

        pCarPick[playerid] = listitem;

        new s[260];
        strcat(s, ""WHITE_E"Who do you want to give it to?\n\n");
        strcat(s, ""GREY_E"Type their name or their id. They have to be\n");
        strcat(s, ""GREY_E"in freeroam.");

        ShowPlayerDialog(playerid, VGIVE_WHO, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Give Vehicle", s, "Next", "Close");
        return 1;
    }

    if(dialogid == VGIVE_WHO)
    {
        if(!response) return 1;

        new target = INVALID_PLAYER_ID;

        if(IsNumeric(inputtext)) target = strval(inputtext);
        else foreach(new ii : Player) if(strfind(pName[ii], inputtext, true) != -1) { target = ii; break; }

        if(target == playerid)
            return GameTextForPlayer(playerid, "~y~YOU CANT GIVE IT TO YOURSELF", 4000, 3);

        if(target == INVALID_PLAYER_ID || !IsPlayerConnected(target))
            return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);

        if(!Car_InFreeroam(target))
            return GameTextForPlayer(playerid, "~y~PLAYER NOT IN FREEROAM", 4000, 3);

        pAskTarget[playerid] = target;

        new s[260], vname[32];
        CarModelName(pCarModel[playerid][pCarPick[playerid]], vname, sizeof(vname));
        format(s, sizeof(s), ""WHITE_E"Give your %s to {%06x}%s"WHITE_E"?\n\n"GREY_E"You get nothing back for it.",
            vname, pColor[target], pName[target]);

        ShowPlayerDialog(playerid, VGIVE_ASK, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Give Vehicle", s, "Yes", "No");
        return 1;
    }

    if(dialogid == VGIVE_ASK)
    {
        if(!response) return 1;

        new target = pAskTarget[playerid];

        if(!IsPlayerConnected(target)) return GameTextForPlayer(playerid, "~y~THAT PLAYER LEFT", 4000, 3);

        pGiveFrom[target] = playerid;
        pGivePvid[target] = pCarId[playerid][pCarPick[playerid]];

        new s[300], vname[32];
        CarModelName(pCarModel[playerid][pCarPick[playerid]], vname, sizeof(vname));

        format(s, sizeof(s), "{%06x}%s "WHITE_E"wants to give you their %s.\n\n"GREY_E"It costs you nothing.",
            pColor[playerid], pName[playerid], vname);

        ShowPlayerDialog(target, VGIVE_INBOX, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Vehicle Offer", s, "Accept", "Refuse");

        GameTextForPlayer(playerid, "~g~OFFER SENT", 3000, 3);
        return 1;
    }

    if(dialogid == VGIVE_INBOX)
    {
        new giver = pGiveFrom[playerid];

        if(!response)
        {
            if(IsPlayerConnected(giver)) GameTextForPlayer(giver, "~r~OFFER REFUSED", 4000, 3);
            return 1;
        }

        if(!IsPlayerConnected(giver)) return GameTextForPlayer(playerid, "~y~THAT PLAYER LEFT", 4000, 3);

        // Twenty is the garage, and a gift does not get to go over it.
        new gq[160], count = 0;
        format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM player_vehicles WHERE reg_id=%d", pRegID[playerid]);
        mysql_query(g_SQL_handle, gq, true);
        if(cache_num_rows() > 0) count = cache_get_field_content_int(0, "n");

        if(count >= SCAR_MAX)
        {
            GameTextForPlayer(playerid, "~y~YOUR GARAGE IS FULL", 4000, 3);
            GameTextForPlayer(giver, "~y~THEIR GARAGE IS FULL", 4000, 3);
            return 1;
        }

        if(!Car_Transfer(pGivePvid[playerid], pRegID[giver], pRegID[playerid], playerid))
            return GameTextForPlayer(playerid, "~y~THAT CAR IS GONE", 4000, 3);

        GameTextForPlayer(giver, "~g~VEHICLE GIVEN", 4000, 3);
        GameTextForPlayer(playerid, "~g~VEHICLE RECEIVED~n~~w~see /lcar", 4000, 3);
        return 1;
    }

    if(dialogid == VUNSELL_ASK)
    {
        if(!response) return 1;

        Car_ClearMarket(playerid);
        GameTextForPlayer(playerid, "~g~VEHICLE REMOVED FROM MARKET", 4000, 3);
        return 1;
    }

    if(dialogid == VASK_WHO)
    {
        if(!response) return 1;

        new target = INVALID_PLAYER_ID;

        if(IsNumeric(inputtext)) target = strval(inputtext);
        else foreach(new ii : Player) if(strfind(pName[ii], inputtext, true) != -1) { target = ii; break; }

        if(target == playerid)
            return GameTextForPlayer(playerid, "~y~YOU CANT ASK YOURSELF", 4000, 3);

        if(target == INVALID_PLAYER_ID || !IsPlayerConnected(target))
            return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);

        if(!Car_InFreeroam(target))
            return GameTextForPlayer(playerid, "~y~PLAYER NOT IN FREEROAM", 4000, 3);

        pAskTarget[playerid] = target;

        new gq[300], s[900], row[160], mname[48];
        format(gq, sizeof(gq),
            "SELECT pv_id,market_name,price FROM vehicle_market WHERE reg_id=%d ORDER BY listed_at DESC LIMIT %d",
            pRegID[target], SCAR_MAX);
        mysql_query(g_SQL_handle, gq, true);

        new rows = cache_num_rows();
        if(rows == 0) return GameTextForPlayer(playerid, "~y~THEY HAVE NOTHING ON THE MARKET", 4000, 3);

        for(new i = 0; i < rows; i++)
        {
            pAskRowPv[playerid][i] = cache_get_field_content_int(i, "pv_id");
            cache_get_field_content(i, "market_name", mname, g_SQL_handle, sizeof(mname));
            format(row, sizeof(row), ""WHITE_E"%s  |  {32CD32}$%s\n", mname,
                ToCurrency(cache_get_field_content_int(i, "price")));
            strcat(s, row);
        }
        pAskRows[playerid] = rows;

        ShowPlayerDialog(playerid, VASK_PICK, DIALOG_STYLE_LIST,
            ""ORANGE_E"server: "WHITE_E"Ask to Buy", s, "Next", "Close");
        return 1;
    }

    if(dialogid == VASK_PICK)
    {
        if(!response) return 1;
        if(listitem >= pAskRows[playerid]) return 1;

        pAskPvid[playerid] = pAskRowPv[playerid][listitem];

        new s[300];
        format(s, sizeof(s), ""WHITE_E"Offer your amount.\n\n"GREY_E"The most anyone may ask is {32CD32}$%s"GREY_E".",
            ToCurrency(VMARKET_MAX_PRICE));

        ShowPlayerDialog(playerid, VASK_PRICE, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Ask to Buy", s, "Next", "Close");
        return 1;
    }

    if(dialogid == VASK_PRICE)
    {
        if(!response) return 1;

        new price = strval(inputtext);
        if(price < 1) return CarErr(playerid, "Write an amount!");
        if(price > VMARKET_MAX_PRICE) return CarErr(playerid, "That is over the maximum!");
        if(pCash[playerid] < price)
            return GameTextForPlayer(playerid, "~y~YOU DONT HAVE ENOUGH MONEY", 4000, 3);

        pAskPrice[playerid] = price;

        new s[260];
        format(s, sizeof(s), ""WHITE_E"Send this offer?\n\n"WHITE_E"To "WHITE_E"%s"WHITE_E" for {32CD32}$%s",
            pName[pAskTarget[playerid]], ToCurrency(price));

        ShowPlayerDialog(playerid, VASK_CONFIRM, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Ask to Buy", s, "Yes", "No");
        return 1;
    }

    if(dialogid == VASK_CONFIRM)
    {
        if(!response) return 1;

        new target = pAskTarget[playerid];

        if(!IsPlayerConnected(target)) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
        if(!Car_InFreeroam(target)) return GameTextForPlayer(playerid, "~y~PLAYER NOT IN FREEROAM", 4000, 3);

        // Three asks are a conversation; the fourth is pestering. The wait
        // doubles down the second time somebody works through it.
        pAskCount[playerid]++;
        if(pAskCount[playerid] >= VASK_FREE)
        {
            pAskStrikes[playerid]++;
            pAskUntil[playerid] = gettime() + ((pAskStrikes[playerid] > 1) ? VASK_WAIT_AGAIN : VASK_WAIT_FIRST);
            pAskCount[playerid] = 0;

            new t[80], mins = ((pAskStrikes[playerid] > 1) ? VASK_WAIT_AGAIN : VASK_WAIT_FIRST) / 60;
            format(t, sizeof(t), "~y~YOU CAN ASK AGAIN IN %d MINUTES", mins);
            GameTextForPlayer(playerid, t, 4000, 3);
        }

        pAskFrom[target] = playerid;
        pAskPvid[target] = pAskPvid[playerid];
        pAskPrice[target] = pAskPrice[playerid];

        new s[300];
        format(s, sizeof(s), "{%06x}%s "WHITE_E"asked you to buy your car for:\n\n{32CD32}%s$",
            pColor[playerid], pName[playerid], ToCurrency(pAskPrice[playerid]));

        ShowPlayerDialog(target, VASK_INBOX, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Offer", s, "Accept", "Refuse");

        GameTextForPlayer(playerid, "~g~OFFER SENT", 3000, 3);
        return 1;
    }

    if(dialogid == VASK_INBOX)
    {
        new buyer = pAskFrom[playerid];

        if(!response)
        {
            if(IsPlayerConnected(buyer)) GameTextForPlayer(buyer, "~r~OFFER REFUSED", 4000, 3);
            return 1;
        }

        if(!IsPlayerConnected(buyer)) return GameTextForPlayer(playerid, "~y~THAT PLAYER LEFT", 4000, 3);
        if(pCash[buyer] < pAskPrice[playerid])
            return GameTextForPlayer(playerid, "~y~THEY CANNOT PAY ANY MORE", 4000, 3);

        new gq2[160], bcount = 0;
        format(gq2, sizeof(gq2), "SELECT COUNT(*) AS n FROM player_vehicles WHERE reg_id=%d", pRegID[buyer]);
        mysql_query(g_SQL_handle, gq2, true);
        if(cache_num_rows() > 0) bcount = cache_get_field_content_int(0, "n");

        if(bcount >= SCAR_MAX)
        {
            GameTextForPlayer(buyer, "~y~YOUR GARAGE IS FULL", 4000, 3);
            return GameTextForPlayer(playerid, "~y~THEIR GARAGE IS FULL", 4000, 3);
        }

        new sold = pAskPvid[playerid];

        if(!Car_Transfer(sold, pRegID[playerid], pRegID[buyer], buyer))
            return GameTextForPlayer(playerid, "~y~THAT CAR IS GONE", 4000, 3);

        GivePlayerCash(buyer, -pAskPrice[playerid]);
        GivePlayerCash(playerid, pAskPrice[playerid]);

        GameTextForPlayer(playerid, "~g~CAR SOLD", 4000, 3);

        // It vanished from under the seller a moment ago. Handing it over means
        // handing it over -- the buyer comes out sitting in it.
        Car_SpawnById(buyer, sold);
        GameTextForPlayer(buyer, "~g~CAR BOUGHT", 4000, 3);
        return 1;
    }

    if(dialogid == VMARKET_LIST)
    {
        // Back shuts the panel; the right-hand button walks forward.
        if(response) return 1;
        return Market_Show(playerid, pMarketPage[playerid] + 1);
    }

    if(dialogid == VSELL_WHERE)
    {
        if(!response) return 1;

        // Nothing below this line touches the market path; it only picks which
        // list to open.
        if(listitem == 0)
        {
            if(pPremium[playerid] < 2)
                return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
                    ""ORANGE_E"server: "WHITE_E"VIP Command",
                    "{FFFFFF}This command is for {3BBD44}Prime VIP {FFFFFF}or above.\n\n"GREY_E"To get VIP check: "LB_E""HOUSE_VIP_URL"",
                    "OK", "");

            return Car_ShowList(playerid, VSELL_LIST);
        }
        if(listitem == 1) return Car_ShowList(playerid, VSERVER_LIST);
        return 1;
    }

    if(dialogid == VSERVER_LIST)
    {
        if(!response) return 1;

        if(listitem >= pCarRows[playerid])
            return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

        new mq[160];
        format(mq, sizeof(mq), "SELECT pv_id FROM vehicle_market WHERE pv_id=%d", pCarId[playerid][listitem]);
        mysql_query(g_SQL_handle, mq, true);

        if(cache_num_rows() > 0)
            return GameTextForPlayer(playerid, "~y~YOUR VEHICLE IS ALREADY ON MARKET", 4000, 3);

        pCarPick[playerid] = listitem;

        new s[340], vname[32], worth = Car_SellValue(pCarId[playerid][listitem]);
        CarModelName(pCarModel[playerid][listitem], vname, sizeof(vname));

        if(worth < 1)
            format(s, sizeof(s), ""WHITE_E"You can sell this %s to the server for:\n\n"WHITE_E"Price: {32CD32}$0\n\n"GREY_E"No purchase price was recorded for this one.", vname);
        else
            format(s, sizeof(s), ""WHITE_E"You can sell this %s to the server for:\n\n"WHITE_E"Price: {32CD32}$%s", vname, ToCurrency(worth));

        ShowPlayerDialog(playerid, VSERVER_ASK, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Sell to the Server", s, "Sell", "Cancel");
        return 1;
    }

    if(dialogid == VSERVER_ASK)
    {
        if(!response) return Car_ShowList(playerid, VSERVER_LIST);

        new pvid = pCarId[playerid][pCarPick[playerid]], gq[200];
        new worth = Car_SellValue(pvid);

        // Somebody else's row is not yours to sell, even from a stale list.
        format(gq, sizeof(gq), "SELECT pv_id FROM player_vehicles WHERE pv_id=%d AND reg_id=%d",
            pvid, pRegID[playerid]);
        mysql_query(g_SQL_handle, gq, true);
        if(cache_num_rows() == 0) return GameTextForPlayer(playerid, "~y~THAT CAR IS GONE", 4000, 3);

        // The one on the ground goes with the row it came from.
        if(pCarLoaded[playerid] == pvid && pCarVeh[playerid] != 0)
        {
            DestroyDynamic3DTextLabel(pCarLabel[playerid]);
            DestroyVehicle(pCarVeh[playerid]);
            pCarVeh[playerid] = 0;
            pCarLoaded[playerid] = 0;
        }

        // Blocking, both of them. MySQL_updateQuery is mysql_tquery -- it
        // queues the delete and returns at once -- while the ownership test
        // above is a blocking read. So a second sale fired before the queue
        // drained still found the row, still passed the test, and still paid.
        // A player sold one car three times that way.
        //
        // The row goes first, and the money after it.
        format(gq, sizeof(gq), "DELETE FROM vehicle_market WHERE pv_id=%d", pvid);
        mysql_query(g_SQL_handle, gq, false);

        format(gq, sizeof(gq), "DELETE FROM player_vehicles WHERE pv_id=%d", pvid);
        mysql_query(g_SQL_handle, gq, false);

        if(worth > 0) GivePlayerCash(playerid, worth);

        // And the list the dialog was built from is thrown away, so a menu
        // still open on his screen cannot aim at the same row again.
        pCarRows[playerid] = 0;

        GameTextForPlayer(playerid, "~g~VEHICLE SOLD", 3000, 3);
        return 1;
    }

    if(dialogid == VSELL_LIST)
    {
        if(!response) return 1;

        if(listitem >= pCarRows[playerid])
            return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

        pCarPick[playerid] = listitem;

        new s[400], vname[32];
        CarModelName(pCarModel[playerid][listitem], vname, sizeof(vname));

        format(s, sizeof(s), ""WHITE_E"Name this vehicle for the market.\n\n"GREY_E"It has to carry its real model name, "WHITE_E"%s"GREY_E".\nYou may put something in front of it:\n\n"WHITE_E"Custom %s"GREY_E",  "WHITE_E"VIP %s"GREY_E",  "WHITE_E"Police %s",
            vname, vname, vname, vname);

        ShowPlayerDialog(playerid, VSELL_NAME, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Sell Vehicle", s, "Next", "Close");
        return 1;
    }

    if(dialogid == VSELL_NAME)
    {
        if(!response) return 1;

        new vname[32];
        CarModelName(pCarModel[playerid][pCarPick[playerid]], vname, sizeof(vname));

        if(strlen(inputtext) < 2 || strlen(inputtext) > 40)
            return CarErr(playerid, "That name is too short or too long!");

        // The model name has to be in there somewhere, so a Cheetah cannot be
        // advertised as anything but a Cheetah.
        if(strfind(inputtext, vname, true) == -1)
        {
            new e[128];
            format(e, sizeof(e), "The name has to contain %s!", vname);
            return CarErr(playerid, e);
        }

        format(pMarketName[playerid], 48, "%s", inputtext);

        new s[300];
        format(s, sizeof(s), ""WHITE_E"What do you want for it?\n\n"GREY_E"The most you may ask is {32CD32}$%s"GREY_E".",
            ToCurrency(VMARKET_MAX_PRICE));

        ShowPlayerDialog(playerid, VSELL_PRICE, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Sell Vehicle", s, "List", "Close");
        return 1;
    }

    if(dialogid == VSELL_PRICE)
    {
        if(!response) return 1;

        new price = strval(inputtext);

        if(price < 1) return CarErr(playerid, "Write a price!");
        if(price > VMARKET_MAX_PRICE) return CarErr(playerid, "That is over the maximum!");

        new gq[300], pvid = pCarId[playerid][pCarPick[playerid]];

        mysql_format(g_SQL_handle, gq, sizeof(gq),
            "REPLACE INTO vehicle_market (pv_id,reg_id,market_name,price,listed_at) SELECT %d,%d,'%e',%d,%d FROM player_vehicles WHERE pv_id=%d AND reg_id=%d",
            pvid, pRegID[playerid], pMarketName[playerid], price, gettime(), pvid, pRegID[playerid]);
        MySQL_updateQuery(gq);

        GameTextForPlayer(playerid, "~g~LISTED ON THE MARKET", 3000, 3);
        return 1;
    }

    // Picking one here writes the car the player is sitting in over that row --
    // or, on an empty line, adds it as a new one.
    if(dialogid == SCAR_REPLACE)
    {
        if(!response) return 1;

        new vehicleid = GetPlayerVehicleID(playerid);

        // An empty line. These are drawn so the numbering matches /lcar 7,
        // and they used to be drawn and then refused -- which left writing
        // over a car you already had as the only way to save anything. A man
        // with one saved car could only ever write over that one, and that is
        // the whole of "it always saves on the first slot".
        if(listitem >= pCarRows[playerid])
        {
            if(pCarRows[playerid] >= SCAR_MAX)
                return GameTextForPlayer(playerid, "~y~YOUR GARAGE IS FULL", 4000, 3);

            if(vehicleid < 1)
                return GameTextForPlayer(playerid, "~y~YOU LEFT THAT CAR~n~~w~get back in and type /scar", 5000, 3);

            new ngq[256], nvname[32], nlabel[64], nmodel = GetVehicleModel(vehicleid);

            CarModelName(nmodel, nvname, sizeof(nvname));
            format(nlabel, sizeof(nlabel), "%s's Vehicle %s", pName[playerid], nvname);

            mysql_format(g_SQL_handle, ngq, sizeof(ngq),
                "INSERT INTO player_vehicles (reg_id,model,name,bought_at,price) VALUES (%d,%d,'%e',%d,0)",
                pRegID[playerid], nmodel, nlabel, gettime());

            // Blocking, and the id read in the same breath. A tquery here
            // leaves the cache empty and cache_insert_id answers 0, which is
            // the trap that has already cost this server four systems.
            mysql_query(g_SQL_handle, ngq, true);

            new newpv = cache_insert_id();

            if(newpv < 1) return CarErr(playerid, "The garage would not take it - try again.");

            Car_ReplaceRow(playerid, newpv);

            GameTextForPlayer(playerid, "~g~VEHICLE SAVED", 3000, 3);
            return Car_ShowList(playerid, SCAR_LIST);
        }


        // Got out while the list was open. Saying which car is the difference
        // between an answer and a riddle.
        if(vehicleid < 1)
            return GameTextForPlayer(playerid, "~y~YOU LEFT THAT CAR~n~~w~get back in and type /scar", 5000, 3);

        Car_ReplaceRow(playerid, pCarId[playerid][listitem]);

        GameTextForPlayer(playerid, "~g~VEHICLE REPLACED", 3000, 3);
        return Car_ShowList(playerid, SCAR_LIST);
    }

    if(dialogid == SCAR_LIST)
    {
        if(!response) return 1;

        if(listitem >= pCarRows[playerid])
            return GameTextForPlayer(playerid, "~y~YOU DONT HAVE A SAVED VEHICLE", 4000, 3);

        pCarPick[playerid] = listitem;

        new s[300];
        strcat(s, ""WHITE_E"Type a name for this vehicle.\n\n");
        strcat(s, ""GREY_E"Colours work here: "WHITE_E"<red>Thunder "GREY_E"or "WHITE_E"<#00FF00>Ghost\n");

        ShowPlayerDialog(playerid, SCAR_NAME, DIALOG_STYLE_INPUT, ""ORANGE_E"server: "WHITE_E"Name Vehicle", s, "Save", "Exit");
        return 1;
    }

    if(dialogid == SCAR_NAME)
    {
        if(!response) return Car_ShowList(playerid, SCAR_LIST);
        if(strlen(inputtext) < 2) return CarErr(playerid, "That name is too short!");
        if(strlen(inputtext) > SCAR_NAME_MAX) return CarErr(playerid, "That name is too long!");

        new gq[256];
        mysql_format(g_SQL_handle, gq, sizeof(gq), "UPDATE player_vehicles SET name='%e' WHERE pv_id=%d AND reg_id=%d",
            inputtext, pCarId[playerid][pCarPick[playerid]], pRegID[playerid]);
        MySQL_updateQuery(gq);

        GameTextForPlayer(playerid, "~g~VEHICLE RENAMED", 3000, 3);
        return Car_ShowList(playerid, SCAR_LIST);
    }

    if(dialogid == LCAR_LIST)
    {
        if(!response) return 1;
        return Car_Spawn(playerid, listitem);
    }

    return 0;
}


// Writes the car the player is sitting in over one of their saved rows. The row
// keeps its name; everything else is taken from the car as it stands.
stock Car_ReplaceRow(playerid, pvid)
{
    new vehicleid = GetPlayerVehicleID(playerid);

    if(pvid < 1 || vehicleid < 1) return 0;

    new gq[300], mods[140], part[10];

    mods[0] = EOS;
    for(new k = 0; k < 17; k++)
    {
        format(part, sizeof(part), "%s%d", (k == 0) ? ("") : (","), GetVehicleComponentInSlot(vehicleid, k));
        strcat(mods, part, sizeof(mods));
    }

    new c1 = VehColour1(vehicleid), c2 = VehColour2(vehicleid);

    // Never resprayed, so it is wearing whatever the model comes in.
    if(c1 == -1) c1 = 0;
    if(c2 == -1) c2 = 0;

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "UPDATE player_vehicles SET model=%d,colour1=%d,colour2=%d,paintjob=%d,mods='%e' WHERE pv_id=%d",
        GetVehicleModel(vehicleid), c1, c2, GetPVarInt(playerid, "Paintjob"), mods, pvid);

    MySQL_updateQuery(gq);
    return 1;
}
