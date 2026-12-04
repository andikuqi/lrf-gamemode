// =============================================================================
//                          HOUSE - music and building
// =============================================================================
// Everything that happens inside somebody's own front door. The building side
// borrows the whole /b flow rather than growing a second one: the only things
// that differ are which categories are offered, where the object is allowed to
// land, and how many of them a tier is allowed.
//
// Included late in main.inc, so the server's `dot` bullet and the Usage() macro
// are not used here -- both carry a raw non-ASCII byte that sends the compiler
// into a literal table runaway from this position in the chain.

#define HOUSE_MUSIC_MAX 96

// How many objects a house may hold, by VIP tier. Somebody with no tier still
// gets enough to furnish a room.
stock HouseObjectCap(tier)
{
    switch(tier)
    {
        case 1: return 25;
        case 2: return 50;
        case 3: return 80;
        case 4: return 120;
        case 5: return 200;
    }
    return 10;
}

new gHouseMusic[MAX_HOUSES][HOUSE_MUSIC_MAX];

stock HouseErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

// The house being stood in, whoever owns it.
stock HouseHere(playerid)
{
    if(IsInHouse{playerid} == 0) return -1;
    return GetPVarInt(playerid, "LastHouseCP");
}

// Owner, or somebody the owner let in to build.
stock bool:HouseMayBuild(playerid, h)
{
    new q[200];

    if(h < 0 || pRegID[playerid] < 1) return false;
    if(hInfo[h][HouseOwner] == pRegID[playerid]) return true;
    if(pAdmin[playerid] >= VZ_STAFF_LEVEL) return true;

    format(q, sizeof(q), "SELECT reg_id FROM house_builders WHERE house_id=%d AND reg_id=%d",
        hInfo[h][HouseID], pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);
    return (cache_num_rows() > 0);
}

// -----------------------------------------------------------------------------
//                                  music
// -----------------------------------------------------------------------------
stock HouseMusicToAll(h, url[])
{
    foreach(new ii : Player)
    {
        if(HouseHere(ii) != h) continue;

        if(isnull(url))
        {
            DeletePVar(ii, "HouseMusicOn");
            StopAudioStreamForPlayer(ii);
        }
        else
        {
            SetPVarInt(ii, "HouseMusicOn", 1);
            PlayAudioStreamForPlayer(ii, url);
        }
    }
    return 1;
}

CMD:hmusic(playerid, params[])
{
    new h = HouseHere(playerid);

    if(h < 0) return HouseErr(playerid, "You are not inside a house!");
    if(hInfo[h][HouseOwner] != pRegID[playerid]) return HouseErr(playerid, "This is not your house!");

    // On screen rather than in chat, so a bare command is not mistaken for
    // something said to everyone.
    if(isnull(params)) return GameTextForPlayer(playerid, "~b~/hmusic ~w~URL", 5000, 3);
    if(strlen(params) > 120) return GameTextForPlayer(playerid, "~y~THAT LINK IS TOO LONG", 4000, 3);

    format(gHouseMusic[h], HOUSE_MUSIC_MAX, "%s", params);
    HouseMusicToAll(h, gHouseMusic[h]);

    new line[200];
    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"Playing in this house: "WHITE_E"%s", params);
    return SendClientMessage(playerid, -1, line);
}

CMD:hsmusic(playerid)
{
    new h = HouseHere(playerid);

    if(h < 0) return HouseErr(playerid, "You are not inside a house!");
    if(hInfo[h][HouseOwner] != pRegID[playerid]) return HouseErr(playerid, "This is not your house!");
    if(isnull(gHouseMusic[h])) return GameTextForPlayer(playerid, "~y~NOTHING IS PLAYING", 4000, 3);

    HouseMusicToAll(h, "");
    gHouseMusic[h][0] = EOS;

    return GameTextForPlayer(playerid, "~r~MUSIC STOPPED", 3000, 3);
}

// Walking in picks up whatever is playing; walking out stops it.
stock HouseMusic_OnEnter(playerid, h)
{
    if(h < 0 || isnull(gHouseMusic[h])) return 0;

    SetPVarInt(playerid, "HouseMusicOn", 1);
    PlayAudioStreamForPlayer(playerid, gHouseMusic[h]);
    return 1;
}

