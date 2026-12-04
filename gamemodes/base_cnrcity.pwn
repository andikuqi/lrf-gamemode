// =============================================================================
//                    Cops and Robbers moves between the cities
// =============================================================================
// The mode lived in Las Venturas and nowhere else, so every fight happened on
// the same four streets and everybody learned them. Thirty minutes in each
// city instead: Los Santos, San Fierro, Las Venturas, round and round.
//
// Where each side starts is not written into the gamemode. It is set from
// inside the game, standing on the spot, because that is the only way to know
// a spawn is somewhere you can actually stand -- and it is kept in a file so a
// restart does not lose an evening's work.

#define CNR_CITIES          4
#define CNR_SIDES           6
#define CNR_SPAWNS          24      // per side, per city
#define CNR_MINUTES         30      // how long a city holds the mode
#define CNR_WARN_MIN        5       // the warning before it moves
#define CNR_FILE            "cnr_spawns.txt"
#define CNR_STAFF_LEVEL     8

#define CNR_LS              0
#define CNR_SF              1
#define CNR_LV              2
#define CNR_DESERT          3

#define CNR_COPS            0
#define CNR_ROBBERS         1
#define CNR_SWAT            2
#define CNR_DRUGS           3
#define CNR_GUNS            4
#define CNR_LAWYERS         5

new const gCnrCityName[CNR_CITIES][] = { "Los Santos", "San Fierro", "Las Venturas", "The Desert" };
new const gCnrSideName[CNR_SIDES][]  = { "cops", "robbers", "swat", "drugs", "guns", "lawyers" };

new Float:gCnrSpawn[CNR_CITIES][CNR_SIDES][CNR_SPAWNS][4];
new gCnrSpawnN[CNR_CITIES][CNR_SIDES];

// The corner bank stands here, and it is the one thing built without a world
// that Cops and Robbers is meant to keep.
#define CNR_BANK_X          1455.0
#define CNR_BANK_Y          -1130.0
#define CNR_BANK_Z          24.0
#define CNR_BANK_R          140.0

#define CNR_KEEP_MAX        700     // objects the CnR world is allowed to see

new gCnrKeep[CNR_KEEP_MAX];
new gCnrKeepN;
new gCnrKeepGen;                    // goes up whenever the list is rebuilt

new gCnrCity = CNR_LV;
new gCnrChangeAt;               // unix time the city moves on
new bool:gCnrWarned;      // the five minute call
new bool:gCnrWarnedOne;   // and the one minute call

// -----------------------------------------------------------------------------

// The edges of whichever city the round is in. Generous, because a chase that
// ends at an invisible wall is not a chase.
// x max, x min, y max, y min -- the order SetPlayerWorldBounds takes them.
new const Float:gCnrBounds[CNR_CITIES][4] =
{
    { 2997.0,    80.0,  -280.0, -2997.0},   // Los Santos, stopping short of Red County
    {-1400.0, -2997.0,  1500.0, -2997.0},   // San Fierro and its docks
    { 2997.0,   700.0,  2997.0,   300.0},   // Las Venturas, stopping short of the desert
    {  500.0, -2400.0,  2997.0,   800.0}    // the desert and the country behind it
};

