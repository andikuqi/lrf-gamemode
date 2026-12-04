// =============================================================================
//                            /b  -  the build system
// =============================================================================
// Every object the game ships with, pulled out of its own .ide files and sorted
// into categories. Pick one from a preview menu, drop it in front of you, then
// drag it around with the same gizmo the toy system uses.
//
// Objects belong to the player who placed them and come back on every restart.

#define BUILD_CATS          8870    // the category list
#define BUILD_PAGES         8871    // which slice of a big category
#define BUILD_MENU          8872    // extraid for the model preview menu
#define BUILD_MINE          8873    // your own placed objects
#define BUILD_MAIN          8874    // the menu /b opens

#define BUILD_PAGE_SIZE     100     // models shown in one preview menu
#define BUILD_MAX_CATS      45
#define BUILD_MAX_MINE      300     // rows the /brem list can hold
#define BUILD_MINE_PAGE     20      // rows shown on one page of it
#define BUILD_REACH         6.0     // how far in front a new object lands
#define BUILD_REM_RANGE     60.0    // how far the /brem list reaches
#define BUILD_PICK_TIME     30000   // an armed pick gives up after this long
#define BUILD_WIPE_ASK      8875    // are you sure
#define BUILD_BLDLIST       8876    // who may build in my zone

#define BUILD_MAX_BLD       40      // names the builder list can hold

#define BPICK_MOVE          1
#define BPICK_COPY          2
#define BPICK_REM           3

// The account behind each line of the builder list. Names are looked up again
// on the click rather than kept here -- forty names per player is a megabyte of
// nothing, and the name is only needed once.
new pBldMap[MAX_PLAYERS][BUILD_MAX_BLD];
new pBldCount[MAX_PLAYERS];

new pBuildCat[MAX_PLAYERS][BUILD_MAX_CATS][40];
new pBuildCatN[MAX_PLAYERS];
new pBuildPick[MAX_PLAYERS][40];    // category being browsed
new pBuildPage[MAX_PLAYERS];
new pBuildModels[MAX_PLAYERS][BUILD_PAGE_SIZE];
new pBuildEditing[MAX_PLAYERS];     // dynamic object id being dragged, or 0
new pBuildDbId[MAX_PLAYERS];        // its row, so a drag can be saved
new pBuildMine[MAX_PLAYERS][BUILD_MAX_MINE];
new pBuildMineN[MAX_PLAYERS];
new pBuildLastDel[MAX_PLAYERS][8];  // model plus position of the last removal
new pBuildHouse[MAX_PLAYERS];       // house index + 1, so an untouched 0 means outdoors
new pBuildAct[MAX_PLAYERS];         // BPICK_ value while a pick is armed, else 0

// Filled by Build_ScanNear so the dialog and the markers agree on the order.
new Float:gBuildNearDist[BUILD_MAX_MINE];
new pBuildMinePage[MAX_PLAYERS];
new gBuildNearModel[BUILD_MAX_MINE];

// -----------------------------------------------------------------------------
//                              VIP zones
// -----------------------------------------------------------------------------
// A Legendary VIP claims one square of the map grid and may build inside it.
// The grid is the same one the group zone wars use, so a zone is a zone.

#define VZ_MIN_TIER         4       // Legendary and above
#define VZ_STAFF_LEVEL      8       // Server Manager, Director and Founder

// The word Server in the LRF logo's own three colours, so the panel that
// turns somebody away still reads as the server speaking.
#define VZ_SERVER   "{780000}Se{FFFF00}rv{DB881A}er"

// Squares nobody may claim: the towers and anything else staff pin down. A
// building that straddles a boundary needs every square it touches blocked, or
// half of it ends up privately owned.
stock bool:VZoneBlocked(zoneid)
{
    new q[140];

    if(zoneid < 1) return false;

    format(q, sizeof(q), "SELECT zone_id FROM vip_zones_blocked WHERE zone_id=%d", zoneid);
    mysql_query(g_SQL_handle, q, true);
    return (cache_num_rows() > 0);
}

stock VZoneBlockedPanel(playerid)
{
    new body[300];

    format(body, sizeof(body), ""WHITE_E"You can't claim this zone.\n\n"GREY_E"This zone is claimed by "VZ_SERVER"");
    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"VIP Zone Info",
        body, "OK", "");
    return 1;
}

CMD:vzblock(playerid)
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    new z = GZoneOf(playerid), q[160], t[64];

    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU ARE NOT IN A ZONE", 4000, 3);

    format(q, sizeof(q), "REPLACE INTO vip_zones_blocked (zone_id) VALUES (%d)", z);
    MySQL_updateQuery(q);

    // Anyone holding it loses the claim, or the block means nothing.
    format(q, sizeof(q), "DELETE FROM vip_zones WHERE zone_id=%d", z);
    MySQL_updateQuery(q);

    format(t, sizeof(t), "~r~ZONE %d BLOCKED", z);
    return GameTextForPlayer(playerid, t, 4000, 3);
}

CMD:vzunblock(playerid)
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    new z = GZoneOf(playerid), q[160], t[64];

    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU ARE NOT IN A ZONE", 4000, 3);

    format(q, sizeof(q), "DELETE FROM vip_zones_blocked WHERE zone_id=%d", z);
    MySQL_updateQuery(q);

    format(t, sizeof(t), "~g~ZONE %d OPEN", z);
    return GameTextForPlayer(playerid, t, 4000, 3);
}

stock VZoneOwnerOf(zoneid)
{
    new gq[128], owner = 0;

    format(gq, sizeof(gq), "SELECT reg_id FROM vip_zones WHERE zone_id=%d", zoneid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) owner = cache_get_field_content_int(0, "reg_id");
    return owner;
}

stock VZoneOf(playerid)
{
    new gq[128], z = 0;

    if(pRegID[playerid] < 1) return 0;

    format(gq, sizeof(gq), "SELECT zone_id FROM vip_zones WHERE reg_id=%d LIMIT 1", pRegID[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) z = cache_get_field_content_int(0, "zone_id");
    return z;
}

CMD:vzclaim(playerid)
{
    if(pPremium[playerid] < VZ_MIN_TIER) return RequireVipTier(playerid, VZ_MIN_TIER);

    new z = GZoneOf(playerid);
    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU ARE NOT IN A ZONE", 4000, 3);

    if(VZoneBlocked(z)) return VZoneBlockedPanel(playerid);

    if(VZoneOf(playerid) > 0)
        return GameTextForPlayer(playerid, "~y~YOU ALREADY HAVE A ZONE. USE /VZUNCLAIM", 5000, 3);

    if(VZoneOwnerOf(z) > 0)
        return GameTextForPlayer(playerid, "~y~THAT ZONE IS ALREADY TAKEN", 4000, 3);

    new gq[200], line[144];
    format(gq, sizeof(gq), "INSERT INTO vip_zones (zone_id,reg_id,claimed_at) VALUES (%d,%d,%d)",
        z, pRegID[playerid], gettime());
    MySQL_updateQuery(gq);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"You claimed "WHITE_E"ZONE #%d"LB_E". Build there with "WHITE_E"/b"LB_E".", z);
    SendClientMessage(playerid, -1, line);
    GameTextForPlayer(playerid, "~g~ZONE CLAIMED", 4000, 3);
    return 1;
}

CMD:vzunclaim(playerid)
{
    new z = VZoneOf(playerid);
    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU HAVE NO ZONE", 4000, 3);

    new gq[160];
    format(gq, sizeof(gq), "DELETE FROM vip_zones WHERE reg_id=%d", pRegID[playerid]);
    MySQL_updateQuery(gq);

    // What is built there stays; only the claim goes.
    GameTextForPlayer(playerid, "~y~ZONE RELEASED", 4000, 3);
    return 1;
}

CMD:vz(playerid)
{
    new z = VZoneOf(playerid);
    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU HAVE NO ZONE. USE /VZCLAIM", 5000, 3);

    new Float:cx, Float:cy, Float:cz;
    GZoneCentre(z, cx, cy);

    cz = 0.0;
    MapAndreas_FindZ_For2DCoord(cx, cy, cz);
    if(cz < 1.0) cz = 20.0;

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, cx, cy, cz + 1.5);

    new line[96];
    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"Welcome to your "WHITE_E"ZONE #%d"LB_E".", z);
    return SendClientMessage(playerid, -1, line);
}

CMD:vzgo(playerid, params[])
{
    new target;
    if(sscanf(params, "u", target)) return BuildErr(playerid, "Use /vzgo (ID/Name)");
    if(target == INVALID_PLAYER_ID) return BuildErr(playerid, "Player not connected!");

    new z = VZoneOf(target);
    if(z < 1) return GameTextForPlayer(playerid, "~y~THEY HAVE NO ZONE", 4000, 3);

    new Float:cx, Float:cy, Float:cz;
    GZoneCentre(z, cx, cy);

    cz = 0.0;
    MapAndreas_FindZ_For2DCoord(cx, cy, cz);
    if(cz < 1.0) cz = 20.0;

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, cx, cy, cz + 1.5);

    new line[128];
    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"You are at {%06x}%s"LB_E"'s "WHITE_E"ZONE #%d"LB_E".",
        pColor[target], pName[target], z);
    return SendClientMessage(playerid, -1, line);
}

CMD:vzinfo(playerid)
{
    new z = GZoneOf(playerid);
    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU ARE NOT IN A ZONE", 4000, 3);

    // A square the server keeps says so in the same words /vzclaim uses, so
    // the two never seem to disagree about who holds it.
    if(VZoneBlocked(z)) return VZoneBlockedPanel(playerid);

    new owner = VZoneOwnerOf(z), gq[160], oname[32], body[300];

    if(owner < 1)
    {
        format(body, sizeof(body), ""WHITE_E"ZONE #%d\n\n"GREY_E"Nobody has claimed this zone.\n\n"WHITE_E"/vzclaim"GREY_E" takes it, if you are {FFD700}Legendary VIP"GREY_E" or above.", z);
        ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"VIP Zone Info",
            body, "OK", "");
        return 1;
    }

    format(gq, sizeof(gq), "SELECT name FROM players WHERE reg_id=%d", owner);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) cache_get_field_content(0, "name", oname, g_SQL_handle, sizeof(oname));
    else format(oname, sizeof(oname), "somebody");

    format(body, sizeof(body), ""WHITE_E"ZONE #%d\n\n"GREY_E"This zone belongs to "WHITE_E"%s"GREY_E".", z, oname);
    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"VIP Zone Info",
        body, "OK", "");
    return 1;
}

// A zone owner can hand out building rights on his own square. The list is
// per zone rather than per player, so releasing the zone and claiming another
// one does not quietly carry the old crew over.
stock VZoneIsBuilder(zoneid, regid)
{
    new gq[180];

    if(zoneid < 1 || regid < 1) return 0;

    format(gq, sizeof(gq), "SELECT reg_id FROM vip_zone_builders WHERE zone_id=%d AND reg_id=%d", zoneid, regid);
    mysql_query(g_SQL_handle, gq, true);
    return (cache_num_rows() > 0);
}

