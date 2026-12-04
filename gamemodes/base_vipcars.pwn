// =============================================================================
//                       Cars parked in a VIP zone
// =============================================================================
// A claimed zone is somewhere a man builds. Until now he could put down walls
// and furniture and nothing to drive, so every zone was a museum. These are
// cars that belong to the ground rather than to whoever spawned them: they sit
// where they were left, they come back after a restart, and they respawn where
// they were put rather than wherever somebody abandoned them.
//
// Five each. Not five per zone -- five per man, so a zone owner who trusts
// four builders ends up with a car park rather than an argument about whose
// turn it is. Whoever put a car down is the only one who can take it away,
// except the owner of the zone, who can clear anything standing on his ground.

#define VVC_MAX             600     // across the whole server
#define VVC_PER_PLAYER      5       // and per man, per zone
#define VVC_AHEAD           4.0     // metres in front, so it never lands on you
#define VVC_RESPAWN         180     // seconds before an abandoned one goes home

#define VVC_DIALOG          4760

new gVvcVeh[VVC_MAX];               // the vehicle in the world
new gVvcRow[VVC_MAX];               // the row it came from
new gVvcOwner[VVC_MAX];             // reg_id of whoever put it there
new gVvcZone[VVC_MAX];
new gVvcSlot[VVC_MAX];
new gVvcN;

// What /vv is looking at, so a click removes the row that was clicked.
new gVvcList[MAX_PLAYERS][VVC_PER_PLAYER * 8];
new gVvcListN[MAX_PLAYERS];

// Which of the two lists he is looking at, so Remove puts the same one back up.
new gVvcFromZone[MAX_PLAYERS];