stock HouseMusic_OnLeave(playerid)
{
    if(GetPVarInt(playerid, "HouseMusicOn") != 1) return 0;

    DeletePVar(playerid, "HouseMusicOn");
    StopAudioStreamForPlayer(playerid);
    return 1;
}

// -----------------------------------------------------------------------------
//                                 building
// -----------------------------------------------------------------------------
CMD:hbuild(playerid)
{
    new h = HouseHere(playerid);

    if(h < 0) return HouseErr(playerid, "You are not inside a house!");
    if(!HouseMayBuild(playerid, h)) return HouseErr(playerid, "You are not allowed to build in this house!");

    // Tells the shared /b flow to offer indoor categories and to file what is
    // placed against this house rather than against a map zone.
    pBuildHouse[playerid] = h + 1;
    return ShowBuildCats(playerid);
}

CMD:haddbuilder(playerid, params[])
{
    new target, h = HouseHere(playerid);

    if(sscanf(params, "u", target)) return GameTextForPlayer(playerid, "~y~/haddbuilder ~w~ID", 5000, 3);

    if(h < 0) return HouseErr(playerid, "You are not inside a house!");
    if(hInfo[h][HouseOwner] != pRegID[playerid]) return HouseErr(playerid, "This is not your house!");
    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(target == playerid) return GameTextForPlayer(playerid, "~y~IT IS ALREADY YOUR HOUSE", 4000, 3);
    if(pRegID[target] < 1) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT REGISTERED", 4000, 3);

    new q[220], line[200];

    format(q, sizeof(q), "REPLACE INTO house_builders (house_id,reg_id,added_at) VALUES (%d,%d,%d)",
        hInfo[h][HouseID], pRegID[target], gettime());
    MySQL_updateQuery(q);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"can now build in your house.", pName[target], target);
    SendClientMessage(playerid, -1, line);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"let you build in their house.", pName[playerid], playerid);
    SendClientMessage(target, -1, line);

    return GameTextForPlayer(playerid, "~g~BUILDER ADDED", 3000, 3);
}

#define HOUSE_BLDLIST       8877    // who may build in this house
#define HOUSE_MAX_BLD       40

new pHBldMap[MAX_PLAYERS][HOUSE_MAX_BLD];
new pHBldCount[MAX_PLAYERS];

// Same idea as the zone list next door: rights are held against the account,
// so the list has to come out of the table and not out of who is online.
stock ShowHouseBuilders(playerid)
{
    new h = HouseHere(playerid);

    if(h < 0) return HouseErr(playerid, "You are not inside a house!");
    if(hInfo[h][HouseOwner] != pRegID[playerid]) return HouseErr(playerid, "This is not your house!");

    new gq[240], s[1400], row[100], n = 0;

    format(gq, sizeof(gq),
        "SELECT b.reg_id AS rid, p.name AS nm FROM house_builders b \
        LEFT JOIN players p ON p.reg_id = b.reg_id WHERE b.house_id = %d", hInfo[h][HouseID]);

    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows && n < HOUSE_MAX_BLD; i++)
    {
        new nm[MAX_PLAYER_NAME];

        cache_get_field_content(i, "nm", nm, g_SQL_handle, sizeof(nm));

        if(isnull(nm)) format(nm, sizeof(nm), "(deleted account)");

        pHBldMap[playerid][n] = cache_get_field_content_int(i, "rid");

        format(row, sizeof(row), ""WHITE_E"%s\n", nm);
        strcat(s, row);

        n++;
    }

    pHBldCount[playerid] = n;

    if(n == 0) return HouseErr(playerid, "Nobody else builds in this house.");

    return ShowPlayerDialog(playerid, HOUSE_BLDLIST, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"Builders in this house", s, "Remove", "Cancel");
}

