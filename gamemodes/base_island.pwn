// =============================================================================
//                          VIP Islands
// =============================================================================
// Flat green land out in the sea, a numbered plot each, and a VIP takes one and
// builds on it. It is the answer to the problem every zone on the mainland has:
// somebody else's fence is always the next thing along. Out here the nearest
// neighbour is a hundred and twenty five metres of water away and nothing you
// put down is in anybody's view but your own.
//
// The land is object 19529, Plane125x125Grass1 -- one of a family SA-MP added
// under the name "Modular Island (grass, sand, concrete and roads)", drawn at
// 599 metres. It is exactly a hundred and twenty five metres square and flat,
// which is what makes the grid below work out to whole numbers.
//
// The plots are made once, on the first load, and live in the database after
// that. Nothing here is compiled in except where the grid starts, so a plot can
// be moved or its height nudged from inside the game like everything else.

#define ISL_MAX             20      // plots; the grid below has to hold them all
#define ISL_MODEL           19529   // Plane125x125Grass1
#define ISL_MIN_TIER        3       // Elite VIP and above
#define ISL_STAFF_LEVEL     8       // Server Manager, Director, Founder

// One virtual world per island, well clear of everything else the server uses:
// the stations are on 710, the VIP world and the minigames are lower still.
#define ISL_WORLD_BASE      7100

#define IslWorld(%0)        (ISL_WORLD_BASE + (%0))

// Where the grid begins and how far apart the plots sit. The gap is twice the
// width of a plot, so there is a plot's worth of open water between any two.
#define ISL_X0              -6000.0
#define ISL_Y0              -2000.0
#define ISL_GAP             250.0
#define ISL_COLS            5

// Sea level is nought. The land sits just above it, and the exact figure is a
// per-plot number rather than a constant because the object's own origin is
// not perfectly on its surface and the last few centimetres are a matter of
// standing on it and looking.
#define ISL_Z_DEFAULT       1.0

// A man is put down a little in from the edge, not on the middle, so the first
// thing he sees is his own land rather than water in every direction.
#define ISL_WALK_IN         40.0

new gIslOwner[ISL_MAX + 1];              // reg_id, or 0 for a free plot
new gIslName[ISL_MAX + 1][MAX_PLAYER_NAME];
new Float:gIslX[ISL_MAX + 1];
new Float:gIslY[ISL_MAX + 1];
new Float:gIslZ[ISL_MAX + 1];
new gIslObj[ISL_MAX + 1];
new Text3D:gIslLbl[ISL_MAX + 1];
new gIslN;                               // how many plots exist

// Which row of /islands a listitem points at, since free and taken plots are
// listed together and the numbering is not the plot number.
new gIslListMap[MAX_PLAYERS][ISL_MAX + 1];

// Shut to everybody but the owner and staff.
new gIslLock[ISL_MAX + 1];

// One stream per island. Empty means silence.
new gIslMusic[ISL_MAX + 1][160];

// -----------------------------------------------------------------------------
//                                  the world
// -----------------------------------------------------------------------------

stock Isl_Label(i, out[], size)
{
    if(gIslOwner[i] == 0) format(out, size, "Island #%d\nUnclaimed - /claimisland", i);
    else format(out, size, "Island #%d\n%s", i, gIslName[i]);

    return 1;
}

stock Isl_Draw(i)
{
    new text[96];

    if(gIslObj[i]) { DestroyDynamicObject(gIslObj[i]); gIslObj[i] = 0; }

    if(gIslLbl[i] != Text3D:-1)
    {
        DestroyDynamic3DTextLabel(gIslLbl[i]);
        gIslLbl[i] = Text3D:-1;
    }

    if(i < 1 || i > gIslN) return 0;

    gIslObj[i] = CreateDynamicObject(ISL_MODEL, gIslX[i], gIslY[i], gIslZ[i],
        0.0, 0.0, 0.0, IslWorld(i), -1);

    Isl_Label(i, text, sizeof(text));

    // High enough to read from the water on the way in, and drawn a long way
    // off because out here there is nothing else to look at.
    gIslLbl[i] = CreateDynamic3DTextLabel(text, 0xC8F0C8FF,
        gIslX[i], gIslY[i], gIslZ[i] + 4.0, 200.0,
        INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, IslWorld(i));

    return 1;
}