stock CnrApplyBoundsTry(playerid, tries)
{
    // A door has just moved him. Nothing is drawn until it has settled.
    if(GetPVarInt(playerid, "BoundsHold") > gettime()) return 0;

    // Indoors there is no boundary at all. Every interior the game ships with
    // lies far outside every city rectangle, so a boundary applied in one
    // fights the player from the moment he steps through the door.
    if(GetPlayerInterior(playerid) != 0)
    {
        SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);
        return 1;
    }

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    // Never hand a boundary to somebody standing outside it. The warning is
    // the client's own and it fires the moment the rectangle arrives, so a
    // player still at the interior's coordinates -- a teleport the client has
    // not finished, a door he is halfway out of -- is told to STAY WITHIN
    // WORLD BOUNDARIES while standing exactly where the server put him.
    //
    // So the bounds stay open and the question is asked again shortly. He is
    // somewhere on the island either way; a few seconds without a wall he was
    // never going to reach costs nothing.
    if(x > gCnrBounds[gCnrCity][0] || x < gCnrBounds[gCnrCity][1]
    || y > gCnrBounds[gCnrCity][2] || y < gCnrBounds[gCnrCity][3])
    {
        SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);

        // Six seconds of asking. Past that he is not mid-teleport, he is
        // genuinely out there, and walling him in is the wrong answer.
        if(tries < 8) SetTimerEx("CnrBoundsRetry", 700, false, "ii", playerid, tries + 1);

        return 0;
    }

    // The whole island either side of the city, so nobody is stopped by a wall
    // they cannot see while the round is somewhere else.
    SetPlayerWorldBounds(playerid,
        gCnrBounds[gCnrCity][0], gCnrBounds[gCnrCity][1],
        gCnrBounds[gCnrCity][2], gCnrBounds[gCnrCity][3]);

    return 1;
}

// Called by every door that moves a player: the CnR entrance, the police
// station, the cells, the venues, and the round changing city.
//
// It does not draw anything. The server knows where it has just put him; his
// own game does not, not for another fraction of a second, and a box handed
// over in that gap is compared by his client against where he still thinks he
// is -- which is the whole of STAY WITHIN WORLD BOUNDARIES appearing in the
// middle of a city somebody is standing in.
//
// So the fence is opened, what was drawn is forgotten, and nothing is drawn
// for the next few seconds. Arr_BoundsTick puts the box back afterwards, once
// the same answer has come up twice and he is really inside it. One path for
// every door, including the ones added later.
stock CnrApplyBounds(playerid)
{
    SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);

    DeletePVar(playerid, "BoundsAt");
    DeletePVar(playerid, "BoundsWant");

    SetPVarInt(playerid, "BoundsHold", gettime() + 4);
    return 1;
}

// The drawing itself, which only the tick calls.
stock CnrDrawBounds(playerid)
{
    return CnrApplyBoundsTry(playerid, 0);
}

forward CnrBoundsRetry(playerid, tries);
public CnrBoundsRetry(playerid, tries)
{
    if(!IsPlayerConnected(playerid)) return;
    if(InDM[playerid] != 13) return;

    CnrApplyBoundsTry(playerid, tries);
}

stock CnrErr(playerid, const text[])
{
    SendClientMessage(playerid, COLOR_GREY, text);
    return 1;
}

// Both of these used to hide the old stunt map from Cops and Robbers. That map
// is confined to freeroam at the source now, so there is nothing left to hide
// -- and nothing that can get stuck hidden, which is what was happening.
// They stay because the doors call them as they move somebody between worlds.
stock CnrBareMap(playerid, bool:on)
{
    #pragma unused on
    #pragma unused playerid
    return 1;
}

stock CnrWorldChanged(playerid)
{
    #pragma unused playerid
    return 1;
}

stock CnrAddSpawn(city, side, Float:x, Float:y, Float:z, Float:a)
{
    if(city < 0 || city >= CNR_CITIES || side < 0 || side >= CNR_SIDES) return 0;

    new n = gCnrSpawnN[city][side];
    if(n >= CNR_SPAWNS) return 0;

    gCnrSpawn[city][side][n][0] = x;
    gCnrSpawn[city][side][n][1] = y;
    gCnrSpawn[city][side][n][2] = z;
    gCnrSpawn[city][side][n][3] = a;

    gCnrSpawnN[city][side] = n + 1;
    return 1;
}

stock CnrSave()
{
    new File:f = fopen(CNR_FILE, io_write), line[120];

    if(!f) return 0;

    for(new c = 0; c < CNR_CITIES; c++)
        for(new sd = 0; sd < CNR_SIDES; sd++)
            for(new i = 0; i < gCnrSpawnN[c][sd]; i++)
            {
                format(line, sizeof(line), "%d %d %f %f %f %f\r\n", c, sd,
                    gCnrSpawn[c][sd][i][0], gCnrSpawn[c][sd][i][1],
                    gCnrSpawn[c][sd][i][2], gCnrSpawn[c][sd][i][3]);
                fwrite(f, line);
            }

    fclose(f);
    return 1;
}