stock HouseBuilderTakeAway(playerid, regid)
{
    new h = HouseHere(playerid), gq[180], nm[MAX_PLAYER_NAME], line[190];

    if(h < 0) return 0;
    if(hInfo[h][HouseOwner] != pRegID[playerid]) return 0;

    BuildRegName(regid, nm, sizeof(nm));

    format(gq, sizeof(gq), "DELETE FROM house_builders WHERE house_id=%d AND reg_id=%d",
        hInfo[h][HouseID], regid);
    MySQL_updateQuery(gq);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s "LB_E"can no longer build in your house.", nm);
    SendClientMessage(playerid, -1, line);

    foreach(new i : Player)
    {
        if(pRegID[i] != regid) continue;

        SendClientMessage(i, -1, ""SERVER_INITIALS" "LB_E"You can no longer build in that house.");
    }

    GameTextForPlayer(playerid, "~r~BUILDER REMOVED", 3000, 3);
    return 1;
}

stock H2_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid != HOUSE_BLDLIST) return 0;

    if(!response) return 1;
    if(listitem < 0 || listitem >= pHBldCount[playerid]) return 1;

    return HouseBuilderTakeAway(playerid, pHBldMap[playerid][listitem]);
}

CMD:hrbuilder(playerid, params[])
{
    new target, h = HouseHere(playerid);

    if(sscanf(params, "u", target)) return ShowHouseBuilders(playerid);

    if(h < 0) return HouseErr(playerid, "You are not inside a house!");
    if(hInfo[h][HouseOwner] != pRegID[playerid]) return HouseErr(playerid, "This is not your house!");
    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(pRegID[target] < 1) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT REGISTERED", 4000, 3);

    new q[200], line[200];

    format(q, sizeof(q), "DELETE FROM house_builders WHERE house_id=%d AND reg_id=%d",
        hInfo[h][HouseID], pRegID[target]);
    MySQL_updateQuery(q);

    // What they already built stays; only the right to add more goes.
    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%s"WHITE_E"(%d) "LB_E"can no longer build in your house.", pName[target], target);
    SendClientMessage(playerid, -1, line);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"You can no longer build in that house.");
    SendClientMessage(target, -1, line);

    return GameTextForPlayer(playerid, "~r~BUILDER REMOVED", 3000, 3);
}

// -----------------------------------------------------------------------------
//                          where am I standing
// -----------------------------------------------------------------------------
CMD:here(playerid)
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return HouseErr(playerid, "You are not authorized to use this command!");

    new Float:x, Float:y, Float:z, Float:a, line[240];

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    format(line, sizeof(line), "[HERE] %s | %.4f, %.4f, %.4f | angle %.4f | interior %d | world %d",
        pName[playerid], x, y, z, a, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid));
    print(line);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"%.4f, %.4f, %.4f  "GREY_E"angle "WHITE_E"%.2f  "GREY_E"int "WHITE_E"%d  "GREY_E"world "WHITE_E"%d",
        x, y, z, a, GetPlayerInterior(playerid), GetPlayerVirtualWorld(playerid));
    SendClientMessage(playerid, -1, line);

    return GameTextForPlayer(playerid, "~g~POSITION LOGGED", 2500, 3);
}

// -----------------------------------------------------------------------------
//                          placing the tower flats
// -----------------------------------------------------------------------------
// Both of these take the caller's position and write it to every Tower Office
// interior at once, keeping each floor's own height. The change lands in the
// database and in memory together, so it is live immediately.

stock TowerMove(playerid, bool:exitpoint)
{
    new q[300], Float:x, Float:y, Float:z, Float:a, n = 0;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    if(exitpoint)
        format(q, sizeof(q), "UPDATE interiors SET cpx=%f,cpy=%f WHERE int_name LIKE 'Tower Office%%'", x, y);
    else
        format(q, sizeof(q), "UPDATE interiors SET intx=%f,inty=%f,inta=%f WHERE int_name LIKE 'Tower Office%%'", x, y, a);

    MySQL_updateQuery(q);

    // The loaded copy has to follow, or nothing changes until the next restart.
    for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
    {
        if(strfind(hIntInfo[i][IntName], "Tower Office", true) != 0) continue;

        if(exitpoint)
        {
            hIntInfo[i][IntCPX] = x;
            hIntInfo[i][IntCPY] = y;
        }
        else
        {
            hIntInfo[i][IntSpawnX] = x;
            hIntInfo[i][IntSpawnY] = y;
            hIntInfo[i][IntSpawnAngle] = a;
        }
        n++;
    }
    return n;
}