stock Isl_Redraw(i)
{
    new text[96];

    if(gIslLbl[i] == Text3D:-1) return Isl_Draw(i);

    Isl_Label(i, text, sizeof(text));
    UpdateDynamic3DTextLabelText(gIslLbl[i], 0xC8F0C8FF, text);
    return 1;
}

// -----------------------------------------------------------------------------
//                              who owns what
// -----------------------------------------------------------------------------

// The plot whose square this position falls in, or 0. The plot is 125 across,
// so half of it either side of the centre.
stock Isl_At(Float:x, Float:y, world)
{
    for(new i = 1; i <= gIslN; i++)
    {
        if(world != IslWorld(i)) continue;
        if(x < gIslX[i] - 62.5 || x > gIslX[i] + 62.5) continue;
        if(y < gIslY[i] - 62.5 || y > gIslY[i] + 62.5) continue;

        return i;
    }
    return 0;
}

// The island a player is standing on, which is nearly always the question.
stock Isl_Here(playerid)
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    return Isl_At(x, y, GetPlayerVirtualWorld(playerid));
}

stock Isl_Of(regid)
{
    if(regid < 1) return 0;

    for(new i = 1; i <= gIslN; i++) if(gIslOwner[i] == regid) return i;

    return 0;
}

// Building on your own island, and staff anywhere. Called from Build_Place
// before it asks about mainland zones, because out here there are none.
stock Isl_CanBuild(playerid, Float:x, Float:y)
{
    new i = Isl_At(x, y, GetPlayerVirtualWorld(playerid));

    if(!i) return 0;
    if(pAdmin[playerid] >= ISL_STAFF_LEVEL) return 1;
    if(pRegID[playerid] < 1) return 0;

    return (gIslOwner[i] == pRegID[playerid]);
}

// -----------------------------------------------------------------------------
//                              the database
// -----------------------------------------------------------------------------

stock Isl_Save(i)
{
    new q[420];

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE vip_islands SET reg_id=%d,owner_name='%e',x=%f,y=%f,z=%f,locked=%d,music='%e' WHERE isl_id=%d",
        gIslOwner[i], gIslName[i], gIslX[i], gIslY[i], gIslZ[i],
        gIslLock[i], gIslMusic[i], i);

    MySQL_updateQuery(q);
    return 1;
}

// Lays out the grid the first time, and only the first time.
stock Isl_Seed()
{
    new q[300];

    for(new i = 1; i <= ISL_MAX; i++)
    {
        new col = (i - 1) % ISL_COLS, row = (i - 1) / ISL_COLS;

        mysql_format(g_SQL_handle, q, sizeof(q),
            "INSERT INTO vip_islands (isl_id,reg_id,owner_name,x,y,z) VALUES (%d,0,'',%f,%f,%f) \
             ON DUPLICATE KEY UPDATE isl_id=isl_id",
            i,
            ISL_X0 + (ISL_GAP * float(col)),
            ISL_Y0 + (ISL_GAP * float(row)),
            ISL_Z_DEFAULT);

        // Blocking. mysql_tquery would hand these to another thread and the
        // SELECT that follows would read an empty table -- which is exactly
        // what happened, and printed "0 islands loaded".
        mysql_query(g_SQL_handle, q, false);
    }
    return 1;
}