// Somewhere for every side to stand on the first night, before anybody has set
// anything. Rough, but standable, and every one of them is replaceable from
// inside the game.
stock CnrDefaults()
{
    // Los Santos -- the LSPD on Pershing Square, and the robbers spread east.
    CnrAddSpawn(CNR_LS, CNR_COPS, 1554.4, -1675.6, 16.2, 90.0);
    CnrAddSpawn(CNR_LS, CNR_COPS, 1539.5, -1668.0, 13.6, 180.0);
    CnrAddSpawn(CNR_LS, CNR_SWAT, 1554.4, -1675.6, 16.2, 90.0);

    CnrAddSpawn(CNR_LS, CNR_ROBBERS, 2494.0, -1666.0, 13.3, 0.0);
    CnrAddSpawn(CNR_LS, CNR_ROBBERS, 1176.0, -1323.0, 15.4, 0.0);
    CnrAddSpawn(CNR_LS, CNR_ROBBERS, 2229.0, -1159.0, 25.9, 0.0);
    CnrAddSpawn(CNR_LS, CNR_ROBBERS, 2035.0, -1409.0, 17.2, 0.0);

    CnrAddSpawn(CNR_LS, CNR_DRUGS, 2229.0, -1159.0, 25.9, 0.0);
    CnrAddSpawn(CNR_LS, CNR_GUNS, 1176.0, -1323.0, 15.4, 0.0);

    // San Fierro -- the SFPD on the hill, robbers through downtown.
    CnrAddSpawn(CNR_SF, CNR_COPS, -1605.6, 711.5, 13.4, 90.0);
    CnrAddSpawn(CNR_SF, CNR_COPS, -1592.0, 722.0, 13.4, 180.0);
    CnrAddSpawn(CNR_SF, CNR_SWAT, -1605.6, 711.5, 13.4, 90.0);

    CnrAddSpawn(CNR_SF, CNR_ROBBERS, -1980.0, 142.0, 27.6, 0.0);
    CnrAddSpawn(CNR_SF, CNR_ROBBERS, -2624.0, 1411.0, 7.0, 0.0);
    CnrAddSpawn(CNR_SF, CNR_ROBBERS, -1720.0, 1360.0, 7.1, 0.0);
    CnrAddSpawn(CNR_SF, CNR_ROBBERS, -2160.0, 640.0, 52.4, 0.0);

    CnrAddSpawn(CNR_SF, CNR_DRUGS, -2160.0, 640.0, 52.4, 0.0);
    CnrAddSpawn(CNR_SF, CNR_GUNS, -1720.0, 1360.0, 7.1, 0.0);

    // Las Venturas -- what the mode has always used.
    CnrAddSpawn(CNR_LV, CNR_COPS, 2287.1199, 2429.8420, 10.8203, 179.0726);
    CnrAddSpawn(CNR_LV, CNR_COPS, 2239.2463, 2449.3398, 11.0372, 269.9510);
    CnrAddSpawn(CNR_LV, CNR_COPS, 2297.4517, 2473.0193, 3.2734, 228.0779);
    CnrAddSpawn(CNR_LV, CNR_SWAT, 1286.8466, 1269.5372, 10.8203, 333.2522);

    CnrAddSpawn(CNR_LV, CNR_ROBBERS, 2161.8206, 1671.8610, 10.8203, 0.0);
    CnrAddSpawn(CNR_LV, CNR_ROBBERS, 1322.7222, 1280.6854, 10.8203, 0.0);
    CnrAddSpawn(CNR_LV, CNR_ROBBERS, 1672.8607, 1447.8022, 10.7871, 0.0);
    CnrAddSpawn(CNR_LV, CNR_ROBBERS, 2271.0574, 2293.2908, 10.8203, 0.0);
    CnrAddSpawn(CNR_LV, CNR_ROBBERS, 2817.0408, 1281.1465, 11.9609, 0.0);
    CnrAddSpawn(CNR_LV, CNR_ROBBERS, 2170.7761, 1678.0466, 10.8803, 0.0);

    CnrAddSpawn(CNR_LV, CNR_DRUGS, 1276.4218, 2670.2009, 10.8203, 278.1060);
    CnrAddSpawn(CNR_LV, CNR_GUNS, 2771.9722, 1256.8436, 10.7500, 326.0133);
    return 1;
}

