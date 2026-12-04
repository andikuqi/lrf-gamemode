// =============================================================================
//                    Orders from outside, and nothing else
// =============================================================================
// The admin panel does not talk to this server. It writes a row in a table, and
// this reads it. That one decision is what makes the whole arrangement safe:
//
//   * No port is opened. The server accepts no connection from anybody.
//   * The panel cannot ask for anything that is not in the switch below. There
//     is no "exit", so nobody shuts the server down by accident at half three
//     in the morning -- which is exactly how this got written.
//   * Every order is on the record: who gave it, when, and what came of it.
//     Not in anybody's memory, in a row.
//   * The gamemode has the last word. It checks the target, it checks the
//     limits, and it can refuse. A compromised panel is still only a panel.
//
// The panel authenticates its own people -- by Discord account, by role -- and
// writes what they asked for. This end never sees a password.
//
// Three actions to begin with. More only when they are wanted, and each one
// deliberately.

// Written out again inside every query below: PAWN will not paste a macro
// into the middle of a string literal.
#define Q_TABLE             "admin_queue"
#define Q_EVERY             3000    // how often the table is read
#define Q_BATCH             10      // orders taken in one pass

// Ceilings the panel cannot argue with. A jail of a year and a ban of a
// century are almost always a typo or a joke, and both are worth refusing.
#define Q_MAX_JAIL_MIN      1440    // a day in a cell
#define Q_MAX_BAN_MIN       525600  // a year

new gQTimer = -1;

// -----------------------------------------------------------------------------

stock Q_Setup()
{
    // Harmless every time but the first.
    mysql_query(g_SQL_handle,
        "CREATE TABLE IF NOT EXISTS admin_queue (\
id INT AUTO_INCREMENT PRIMARY KEY,\
action VARCHAR(16) NOT NULL,\
target VARCHAR(32) NOT NULL,\
minutes INT NOT NULL DEFAULT 0,\
reason VARCHAR(128) NOT NULL DEFAULT '',\
by_name VARCHAR(64) NOT NULL DEFAULT '',\
by_discord VARCHAR(32) NOT NULL DEFAULT '',\
status VARCHAR(16) NOT NULL DEFAULT 'pending',\
result VARCHAR(160) NOT NULL DEFAULT '',\
created TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\
done_at TIMESTAMP NULL,\
INDEX (status))", false);

    // Anything left pending from before a restart is not run now -- an order
    // given an hour ago against a player who has since left is not an order
    // any more. It is closed, with the reason written down.
    mysql_query(g_SQL_handle,
        "UPDATE admin_queue SET status='stale', \
result='the server restarted before this ran', done_at=NOW() \
WHERE status='pending'", false);

    if(gQTimer != -1) KillTimer(gQTimer);

    gQTimer = SetTimer("Q_Poll", Q_EVERY, true);

    printf("[QUEUE] watching admin_queue every %d ms.", Q_EVERY);
    return 1;
}

// Who the order is about. By name, because that is what an admin types and
// what the panel shows him.
stock Q_Find(const name[])
{
    foreach(new i : Player)
        if(!strcmp(pName[i], name, true)) return i;

    return INVALID_PLAYER_ID;
}

// The answer, written back into the same row the order came in on.
stock Q_Answer(id, const status[], const result[])
{
    new q[300];

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE admin_queue SET status='%e', result='%e', done_at=NOW() WHERE id=%d",
        status, result, id);

    MySQL_updateQuery(q);
    return 1;
}

// -----------------------------------------------------------------------------
//                              carrying one out
// -----------------------------------------------------------------------------