stock Isl_Load()
{
    for(new i = 0; i <= ISL_MAX; i++)
    {
        gIslOwner[i] = 0;
        gIslName[i][0] = EOS;
        gIslLock[i] = 0;
        gIslMusic[i][0] = EOS;
        gIslObj[i] = 0;
        gIslLbl[i] = Text3D:-1;
    }
    gIslN = 0;

    mysql_query(g_SQL_handle,
        "CREATE TABLE IF NOT EXISTS vip_islands ( \
            isl_id INT NOT NULL PRIMARY KEY, \
            reg_id INT NOT NULL DEFAULT 0, \
            owner_name VARCHAR(24) NOT NULL DEFAULT '', \
            x FLOAT NOT NULL DEFAULT 0, \
            y FLOAT NOT NULL DEFAULT 0, \
            z FLOAT NOT NULL DEFAULT 0 \
        )", false);

    // Added to a table that was made before they existed. The error when they
    // are already there is the answer, so it is ignored.
    mysql_query(g_SQL_handle, "ALTER TABLE vip_islands ADD COLUMN locked INT NOT NULL DEFAULT 0", false);
    mysql_query(g_SQL_handle, "ALTER TABLE vip_islands ADD COLUMN music VARCHAR(160) NOT NULL DEFAULT ''", false);

    Isl_Seed();

    mysql_query(g_SQL_handle, "SELECT * FROM vip_islands ORDER BY isl_id", true);

    new rows = cache_num_rows();

    // Read every row before building anything. Raising a label or an object is
    // harmless, but the moment one of them wants a query the cache this loop is
    // reading goes with it -- which is exactly how the VIP labels came back
    // empty for months.
    for(new r = 0; r < rows; r++)
    {
        new i = cache_get_field_content_int(r, "isl_id");

        if(i < 1 || i > ISL_MAX) continue;

        gIslOwner[i] = cache_get_field_content_int(r, "reg_id");
        cache_get_field_content(r, "owner_name", gIslName[i], g_SQL_handle, MAX_PLAYER_NAME);
        gIslX[i] = cache_get_field_content_float(r, "x");
        gIslY[i] = cache_get_field_content_float(r, "y");
        gIslZ[i] = cache_get_field_content_float(r, "z");
        gIslLock[i] = cache_get_field_content_int(r, "locked");
        cache_get_field_content(r, "music", gIslMusic[i], g_SQL_handle, 160);

        if(i > gIslN) gIslN = i;
    }

    for(new i = 1; i <= gIslN; i++) Isl_Draw(i);

    printf("[ISLAND] %d islands loaded.", gIslN);
    return 1;
}

// -----------------------------------------------------------------------------
//                                  commands
// -----------------------------------------------------------------------------

// Staff, the owner, and nobody else while it is shut.
stock Isl_MayEnter(playerid, i)
{
    if(i < 1 || i > gIslN) return 0;
    if(!gIslLock[i]) return 1;
    if(gIslOwner[i] == 0) return 1;
    if(gIslOwner[i] == pRegID[playerid]) return 1;
    if(pAdmin[playerid] >= ISL_STAFF_LEVEL) return 1;

    return 0;
}

stock Isl_MusicStop(playerid)
{
    if(!GetPVarInt(playerid, "IslMusicOn")) return 0;

    StopAudioStreamForPlayer(playerid);
    DeletePVar(playerid, "IslMusicOn");
    return 1;
}

// Off the island and back to the mainland, with a word about why. Used by the
// sweep below and by /ikick.
stock Isl_Evict(playerid, why[])
{
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    Isl_MusicStop(playerid);

    SpawnPlayer(playerid);

    VipUsage(playerid, why);
    return 1;
}

// Called twice a second for everybody. Standing somewhere you may not stand is
// the same as walking in, and this is the only check that every way in passes
// through -- because it is not a way in, it is the ground itself.
stock Isl_Sweep(playerid)
{
    new here = Isl_Here(playerid);

    if(!here) return 0;
    if(Isl_MayEnter(playerid, here)) return 0;

    Isl_Evict(playerid, "That Island Is Locked");
    return 1;
}

stock Isl_Music(playerid, i)
{
    if(i < 1 || i > gIslN) return 0;
    if(!strlen(gIslMusic[i])) return Isl_MusicStop(playerid);

    PlayAudioStreamForPlayer(playerid, gIslMusic[i]);
    SetPVarInt(playerid, "IslMusicOn", 1);
    return 1;
}

// Everybody standing on it, so a stream started or stopped reaches the people
// who are already there rather than only the next arrival.
stock Isl_MusicAll(i)
{
    foreach(new p : Player)
        if(Isl_Here(p) == i) Isl_Music(p, i);

    return 1;
}