stock VZoneCanBuild(playerid, zoneid)
{
    if(pAdmin[playerid] >= VZ_STAFF_LEVEL) return 1;
    if(zoneid < 1 || pRegID[playerid] < 1) return 0;

    // Nobody owns a blocked square, so nobody but staff builds on one.
    if(VZoneBlocked(zoneid)) return 0;
    if(VZoneOwnerOf(zoneid) == pRegID[playerid]) return 1;

    return VZoneIsBuilder(zoneid, pRegID[playerid]);
}

// The usage goes on screen, not into chat: a mistyped command should not read
// like something you said to the server.
CMD:addbuilder(playerid, params[])
{
    new target, z = VZoneOf(playerid);

    if(sscanf(params, "u", target))
        return GameTextForPlayer(playerid, "~y~/addbuilder ~w~ID", 4000, 3);

    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU HAVE NO ZONE. USE /VZCLAIM", 5000, 3);
    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(target == playerid) return GameTextForPlayer(playerid, "~y~IT IS ALREADY YOUR ZONE", 4000, 3);
    if(pRegID[target] < 1) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT REGISTERED", 4000, 3);
    if(VZoneIsBuilder(z, pRegID[target])) return GameTextForPlayer(playerid, "~y~THEY ALREADY BUILD THERE", 4000, 3);

    new gq[220], line[180];

    format(gq, sizeof(gq), "INSERT INTO vip_zone_builders (zone_id,reg_id,added_by,added_at) VALUES (%d,%d,%d,%d)",
        z, pRegID[target], pRegID[playerid], gettime());
    MySQL_updateQuery(gq);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"can now build in your "WHITE_E"ZONE #%d"LB_E".",
        pName[target], target, z);
    SendClientMessage(playerid, -1, line);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"let you build in "WHITE_E"ZONE #%d"LB_E". Go there with "WHITE_E"/vzgo %d"LB_E".",
        pName[playerid], playerid, z, playerid);
    SendClientMessage(target, -1, line);

    GameTextForPlayer(playerid, "~g~BUILDER ADDED", 3000, 3);
    return 1;
}

// The name on an account, whether or not its owner is online.
stock BuildRegName(regid, out[], size)
{
    new gq[96];

    format(out, size, "(deleted account)");

    if(regid < 1) return 0;

    format(gq, sizeof(gq), "SELECT name FROM players WHERE reg_id=%d", regid);
    mysql_query(g_SQL_handle, gq, true);

    if(cache_num_rows() > 0) cache_get_field_content(0, "name", out, g_SQL_handle, size);
    return 1;
}

stock ShowBuilderList(playerid)
{
    new z = VZoneOf(playerid);

    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU HAVE NO ZONE. USE /VZCLAIM", 5000, 3);

    new gq[240], s[1400], row[100], n = 0;

    format(gq, sizeof(gq),
        "SELECT b.reg_id AS rid, p.name AS nm FROM vip_zone_builders b \
        LEFT JOIN players p ON p.reg_id = b.reg_id WHERE b.zone_id = %d", z);

    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows && n < BUILD_MAX_BLD; i++)
    {
        new nm[MAX_PLAYER_NAME];

        cache_get_field_content(i, "nm", nm, g_SQL_handle, sizeof(nm));

        // The account was deleted but the grant outlived it. Still worth a
        // line, so it can be cleared off.
        if(isnull(nm)) format(nm, sizeof(nm), "(deleted account)");

        pBldMap[playerid][n] = cache_get_field_content_int(i, "rid");

        format(row, sizeof(row), ""WHITE_E"%s\n", nm);
        strcat(s, row);

        n++;
    }

    pBldCount[playerid] = n;

    if(n == 0) return GameTextForPlayer(playerid, "~y~NOBODY BUILDS IN YOUR ZONE", 4000, 3);

    return ShowPlayerDialog(playerid, BUILD_BLDLIST, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"Builders in your zone", s, "Remove", "Cancel");
}

// Takes the right away from an account. What that account already built stays
// where it is -- the grant is permission to add more, not ownership of what is
// already standing.
stock BuilderTakeAway(playerid, regid)
{
    new z = VZoneOf(playerid), gq[180], nm[MAX_PLAYER_NAME], line[190];

    if(z < 1) return 0;

    BuildRegName(regid, nm, sizeof(nm));

    format(gq, sizeof(gq), "DELETE FROM vip_zone_builders WHERE zone_id=%d AND reg_id=%d", z, regid);
    MySQL_updateQuery(gq);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s "LB_E"can no longer build in your "WHITE_E"ZONE #%d"LB_E".", nm, z);
    SendClientMessage(playerid, -1, line);

    // And if he is here, he is told to his face.
    foreach(new i : Player)
    {
        if(pRegID[i] != regid) continue;

        format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"You can no longer build in "WHITE_E"ZONE #%d"LB_E".", z);
        SendClientMessage(i, -1, line);
    }

    GameTextForPlayer(playerid, "~r~BUILDER REMOVED", 3000, 3);
    return 1;
}

CMD:rbuilder(playerid, params[])
{
    new target, z = VZoneOf(playerid);

    // No ID given: show who is actually on the list, including the ones who
    // are not online to be pointed at.
    if(sscanf(params, "u", target)) return ShowBuilderList(playerid);

    if(z < 1) return GameTextForPlayer(playerid, "~y~YOU HAVE NO ZONE. USE /VZCLAIM", 5000, 3);
    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(pRegID[target] < 1) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT REGISTERED", 4000, 3);
    if(!VZoneIsBuilder(z, pRegID[target])) return GameTextForPlayer(playerid, "~y~THEY DO NOT BUILD THERE", 4000, 3);

    new gq[180], line[180];

    format(gq, sizeof(gq), "DELETE FROM vip_zone_builders WHERE zone_id=%d AND reg_id=%d", z, pRegID[target]);
    MySQL_updateQuery(gq);

    // What they already built stays; only the right to add more goes.
    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"can no longer build in your "WHITE_E"ZONE #%d"LB_E".",
        pName[target], target, z);
    SendClientMessage(playerid, -1, line);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"You can no longer build in "WHITE_E"ZONE #%d"LB_E".", z);
    SendClientMessage(target, -1, line);

    GameTextForPlayer(playerid, "~r~BUILDER REMOVED", 3000, 3);
    return 1;
}

stock BuildErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

stock BuildAllowed(playerid)
{
    if(pLogged[playerid] == false) return 0;
    if(pGZWar[playerid] != -1) return 0;
    if(InDM[playerid] != 0 || doingStunt[playerid] != 0) return 0;
    if(InEvent[playerid] != 0 || InDuel[playerid] != -1) return 0;
    return 1;
}

// -----------------------------------------------------------------------------
//                          loading what is already built
// -----------------------------------------------------------------------------
#define BUILD_MAX_PLACED    8000    // how many placed objects the world can hold

new gBuildObj[BUILD_MAX_PLACED];    // dynamic object id per row, indexed by slot
new gBuildRow[BUILD_MAX_PLACED];    // the bp_id behind each slot
new gBuildOwner[BUILD_MAX_PLACED];  // reg_id of whoever placed it
new gBuildHouse[BUILD_MAX_PLACED];  // house_id it belongs to, or 0 for the world
new gBuildCount;

new bool:Build_SeedDone;

