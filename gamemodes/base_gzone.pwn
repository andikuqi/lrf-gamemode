// =============================================================================
//                          GROUP ZONES - territory wars
// =============================================================================
// The map is cut into a grid of numbered zones. A group claims an empty one by
// standing in it, and takes an owned one by winning a war there.
//
// A war is not won on kills. A capture meter slides toward whichever side has
// more players alive inside the zone, so holding ground is what decides it.
// Kills only matter because a dead player stops counting for ten seconds.
//
// Note on textdraws: the SA:MP font draws '#' as a blank, so zone numbers on
// screen read "ZONE 251". Only chat lines keep the hash.

// The grid covers the playable map in 400-unit squares: 15 x 15 = 225 zones.
#define GZ_ORIGIN          -3000.0
#define GZ_SIZE             400.0
#define GZ_COLS             15
#define GZ_ROWS             15
#define MAX_GZONES          (GZ_COLS * GZ_ROWS)

#define MAX_ZONE_WARS       5
#define GZ_MAX_PARTS        40
#define GZ_MAX_ROWS         20      // scoreboard lines that fit on screen

#define GZ_WAIT_TIME        60      // longest wait for the enemy to turn up
#define GZ_START_TIME       20      // countdown once both sides are in
#define GZ_WAR_TIME         600     // ten minutes at the most
#define GZ_COOLDOWN         0       // TESTING: none. Put back to 10800 (three hours).
#define GZ_DEATH_LOCK       10      // seconds a corpse stops holding ground
#define GZ_OUT_GRACE        10      // seconds allowed outside the zone
#define GZ_ASSIST_WINDOW    15
#define GZ_MIN_ATTACKERS    1       // TESTING: one. Put back to 2.
#define GZ_MIN_DEFENDERS    1       // TESTING: one. Put back to 2.
#define GZ_FREE_CAPS        3       // undefended captures a group gets per day
#define GZ_MAX_ZONES        20      // most a single group may hold at once
#define GZ_MIN_ROLE         3       // Advisor and above may start a war
#define GZ_PANEL_TIME       6000    // how long the end scoreboard stays up

// Income per hour, paid into the group chest while a member is online.
#define GZ_INCOME_CITY      200000
#define GZ_INCOME_SUBURB    120000
#define GZ_INCOME_RURAL     60000

// Alpha on the radar: owned zones are visible, empty ones only hint at the grid.
#define GZ_ALPHA_OWNED      0x60
#define GZ_ALPHA_FREE       0x14

// Zones you are allowed to attack right now show red, so a group can see where
// it can strike before it commits. This is per player: the same square is your
// own colour to you and red to everyone else.
#define GZ_COL_OPEN         0xFF0000

// Sides are always red against blue. Two groups can easily pick the same colour
// for themselves, and in a firefight you have to know friend from foe at a
// glance -- the group names stay on the HUD so identity is not lost.
#define GZ_COL_ATK          0xFF2020
#define GZ_COL_DEF          0x2E7BFF

// A tick each second your side gains ground. Swap the id if it sits wrong.
#define GZ_SOUND_TICK       17802

#define GZ_CHAT_LIME        "{00FF00}"
#define GZ_CHAT_CALL        "{001CBA}"      // the attacker's call to arms
#define GZ_CHAT_ALARM       "{FF0000}"      // the defender's alarm

// Fighters are moved into their own world so no passer-by from freeroam can
// wander into the zone or be shot at through it.
#define GZ_WORLD_BASE       32000

#define GZ_ARENAS           3

enum e_gzarena
{
    gaName[12],
    gaInterior,
    Float:gaX,          // middle of the floor
    Float:gaY,
    Float:gaZ,
    Float:gaGap,        // how far apart the two lines stand
    Float:gaRoom        // beyond this from the middle is outside
}

static const gzArena[GZ_ARENAS][e_gzarena] = {
    {"Arena 1",  1,  1390.0,  -22.0, 1000.92, 14.0,  70.0},
    {"Arena 2", 15, -1398.0,  991.0, 1024.69, 12.0,  70.0},
    {"Arena 3",  0,  1348.0, 2148.0,   11.02, 20.0, 100.0}
};

enum e_gzwar
{
    zwState,            // 0 idle, 1 before the fighting, 2 fighting
    zwZone,
    zwAtk,              // attacking group
    zwDef,              // defending group
    zwGo,               // when the fighting starts; 0 while still waiting
    zwDeadline,         // give up waiting for the enemy at this time
    zwEnd,
    Float:zwMeter,      // 50 neutral, 100 attacker takes it, 0 defender holds
    zwShown,            // last status text pushed to the screen
    Float:zwGroundZ,    // height of whoever declared it, used to place the lines
    zwWinner,
    zwLead,
    zwArena,            // which of the arenas it is being fought in             // side in front last tick, so the HUD only redraws on a flip

    // Names and colours are looked up once when war is declared. The HUD is
    // rewritten every second and a SQL query per player per second would be
    // ruinous.
    zwAtkName[32],
    zwDefName[32],
    zwAtkCol,
    zwDefCol
}

new gzWarInfo[MAX_ZONE_WARS][e_gzwar];

new gzOwner[MAX_GZONES + 1];
new gzCaptured[MAX_GZONES + 1];
new gzProtected[MAX_GZONES + 1];
new gzWarOf[MAX_GZONES + 1];        // war index + 1, or 0
new gzHandle[MAX_GZONES + 1];

// War rosters. Stats live here rather than per player so a member who leaves
// still shows up on the scoreboard at the end.
new gzPartCount[MAX_ZONE_WARS];
new gzPartId[MAX_ZONE_WARS][GZ_MAX_PARTS];
new gzPartName[MAX_ZONE_WARS][GZ_MAX_PARTS][MAX_PLAYER_NAME];
new gzPartSide[MAX_ZONE_WARS][GZ_MAX_PARTS];
new gzPartK[MAX_ZONE_WARS][GZ_MAX_PARTS];
new gzPartA[MAX_ZONE_WARS][GZ_MAX_PARTS];
new gzPartD[MAX_ZONE_WARS][GZ_MAX_PARTS];
new gzPartHeld[MAX_ZONE_WARS][GZ_MAX_PARTS];

new pGZWar[MAX_PLAYERS];            // war index, or -1
new pGZSlot[MAX_PLAYERS];           // roster slot in that war
new pGZSide[MAX_PLAYERS];           // 0 attacker, 1 defender
new pGZLock[MAX_PLAYERS];           // dead until this time, so does not count
new pGZOutAt[MAX_PLAYERS];          // when they stepped out of the zone, or 0
new pGZBackAt[MAX_PLAYERS];         // when they stepped back in, or 0
new pGZOldTeam[MAX_PLAYERS];
new pGZOldColor[MAX_PLAYERS];
new pGZHitBy[MAX_PLAYERS][2];       // last two enemies to hurt them
new pGZHitAt[MAX_PLAYERS][2];
new bool:pGZGridShown[MAX_PLAYERS];
new pGZHadGod[MAX_PLAYERS];         // godmode was on before the war

// Textdraw slots. Every scoreboard cell is its own textdraw: a single
// multi-line one cannot carry a colour per row, and mixing the two styles made
// the columns drift out of line.
//
// A textdraw cannot be moved after it is created, so the MVP line -- which has
// to sit right under the last row -- gets one pre-made slot per row position.
// Recreating it instead would risk it drawing behind the black box.
#define GZ_PANEL_TOP        128.0
#define GZ_HEAD_TOP         134.0
#define GZ_ROW_TOP          152.0
#define GZ_ROW_STEP         13.0

#define GZTD_STATUS         0       // the big WAITING.. / STARTING: 20 / GO!
#define GZTD_BG             1       // ---- the war HUD ----
#define GZTD_ZONE           2
#define GZTD_TIMER          3
#define GZTD_ATK            4
#define GZTD_DEF            5
#define GZTD_BARBG          6
#define GZTD_BAR            7
#define GZTD_BACK           8       // the get back countdown
#define GZTD_LEAD           9       // group in front, big, under the box
#define GZTD_PCT            10       // its percentage, bigger still
#define GZTD_EBG            11      // ---- the end scoreboard ----
#define GZTD_ERESULT        12      // won or lost, from this player's side
#define GZTD_EHEAD          13      // 5 header cells
#define GZTD_EMVP           18      // GZ_MAX_ROWS candidate MVP positions
#define GZTD_EROW           (GZTD_EMVP + GZ_MAX_ROWS)
#define GZTD_COUNT          (GZTD_EROW + (GZ_MAX_ROWS * 5))

new PlayerText:gzTD[MAX_PLAYERS][GZTD_COUNT];
new bool:gzTDMade[MAX_PLAYERS];
new bool:gzHudUp[MAX_PLAYERS];
new bool:gzPanelUp[MAX_PLAYERS];

static const Float:gzColX[5]   = {136.0, 326.0, 380.0, 434.0, 486.0};
static const gzColAlign[5]     = {1, 3, 3, 3, 3};
static const gzColHead[5][10]  = {"Player", "Kills", "Assists", "Deaths", "Score"};

static const gzNoGroup[]     = "You are not in a group!";
static const gzNoRank[]      = "Only an Advisor or above can start a zone war!";
static const gzNoZone[]      = "You are not standing in a group zone!";
static const gzNotFree[]     = "Zones are freeroam only - you cannot do this from here!";
static const gzOwnZone[]     = "Your group already owns this zone!";
static const gzBusyZone[]    = "There is already a war going on in this zone!";
static const gzBusyGroup[]   = "Your group is already in a zone war!";
static const gzBusyEnemy[]   = "The owners of this zone are already in a war!";
static const gzTooFewUs[]    = "You do not have enough group members online to attack!";
static const gzNoWar[]       = "Your group is not in a zone war right now!";
static const gzFullWars[]    = "Too many zone wars are running, try again shortly!";
static const gzChestRank[]   = "Only a Co-Leader or above can withdraw from the chest!";

stock GZErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

// -----------------------------------------------------------------------------
//                                  the grid
// -----------------------------------------------------------------------------
stock GZoneBounds(zoneid, &Float:minx, &Float:miny, &Float:maxx, &Float:maxy)
{
    new col = (zoneid - 1) % GZ_COLS;
    new row = (zoneid - 1) / GZ_COLS;

    minx = GZ_ORIGIN + (col * GZ_SIZE);
    miny = GZ_ORIGIN + (row * GZ_SIZE);
    maxx = minx + GZ_SIZE;
    maxy = miny + GZ_SIZE;
    return 1;
}