stock Isl_Put(playerid, i)
{
    if(i < 1 || i > gIslN) return 0;

    // Its own world. Nothing anybody has mapped, and none of the other
    // nineteen, reaches in here.
    SetPlayerVirtualWorld(playerid, IslWorld(i));
    SetPlayerInterior(playerid, 0);

    // In from the south edge, facing the middle, so his own land fills the
    // screen instead of open water.
    SetPlayerPos(playerid, gIslX[i], gIslY[i] - ISL_WALK_IN, gIslZ[i] + 1.2);
    SetPlayerFacingAngle(playerid, 0.0);
    SetCameraBehindPlayer(playerid);

    Isl_Music(playerid, i);
    return 1;
}

#define ISLAND_DIALOG       9716

stock Isl_ShowList(playerid)
{
    new list[1600], row[120], n = 0, mine = Isl_Of(pRegID[playerid]);

    strcat(list, ""GREY_E"Island\tOwner\n");

    for(new i = 1; i <= gIslN; i++)
    {
        if(gIslOwner[i] == 0)
            format(row, sizeof(row), ""YELLOW_E"#%d\t"GREEN_E"Free\n", i);
        else if(gIslOwner[i] == pRegID[playerid])
            format(row, sizeof(row), ""YELLOW_E"#%d\t"LB_E"Yours\n", i);
        else
            format(row, sizeof(row), ""YELLOW_E"#%d\t"WHITE_E"%s%s\n", i, gIslName[i],
                gIslLock[i] ? (""RED_E" (locked)") : (""));

        gIslListMap[playerid][n++] = i;

        if(strlen(list) < 1400) strcat(list, row);
    }

    new title[80];

    if(mine) format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"VIP Islands "GREY_E"(yours: #%d)", mine);
    else format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"VIP Islands");

    ShowPlayerDialog(playerid, ISLAND_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        title, list, "Go", "Close");
    return 1;
}

stock Isl_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid != ISLAND_DIALOG) return 0;
    if(!response) return 1;
    if(listitem < 0 || listitem > ISL_MAX) return 1;

    new i = gIslListMap[playerid][listitem];

    if(i < 1 || i > gIslN) return 1;

    if(!Isl_MayEnter(playerid, i))
        return Notice_MSG(playerid, 3000, "~r~ISLAND LOCKED");

    Isl_Put(playerid, i);

    new t[160];

    if(gIslOwner[i] == 0)
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d"WHITE_E". "GREY_E"Nobody owns it -- "WHITE_E"/claimisland"GREY_E" while you are standing on it.", i);
    else if(gIslOwner[i] == pRegID[playerid])
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Your island, "YELLOW_E"#%d"WHITE_E". "GREY_E"Build on it with "WHITE_E"/b"GREY_E".", i);
    else
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d"WHITE_E", owned by "YELLOW_E"%s"WHITE_E".", i, gIslName[i]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Out of the island world, if that is where he is, and nothing otherwise.
//
// Called from CanPlayerTeleport, which every city teleport passes through. It
// does not move him or spawn him -- the teleport itself is about to do that --
// it only makes sure he does not arrive in Los Santos still in world 7108.
stock Isl_DropOut(playerid)
{
    if(GetPlayerVirtualWorld(playerid) < ISL_WORLD_BASE) return 0;

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    Isl_MusicStop(playerid);
    return 1;
}

// An island world contains one island and open water. Without this a man who
// walks off the edge is swimming in an empty sea with no way back.
CMD:leaveisland(playerid)
{
    if(!Isl_Here(playerid) && GetPlayerVirtualWorld(playerid) < ISL_WORLD_BASE)
        return Error(playerid, "You are not on an island.");

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerInterior(playerid, 0);

    Isl_MusicStop(playerid);

    SpawnPlayer(playerid);

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"Back on the mainland.");
}