CMD:towerspawn(playerid)
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return HouseErr(playerid, "You are not authorized to use this command!");

    new n = TowerMove(playerid, false), t[80];

    format(t, sizeof(t), "~g~SPAWN MOVED ~w~%d FLOORS", n);
    return GameTextForPlayer(playerid, t, 4000, 3);
}

CMD:towerexit(playerid)
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return HouseErr(playerid, "You are not authorized to use this command!");

    new n = TowerMove(playerid, true), t[80];

    format(t, sizeof(t), "~g~EXIT MOVED ~w~%d FLOORS", n);
    return GameTextForPlayer(playerid, t, 4000, 3);
}

// -----------------------------------------------------------------------------
//                          the terrace door
// -----------------------------------------------------------------------------
// Two markers of the kind San Andreas uses for its own doorways: one inside
// floor 21, one out on the terrace. Walking into either one puts the player at
// the other. Both ends are placed by standing where they belong, the same way
// the tower spawn and exit are set, because only somebody standing there knows
// where the door should be.

#define TERRACE_PICKUP      19607   // EnExMarker4-4, the blue cone

// GetPlayerPos answers with the middle of the player, about a metre off the
// floor, so a marker drawn at that height hangs in the air. The cone comes
// down by that much; the place it sends you to keeps the real height.
#define TERRACE_DROP        1.0

new gTerraceModel = TERRACE_PICKUP;

#define TERRACE_MAX         4       // how many towers can have one

new Float:gTerraceIn[TERRACE_MAX][4];       // x, y, z, angle
new Float:gTerraceOut[TERRACE_MAX][4];
new gTerraceWorld[TERRACE_MAX];
new gTerraceInterior[TERRACE_MAX];
new gTerracePickIn[TERRACE_MAX];
new gTerracePickOut[TERRACE_MAX];

stock Terrace_Destroy(t)
{
    if(gTerracePickIn[t] != -1) DestroyDynamicPickup(gTerracePickIn[t]);
    if(gTerracePickOut[t] != -1) DestroyDynamicPickup(gTerracePickOut[t]);
    gTerracePickIn[t] = -1;
    gTerracePickOut[t] = -1;
    return 1;
}

stock Terrace_Build(t)
{
    Terrace_Destroy(t);

    // A pair with nothing set is a pair with nothing to show.
    if(gTerraceIn[t][0] == 0.0 && gTerraceIn[t][1] == 0.0) return 0;
    if(gTerraceOut[t][0] == 0.0 && gTerraceOut[t][1] == 0.0) return 0;

    gTerracePickIn[t] = CreateDynamicPickup(gTerraceModel, 23,
        gTerraceIn[t][0], gTerraceIn[t][1], gTerraceIn[t][2] - TERRACE_DROP, gTerraceWorld[t], gTerraceInterior[t]);

    gTerracePickOut[t] = CreateDynamicPickup(gTerraceModel, 23,
        gTerraceOut[t][0], gTerraceOut[t][1], gTerraceOut[t][2] - TERRACE_DROP, gTerraceWorld[t], gTerraceInterior[t]);

    return 1;
}

stock Terrace_BuildAll()
{
    for(new t = 0; t < TERRACE_MAX; t++) Terrace_Build(t);
    return 1;
}