stock GZoneAt(Float:x, Float:y)
{
    if(x < GZ_ORIGIN || y < GZ_ORIGIN) return 0;

    new col = floatround((x - GZ_ORIGIN) / GZ_SIZE, floatround_floor);
    new row = floatround((y - GZ_ORIGIN) / GZ_SIZE, floatround_floor);

    if(col < 0 || col >= GZ_COLS || row < 0 || row >= GZ_ROWS) return 0;
    return (row * GZ_COLS) + col + 1;
}

// Freeroam is world 0 with no minigame running on him. Everywhere else --
// cops and robbers above all, which is the same map in another world -- is
// somewhere a man happens to be standing on the same coordinates as a zone
// without being anywhere near it.
stock GZoneFreeroam(playerid)
{
    if(GetPlayerVirtualWorld(playerid) != 0) return 0;
    if(InDM[playerid] != 0) return 0;

    return 1;
}

stock GZoneOf(playerid)
{
    new Float:x, Float:y, Float:z;

    // Not in freeroam is not in a zone, whatever the coordinates say.
    if(!GZoneFreeroam(playerid)) return 0;

    GetPlayerPos(playerid, x, y, z);
    return GZoneAt(x, y);
}

stock GZoneCentre(zoneid, &Float:cx, &Float:cy)
{
    new Float:a, Float:b, Float:c, Float:d;
    GZoneBounds(zoneid, a, b, c, d);
    cx = (a + c) / 2.0;
    cy = (b + d) / 2.0;
    return 1;
}

// City squares earn most, the ring around them less, open country least.
stock GZoneIncome(zoneid)
{
    new Float:cx, Float:cy;
    GZoneCentre(zoneid, cx, cy);

    if(IsCityPos(cx, cy)) return GZ_INCOME_CITY;

    static const Float:cityx[3] = {1500.0, -2000.0, 2200.0};
    static const Float:cityy[3] = {-1700.0, 500.0, 1600.0};

    for(new i = 0; i < 3; i++)
    {
        new Float:dx = cx - cityx[i], Float:dy = cy - cityy[i];
        if(((dx * dx) + (dy * dy)) < (1600.0 * 1600.0)) return GZ_INCOME_SUBURB;
    }
    return GZ_INCOME_RURAL;
}

stock CountGroupZones(groupid)
{
    new n = 0;
    for(new z = 1; z <= MAX_GZONES; z++)
    {
        if(gzOwner[z] == groupid) n++;
    }
    return n;
}

stock GZoneColorFor(zoneid)
{
    if(gzOwner[zoneid] < 1) return (0x808080 << 8) | GZ_ALPHA_FREE;
    return (GetGroupColorFor(gzOwner[zoneid]) << 8) | GZ_ALPHA_OWNED;
}

// A zone with no owner, no war on it and no protection left is open to attack.
stock bool:GZoneVulnerable(zoneid)
{
    if(gzOwner[zoneid] < 1) return false;
    if(gzWarOf[zoneid] != 0) return false;
    if(gzProtected[zoneid] > gettime()) return false;
    return true;
}

// While a war is running the square keeps the current owner's colour for both
// sides, and only turns over when the war is decided.
stock GZoneColorSeenBy(playerid, zoneid)
{
    #pragma unused playerid
    if(gzOwner[zoneid] < 1) return (0x808080 << 8) | GZ_ALPHA_FREE;
    return GZoneColorFor(zoneid);
}

// Unowned, or owned with the protection run out and no war on it already.
stock bool:GZoneOpenToTake(zoneid)
{
    if(gzWarOf[zoneid] != 0) return false;
    if(gzOwner[zoneid] < 1) return true;
    return (gzProtected[zoneid] <= gettime());
}

// Your own squares stay still. Somebody else's pulse only while there is
// something you could do about them.
stock GZoneApplyFlash(playerid, zoneid)
{
    if(GZoneOpenToTake(zoneid) && gzOwner[zoneid] != pGroupID[playerid])
        GangZoneFlashForPlayer(playerid, gzHandle[zoneid], (GZ_COL_OPEN << 8) | GZ_ALPHA_OWNED);
    else
        GangZoneStopFlashForPlayer(playerid, gzHandle[zoneid]);

    return 1;
}

// Hiding first is what actually clears a flash; stopping it alone leaves the
// old red bleeding through the new colour.
stock GZoneRefresh(zoneid)
{
    GangZoneStopFlashForAll(gzHandle[zoneid]);

    foreach(new ii : Player)
    {
        GangZoneHideForPlayer(ii, gzHandle[zoneid]);
        GangZoneShowForPlayer(ii, gzHandle[zoneid], GZoneColorSeenBy(ii, zoneid));
        GZoneApplyFlash(ii, zoneid);
    }
    return 1;
}

// Called when a player's own group changes, since that flips every square
// between "ours" and "open to attack".
stock GZoneRedrawAllFor(playerid)
{
    for(new z = 1; z <= MAX_GZONES; z++)
    {
        GangZoneShowForPlayer(playerid, gzHandle[z], GZoneColorSeenBy(playerid, z));
        GZoneApplyFlash(playerid, z);
    }
    return 1;
}

// New arrivals need the whole grid drawn once; after that only changes matter.
stock GZoneShowGrid(playerid)
{
    if(pGZGridShown[playerid]) return 1;

    for(new z = 1; z <= MAX_GZONES; z++)
    {
        GangZoneShowForPlayer(playerid, gzHandle[z], GZoneColorSeenBy(playerid, z));
        GZoneApplyFlash(playerid, z);
    }

    pGZGridShown[playerid] = true;
    return 1;
}

// -----------------------------------------------------------------------------
//                              loading and saving
// -----------------------------------------------------------------------------
stock GZone_Init()
{
    new gq[128], Float:a, Float:b, Float:c, Float:d;

    for(new z = 1; z <= MAX_GZONES; z++)
    {
        GZoneBounds(z, a, b, c, d);
        gzHandle[z] = GangZoneCreate(a, b, c, d);
        gzOwner[z] = 0;
        gzCaptured[z] = 0;
        gzProtected[z] = 0;
        gzWarOf[z] = 0;
    }

    for(new w = 0; w < MAX_ZONE_WARS; w++) gzWarInfo[w][zwState] = 0;

    format(gq, sizeof(gq), "[GZONE] %d zones on the grid.", MAX_GZONES);
    print(gq);

    SetTimer("GZoneTick", 1000, true);
    SetTimer("ClearFloodBans", 120000, true);
    SetTimer("GZoneIncomeTick", 60000, true);
    return 1;
}

// Called after mysql_connect, not from GZone_Init -- at that point there is no
// database connection yet and every zone would come back unowned.
stock GZone_Load()
{
    new gq[128], loaded = 0;

    mysql_query(g_SQL_handle, "SELECT zone_id,group_id,captured_at,protected_until FROM groupzones", true);

    new rows = cache_num_rows(), taken[MAX_GZONES + 1];

    // Nothing in this loop may run another query: GetGroupColorFor() would
    // replace the active cache and every row after the first would be lost.
    for(new i = 0; i < rows; i++)
    {
        new z = cache_get_field_content_int(i, "zone_id");
        if(z < 1 || z > MAX_GZONES) continue;

        gzOwner[z] = cache_get_field_content_int(i, "group_id");
        gzCaptured[z] = cache_get_field_content_int(i, "captured_at");
        gzProtected[z] = cache_get_field_content_int(i, "protected_until");
        taken[loaded++] = z;
    }

    for(new i = 0; i < loaded; i++)
    {
        foreach(new ii : Player)
        {
            GangZoneShowForPlayer(ii, gzHandle[taken[i]], GZoneColorSeenBy(ii, taken[i]));
            GZoneApplyFlash(ii, taken[i]);
        }
    }

    format(gq, sizeof(gq), "[GZONE] %d of %d zones owned.", loaded, MAX_GZONES);
    print(gq);

    return 1;
}

stock GZoneSave(zoneid)
{
    new gq[256];
    mysql_format(g_SQL_handle, gq, sizeof(gq),
        "REPLACE INTO groupzones (zone_id,group_id,captured_at,protected_until) VALUES (%d,%d,%d,%d)",
        zoneid, gzOwner[zoneid], gzCaptured[zoneid], gzProtected[zoneid]);
    return MySQL_updateQuery(gq);
}

// -----------------------------------------------------------------------------
//                              the group chest
// -----------------------------------------------------------------------------
stock GetGroupChest(groupid)
{
    new gq[96], amount = 0;
    format(gq, sizeof(gq), "SELECT gChest FROM `groups` WHERE gID=%d", groupid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) amount = cache_get_field_content_int(0, "gChest");
    return amount;
}

stock AddGroupChest(groupid, amount)
{
    new gq[128];
    format(gq, sizeof(gq), "UPDATE `groups` SET gChest=GREATEST(0,gChest+%d) WHERE gID=%d", amount, groupid);
    return MySQL_updateQuery(gq);
}

// One line to everybody fighting this particular war, both sides. Another war
// running at the same time is a separate room and never sees it.
stock GZoneWarSay(w, const message[])
{
    foreach(new ii : Player)
    {
        if(pGZWar[ii] == w) SendClientMessage(ii, -1, message);
    }
    return 1;
}

stock GZoneBroadcastGroup(groupid, const message[])
{
    foreach(new ii : Player)
    {
        if(pGroupID[ii] == groupid) SendClientMessage(ii, -1, message);
    }
    return 1;
}