stock Build_Load()
{
    new gq[128];

    if(!Build_SeedDone)
    {
    // The Electronics shelf had almost nothing on it that looked like a
    // screen. These are the flat black ones from the stock object list --
    // 19786 is the wide one people mean by a monitor.
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19786,\'LCD TV Big\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19786)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19787,\'LCD TV\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19787)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1518,\'TV Black Flat\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1518)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1752,\'TV Black\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1752)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2318,\'TV Black Wide\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2318)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1751,\'TV Dark Grey\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1751)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2322,\'TV Grey\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2322)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1717,\'TV Small\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1717)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1781,\'TV Portable\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1781)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2185,\'Desk With Monitor\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2185)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2165,\'Desk With Computer\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2165)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19903,\'Workstation Computer\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19903)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1839,\'Hi-Fi Media Center\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1839)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2232,\'Speaker Pair Black\',\'Electronics\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2232)", false);


    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19466,\'Window Pane\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19466)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19325,\'Window Small\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19325)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19475,\'Flat Panel 1\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19475)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19476,\'Flat Panel 2\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19476)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19477,\'Flat Panel 3\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19477)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19478,\'Flat Panel 4\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19478)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19479,\'Flat Panel 5\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19479)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19480,\'Flat Panel 6\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19480)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19481,\'Flat Panel 7\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19481)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19482,\'Flat Panel 8\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19482)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19483,\'Flat Panel 9\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19483)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 18843,\'Glass Sphere\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=18843)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2930,\'Window Grating\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2930)", false);

    mysql_query(g_SQL_handle, "UPDATE build_objects SET category=\'Windows\' WHERE model IN (19466,19325,19475,19476,19477,19478,19479,19480,19481,19482,19483,18843,2930)", false);

    mysql_query(g_SQL_handle, "UPDATE build_objects SET category=\'Windows\' WHERE model IN (19466,19325,3034,3032,3278,1651,1534,1649,2558,2559,2560,2561,18084)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19466,\'Window Big White\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19466)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 19325,\'Window Small White\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=19325)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 3034,\'Window Plain\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=3034)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 3032,\'Window Cracked\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=3032)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 3278,\'Window Warehouse\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=3278)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1651,\'Window Row Wide\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1651)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1534,\'Window Pop Out\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1534)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1649,\'Window Broken\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1649)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2558,\'Curtain Closed\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2558)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2559,\'Curtain Open\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2559)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2560,\'Curtain Open 2\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2560)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2561,\'Curtain Closed 2\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2561)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 18084,\'Window Blinds\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=18084)", false);


    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 3858,\'Glass Front Big\',\'Windows\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=3858)", false);

    mysql_query(g_SQL_handle, "UPDATE build_objects SET category=\'Glass\' WHERE model IN (3858,3857,3859,11103,6051,14621,14545,14598,14570,16655,1455,1649,2962,1564,6954)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 3858,\'Glass Front Otto\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=3858)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 3857,\'Glass Front Otto 2\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=3857)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 3859,\'Glass Front Otto 3\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=3859)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 11103,\'Glass Shopfront SF\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=11103)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 6051,\'Glass Mall Wall\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=6051)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 14621,\'Glass Casino\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=14621)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 14545,\'Glass Woozies\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=14545)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 14598,\'Glass Office\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=14598)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 14570,\'Glass Panel Tall\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=14570)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 16655,\'Glass Lab\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=16655)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1455,\'Glass Brown\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1455)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1649,\'Glass Smashed\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1649)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 2962,\'Glass Fire Panel\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=2962)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 1564,\'Glass Lit Panel\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=1564)", false);
    mysql_query(g_SQL_handle, "INSERT INTO build_objects (model,name,category) SELECT 6954,\'Glass Venue Front\',\'Glass\' FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM build_objects WHERE model=6954)", false);
    mysql_query(g_SQL_handle, "SELECT COUNT(*) AS n FROM build_objects WHERE category=\'Glass\'", true);
    if(cache_num_rows() > 0) printf("[BUILD] Glass category: %d objects.", cache_get_field_content_int(0, "n"));

    // The two rows invented for a shelf that turned out to be the wrong idea.
    mysql_query(g_SQL_handle, "DELETE FROM build_objects WHERE model IN (214,244) AND category=\'Statues\'", false);

    // And the three that were only moved into it.
    mysql_query(g_SQL_handle, "UPDATE build_objects SET category=\'Decoration\' WHERE category=\'Statues\'", false);

    // Windows out of "Doors and Windows", by what the objects are called.
    mysql_query(g_SQL_handle, "UPDATE build_objects SET category='Windows' \
        WHERE (name LIKE '%window%' OR name LIKE '%glass pane%' OR name LIKE '%glazing%') AND category NOT IN ('Vehicles','Weapons','Windows')", false);

    // Whatever is left in there is a door, so it may as well say so.
    mysql_query(g_SQL_handle, "UPDATE build_objects SET category='Doors' \
        WHERE category='Doors and Windows'", false);

    mysql_query(g_SQL_handle, "SELECT COUNT(*) AS n FROM build_objects WHERE category='Windows'", true);
    if(cache_num_rows() > 0) printf("[BUILD] Windows category: %d objects.", cache_get_field_content_int(0, "n"));

    mysql_query(g_SQL_handle, "SELECT COUNT(*) AS n FROM build_objects WHERE category='Doors'", true);
    if(cache_num_rows() > 0) printf("[BUILD] Doors category: %d objects.", cache_get_field_content_int(0, "n"));

        Build_SeedDone = true;
        print("[BUILD] screens added to Electronics.");
    }


    // Whatever is standing from the last time round goes first. Without this
    // every reload leaves its objects behind and fills the streamer up.
    for(new i = 0; i < gBuildCount; i++)
    {
        if(!IsValidDynamicObject(gBuildObj[i])) continue;
        DestroyDynamicObject(gBuildObj[i]);
        gBuildObj[i] = 0;
    }

    gBuildCount = 0;

    // Harmless if it is already there, which it will be every time but the
    // first -- the result is not checked on purpose.
    mysql_query(g_SQL_handle, "ALTER TABLE build_placed ADD COLUMN colour INT NOT NULL DEFAULT 0", false);

    mysql_query(g_SQL_handle,
        "SELECT bp_id,reg_id,model,x,y,z,rx,ry,rz,world,interior,house_id,colour FROM build_placed ORDER BY bp_id ASC LIMIT 8000", true);

    new rows = cache_num_rows(), refused = 0;

    for(new i = 0; i < rows && gBuildCount < sizeof(gBuildObj); i++)
    {
        new m = cache_get_field_content_int(i, "model");
        new Float:x = cache_get_field_content_float(i, "x");
        new Float:y = cache_get_field_content_float(i, "y");
        new Float:z = cache_get_field_content_float(i, "z");
        new Float:rx = cache_get_field_content_float(i, "rx");
        new Float:ry = cache_get_field_content_float(i, "ry");
        new Float:rz = cache_get_field_content_float(i, "rz");
        new wd = cache_get_field_content_int(i, "world");
        new it = cache_get_field_content_int(i, "interior");

        gBuildRow[gBuildCount] = cache_get_field_content_int(i, "bp_id");
        gBuildOwner[gBuildCount] = cache_get_field_content_int(i, "reg_id");
        gBuildHouse[gBuildCount] = cache_get_field_content_int(i, "house_id");
        // 120 metres is far enough to see a floor from across it and near
        // enough that the rest of the tower is not in the way.
        gBuildObj[gBuildCount] = CreateDynamicObject(m, x, y, z, rx, ry, rz, wd, it, -1, 120.0);

        // A refused object comes back as INVALID_STREAMER_ID, and the loop
        // counted it as placed anyway -- which is why [BUILD] has read 5575
        // on every restart whether or not any of them existed. A number that
        // cannot be wrong is not worth printing.
        if(gBuildObj[gBuildCount] == INVALID_STREAMER_ID) refused++;

        new col = cache_get_field_content_int(i, "colour");

        if(col) SetDynamicObjectMaterial(gBuildObj[gBuildCount], 0, -1, "none", "none", col);

        gBuildCount++;
    }

    if(refused)
    {
        format(gq, sizeof(gq), "[BUILD] %d objects placed, %d REFUSED -- raise Streamer_SetMaxItems(STREAMER_TYPE_OBJECT).",
            gBuildCount - refused, refused);
    }
    else format(gq, sizeof(gq), "[BUILD] %d objects placed, none refused.", gBuildCount);

    print(gq);

    // Whether the rows were all read in the first place. The query stops at
    // 8000 and the array stops at its own size, and either of those running
    // out looks exactly like objects having been deleted.
    if(rows > gBuildCount)
    {
        format(gq, sizeof(gq), "[BUILD] WARNING: %d rows in the table, only %d loaded. The array or the LIMIT ran out.",
            rows, gBuildCount);
        print(gq);
    }
    return 1;
}

// The other direction: a live object back to the slot that holds it, so
// anything /b placed can be recognised and left to /brem.
stock Build_SlotOfObject(objectid)
{
    for(new i = 0; i < gBuildCount; i++)
    {
        if(gBuildObj[i] == objectid) return i;
    }
    return -1;
}

stock Build_SlotOf(dbid)
{
    for(new i = 0; i < gBuildCount; i++)
    {
        if(gBuildRow[i] == dbid) return i;
    }
    return -1;
}

// -----------------------------------------------------------------------------
//                              the category list
// -----------------------------------------------------------------------------
stock ShowBuildCats(playerid)
{
    new s[2400], row[100], gq[200], cat[40], n;

    pBuildCatN[playerid] = 0;

    if(pBuildHouse[playerid] > 0)
        mysql_query(g_SQL_handle,
            "SELECT category, COUNT(*) AS n FROM build_objects WHERE category IN \
             ('Beds','Seats','Tables','Cabinets','Kitchen','Toilet','Decoration','Lights',\
              'Electronics','Doors','Windows','Glass','Bars','Food and Drinks','Plants','Music',\
              'Gym','Walls','Stairs','Pillars','Containers and Boxes') \
             GROUP BY category ORDER BY category ASC", true);
    else
        mysql_query(g_SQL_handle,
            // Others is whole buildings. They are too big for the client to
            // draw where somebody puts them and it goes down taking the player
            // with it, so the category is not offered. The rows are still in
            // the table -- this hides them, it does not delete anybody's work.
            "SELECT category, COUNT(*) AS n FROM build_objects \
             WHERE category NOT IN ('Others','Other') \
             GROUP BY category ORDER BY category ASC", true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows && i < BUILD_MAX_CATS; i++)
    {
        cache_get_field_content(i, "category", cat, g_SQL_handle, sizeof(cat));
        n = cache_get_field_content_int(i, "n");

        format(pBuildCat[playerid][i], 40, "%s", cat);
        format(row, sizeof(row), ""WHITE_E"%s\t"GREY_E"%d\n", cat, n);
        strcat(s, row);
        pBuildCatN[playerid]++;
    }

    ShowPlayerDialog(playerid, BUILD_CATS, DIALOG_STYLE_TABLIST, ""ORANGE_E"server: "WHITE_E"Build", s, "Select", "Close");
    return 1;
}

// A category of a thousand roads cannot fit one preview menu, so it is offered
// in slices first.
stock ShowBuildPages(playerid)
{
    new s[1600], row[80], gq[200], total = 0;

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "SELECT COUNT(*) AS n FROM build_objects WHERE category='%e'", pBuildPick[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) total = cache_get_field_content_int(0, "n");

    if(total <= BUILD_PAGE_SIZE)
    {
        pBuildPage[playerid] = 0;
        return ShowBuildModels(playerid);
    }

    new pages = (total + BUILD_PAGE_SIZE - 1) / BUILD_PAGE_SIZE;

    for(new p = 0; p < pages; p++)
    {
        new from = (p * BUILD_PAGE_SIZE) + 1;
        new to = from + BUILD_PAGE_SIZE - 1;
        if(to > total) to = total;

        format(row, sizeof(row), ""WHITE_E"%d - %d\n", from, to);
        if(strlen(s) < 1400) strcat(s, row);
    }

    ShowPlayerDialog(playerid, BUILD_PAGES, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Build", s, "Select", "Back");
    return 1;
}

stock ShowBuildModels(playerid)
{
    new gq[220], title[64], n = 0;

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "SELECT model FROM build_objects WHERE category='%e' ORDER BY model ASC LIMIT %d OFFSET %d",
        pBuildPick[playerid], BUILD_PAGE_SIZE, pBuildPage[playerid] * BUILD_PAGE_SIZE);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows && i < BUILD_PAGE_SIZE; i++)
        pBuildModels[playerid][n++] = cache_get_field_content_int(i, "model");

    if(n == 0) return BuildErr(playerid, "That category is empty!");

    format(title, sizeof(title), "%s", pBuildPick[playerid]);
    ShowModelSelectionMenuEx(playerid, pBuildModels[playerid], n, title, BUILD_MENU,
        -16.0, 0.0, -55.0, 1.0, 0x4A5A6BBB, 0x282828FF, COLOR_DARK);
    return 1;
}

// -----------------------------------------------------------------------------
//                              placing and moving
// -----------------------------------------------------------------------------
stock Build_Place(playerid, model)
{
    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // Dropped in front of the player rather than on top of him.
    x += (BUILD_REACH * floatsin(-a, degrees));
    y += (BUILD_REACH * floatcos(-a, degrees));

    return Build_PlaceAt(playerid, model, x, y, z, 0.0, 0.0, 0.0);
}

// A copy starts exactly where its original stands, facing the same way, and
// goes straight into the drag gizmo -- lining a second wall up by hand from
// six metres away was the whole problem.
// May this player have an object standing on this square?
//
// The one place that answers it. Placing asked it and dragging did not, which
// is how objects were ending up in the sea: legal when it was put down, never
// asked about again once it was picked up.
stock bool:Build_AllowedAt(playerid, Float:x, Float:y)
{
    // His own island first: there are no mainland zones out there, so asking
    // about them in the water could only ever refuse.
    if(Isl_CanBuild(playerid, x, y)) return true;
    if(VZoneCanBuild(playerid, GZoneAt(x, y))) return true;

    return false;
}