stock CnrLoad()
{
    new File:f = fopen(CNR_FILE, io_read), line[120];
    new c, sd, Float:x, Float:y, Float:z, Float:a, read = 0;

    for(new i = 0; i < CNR_CITIES; i++)
        for(new j = 0; j < CNR_SIDES; j++) gCnrSpawnN[i][j] = 0;

    if(f)
    {
        while(fread(f, line))
        {
            if(sscanf(line, "ddffff", c, sd, x, y, z, a)) continue;
            if(CnrAddSpawn(c, sd, x, y, z, a)) read++;
        }
        fclose(f);
    }

    // Nothing written down yet, so the mode still has somewhere to start.
    if(!read) CnrDefaults();

    printf("[CNR] %d spawn points loaded%s.", read, read ? ("") : (" (defaults)"));
    return read;
}

// -----------------------------------------------------------------------------
//                              placing a player
// -----------------------------------------------------------------------------

// Puts a player on one of their side's spawns in whichever city the mode is in.
// Returns 0 when that side has nowhere in this city, so the caller can fall
// back to whatever it did before.
// A moment after the join, the round's world is made true again.
//
// Every branch of /cnr sets it, and they are all correct -- which is why it
// only fails sometimes. A spawn still arriving from a recent death, or
// anything restoring a world saved before he joined, lands after the branch
// and takes him out of the round he has just entered.
forward Cnr_WorldSoon(playerid);
public Cnr_WorldSoon(playerid)
{
    if(!IsPlayerConnected(playerid)) return;
    if(InDM[playerid] != 13) return;

    // Somewhere he is meant to be: a venue, a bank, or the cells. Each runs in
    // a world of its own and none of them is a mistake.
    if(GetPVarInt(playerid, "InStore")) return;
    if(GetPVarInt(playerid, "BankWorld")) return;
    if(pJail[playerid] > 0) return;

    if(GetPlayerVirtualWorld(playerid) == 20) return;

    printf("[CNR] %s(%d) was in world %d after joining -- put back in 20",
        pName[playerid], playerid, GetPlayerVirtualWorld(playerid));

    SetPlayerVirtualWorld(playerid, 20);
}

stock CnrPlace(playerid, side)
{
    if(side < 0 || side >= CNR_SIDES) return 0;

    new n = gCnrSpawnN[gCnrCity][side];

    if(!n)
    {
        // A side with no spawn in this city falls back to a hard-coded
        // coordinate somewhere else, which is how drug dealers ended up at
        // the arms dealers' door. Said out loud so the missing spawn gets
        // added rather than papered over.
        printf("[CNR] no spawn for side %d in city %d -- falling back", side, gCnrCity);
        return 0;
    }

    new i = random(n);

    // The round's world, and outdoors. Without these he keeps whatever he was
    // in when he died -- a cell, the bank, a venue room -- and respawns at the
    // right coordinates in the wrong world, where the round cannot see him and
    // he cannot see the round.
    //
    // Set before the position rather than after it, so he is already in the
    // round's world by the time he arrives in it.
    SetPlayerVirtualWorld(playerid, 20);
    SetPlayerInterior(playerid, 0);

    SetPlayerPosition(playerid,
        gCnrSpawn[gCnrCity][side][i][0],
        gCnrSpawn[gCnrCity][side][i][1],
        gCnrSpawn[gCnrCity][side][i][2],
        gCnrSpawn[gCnrCity][side][i][3]);

    SetPlayerVirtualWorld(playerid, 20);

    return 1;
}