stock Terrace_Load()
{
    new q[160];

    for(new t = 0; t < TERRACE_MAX; t++)
    {
        gTerracePickIn[t] = -1;
        gTerracePickOut[t] = -1;

        // Each pair is its own row, made the first time it is looked for.
        format(q, sizeof(q), "INSERT IGNORE INTO tower_terrace (id) VALUES (%d)", t + 1);
        mysql_query(g_SQL_handle, q, false);

        format(q, sizeof(q), "SELECT * FROM tower_terrace WHERE id=%d", t + 1);
        mysql_query(g_SQL_handle, q, true);
        if(!cache_num_rows()) continue;

        gTerraceIn[t][0] = cache_get_field_content_float(0, "inx");
        gTerraceIn[t][1] = cache_get_field_content_float(0, "iny");
        gTerraceIn[t][2] = cache_get_field_content_float(0, "inz");
        gTerraceIn[t][3] = cache_get_field_content_float(0, "ina");

        gTerraceOut[t][0] = cache_get_field_content_float(0, "outx");
        gTerraceOut[t][1] = cache_get_field_content_float(0, "outy");
        gTerraceOut[t][2] = cache_get_field_content_float(0, "outz");
        gTerraceOut[t][3] = cache_get_field_content_float(0, "outa");

        gTerraceWorld[t] = cache_get_field_content_int(0, "world");
        gTerraceInterior[t] = cache_get_field_content_int(0, "interior");
    }

    return Terrace_BuildAll();
}

stock Terrace_Set(playerid, t, bool:outside)
{
    new q[300], Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // Both ends share a world and an interior: they are two doors of one room.
    gTerraceWorld[t] = GetPlayerVirtualWorld(playerid);
    gTerraceInterior[t] = GetPlayerInterior(playerid);

    if(outside)
    {
        gTerraceOut[t][0] = x; gTerraceOut[t][1] = y; gTerraceOut[t][2] = z; gTerraceOut[t][3] = a;
        format(q, sizeof(q), "UPDATE tower_terrace SET outx=%f,outy=%f,outz=%f,outa=%f,world=%d,interior=%d WHERE id=%d",
            x, y, z, a, gTerraceWorld[t], gTerraceInterior[t], t + 1);
    }
    else
    {
        gTerraceIn[t][0] = x; gTerraceIn[t][1] = y; gTerraceIn[t][2] = z; gTerraceIn[t][3] = a;
        format(q, sizeof(q), "UPDATE tower_terrace SET inx=%f,iny=%f,inz=%f,ina=%f,world=%d,interior=%d WHERE id=%d",
            x, y, z, a, gTerraceWorld[t], gTerraceInterior[t], t + 1);
    }

    MySQL_updateQuery(q);
    return Terrace_Build(t);
}

// Which pair a command means. Nothing given is the first, as it always was.
stock Terrace_Pick(const params[])
{
    new n;
    if(sscanf(params, "D(1)", n)) n = 1;
    if(n < 1 || n > TERRACE_MAX) return -1;
    return n - 1;
}

CMD:terracein(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return HouseErr(playerid, "You are not authorized to use this command!");

    new t = Terrace_Pick(params);
    if(t == -1) return HouseErr(playerid, "There are only four terrace doors.");

    new msg[64];
    Terrace_Set(playerid, t, false);
    format(msg, sizeof(msg), "~g~INSIDE DOOR ~w~%d ~g~SET", t + 1);
    return GameTextForPlayer(playerid, msg, 4000, 3);
}

CMD:terraceout(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return HouseErr(playerid, "You are not authorized to use this command!");

    new t = Terrace_Pick(params);
    if(t == -1) return HouseErr(playerid, "There are only four terrace doors.");

    new msg[64];
    Terrace_Set(playerid, t, true);
    format(msg, sizeof(msg), "~g~TERRACE DOOR ~w~%d ~g~SET", t + 1);
    return GameTextForPlayer(playerid, msg, 4000, 3);
}

// Named for the tower they belong to, since that is how anybody thinks of them.
CMD:terrace2in(playerid) return cmd_terracein(playerid, "2");
CMD:terrace2out(playerid) return cmd_terraceout(playerid, "2");
CMD:terrace3in(playerid) return cmd_terracein(playerid, "3");
CMD:terrace3out(playerid) return cmd_terraceout(playerid, "3");
CMD:terrace4in(playerid) return cmd_terracein(playerid, "4");
CMD:terrace4out(playerid) return cmd_terraceout(playerid, "4");