stock Build_PlaceAt(playerid, model, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    new gq[300];

    new house = pBuildHouse[playerid] - 1;

    if(house >= 0)
    {
        // Furnishing indoors. The tier decides how full a house may get.
        new gqh[200], have = 0, cap = HouseObjectCap(pPremium[playerid]);

        if(HouseHere(playerid) != house)
        {
            pBuildHouse[playerid] = 0;
            return GameTextForPlayer(playerid, "~y~YOU LEFT THE HOUSE", 4000, 3);
        }

        format(gqh, sizeof(gqh), "SELECT COUNT(*) AS n FROM build_placed WHERE house_id=%d", hInfo[house][HouseID]);
        mysql_query(g_SQL_handle, gqh, true);
        if(cache_num_rows() > 0) have = cache_get_field_content_int(0, "n");

        if(have >= cap)
        {
            new t[80];
            format(t, sizeof(t), "~y~THIS HOUSE IS FULL ~w~%d/%d", have, cap);
            return GameTextForPlayer(playerid, t, 5000, 3);
        }
    }
    // Where the object lands is what matters, not where you stand, so nobody
    // builds over the fence by facing outwards.
    else if(!Build_AllowedAt(playerid, x, y))
    {
        // Standing on somebody else's island is its own answer, and not the
        // one about zones.
        if(Isl_At(x, y, GetPlayerVirtualWorld(playerid)))
            return GameTextForPlayer(playerid, "~y~THIS ISLAND IS NOT YOURS", 5000, 3);

        if(VZoneOf(playerid) < 1 && pAdmin[playerid] < VZ_STAFF_LEVEL)
            return GameTextForPlayer(playerid, "~y~YOU HAVE NO ZONE. USE /VZCLAIM", 5000, 3);

        return GameTextForPlayer(playerid, "~y~YOU CANT BUILD OUT OF YOUR ZONE", 5000, 3);
    }

    if(gBuildCount >= sizeof(gBuildObj)) return BuildErr(playerid, "The world is full of objects!");

    new wd = GetPlayerVirtualWorld(playerid), it = GetPlayerInterior(playerid);

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "INSERT INTO build_placed (reg_id,model,x,y,z,rx,ry,rz,world,interior,house_id,created) VALUES (%d,%d,%f,%f,%f,%f,%f,%f,%d,%d,%d,%d)",
        pRegID[playerid], model, x, y, z, rx, ry, rz, wd, it,
        (house >= 0) ? hInfo[house][HouseID] : 0, gettime());
    mysql_query(g_SQL_handle, gq, true);

    new dbid = cache_insert_id();

    // Without a row of its own the object could never be moved or removed, so
    // it is better not to exist than to exist unowned.
    if(dbid < 1) return BuildErr(playerid, "The object could not be saved, try again!");

    gBuildRow[gBuildCount] = dbid;
    gBuildOwner[gBuildCount] = pRegID[playerid];
    gBuildHouse[gBuildCount] = (house >= 0) ? hInfo[house][HouseID] : 0;
    gBuildObj[gBuildCount] = CreateDynamicObject(model, x, y, z, rx, ry, rz, wd, it, -1, 300.0);
    gBuildCount++;

    pBuildEditing[playerid] = gBuildObj[gBuildCount - 1];
    pBuildDbId[playerid] = dbid;

    EditDynamicObject(playerid, pBuildEditing[playerid]);
    GameTextForPlayer(playerid, "~g~PLACE IT", 3000, 3);
    return 1;
}

stock Build_SavePos(playerid, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    new gq[300];

    if(pBuildDbId[playerid] < 1)
    {
        GameTextForPlayer(playerid, "~r~THAT MOVE WAS NOT SAVED", 4000, 3);
        return 0;
    }

    format(gq, sizeof(gq),
        "UPDATE build_placed SET x=%f,y=%f,z=%f,rx=%f,ry=%f,rz=%f WHERE bp_id=%d",
        x, y, z, rx, ry, rz, pBuildDbId[playerid]);
    return MySQL_updateQuery(gq);
}

// The nearest object this player owns, so /bmove and /brem need no ids.
stock Build_Nearest(playerid, &dbid)
{
    new Float:px, Float:py, Float:pz, Float:ox, Float:oy, Float:oz;
    new best = -1, Float:bestd = 20.0;

    GetPlayerPos(playerid, px, py, pz);

    for(new i = 0; i < gBuildCount; i++)
    {
        if(!IsValidDynamicObject(gBuildObj[i])) continue;

        GetDynamicObjectPos(gBuildObj[i], ox, oy, oz);

        new Float:d = VectorSize(px - ox, py - oy, pz - oz);
        if(d < bestd) { bestd = d; best = i; }
    }

    if(best == -1) return -1;
    dbid = gBuildRow[best];
    return gBuildObj[best];
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------
stock ShowBuildMenu(playerid)
{
    new s[400];

    strcat(s, ""WHITE_E"Add Object "GREY_E"(/badd)\n");
    strcat(s, ""WHITE_E"Move Object "GREY_E"(/bmove)\n");
    strcat(s, ""WHITE_E"Copy Object "GREY_E"(/bcopy)\n");
    strcat(s, ""WHITE_E"Remove Object "GREY_E"(/brem)\n");
    strcat(s, ""WHITE_E"Delete All Objects "GREY_E"(/bdel)\n");
    strcat(s, ""WHITE_E"Restore Last Removed Object "GREY_E"(/bundo)\n");

    ShowPlayerDialog(playerid, BUILD_MAIN, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Build", s, "OK", "Cancel");
    return 1;
}

CMD:b(playerid) return cmd_build(playerid);
CMD:build(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);

    // /b is the outdoor one; /hbuild is what sets the house flag.
    pBuildHouse[playerid] = 0;
    return ShowBuildMenu(playerid);
}

CMD:badd(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);

    pBuildHouse[playerid] = 0;
    return ShowBuildCats(playerid);
}

CMD:bmove(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);
    return Build_StartPick(playerid, BPICK_MOVE);
}

CMD:bcopy(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);
    return Build_StartPick(playerid, BPICK_COPY);
}

// Everything of yours within range, nearest first. Staff see everybody's,
// since they are the ones who have to clean up after somebody else.
stock Build_ScanNear(playerid)
{
    new Float:px, Float:py, Float:pz, Float:ox, Float:oy, Float:oz, n = 0;
    GetPlayerPos(playerid, px, py, pz);
    BuildEditCacheFill(playerid);

    for(new i = 0; i < gBuildCount && n < BUILD_MAX_MINE; i++)
    {
        if(!IsValidDynamicObject(gBuildObj[i])) continue;
        if(!BuildMayEditCached(playerid, gBuildOwner[i])) continue;

        GetDynamicObjectPos(gBuildObj[i], ox, oy, oz);

        new Float:d = VectorSize(px - ox, py - oy, pz - oz);
        if(d > BUILD_REM_RANGE) continue;

        pBuildMine[playerid][n] = i;
        gBuildNearDist[n] = d;
        gBuildNearModel[n] = Streamer_GetIntData(STREAMER_TYPE_OBJECT, gBuildObj[i], E_STREAMER_MODEL_ID);
        n++;
    }

    // Nearest first. A plain selection sort: sixty entries at most, and it
    // runs once when the list or the markers go up.
    for(new i = 0; i < n; i++)
    {
        for(new j = i + 1; j < n; j++)
        {
            if(gBuildNearDist[j] >= gBuildNearDist[i]) continue;

            new Float:fd = gBuildNearDist[i];
            gBuildNearDist[i] = gBuildNearDist[j];
            gBuildNearDist[j] = fd;

            new t = pBuildMine[playerid][i];
            pBuildMine[playerid][i] = pBuildMine[playerid][j];
            pBuildMine[playerid][j] = t;

            t = gBuildNearModel[i];
            gBuildNearModel[i] = gBuildNearModel[j];
            gBuildNearModel[j] = t;
        }
    }

    pBuildMineN[playerid] = n;
    return n;
}

stock ShowBuildRemove(playerid, page = 0)
{
    new n = Build_ScanNear(playerid);

    if(n == 0) return GameTextForPlayer(playerid, "~y~NOTHING OF YOURS NEAR YOU", 4000, 3);

    new pages = (n + BUILD_MINE_PAGE - 1) / BUILD_MINE_PAGE;

    if(page < 0) page = 0;
    if(page >= pages) page = 0;         // past the end wraps to the front
    pBuildMinePage[playerid] = page;

    new s[1600], row[100], title[90];
    new from = page * BUILD_MINE_PAGE;
    new to = from + BUILD_MINE_PAGE;
    if(to > n) to = n;

    strcat(s, ""GREY_E"#\tModel\tDistance\n");

    for(new i = from; i < to; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d.\t"YELLOW_E"%d\t"GREY_E"%.1fm\n",
            i + 1, gBuildNearModel[i], gBuildNearDist[i]);
        strcat(s, row);
    }

    // The page turn is a row rather than a button, so the button stays free to
    // do the one thing every panel needs to do.
    if(pages > 1)
    {
        format(row, sizeof(row), ""LIME_E">>\t"LIME_E"Next page\t"GREY_E"%d/%d\n",
            page + 1, pages);
        strcat(s, row);
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Remove Object "GREY_E"(%d/%d)", page + 1, pages);

    return ShowPlayerDialog(playerid, BUILD_MINE, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Remove", "Close");
}

// -----------------------------------------------------------------------------
//                          picking one with the mouse
// -----------------------------------------------------------------------------
// The game's own object selection mode is the whole interface: aim, and it
// prints the object's id, model and distance under the crosshair; click, and
// the command happens. A marker floating overhead only got in the way of the
// thing it was pointing at.

stock Build_StopPick(playerid)
{
    pBuildAct[playerid] = 0;
    return 1;
}

forward BuildPickTimeout(playerid);
public BuildPickTimeout(playerid)
{
    if(!IsPlayerConnected(playerid) || pBuildAct[playerid] == 0) return 1;

    // Leaving selection mode has no callback of its own, so it is given up on
    // a clock rather than left armed forever.
    Build_StopPick(playerid);
    CancelEdit(playerid);
    GameTextForPlayer(playerid, "~y~SELECTION CANCELLED", 3000, 3);
    return 1;
}

stock Build_StartPick(playerid, mode)
{
    if(Build_ScanNear(playerid) == 0)
        return GameTextForPlayer(playerid, "~y~NOTHING OF YOURS NEAR YOU", 4000, 3);

    pBuildAct[playerid] = mode;

    SelectObject(playerid);
    SetTimerEx("BuildPickTimeout", BUILD_PICK_TIME, false, "i", playerid);

    switch(mode)
    {
        case BPICK_MOVE: GameTextForPlayer(playerid, "~w~CLICK AN OBJECT TO ~b~MOVE", 4000, 3);
        case BPICK_COPY: GameTextForPlayer(playerid, "~w~CLICK AN OBJECT TO ~g~COPY", 4000, 3);
        case BPICK_REM:  GameTextForPlayer(playerid, "~w~CLICK AN OBJECT TO ~r~REMOVE", 4000, 3);
    }
    return 1;
}

// Only objects this player is allowed to touch answer to a click, so aiming at
// a lamp post the map shipped with does nothing.
new gEditOK[64];            // owner reg_ids this player may act on
new gEditOKn;               // filled per scan, not kept between them

stock BuildEditCacheFill(playerid)
{
    new q[180];

    gEditOKn = 0;
    if(pRegID[playerid] < 1) return 0;

    format(q, sizeof(q), "SELECT owner_reg FROM build_editors WHERE editor_reg=%d LIMIT %d",
        pRegID[playerid], sizeof(gEditOK));
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();
    for(new i = 0; i < rows && gEditOKn < sizeof(gEditOK); i++)
        gEditOK[gEditOKn++] = cache_get_field_content_int(i, "owner_reg");

    return gEditOKn;
}

stock bool:BuildMayEditCached(playerid, ownerreg)
{
    if(ownerreg == pRegID[playerid]) return true;
    if(pAdmin[playerid] >= VZ_STAFF_LEVEL) return true;

    for(new i = 0; i < gEditOKn; i++)
    {
        if(gEditOK[i] == ownerreg) return true;
    }
    return false;
}

stock bool:BuildMayEdit(playerid, ownerreg)
{
    new q[180];

    if(ownerreg == pRegID[playerid]) return true;
    if(pAdmin[playerid] >= VZ_STAFF_LEVEL) return true;
    if(pRegID[playerid] < 1) return false;

    format(q, sizeof(q), "SELECT editor_reg FROM build_editors WHERE owner_reg=%d AND editor_reg=%d",
        ownerreg, pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);
    return (cache_num_rows() > 0);
}

// -2 means it is somebody's, just not yours -- the caller says so out loud
// rather than pretending the object is not there.
stock Build_SlotOfPick(playerid, objectid)
{
    for(new i = 0; i < gBuildCount; i++)
    {
        if(gBuildObj[i] != objectid) continue;
        if(!BuildMayEdit(playerid, gBuildOwner[i])) return -2;
        return i;
    }
    return -1;
}

CMD:bauthorize(playerid, params[])
{
    new target;

    if(sscanf(params, "u", target)) return GameTextForPlayer(playerid, "~y~/bauthorize ~w~ID", 5000, 3);
    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(target == playerid) return GameTextForPlayer(playerid, "~y~THEY ARE ALREADY YOURS", 4000, 3);
    if(pRegID[playerid] < 1 || pRegID[target] < 1) return BuildErr(playerid, "Both of you must be registered!");

    new q[200], line[200];

    format(q, sizeof(q), "REPLACE INTO build_editors (owner_reg,editor_reg,added_at) VALUES (%d,%d,%d)",
        pRegID[playerid], pRegID[target], gettime());
    MySQL_updateQuery(q);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"can now move and remove your objects.", pName[target], target);
    SendClientMessage(playerid, -1, line);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"let you move and remove their objects.", pName[playerid], playerid);
    SendClientMessage(target, -1, line);

    return GameTextForPlayer(playerid, "~g~AUTHORIZED", 3000, 3);
}

