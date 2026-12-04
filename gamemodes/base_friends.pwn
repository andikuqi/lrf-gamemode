// =============================================================================
//                                  FRIENDS
// =============================================================================
// A friendship is stored as two rows, one each way, so listing somebody's
// friends is a single lookup rather than a query that has to check both
// columns. Requests live in their own table until they are accepted.
//
// This file is included late in main.inc, so the server's `dot` bullet and the
// Usage() macro are not used here -- both carry a raw non-ASCII byte that sends
// the compiler into a literal table runaway from this position in the chain.

// These were 8900-8902, which the police station shop and station list already
// held. Dialog ids are a single shared numbering across the whole server, and
// two panels on one number means one of them never runs.
#define FRIEND_LIST     8960    // the panel /f opens
#define FRIEND_ADD      8961    // type an id
#define FRIEND_ONE      8962    // what to do with the one that was clicked
#define FRIEND_MSG      8963    // write a line to him

#define FRIEND_MAX      60      // rows the panel will show
#define FRIEND_COL      "{FF5100}"

new pFriendReg[MAX_PLAYERS][FRIEND_MAX];    // reg_id per displayed row
new pFriendN[MAX_PLAYERS];
new pFriendPick[MAX_PLAYERS];               // the row being acted on

stock FriendErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

// Whoever is playing on that account right now, or nobody.
stock FriendOnline(regid)
{
    if(regid < 1) return INVALID_PLAYER_ID;

    foreach(new ii : Player)
    {
        if(pRegID[ii] == regid) return ii;
    }
    return INVALID_PLAYER_ID;
}

stock bool:AreFriends(regid, otherreg)
{
    new q[160];

    if(regid < 1 || otherreg < 1) return false;

    format(q, sizeof(q), "SELECT reg_id FROM friends WHERE reg_id=%d AND friend_reg=%d", regid, otherreg);
    mysql_query(g_SQL_handle, q, true);
    return (cache_num_rows() > 0);
}

// Long enough ago that it is worth saying in days rather than minutes.
stock FriendWhen(seconds, out[], size)
{
    if(seconds < 60) format(out, size, "(just now)");
    else if(seconds < 3600) format(out, size, "(%d minute%s ago)", seconds / 60, (seconds / 60 == 1) ? ("") : ("s"));
    else if(seconds < 86400) format(out, size, "(%d hour%s ago)", seconds / 3600, (seconds / 3600 == 1) ? ("") : ("s"));
    else format(out, size, "(%d day%s ago)", seconds / 86400, (seconds / 86400 == 1) ? ("") : ("s"));
    return 1;
}

