// =============================================================================
//                            The admin panel, in game
// =============================================================================
// Modelled on the UIF tool Void showed: a dark window with tabs across the top,
// who is on duty, what the staff have been doing, and the players themselves
// one click away from being dealt with.
//
// It is built out of *player* textdraws, so every admin has his own copy and
// the numbers on it are his own. Nothing here is a new power: every button
// calls the ordinary command, which does its own checking of rank and target.
// A panel that could do something /kick cannot would be a second set of rules
// to keep in step, and the pair would drift apart within a month.
//
// The counting comes from `adminlog`, the table every staff command already
// writes to -- so the figures are the real ones, not a tally kept in memory
// that a restart would lose.

#define AP_LINES            14      // rows down the left
#define AP_SIDE             8       // buttons or figures down the right
#define AP_TABS             4

#define AP_TAB_DASH         0
#define AP_TAB_PLAYERS      1
#define AP_TAB_FEED         2
#define AP_TAB_REPORTS      3

// The palette: the server's ground, its amber, and the red that means this
// takes something away from somebody.
#define AP_GROUND           0x0B1013E6
#define AP_AMBER            0xFFC300FF
#define AP_WHITE            0xEDEFF2FF
#define AP_GREY             0x7A828CFF
#define AP_RED              0xFF2A1FFF
#define AP_GREEN            0x3BBD44FF
#define AP_BLUE             0x33AEEFFF

new PlayerText:gApBg[MAX_PLAYERS];
new PlayerText:gApBar[MAX_PLAYERS];
new PlayerText:gApCard[MAX_PLAYERS];
new PlayerText:gApTitle[MAX_PLAYERS];
new PlayerText:gApWho[MAX_PLAYERS];
new PlayerText:gApClose[MAX_PLAYERS];
new PlayerText:gApTab[MAX_PLAYERS][AP_TABS];
new PlayerText:gApHead[MAX_PLAYERS];
new PlayerText:gApSideHead[MAX_PLAYERS];
new PlayerText:gApLine[MAX_PLAYERS][AP_LINES];
new PlayerText:gApSide[MAX_PLAYERS][AP_SIDE];
new PlayerText:gApNav[MAX_PLAYERS][2];
new PlayerText:gApFoot[MAX_PLAYERS];

new bool:gApMade[MAX_PLAYERS];
new bool:gApOpen[MAX_PLAYERS];
new gApTabAt[MAX_PLAYERS];
new gApPage[MAX_PLAYERS];
new gApSel[MAX_PLAYERS];            // the player the buttons act on
new gApArm[MAX_PLAYERS];            // a ban asked for, waiting to be confirmed
new gApRow[MAX_PLAYERS][AP_LINES];  // which player each row is showing

static const gApTabName[AP_TABS][12] = {"DASHBOARD", "PLAYERS", "FEED", "REPORTS"};

// The gamemode's own GetPlayerAdminLevelName is written further down the file
// than this one is included, and PAWN will not call forward -- so the ranks are
// named here. They have to match /setlevel.
stock Ap_Rank(level, out[], size)
{
    switch(level)
    {
        case 1..5: format(out, size, "Admin %d", level);
        case 6: format(out, size, "Senior Admin");
        case 7: format(out, size, "Lead Admin");
        case 8: format(out, size, "Server Manager");
        case 9: format(out, size, "Server Director");
        case 10: format(out, size, "Server Founder");
        default: format(out, size, "Player");
    }

    return 1;
}

// How long ago, in the shortest form that is still true.
stock Ap_Ago(seconds, out[], size)
{
    if(seconds < 60) format(out, size, "%ds", seconds);
    else if(seconds < 3600) format(out, size, "%dm", seconds / 60);
    else if(seconds < 86400) format(out, size, "%dh", seconds / 3600);
    else format(out, size, "%dd", seconds / 86400);

    return 1;
}

// -----------------------------------------------------------------------------
//                                  building it
// -----------------------------------------------------------------------------

stock Ap_Line(playerid, Float:x, Float:y, text[], colour, Float:sx, Float:sy, bool:click)
{
    new PlayerText:t = CreatePlayerTextDraw(playerid, x, y, text);

    PlayerTextDrawFont(playerid, t, 1);
    PlayerTextDrawLetterSize(playerid, t, sx, sy);
    PlayerTextDrawColor(playerid, t, colour);
    PlayerTextDrawSetShadow(playerid, t, 0);
    PlayerTextDrawSetOutline(playerid, t, 1);
    PlayerTextDrawBackgroundColor(playerid, t, 0x000000AA);
    PlayerTextDrawSetProportional(playerid, t, 1);

    if(click)
    {
        PlayerTextDrawTextSize(playerid, t, x + 120.0, 10.0);
        PlayerTextDrawSetSelectable(playerid, t, 1);
    }

    return _:t;
}