// A chat line is easy to miss mid-minigame, so the call also lands on screen.
// Gametext style 3 has no brackets and no hex, only the ~r~ style codes.
stock GZoneAlertGroup(groupid, text[])
{
    foreach(new ii : Player)
    {
        if(pGroupID[ii] == groupid) GameTextForPlayer(ii, text, 5000, 3);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                                 textdraws
// -----------------------------------------------------------------------------
stock GZoneMakeTD(playerid)
{
    new PlayerText:td;

    if(gzTDMade[playerid]) return 1;

    // ---- the big pre-war line ----
    td = CreatePlayerTextDraw(playerid, 320.0, 128.0, "WAITING..");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.58, 2.6);
    PlayerTextDrawAlignment(playerid, td, 2);
    PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 2);
    gzTD[playerid][GZTD_STATUS] = td;

    // ---- the war HUD ----
    td = CreatePlayerTextDraw(playerid, 240.0, 18.0, "_");
    PlayerTextDrawUseBox(playerid, td, 1);
    PlayerTextDrawBoxColor(playerid, td, 0x000000AA);
    PlayerTextDrawLetterSize(playerid, td, 0.0, 5.9);
    PlayerTextDrawTextSize(playerid, td, 400.0, 0.0);
    PlayerTextDrawColor(playerid, td, 0);
    gzTD[playerid][GZTD_BG] = td;

    td = CreatePlayerTextDraw(playerid, 248.0, 20.0, "ZONE 0");
    PlayerTextDrawFont(playerid, td, 2);
    PlayerTextDrawLetterSize(playerid, td, 0.27, 1.3);
    PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    gzTD[playerid][GZTD_ZONE] = td;

    td = CreatePlayerTextDraw(playerid, 392.0, 20.0, "10:00");
    PlayerTextDrawFont(playerid, td, 2);
    PlayerTextDrawLetterSize(playerid, td, 0.27, 1.3);
    PlayerTextDrawAlignment(playerid, td, 3);
    PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    gzTD[playerid][GZTD_TIMER] = td;

    td = CreatePlayerTextDraw(playerid, 248.0, 38.0, "-");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.19, 1.0);
    PlayerTextDrawColor(playerid, td, (GZ_COL_ATK << 8) | 0xFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    gzTD[playerid][GZTD_ATK] = td;

    td = CreatePlayerTextDraw(playerid, 392.0, 38.0, "-");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.19, 1.0);
    PlayerTextDrawAlignment(playerid, td, 3);
    PlayerTextDrawColor(playerid, td, (GZ_COL_DEF << 8) | 0xFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    gzTD[playerid][GZTD_DEF] = td;

    // The bar is two boxes stacked: blue fills the whole strip and red is drawn
    // over its left part, so the seam between them is the meter.
    td = CreatePlayerTextDraw(playerid, 248.0, 54.0, "_");
    PlayerTextDrawUseBox(playerid, td, 1);
    PlayerTextDrawBoxColor(playerid, td, (GZ_COL_DEF << 8) | 0xEE);
    PlayerTextDrawLetterSize(playerid, td, 0.0, 1.0);
    PlayerTextDrawTextSize(playerid, td, 392.0, 0.0);
    PlayerTextDrawColor(playerid, td, 0);
    gzTD[playerid][GZTD_BARBG] = td;

    td = CreatePlayerTextDraw(playerid, 248.0, 54.0, "_");
    PlayerTextDrawUseBox(playerid, td, 1);
    PlayerTextDrawBoxColor(playerid, td, (GZ_COL_ATK << 8) | 0xEE);
    PlayerTextDrawLetterSize(playerid, td, 0.0, 1.0);
    PlayerTextDrawTextSize(playerid, td, 320.0, 0.0);
    PlayerTextDrawColor(playerid, td, 0);
    gzTD[playerid][GZTD_BAR] = td;

    // Both of these sit under the box, big enough to read without looking away
    // from the fight.
    td = CreatePlayerTextDraw(playerid, 320.0, 164.0, "-");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.50, 2.3);
    PlayerTextDrawAlignment(playerid, td, 2);
    PlayerTextDrawColor(playerid, td, 0xFF0000FF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 2);
    gzTD[playerid][GZTD_BACK] = td;

    td = CreatePlayerTextDraw(playerid, 320.0, 66.0, "-");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.20, 1.0);
    PlayerTextDrawAlignment(playerid, td, 2);
    PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 2);
    gzTD[playerid][GZTD_LEAD] = td;

    // On the top line of the panel, centred between the zone number and the
    // clock. A textdraw cannot be moved once made, so this is where it lives.
    td = CreatePlayerTextDraw(playerid, 320.0, 19.0, "50 %");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.32, 1.5);
    PlayerTextDrawAlignment(playerid, td, 2);
    PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    gzTD[playerid][GZTD_PCT] = td;

    // ---- the end scoreboard ----
    td = CreatePlayerTextDraw(playerid, 122.0, GZ_PANEL_TOP, "_");
    PlayerTextDrawUseBox(playerid, td, 1);
    PlayerTextDrawBoxColor(playerid, td, 0x000000DC);
    PlayerTextDrawLetterSize(playerid, td, 0.0, 12.0);
    PlayerTextDrawTextSize(playerid, td, 519.0, 0.0);
    PlayerTextDrawColor(playerid, td, 0);
    gzTD[playerid][GZTD_EBG] = td;

    // Sits above the black box so it never covers a row, however long the
    // table turns out to be. The zone and who took it are said in chat, so the
    // box itself holds nothing but the table.
    td = CreatePlayerTextDraw(playerid, 320.0, 96.0, "-");
    PlayerTextDrawFont(playerid, td, 1);
    PlayerTextDrawLetterSize(playerid, td, 0.50, 2.3);
    PlayerTextDrawAlignment(playerid, td, 2);
    PlayerTextDrawColor(playerid, td, 0xFF0000FF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 2);
    gzTD[playerid][GZTD_ERESULT] = td;

    // CreatePlayerTextDraw takes a writable array, so the const header text has
    // to be copied into a local buffer first.
    new head[12];

    for(new c = 0; c < 5; c++)
    {
        format(head, sizeof(head), "%s", gzColHead[c]);
        td = CreatePlayerTextDraw(playerid, gzColX[c], GZ_HEAD_TOP, head);
        PlayerTextDrawFont(playerid, td, 2);
        PlayerTextDrawLetterSize(playerid, td, 0.23, 1.2);
        PlayerTextDrawAlignment(playerid, td, gzColAlign[c]);
        PlayerTextDrawColor(playerid, td, 0xBABABAFF);
        PlayerTextDrawSetShadow(playerid, td, 0);
        PlayerTextDrawSetOutline(playerid, td, 1);
        gzTD[playerid][GZTD_EHEAD + c] = td;
    }

    // One MVP line per possible last-row position; only one is ever shown.
    for(new r = 0; r < GZ_MAX_ROWS; r++)
    {
        td = CreatePlayerTextDraw(playerid, 320.0, GZ_ROW_TOP + (r * GZ_ROW_STEP) + 17.0, "-");
        PlayerTextDrawFont(playerid, td, 1);
        PlayerTextDrawLetterSize(playerid, td, 0.32, 1.6);
        PlayerTextDrawAlignment(playerid, td, 2);
        PlayerTextDrawColor(playerid, td, 0x00FF00FF);
        PlayerTextDrawSetShadow(playerid, td, 0);
        PlayerTextDrawSetOutline(playerid, td, 2);
        gzTD[playerid][GZTD_EMVP + r] = td;
    }

    // One textdraw per cell, all on the same row baseline, so the columns can
    // never drift apart no matter what the font does.
    for(new r = 0; r < GZ_MAX_ROWS; r++)
    {
        for(new c = 0; c < 5; c++)
        {
            td = CreatePlayerTextDraw(playerid, gzColX[c], GZ_ROW_TOP + (r * GZ_ROW_STEP), "-");
            PlayerTextDrawFont(playerid, td, 1);
            PlayerTextDrawLetterSize(playerid, td, 0.26, 1.3);
            PlayerTextDrawAlignment(playerid, td, gzColAlign[c]);
            PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
            PlayerTextDrawSetShadow(playerid, td, 0);
            PlayerTextDrawSetOutline(playerid, td, 1);
            gzTD[playerid][GZTD_EROW + (r * 5) + c] = td;
        }
    }

    gzTDMade[playerid] = true;
    return 1;
}

stock GZoneKillTD(playerid)
{
    if(!gzTDMade[playerid]) return 1;
    for(new i = 0; i < GZTD_COUNT; i++) PlayerTextDrawDestroy(playerid, gzTD[playerid][i]);
    gzTDMade[playerid] = false;
    gzHudUp[playerid] = false;
    gzPanelUp[playerid] = false;
    return 1;
}

// -----------------------------------------------------------------------------
//                            the big pre-war line
// -----------------------------------------------------------------------------
stock GZoneStatus(playerid, text[], color)
{
    GZoneMakeTD(playerid);
    PlayerTextDrawColor(playerid, gzTD[playerid][GZTD_STATUS], color);
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_STATUS], text);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_STATUS]);
    return 1;
}

stock GZoneStatusOff(playerid)
{
    if(!gzTDMade[playerid]) return 1;
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_STATUS]);
    return 1;
}

// Everyone behind the relay shares one address, which SA:MP reads as a flood.
// This file only ever holds SA:MP level and flood bans; player bans are in
// MySQL, so wiping it regularly is safe.
forward ClearFloodBans();
public ClearFloodBans()
{
    new File:f = fopen("samp.ban", io_write);
    if(f)
    {
        fclose(f);
        SendRconCommand("reloadbans");
    }
    return 1;
}

forward GZoneClearGo(playerid);
public GZoneClearGo(playerid)
{
    if(IsPlayerConnected(playerid)) GZoneStatusOff(playerid);
    return 1;
}

// -----------------------------------------------------------------------------
//                                  the war HUD
// -----------------------------------------------------------------------------
stock GZoneHudFor(playerid, w)
{
    new t[48];

    GZoneMakeTD(playerid);

    format(t, sizeof(t), "ZONE %d", gzWarInfo[w][zwZone]);
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_ZONE], t);
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_ATK], gzWarInfo[w][zwAtkName]);
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_DEF], gzWarInfo[w][zwDefName]);

    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_BG]);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_ZONE]);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_TIMER]);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_ATK]);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_DEF]);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_BARBG]);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_BAR]);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_PCT]);

    gzHudUp[playerid] = true;
    return 1;
}

stock GZoneHudOff(playerid)
{
    if(!gzTDMade[playerid]) return 1;
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_BG]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_ZONE]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_TIMER]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_ATK]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_DEF]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_BARBG]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_BAR]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_LEAD]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_PCT]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_BACK]);
    gzHudUp[playerid] = false;
    return 1;
}