// -----------------------------------------------------------------------------
//                                  the panel
// -----------------------------------------------------------------------------
stock ShowFriendList(playerid)
{
    new q[400], s[3000], row[200];

    pFriendN[playerid] = 0;

    if(pRegID[playerid] < 1) return FriendErr(playerid, "You must be logged in to have friends!");

    strcat(s, ""GREY_E"Friend\tLast seen\n");
    strcat(s, ""LG_E"Add a Friend\t"GREY_E"-\n");

    // last_time is what the account save keeps up to date; last_seen was never
    // populated by anything, so the difference is worked out here instead.
    format(q, sizeof(q),
        "SELECT p.reg_id AS r, p.name AS n, p.color AS c, TIMESTAMPDIFF(SECOND, p.last_time, NOW()) AS ago \
         FROM friends f JOIN players p ON p.reg_id = f.friend_reg \
         WHERE f.reg_id = %d ORDER BY p.name ASC LIMIT %d", pRegID[playerid], FRIEND_MAX);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    // Twice over the same rows: the ones who are here, then the ones who are
    // not. Nothing in either pass may run a query -- it would replace the cache
    // being read from and every row after the first would be lost.
    for(new pass = 0; pass < 2; pass++)
    {
        for(new i = 0; i < rows && i < FRIEND_MAX; i++)
        {
            new fname[MAX_PLAYER_NAME], fcol, ago, when[32], regid;

            regid = cache_get_field_content_int(i, "r");

            // Who is here is known without asking the database.
            new who = FriendOnline(regid);

            // Online on the first pass, everybody else on the second.
            if((pass == 0) != (who != INVALID_PLAYER_ID)) continue;

            cache_get_field_content(i, "n", fname, g_SQL_handle, sizeof(fname));
            fcol = cache_get_field_content_int(i, "c");
            ago = cache_get_field_content_int(i, "ago");

            pFriendReg[playerid][pFriendN[playerid]++] = regid;

            if(who != INVALID_PLAYER_ID)
                format(row, sizeof(row), "{%06x}%s(%d)\t"LG_E"now\n", pColor[who], pName[who], who);
            else
            {
                // Straight from the table, which holds either form depending
                // on when the row was written.
                if(fcol < 0 || fcol > 0xFFFFFF) fcol = (fcol >>> 8);

                fcol &= 0xFFFFFF;

                if(fcol == 0) fcol = 0xF6F6F6;

                if(ago < 0) ago = 0;
                FriendWhen(ago, when, sizeof(when));
                format(row, sizeof(row), "{%06x}%s\t"GREY_E"%s\n", fcol, fname, when);
            }

            if(strlen(s) < 2700) strcat(s, row);
        }
    }

    if(rows == 0) strcat(s, ""GREY_E"No friends yet\t-\n");

    ShowPlayerDialog(playerid, FRIEND_LIST, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Friends", s, "Select", "Close");
    return 1;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------
CMD:friends(playerid) return cmd_f(playerid);
CMD:f(playerid)
{
    if(pLogged[playerid] == false) return FriendErr(playerid, "You must be logged in to use this!");
    return ShowFriendList(playerid);
}

CMD:fadd(playerid, params[])
{
    new target;

    // The usage goes on screen rather than into chat, so a bare command does
    // not read like something said to everyone.
    if(sscanf(params, "u", target)) return GameTextForPlayer(playerid, "~b~/fadd ~w~ID", 5000, 3);

    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(target == playerid) return GameTextForPlayer(playerid, "~y~YOU ARE ALREADY YOUR OWN FRIEND", 4000, 3);
    if(pRegID[playerid] < 1 || pRegID[target] < 1) return FriendErr(playerid, "Both of you must be registered!");

    if(AreFriends(pRegID[playerid], pRegID[target]))
        return GameTextForPlayer(playerid, "~y~YOU ARE ALREADY FRIENDS", 4000, 3);

    new q[220], line[200];

    // Both of you asking each other is an agreement, so it is settled here
    // rather than leaving two requests hanging.
    format(q, sizeof(q), "SELECT from_reg FROM friend_reqs WHERE from_reg=%d AND to_reg=%d",
        pRegID[target], pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0)
    {
        FriendBind(pRegID[playerid], pRegID[target]);

        format(line, sizeof(line), ""FRIEND_COL"FRIEND: %s(%d) is now your friend.", pName[target], target);
        SendClientMessage(playerid, -1, line);
        format(line, sizeof(line), ""FRIEND_COL"FRIEND: %s(%d) is now your friend.", pName[playerid], playerid);
        SendClientMessage(target, -1, line);
        return 1;
    }

    format(q, sizeof(q), "REPLACE INTO friend_reqs (from_reg,to_reg,made_at) VALUES (%d,%d,%d)",
        pRegID[playerid], pRegID[target], gettime());
    MySQL_updateQuery(q);

    format(line, sizeof(line), ""FRIEND_COL"FRIEND: You asked %s(%d) to be your friend.", pName[target], target);
    SendClientMessage(playerid, -1, line);

    format(line, sizeof(line), ""FRIEND_COL"FRIEND: %s(%d) wants to be your friend. Type "WHITE_E"/faccept"FRIEND_COL".",
        pName[playerid], playerid);
    SendClientMessage(target, -1, line);
    return 1;
}

// Every pending request at once, since asking which one is a needless step.
CMD:faccept(playerid)
{
    if(pRegID[playerid] < 1) return FriendErr(playerid, "You must be logged in to use this!");

    new q[220], taken[32], n = 0;

    format(q, sizeof(q), "SELECT from_reg FROM friend_reqs WHERE to_reg=%d LIMIT 32", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();
    if(rows == 0) return GameTextForPlayer(playerid, "~y~NOBODY HAS ASKED YOU", 4000, 3);

    // Read the whole list out before anything else touches the cache.
    for(new i = 0; i < rows && n < sizeof(taken); i++)
        taken[n++] = cache_get_field_content_int(i, "from_reg");

    for(new i = 0; i < n; i++)
    {
        new line[200], who = FriendOnline(taken[i]);

        FriendBind(pRegID[playerid], taken[i]);

        if(who == INVALID_PLAYER_ID) continue;

        format(line, sizeof(line), ""FRIEND_COL"FRIEND: %s(%d) accepted you as a friend.", pName[playerid], playerid);
        SendClientMessage(who, -1, line);
    }

    new t[64];
    format(t, sizeof(t), "~g~%d NEW FRIEND%s", n, (n == 1) ? ("") : ("S"));
    GameTextForPlayer(playerid, t, 4000, 3);
    return 1;
}

CMD:fremove(playerid, params[])
{
    new target;

    if(sscanf(params, "u", target)) return GameTextForPlayer(playerid, "~b~/fremove ~w~ID", 5000, 3);
    if(target == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THAT PLAYER IS NOT ONLINE", 4000, 3);
    if(pRegID[playerid] < 1 || pRegID[target] < 1) return FriendErr(playerid, "Both of you must be registered!");

    if(!AreFriends(pRegID[playerid], pRegID[target]))
        return GameTextForPlayer(playerid, "~y~THEY ARE NOT ON YOUR LIST", 4000, 3);

    FriendUnbind(pRegID[playerid], pRegID[target]);
    GameTextForPlayer(playerid, "~r~FRIEND REMOVED", 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                          making and breaking the pair
// -----------------------------------------------------------------------------
// Both directions go in together, and the request that led to it goes out.
stock FriendBind(a, b)
{
    new q[300];

    if(a < 1 || b < 1 || a == b) return 0;

    format(q, sizeof(q), "REPLACE INTO friends (reg_id,friend_reg,since) VALUES (%d,%d,%d),(%d,%d,%d)",
        a, b, gettime(), b, a, gettime());
    MySQL_updateQuery(q);

    format(q, sizeof(q), "DELETE FROM friend_reqs WHERE (from_reg=%d AND to_reg=%d) OR (from_reg=%d AND to_reg=%d)",
        a, b, b, a);
    return MySQL_updateQuery(q);
}

stock FriendUnbind(a, b)
{
    new q[260];

    format(q, sizeof(q), "DELETE FROM friends WHERE (reg_id=%d AND friend_reg=%d) OR (reg_id=%d AND friend_reg=%d)",
        a, b, b, a);
    return MySQL_updateQuery(q);
}

// -----------------------------------------------------------------------------
//                              arriving
// -----------------------------------------------------------------------------
// Sent straight rather than through any chat room, so it reaches a friend who
// is in a deathmatch or a zone war just the same.
forward FriendHello(playerid);
public FriendHello(playerid)
{
    if(!IsPlayerConnected(playerid) || pRegID[playerid] < 1) return 1;

    new q[200], regs[FRIEND_MAX], n = 0, line[200];

    format(q, sizeof(q), "SELECT friend_reg FROM friends WHERE reg_id=%d LIMIT %d", pRegID[playerid], FRIEND_MAX);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();
    for(new i = 0; i < rows && n < FRIEND_MAX; i++)
        regs[n++] = cache_get_field_content_int(i, "friend_reg");

    format(line, sizeof(line), ""FRIEND_COL"FRIEND: %s(%d) is here", pName[playerid], playerid);

    for(new i = 0; i < n; i++)
    {
        new who = FriendOnline(regs[i]);
        if(who != INVALID_PLAYER_ID && who != playerid) SendClientMessage(who, -1, line);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                              dialog plumbing
// -----------------------------------------------------------------------------
stock Friend_OnDialog(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == FRIEND_LIST)
    {
        if(!response) return 1;

        if(listitem == 0)
        {
            ShowPlayerDialog(playerid, FRIEND_ADD, DIALOG_STYLE_INPUT, ""ORANGE_E"server: "WHITE_E"Add a Friend",
                ""WHITE_E"Type the "YELLOW_E"ID"WHITE_E" of the player you want as a friend.\n\n"GREY_E"They have to be online, and they have to accept.",
                "Ask", "Back");
            return 1;
        }

        new row = listitem - 1;
        if(row < 0 || row >= pFriendN[playerid]) return 1;

        pFriendPick[playerid] = row;

        ShowPlayerDialog(playerid, FRIEND_ONE, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Friend",
            ""WHITE_E"Teleport\n"WHITE_E"Send a message\n"RED_E"Remove Friend", "OK", "Back");
        return 1;
    }

    if(dialogid == FRIEND_MSG)
    {
        if(!response || isnull(inputtext)) return ShowFriendList(playerid);

        new row = pFriendPick[playerid];

        if(row < 0 || row >= pFriendN[playerid]) return 1;

        new who = FriendOnline(pFriendReg[playerid][row]);

        if(who == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THEY ARE NOT ONLINE", 4000, 3);

        new pm[180];

        format(pm, sizeof(pm), "%d %s", who, inputtext);

        return cmd_pm(playerid, pm);
    }

    if(dialogid == FRIEND_ADD)
    {
        if(!response) return ShowFriendList(playerid);
        if(isnull(inputtext)) return ShowFriendList(playerid);

        return cmd_fadd(playerid, inputtext);
    }

    if(dialogid == FRIEND_ONE)
    {
        if(!response) return ShowFriendList(playerid);

        new row = pFriendPick[playerid];
        if(row < 0 || row >= pFriendN[playerid]) return 1;

        new regid = pFriendReg[playerid][row];
        new who = FriendOnline(regid);

        if(listitem == 2)
        {
            FriendUnbind(pRegID[playerid], regid);
            GameTextForPlayer(playerid, "~r~FRIEND REMOVED", 3000, 3);
            return ShowFriendList(playerid);
        }

        if(listitem == 1)
        {
            if(who == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THEY ARE NOT ONLINE", 4000, 3);

            new title[90];

            format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Message to %s", pName[who]);

            return ShowPlayerDialog(playerid, FRIEND_MSG, DIALOG_STYLE_INPUT, title,
                ""WHITE_E"Write what you want to say.\n\n"GREY_E"It reaches him as a private message.",
                "Send", "Back");
        }

        if(who == INVALID_PLAYER_ID) return GameTextForPlayer(playerid, "~y~THEY ARE NOT ONLINE", 4000, 3);
        if(!CanPlayerTeleport(playerid)) return 1;

        // Somewhere competitive is nobody's business but the people in it.
        if(InDM[who] != 0 || doingStunt[who] != 0 || InEvent[who] != 0 || pGZWar[who] != -1)
            return GameTextForPlayer(playerid, "~y~THEY ARE IN A MINIGAME", 4000, 3);

        new Float:x, Float:y, Float:z;
        GetPlayerPos(who, x, y, z);

        SetPlayerInterior(playerid, GetPlayerInterior(who));
        SetPlayerVirtualWorld(playerid, GetPlayerVirtualWorld(who));
        SetPlayerPosition(playerid, x + 1.5, y, z, 0.0);

        new t[80];
        format(t, sizeof(t), "~w~Teleported to ~y~%s", pName[who]);
        InfoTD_MSG(playerid, 3000, t);
        return 1;
    }

    return 0;
}

stock Friend_OnConnect(playerid)
{
    pFriendN[playerid] = 0;
    pFriendPick[playerid] = 0;
    return 1;
}