// A server ban lifted from outside. The player is not online -- he cannot be,
// he is banned -- so this works on the account: by name, or by account id
// written as a number.
stock Q_Unban(id, const target[], const reason[], const by[])
{
    new name[MAX_PLAYER_NAME], q[300], msg[160], digits = (target[0] != EOS);

    for(new i = 0; target[i] != EOS; i++)
        if(target[i] < '0' || target[i] > '9') { digits = 0; break; }

    if(digits)
    {
        format(q, sizeof(q), "SELECT name FROM players WHERE reg_id=%d LIMIT 1", strval(target));
        mysql_query(g_SQL_handle, q, true);

        if(!cache_num_rows())
        {
            format(msg, sizeof(msg), "there is no account with id %s", target);
            return Q_Answer(id, "failed", msg);
        }

        cache_get_field_content(0, "name", name, g_SQL_handle, sizeof(name));
    }
    else format(name, sizeof(name), "%s", target);

    // "__" is how a ban on somebody who never logged in is written.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT bIP FROM bans WHERE user_banned='%e' OR user_banned='%e__' LIMIT 5", name, name);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows(), ips[5][16];

    if(!rows)
    {
        format(msg, sizeof(msg), "%s is not banned", name);
        return Q_Answer(id, "failed", msg);
    }

    for(new i = 0; i < rows; i++) cache_get_field_content(i, "bIP", ips[i], g_SQL_handle, 16);

    // Everything is read out before anything is written, for the same reason
    // as Q_Read.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "DELETE FROM bans WHERE user_banned='%e' OR user_banned='%e__'", name, name);
    mysql_query(g_SQL_handle, q, false);

    // The same as /unban in game: the IP goes with the name.
    for(new i = 0; i < rows; i++)
    {
        if(ips[i][0] == EOS) continue;

        mysql_format(g_SQL_handle, q, sizeof(q), "DELETE FROM bans WHERE bIP='%e'", ips[i]);
        mysql_query(g_SQL_handle, q, false);
    }

    printf("[QUEUE] unbanned %s (%s)", name, reason);

    format(msg, sizeof(msg), "unbanned %s", name);
    return Q_Answer(id, "done", msg);
}

stock Q_Do(id, const action[], const target[], minutes, const reason[], const by[])
{
    // The one order about somebody who is not here.
    if(!strcmp(action, "unban", true)) return Q_Unban(id, target, reason, by);

    new t = Q_Find(target), msg[160];

    if(t == INVALID_PLAYER_ID)
    {
        format(msg, sizeof(msg), "%s is not online", target);
        return Q_Answer(id, "failed", msg);
    }

    // Staff are not the panel's to move. Anything about them is a conversation,
    // not a button.
    if(pAdmin[t] > 0)
    {
        format(msg, sizeof(msg), "%s is staff", target);
        return Q_Answer(id, "refused", msg);
    }

    new why[140];

    if(reason[0] == EOS) format(why, sizeof(why), "no reason given");
    else format(why, sizeof(why), "%s", reason);

    if(!strcmp(action, "kick", true))
    {
        format(msg, sizeof(msg), ""RED_E"STAFF: "WHITE_E"%s "GREY_E"was kicked by "WHITE_E"%s"GREY_E". (%s)",
            pName[t], by, why);

        SendClientMessageToAll(COLOR_GREY, msg);

        format(msg, sizeof(msg), ""RED_E"Server: "WHITE_E"Kicked by %s. "GREY_E"(%s)", by, why);
        SendClientMessage(t, COLOR_GREY, msg);

        KickEx(t);

        format(msg, sizeof(msg), "kicked %s", pName[t]);
        return Q_Answer(id, "done", msg);
    }

    if(!strcmp(action, "jail", true))
    {
        if(minutes < 1) minutes = 5;

        if(minutes > Q_MAX_JAIL_MIN)
        {
            format(msg, sizeof(msg), "%d minutes is past the %d minute ceiling",
                minutes, Q_MAX_JAIL_MIN);

            return Q_Answer(id, "refused", msg);
        }

        pJail[t] = minutes * 60;

        SetPVarInt(t, "JailedByAdmin", 1);
        SetPVarString(t, "JailedReason", why);

        JailPlayer(t);

        format(msg, sizeof(msg), ""RED_E"STAFF: "WHITE_E"%s "GREY_E"was jailed for "WHITE_E"%d minute%s "GREY_E"by "WHITE_E"%s"GREY_E". (%s)",
            pName[t], minutes, (minutes == 1) ? ("") : ("s"), by, why);

        SendClientMessageToAll(COLOR_GREY, msg);

        format(msg, sizeof(msg), "jailed %s for %d minutes", pName[t], minutes);
        return Q_Answer(id, "done", msg);
    }

    if(!strcmp(action, "ban", true))
    {
        if(minutes < 0) minutes = 0;       // 0 means it does not run out

        if(minutes > Q_MAX_BAN_MIN)
        {
            format(msg, sizeof(msg), "%d minutes is past the %d minute ceiling",
                minutes, Q_MAX_BAN_MIN);

            return Q_Answer(id, "refused", msg);
        }

        // The gamemode's own ban: it writes the row in the bans table, tells
        // everybody, and puts him out. Nothing here reinvents any of that.
        BanPlayerMSG(t, t, why, true, "Freeroam", minutes);

        if(minutes) format(msg, sizeof(msg), "banned %s for %d minutes", pName[t], minutes);
        else format(msg, sizeof(msg), "banned %s permanently", pName[t]);

        return Q_Answer(id, "done", msg);
    }

    format(msg, sizeof(msg), "'%s' is not something this server does", action);
    return Q_Answer(id, "unknown", msg);
}