// The bar runs from x=248 to x=392, so the seam sits at 248 + meter% of 144.
stock GZoneHudUpdate(playerid, w)
{
    if(!gzTDMade[playerid] || !gzHudUp[playerid]) return 1;

    new left = gzWarInfo[w][zwEnd] - gettime();
    if(left < 0) left = 0;

    new t[24];
    format(t, sizeof(t), "%02d:%02d", left / 60, left % 60);
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_TIMER], t);

    new Float:m = gzWarInfo[w][zwMeter];
    new Float:seam = 248.0 + ((m / 100.0) * 144.0);
    if(seam < 248.5) seam = 248.5;

    PlayerTextDrawTextSize(playerid, gzTD[playerid][GZTD_BAR], seam, 0.0);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_BAR]);

    // The name and the number always belong to whichever side is ahead.
    new lead = (m >= 50.0) ? 0 : 1;
    new pct = floatround(m);
    if(pct < 50) pct = 100 - pct;

    new col = (lead == 0) ? ((GZ_COL_ATK << 8) | 0xFF) : ((GZ_COL_DEF << 8) | 0xFF);

    format(t, sizeof(t), "%d %%", pct);
    PlayerTextDrawColor(playerid, gzTD[playerid][GZTD_PCT], col);
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_PCT], t);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_PCT]);
    return 1;
}

// -----------------------------------------------------------------------------
//                            joining and leaving a war
// -----------------------------------------------------------------------------
stock GZoneWarOfGroup(groupid)
{
    if(groupid < 1) return -1;
    for(new w = 0; w < MAX_ZONE_WARS; w++)
    {
        if(gzWarInfo[w][zwState] < 1 || gzWarInfo[w][zwState] > 2) continue;
        if(gzWarInfo[w][zwAtk] == groupid || gzWarInfo[w][zwDef] == groupid) return w;
    }
    return -1;
}

// Everybody in any war, for the footer count.
stock GZoneTotalPlayers()
{
    new n = 0;
    foreach(new ii : Player)
    {
        if(pGZWar[ii] != -1) n++;
    }
    return n;
}

stock GZoneCountSide(w, side)
{
    new n = 0;
    foreach(new ii : Player)
    {
        if(pGZWar[ii] == w && pGZSide[ii] == side) n++;
    }
    return n;
}

stock GZoneSlotFor(w, playerid, side)
{
    // Matched on name, not id: a player who left and came back gets his old
    // row with the stats wiped, rather than a second row on the scoreboard.
    for(new i = 0; i < gzPartCount[w]; i++)
    {
        if(gzPartId[w][i] == playerid) return i;

        if(strcmp(gzPartName[w][i], pName[playerid], true) == 0)
        {
            gzPartId[w][i] = playerid;
            gzPartSide[w][i] = side;
            gzPartK[w][i] = 0;
            gzPartA[w][i] = 0;
            gzPartD[w][i] = 0;
            gzPartHeld[w][i] = 0;
            return i;
        }
    }
    if(gzPartCount[w] >= GZ_MAX_PARTS) return -1;

    new i = gzPartCount[w]++;
    gzPartId[w][i] = playerid;
    format(gzPartName[w][i], MAX_PLAYER_NAME, "%s", pName[playerid]);
    gzPartSide[w][i] = side;
    gzPartK[w][i] = 0;
    gzPartA[w][i] = 0;
    gzPartD[w][i] = 0;
    gzPartHeld[w][i] = 0;
    return i;
}

// Both sides line up in the middle of the zone, four units apart and facing
// each other, so a war opens as a stand-off instead of a scramble.
stock GZoneSpawnPoint(w, playerid, &Float:x, &Float:y, &Float:z, &Float:ang)
{
    new a = gzWarInfo[w][zwArena], side = pGZSide[playerid], idx = 0;

    for(new i = 0; i < gzPartCount[w]; i++)
    {
        if(gzPartId[w][i] == playerid) break;
        if(gzPartSide[w][i] == side) idx++;
    }
    idx = idx % 10;

    // The floor height is known, so there is nothing left to guess at.
    x = gzArena[a][gaX] - 7.2 + (idx * 1.6);
    y = (side == 0) ? (gzArena[a][gaY] - gzArena[a][gaGap]) : (gzArena[a][gaY] + gzArena[a][gaGap]);
    z = gzArena[a][gaZ];
    ang = (side == 0) ? 0.0 : 180.0;
    return 1;
}

// Points the client's own spawn at the war line. Without this the first frame
// after a death is drawn at the player's saved position before the script's
// teleport lands, which is the flash of home everybody saw.
stock GZoneAimSpawn(playerid)
{
    if(pGZWar[playerid] == -1) return 1;

    new Float:x, Float:y, Float:z, Float:ang;
    GZoneSpawnPoint(pGZWar[playerid], playerid, x, y, z, ang);

    SetSpawnInfo(playerid, (pGZSide[playerid] == 0) ? 10 : 11, GetPlayerSkin(playerid),
        x, y, z, ang, 0, 0, 0, 0, 0, 0);
    return 1;
}

stock GZoneMoveToLine(playerid)
{
    if(pGZWar[playerid] == -1) return 1;

    new Float:x, Float:y, Float:z, Float:ang;
    GZoneSpawnPoint(pGZWar[playerid], playerid, x, y, z, ang);

    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 98.0);

    // The arena's own interior, in this war's own world. Two of the three are
    // proper interiors, where the outdoor map simply does not exist.
    SetPlayerInterior(playerid, gzArena[gzWarInfo[pGZWar[playerid]][zwArena]][gaInterior]);
    SetPlayerVirtualWorld(playerid, GZ_WORLD_BASE + pGZWar[playerid]);
    SetPlayerPos(playerid, x, y, z);
    SetPlayerFacingAngle(playerid, ang);
    return 1;
}

stock GZonePutInWar(playerid, w, side)
{
    new slot = GZoneSlotFor(w, playerid, side);
    if(slot == -1) return 0;

    pGZWar[playerid] = w;
    pGZSlot[playerid] = slot;
    pGZSide[playerid] = side;
    pGZLock[playerid] = 0;
    pGZHitBy[playerid][0] = INVALID_PLAYER_ID;
    pGZHitBy[playerid][1] = INVALID_PLAYER_ID;

    pGZOldTeam[playerid] = GetPlayerTeam(playerid);
    pGZOldColor[playerid] = GetPlayerColor(playerid);

    // Teams 10 and 11 are ours; the minigames only ever use 1, 2 and 255.
    SetPlayerTeam(playerid, (side == 0) ? 10 : 11);
    SetPlayerColor(playerid, ((side == 0) ? (GZ_COL_ATK << 8) : (GZ_COL_DEF << 8)) | 0xFF);

    // Godmode and a gunfight do not mix, so joining turns it off -- and the war
    // remembers it was on, so freeroam gets it back afterwards.
    if(GOD[playerid] == 1)
    {
        GOD[playerid] = 0;
        pGZHadGod[playerid] = 1;
        TextDrawHideForPlayer(playerid, godTD);
        GameTextForPlayer(playerid, "~r~GODMODE OFF~n~~w~for the zone war", 4000, 3);
    }

    GZoneAimSpawn(playerid);
    GZoneMoveToLine(playerid);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 98.0);

    // Godmode is off by the time this runs, which is what WSet_GiveActive
    // needs before it will hand anything over.
    WSet_GiveActive(playerid);

    SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY_E"You can only see Group Zone War chat here.");
    UpdateDMText();

    // Held on the line until GO, so nobody can walk off or open fire early.
    if(gzWarInfo[w][zwState] == 1) TogglePlayerControllable(playerid, false);
    if(gzWarInfo[w][zwState] == 2) GZoneHudFor(playerid, w);
    return 1;
}

// Puts the player back the way they were. The end scoreboard is deliberately
// left alone so it can stay on screen after the war is over.
stock GZoneRestore(playerid)
{
    if(pGZWar[playerid] == -1) return 1;

    new w = pGZWar[playerid], slot = pGZSlot[playerid];
    if(w >= 0 && slot >= 0 && slot < gzPartCount[w]) gzPartId[w][slot] = -1;

    pGZWar[playerid] = -1;
    pGZSlot[playerid] = -1;
    pGZOutAt[playerid] = 0;
    pGZBackAt[playerid] = 0;

    SetPlayerTeam(playerid, (pGZOldTeam[playerid] == NO_TEAM) ? 255 : pGZOldTeam[playerid]);
    if(pGZOldColor[playerid] != 0) SetPlayerColor(playerid, pGZOldColor[playerid]);

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    TogglePlayerControllable(playerid, true);

    // Whichever note was left -- the war's own or the shared one -- is read
    // here, so leaving by any road ends with godmode as it was.
    GodUnstash(playerid);

    // Godmode goes back to whatever it was before the war started.
    if(pGZHadGod[playerid] == 1)
    {
        new gq[128];

        pGZHadGod[playerid] = 0;
        GOD[playerid] = 1;

        // /god clears the weapons when it is switched on; giving it back has
        // to do the same, or the war loadout comes out with it.
        ResetPlayerWeapons(playerid);
        SetPlayerHealth(playerid, 9999);

        if(pRegID[playerid] > 0)
        {
            format(gq, sizeof(gq), "UPDATE players SET godmode=1 WHERE reg_id=%d", pRegID[playerid]);
            MySQL_updateQuery(gq);
        }

    }
    UpdateGodBadge(playerid);

    // The spawn was pointed at the war line; give the normal one back.
    SetSpawnInfo(playerid, 0, GetPlayerSkin(playerid), 324.2835, 2549.4883, 17.0000, 181.596, 0, 0, 0, 0, 0, 0);

    GZoneStatusOff(playerid);
    GZoneHudOff(playerid);
    UpdateDMText();
    return 1;
}

// -----------------------------------------------------------------------------
//                                  declaring
// -----------------------------------------------------------------------------
stock GZoneAnnounceWar(w)
{
    new line[144];

    // Attacker first, defender second, whoever started it.
    format(line, sizeof(line), ""GZ_CHAT_LIME"ZONE WAR: {%06x}%s "GZ_CHAT_LIME"vs {%06x}%s",
        gzWarInfo[w][zwAtkCol], gzWarInfo[w][zwAtkName], gzWarInfo[w][zwDefCol], gzWarInfo[w][zwDefName]);
    SendClientMessageToAll(-1, line);

    format(line, sizeof(line), ""GZ_CHAT_CALL"Your group is attacking "WHITE_E"ZONE #%d "GZ_CHAT_CALL"in %s. Type "WHITE_E"/gz2 "GZ_CHAT_CALL"to join.",
        gzWarInfo[w][zwZone], gzArena[gzWarInfo[w][zwArena]][gaName]);
    GZoneBroadcastGroup(gzWarInfo[w][zwAtk], line);
    GZoneAlertGroup(gzWarInfo[w][zwAtk], "~b~ZONE WAR~n~~w~type /gz2");

    if(gzWarInfo[w][zwDef] > 0)
    {
        format(line, sizeof(line), ""GZ_CHAT_ALARM"Your group is under attack in ZONE #%d, fought in %s. Type "WHITE_E"/gz2 "GZ_CHAT_ALARM"to join.",
            gzWarInfo[w][zwZone], gzArena[gzWarInfo[w][zwArena]][gaName]);
        GZoneBroadcastGroup(gzWarInfo[w][zwDef], line);
        GZoneAlertGroup(gzWarInfo[w][zwDef], "~r~UNDER ATTACK~n~~w~type /gz2");
    }
    return 1;
}