CMD:brauthorize(playerid, params[])
{
    new target;

    if(sscanf(params, "u", target)) return GameTextForPlayer(playerid, "~y~/brauthorize ~w~ID", 5000, 3);
    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(pRegID[playerid] < 1 || pRegID[target] < 1) return BuildErr(playerid, "Both of you must be registered!");

    new q[200], line[200];

    format(q, sizeof(q), "DELETE FROM build_editors WHERE owner_reg=%d AND editor_reg=%d",
        pRegID[playerid], pRegID[target]);
    MySQL_updateQuery(q);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"can no longer touch your objects.", pName[target], target);
    SendClientMessage(playerid, -1, line);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"You can no longer touch %s"WHITE_E"(%d)"LB_E"'s objects.", pName[playerid], playerid);
    SendClientMessage(target, -1, line);

    return GameTextForPlayer(playerid, "~r~AUTHORIZATION REMOVED", 3000, 3);
}

public OnPlayerSelectDynamicObject(playerid, STREAMER_TAG_OBJECT objectid, modelid, Float:x, Float:y, Float:z)
{
    if(pBuildAct[playerid] == 0) return 0;

    new mode = pBuildAct[playerid];
    new slot = Build_SlotOfPick(playerid, _:objectid);

    if(slot == -2)
    {
        GameTextForPlayer(playerid, "~y~YOU ARE NOT AUTHORIZED TO EDIT OTHERS OBJECTS", 5000, 3);
        return 1;
    }
    if(slot == -1)
    {
        GameTextForPlayer(playerid, "~y~THAT IS NOT ONE OF YOURS", 3000, 3);
        return 1;
    }

    new obj = gBuildObj[slot], dbid = gBuildRow[slot];
    new Float:ox, Float:oy, Float:oz, Float:rx, Float:ry, Float:rz;

    GetDynamicObjectPos(obj, ox, oy, oz);
    GetDynamicObjectRot(obj, rx, ry, rz);

    Build_StopPick(playerid);

    switch(mode)
    {
        case BPICK_MOVE:
        {
            pBuildEditing[playerid] = obj;
            pBuildDbId[playerid] = dbid;
            EditDynamicObject(playerid, obj);
        }
        case BPICK_COPY:
        {
            Build_PlaceAt(playerid, Streamer_GetIntData(STREAMER_TYPE_OBJECT, obj, E_STREAMER_MODEL_ID),
                ox, oy, oz, rx, ry, rz);
        }
        case BPICK_REM:
        {
            CancelEdit(playerid);
            Build_Remove(playerid, slot);
        }
    }
    return 1;
}

// Takes the object out of the world, the table and the arrays, and keeps
// enough of it for /bundo to put it straight back.
stock Build_Remove(playerid, slot)
{
    if(slot < 0 || slot >= gBuildCount) return 0;

    new obj = gBuildObj[slot], gq[160];
    new Float:ox, Float:oy, Float:oz, Float:rx, Float:ry, Float:rz;

    GetDynamicObjectPos(obj, ox, oy, oz);
    GetDynamicObjectRot(obj, rx, ry, rz);

    pBuildLastDel[playerid][0] = Streamer_GetIntData(STREAMER_TYPE_OBJECT, obj, E_STREAMER_MODEL_ID);
    pBuildLastDel[playerid][1] = _:ox;
    pBuildLastDel[playerid][2] = _:oy;
    pBuildLastDel[playerid][3] = _:oz;
    pBuildLastDel[playerid][4] = _:rx;
    pBuildLastDel[playerid][5] = _:ry;
    pBuildLastDel[playerid][6] = _:rz;
    pBuildLastDel[playerid][7] = 1;

    format(gq, sizeof(gq),
        "DELETE FROM build_placed WHERE bp_id=%d OR (model=%d AND ABS(x-%f)<0.5 AND ABS(y-%f)<0.5 AND ABS(z-%f)<0.5)",
        gBuildRow[slot], pBuildLastDel[playerid][0], ox, oy, oz);
    MySQL_updateQuery(gq);

    DestroyDynamicObject(obj);
    gBuildObj[slot] = gBuildObj[gBuildCount - 1];
    gBuildRow[slot] = gBuildRow[gBuildCount - 1];
    gBuildOwner[slot] = gBuildOwner[gBuildCount - 1];
        gBuildHouse[slot] = gBuildHouse[gBuildCount - 1];
    gBuildCount--;

    GameTextForPlayer(playerid, "~r~OBJECT REMOVED", 3000, 3);
    return 1;
}

// Search by name, so a model can be found before it is moved.
// Model, and the name to file it under. Everything SA-MP shipped for cells,
// and the LS prison walls that go with them.
new const gJailObjModel[][2] =
{
    {19302, 0},     // pd_jail_door01     -- the barred cell door
    {19303, 0},     // pd_jail_door02     -- the lattice door
    {19304, 0},     // pd_jail_door_top01 -- the piece above a doorway
    {19301, 0},     // mp_sfpd_nocell     -- SFPD interior with no cell doors
    {19794, 0},     // LSPrisonWalls1
    {19795, 0},     // LSPrisonGateEast
    {19796, 0},     // LSPrisonGateSouth
    {19912, 0},     // SAMPMetalGate1
    {19913, 0},     // SAMPBigFence1
    {19641, 0}      // FenceSection1
};

new const gJailObjName[][] =
{
    "pd_jail_door01 - cell door",
    "pd_jail_door02 - lattice door",
    "pd_jail_door_top01 - above a doorway",
    "mp_sfpd_nocell - SFPD with no cell doors",
    "LSPrisonWalls1",
    "LSPrisonGateEast",
    "LSPrisonGateSouth",
    "SAMPMetalGate1",
    "SAMPBigFence1",
    "FenceSection1"
};

// Puts them in the table if they are not there, and files them under Jail
// either way. Safe to run again -- it is how a category is corrected.
CMD:jailobjects(playerid)
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new q[300];

    for(new i = 0; i < sizeof(gJailObjModel); i++)
    {
        mysql_format(g_SQL_handle, q, sizeof(q),
            "INSERT INTO build_objects (model,name,category) VALUES (%d,'%e','Jail')              ON DUPLICATE KEY UPDATE category='Jail'",
            gJailObjModel[i][0], gJailObjName[i]);
        MySQL_updateQuery(q);
    }

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%d "WHITE_E"cell objects are in the "YELLOW_E"Jail "WHITE_E"category. "GREY_E"Open /b, or /bfind jail to see them.",
        sizeof(gJailObjModel));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:bfind(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    new what[32];
    if(sscanf(params, "s[32]", what))
        return Usage(playerid, "/bfind <part of a name, or a model number>  -  shows them, click to place");

    // A number on its own: show that one model rather than searching names for
    // the digits.
    if(IsNumeric(what))
    {
        new only = strval(what);

        if(only < 300 || only > 20000) return BuildErr(playerid, "That is not a model number.");

        pBuildModels[playerid][0] = only;

        new numtitle[32];

        format(numtitle, sizeof(numtitle), "Model %d", only);
        ShowModelSelectionMenuEx(playerid, pBuildModels[playerid], 1, numtitle, BUILD_MENU,
            -16.0, 0.0, -55.0, 1.0, 0x4A5A6BBB, 0x282828FF, COLOR_DARK);
        return 1;
    }

    new q[220], title[64], n = 0;

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT model FROM build_objects WHERE name LIKE '%%%e%%' ORDER BY model LIMIT %d", what, BUILD_PAGE_SIZE);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();
    if(rows == 0) return GameTextForPlayer(playerid, "~y~NOTHING BY THAT NAME", 4000, 3);

    for(new i = 0; i < rows && i < BUILD_PAGE_SIZE; i++)
        pBuildModels[playerid][n++] = cache_get_field_content_int(i, "model");

    format(title, sizeof(title), "%s", what);

    // The same menu the categories use, so clicking one places it.
    ShowModelSelectionMenuEx(playerid, pBuildModels[playerid], n, title, BUILD_MENU,
        -16.0, 0.0, -55.0, 1.0, 0x4A5A6BBB, 0x282828FF, COLOR_DARK);
    return 1;
}

// Move one model into another category. The menu picks it up straight away.
CMD:bcat(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    new model, cat[40];
    if(sscanf(params, "ds[40]", model, cat))
        return Usage(playerid, "/bcat <model> <category>");

    new q[220];

    format(q, sizeof(q), "SELECT name FROM build_objects WHERE model=%d", model);
    mysql_query(g_SQL_handle, q, true);
    if(cache_num_rows() == 0) return BuildErr(playerid, "No object carries that model!");

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE build_objects SET category='%e' WHERE model=%d", cat, model);
    MySQL_updateQuery(q);

    new t[100];
    format(t, sizeof(t), "~g~%d ~w~MOVED TO~n~~y~%s", model, cat);
    return GameTextForPlayer(playerid, t, 5000, 3);
}

// Which copy run to undo, so a mistake is one command to take back.
new gFloorCopyStamp = 0;

