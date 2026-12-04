// =============================================================================
//                 What staff has done to a player, all of it
// =============================================================================
// Every staff command already writes itself into `adminlog` -- who did it, to
// whom, why and when. Until now the only way to read any of it was the ban
// list inside /check, which leaves out every kick, mute and jail there has
// ever been.
//
// A name or an account id works for both commands. The account id is what a
// ban screen shows a man and what an appeal quotes; the name is what anybody
// remembers.

#define ALOG_ASK            8993
#define ALOG_RASK           8994

#define ALOG_ROWS           30

// Who he means, as both the number and the name. Returns 0 when there is no
// such account -- the log is kept against both, so both are needed.
stock Alog_Who(const want[], &regid, name[], size)
{
    new q[220];

    if(IsNumeric(want))
        format(q, sizeof(q), "SELECT reg_id,name FROM players WHERE reg_id=%d LIMIT 1", strval(want));
    else
        mysql_format(g_SQL_handle, q, sizeof(q),
            "SELECT reg_id,name FROM players WHERE name='%e' LIMIT 1", want);

    mysql_query(g_SQL_handle, q, true);

    if(!cache_num_rows()) return 0;

    regid = cache_get_field_content_int(0, "reg_id");
    cache_get_field_content(0, "name", name, g_SQL_handle, size);
    return 1;
}

stock Alog_Ask(playerid)
{
    return ShowPlayerDialog(playerid, ALOG_ASK, DIALOG_STYLE_INPUT,
        ""ORANGE_E"server: "WHITE_E"Player logs",
        ""WHITE_E"Please enter an account name, or an account id.\n\n"GREY_E"Shortcut Command: "WHITE_E"/alogs [name or id]",
        "Look", "Cancel");
}