CMD:gz(playerid)
{
    // Said plainly, because "you are not standing in a group zone" would
    // be a lie to a man standing on top of one in another world.
    if(!GZoneFreeroam(playerid)) return GZErr(playerid, gzNotFree);

    if(pGroupID[playerid] < 1) return GZErr(playerid, gzNoGroup);
    if(pGroupRank[playerid] < GZ_MIN_ROLE) return GZErr(playerid, gzNoRank);

    new z = GZoneOf(playerid);
    if(z < 1) return GZErr(playerid, gzNoZone);
    if(gzOwner[z] == pGroupID[playerid]) return GZErr(playerid, gzOwnZone);
    if(gzWarOf[z] != 0) return GZErr(playerid, gzBusyZone);
    if(GZoneWarOfGroup(pGroupID[playerid]) != -1) return GZErr(playerid, gzBusyGroup);

    new line[160];

    if(CountGroupZones(pGroupID[playerid]) >= GZ_MAX_ZONES)
    {
        format(line, sizeof(line), "~y~YOUR GROUP HAS %d/%d ZONES", GZ_MAX_ZONES, GZ_MAX_ZONES);
        return GameTextForPlayer(playerid, line, 4000, 3);
    }

    // An empty square is simply taken; there is nobody there to fight.
    if(gzOwner[z] < 1)
    {
        new gname[512];
        gzOwner[z] = pGroupID[playerid];
        gzCaptured[z] = gettime();
        gzProtected[z] = gettime() + GZ_COOLDOWN;
        GZoneSave(z);
        GZoneRefresh(z);

        GetGroupNameFor(pGroupID[playerid], gname, sizeof(gname));
        new gcol = GetGroupColorFor(pGroupID[playerid]);
        format(line, sizeof(line), ""GZ_CHAT_LIME"ZONE CLAIMED: {%06x}%s "GZ_CHAT_LIME"takes over the empty zone: {%06x}#%d",
            gcol, gname, gcol, z);
        SendClientMessageToAll(-1, line);
        return 1;
    }

    if(gzProtected[z] > gettime())
    {
        new mins = (gzProtected[z] - gettime()) / 60;
        format(line, sizeof(line), "That zone is protected for another %d hour%s %d minute%s!",
            mins / 60, (mins / 60 == 1) ? ("") : ("s"), mins % 60, (mins % 60 == 1) ? ("") : ("s"));
        return GZErr(playerid, line);
    }

    if(GZoneWarOfGroup(gzOwner[z]) != -1) return GZErr(playerid, gzBusyEnemy);
    if(CountGroupOnline(pGroupID[playerid]) < GZ_MIN_ATTACKERS) return GZErr(playerid, gzTooFewUs);

    new w = -1;
    for(new i = 0; i < MAX_ZONE_WARS; i++)
    {
        if(gzWarInfo[i][zwState] == 0) { w = i; break; }
    }
    if(w == -1) return GZErr(playerid, gzFullWars);

    gzWarInfo[w][zwState] = 1;
    gzWarInfo[w][zwZone] = z;
    gzWarInfo[w][zwAtk] = pGroupID[playerid];
    gzWarInfo[w][zwDef] = gzOwner[z];
    gzWarInfo[w][zwGo] = 0;
    gzWarInfo[w][zwDeadline] = gettime() + GZ_WAIT_TIME;
    gzWarInfo[w][zwEnd] = 0;
    gzWarInfo[w][zwMeter] = 50.0;
    gzWarInfo[w][zwShown] = -999;
    gzWarInfo[w][zwWinner] = 0;

    // Three arenas taking turns, so the same one is not fought in every time.
    gzWarInfo[w][zwArena] = random(GZ_ARENAS);
    gzWarInfo[w][zwGroundZ] = 0.0;
    gzWarInfo[w][zwLead] = -1;
    gzPartCount[w] = 0;
    gzWarOf[z] = w + 1;

    // Looked up once here so nothing downstream has to touch the database.
    new gname[96];

    GetGroupNameFor(gzWarInfo[w][zwAtk], gname, sizeof(gname));
    StripHexCodes(gname, sizeof(gname));
    format(gzWarInfo[w][zwAtkName], 32, "%s", gname);
    gzWarInfo[w][zwAtkCol] = GetGroupColorFor(gzWarInfo[w][zwAtk]);

    if(gzWarInfo[w][zwDef] > 0)
    {
        GetGroupNameFor(gzWarInfo[w][zwDef], gname, sizeof(gname));
        StripHexCodes(gname, sizeof(gname));
        format(gzWarInfo[w][zwDefName], 32, "%s", gname);
        gzWarInfo[w][zwDefCol] = GetGroupColorFor(gzWarInfo[w][zwDef]);
    }
    else
    {
        format(gzWarInfo[w][zwDefName], 32, "NOBODY");
        gzWarInfo[w][zwDefCol] = 0xBABABA;
    }

    GZoneRefresh(z);
    GZoneAnnounceWar(w);

    GZonePutInWar(playerid, w, 0);
    return 1;
}

CMD:gz2(playerid)
{
    if(pGroupID[playerid] < 1) return GZErr(playerid, gzNoGroup);

    new w = GZoneWarOfGroup(pGroupID[playerid]);
    if(w == -1) return GZErr(playerid, gzNoWar);

    // Already in? Put them back on the line rather than scolding them.
    if(pGZWar[playerid] == w)
    {
        if(gzWarInfo[w][zwState] == 1) GZoneMoveToLine(playerid);
        return 1;
    }

    new side = (gzWarInfo[w][zwAtk] == pGroupID[playerid]) ? 0 : 1;
    if(!GZonePutInWar(playerid, w, side)) return GZErr(playerid, "The zone war is full!");
    return 1;
}

// -----------------------------------------------------------------------------
//                              start, finish, capture
// -----------------------------------------------------------------------------
// A group only gets so many free captures a day, so nobody farms a dead group.
stock GZoneTakeFreeCap(groupid)
{
    new gq[160], day = gettime() / 86400, used = 0, storedday = 0;

    format(gq, sizeof(gq), "SELECT gCapsDay,gCapsUsed FROM `groups` WHERE gID=%d", groupid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0)
    {
        storedday = cache_get_field_content_int(0, "gCapsDay");
        used = cache_get_field_content_int(0, "gCapsUsed");
    }
    if(storedday != day) used = 0;
    if(used >= GZ_FREE_CAPS) return 0;

    format(gq, sizeof(gq), "UPDATE `groups` SET gCapsDay=%d,gCapsUsed=%d WHERE gID=%d", day, used + 1, groupid);
    MySQL_updateQuery(gq);
    return 1;
}

forward GZoneStartWar(w);
forward GZoneEndWar(w, winner);
forward GZoneShowResult(playerid, w);

GZoneStartWar(w)
{
    gzWarInfo[w][zwState] = 2;
    gzWarInfo[w][zwGo] = gettime();
    gzWarInfo[w][zwEnd] = gettime() + GZ_WAR_TIME;

    foreach(new ii : Player)
    {
        if(pGZWar[ii] != w) continue;
        TogglePlayerControllable(ii, true);
        GZoneStatus(ii, "GO!", 0x00FF00FF);
        GZoneHudFor(ii, w);
        SetTimerEx("GZoneClearGo", 1500, false, "i", ii);
    }
    return 1;
}

// Straying out of the square during a war gives ten seconds to get back in.
// Rejoining afterwards is allowed, but the roster slot is gone, so the stats
// start again from nothing.
stock GZoneOutOfZone(playerid, bool:inside, now)
{
    new t[32];

    if(inside)
    {
        if(pGZOutAt[playerid] == 0) return 1;

        // The warning hangs around a moment so it reads as "you made it".
        if(pGZBackAt[playerid] == 0) pGZBackAt[playerid] = now;

        if((now - pGZBackAt[playerid]) >= 2)
        {
            pGZOutAt[playerid] = 0;
            pGZBackAt[playerid] = 0;
            GZoneStatusOff(playerid);
            PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_BACK]);
        }
        return 1;
    }

    pGZBackAt[playerid] = 0;
    if(pGZOutAt[playerid] == 0) pGZOutAt[playerid] = now;

    new left = GZ_OUT_GRACE - (now - pGZOutAt[playerid]);

    if(left <= 0)
    {
        new w = pGZWar[playerid];

        pGZOutAt[playerid] = 0;
        PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_BACK]);
        GZoneRestore(playerid);

        GameTextForPlayer(playerid, "~r~YOU STAYED OUT OF ZONE", 5000, 3);

        new line[144];
        format(line, sizeof(line), ""GZ_CHAT_ALARM"You left the fight for ZONE #%d. Type "WHITE_E"/gz2 "GZ_CHAT_ALARM"to rejoin.",
            gzWarInfo[w][zwZone]);
        SendClientMessage(playerid, -1, line);
        return 1;
    }

    GZoneStatus(playerid, "OUT OF THE FIGHT", 0xFFFF00FF);

    format(t, sizeof(t), "GET BACK: %d", left);
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_BACK], t);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_BACK]);
    return 1;
}

forward WSet_GiveActive(playerid);
forward VehHealthTick(playerid);
forward WSetDMTick(playerid);
forward HitMarkerTick(playerid);   // base_weapons.pwn, included after this

// -----------------------------------------------------------------------------
//                            the godmode badge
// -----------------------------------------------------------------------------
// It lives here because the one second tick below is what keeps it honest --
// hooking every minigame entry and exit in the main script would have meant
// dozens of call sites, and any one of them missed leaves the badge stuck.