// Shut the gate, or open it again. Only your own -- staff have their own way
// in either way, so there is nothing here for them to override.
CMD:ilock(playerid)
{
    new i = Isl_Of(pRegID[playerid]);

    if(!i) return Error(playerid, "You do not own an island.");

    gIslLock[i] = !gIslLock[i];

    Isl_Save(i);

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d"WHITE_E" is %s"WHITE_E". %s",
        i,
        gIslLock[i] ? (""RED_E"locked") : (""GREEN_E"open"),
        gIslLock[i] ? (""GREY_E"Only you and staff can walk on it.")
            : (""GREY_E"Anybody with Elite VIP can visit."));

    SendClientMessage(playerid, COLOR_GREY, t);

    VipUsage(playerid, gIslLock[i] ? ("Island Locked") : ("Island Open"));
    return 1;
}

CMD:islandlock(playerid) return cmd_ilock(playerid);

// What plays for everybody standing on it.
CMD:imusic(playerid, params[])
{
    new i = Isl_Of(pRegID[playerid]);

    if(!i) return Error(playerid, "You do not own an island.");

    new url[160];

    if(sscanf(params, "s[160]", url))
    {
        if(strlen(gIslMusic[i]))
        {
            new cur[220];

            format(cur, sizeof(cur), ""RED_E"Server: "GREY_E"Playing "WHITE_E"%s"GREY_E". "WHITE_E"/imusic off"GREY_E" stops it.", gIslMusic[i]);

            return SendClientMessage(playerid, COLOR_GREY, cur);
        }
        return Usage(playerid, "/imusic <url>  -  what plays on your island. /imusic off for silence");
    }

    if(!strcmp(url, "off", true) || !strcmp(url, "stop", true))
    {
        gIslMusic[i][0] = EOS;

        Isl_Save(i);

        foreach(new p : Player) if(Isl_Here(p) == i) Isl_MusicStop(p);

        return SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "GREY_E"The island is quiet again.");
    }

    // A stream is a link. Anything else is a typing mistake, and the game
    // answers a bad one with silence, which looks like the command failing.
    if(strfind(url, "http", true) != 0)
        return Error(playerid, "That is not a link. It has to start with http.");

    format(gIslMusic[i], 160, "%s", url);

    Isl_Save(i);
    Isl_MusicAll(i);

    new t[240];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d"WHITE_E" is playing "GREY_E"%s", i, url);

    return SendClientMessage(playerid, COLOR_GREY, t);
}

CMD:islandmusic(playerid, params[]) return cmd_imusic(playerid, params);

// Put somebody off your island. Yours only -- staff have /islandtake for the
// bigger version of this question.
CMD:ikick(playerid, params[])
{
    new mine = Isl_Of(pRegID[playerid]);

    if(!mine) return Error(playerid, "You do not own an island.");

    new id;

    if(sscanf(params, "k<player_name>", id))
        return Usage(playerid, "/ikick <player name/ID>  -  put somebody off your island");

    if(id == INVALID_PLAYER_ID || !IsPlayerConnected(id))
        return Error(playerid, "Player not connected!");

    if(id == playerid) return Error(playerid, "You cannot put yourself off your own island.");

    if(Isl_Here(id) != mine)
        return Error(playerid, "That player is not on your island.");

    // Staff are not thrown off anything by a player.
    if(pAdmin[id] >= ISL_STAFF_LEVEL)
        return Error(playerid, "You cannot put a member of staff off.");

    Isl_Evict(id, "Put Off The Island");

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"put you off island "YELLOW_E"#%d"GREY_E".", pName[playerid], mine);

    SendClientMessage(id, COLOR_GREY, t);

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"is off your island. "WHITE_E"/ilock"GREY_E" keeps them off.", pName[id]);

    return SendClientMessage(playerid, COLOR_GREY, t);
}

CMD:islandkick(playerid, params[]) return cmd_ikick(playerid, params);

CMD:islands(playerid) return Isl_ShowList(playerid);
CMD:vipislands(playerid) return Isl_ShowList(playerid);