// Repeats the floor the player is standing on, upward.
CMD:bcopyfloor(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    new Float:spacing, times, Float:radius;

    if(sscanf(params, "fdF(80.0)", spacing, times, radius))
        return Usage(playerid, "/bcopyfloor <floor height> <how many floors> [radius]");

    if(spacing < 1.0 || spacing > 100.0) return BuildErr(playerid, "Floor height must be between 1 and 100!");
    if(times < 1 || times > 40) return BuildErr(playerid, "Between 1 and 40 floors!");
    if(radius < 5.0 || radius > 300.0) return BuildErr(playerid, "Radius must be between 5 and 300!");

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    new world = GetPlayerVirtualWorld(playerid);
    new interior = GetPlayerInterior(playerid);

    // The slice of height that counts as this floor: from just under the
    // player's feet up to just under the next floor's.
    new Float:low = pz - 2.0;
    new Float:high = pz + spacing - 2.0;
    new Float:r2 = radius * radius;

    new gq[600];

    format(gq, sizeof(gq),
        "SELECT COUNT(*) AS n FROM build_placed WHERE world=%d AND interior=%d \
         AND z >= %f AND z < %f AND ((x-%f)*(x-%f) + (y-%f)*(y-%f)) < %f",
        world, interior, low, high, px, px, py, py, r2);
    mysql_query(g_SQL_handle, gq, true);

    new onfloor = cache_get_field_content_int(0, "n");
    if(!onfloor) return BuildErr(playerid, "Nothing of the build system is standing on this floor!");

    // Everything already placed, plus what this is about to add.
    if(gBuildCount + (onfloor * times) >= sizeof(gBuildObj))
    {
        new full[128];
        format(full, sizeof(full), "~r~THAT WOULD BE ~w~%d ~r~OBJECTS~n~~y~THE LIMIT IS %d",
            gBuildCount + (onfloor * times), sizeof(gBuildObj));
        return GameTextForPlayer(playerid, full, 6000, 3);
    }

    gFloorCopyStamp = gettime();

    for(new k = 1; k <= times; k++)
    {
        format(gq, sizeof(gq),
            "INSERT INTO build_placed (reg_id,model,x,y,z,rx,ry,rz,world,interior,house_id,created) \
             SELECT reg_id,model,x,y,z+%f,rx,ry,rz,world,interior,0,%d FROM build_placed \
             WHERE world=%d AND interior=%d AND z >= %f AND z < %f \
             AND ((x-%f)*(x-%f) + (y-%f)*(y-%f)) < %f",
            spacing * float(k), gFloorCopyStamp,
            world, interior, low, high, px, px, py, py, r2);

        // Blocking and in order: each floor reads the one original slice, and
        // a copy that arrived early would be read as an original by the next.
        mysql_query(g_SQL_handle, gq, false);
    }

    Build_Load();

    new t[140];
    format(t, sizeof(t), "~g~%d ~w~OBJECTS x ~g~%d ~w~FLOORS~n~~y~%d PLACED~n~~w~/bfloorundo",
        onfloor, times, onfloor * times);
    return GameTextForPlayer(playerid, t, 6000, 3);
}

// Moves everything on this floor up or down, without copying it.
CMD:bshiftfloor(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    new Float:offset, Float:radius;

    if(sscanf(params, "fF(80.0)", offset, radius))
        return Usage(playerid, "/bshiftfloor <up or down, in metres> [radius]");

    if(offset > -0.1 && offset < 0.1) return BuildErr(playerid, "That would not move anything!");
    if(offset < -200.0 || offset > 200.0) return BuildErr(playerid, "Between -200 and 200 metres!");
    if(radius < 5.0 || radius > 300.0) return BuildErr(playerid, "Radius must be between 5 and 300!");

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    new world = GetPlayerVirtualWorld(playerid);
    new interior = GetPlayerInterior(playerid);

    // The floor is the height from just under the player's feet up to just
    // under where the next floor's would be -- one floor's worth of room.
    new Float:span = (offset < 0.0) ? (-offset) : (offset);
    new Float:low = pz - 2.0;
    new Float:high = pz + span - 2.0;
    new Float:r2 = radius * radius;

    new gq[500];

    format(gq, sizeof(gq),
        "SELECT COUNT(*) AS n FROM build_placed WHERE world=%d AND interior=%d \
         AND z >= %f AND z < %f AND ((x-%f)*(x-%f) + (y-%f)*(y-%f)) < %f",
        world, interior, low, high, px, px, py, py, r2);
    mysql_query(g_SQL_handle, gq, true);

    new onfloor = cache_get_field_content_int(0, "n");
    if(!onfloor) return BuildErr(playerid, "Nothing of the build system is standing on this floor!");

    format(gq, sizeof(gq),
        "UPDATE build_placed SET z=z+%f WHERE world=%d AND interior=%d \
         AND z >= %f AND z < %f AND ((x-%f)*(x-%f) + (y-%f)*(y-%f)) < %f",
        offset, world, interior, low, high, px, px, py, py, r2);
    mysql_query(g_SQL_handle, gq, false);

    Build_Load();

    new t[120];
    format(t, sizeof(t), "~g~%d ~w~OBJECTS MOVED~n~~y~%.2fm", onfloor, offset);
    return GameTextForPlayer(playerid, t, 5000, 3);
}

// Clears out objects standing inside other objects of the same model.
CMD:bdedupe(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    new confirm[8];

    // Asked for out loud, because it cannot be undone from here.
    if(sscanf(params, "s[8]", confirm) || strcmp(confirm, "yes", true))
        return Usage(playerid, "/bdedupe yes  -  removes objects stacked inside each other");

    new gq[512];

    format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM build_placed");
    mysql_query(g_SQL_handle, gq, true);
    new before = cache_get_field_content_int(0, "n");

    // Keeping the lowest id of each group is what makes this the original and
    // everything after it the copy.
    format(gq, sizeof(gq),
        "DELETE b FROM build_placed b          INNER JOIN (             SELECT MIN(bp_id) AS keep_id, model, ROUND(x,2) rx2, ROUND(y,2) ry2, ROUND(z,2) rz2, world, interior             FROM build_placed             GROUP BY model, ROUND(x,2), ROUND(y,2), ROUND(z,2), world, interior             HAVING COUNT(*) > 1          ) g ON b.model = g.model AND ROUND(b.x,2) = g.rx2 AND ROUND(b.y,2) = g.ry2             AND ROUND(b.z,2) = g.rz2 AND b.world = g.world AND b.interior = g.interior          WHERE b.bp_id > g.keep_id");
    mysql_query(g_SQL_handle, gq, false);

    Build_Load();

    new t[130];
    format(t, sizeof(t), "~w~WAS ~y~%d~n~~w~NOW ~g~%d~n~~w~REMOVED ~r~%d", before, gBuildCount, before - gBuildCount);
    return GameTextForPlayer(playerid, t, 6000, 3);
}

// Takes back the last run of /bcopyfloor, whole.
CMD:bfloorundo(playerid)
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return BuildErr(playerid, "You are not authorized to use this command!");

    if(!gFloorCopyStamp) return BuildErr(playerid, "No floors have been copied since the last restart!");

    new gq[140];
    format(gq, sizeof(gq), "DELETE FROM build_placed WHERE created=%d", gFloorCopyStamp);
    mysql_query(g_SQL_handle, gq, false);

    gFloorCopyStamp = 0;
    Build_Load();

    return GameTextForPlayer(playerid, "~g~COPIED FLOORS REMOVED", 4000, 3);
}

CMD:bremove(playerid) return cmd_brem(playerid);
CMD:brem(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);
    return Build_StartPick(playerid, BPICK_REM);
}

// The list, for when the arrows are hard to tell apart.
CMD:bremlist(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);
    return ShowBuildRemove(playerid);
}

// The old behaviour, for when you are standing on the thing and know it.
CMD:bremnear(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);

    new dbid, obj = Build_Nearest(playerid, dbid);
    if(obj == -1) return GameTextForPlayer(playerid, "~y~NO OBJECT NEAR YOU", 4000, 3);

    new Float:ox, Float:oy, Float:oz, Float:rx, Float:ry, Float:rz, gq[160];

    GetDynamicObjectPos(obj, ox, oy, oz);
    GetDynamicObjectRot(obj, rx, ry, rz);

    // Kept so /bundo can put it straight back.
    pBuildLastDel[playerid][0] = Streamer_GetIntData(STREAMER_TYPE_OBJECT, obj, E_STREAMER_MODEL_ID);
    pBuildLastDel[playerid][1] = _:ox;
    pBuildLastDel[playerid][2] = _:oy;
    pBuildLastDel[playerid][3] = _:oz;
    pBuildLastDel[playerid][4] = _:rx;
    pBuildLastDel[playerid][5] = _:ry;
    pBuildLastDel[playerid][6] = _:rz;
    pBuildLastDel[playerid][7] = 1;

    new slot = Build_SlotOf(dbid);
    if(slot != -1)
    {
        DestroyDynamicObject(gBuildObj[slot]);
        gBuildObj[slot] = gBuildObj[gBuildCount - 1];
        gBuildRow[slot] = gBuildRow[gBuildCount - 1];
        gBuildOwner[slot] = gBuildOwner[gBuildCount - 1];
        gBuildHouse[slot] = gBuildHouse[gBuildCount - 1];
        gBuildCount--;
    }

    format(gq, sizeof(gq), "DELETE FROM build_placed WHERE bp_id=%d", dbid);
    MySQL_updateQuery(gq);

    GameTextForPlayer(playerid, "~r~OBJECT REMOVED", 3000, 3);
    return 1;
}

CMD:whatobj(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new Float:range;

    if(sscanf(params, "F(8.0)", range)) range = 8.0;
    if(range < 1.0 || range > 100.0) return Error(playerid, "Between one and a hundred metres.");

    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new items[40];
    new n = Streamer_GetNearbyItems(px, py, pz, STREAMER_TYPE_OBJECT, items, sizeof(items),
        range, GetPlayerVirtualWorld(playerid));

    if(n < 1) return Error(playerid, "Nothing of the streamer's within that distance.");

    new list[1400], row[180], shown = 0;

    strcat(list, ""GREY_E"Model\tAway\tOwner\tRemove with\n");

    for(new k = 0; k < n && shown < 12; k++)
    {
        new o = items[k];
        new Float:ox, Float:oy, Float:oz;

        GetDynamicObjectPos(o, ox, oy, oz);

        new model = Streamer_GetIntData(STREAMER_TYPE_OBJECT, o, E_STREAMER_MODEL_ID);
        new Float:d = VectorSize(px - ox, py - oy, pz - oz);

        // Anything in the builder arrays came from /b, and /bremnear can take
        // it. Anything else was placed by a map, a filterscript or another
        // system, and no builder command will touch it.
        new bool:mine = false;

        for(new i = 0; i < gBuildCount; i++)
        {
            if(gBuildObj[i] != o) continue;

            mine = true;
            break;
        }

        format(row, sizeof(row), ""YELLOW_E"%d\t"WHITE_E"%.1fm\t%s\t%s\n",
            model, d,
            mine ? (""GREEN_E"builder") : (""RED_E"a map or a script"),
            mine ? (""WHITE_E"/bremnear") : (""GREY_E"not from in game"));

        strcat(list, row);
        shown++;
    }

    strcat(list, "\n"GREY_E"Green is yours to remove. Red lives in a .inc or a filterscript,\n");
    strcat(list, ""GREY_E"and comes back on every restart however it is deleted in game.");

    ShowPlayerDialog(playerid, 9714, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"What is around you", list, "OK", "");
    return 1;
}