// Which side a player is on, from the flags the join code already sets.
stock CnrSideOf(playerid)
{
    new cop = GetPVarInt(playerid, "Cop");

    if(cop == 2) return CNR_SWAT;
    if(cop >= 1) return CNR_COPS;

    switch(GetPVarInt(playerid, "Robber"))
    {
        case 2: return CNR_DRUGS;
        case 3: return CNR_GUNS;
        case 1: return CNR_ROBBERS;
    }
    return -1;
}

// -----------------------------------------------------------------------------
//                                the rotation
// -----------------------------------------------------------------------------

stock CnrAnnounce(const text[])
{
    new line[144];
    format(line, sizeof(line), ""DARK_E"[CnR] "WHITE_E"%s", text);

    foreach(new i : Player)
    {
        if(InDM[i] != 13) continue;
        SendClientMessage(i, COLOR_GREY, line);
    }
    return 1;
}

// The same words on every screen in the round, and nowhere else.
// Put out of the round, not off the server. He keeps his money and his guns
// and can walk back in with /cnr whenever he is at the keyboard again.
stock Cnr_DropAfk()
{
    new gone = 0;

    foreach(new i : Player)
    {
        if(InDM[i] != 13) continue;
        if(!AFK[i]) continue;

        // The guards on /leavedm exist to stop a robber walking out of an
        // arrest. A man who is not at his computer is not escaping anything.
        SetPVarInt(i, "ForceLeave", 1);
        cmd_leavedm(i);
        DeletePVar(i, "ForceLeave");

        SendClientMessage(i, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"You were taken out of Cops and Robbers "GREY_E"because you were away when the map changed.");

        gone++;
    }

    if(gone) printf("[CNR] %d away player(s) dropped at the city change.", gone);

    return gone;
}

stock CnrScreen(text[], ms)
{
    // A textdraw rather than a gametext. A gametext draws where its style says
    // and nowhere else -- style 5 is the middle of the screen, and padding it
    // with blank lines does not move it, which is why this kept landing across
    // the road however many were added.
    return Notice_ToDM(13, ms, text);
}

// Everybody stands still while the map changes under them. Four seconds is
// enough to read the words and not enough to be annoying, and it stops a man
// arriving in a corner of a city he has not seen at sixty miles an hour.
#define CNR_HOLD_MS         4000

forward CnrUnhold(playerid);
public CnrUnhold(playerid)
{
    if(!IsPlayerConnected(playerid)) return;
    if(InDM[playerid] != 13) return;

    TogglePlayerControllable(playerid, true);
}

// Lives in base_jail.pwn, which is included after this one.
forward Jail_OnCityChanged();

stock CnrMoveTo(city, bool:announce = true)
{
    if(city < 0 || city >= CNR_CITIES) return 0;

    gCnrCity = city;

    // After the new city is set and before anything else: whoever is serving
    // time is standing in the last city's cells right now.
    Jail_OnCityChanged();

    // The cars laid out for this city step into the world, and the last
    // city's step out of it.
    Sc_ApplyWorlds();

    // The police cars step into the world with it.
    Pdc_ApplyWorlds();

    Mir_Build();

    // Anybody who is away does not travel with it.
    Cnr_DropAfk();
    gCnrChangeAt = gettime() + (CNR_MINUTES * 60);
    gCnrWarned = false;
    gCnrWarnedOne = false;

    // A new map, so the once-a-map purchases come round again.
    PDS_NewMap();

    new t[144];

    // Not announced in chat. CnrScreen has already put it across the top of
    // everybody's screen, which is the one place it is certain to be seen.
    #pragma unused announce
    #pragma unused t

    // Everybody playing goes with it, on their own side's ground.
    foreach(new i : Player)
    {
        if(InDM[i] != 13) continue;

        new side = CnrSideOf(i);
        if(side == -1) continue;

        CnrPlace(i, side);
        CnrApplyBounds(i);

        // One car a life, and being carried into the next city ends the life
        // he was having. The flag is otherwise only cleared by a spawn, so a
        // man who had called his car in Los Santos landed in San Fierro still
        // owing it, and had to die to earn it back.
        DeletePVar(i, "CarUsedThisLife");

        // A new city is a new chance at the vault.
        Pay_FedReset(i);

        // Still for four seconds, on the new ground, with the name of the
        // place across the screen.
        TogglePlayerControllable(i, false);
        SetTimerEx("CnrUnhold", CNR_HOLD_MS, false, "i", i);

        format(t, sizeof(t), "~y~CHANGING CITY..~n~~w~%s", gCnrCityName[city]);
        Notice_MSG(i, CNR_HOLD_MS, t);
    }
    return 1;
}