CMD:island(playerid, params[])
{
    new i;

    if(sscanf(params, "d", i))
    {
        // No number: his own, or the list if he has none.
        i = Isl_Of(pRegID[playerid]);

        if(!i) return Isl_ShowList(playerid);
    }

    if(i < 1 || i > gIslN) return Error(playerid, "There is no island by that number. See /islands.");

    if(!Isl_MayEnter(playerid, i))
        return Notice_MSG(playerid, 3000, "~r~ISLAND LOCKED");

    Isl_Put(playerid, i);

    new t[140];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d"WHITE_E". %s",
        i, (gIslOwner[i] == 0) ? (""GREY_E"Free -- /claimisland to take it.") : (""GREY_E"Owned."));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:claimisland(playerid)
{
    if(pPremium[playerid] < ISL_MIN_TIER) return RequireVipTier(playerid, ISL_MIN_TIER);
    if(pRegID[playerid] < 1) return Error(playerid, "You must be registered to own an island.");

    new i = Isl_Here(playerid);

    if(!i) return Error(playerid, "You are not standing on an island. See /islands.");

    if(gIslOwner[i] == pRegID[playerid]) return Error(playerid, "This one is already yours.");

    if(gIslOwner[i] != 0)
    {
        new t[150];

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d "WHITE_E"belongs to "YELLOW_E"%s"WHITE_E".", i, gIslName[i]);

        SendClientMessage(playerid, COLOR_GREY, t);
        return 1;
    }

    // One each. Giving up the old one is a decision, not a side effect, so it
    // is refused rather than swapped.
    new had = Isl_Of(pRegID[playerid]);

    if(had)
    {
        new t[170];

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"You already own island "YELLOW_E"#%d"WHITE_E". "GREY_E"Give it up with "WHITE_E"/unclaimisland"GREY_E" first.", had);

        SendClientMessage(playerid, COLOR_GREY, t);
        return 1;
    }

    gIslOwner[i] = pRegID[playerid];
    format(gIslName[i], MAX_PLAYER_NAME, "%s", pName[playerid]);

    Isl_Save(i);
    Isl_Redraw(i);

    new t[180];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d "WHITE_E"is yours. "GREY_E"Build on it with "WHITE_E"/b"GREY_E", and get back to it with "WHITE_E"/island"GREY_E".", i);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:unclaimisland(playerid)
{
    new i = Isl_Of(pRegID[playerid]);

    if(!i) return Error(playerid, "You do not own an island.");

    gIslOwner[i] = 0;
    gIslName[i][0] = EOS;

    Isl_Save(i);
    Isl_Redraw(i);

    new t[180];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d "WHITE_E"is free again. "GREY_E"Anything you built on it is still there and still yours to remove.", i);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// -----------------------------------------------------------------------------
//                                  staff
// -----------------------------------------------------------------------------

// The last few centimetres of height are a matter of standing on it, so they
// are set from there rather than guessed in the source.
CMD:setislandz(playerid, params[])
{
    if(pAdmin[playerid] < ISL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:z;

    if(sscanf(params, "f", z))
        return Usage(playerid, "/setislandz <height>  -  the island you are standing on; sea level is 0");

    if(z < -10.0 || z > 200.0) return Error(playerid, "Between minus ten and two hundred.");

    new i = Isl_Here(playerid);

    if(!i) return Error(playerid, "You are not standing on an island.");

    gIslZ[i] = z;

    Isl_Save(i);
    Isl_Draw(i);
    Isl_Put(playerid, i);

    new t[150];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d "WHITE_E"is at "YELLOW_E"%.2f"WHITE_E".", i, z);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Takes an island off somebody. Says who lost it, because an island quietly
// changing hands is the kind of thing that turns into an argument.
CMD:islandtake(playerid, params[])
{
    if(pAdmin[playerid] < ISL_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new i;

    if(sscanf(params, "d", i)) return Usage(playerid, "/islandtake <island number>");
    if(i < 1 || i > gIslN) return Error(playerid, "There is no island by that number.");
    if(gIslOwner[i] == 0) return Error(playerid, "Nobody owns that one.");

    new lost[MAX_PLAYER_NAME];

    format(lost, sizeof(lost), "%s", gIslName[i]);

    gIslOwner[i] = 0;
    gIslName[i][0] = EOS;

    Isl_Save(i);
    Isl_Redraw(i);

    new t[170];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Island "YELLOW_E"#%d "WHITE_E"taken from "YELLOW_E"%s"WHITE_E". "GREY_E"What was built on it is untouched.", i, lost);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