// Called from the pickup callback. Returns 1 when it was one of ours.
stock Terrace_OnPickup(playerid, pickupid)
{
    for(new t = 0; t < TERRACE_MAX; t++)
    {
        if(pickupid == gTerracePickIn[t])
        {
            GameTextForPlayer(playerid, "~y~Type ~b~/enter ~y~to go terrace", 3000, 3);
            return 1;
        }

        if(pickupid == gTerracePickOut[t])
        {
            GameTextForPlayer(playerid, "~y~Type ~b~/enter ~y~to go rooftop", 3000, 3);
            return 1;
        }
    }
    return 0;
}

// Which end of which pair the player is standing at. Returns the pair in t and
// 1 for the inside end, 2 for the terrace end, or 0 for neither.
stock Terrace_EndAt(playerid, &t)
{
    for(t = 0; t < TERRACE_MAX; t++)
    {
        if(gTerracePickIn[t] == -1 || gTerracePickOut[t] == -1) continue;
        if(GetPlayerVirtualWorld(playerid) != gTerraceWorld[t]) continue;
        if(GetPlayerInterior(playerid) != gTerraceInterior[t]) continue;

        if(IsPlayerInRangeOfPoint(playerid, 2.5, gTerraceIn[t][0], gTerraceIn[t][1], gTerraceIn[t][2])) return 1;
        if(IsPlayerInRangeOfPoint(playerid, 2.5, gTerraceOut[t][0], gTerraceOut[t][1], gTerraceOut[t][2])) return 2;
    }

    t = -1;
    return 0;
}

// Returns 1 when it handled the command, so /enter can go on doing whatever
// else it did before this door existed.
public Terrace_OnEnter(playerid)
{
    new t;

    switch(Terrace_EndAt(playerid, t))
    {
        case 1:
        {
            SetPlayerPos(playerid, gTerraceOut[t][0], gTerraceOut[t][1], gTerraceOut[t][2]);
            SetPlayerFacingAngle(playerid, gTerraceOut[t][3]);
            SetCameraBehindPlayer(playerid);
            GameTextForPlayer(playerid, "~b~TERRACE", 2500, 3);
            return 1;
        }
        case 2:
        {
            SetPlayerPos(playerid, gTerraceIn[t][0], gTerraceIn[t][1], gTerraceIn[t][2]);
            SetPlayerFacingAngle(playerid, gTerraceIn[t][3]);
            SetCameraBehindPlayer(playerid);
            GameTextForPlayer(playerid, "~b~ROOFTOP", 2500, 3);
            return 1;
        }
    }
    return 0;
}

// Wipes both ends of one pair so they can be put somewhere else. The markers
// come down with them, rather than hanging in the air pointing at nothing.
CMD:terraceclear(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return HouseErr(playerid, "You are not authorized to use this command!");

    new t = Terrace_Pick(params);
    if(t == -1) return HouseErr(playerid, "There are only four terrace doors.");

    new q[220];
    format(q, sizeof(q), "UPDATE tower_terrace SET inx=0,iny=0,inz=0,ina=0,outx=0,outy=0,outz=0,outa=0,world=0,interior=0 WHERE id=%d", t + 1);
    MySQL_updateQuery(q);

    for(new i = 0; i < 4; i++)
    {
        gTerraceIn[t][i] = 0.0;
        gTerraceOut[t][i] = 0.0;
    }
    gTerraceWorld[t] = 0;
    gTerraceInterior[t] = 0;

    Terrace_Destroy(t);

    new msg[64];
    format(msg, sizeof(msg), "~r~TERRACE DOOR ~w~%d ~r~CLEARED", t + 1);
    return GameTextForPlayer(playerid, msg, 4000, 3);
}

CMD:terracemodel(playerid, params[])
{
    if(pAdmin[playerid] < VZ_STAFF_LEVEL)
        return HouseErr(playerid, "You are not authorized to use this command!");

    new model, t[80];

    if(sscanf(params, "d", model))
        return HouseErr(playerid, "Write a pickup model. 19130 to 19135 are the coloured arrows.");

    // One model for all of them; a door is a door whichever tower it is in.
    gTerraceModel = model;
    Terrace_BuildAll();

    format(t, sizeof(t), "~g~MARKER MODEL ~w~%d", model);
    return GameTextForPlayer(playerid, t, 4000, 3);
}