forward CnrCityTick();
public CnrCityTick()
{
    if(!gCnrChangeAt) return 0;

    new left = gCnrChangeAt - gettime();

    if(left <= 0) return CnrMoveTo((gCnrCity + 1) % CNR_CITIES);

    if(!gCnrWarned && left <= (CNR_WARN_MIN * 60))
    {
        gCnrWarned = true;

        // On screen only. The same warning in chat as well was the one
        // thing said twice in a round where plenty else needs reading.
        CnrScreen("~y~CHANGING CITY IN 5 MINUTES", 4000);
    }

    // A minute out. Long enough to finish what you are doing, short enough
    // that nobody starts a bank robbery they cannot possibly complete.
    if(!gCnrWarnedOne && left <= 60)
    {
        gCnrWarnedOne = true;

        CnrScreen("~r~CHANGING CITY IN 1 MINUTE", 4000);
    }
    return 1;
}

stock CnrStart()
{
    CnrLoad();

    gCnrCity = CNR_LS;
    gCnrChangeAt = gettime() + (CNR_MINUTES * 60);
    gCnrWarned = false;
    gCnrWarnedOne = false;

    SetTimer("CnrCityTick", 5000, true);

    return 1;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

CMD:cnrcity(playerid)
{
    new left = gCnrChangeAt - gettime(), t[144];
    if(left < 0) left = 0;

    format(t, sizeof(t), ""DARK_E"[CnR] "WHITE_E"Now in "YELLOW_E"%s"WHITE_E". "GREY_E"%d:%02d left, then "WHITE_E"%s"GREY_E".",
        gCnrCityName[gCnrCity], left / 60, left % 60, gCnrCityName[(gCnrCity + 1) % CNR_CITIES]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:setcnrcity(playerid, params[])
{
    if(pAdmin[playerid] < CNR_STAFF_LEVEL)
        return CnrErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new what[12];

    if(sscanf(params, "s[12]", what))
        return Usage(playerid, "/setcnrcity <ls/sf/lv/desert>");

    new city = -1;
    if(!strcmp(what, "ls", true)) city = CNR_LS;
    else if(!strcmp(what, "sf", true)) city = CNR_SF;
    else if(!strcmp(what, "lv", true)) city = CNR_LV;
    else if(!strcmp(what, "desert", true) || !strcmp(what, "ds", true)) city = CNR_DESERT;

    if(city == -1) return Usage(playerid, "/setcnrcity <ls/sf/lv/desert>");

    CnrMoveTo(city);

    // Nothing in chat. CnrScreen already puts the new city across the top of
    // everybody's screen, and saying it again is the same news twice.
    return 1;
}

// Which city a spot belongs to, or -1 for none of them. The bounds are the
// same ones the round itself uses, so a spawn can never be filed somewhere the
// player would be walled out of.
stock CnrCityAt(Float:x, Float:y)
{
    for(new c = 0; c < CNR_CITIES; c++)
    {
        if(x < gCnrBounds[c][1] || x > gCnrBounds[c][0]) continue;
        if(y < gCnrBounds[c][3] || y > gCnrBounds[c][2]) continue;

        return c;
    }
    return -1;
}

// Which side a word means.
stock CnrSideFromName(const what[])
{
    for(new i = 0; i < CNR_SIDES; i++)
        if(!strcmp(what, gCnrSideName[i], true)) return i;

    return -1;
}

// Where the tour is up to, per player. Held in a PVar rather than a global so
// it survives nothing in particular -- it just does not need to.
CMD:gotocnrspawn(playerid, params[])
{
    if(pAdmin[playerid] < CNR_STAFF_LEVEL)
        return CnrErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new what[12], want = -1;

    // No side named: carry on with whatever side you were walking, or start
    // on the robbers.
    if(sscanf(params, "s[12]D(-1)", what, want))
    {
        new prev = GetPVarInt(playerid, "CnrTourSide");

        format(what, sizeof(what), "%s", gCnrSideName[prev]);
    }

    new side = CnrSideFromName(what);

    if(side == -1)
        return Usage(playerid, "/gotocnrspawn <cops/robbers/swat/drugs/guns/lawyers> [number]");

    // Every spawn that side owns, in city order, counted as one long list.
    new total = 0;

    for(new c = 0; c < CNR_CITIES; c++) total += gCnrSpawnN[c][side];

    if(total == 0)
    {
        new e[170];

        format(e, sizeof(e), ""RED_E"Server: "GREY_E"The "WHITE_E"%s "GREY_E"have no spawns anywhere yet. Stand somewhere and use "WHITE_E"/addcnrspawn %s"GREY_E".",
            gCnrSideName[side], what);

        return CnrErr(playerid, e);
    }

    new step;

    if(want > 0) step = want - 1;              // a number, counted the way it reads
    else if(GetPVarInt(playerid, "CnrTourSide") != side) step = 0;   // new side, start at its first
    else step = GetPVarInt(playerid, "CnrTourAt");

    // Round the end and back to the beginning, so holding the command down
    // walks the whole set and starts again.
    step = step % total;

    if(step < 0) step = 0;

    // Find which city that number falls in.
    new city = 0, idx = step;

    while(city < CNR_CITIES && idx >= gCnrSpawnN[city][side])
    {
        idx -= gCnrSpawnN[city][side];
        city++;
    }

    if(city >= CNR_CITIES) return 1;

    new Float:x = gCnrSpawn[city][side][idx][0];
    new Float:y = gCnrSpawn[city][side][idx][1];
    new Float:z = gCnrSpawn[city][side][idx][2];
    new Float:a = gCnrSpawn[city][side][idx][3];

    if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER) SetPlayerVehiclePosition(playerid, x, y, z, a);
    else SetPlayerPosition(playerid, x, y, z, a);

    SetPVarInt(playerid, "CnrTourSide", side);
    SetPVarInt(playerid, "CnrTourAt", step + 1);

    new t[200];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"spawn "YELLOW_E"%d "GREY_E"of "YELLOW_E"%d "GREY_E"- number "YELLOW_E"%d "GREY_E"in "WHITE_E"%s"GREY_E". Type it again for the next one.",
        gCnrSideName[side], step + 1, total, idx + 1, gCnrCityName[city]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:addcnrspawn(playerid, params[])
{
    if(pAdmin[playerid] < CNR_STAFF_LEVEL)
        return CnrErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new what[12];

    new where[12];

    if(sscanf(params, "s[12]S()[12]", what, where))
        return Usage(playerid, "/addcnrspawn <cops/robbers/swat/drugs/guns/lawyers> [ls/sf/lv/desert]");

    new side = CnrSideFromName(what);
    if(side == -1) return Usage(playerid, "/addcnrspawn <cops/robbers/swat/drugs/guns/lawyers>");

    // The city comes from where you are standing, not from which city the round
    // is in -- the round moves on its own every half hour, and a spawn typed in
    // the desert while the round sat in Los Santos was being filed as a Los
    // Santos spawn.
    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new city = CnrCityAt(px, py);

    // Named outright, for the times the ground disagrees with the intention.
    if(where[0])
    {
        if(!strcmp(where, "ls", true)) city = CNR_LS;
        else if(!strcmp(where, "sf", true)) city = CNR_SF;
        else if(!strcmp(where, "lv", true)) city = CNR_LV;
        else if(!strcmp(where, "desert", true) || !strcmp(where, "ds", true)) city = CNR_DESERT;
        else return Usage(playerid, "/addcnrspawn <cops/robbers/swat/drugs/guns/lawyers> [ls/sf/lv/desert]");
    }

    if(city == -1)
    {
        new e[190];

        format(e, sizeof(e), ""RED_E"Server: "GREY_E"%.0f %.0f is outside all four cities. Name one: "WHITE_E"/addcnrspawn %s desert"GREY_E".",
            px, py, what);

        return CnrErr(playerid, e);
    }

    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    if(!CnrAddSpawn(city, side, x, y, z, a))
        return CnrErr(playerid, ""RED_E"Server: "GREY_E"That side already has all the spawns it can hold here.");

    CnrSave();

    new t[144];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Spawn "YELLOW_E"%d "WHITE_E"for "YELLOW_E"%s "WHITE_E"in "YELLOW_E"%s"WHITE_E".",
        gCnrSpawnN[city][side], gCnrSideName[side], gCnrCityName[city]);
    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:delcnrspawn(playerid, params[])
{
    if(pAdmin[playerid] < CNR_STAFF_LEVEL)
        return CnrErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new what[12];

    new where[12];

    if(sscanf(params, "s[12]S()[12]", what, where))
        return Usage(playerid, "/delcnrspawn <cops/robbers/swat/drugs/guns/lawyers> [ls/sf/lv/desert]  -  clears ALL of that side in that city");

    new side = CnrSideFromName(what);
    if(side == -1) return Usage(playerid, "/delcnrspawn <cops/robbers/swat/drugs/guns/lawyers> [ls/sf/lv/desert]");

    // The city under your feet, not the one the round happens to be in.
    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new city = CnrCityAt(px, py);

    if(where[0])
    {
        if(!strcmp(where, "ls", true)) city = CNR_LS;
        else if(!strcmp(where, "sf", true)) city = CNR_SF;
        else if(!strcmp(where, "lv", true)) city = CNR_LV;
        else if(!strcmp(where, "desert", true) || !strcmp(where, "ds", true)) city = CNR_DESERT;
        else return Usage(playerid, "/delcnrspawn <side> [ls/sf/lv/desert]");
    }

    if(city == -1)
    {
        new e[190];

        format(e, sizeof(e), ""RED_E"Server: "GREY_E"%.0f %.0f is outside all four cities. Name one: "WHITE_E"/delcnrspawn %s desert"GREY_E".",
            px, py, what);

        return CnrErr(playerid, e);
    }

    new had = gCnrSpawnN[city][side];

    gCnrSpawnN[city][side] = 0;
    CnrSave();

    new t[160];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Cleared "YELLOW_E"all %d "WHITE_E"%s spawn%s in "YELLOW_E"%s"WHITE_E". "GREY_E"Stand where you want them and say /addcnrspawn %s.",
        had, gCnrSideName[side], (had == 1) ? ("") : ("s"), gCnrCityName[city], gCnrSideName[side]);
    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:cnrspawns(playerid)
{
    if(pAdmin[playerid] < CNR_STAFF_LEVEL)
        return CnrErr(playerid, ""RED_E"Server: "GREY_E"You are not authorized to use this command!");

    new s[900], row[110];

    strcat(s, ""GREY_E"City\tCops\tRobbers\tSWAT\tDrugs\tGuns\tLawyers\n");

    for(new c = 0; c < CNR_CITIES; c++)
    {
        format(row, sizeof(row), "%s%s\t%d\t%d\t%d\t%d\t%d\t%d\n",
            (c == gCnrCity) ? ("{FFFF00}") : (""WHITE_E""), gCnrCityName[c],
            gCnrSpawnN[c][CNR_COPS], gCnrSpawnN[c][CNR_ROBBERS], gCnrSpawnN[c][CNR_SWAT],
            gCnrSpawnN[c][CNR_DRUGS], gCnrSpawnN[c][CNR_GUNS], gCnrSpawnN[c][CNR_LAWYERS]);
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"CnR spawns per city", s, "Close", "");
}