new pGodBadge[MAX_PLAYERS];         // 0 hidden, 1 enabled, 2 disabled

stock GodBadgeWanted(playerid)
{
    if(pLogged[playerid] == false) return 0;

    // Nothing on screen while the player is in something competitive.
    if(pGZWar[playerid] != -1) return 0;
    if(InDM[playerid] != 0) return 0;
    if(doingStunt[playerid] != 0) return 0;
    if(InEvent[playerid] != 0) return 0;
    if(InDuel[playerid] != -1) return 0;
    if(ParticipatingWar[playerid] == 1) return 0;

    return (GOD[playerid] == 1) ? 1 : 2;
}

stock UpdateGodBadge(playerid)
{
    new want = GodBadgeWanted(playerid);
    if(want == pGodBadge[playerid]) return 1;

    pGodBadge[playerid] = want;

    // Neither panel is drawn any more -- Void asked for both off the screen.
    //
    // This is where the badge actually lives. Six shows were taken out of the
    // gamemode and this one was missed, so GODMODE ENABLED came straight back
    // the next time the state changed.
    //
    // The bookkeeping above stays, so a later decision to show something has
    // somewhere to hang; the label over his head is untouched and is what
    // other players see.
    #pragma unused want

    TextDrawHideForPlayer(playerid, godTD);
    TextDrawHideForPlayer(playerid, godOffTD);
    return 1;
}

// -----------------------------------------------------------------------------
//                                  the tick
// -----------------------------------------------------------------------------
forward GZoneTick();
public GZoneTick()
{
    new now = gettime(), t[32];

    foreach(new ii : Player)
    {
        UpdateGodBadge(ii);
        VehHealthTick(ii);
        HitMarkerTick(ii);
        WSetDMTick(ii);
    }

    // A zone quietly becomes attackable when its protection runs out, so the
    // map has to be redrawn at that moment or it keeps lying.
    for(new z = 1; z <= MAX_GZONES; z++)
    {
        if(gzProtected[z] == 0) continue;
        if(gzProtected[z] > now) continue;
        gzProtected[z] = 0;
        GZoneRefresh(z);
    }

    for(new w = 0; w < MAX_ZONE_WARS; w++)
    {
        // ---- before the fighting ----
        if(gzWarInfo[w][zwState] == 1)
        {
            new atkin = GZoneCountSide(w, 0), defin = GZoneCountSide(w, 1);

            // The clock only starts once both sides have somebody there.
            if(gzWarInfo[w][zwGo] == 0 && atkin >= 1 && defin >= 1)
                gzWarInfo[w][zwGo] = now + GZ_START_TIME;

            if(gzWarInfo[w][zwGo] == 0)
            {
                new wait = gzWarInfo[w][zwDeadline] - now;
                if(wait < 0) wait = 0;

                format(t, sizeof(t), "WAITING: %d", wait);
                foreach(new ii : Player)
                {
                    if(pGZWar[ii] == w) GZoneStatus(ii, t, (wait <= 10) ? 0xFF0000FF : 0xFFFFFFFF);
                }

                if(now >= gzWarInfo[w][zwDeadline])
                {
                    new line[144];

                    // Whoever failed to turn up loses the zone by default.
                    if(atkin < 1)
                    {
                        format(line, sizeof(line), ""GZ_CHAT_LIME"ZONE #%d "WHITE_E"was not attacked.", gzWarInfo[w][zwZone]);
                        SendClientMessageToAll(-1, line);
                        gzWarInfo[w][zwEnd] = now;
                        GZoneEndWar(w, 2);
                    }
                    else if(defin < GZ_MIN_DEFENDERS && gzWarInfo[w][zwDef] > 0
                        && GZoneTakeFreeCap(gzWarInfo[w][zwAtk]))
                    {
                        format(line, sizeof(line), ""GZ_CHAT_LIME"ZONE #%d "WHITE_E"was left undefended.", gzWarInfo[w][zwZone]);
                        SendClientMessageToAll(-1, line);
                        gzWarInfo[w][zwEnd] = now;
                        GZoneEndWar(w, 1);
                    }
                    else GZoneStartWar(w);
                }
                continue;
            }

            new left = gzWarInfo[w][zwGo] - now;
            if(left <= 0) { GZoneStartWar(w); continue; }

            if(gzWarInfo[w][zwShown] != left)
            {
                gzWarInfo[w][zwShown] = left;
                format(t, sizeof(t), "STARTING: %d", left);
                foreach(new ii : Player)
                {
                    if(pGZWar[ii] == w) GZoneStatus(ii, t, (left <= 3) ? 0xFF0000FF : 0xFFFF00FF);
                }
            }
            continue;
        }

        if(gzWarInfo[w][zwState] != 2) continue;

        // ---- fighting ----
        new atk = 0, def = 0, z = gzWarInfo[w][zwZone], ar = gzWarInfo[w][zwArena];

        foreach(new ii : Player)
        {
            if(pGZWar[ii] != w) continue;

            // /fr, a DM, a duel, an event -- any of them means they are gone.
            if(InDM[ii] != 0 || doingStunt[ii] != 0 || InEvent[ii] != 0
                || InDuel[ii] != -1 || GetPVarInt(ii, "ParticipatingHG") == 1)
            {
                GZoneRestore(ii);
                GameTextForPlayer(ii, "~r~YOU LEFT THE ZONE WAR", 4000, 3);
                continue;
            }

            new bool:inside = (GetPlayerInterior(ii) == gzArena[ar][gaInterior]
                && GetPlayerVirtualWorld(ii) == GZ_WORLD_BASE + w
                && IsPlayerInRangeOfPoint(ii, gzArena[ar][gaRoom], gzArena[ar][gaX], gzArena[ar][gaY], gzArena[ar][gaZ]));

            // A corpse is not out of bounds, it is just dead.
            if(pGZLock[ii] <= now) GZoneOutOfZone(ii, inside, now);
            if(pGZWar[ii] != w) continue;

            if(!inside || pGZLock[ii] > now) continue;

            if(pGZSide[ii] == 0) atk++; else def++;
            if(pGZSlot[ii] >= 0) gzPartHeld[w][pGZSlot[ii]]++;
        }

        // The meter follows whoever has more bodies on the ground, capped so a
        // huge group cannot flip a zone in seconds.
        new delta = atk - def;
        if(delta > 5) delta = 5;
        if(delta < -5) delta = -5;

        gzWarInfo[w][zwMeter] += (delta * 0.20);
        if(gzWarInfo[w][zwMeter] > 100.0) gzWarInfo[w][zwMeter] = 100.0;
        if(gzWarInfo[w][zwMeter] < 0.0) gzWarInfo[w][zwMeter] = 0.0;

        // A tick only for the side that gained ground this second, so the sound
        // itself tells you which way the zone is going.
        // No sound on the meter. It used the same sample as the hit marker and
        // fired every second the meter moved, so it read as phantom hits.
        foreach(new ii : Player)
        {
            if(pGZWar[ii] != w) continue;
            GZoneHudUpdate(ii, w);
        }

        // Whoever still has somebody left in the war takes it.
        new atkleft = GZoneCountSide(w, 0), defleft = GZoneCountSide(w, 1);
        if(atkleft < 1) { GZoneEndWar(w, 2); continue; }
        if(defleft < 1 && gzWarInfo[w][zwDef] > 0) { GZoneEndWar(w, 1); continue; }

        if(gzWarInfo[w][zwMeter] >= 100.0) { GZoneEndWar(w, 1); continue; }
        if(gzWarInfo[w][zwMeter] <= 0.0)   { GZoneEndWar(w, 2); continue; }
        if(now >= gzWarInfo[w][zwEnd])
        {
            // Whoever is ahead on the meter when the clock runs out takes it.
            // Dead level goes to the defender, who was already holding it.
            GZoneEndWar(w, (gzWarInfo[w][zwMeter] > 50.0) ? 1 : 2);
            continue;
        }
    }
    return 1;
}

// winner: 1 attacker took the zone, 2 defender held it.
GZoneEndWar(w, winner)
{
    new line[160], z = gzWarInfo[w][zwZone];

    gzWarInfo[w][zwWinner] = winner;

    // The zone number carries the winner's colour too.
    if(winner == 1)
    {
        gzOwner[z] = gzWarInfo[w][zwAtk];
        gzCaptured[z] = gettime();
        format(line, sizeof(line), ""GZ_CHAT_LIME"ZONE WAR: {%06x}%s "GZ_CHAT_LIME"takes over the zone: {%06x}#%d",
            gzWarInfo[w][zwAtkCol], gzWarInfo[w][zwAtkName], gzWarInfo[w][zwAtkCol], z);
    }
    else
    {
        format(line, sizeof(line), ""GZ_CHAT_LIME"ZONE WAR: {%06x}%s "GZ_CHAT_LIME"keeps the zone: {%06x}#%d",
            gzWarInfo[w][zwDefCol], gzWarInfo[w][zwDefName], gzWarInfo[w][zwDefCol], z);
    }

    gzProtected[z] = gettime() + GZ_COOLDOWN;
    gzWarOf[z] = 0;
    GZoneSave(z);
    GZoneRefresh(z);
    SendClientMessageToAll(-1, line);

    // Scoreboard first, then hand everybody back their colour and team. The
    // panel is not part of GZoneRestore, so it survives on screen.
    new parts[GZ_MAX_PARTS], pcount = 0;
    foreach(new ii : Player)
    {
        if(pGZWar[ii] == w && pcount < GZ_MAX_PARTS) parts[pcount++] = ii;
    }

    for(new i = 0; i < pcount; i++)
    {
        GZoneStatusOff(parts[i]);
        GZoneHudOff(parts[i]);
        GZoneShowResult(parts[i], w);
    }
    for(new i = 0; i < pcount; i++)
    {
        GZoneRestore(parts[i]);
        SetTimerEx("GZoneSendHome", GZ_PANEL_TIME, false, "i", parts[i]);
    }

    gzWarInfo[w][zwState] = 0;
    gzPartCount[w] = 0;
    return 1;
}

stock GZoneScoreOf(w, i)
{
    return (gzPartK[w][i] * 3) + gzPartA[w][i] + (gzPartHeld[w][i] / 10);
}