stock Alog_Show(playerid, const want[])
{
    new regid = 0, nm[MAX_PLAYER_NAME];

    if(!Alog_Who(want, regid, nm, sizeof(nm)))
        return Error(playerid, "No account by that name or id.");

    new q[300];

    // Against the id and the name both: a man who changed his name still
    // has the old rows written against the old one.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT command,admin,str,time FROM adminlog WHERE playerid=%d OR player='%e' \
ORDER BY time DESC LIMIT %d", regid, nm, ALOG_ROWS);

    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    if(!rows)
    {
        new none[160];

        format(none, sizeof(none), ""RED_E"Server: "GREY_E"Nothing on record against "WHITE_E"%s "GREY_E"(account %d).", nm, regid);
        return SendClientMessage(playerid, COLOR_GREY, none);
    }

    new s[2400], row[200], title[80];

    format(s, sizeof(s), ""GREY_E"Date\t"GREY_E"What\t"GREY_E"By\t"GREY_E"Reason\n");

    for(new i = 0; i < rows; i++)
    {
        new cmd[20], by[MAX_PLAYER_NAME], why[130], when[24];

        cache_get_field_content(i, "command", cmd, g_SQL_handle, sizeof(cmd));
        cache_get_field_content(i, "admin", by, g_SQL_handle, sizeof(by));
        cache_get_field_content(i, "str", why, g_SQL_handle, sizeof(why));

        localtime(cache_get_field_content_int(i, "time"), tmParam);
        strftime(when, sizeof(when), "%d/%m/%Y", tmParam);

        // A star is what the writer puts there when there was no reason to
        // give, and a star reads badly in a column headed Reason.
        if(why[0] == '*' && why[1] == EOS) format(why, sizeof(why), "-");

        format(row, sizeof(row), ""GREY_E"%s\t"WHITE_E"%s\t"GREY_E"%s\t"WHITE_E"%s\n", when, cmd, by, why);

        if(strlen(s) + strlen(row) >= sizeof(s) - 2) break;

        strcat(s, row);
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s "GREY_E"(account %d) - %d entries", nm, regid, rows);

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Close", "");
}

CMD:alog(playerid, params[]) return cmd_alogs(playerid, params);
CMD:alogs(playerid, params[])
{
    if(pAdmin[playerid] < 2)
        return Error(playerid, "You are not authorized to use this command!");

    if(isnull(params)) return Alog_Ask(playerid);

    return Alog_Show(playerid, params);
}

// The Founder alone. Wiping this is wiping the record of what staff did,
// and staff tidying up after themselves is the one thing it exists to stop.
stock Alog_Wipe(playerid, const want[])
{
    new regid = 0, nm[MAX_PLAYER_NAME];

    if(!Alog_Who(want, regid, nm, sizeof(nm)))
        return Error(playerid, "No account by that name or id.");

    new q[300];

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT COUNT(*) AS n FROM adminlog WHERE playerid=%d OR player='%e'", regid, nm);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_get_field_content_int(0, "n");

    // The punishments, each in its own table. Counted before they go, because
    // after they have gone there is nothing left to count.
    new punished = 0, n;

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT COUNT(*) AS n FROM bans WHERE user_banned='%e'", nm);
    mysql_query(g_SQL_handle, q, true);
    n = cache_get_field_content_int(0, "n");
    punished += n;

    new bans_gone = n;

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT COUNT(*) AS n FROM new_ban WHERE accountname='%e'", nm);
    mysql_query(g_SQL_handle, q, true);
    punished += cache_get_field_content_int(0, "n");

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT COUNT(*) AS n FROM mgbans WHERE reg_id=%d", regid);
    mysql_query(g_SQL_handle, q, true);
    punished += cache_get_field_content_int(0, "n");

    mysql_format(g_SQL_handle, q, sizeof(q),
        "SELECT COUNT(*) AS n FROM kicks WHERE player_regid=%d OR player='%e'", regid, nm);
    mysql_query(g_SQL_handle, q, true);
    punished += cache_get_field_content_int(0, "n");

    if(!rows && !punished) return Error(playerid, "There is nothing on record against them.");

    mysql_format(g_SQL_handle, q, sizeof(q),
        "DELETE FROM adminlog WHERE playerid=%d OR player='%e'", regid, nm);
    MySQL_updateQuery(q);

    // A ban, a minigame ban or a kick is a punishment and goes with the rest
    // of the record. Taking a live ban out of the table is an unban, which is
    // the point: the man has no record afterwards, and a record he does not
    // have cannot still be keeping him out.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "DELETE FROM bans WHERE user_banned='%e'", nm);
    MySQL_updateQuery(q);

    mysql_format(g_SQL_handle, q, sizeof(q),
        "DELETE FROM new_ban WHERE accountname='%e'", nm);
    MySQL_updateQuery(q);

    mysql_format(g_SQL_handle, q, sizeof(q),
        "DELETE FROM mgbans WHERE reg_id=%d", regid);
    MySQL_updateQuery(q);

    mysql_format(g_SQL_handle, q, sizeof(q),
        "DELETE FROM kicks WHERE player_regid=%d OR player='%e'", regid, nm);
    MySQL_updateQuery(q);

    new t[220];

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"Wiped "WHITE_E"%d "GREY_E"log entries and "WHITE_E"%d "GREY_E"punishments against "WHITE_E"%s "GREY_E"(account %d).",
        rows, punished, nm, regid);
    SendClientMessage(playerid, COLOR_GREY, t);

    if(bans_gone > 0)
        SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"That included a ban, so the account is no longer banned.");

    // Wiping a record is itself a thing staff did, and it is written down.
    format(t, sizeof(t), "wiped %d log entries and %d punishments for %s (%d)", rows, punished, nm, regid);
    AdminCommandLog("RLOG", playerid, INVALID_PLAYER_ID, t);

    format(t, sizeof(t), "4Server: 2%s(%i) wiped the logs of %s (account %d)", pName[playerid], playerid, nm, regid);
    IRC_GroupSay(ircGroup, IRC_CHANNEL, t), IRC_GroupSay(ircGroup, IRC_aCHANNEL, t);
    return 1;
}

CMD:rlog(playerid, params[])
{
    // Server Manager and above. The Director sits between Manager and Founder,
    // so he comes with it -- a command given to 8 and 10 but not 9 reads as a
    // bug however it was meant.
    if(pAdmin[playerid] < 8)
        return Error(playerid, "Only Server Manager and above can wipe a player's logs.");

    if(isnull(params))
        return ShowPlayerDialog(playerid, ALOG_RASK, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Wipe player logs",
            ""WHITE_E"Please enter an account name, or an account id.\n\n"RED_E"Everything staff has done to them is deleted "GREY_E"-- the logs, and the bans, minigame bans and kicks with them.\n\n"RED_E"If the account is banned, this unbans it. "GREY_E"This cannot be undone.",
            "Wipe", "Cancel");

    return Alog_Wipe(playerid, params);
}