CMD:bundo(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);
    if(pBuildLastDel[playerid][7] != 1) return GameTextForPlayer(playerid, "~y~NOTHING TO RESTORE", 4000, 3);

    new gq[300];
    new Float:ox = Float:pBuildLastDel[playerid][1];
    new Float:oy = Float:pBuildLastDel[playerid][2];
    new Float:oz = Float:pBuildLastDel[playerid][3];
    new Float:rx = Float:pBuildLastDel[playerid][4];
    new Float:ry = Float:pBuildLastDel[playerid][5];
    new Float:rz = Float:pBuildLastDel[playerid][6];
    new m = pBuildLastDel[playerid][0];

    new wd = GetPlayerVirtualWorld(playerid), it = GetPlayerInterior(playerid);

    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "INSERT INTO build_placed (reg_id,model,x,y,z,rx,ry,rz,world,interior,created) VALUES (%d,%d,%f,%f,%f,%f,%f,%f,%d,%d,%d)",
        pRegID[playerid], m, ox, oy, oz, rx, ry, rz, wd, it, gettime());
    mysql_query(g_SQL_handle, gq, true);

    new dbid = cache_insert_id();
    if(dbid < 1) return BuildErr(playerid, "The object could not be restored, try again!");

    gBuildRow[gBuildCount] = dbid;
    gBuildOwner[gBuildCount] = pRegID[playerid];
    gBuildHouse[gBuildCount] = 0;
    gBuildObj[gBuildCount] = CreateDynamicObject(m, ox, oy, oz, rx, ry, rz, wd, it, -1, 300.0);
    gBuildCount++;

    pBuildLastDel[playerid][7] = 0;
    GameTextForPlayer(playerid, "~g~OBJECT RESTORED", 3000, 3);
    return 1;
}

CMD:bdel(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);

    new mine = 0;
    for(new i = 0; i < gBuildCount; i++)
    {
        if(gBuildOwner[i] == pRegID[playerid]) mine++;
    }

    if(mine == 0) return GameTextForPlayer(playerid, "~y~YOU HAVE BUILT NOTHING", 4000, 3);

    new ask[300];
    format(ask, sizeof(ask),
        ""WHITE_E"This removes all "RED_E"%d"WHITE_E" objects you have built.\n\n"GREY_E"They are kept aside, so "WHITE_E"/brestore"GREY_E" can bring them back.", mine);

    ShowPlayerDialog(playerid, BUILD_WIPE_ASK, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "RED_E"Delete Everything",
        ask, "Delete", "Cancel");
    return 1;
}

// Everything the player built goes into the archive table first, then out of
// the live one. /brestore reads it back.
stock Build_WipeMine(playerid)
{
    new gq[300], gone = 0;

    // Only your own.
    for(new i = gBuildCount - 1; i >= 0; i--)
    {
        if(gBuildOwner[i] != pRegID[playerid]) continue;

        DestroyDynamicObject(gBuildObj[i]);
        gBuildObj[i] = gBuildObj[gBuildCount - 1];
        gBuildRow[i] = gBuildRow[gBuildCount - 1];
        gBuildOwner[i] = gBuildOwner[gBuildCount - 1];
        gBuildHouse[i] = gBuildHouse[gBuildCount - 1];
        gBuildCount--;
        gone++;
    }

    // Copied aside before it goes, so nothing is ever actually lost to this.
    format(gq, sizeof(gq),
        "INSERT INTO build_deleted (bp_id,reg_id,model,x,y,z,rx,ry,rz,world,interior,house_id,created,deleted_at) \
         SELECT bp_id,reg_id,model,x,y,z,rx,ry,rz,world,interior,house_id,created,%d FROM build_placed WHERE reg_id=%d",
        gettime(), pRegID[playerid]);
    MySQL_updateQuery(gq);

    format(gq, sizeof(gq), "DELETE FROM build_placed WHERE reg_id=%d", pRegID[playerid]);
    MySQL_updateQuery(gq);

    new t[80];
    format(t, sizeof(t), "~r~%d REMOVED ~w~/brestore", gone);
    GameTextForPlayer(playerid, t, 5000, 3);
    return 1;
}

// Puts back the last batch /bdel took away.
CMD:brestore(playerid)
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);
    if(pRegID[playerid] < 1) return BuildErr(playerid, "You must be logged in!");

    new gq[400], when = 0;

    format(gq, sizeof(gq), "SELECT MAX(deleted_at) AS w FROM build_deleted WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) when = cache_get_field_content_int(0, "w");

    if(when < 1) return GameTextForPlayer(playerid, "~y~NOTHING TO RESTORE", 4000, 3);

    // Back into the live table with their original ids, then out of the
    // archive, then loaded into the world without a restart.
    format(gq, sizeof(gq),
        "INSERT IGNORE INTO build_placed (bp_id,reg_id,model,x,y,z,rx,ry,rz,world,interior,house_id,created) \
         SELECT bp_id,reg_id,model,x,y,z,rx,ry,rz,world,interior,house_id,created FROM build_deleted \
         WHERE reg_id=%d AND deleted_at=%d", pRegID[playerid], when);
    MySQL_updateQuery(gq);

    format(gq, sizeof(gq), "SELECT bp_id,model,x,y,z,rx,ry,rz,world,interior,house_id FROM build_deleted WHERE reg_id=%d AND deleted_at=%d LIMIT 2000",
        pRegID[playerid], when);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows(), back = 0;

    for(new i = 0; i < rows && gBuildCount < sizeof(gBuildObj); i++)
    {
        new m = cache_get_field_content_int(i, "model");
        new Float:x = cache_get_field_content_float(i, "x");
        new Float:y = cache_get_field_content_float(i, "y");
        new Float:z = cache_get_field_content_float(i, "z");
        new Float:rx = cache_get_field_content_float(i, "rx");
        new Float:ry = cache_get_field_content_float(i, "ry");
        new Float:rz = cache_get_field_content_float(i, "rz");
        new wd = cache_get_field_content_int(i, "world");
        new it = cache_get_field_content_int(i, "interior");

        gBuildRow[gBuildCount] = cache_get_field_content_int(i, "bp_id");
        gBuildOwner[gBuildCount] = pRegID[playerid];
        gBuildHouse[gBuildCount] = cache_get_field_content_int(i, "house_id");
        // 120 metres is far enough to see a floor from across it and near
        // enough that the rest of the tower is not in the way.
        gBuildObj[gBuildCount] = CreateDynamicObject(m, x, y, z, rx, ry, rz, wd, it, -1, 120.0);
        gBuildCount++;
        back++;
    }

    format(gq, sizeof(gq), "DELETE FROM build_deleted WHERE reg_id=%d AND deleted_at=%d", pRegID[playerid], when);
    MySQL_updateQuery(gq);

    new t[64];
    format(t, sizeof(t), "~g~%d OBJECTS BACK", back);
    GameTextForPlayer(playerid, t, 4000, 3);
    return 1;
}

CMD:bcmds(playerid)
{
    // Fourteen lines, each with two colour codes of eight characters before a
    // word of its own. Seven hundred ran out one character into /addbuilder's
    // description -- it showed as "L" -- and took /rbuilder with it. strcat
    // says nothing when it fills up; it just stops.
    new s[1200];
    strcat(s, ""GREY_E"Build Commands:\n\n");
    strcat(s, ""YELLOW_E"/b /badd\t"WHITE_E"Pick an object and place it.\n");
    strcat(s, ""YELLOW_E"/bmove\t"WHITE_E"Aim at an object and click to move it.\n");
    strcat(s, ""YELLOW_E"/bcopy\t"WHITE_E"Aim at an object and click to copy it.\n");
    strcat(s, ""YELLOW_E"/brem\t"WHITE_E"Aim at an object and click to remove it.\n");
    strcat(s, ""YELLOW_E"/bremlist\t"WHITE_E"The same, chosen from a list.\n");
    strcat(s, ""YELLOW_E"/bremnear\t"WHITE_E"Remove the nearest one without asking.\n");
    strcat(s, ""YELLOW_E"/bundo\t"WHITE_E"Put the last removed one back.\n");
    strcat(s, ""YELLOW_E"/bdel\t"WHITE_E"Delete everything you have built.\n");
    strcat(s, ""YELLOW_E"/bauthorize\t"WHITE_E"Let a player move and remove your objects.\n");
    strcat(s, ""YELLOW_E"/brauthorize\t"WHITE_E"Take that back.\n");
    strcat(s, ""YELLOW_E"/brestore\t"WHITE_E"Put back what /bdel took away.\n");
    strcat(s, ""YELLOW_E"/addbuilder\t"WHITE_E"Let a player build in your zone.\n");
    strcat(s, ""YELLOW_E"/rbuilder\t"WHITE_E"Take that back.\n");
    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"Build", s, "Close", "");
    return 1;
}

// -----------------------------------------------------------------------------
//                              callback plumbing
// -----------------------------------------------------------------------------
stock Build_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid == BUILD_BLDLIST)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= pBldCount[playerid]) return 1;

        return BuilderTakeAway(playerid, pBldMap[playerid][listitem]);
    }

    if(dialogid == BUILD_MAIN)
    {
        if(!response) return 1;

        switch(listitem)
        {
            case 0: return cmd_badd(playerid);
            case 1: return cmd_bmove(playerid);
            case 2: return cmd_bcopy(playerid);
            case 3: return ShowBuildRemove(playerid);
            case 4: return cmd_bdel(playerid);
            case 5: return cmd_bundo(playerid);
        }
        return 1;
    }

    if(dialogid == BUILD_CATS)
    {
        // Back out of the categories into the menu that opened them.
        if(!response) return ShowBuildMenu(playerid);
        if(listitem < 0 || listitem >= pBuildCatN[playerid]) return 1;

        format(pBuildPick[playerid], 40, "%s", pBuildCat[playerid][listitem]);
        return ShowBuildPages(playerid);
    }

    if(dialogid == BUILD_PAGES)
    {
        if(!response) return ShowBuildCats(playerid);

        pBuildPage[playerid] = listitem;
        return ShowBuildModels(playerid);
    }

    if(dialogid == BUILD_WIPE_ASK)
    {
        if(response) Build_WipeMine(playerid);
        return 1;
    }

    if(dialogid == BUILD_MINE)
    {
        new pages = (pBuildMineN[playerid] + BUILD_MINE_PAGE - 1) / BUILD_MINE_PAGE;

        // Closing means closed. Nothing reopens behind it.
        if(!response) return 1;

        new from = pBuildMinePage[playerid] * BUILD_MINE_PAGE;
        new rows = pBuildMineN[playerid] - from;
        if(rows > BUILD_MINE_PAGE) rows = BUILD_MINE_PAGE;

        // The row under the last object is the page turn, when there is one.
        if(pages > 1 && listitem == rows)
            return ShowBuildRemove(playerid, pBuildMinePage[playerid] + 1);

        // The row shown is counted from the top of the page.
        new pick = from + listitem;
        if(pick < 0 || pick >= pBuildMineN[playerid]) return 1;

        Build_Remove(playerid, pBuildMine[playerid][pick]);

        // Straight back to a fresh list, since clearing up is rarely one object.
        pBuildMineN[playerid] = 0;
        return ShowBuildRemove(playerid, pBuildMinePage[playerid]);
    }

    return 0;
}

stock Build_OnModelSelect(playerid, extraid, modelid)
{
    if(extraid != BUILD_MENU) return 0;
    Build_Place(playerid, modelid);
    return 1;
}