// -----------------------------------------------------------------------------
//                              reading the table
// -----------------------------------------------------------------------------

forward Q_Poll();
public Q_Poll()
{
    new q[220];

    format(q, sizeof(q),
        "SELECT id, action, target, minutes, reason, by_name FROM admin_queue \
WHERE status='pending' ORDER BY id LIMIT %d", Q_BATCH);

    mysql_tquery(g_SQL_handle, q, "Q_Read");
}

forward Q_Read();
public Q_Read()
{
    new rows = cache_num_rows();

    if(!rows) return;

    // Every row is read out first, and only then acted on. A query fired in
    // the middle of a row loop wipes the cache the loop is walking -- the same
    // trap that cost an evening on the venue tills.
    new ids[Q_BATCH], mins[Q_BATCH];
    new actions[Q_BATCH][16], targets[Q_BATCH][MAX_PLAYER_NAME];
    new reasons[Q_BATCH][128], bys[Q_BATCH][64];

    if(rows > Q_BATCH) rows = Q_BATCH;

    for(new i = 0; i < rows; i++)
    {
        ids[i] = cache_get_field_content_int(i, "id");
        mins[i] = cache_get_field_content_int(i, "minutes");

        cache_get_field_content(i, "action", actions[i], g_SQL_handle, 16);
        cache_get_field_content(i, "target", targets[i], g_SQL_handle, MAX_PLAYER_NAME);
        cache_get_field_content(i, "reason", reasons[i], g_SQL_handle, 128);
        cache_get_field_content(i, "by_name", bys[i], g_SQL_handle, 64);
    }

    for(new i = 0; i < rows; i++)
    {
        printf("[QUEUE] #%d %s %s by %s", ids[i], actions[i], targets[i], bys[i]);

        Q_Do(ids[i], actions[i], targets[i], mins[i], reasons[i], bys[i]);
    }
}

// -----------------------------------------------------------------------------
//                            looking at it in game
// -----------------------------------------------------------------------------

CMD:queue(playerid)
{
    if(pAdmin[playerid] < 6) return Error(playerid, "You are not authorized to use this command!");

    mysql_tquery(g_SQL_handle,
        "SELECT id, action, target, by_name, status, result FROM admin_queue \
ORDER BY id DESC LIMIT 20", "Q_Show", "i", playerid);

    return 1;
}

forward Q_Show(playerid);
public Q_Show(playerid)
{
    new rows = cache_num_rows();

    if(!rows) return Error(playerid, "Nothing has come through the panel yet.");

    new s[1600], row[160];

    strcat(s, ""GREY_E"#\tWhat\tWho\tBy\tHow it went\n");

    for(new i = 0; i < rows; i++)
    {
        new act[16], target[MAX_PLAYER_NAME], by[64], status[16], result[160];

        cache_get_field_content(i, "action", act, g_SQL_handle, 16);
        cache_get_field_content(i, "target", target, g_SQL_handle, MAX_PLAYER_NAME);
        cache_get_field_content(i, "by_name", by, g_SQL_handle, 64);
        cache_get_field_content(i, "status", status, g_SQL_handle, 16);
        cache_get_field_content(i, "result", result, g_SQL_handle, 160);

        new colour[10];

        if(!strcmp(status, "done", true)) format(colour, sizeof(colour), "GREEN_E");
        else if(!strcmp(status, "pending", true)) format(colour, sizeof(colour), "YELLOW_E");
        else format(colour, sizeof(colour), "RED_E");

        format(row, sizeof(row), ""WHITE_E"%d\t%s\t%s\t%s\t%s%s\n",
            cache_get_field_content_int(i, "id"), act, target, by, colour, status);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Panel orders", s, "Close", "");
}