forward GZonePanelOff(playerid);
public GZonePanelOff(playerid)
{
    if(!IsPlayerConnected(playerid) || !gzTDMade[playerid]) return 1;

    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_EBG]);
    PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_ERESULT]);
    for(new c = 0; c < 5; c++) PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_EHEAD + c]);
    for(new r = 0; r < GZ_MAX_ROWS; r++) PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_EMVP + r]);
    for(new i = 0; i < GZ_MAX_ROWS * 5; i++) PlayerTextDrawHide(playerid, gzTD[playerid][GZTD_EROW + i]);

    gzPanelUp[playerid] = false;
    return 1;
}

GZoneShowResult(playerid, w)
{
    new order[GZ_MAX_PARTS], n = gzPartCount[w];
    new t[96];

    GZoneMakeTD(playerid);
    GZonePanelOff(playerid);

    // Decided on the group that won, not on the side flag. A player who left
    // and rejoined could be carrying a stale side, and it is the group that
    // actually holds the zone afterwards.
    new wingroup = (gzWarInfo[w][zwWinner] == 1) ? gzWarInfo[w][zwAtk] : gzWarInfo[w][zwDef];

    if(wingroup > 0 && pGroupID[playerid] == wingroup)
    {
        format(t, sizeof(t), "YOUR GROUP WON THE ZONE WAR");
        PlayerTextDrawColor(playerid, gzTD[playerid][GZTD_ERESULT], 0x00FF00FF);
    }
    else
    {
        format(t, sizeof(t), "YOUR GROUP LOST THE ZONE WAR");
        PlayerTextDrawColor(playerid, gzTD[playerid][GZTD_ERESULT], 0xFF0000FF);
    }
    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_ERESULT], t);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_ERESULT]);

    // Highest score first, so the top of the table is the best performance.
    for(new i = 0; i < n; i++) order[i] = i;
    for(new i = 0; i < n; i++)
    {
        for(new j = i + 1; j < n; j++)
        {
            if(GZoneScoreOf(w, order[j]) > GZoneScoreOf(w, order[i]))
            {
                new tmp = order[i]; order[i] = order[j]; order[j] = tmp;
            }
        }
    }

    // Up to ten a side gets roomy rows on every other slot; a bigger war packs
    // them onto every slot with smaller type rather than spilling off screen.
    new rows = (n > GZ_MAX_ROWS) ? GZ_MAX_ROWS : n;
    new bool:crowded = (rows > (GZ_MAX_ROWS / 2));
    new step = crowded ? 1 : 2;
    new bool:overflow = (n > GZ_MAX_ROWS);
    new listed = overflow ? (rows - 1) : rows;

    new Float:lsx = crowded ? 0.24 : 0.30;
    new Float:lsy = crowded ? 1.25 : 1.60;

    for(new r = 0; r < listed; r++)
    {
        new i = order[r], slot = r * step;
        new rcol = ((gzPartSide[w][i] == 0) ? (GZ_COL_ATK << 8) : (GZ_COL_DEF << 8)) | 0xFF;

        if(gzPartId[w][i] != -1) format(t, sizeof(t), "%s(%d)", gzPartName[w][i], gzPartId[w][i]);
        else format(t, sizeof(t), "%s", gzPartName[w][i]);

        for(new c = 0; c < 5; c++)
        {
            new PlayerText:cell = gzTD[playerid][GZTD_EROW + (slot * 5) + c];

            // Column 0 keeps the name already in t; the rest overwrite it.
            switch(c)
            {
                case 1: format(t, sizeof(t), "%d", gzPartK[w][i]);
                case 2: format(t, sizeof(t), "%d", gzPartA[w][i]);
                case 3: format(t, sizeof(t), "%d", gzPartD[w][i]);
                case 4: format(t, sizeof(t), "%d", GZoneScoreOf(w, i));
            }

            PlayerTextDrawLetterSize(playerid, cell, lsx, lsy);
            PlayerTextDrawColor(playerid, cell, rcol);
            PlayerTextDrawSetString(playerid, cell, t);
            PlayerTextDrawShow(playerid, cell);
        }
    }

    // Anyone past the last row is summed up on one line, lowest scores first
    // to be cut since the table is already sorted.
    if(overflow)
    {
        new slot = listed * step;
        format(t, sizeof(t), "+ %d more", n - listed);

        PlayerTextDrawLetterSize(playerid, gzTD[playerid][GZTD_EROW + (slot * 5)], lsx, lsy);
        PlayerTextDrawColor(playerid, gzTD[playerid][GZTD_EROW + (slot * 5)], 0xBABABAFF);
        PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_EROW + (slot * 5)], t);
        PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_EROW + (slot * 5)]);
    }

    // The MVP line and the bottom of the box both follow the last row used, so
    // a small war gets a small panel instead of a half-empty one.
    new last = (rows > 0) ? ((rows - 1) * step) : 0;

    if(listed > 0) format(t, sizeof(t), "MVP: %s", gzPartName[w][order[0]]);
    else format(t, sizeof(t), "NOBODY FOUGHT");

    PlayerTextDrawSetString(playerid, gzTD[playerid][GZTD_EMVP + last], t);
    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_EMVP + last]);

    new Float:bottom = GZ_ROW_TOP + (last * GZ_ROW_STEP) + 40.0;
    PlayerTextDrawLetterSize(playerid, gzTD[playerid][GZTD_EBG], 0.0, (bottom - GZ_PANEL_TOP) / 10.0);

    PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_EBG]);
    for(new c = 0; c < 5; c++) PlayerTextDrawShow(playerid, gzTD[playerid][GZTD_EHEAD + c]);

    gzPanelUp[playerid] = true;
    return 1;
}

// -----------------------------------------------------------------------------
//                                zone income
// -----------------------------------------------------------------------------
forward GZoneIncomeTick();
public GZoneIncomeTick()
{
    new earned[MAX_GZONES + 1], seen[MAX_GZONES + 1], count = 0;

    // A zone only pays while somebody from the group is actually playing.
    for(new z = 1; z <= MAX_GZONES; z++)
    {
        if(gzOwner[z] < 1) continue;
        if(CountGroupOnline(gzOwner[z]) < 1) continue;

        new gid = gzOwner[z], at = -1;
        for(new i = 0; i < count; i++)
        {
            if(seen[i] == gid) { at = i; break; }
        }
        if(at == -1) { at = count++; seen[at] = gid; earned[at] = 0; }

        earned[at] += (GZoneIncome(z) / 60);
    }

    for(new i = 0; i < count; i++)
    {
        if(earned[i] > 0) AddGroupChest(seen[i], earned[i]);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                                  /gzinfo
// -----------------------------------------------------------------------------
CMD:gzinfo(playerid)
{
    if(!GZoneFreeroam(playerid)) return GZErr(playerid, gzNotFree);

    new z = GZoneOf(playerid);
    if(z < 1) return GZErr(playerid, gzNoZone);

    new s[900], row[200], gname[512], title[64];

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"ZONE #%d", z);

    format(row, sizeof(row), ""WHITE_E"Zone - {00FF00}#%d\n", z);
    strcat(s, row);

    if(gzOwner[z] < 1)
    {
        strcat(s, ""WHITE_E"Owner - "GREY_E"nobody, type /gz to claim it\n");
    }
    else
    {
        GetGroupNameFor(gzOwner[z], gname, sizeof(gname));
        format(row, sizeof(row), ""WHITE_E"Owner - {%06x}%s\n", GetGroupColorFor(gzOwner[z]), gname);
        strcat(s, row);
        format(row, sizeof(row), ""WHITE_E"Members online - {00FF00}%d\n", CountGroupOnline(gzOwner[z]));
        strcat(s, row);

        new held = (gettime() - gzCaptured[z]) / 86400;
        if(gzCaptured[z] == 0) format(row, sizeof(row), ""WHITE_E"Held for - "GREY_E"-\n");
        else if(held < 1) format(row, sizeof(row), ""WHITE_E"Held for - {00FF00}less than a day\n");
        else format(row, sizeof(row), ""WHITE_E"Held for - {00FF00}%d day%s\n", held, (held == 1) ? ("") : ("s"));
        strcat(s, row);
    }

    format(row, sizeof(row), ""WHITE_E"Income - {00FF00}$%s"WHITE_E"/h\n", ToCurrency(GZoneIncome(z)));
    strcat(s, row);

    if(gzWarOf[z] != 0)
    {
        new w = gzWarOf[z] - 1, an[512];
        GetGroupNameFor(gzWarInfo[w][zwAtk], an, sizeof(an));
        format(row, sizeof(row), ""WHITE_E"Status - "RED_E"under attack by {%06x}%s\n", GetGroupColorFor(gzWarInfo[w][zwAtk]), an);
    }
    else if(gzProtected[z] > gettime())
    {
        new mins = (gzProtected[z] - gettime()) / 60;
        format(row, sizeof(row), ""WHITE_E"Status - {00FF00}protected "WHITE_E"(%dh %dm)\n", mins / 60, mins % 60);
    }
    else format(row, sizeof(row), ""WHITE_E"Status - "RED_E"vulnerable\n");
    strcat(s, row);

    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, title, s, "Close", "");
    return 1;
}

// Filled in for the group stats panel, which lives in base_grouppanel.pwn and
// is included before this file -- hence the forward declaration over there.
GroupZonesFill(groupid)
{
    new row[96], count = 0, total = 0;
    new size = sizeof(gZoneText);

    gZoneText[0] = EOS;

    // One zone per line, the way Void wants the panel to read.
    for(new z = 1; z <= MAX_GZONES; z++)
    {
        if(gzOwner[z] != groupid) continue;

        count++;
        total += GZoneIncome(z);

        format(row, sizeof(row), ""WHITE_E"%d. "GREY_E"# {00FF00}%d\n", count, z);
        if(strlen(gZoneText) < (size - 60)) strcat(gZoneText, row);
    }

    if(count == 0)
    {
        format(gZoneText, size, ""GREY_E"none\n");
        return 0;
    }

    format(row, sizeof(row), "\n"WHITE_E"Zones Income: {00FF00}$%s"WHITE_E"/h\n", ToCurrency(total));
    if(strlen(gZoneText) < (size - 60)) strcat(gZoneText, row);
    return count;
}