stock Build_OnEdit(playerid, objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    if(pBuildEditing[playerid] == 0 || objectid != pBuildEditing[playerid]) return 0;

    // 1 is the tick, 0 the cross; either way the object stays where it is now.
    if(response == EDIT_RESPONSE_FINAL || response == EDIT_RESPONSE_CANCEL)
    {
        new dbid = pBuildDbId[playerid], bool:indoors = false;
        new Float:ox = x, Float:oy = y, Float:oz = z;
        new Float:orx = rx, Float:ory = ry, Float:orz = rz;

        // Where the server last agreed this object should be -- not where the
        // player picked it up from, which only his own client knows.
        if(dbid > 0)
        {
            new gq[180];

            format(gq, sizeof(gq),
                "SELECT x,y,z,rx,ry,rz,house_id FROM build_placed WHERE bp_id=%d", dbid);
            mysql_query(g_SQL_handle, gq, true);

            if(cache_num_rows() > 0)
            {
                indoors = (cache_get_field_content_int(0, "house_id") > 0);

                ox  = cache_get_field_content_float(0, "x");
                oy  = cache_get_field_content_float(0, "y");
                oz  = cache_get_field_content_float(0, "z");
                orx = cache_get_field_content_float(0, "rx");
                ory = cache_get_field_content_float(0, "ry");
                orz = cache_get_field_content_float(0, "rz");
            }
        }

        // The same question the placing code asks, asked again about where it
        // has been dragged to. Without this an object could be put down
        // legally and then pulled anywhere at all -- the water, another man's
        // zone, the other side of the map.
        if(!indoors && !Build_AllowedAt(playerid, x, y))
        {
            SetDynamicObjectPos(objectid, ox, oy, oz);
            SetDynamicObjectRot(objectid, orx, ory, orz);

            pBuildEditing[playerid] = 0;
            pBuildDbId[playerid] = 0;

            return GameTextForPlayer(playerid, "~y~NOT YOUR GROUND~n~~w~the object went back", 5000, 3);
        }

        SetDynamicObjectPos(objectid, x, y, z);
        SetDynamicObjectRot(objectid, rx, ry, rz);
        Build_SavePos(playerid, x, y, z, rx, ry, rz);

        pBuildEditing[playerid] = 0;
        pBuildDbId[playerid] = 0;

        GameTextForPlayer(playerid, "~g~SAVED", 2500, 3);
    }
    return 1;
}

stock Build_OnConnect(playerid)
{
    pBuildAct[playerid] = 0;
    pBuildHouse[playerid] = 0;
    pBuildEditing[playerid] = 0;
    pBuildDbId[playerid] = 0;
    pBuildCatN[playerid] = 0;
    pBuildMineN[playerid] = 0;
    pBuildLastDel[playerid][7] = 0;
    return 1;
}

CMD:bwhat(playerid, params[])
{
    new Float:range = 12.0;

    if(!sscanf(params, "f", range))
    {
        if(range < 1.0) range = 1.0;
        if(range > 60.0) range = 60.0;
    }
    else range = 12.0;

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    new items[64], n = NearbyObjects(playerid, px, py, pz, range, items, sizeof(items));

    if(n <= 0) return GameTextForPlayer(playerid, "~y~NOTHING AROUND YOU", 3000, 3);

    new model[64], Float:dist[64], count = 0;

    for(new i = 0; i < n; i++)
    {
        new Float:ox, Float:oy, Float:oz;

        if(!IsValidDynamicObject(items[i])) continue;

        GetDynamicObjectPos(items[i], ox, oy, oz);

        model[count] = Streamer_GetIntData(STREAMER_TYPE_OBJECT, items[i], E_STREAMER_MODEL_ID);
        dist[count] = VectorSize(px - ox, py - oy, pz - oz);
        count++;
    }

    if(!count) return GameTextForPlayer(playerid, "~y~NOTHING AROUND YOU", 3000, 3);

    // Nearest first, and only as many as fit on a screen.
    for(new i = 1; i < count; i++)
    {
        new m = model[i];
        new Float:d = dist[i], j = i - 1;

        while(j >= 0 && dist[j] > d)
        {
            model[j + 1] = model[j];
            dist[j + 1] = dist[j];
            j--;
        }

        model[j + 1] = m;
        dist[j + 1] = d;
    }

    new shown = 0, seen[16], s[1200], row[140], gq[400], names[16][40];

    for(new i = 0; i < count && shown < 12; i++)
    {
        new dup = 0;
        for(new k = 0; k < shown; k++) if(seen[k] == model[i]) { dup = 1; break; }
        if(dup) continue;

        seen[shown] = model[i];
        names[shown][0] = EOS;
        dist[shown] = dist[i];
        shown++;
    }

    // One query for the lot, so a crowded corner is still one round trip.
    format(gq, sizeof(gq), "SELECT model,name FROM build_objects WHERE model IN (%d", seen[0]);
    for(new i = 1; i < shown; i++)
    {
        new bit[10];
        format(bit, sizeof(bit), ",%d", seen[i]);
        strcat(gq, bit);
    }
    strcat(gq, ")");

    mysql_query(g_SQL_handle, gq, true);

    for(new r = 0, rows = cache_num_rows(); r < rows; r++)
    {
        new m = cache_get_field_content_int(r, "model"), nm[40];
        cache_get_field_content(r, "name", nm, g_SQL_handle, sizeof(nm));

        for(new i = 0; i < shown; i++) if(seen[i] == m) format(names[i], 40, "%s", nm);
    }

    strcat(s, ""GREY_E"Model\tName\tDistance\n");

    for(new i = 0; i < shown; i++)
    {
        format(row, sizeof(row), ""YELLOW_E"%d\t"WHITE_E"%s\t"GREY_E"%.1fm\n",
            seen[i], isnull(names[i]) ? ("-") : (names[i]), dist[i]);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, HOUSEMENU-1, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"What is around you", s, "Close", "");
}

CMD:bmat(playerid, params[])
{
    new Float:range = 8.0;

    if(sscanf(params, "f", range)) range = 8.0;

    if(range < 1.0) range = 1.0;
    if(range > 40.0) range = 40.0;

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    new items[48], n = NearbyObjects(playerid, px, py, pz, range, items, sizeof(items));

    if(n <= 0) return GameTextForPlayer(playerid, "~y~NOTHING AROUND YOU", 3000, 3);

    // The closest one, since this is about the thing you are standing at.
    new best = -1;
    new Float:bestd = 99999.0;

    for(new i = 0; i < n; i++)
    {
        new Float:ox, Float:oy, Float:oz;

        if(!IsValidDynamicObject(items[i])) continue;

        GetDynamicObjectPos(items[i], ox, oy, oz);

        new Float:d = VectorSize(px - ox, py - oy, pz - oz);
        if(d >= bestd) continue;

        bestd = d;
        best = items[i];
    }

    if(best == -1) return GameTextForPlayer(playerid, "~y~NOTHING AROUND YOU", 3000, 3);

    new model = Streamer_GetIntData(STREAMER_TYPE_OBJECT, best, E_STREAMER_MODEL_ID);
    new s[1300], row[220], found = 0;

    format(s, sizeof(s), "{F6F6F6}Model "YELLOW_E"%d"WHITE_E", "GREY_E"%.1fm away\n\n", model, bestd);

    for(new i = 0; i < 4; i++)
    {
        new mid, txd[32], tex[32], colour;

        if(GetDynamicObjectMaterial(best, i, mid, txd, tex, colour, sizeof(txd), sizeof(tex)) != 1) continue;
        if(mid == 0 && isnull(txd)) continue;

        format(row, sizeof(row), ""WHITE_E"slot %d\t"YELLOW_E"%d "GREY_E"%s / %s\n"GREY_E"colour 0x%08x\n\n",
            i, mid, txd, tex, colour);

        strcat(s, row);
        found++;
    }

    if(!found) strcat(s, ""GREY_E"No material was put on it -- what you see is the model's own texture.");
    else strcat(s, ""GREY_E"SetDynamicObjectMaterial(obj, slot, model, \"txd\", \"texture\", colour);");

    return ShowPlayerDialog(playerid, HOUSEMENU-1, DIALOG_STYLE_MSGBOX,
        ""ORANGE_E"server: "WHITE_E"What it is made of", s, "Close", "");
}

// The colours worth having a word for. Anything else is 0xAARRGGBB typed out,
// and the alpha has to be there or the face comes out invisible.
stock Build_Colour(const name[])
{
    if(!strcmp(name, "red", true))      return 0xFFFF0000;
    if(!strcmp(name, "yellow", true))   return 0xFFFFFF00;
    if(!strcmp(name, "orange", true))   return 0xFFFF8000;
    if(!strcmp(name, "green", true))    return 0xFF00C000;
    if(!strcmp(name, "blue", true))     return 0xFF0060FF;
    if(!strcmp(name, "purple", true))   return 0xFF8000FF;
    if(!strcmp(name, "pink", true))     return 0xFFFF40A0;
    if(!strcmp(name, "white", true))    return 0xFFFFFFFF;
    if(!strcmp(name, "black", true))    return 0xFF101010;
    if(!strcmp(name, "grey", true))     return 0xFF808080;
    if(!strcmp(name, "gold", true))     return 0xFFD4AF37;

    return 0;
}

// Paint the nearest thing you have built. /bcolor none takes the paint off.
CMD:bcolor(playerid, params[]) return cmd_bcolour(playerid, params);
CMD:bcolour(playerid, params[])
{
    if(!BuildAllowed(playerid)) return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);

    new what[24];

    if(sscanf(params, "s[24]", what))
        return Usage(playerid, "/bcolor <red yellow orange green blue purple pink white black grey gold | 0xAARRGGBB | none>");

    new col = Build_Colour(what);

    if(!col && strcmp(what, "none", true))
    {
        col = strval(what);

        // Typed as hex, which strval will not read.
        if(!col && (what[0] == '0' && (what[1] == 'x' || what[1] == 'X')))
        {
            for(new i = 2; what[i]; i++)
            {
                new d = -1;

                if(what[i] >= '0' && what[i] <= '9') d = what[i] - '0';
                else if(what[i] >= 'a' && what[i] <= 'f') d = what[i] - 'a' + 10;
                else if(what[i] >= 'A' && what[i] <= 'F') d = what[i] - 'A' + 10;
                else break;

                col = (col << 4) | d;
            }
        }

        if(!col) return Error(playerid, "That is not a colour I know. /bcolor on its own lists them.");
    }

    new dbid, obj = Build_Nearest(playerid, dbid);
    if(obj == -1) return GameTextForPlayer(playerid, "~y~NO OBJECT NEAR YOU", 4000, 3);

    if(col) SetDynamicObjectMaterial(obj, 0, -1, "none", "none", col);
    else SetDynamicObjectMaterial(obj, 0, -1, "none", "none", 0);

    new gq[110];
    format(gq, sizeof(gq), "UPDATE build_placed SET colour=%d WHERE bp_id=%d", col, dbid);
    MySQL_updateQuery(gq);

    new t[170];

    if(col) format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Painted. "GREY_E"It stays painted through restarts.");
    else format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Paint off. "GREY_E"It comes back plain on the next restart.");

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