stock Ap_Build(playerid)
{
    if(gApMade[playerid]) return 1;

    // The window itself.
    gApBg[playerid] = CreatePlayerTextDraw(playerid, 78.0, 104.0, "_");
    PlayerTextDrawFont(playerid, gApBg[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gApBg[playerid], 0.0, 21.6);
    PlayerTextDrawTextSize(playerid, gApBg[playerid], 562.0, 0.0);
    PlayerTextDrawUseBox(playerid, gApBg[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gApBg[playerid], AP_GROUND);
    PlayerTextDrawColor(playerid, gApBg[playerid], 0);

    // The strip behind the title, a shade lighter.
    gApBar[playerid] = CreatePlayerTextDraw(playerid, 78.0, 104.0, "_");
    PlayerTextDrawFont(playerid, gApBar[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gApBar[playerid], 0.0, 2.6);
    PlayerTextDrawTextSize(playerid, gApBar[playerid], 562.0, 0.0);
    PlayerTextDrawUseBox(playerid, gApBar[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gApBar[playerid], 0x16202AE6);
    PlayerTextDrawColor(playerid, gApBar[playerid], 0);

    gApCard[playerid] = CreatePlayerTextDraw(playerid, 396.0, 138.0, "_");
    PlayerTextDrawFont(playerid, gApCard[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gApCard[playerid], 0.0, 14.2);
    PlayerTextDrawTextSize(playerid, gApCard[playerid], 558.0, 0.0);
    PlayerTextDrawUseBox(playerid, gApCard[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gApCard[playerid], 0x121A22E6);
    PlayerTextDrawColor(playerid, gApCard[playerid], 0);

    gApTitle[playerid] = PlayerText:Ap_Line(playerid, 86.0, 108.0, "LRF ~y~ADMIN PANEL", AP_WHITE, 0.23, 1.1, false);
    gApWho[playerid] = PlayerText:Ap_Line(playerid, 400.0, 110.0, "_", AP_AMBER, 0.17, 0.9, false);
    gApClose[playerid] = PlayerText:Ap_Line(playerid, 548.0, 108.0, "X", AP_RED, 0.26, 1.1, true);
    PlayerTextDrawTextSize(playerid, gApClose[playerid], 560.0, 12.0);

    // The tabs.
    new Float:tx = 88.0;

    for(new i = 0; i < AP_TABS; i++)
    {
        new label[12];

        format(label, sizeof(label), "%s", gApTabName[i]);

        gApTab[playerid][i] = PlayerText:Ap_Line(playerid, tx, 126.0, label, AP_GREY, 0.16, 0.9, true);
        PlayerTextDrawTextSize(playerid, gApTab[playerid][i], tx + 56.0, 10.0);

        tx += 62.0;
    }

    gApHead[playerid] = PlayerText:Ap_Line(playerid, 88.0, 142.0, "_", AP_AMBER, 0.15, 0.9, false);
    gApSideHead[playerid] = PlayerText:Ap_Line(playerid, 404.0, 141.0, "_", AP_AMBER, 0.15, 0.9, false);

    // The rows, and the column of buttons beside them.
    for(new i = 0; i < AP_LINES; i++)
    {
        gApLine[playerid][i] = PlayerText:Ap_Line(playerid, 88.0, 155.0 + (i * 9.8), "_", AP_WHITE, 0.14, 0.85, true);
        PlayerTextDrawTextSize(playerid, gApLine[playerid][i], 404.0, 10.0);
    }

    for(new i = 0; i < AP_SIDE; i++)
    {
        gApSide[playerid][i] = PlayerText:Ap_Line(playerid, 404.0, 152.0 + (i * 12.2), "_", AP_WHITE, 0.15, 0.9, true);
        PlayerTextDrawTextSize(playerid, gApSide[playerid][i], 554.0, 11.0);
    }

    gApNav[playerid][0] = PlayerText:Ap_Line(playerid, 96.0, 288.0, "< BACK", AP_BLUE, 0.15, 0.9, true);
    PlayerTextDrawTextSize(playerid, gApNav[playerid][0], 138.0, 10.0);

    gApNav[playerid][1] = PlayerText:Ap_Line(playerid, 148.0, 288.0, "NEXT >", AP_BLUE, 0.15, 0.9, true);
    PlayerTextDrawTextSize(playerid, gApNav[playerid][1], 190.0, 10.0);

    gApFoot[playerid] = PlayerText:Ap_Line(playerid, 238.0, 289.0, "_", AP_GREY, 0.13, 0.8, false);

    gApMade[playerid] = true;
    return 1;
}

stock Ap_Show(playerid, bool:show)
{
    if(!gApMade[playerid]) return 0;

    if(show)
    {
        PlayerTextDrawShow(playerid, gApBg[playerid]);
        PlayerTextDrawShow(playerid, gApBar[playerid]);
        PlayerTextDrawShow(playerid, gApCard[playerid]);
        PlayerTextDrawShow(playerid, gApTitle[playerid]);
        PlayerTextDrawShow(playerid, gApWho[playerid]);
        PlayerTextDrawShow(playerid, gApClose[playerid]);
        PlayerTextDrawShow(playerid, gApHead[playerid]);
        PlayerTextDrawShow(playerid, gApSideHead[playerid]);
        PlayerTextDrawShow(playerid, gApFoot[playerid]);

        for(new i = 0; i < AP_TABS; i++) PlayerTextDrawShow(playerid, gApTab[playerid][i]);
        for(new i = 0; i < AP_LINES; i++) PlayerTextDrawShow(playerid, gApLine[playerid][i]);
        for(new i = 0; i < AP_SIDE; i++) PlayerTextDrawShow(playerid, gApSide[playerid][i]);
        for(new i = 0; i < 2; i++) PlayerTextDrawShow(playerid, gApNav[playerid][i]);
    }
    else
    {
        PlayerTextDrawHide(playerid, gApBg[playerid]);
        PlayerTextDrawHide(playerid, gApBar[playerid]);
        PlayerTextDrawHide(playerid, gApCard[playerid]);
        PlayerTextDrawHide(playerid, gApTitle[playerid]);
        PlayerTextDrawHide(playerid, gApWho[playerid]);
        PlayerTextDrawHide(playerid, gApClose[playerid]);
        PlayerTextDrawHide(playerid, gApHead[playerid]);
        PlayerTextDrawHide(playerid, gApSideHead[playerid]);
        PlayerTextDrawHide(playerid, gApFoot[playerid]);

        for(new i = 0; i < AP_TABS; i++) PlayerTextDrawHide(playerid, gApTab[playerid][i]);
        for(new i = 0; i < AP_LINES; i++) PlayerTextDrawHide(playerid, gApLine[playerid][i]);
        for(new i = 0; i < AP_SIDE; i++) PlayerTextDrawHide(playerid, gApSide[playerid][i]);
        for(new i = 0; i < 2; i++) PlayerTextDrawHide(playerid, gApNav[playerid][i]);
    }

    return 1;
}

// -----------------------------------------------------------------------------
//                              what goes in them
// -----------------------------------------------------------------------------

stock Ap_SetLine(playerid, i, text[], colour)
{
    if(i < 0 || i >= AP_LINES) return 0;

    PlayerTextDrawSetString(playerid, gApLine[playerid][i], text);
    PlayerTextDrawColor(playerid, gApLine[playerid][i], colour);
    PlayerTextDrawShow(playerid, gApLine[playerid][i]);
    return 1;
}

stock Ap_SetSide(playerid, i, text[], colour)
{
    if(i < 0 || i >= AP_SIDE) return 0;

    PlayerTextDrawSetString(playerid, gApSide[playerid][i], text);
    PlayerTextDrawColor(playerid, gApSide[playerid][i], colour);
    PlayerTextDrawShow(playerid, gApSide[playerid][i]);
    return 1;
}

stock Ap_Clear(playerid)
{
    for(new i = 0; i < AP_LINES; i++)
    {
        gApRow[playerid][i] = INVALID_PLAYER_ID;
        Ap_SetLine(playerid, i, "_", AP_WHITE);
    }

    for(new i = 0; i < AP_SIDE; i++) Ap_SetSide(playerid, i, "_", AP_WHITE);
}

// -----------------------------------------------------------------------------
//                                  dashboard
// -----------------------------------------------------------------------------
// Who is on duty, what has been handed out this week, and the last few things
// anybody did.

stock Ap_Dashboard(playerid)
{
    new t[160], n = 0;

    PlayerTextDrawSetString(playerid, gApHead[playerid], "ADMINS ONLINE");
    PlayerTextDrawSetString(playerid, gApSideHead[playerid], "LAST 7 DAYS");

    // Highest rank first. This was player-id order, which put the Founder
    // underneath whoever happened to connect before him.
    new list[MAX_PLAYERS], ln = 0;

    foreach(new i : Player)
    {
        if(pAdmin[i] < 1) continue;

        list[ln++] = i;
    }

    // Never more than a handful, so the simplest sort that is obviously right.
    for(new a = 0; a < ln; a++)
    {
        for(new b = a + 1; b < ln; b++)
        {
            if(pAdmin[list[b]] > pAdmin[list[a]])
            {
                new swap = list[a];

                list[a] = list[b];
                list[b] = swap;
            }
        }
    }

    for(new k = 0; k < ln && n < 6; k++)
    {
        // Hidden staff are on the list for staff eyes only -- which is the
        // only place this list is ever drawn.
        new i = list[k], rank[24];

        Ap_Rank(pAdmin[i], rank, sizeof(rank));

        format(t, sizeof(t), "~y~%s~w~(%d)  ~g~%s%s", pName[i], i,
            rank, (pHidden[i]) ? (" ~r~[hidden]") : (""));

        Ap_SetLine(playerid, n++, t, AP_WHITE);
    }

    if(!n) Ap_SetLine(playerid, n++, "~r~Nobody. You are on your own.", AP_WHITE);

    n++;    // a blank line

    // The feed underneath: the last few staff actions, from the log.
    Ap_SetLine(playerid, n++, "~y~RECENT STAFF ACTIONS", AP_AMBER);

    mysql_query(g_SQL_handle,
        "SELECT command,admin,player,time FROM adminlog ORDER BY time DESC LIMIT 6", true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows && n < AP_LINES; i++)
    {
        new cmd[24], adm[26], who[26], when[16];

        cache_get_field_content(i, "command", cmd, g_SQL_handle, sizeof(cmd));
        cache_get_field_content(i, "admin", adm, g_SQL_handle, sizeof(adm));
        cache_get_field_content(i, "player", who, g_SQL_handle, sizeof(who));

        Ap_Ago(gettime() - cache_get_field_content_int(i, "time"), when, sizeof(when));

        if(who[0] == EOS || !strcmp(who, "*")) format(t, sizeof(t), "~w~%s  ~y~%s   ~g~%s ago", adm, cmd, when);
        else format(t, sizeof(t), "~w~%s  ~y~%s ~w~%s   ~g~%s ago", adm, cmd, who, when);

        Ap_SetLine(playerid, n++, t, AP_WHITE);
    }

    if(!rows) Ap_SetLine(playerid, n++, "~w~Nothing yet.", AP_GREY);

    // The week's punishments, counted from the same log.
    mysql_query(g_SQL_handle,
        "SELECT command, COUNT(*) AS n FROM adminlog \
WHERE time > UNIX_TIMESTAMP() - 604800 GROUP BY command", true);

    new kicks = 0, jails = 0, mutes = 0, bans = 0, warns = 0, mbans = 0, other = 0;
    new crows = cache_num_rows();

    for(new i = 0; i < crows; i++)
    {
        new cmd[24];

        cache_get_field_content(i, "command", cmd, g_SQL_handle, sizeof(cmd));

        new c = cache_get_field_content_int(i, "n");

        if(!strcmp(cmd, "KICK", true)) kicks += c;
        else if(!strcmp(cmd, "JAIL", true)) jails += c;
        else if(!strcmp(cmd, "MUTE", true)) mutes += c;
        else if(!strcmp(cmd, "WARN", true)) warns += c;
        else if(!strcmp(cmd, "MBAN", true) || !strcmp(cmd, "MGBAN", true)) mbans += c;
        else if(!strcmp(cmd, "BAN", true) || !strcmp(cmd, "PERMABAN", true)) bans += c;
        else other += c;
    }

    #pragma unused kicks

    format(t, sizeof(t), "~w~MG Bans  ~y~%d", mbans);   Ap_SetSide(playerid, 0, t, AP_WHITE);
    format(t, sizeof(t), "~w~Jails    ~y~%d", jails);   Ap_SetSide(playerid, 1, t, AP_WHITE);
    format(t, sizeof(t), "~w~Mutes    ~y~%d", mutes);   Ap_SetSide(playerid, 2, t, AP_WHITE);
    format(t, sizeof(t), "~w~Warns    ~y~%d", warns);   Ap_SetSide(playerid, 3, t, AP_WHITE);
    format(t, sizeof(t), "~w~Bans     ~r~%d", bans);    Ap_SetSide(playerid, 4, t, AP_WHITE);
    format(t, sizeof(t), "~w~Other    ~p~%d", other);   Ap_SetSide(playerid, 5, t, AP_WHITE);

    format(t, sizeof(t), "~w~Players  ~g~%d", Iter_Count(Player));
    Ap_SetSide(playerid, 6, t, AP_WHITE);

    Ap_SetSide(playerid, 7, "_", AP_WHITE);

    PlayerTextDrawSetString(playerid, gApFoot[playerid], "The figures come from the staff log.");
    return 1;
}

// -----------------------------------------------------------------------------
//                                   players
// -----------------------------------------------------------------------------

stock Ap_Players(playerid)
{
    new t[160], n = 0, skip = gApPage[playerid] * AP_LINES, seen = 0;

    PlayerTextDrawSetString(playerid, gApHead[playerid], "PLAYERS -- CLICK ONE");

    foreach(new i : Player)
    {
        if(seen++ < skip) continue;
        if(n >= AP_LINES) break;

        new tag[24];

        if(pAdmin[i] > 0)
        {
            new rank[24];

            Ap_Rank(pAdmin[i], rank, sizeof(rank));
            format(tag, sizeof(tag), "~y~%s", rank);
        }
        else if(pPremium[i] > 0) format(tag, sizeof(tag), "~p~VIP %d", pPremium[i]);
        else tag = "~w~player";

        format(t, sizeof(t), "%s~w~%s(%d)   %s   ~g~$%d",
            (gApSel[playerid] == i) ? ("~y~> ") : ("  "), pName[i], i, tag, GetPlayerMoney(i));

        gApRow[playerid][n] = i;
        Ap_SetLine(playerid, n++, t, AP_WHITE);
    }

    while(n < AP_LINES) { gApRow[playerid][n] = INVALID_PLAYER_ID; Ap_SetLine(playerid, n++, "_", AP_WHITE); }

    // The buttons act on whoever is picked, and say so.
    if(gApSel[playerid] == INVALID_PLAYER_ID || !IsPlayerConnected(gApSel[playerid]))
    {
        gApSel[playerid] = INVALID_PLAYER_ID;

        PlayerTextDrawSetString(playerid, gApSideHead[playerid], "PICK A PLAYER");

        for(new i = 0; i < AP_SIDE; i++) Ap_SetSide(playerid, i, "_", AP_GREY);
    }
    else
    {
        new who[32];

        format(who, sizeof(who), "%s(%d)", pName[gApSel[playerid]], gApSel[playerid]);
        PlayerTextDrawSetString(playerid, gApSideHead[playerid], who);

        Ap_SetSide(playerid, 0, "~b~SPECTATE", AP_BLUE);
        Ap_SetSide(playerid, 1, "~b~GO TO HIM", AP_BLUE);
        Ap_SetSide(playerid, 2, "~w~CHECK", AP_WHITE);
        Ap_SetSide(playerid, 3, "~w~FREEZE", AP_WHITE);
        Ap_SetSide(playerid, 4, "~y~MUTE 10 MIN", AP_AMBER);
        Ap_SetSide(playerid, 5, "~y~JAIL 5 MIN", AP_AMBER);
        Ap_SetSide(playerid, 6, "~r~KICK", AP_RED);

        if(gApArm[playerid] == gApSel[playerid])
            Ap_SetSide(playerid, 7, "~r~BAN -- PRESS AGAIN", AP_RED);
        else
            Ap_SetSide(playerid, 7, "~r~BAN", AP_RED);
    }

    format(t, sizeof(t), "Page %d  --  %d online", gApPage[playerid] + 1, Iter_Count(Player));
    PlayerTextDrawSetString(playerid, gApFoot[playerid], t);
    return 1;
}

// -----------------------------------------------------------------------------
//                                    feed
// -----------------------------------------------------------------------------

stock Ap_Feed(playerid)
{
    new t[160], n = 0;

    PlayerTextDrawSetString(playerid, gApHead[playerid], "EVERYTHING STAFF HAVE DONE");
    PlayerTextDrawSetString(playerid, gApSideHead[playerid], "_");

    for(new i = 0; i < AP_SIDE; i++) Ap_SetSide(playerid, i, "_", AP_WHITE);

    new q[200];

    format(q, sizeof(q),
        "SELECT command,admin,player,str,time FROM adminlog ORDER BY time DESC LIMIT %d OFFSET %d",
        AP_LINES, gApPage[playerid] * AP_LINES);

    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows && n < AP_LINES; i++)
    {
        new cmd[24], adm[26], who[26], why[60], when[20];

        cache_get_field_content(i, "command", cmd, g_SQL_handle, sizeof(cmd));
        cache_get_field_content(i, "admin", adm, g_SQL_handle, sizeof(adm));
        cache_get_field_content(i, "player", who, g_SQL_handle, sizeof(who));
        cache_get_field_content(i, "str", why, g_SQL_handle, sizeof(why));

        Ap_Ago(gettime() - cache_get_field_content_int(i, "time"), when, sizeof(when));

        if(why[0] == '*') why[0] = EOS;

        format(t, sizeof(t), "~g~%s ago  ~w~%s  ~y~%s ~w~%s  ~p~%s", when, adm, cmd, who, why);
        Ap_SetLine(playerid, n++, t, AP_WHITE);
    }

    while(n < AP_LINES) Ap_SetLine(playerid, n++, "_", AP_WHITE);

    if(!rows) Ap_SetLine(playerid, 0, "~w~Nothing on this page.", AP_GREY);

    format(t, sizeof(t), "Page %d", gApPage[playerid] + 1);
    PlayerTextDrawSetString(playerid, gApFoot[playerid], t);
    return 1;
}

// -----------------------------------------------------------------------------
//                                   reports
// -----------------------------------------------------------------------------

stock Ap_Reports(playerid)
{
    new n = 0;

    PlayerTextDrawSetString(playerid, gApHead[playerid], "REPORTS FROM PLAYERS");
    PlayerTextDrawSetString(playerid, gApSideHead[playerid], "_");

    for(new i = 0; i < AP_SIDE; i++) Ap_SetSide(playerid, i, "_", AP_WHITE);

    // Newest first: the array is filled from the bottom up.
    for(new i = MAX_REPORTS - 1; i >= 0 && n < AP_LINES; i--)
    {
        if(Reports[i][0] == EOS) continue;

        new t[160];

        format(t, sizeof(t), "~w~%s", Reports[i]);
        Ap_SetLine(playerid, n++, t, AP_WHITE);
    }

    if(!n) Ap_SetLine(playerid, n++, "~w~No reports waiting.", AP_GREY);

    while(n < AP_LINES) Ap_SetLine(playerid, n++, "_", AP_WHITE);

    PlayerTextDrawSetString(playerid, gApFoot[playerid], "Only the last few are kept.");
    return 1;
}

// -----------------------------------------------------------------------------
//                            drawing whichever tab
// -----------------------------------------------------------------------------

stock Ap_Draw(playerid)
{
    new t[64], rank[24];

    Ap_Rank(pAdmin[playerid], rank, sizeof(rank));
    format(t, sizeof(t), "%s (%d)", rank, pAdmin[playerid]);
    PlayerTextDrawSetString(playerid, gApWho[playerid], t);

    for(new i = 0; i < AP_TABS; i++)
        PlayerTextDrawColor(playerid, gApTab[playerid][i],
            (gApTabAt[playerid] == i) ? (AP_AMBER) : (AP_GREY)),
        PlayerTextDrawShow(playerid, gApTab[playerid][i]);

    Ap_Clear(playerid);

    switch(gApTabAt[playerid])
    {
        case AP_TAB_DASH: Ap_Dashboard(playerid);
        case AP_TAB_PLAYERS: Ap_Players(playerid);
        case AP_TAB_FEED: Ap_Feed(playerid);
        case AP_TAB_REPORTS: Ap_Reports(playerid);
    }

    PlayerTextDrawShow(playerid, gApWho[playerid]);
    PlayerTextDrawShow(playerid, gApHead[playerid]);
    PlayerTextDrawShow(playerid, gApSideHead[playerid]);
    PlayerTextDrawShow(playerid, gApFoot[playerid]);
    return 1;
}

stock Ap_Open(playerid)
{
    Ap_Build(playerid);

    gApOpen[playerid] = true;
    gApArm[playerid] = INVALID_PLAYER_ID;

    Ap_Show(playerid, true);
    Ap_Draw(playerid);

    SelectTextDraw(playerid, 0xFFC300AA);
    return 1;
}

stock Ap_Close(playerid)
{
    if(!gApOpen[playerid]) return 0;

    gApOpen[playerid] = false;
    gApArm[playerid] = INVALID_PLAYER_ID;

    Ap_Show(playerid, false);
    CancelSelectTextDraw(playerid);
    return 1;
}

stock Ap_OnConnect(playerid)
{
    gApOpen[playerid] = false;
    gApMade[playerid] = false;
    gApTabAt[playerid] = AP_TAB_DASH;
    gApPage[playerid] = 0;
    gApSel[playerid] = INVALID_PLAYER_ID;
    gApArm[playerid] = INVALID_PLAYER_ID;

    for(new i = 0; i < AP_LINES; i++) gApRow[playerid][i] = INVALID_PLAYER_ID;
    return 1;
}

stock Ap_OnDisconnect(playerid)
{
    gApOpen[playerid] = false;
    gApMade[playerid] = false;
    gApSel[playerid] = INVALID_PLAYER_ID;
    gApArm[playerid] = INVALID_PLAYER_ID;
    gApTabAt[playerid] = AP_TAB_DASH;
    gApPage[playerid] = 0;
    return 1;
}

// -----------------------------------------------------------------------------
//                              acting on somebody
// -----------------------------------------------------------------------------
// Every one of these is the ordinary command. The panel types it for him; it
// does not do anything the command would refuse.

stock Ap_Act(playerid, slot)
{
    new target = gApSel[playerid];

    if(target == INVALID_PLAYER_ID || !IsPlayerConnected(target))
        return Error(playerid, "Pick a player first.");

    new p[80];

    // Anything but the ban button puts an armed ban away again.
    if(slot != 7) gApArm[playerid] = INVALID_PLAYER_ID;

    switch(slot)
    {
        case 0:
        {
            format(p, sizeof(p), "%d", target);
            Ap_Close(playerid);                 // he cannot watch through a window
            CallLocalFunction("cmd_spec", "is", playerid, p);
            return 1;
        }
        case 1:
        {
            format(p, sizeof(p), "%d", target);
            Ap_Close(playerid);
            CallLocalFunction("cmd_goto", "is", playerid, p);
            return 1;
        }
        case 2:
        {
            format(p, sizeof(p), "%d", target);
            Ap_Close(playerid);                 // /check opens a dialog of its own
            CallLocalFunction("cmd_check", "is", playerid, p);
            return 1;
        }
        case 3:
        {
            format(p, sizeof(p), "%d", target);
            CallLocalFunction("cmd_freeze", "is", playerid, p);
        }
        case 4:
        {
            format(p, sizeof(p), "%d 10 Panel", target);
            CallLocalFunction("cmd_mute", "is", playerid, p);
        }
        case 5:
        {
            format(p, sizeof(p), "%d 5 Panel", target);
            CallLocalFunction("cmd_jail", "is", playerid, p);
        }
        case 6:
        {
            format(p, sizeof(p), "%d Panel", target);
            CallLocalFunction("cmd_kick", "is", playerid, p);
        }
        case 7:
        {
            // Asked once, done twice. A ban is not something to reach by
            // accident with a mouse.
            if(gApArm[playerid] != target)
            {
                gApArm[playerid] = target;

                GameTextForPlayer(playerid, "~r~PRESS BAN AGAIN", 2500, 3);
                Ap_Draw(playerid);
                return 1;
            }

            gApArm[playerid] = INVALID_PLAYER_ID;

            format(p, sizeof(p), "%d Panel", target);
            CallLocalFunction("cmd_ban", "is", playerid, p);
        }
    }

    Ap_Draw(playerid);
    return 1;
}

// -----------------------------------------------------------------------------
//                                  the clicks
// -----------------------------------------------------------------------------

stock Ap_Click(playerid, PlayerText:clicked)
{
    if(!gApOpen[playerid]) return 0;

    // Escape.
    if(clicked == PlayerText:INVALID_TEXT_DRAW)
    {
        Ap_Close(playerid);
        return 1;
    }

    if(clicked == gApClose[playerid])
    {
        Ap_Close(playerid);
        return 1;
    }

    for(new i = 0; i < AP_TABS; i++)
    {
        if(clicked != gApTab[playerid][i]) continue;

        gApTabAt[playerid] = i;
        gApPage[playerid] = 0;

        Ap_Draw(playerid);
        return 1;
    }

    if(clicked == gApNav[playerid][0])
    {
        if(gApPage[playerid] > 0) gApPage[playerid]--;

        Ap_Draw(playerid);
        return 1;
    }

    if(clicked == gApNav[playerid][1])
    {
        gApPage[playerid]++;
        Ap_Draw(playerid);
        return 1;
    }

    // A row: on the players tab it picks somebody.
    for(new i = 0; i < AP_LINES; i++)
    {
        if(clicked != gApLine[playerid][i]) continue;

        if(gApTabAt[playerid] == AP_TAB_PLAYERS && gApRow[playerid][i] != INVALID_PLAYER_ID)
        {
            gApSel[playerid] = gApRow[playerid][i];
            gApArm[playerid] = INVALID_PLAYER_ID;

            Ap_Draw(playerid);
        }

        return 1;
    }

    for(new i = 0; i < AP_SIDE; i++)
    {
        if(clicked != gApSide[playerid][i]) continue;

        if(gApTabAt[playerid] == AP_TAB_PLAYERS) Ap_Act(playerid, i);

        return 1;
    }

    return 1;
}

// -----------------------------------------------------------------------------

CMD:apanel(playerid)
{
    if(pAdmin[playerid] < 1) return Error(playerid, "You are not authorized to use this command!");

    if(gApOpen[playerid]) return Ap_Close(playerid);

    return Ap_Open(playerid);
}

CMD:ap(playerid) return cmd_apanel(playerid);
CMD:panel(playerid) return cmd_apanel(playerid);


// =============================================================================
//                      the channel the desktop tool reads
// =============================================================================
// See LRF Admin Tool (MoonLoader). The tool sends /apdata, hides every line
// that comes back, and fills its window from them:
//
//   [AP]S|kicks|jails|mutes|warns|bans|other|online   the week, and who is on
//   [AP]A|name|id|level                               one admin on duty
//   [AP]F|ago|admin|command|player|reason             one line of the feed
//   [AP]R|text                                        one report
//   [AP]E                                             nothing more is coming
//
// Everything here is read-only. The tool's buttons send the ordinary commands
// as if the admin had typed them, so a tool that is tampered with is still
// only an admin typing.

#define AP_MARK             "[AP]"

// Somewhere to keep the "count from here" line. One row, one number, and
// nothing else has any business in it.
stock Ap_Settings()
{
    mysql_query(g_SQL_handle,
        "CREATE TABLE IF NOT EXISTS panel_settings ( \
            k VARCHAR(32) NOT NULL PRIMARY KEY, \
            v INT NOT NULL DEFAULT 0 )", false);

    return 1;
}

stock Ap_ResetPoint()
{
    // Harmless every time but the first, and it saves asking a table that is
    // not there yet.
    Ap_Settings();

    mysql_query(g_SQL_handle,
        "SELECT v FROM panel_settings WHERE k='stats_since' LIMIT 1", true);

    if(!cache_num_rows()) return 0;

    return cache_get_field_content_int(0, "v");
}

// 0 everything (since the line), 1 the last seven days, 2 since midnight.
stock Ap_Since(period)
{
    if(period == 1) return gettime() - 604800;

    if(period == 2)
    {
        new h, m, sec;

        gettime(h, m, sec);
        return gettime() - ((h * 3600) + (m * 60) + sec);
    }

    return Ap_ResetPoint();
}

stock Ap_Send(playerid, const text[])
{
    return SendClientMessage(playerid, 0x9A9A9AFF, text);
}

CMD:apdata(playerid, params[])
{
    if(pAdmin[playerid] < 1) return Error(playerid, "You are not authorized to use this command!");

    new t[150], period = 0;

    if(!isnull(params)) period = strval(params);

    if(period < 0 || period > 2) period = 0;

    // The week's figures, from the log every staff command writes to.
    new q[220];

    format(q, sizeof(q),
        "SELECT command, COUNT(*) AS n FROM adminlog WHERE time > %d GROUP BY command",
        Ap_Since(period));

    mysql_query(g_SQL_handle, q, true);

    new kicks = 0, jails = 0, mutes = 0, bans = 0, warns = 0, mbans = 0, other = 0;
    new rows = cache_num_rows();

    for(new i = 0; i < rows; i++)
    {
        new cmd[24];

        cache_get_field_content(i, "command", cmd, g_SQL_handle, sizeof(cmd));

        new c = cache_get_field_content_int(i, "n");

        if(!strcmp(cmd, "KICK", true)) kicks += c;
        else if(!strcmp(cmd, "JAIL", true)) jails += c;
        else if(!strcmp(cmd, "MUTE", true)) mutes += c;
        else if(!strcmp(cmd, "WARN", true)) warns += c;
        else if(!strcmp(cmd, "MBAN", true) || !strcmp(cmd, "MGBAN", true)) mbans += c;
        else if(!strcmp(cmd, "BAN", true) || !strcmp(cmd, "PERMABAN", true)) bans += c;
        else other += c;
    }

    format(t, sizeof(t), AP_MARK"S|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d",
        kicks, jails, mutes, warns, bans, other, Iter_Count(Player), mbans,
        pAdmin[playerid], period);

    Ap_Send(playerid, t);

    // Who is on duty.
    foreach(new i : Player)
    {
        if(pAdmin[i] < 1) continue;

        format(t, sizeof(t), AP_MARK"A|%s|%d|%d", pName[i], i, pAdmin[i]);
        Ap_Send(playerid, t);
    }

    // The last of the feed.
    mysql_query(g_SQL_handle,
        "SELECT command,admin,player,str,time FROM adminlog ORDER BY time DESC LIMIT 14", true);


    rows = cache_num_rows();

    for(new i = 0; i < rows; i++)
    {
        new cmd[24], adm[26], who[26], why[70], ago[16];

        cache_get_field_content(i, "command", cmd, g_SQL_handle, sizeof(cmd));
        cache_get_field_content(i, "admin", adm, g_SQL_handle, sizeof(adm));
        cache_get_field_content(i, "player", who, g_SQL_handle, sizeof(who));
        cache_get_field_content(i, "str", why, g_SQL_handle, sizeof(why));

        Ap_Ago(gettime() - cache_get_field_content_int(i, "time"), ago, sizeof(ago));

        if(why[0] == '*') why[0] = EOS;

        format(t, sizeof(t), AP_MARK"F|%s|%s|%s|%s|%s", ago, adm, cmd, who, why);
        Ap_Send(playerid, t);
    }

    // And what players have reported.
    for(new i = MAX_REPORTS - 1; i >= 0; i--)
    {
        if(Reports[i][0] == EOS) continue;

        format(t, sizeof(t), AP_MARK"R|%s", Reports[i]);
        Ap_Send(playerid, t);
    }

    Ap_Send(playerid, AP_MARK"E");
    return 1;
}


// Moves the "count from here" line to now. The rows are untouched: this only
// changes where the All-Time figure starts counting, and only the Founder can
// do it, because it hides work other staff did.
CMD:apreset(playerid)
{
    if(pAdmin[playerid] < 10) return Error(playerid, "Only the Founder can reset the figures.");

    new q[200];

    Ap_Settings();

    format(q, sizeof(q),
        "INSERT INTO panel_settings (k,v) VALUES ('stats_since',%d) \
ON DUPLICATE KEY UPDATE v=%d", gettime(), gettime());

    mysql_query(g_SQL_handle, q, false);

    SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "GREY_E"The panel figures now count from this moment. Nothing was deleted.");

    printf("[PANEL] %s reset the figures.", pName[playerid]);
    return 1;
}