CMD:gzones(playerid)
{
    if(pGroupID[playerid] < 1) return GZErr(playerid, gzNoGroup);

    new s[1600], row[160], total = 0, count = 0;

    strcat(s, ""GREY_E"Zone\tIncome\tStatus\n");

    for(new z = 1; z <= MAX_GZONES; z++)
    {
        if(gzOwner[z] != pGroupID[playerid]) continue;

        count++;
        total += GZoneIncome(z);

        new st[48];
        if(gzWarOf[z] != 0) format(st, sizeof(st), ""RED_E"under attack");
        else if(gzProtected[z] > gettime()) format(st, sizeof(st), "{00FF00}protected");
        else format(st, sizeof(st), ""GREY_E"vulnerable");

        format(row, sizeof(row), ""WHITE_E"#%d\t$%s/h\t%s\n", z, ToCurrency(GZoneIncome(z)), st);
        if(strlen(s) < 1400) strcat(s, row);
    }

    if(count == 0)
        return GameTextForPlayer(playerid, "~y~your group owns no zones", 4000, 3);

    format(row, sizeof(row), "\n"WHITE_E"Zones - {00FF00}%d"WHITE_E"/%d, total income - {00FF00}$%s"WHITE_E"/h", count, GZ_MAX_ZONES, ToCurrency(total));
    strcat(s, row);

    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"Group Zones", s, "Close", "");
    return 1;
}

// -----------------------------------------------------------------------------
//                                  /gchest
// -----------------------------------------------------------------------------
CMD:gchest(playerid, params[])
{
    if(pGroupID[playerid] < 1) return GZErr(playerid, gzNoGroup);

    new what[16], amount, line[160];

    if(sscanf(params, "s[16]d", what, amount))
    {
        new s[600], row[160], gname[512];
        GetGroupNameFor(pGroupID[playerid], gname, sizeof(gname));

        format(row, sizeof(row), "{%06x}%s\n\n", GetGroupColorFor(pGroupID[playerid]), gname);
        strcat(s, row);
        format(row, sizeof(row), ""WHITE_E"Chest - {00FF00}$%s\n", ToCurrency(GetGroupChest(pGroupID[playerid])));
        strcat(s, row);

        new income = 0;
        for(new z = 1; z <= MAX_GZONES; z++)
        {
            if(gzOwner[z] == pGroupID[playerid]) income += GZoneIncome(z);
        }
        format(row, sizeof(row), ""WHITE_E"Zone income - {00FF00}$%s"WHITE_E"/h\n\n", ToCurrency(income));
        strcat(s, row);

        strcat(s, ""YELLOW_E"/gchest deposit (amount)\n");
        strcat(s, ""YELLOW_E"/gchest withdraw (amount)\n");

        ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"Group Chest", s, "Close", "");
        return 1;
    }

    if(amount < 1) return GZErr(playerid, "Enter an amount above zero!");

    if(!strcmp(what, "deposit", true))
    {
        if(pCash[playerid] < amount) return GZErr(playerid, "You do not have that much on you!");

        GivePlayerCash(playerid, -amount);
        AddGroupChest(pGroupID[playerid], amount);

        format(line, sizeof(line), ""GROUP" {%06x}%s"WHITE_E"(%d) put {00FF00}$%s "WHITE_E"into the group chest.",
            pColor[playerid], pName[playerid], playerid, ToCurrency(amount));
        return GZoneBroadcastGroup(pGroupID[playerid], line);
    }

    if(!strcmp(what, "withdraw", true))
    {
        if(pGroupRank[playerid] < 5) return GZErr(playerid, gzChestRank);
        if(GetGroupChest(pGroupID[playerid]) < amount) return GZErr(playerid, "The group chest does not hold that much!");

        AddGroupChest(pGroupID[playerid], -amount);
        GivePlayerCash(playerid, amount);

        format(line, sizeof(line), ""GROUP" {%06x}%s"WHITE_E"(%d) took {00FF00}$%s "WHITE_E"out of the group chest.",
            pColor[playerid], pName[playerid], playerid, ToCurrency(amount));
        return GZoneBroadcastGroup(pGroupID[playerid], line);
    }

    return GZErr(playerid, "Use /gchest deposit or /gchest withdraw!");
}

CMD:gzcmds(playerid)
{
    new s[900];
    strcat(s, ""GREY_E"Group Zone Commands:\n\n");
    strcat(s, ""YELLOW_E"/gzinfo\t\t"WHITE_E"Details of the zone you are standing in.\n");
    strcat(s, ""YELLOW_E"/gz\t\t\t"WHITE_E"Claim an empty zone, or declare war on an owned one. (Co-Leader+)\n");
    strcat(s, ""YELLOW_E"/gz2\t\t\t"WHITE_E"Join the zone war your group is fighting.\n");
    strcat(s, ""YELLOW_E"/gzones\t\t"WHITE_E"Every zone your group holds and what it earns.\n");
    strcat(s, ""YELLOW_E"/gchest\t\t"WHITE_E"The group chest that zone income is paid into.\n");
    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"Group Zones", s, "Close", "");
    return 1;
}

// -----------------------------------------------------------------------------
//                              callback plumbing
// -----------------------------------------------------------------------------
stock GZone_OnConnect(playerid)
{
    pGZWar[playerid] = -1;
    pGZSlot[playerid] = -1;
    pGZSide[playerid] = 0;
    pGZLock[playerid] = 0;
    pGZOutAt[playerid] = 0;
    pGZBackAt[playerid] = 0;
    pGZOldTeam[playerid] = 255;
    pGZOldColor[playerid] = 0;
    pGZHitBy[playerid][0] = INVALID_PLAYER_ID;
    pGZHitBy[playerid][1] = INVALID_PLAYER_ID;
    pGZGridShown[playerid] = false;
    pGZHadGod[playerid] = 0;
    pGodBadge[playerid] = 0;
    gzTDMade[playerid] = false;
    gzHudUp[playerid] = false;
    gzPanelUp[playerid] = false;
    return 1;
}

stock GZone_OnDisconnect(playerid)
{
    if(pGZWar[playerid] != -1)
    {
        new w = pGZWar[playerid], slot = pGZSlot[playerid];
        if(w >= 0 && slot >= 0 && slot < gzPartCount[w]) gzPartId[w][slot] = -1;
        pGZWar[playerid] = -1;
        pGZSlot[playerid] = -1;
    }
    GZoneKillTD(playerid);
    pGZGridShown[playerid] = false;
    return 1;
}

stock GZone_OnSpawn(playerid)
{
    // Repair for an earlier build that hid every object for war players and
    // did not always hand them back. Harmless when nothing was ever hidden.
    Streamer_ToggleAllItems(playerid, STREAMER_TYPE_OBJECT, 1);

    GZoneShowGrid(playerid);
    GZoneRedrawAllFor(playerid);

    if(pGZWar[playerid] == -1) return 1;

    new w = pGZWar[playerid];
    if(gzWarInfo[w][zwState] < 1 || gzWarInfo[w][zwState] > 2)
    {
        GZoneRestore(playerid);
        return 1;
    }

    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, GZ_WORLD_BASE + w);

    // The rest of OnPlayerSpawn still has its say about where the player goes,
    // so the move back to the line waits until it is done.
    SetTimerEx("GZoneRespawn", 150, false, "i", playerid);

    if(gzWarInfo[w][zwState] == 2 && !gzHudUp[playerid]) GZoneHudFor(playerid, w);
    return 1;
}

forward GZoneRespawn(playerid);
public GZoneRespawn(playerid)
{
    if(!IsPlayerConnected(playerid) || pGZWar[playerid] == -1) return 1;

    new w = pGZWar[playerid];
    if(gzWarInfo[w][zwState] < 1 || gzWarInfo[w][zwState] > 2) return 1;

    GZoneMoveToLine(playerid);
    if(gzWarInfo[w][zwState] == 1) TogglePlayerControllable(playerid, false);
    return WSet_GiveActive(playerid);
}

stock GZone_OnDeath(playerid, killerid)
{
    if(pGZWar[playerid] == -1) return 1;

    new w = pGZWar[playerid], now = gettime();
    if(gzWarInfo[w][zwState] != 2) return 1;

    pGZLock[playerid] = now + GZ_DEATH_LOCK;
    if(pGZSlot[playerid] >= 0) gzPartD[w][pGZSlot[playerid]]++;

    new kline[144];

    if(killerid != INVALID_PLAYER_ID && pGZWar[killerid] == w && pGZSide[killerid] != pGZSide[playerid])
    {
        if(pGZSlot[killerid] >= 0) gzPartK[w][pGZSlot[killerid]]++;

        new kcol = (pGZSide[killerid] == 0) ? GZ_COL_ATK : GZ_COL_DEF;
        format(kline, sizeof(kline), "{%06x}%s(%d) killed %s(%d)",
            kcol, pName[killerid], killerid, pName[playerid], playerid);
    }
    else
    {
        format(kline, sizeof(kline), "{BABABA}%s(%d) died", pName[playerid], playerid);
    }
    GZoneWarSay(w, kline);

    // Whoever softened them up, as long as it was not the killer.
    for(new i = 0; i < 2; i++)
    {
        new helper = pGZHitBy[playerid][i];
        if(helper == INVALID_PLAYER_ID || helper == killerid) continue;
        if(pGZWar[helper] != w || pGZSide[helper] == pGZSide[playerid]) continue;
        if((now - pGZHitAt[playerid][i]) > GZ_ASSIST_WINDOW) continue;
        if(pGZSlot[helper] >= 0) gzPartA[w][pGZSlot[helper]]++;
        break;
    }

    pGZHitBy[playerid][0] = INVALID_PLAYER_ID;
    pGZHitBy[playerid][1] = INVALID_PLAYER_ID;

    // Set now, while the body is still on the ground, so the respawn itself
    // happens on the line rather than being corrected afterwards.
    GZoneAimSpawn(playerid);
    return 1;
}

stock GZone_OnDamage(playerid, damagedid)
{
    if(damagedid == INVALID_PLAYER_ID || playerid == INVALID_PLAYER_ID) return 1;
    if(pGZWar[playerid] == -1 || pGZWar[playerid] != pGZWar[damagedid]) return 1;
    if(pGZSide[playerid] == pGZSide[damagedid]) return 1;

    if(pGZHitBy[damagedid][0] == playerid)
    {
        pGZHitAt[damagedid][0] = gettime();
        return 1;
    }

    pGZHitBy[damagedid][1] = pGZHitBy[damagedid][0];
    pGZHitAt[damagedid][1] = pGZHitAt[damagedid][0];
    pGZHitBy[damagedid][0] = playerid;
    pGZHitAt[damagedid][0] = gettime();
    return 1;
}