// Error() is a macro that pastes its argument into a string literal, so it
// only ever works with a literal. Anything with a number in it needs this.
stock VvcErr(playerid, const message[])
{
    new e[200];

    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

stock Vvc_Columns()
{
    mysql_query(g_SQL_handle,
        "CREATE TABLE IF NOT EXISTS vip_zone_cars ( \
        car_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, \
        zone_id INT NOT NULL, \
        reg_id INT NOT NULL, \
        slot INT NOT NULL, \
        model INT NOT NULL, \
        x FLOAT NOT NULL, y FLOAT NOT NULL, z FLOAT NOT NULL, a FLOAT NOT NULL, \
        made_at INT NOT NULL, \
        UNIQUE KEY one_slot (zone_id, reg_id, slot) )", false);

    return 1;
}

// -----------------------------------------------------------------------------

stock Vvc_Put(row, zone, regid, slot, model, Float:x, Float:y, Float:z, Float:a)
{
    if(gVvcN >= VVC_MAX) return 0;

    new i = gVvcN;

    gVvcRow[i] = row;
    gVvcZone[i] = zone;
    gVvcOwner[i] = regid;
    gVvcSlot[i] = slot;

    gVvcVeh[i] = CreateVehicle(model, x, y, z, a, -1, -1, VVC_RESPAWN);

    gVvcN++;
    return 1;
}

stock Vvc_IndexOfRow(row)
{
    for(new i = 0; i < gVvcN; i++) if(gVvcRow[i] == row) return i;

    return -1;
}

stock Vvc_Forget(i)
{
    if(i < 0 || i >= gVvcN) return 0;

    if(gVvcVeh[i]) DestroyVehicle(gVvcVeh[i]);

    // The last one moves into the hole, which is cheaper than shuffling and
    // nothing here depends on the order.
    gVvcN--;

    gVvcVeh[i] = gVvcVeh[gVvcN];
    gVvcRow[i] = gVvcRow[gVvcN];
    gVvcOwner[i] = gVvcOwner[gVvcN];
    gVvcZone[i] = gVvcZone[gVvcN];
    gVvcSlot[i] = gVvcSlot[gVvcN];

    return 1;
}

// How many this man already has standing on this ground.
stock Vvc_CountFor(zone, regid)
{
    new n = 0;

    for(new i = 0; i < gVvcN; i++)
        if(gVvcZone[i] == zone && gVvcOwner[i] == regid) n++;

    return n;
}

stock Vvc_FindSlot(zone, regid, slot)
{
    for(new i = 0; i < gVvcN; i++)
        if(gVvcZone[i] == zone && gVvcOwner[i] == regid && gVvcSlot[i] == slot) return i;

    return -1;
}

// -----------------------------------------------------------------------------
//                             back after a restart
// -----------------------------------------------------------------------------

forward Vvc_OnLoaded();
public Vvc_OnLoaded()
{
    new rows = cache_num_rows();

    for(new i = 0; i < rows && gVvcN < VVC_MAX; i++)
    {
        Vvc_Put(cache_get_field_content_int(i, "car_id"),
            cache_get_field_content_int(i, "zone_id"),
            cache_get_field_content_int(i, "reg_id"),
            cache_get_field_content_int(i, "slot"),
            cache_get_field_content_int(i, "model"),
            cache_get_field_content_float(i, "x"),
            cache_get_field_content_float(i, "y"),
            cache_get_field_content_float(i, "z"),
            cache_get_field_content_float(i, "a"));
    }

    printf("[VIPCARS] %d cars standing in claimed zones.", gVvcN);
    return 1;
}

stock Vvc_Load()
{
    Vvc_Columns();

    mysql_tquery(g_SQL_handle,
        "SELECT car_id, zone_id, reg_id, slot, model, x, y, z, a FROM vip_zone_cars ORDER BY car_id",
        "Vvc_OnLoaded");

    return 1;
}

// -----------------------------------------------------------------------------
//                                   /cvv
// -----------------------------------------------------------------------------

// The model whose name matches, or -1. Case does not matter and a prefix is
// enough, which is how anybody types a car name.
stock Vvc_ModelFromName(const what[])
{
    new n = strlen(what);

    if(n < 2) return -1;

    // Exact, so a name that is also the start of a longer one wins.
    for(new m = 400; m <= 611; m++)
        if(!strcmp(vehName[m - 400], what, true)) return m;

    new found = -1;

    for(new m = 400; m <= 611; m++)
    {
        if(strcmp(vehName[m - 400], what, true, n)) continue;

        // Two different cars start with it: ask for more letters rather than
        // guessing which one was meant.
        if(found != -1) return -2;

        found = m;
    }
    return found;
}

CMD:cvv(playerid, params[])
{
    // This one has no shared gate of its own, so the round is asked about
    // here rather than in VipCreationCheck with the other three.
    if(!VipNotInRound(playerid)) return 1;

    new slot, what[32];

    if(sscanf(params, "ds[32]", slot, what))
        return Usage(playerid, "/cvv <1-5> <car>  -  e.g. /cvv 1 Sultan or /cvv 1 560. /vv lists yours");

    if(pRegID[playerid] < 1) return Error(playerid, "You must be logged in to park a car.");

    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    new zone = GZoneAt(x, y);

    if(zone < 1) return Error(playerid, "You are not standing in a zone.");

    // The same right that lets a man build here lets him park here: the owner,
    // anybody he has added with /addbuilder, and staff.
    if(!VZoneCanBuild(playerid, zone))
        return Error(playerid, "You cannot build in this zone, so you cannot park in it either.");

    if(slot < 1 || slot > VVC_PER_PLAYER)
    {
        new e[110];

        format(e, sizeof(e), "Slots run from 1 to %d.", VVC_PER_PLAYER);
        return VvcErr(playerid, e);
    }

    new model;

    if(!IsNumeric(what)) model = Vvc_ModelFromName(what);
    else model = strval(what);

    if(model == -2) return Error(playerid, "More than one vehicle starts with that. Type a few more letters.");
    if(model < 400 || model > 611) return Error(playerid, "That is not a vehicle name or model. Try /carmodels.");

    if(gVvcN >= VVC_MAX) return Error(playerid, "There is no room for another parked car on the server.");

    new old = Vvc_FindSlot(zone, pRegID[playerid], slot);

    // A slot already used is replaced rather than refused -- that is what a
    // slot is for, and it saves a delete before every change.
    if(old != -1)
    {
        new dq[110];

        // Blocking: the slot is unique in the table, so this row has to be
        // gone before the replacement is written or the insert is refused.
        format(dq, sizeof(dq), "DELETE FROM vip_zone_cars WHERE car_id=%d", gVvcRow[old]);
        mysql_query(g_SQL_handle, dq, false);

        Vvc_Forget(old);
    }
    else if(Vvc_CountFor(zone, pRegID[playerid]) >= VVC_PER_PLAYER)
    {
        new e[150];

        format(e, sizeof(e), "You already have %d cars in this zone. Replace one with its own slot number, or clear it in /vv.", VVC_PER_PLAYER);
        return VvcErr(playerid, e);
    }

    // In front of him, facing the way he faces, so it is parked rather than
    // dropped on his head.
    new Float:cx = x + (VVC_AHEAD * floatsin(-a, degrees));
    new Float:cy = y + (VVC_AHEAD * floatcos(-a, degrees));

    new q[260];

    format(q, sizeof(q),
        "INSERT INTO vip_zone_cars (zone_id,reg_id,slot,model,x,y,z,a,made_at) VALUES (%d,%d,%d,%d,%f,%f,%f,%f,%d)",
        zone, pRegID[playerid], slot, model, cx, cy, z, a, gettime());

    // Blocking, with a cache. cache_insert_id only has an answer when the
    // INSERT it belongs to has actually run, and a threaded query has not run
    // yet by the time the next line does.
    mysql_query(g_SQL_handle, q, true);

    new row = cache_insert_id();

    Vvc_Put(row, zone, pRegID[playerid], slot, model, cx, cy, z, a);

    new t[190];

    format(t, sizeof(t), ""SERVER_INITIALS" "LB_E"Slot "WHITE_E"%d"LB_E": a "WHITE_E"%s "LB_E"is parked in "WHITE_E"ZONE #%d"LB_E". "GREY_E"(%d of %d)",
        slot, vehName[model - 400], zone, Vvc_CountFor(zone, pRegID[playerid]), VVC_PER_PLAYER);

    SendClientMessage(playerid, -1, t);

    GameTextForPlayer(playerid, "~g~CAR PARKED", 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                                    /vv
// -----------------------------------------------------------------------------
// Everything standing on this ground, whoever put it there. Only the rows a
// man may actually take away are clickable, which is his own cars, and all of
// them if the zone is his.

// Server Manager and above, the same rank that places the zones themselves.
#define VVC_STAFF_LEVEL     8

// Which of the parked cars is locked. Not saved: a lock is for the evening,
// and a car nobody can get into after a restart is a car nobody can move.
new bool:gVvcLock[VVC_MAX];

CMD:lvv(playerid, params[])
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    new zone = GZoneAt(x, y);

    if(zone < 1) return Error(playerid, "You are not standing in a zone.");

    new slot;

    if(sscanf(params, "d", slot))
        return Usage(playerid, "/lvv <slot>  -  locks that car in this zone; see /vv for the numbers");

    new found = -1;

    for(new i = 0; i < gVvcN; i++)
    {
        if(gVvcZone[i] != zone || gVvcSlot[i] != slot) continue;

        found = i;
        break;
    }

    if(found == -1) return Error(playerid, "No car is parked in that slot here.");

    // His own, or staff. The same rule /vv uses for taking one away.
    if(gVvcOwner[found] != pRegID[playerid] && pAdmin[playerid] < VVC_STAFF_LEVEL)
        return Error(playerid, "That one belongs to somebody else.");

    gVvcLock[found] = !gVvcLock[found];

    new v = gVvcVeh[found], t[190];

    if(gVvcLock[found])
    {
        // Everybody but the owner. SA-MP has no "locked to one man" flag, so
        // it is set per player and set again for anybody who arrives later.
        foreach(new i : Player)
            if(pRegID[i] != gVvcOwner[found]) SetVehicleParamsForPlayer(v, i, 0, 1);

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Slot "YELLOW_E"%d "WHITE_E"is locked. "GREY_E"Only you can get in. "WHITE_E"/lvv %d"GREY_E" unlocks it.", slot, slot);
    }
    else
    {
        foreach(new i : Player) SetVehicleParamsForPlayer(v, i, 0, 0);

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Slot "YELLOW_E"%d "WHITE_E"is open again.", slot);
    }

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// A player who connects after a car was locked has to be told about it, or the
// lock quietly stops applying to exactly the people it was meant for.
stock Vvc_OnConnect(playerid)
{
    for(new i = 0; i < gVvcN; i++)
    {
        if(!gVvcLock[i] || gVvcVeh[i] < 1) continue;
        if(pRegID[playerid] == gVvcOwner[i]) continue;

        SetVehicleParamsForPlayer(gVvcVeh[i], playerid, 0, 1);
    }
    return 1;
}

CMD:vv(playerid, params[])
{
    #pragma unused params

    if(pRegID[playerid] < 1) return Error(playerid, "You have to be logged in.");

    new s[1400], row[190], n = 0;

    strcat(s, ""GREY_E"Slot\tVehicle\tZone\n");

    for(new i = 0; i < gVvcN && n < VVC_PER_PLAYER * 8; i++)
    {
        if(gVvcOwner[i] != pRegID[playerid]) continue;

        new model = GetVehicleModel(gVvcVeh[i]);

        format(row, sizeof(row), ""WHITE_E"%d\t%s\t"GREY_E"ZONE #%d\n",
            gVvcSlot[i],
            (model >= 400 && model <= 611) ? (vehName[model - 400]) : ("?"),
            gVvcZone[i]);

        strcat(s, row);

        // The index, plus one, so nothing in the list is ever zero.
        gVvcList[playerid][n] = i + 1;
        n++;
    }

    gVvcListN[playerid] = n;
    gVvcFromZone[playerid] = 0;

    if(n == 0) return VipUsage(playerid, "Vip Cars Empty");

    return ShowPlayerDialog(playerid, VVC_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Your parked cars", s, "Remove", "Close");
}

// Everything standing on the ground he is on, whoever put it there. This is the
// zone owner's broom: staff and the man whose zone it is can clear a car that
// somebody else left behind, which is the one case /vv cannot cover because the
// car is not his.
CMD:vvzone(playerid, params[])
{
    #pragma unused params

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    new zone = GZoneAt(x, y);

    if(zone < 1) return Error(playerid, "You are not standing in a zone.");

    new mine = (VZoneOwnerOf(zone) == pRegID[playerid] && pRegID[playerid] > 0)
        || (pAdmin[playerid] >= VVC_STAFF_LEVEL);

    new s[1400], row[190], n = 0;

    strcat(s, ""GREY_E"Slot\tVehicle\tParked by\n");

    for(new i = 0; i < gVvcN && n < VVC_PER_PLAYER * 8; i++)
    {
        if(gVvcZone[i] != zone) continue;

        new nm[MAX_PLAYER_NAME], model = GetVehicleModel(gVvcVeh[i]);

        BuildRegName(gVvcOwner[i], nm, sizeof(nm));

        // A row he can act on is white; one that is not is grey, so the list
        // still shows him the whole car park without pretending he owns it.
        new bool:his = (gVvcOwner[i] == pRegID[playerid]) || bool:mine;

        format(row, sizeof(row), "%s%d\t%s\t%s\n",
            his ? (""WHITE_E"") : (""GREY_E""), gVvcSlot[i],
            (model >= 400 && model <= 611) ? (vehName[model - 400]) : ("?"), nm);

        strcat(s, row);

        gVvcList[playerid][n] = his ? (i + 1) : (-(i + 1));
        n++;
    }

    gVvcListN[playerid] = n;
    gVvcFromZone[playerid] = 1;

    if(n == 0) return VipUsage(playerid, "No Cars In This Zone");

    new title[90];

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Cars in ZONE #%d", zone);

    return ShowPlayerDialog(playerid, VVC_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Remove", "Close");
}

stock Vvc_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid != VVC_DIALOG) return 0;
    if(!response) return 1;

    if(listitem < 0 || listitem >= gVvcListN[playerid]) return 1;

    new pick = gVvcList[playerid][listitem];

    if(pick < 1)
        return Error(playerid, "That one belongs to somebody else. You can remove your own, and any in your zone.");

    new i = pick - 1;

    if(i >= gVvcN) return Error(playerid, "That car is already gone.");

    // A car whose id was never read back is still removed from the world; only
    // the database row is left, and the next start does not bring it back
    // because the slot is rewritten before it is used again.
    if(gVvcRow[i] > 0)
    {
        new q[110];

        format(q, sizeof(q), "DELETE FROM vip_zone_cars WHERE car_id=%d", gVvcRow[i]);
        MySQL_updateQuery(q);
    }
    else
    {
        new q[160];

        format(q, sizeof(q), "DELETE FROM vip_zone_cars WHERE zone_id=%d AND reg_id=%d AND slot=%d",
            gVvcZone[i], gVvcOwner[i], gVvcSlot[i]);
        MySQL_updateQuery(q);
    }

    Vvc_Forget(i);

    GameTextForPlayer(playerid, "~r~CAR REMOVED", 3000, 3);

    // Straight back into the list he had open, so clearing three of them is
    // three clicks rather than three commands -- but only while there is
    // still something in it. The gametext has already said what happened.
    if(gVvcFromZone[playerid])
    {
        new Float:x, Float:y, Float:z;

        GetPlayerPos(playerid, x, y, z);

        new zone = GZoneAt(x, y), left = 0;

        for(new k = 0; k < gVvcN; k++) if(gVvcZone[k] == zone) left++;

        if(left) return cmd_vvzone(playerid, "");

        return 1;
    }

    new mine = 0;

    for(new k = 0; k < gVvcN; k++) if(gVvcOwner[k] == pRegID[playerid]) mine++;

    if(mine) return cmd_vv(playerid, "");

    return 1;
}
