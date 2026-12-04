// =============================================================================
//                      A door closed for a while, not for good
// =============================================================================
// A ban is for somebody who should not come back. A cooldown is for somebody
// who should -- tomorrow, or in six hours, once whatever happened has cooled.
//
// It exists because of the one thing the policy forbids above all: an admin
// banning a player for beating him. That is not a ban offence; it is not an
// offence at all. So the answer to it is not a lighter ban, it is a different
// thing with a different name, which the staff log records as what it is.
//
// Unlike a ban it is tied to the ACCOUNT, not the IP. A cooldown is a pause on
// a person, and punishing a household's connection for one man's evening is
// how a server loses three players instead of one.
//
// Note on strings: every format() here keeps its text on one line. PAWN only
// joins string literals that sit on the SAME line, and a message broken across
// two is a compile error in a file nobody has touched for months.

#define CD_STAFF_LEVEL      8       // who may give one
#define CD_MAX_HOURS        720     // thirty days, in the hours command
#define CD_MAX_DAYS         30

// Set up once. Harmless every time after that, which is why the result is not
// read: the table either exists or this did nothing.
stock Cd_Install()
{
    mysql_query(g_SQL_handle, "CREATE TABLE IF NOT EXISTS cooldowns (reg_id INT NOT NULL PRIMARY KEY, name VARCHAR(24) NOT NULL, ip VARCHAR(16) NOT NULL DEFAULT '', admin VARCHAR(24) NOT NULL, reason VARCHAR(64) NOT NULL, made_at INT NOT NULL, until_time INT NOT NULL) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4", false);

    // For tables made before the address was part of this. Fails harmlessly
    // once the column is there, which is why the answer is not read.
    mysql_query(g_SQL_handle, "ALTER TABLE cooldowns ADD COLUMN ip VARCHAR(16) NOT NULL DEFAULT ''", false);
    mysql_query(g_SQL_handle, "CREATE INDEX cd_ip ON cooldowns (ip)", false);

    return 1;
}

// How long is left, in seconds, or 0 when there is nothing on him.
//
// An expired row is deleted as it is read. A record of a cooldown that has run
// out is of no use to anybody, and it would otherwise sit there for ever
// looking like a live one.
stock Cd_Left(regid)
{
    if(regid < 1) return 0;

    new q[120], left = 0;

    format(q, sizeof(q), "SELECT until_time FROM cooldowns WHERE reg_id=%d", regid);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() < 1) return 0;

    left = cache_get_field_content_int(0, "until_time") - gettime();

    if(left > 0) return left;

    format(q, sizeof(q), "DELETE FROM cooldowns WHERE reg_id=%d", regid);
    mysql_query(g_SQL_handle, q, false);

    return 0;
}

// Days, hours and minutes, written the way a man reads them.
stock Cd_Spell(secs, out[], len)
{
    new h = secs / 3600, m = (secs % 3600) / 60;

    if(h >= 24)
    {
        new d = h / 24, r = h % 24;
        format(out, len, "%d day%s %d hour%s", d, (d == 1) ? ("") : ("s"), r, (r == 1) ? ("") : ("s"));
    }
    else if(h > 0) format(out, len, "%d hour%s %d min", h, (h == 1) ? ("") : ("s"), m);
    else format(out, len, "%d minute%s", m, (m == 1) ? ("") : ("s"));

    return 1;
}

// The board he is shown on the way out. Built to read like the ban board,
// because it is the same moment for him -- but it never says banned, and it
// says when he may come back rather than how to appeal.
stock Cd_Board(playerid, const admin[], const reason[], secs)
{
    new left[32], body[640];

    Cd_Spell(secs, left, sizeof(left));

    for(new i = 0; i < 6; i++) SendClientMessage(playerid, -1, " ");

    SendClientMessage(playerid, COLOR_RED, "YOU ARE ON A COOLDOWN");

    format(body, sizeof(body), ""SERVER_INITIALS" "GREY_E"Staff: %s", admin);
    SendClientMessage(playerid, COLOR_GREY, body);

    format(body, sizeof(body), ""SERVER_INITIALS" "GREY_E"Reason: %s", reason);
    SendClientMessage(playerid, COLOR_GREY, body);

    format(body, sizeof(body), ""SERVER_INITIALS" "GREY_E"You may play again in: %s", left);
    SendClientMessage(playerid, COLOR_GREY, body);

    SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY_E"This is not a ban. Nothing on your account is lost.");

    format(body, sizeof(body), ""ADMINACTION_E"COOLDOWN\n\n"ADMINACTION_E"Name: "WHITE_E"%s\n"ADMINACTION_E"Account ID: "WHITE_E"%d\n"ADMINACTION_E"Staff: "WHITE_E"%s\n"ADMINACTION_E"Reason: "WHITE_E"%s\n"ADMINACTION_E"You may play again in: "WHITE_E"%s\n\n"GREY2_E"A cooldown is a pause, not a ban. Your account, your houses, your vehicles and your score are untouched and waiting.\n\n"WHITE_E"If you believe this was unfair, say so on our Discord.", pName[playerid], pRegID[playerid], admin, reason, left);

    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ADMINACTION_E"COOLDOWN", body, "Exit", "");

    GameTextForPlayer(playerid, "~r~~h~Cooldown!", 4000, 5);
    return 1;
}

forward Cd_Boot(playerid);
public Cd_Boot(playerid)
{
    if(IsPlayerConnected(playerid)) Kick(playerid);
}

// The address, asked about at connect -- before a name, before a password,
// before anything he is able to change. The account check below only fires
// once he has logged in, and a man on a fresh account never does.
//
// A house with two players shares one address, so this keeps the other one out
// as well while it runs. That is what covering the address means; it is also
// why /uncooldown sits at the same rank as /cooldown.
stock Cd_OnConnect(playerid)
{
    new ip[16], q[200], left = 0;

    GetPlayerIp(playerid, ip, sizeof(ip));

    if(!ip[0]) return 0;

    mysql_format(g_SQL_handle, q, sizeof(q), "SELECT admin, reason, until_time FROM cooldowns WHERE ip='%e' ORDER BY until_time DESC LIMIT 1", ip);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() < 1) return 0;

    left = cache_get_field_content_int(0, "until_time") - gettime();

    if(left <= 0)
    {
        mysql_format(g_SQL_handle, q, sizeof(q), "DELETE FROM cooldowns WHERE ip='%e' AND until_time <= %d", ip, gettime());
        mysql_query(g_SQL_handle, q, false);
        return 0;
    }

    new admin[24], reason[64];

    admin[0] = EOS;
    reason[0] = EOS;

    cache_get_field_content(0, "admin", admin, g_SQL_handle, sizeof(admin));
    cache_get_field_content(0, "reason", reason, g_SQL_handle, sizeof(reason));

    Cd_Board(playerid, admin, reason, left);
    SetTimerEx("Cd_Boot", 1200, false, "i", playerid);

    return 1;
}

// Checked the moment he is logged in, which is the first moment his account is
// known. Before that there is only a name, and a name is not an account.
stock Cd_OnLogin(playerid)
{
    new secs = Cd_Left(pRegID[playerid]);

    if(!secs) return 0;

    new q[140], admin[24], reason[64];

    admin[0] = EOS;
    reason[0] = EOS;

    format(q, sizeof(q), "SELECT admin, reason FROM cooldowns WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0)
    {
        cache_get_field_content(0, "admin", admin, g_SQL_handle, sizeof(admin));
        cache_get_field_content(0, "reason", reason, g_SQL_handle, sizeof(reason));
    }

    Cd_Board(playerid, admin, reason, secs);

    // Long enough to read it. Kicking in the same frame as a dialog throws him
    // out before the box has drawn.
    SetTimerEx("Cd_Boot", 1200, false, "i", playerid);
    return 1;
}

// The one that does the work, with the length already in seconds.
stock Cd_Give(playerid, otherid, secs, const reason[])
{
    new q[340], spelled[32], t[220];

    Cd_Spell(secs, spelled, sizeof(spelled));

    new ip[16];
    GetPlayerIp(otherid, ip, sizeof(ip));

    mysql_format(g_SQL_handle, q, sizeof(q), "REPLACE INTO cooldowns (reg_id, name, ip, admin, reason, made_at, until_time) VALUES (%d, '%e', '%e', '%e', '%e', %d, %d)", pRegID[otherid], pName[otherid], ip, pName[playerid], reason, gettime(), gettime() + secs);
    mysql_query(g_SQL_handle, q, false);

    // Said out loud, by name, the same way a ban is. A cooldown nobody sees is
    // a cooldown nobody can question, and quiet punishments are the whole
    // reason this command had to exist.
    format(t, sizeof(t), ""RED_E"STAFF: "ADMINACTION_E"%s(%d) has given %s(%d) a cooldown of %s "ADMINACTION_E"[Reason: %s]", pName[playerid], playerid, pName[otherid], otherid, spelled, reason);
    SendClientMessageToAll(COLOR_ADMINACTION, t);

    format(t, sizeof(t), "4STAFF: 3%s(%d) gave %s(%d) a %s cooldown [%s]", pName[playerid], playerid, pName[otherid], otherid, spelled, reason);
    IRC_GroupSay(ircGroup, IRC_CHANNEL, t), IRC_GroupSay(ircGroup, IRC_aCHANNEL, t);

    // A copy, because AdminCommandLog escapes what it is handed and so wants
    // somewhere it may write.
    new logged[64];
    format(logged, sizeof(logged), "%s", reason);

    AdminCommandLog("COOLDOWN", playerid, otherid, logged);

    Cd_Board(otherid, pName[playerid], reason, secs);
    SetTimerEx("Cd_Boot", 1200, false, "i", otherid);

    return 1;
}

// -----------------------------------------------------------------------------
//                               the commands
// -----------------------------------------------------------------------------

CMD:cooldown(playerid, params[])
{
    if(pAdmin[playerid] < CD_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new target, hours, reason[64];

    if(sscanf(params, "k<player_name>ds[64]", target, hours, reason))
        return Usage(playerid, "/cooldown <ID/name> <hours> <reason>");

    if(target == INVALID_PLAYER_ID) return Error(playerid, "Player not connected!");
    if(!StaffTargetOK(playerid, target)) return 1;
    if(pRegID[target] < 1) return Error(playerid, "He is not logged in, so there is no account to pause.");

    if(hours < 1 || hours > CD_MAX_HOURS) return Error(playerid, "Between one hour and 720. For longer, use /cooldownd.");

    return Cd_Give(playerid, target, hours * 3600, reason);
}

CMD:cooldownd(playerid, params[])
{
    if(pAdmin[playerid] < CD_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new target, days, reason[64];

    if(sscanf(params, "k<player_name>ds[64]", target, days, reason))
        return Usage(playerid, "/cooldownd <ID/name> <days> <reason>");

    if(target == INVALID_PLAYER_ID) return Error(playerid, "Player not connected!");
    if(!StaffTargetOK(playerid, target)) return 1;
    if(pRegID[target] < 1) return Error(playerid, "He is not logged in, so there is no account to pause.");

    if(days < 1 || days > CD_MAX_DAYS) return Error(playerid, "Between one day and thirty. Longer than that is a ban, and should be called one.");

    return Cd_Give(playerid, target, days * 86400, reason);
}

// Lifting one. Deliberately the same level that gives them: a punishment a man
// cannot undo is worse than a ban, because a ban at least has /unban.
CMD:uncooldown(playerid, params[])
{
    if(pAdmin[playerid] < CD_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new who[24];

    if(sscanf(params, "s[24]", who)) return Usage(playerid, "/uncooldown <account name>");

    new q[200];

    mysql_format(g_SQL_handle, q, sizeof(q), "SELECT reg_id FROM cooldowns WHERE name='%e'", who);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() < 1) return Error(playerid, "There is no cooldown on that name.");

    mysql_format(g_SQL_handle, q, sizeof(q), "DELETE FROM cooldowns WHERE name='%e'", who);
    mysql_query(g_SQL_handle, q, false);

    new t[180];

    format(t, sizeof(t), ""RED_E"STAFF: "ADMINACTION_E"%s(%d) has lifted the cooldown on %s.", pName[playerid], playerid, who);
    SendClientMessageToAll(COLOR_ADMINACTION, t);

    AdminCommandLog("UNCOOLDOWN", playerid, INVALID_PLAYER_ID, who);
    return 1;
}

// Who is sitting one out, and for how much longer.
CMD:cooldowns(playerid)
{
    if(pAdmin[playerid] < CD_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    mysql_query(g_SQL_handle, "SELECT name, admin, reason, until_time FROM cooldowns ORDER BY until_time ASC", true);

    new rows = cache_num_rows();

    if(!rows) return Error(playerid, "Nobody is on a cooldown.");

    new s[1400], row[200], nm[24], ad[24], rs[64], left[32];

    strcat(s, ""WHITE_E"Player\tStaff\tLeft\tReason\n");

    for(new i = 0; i < rows && i < 20; i++)
    {
        cache_get_field_content(i, "name", nm, g_SQL_handle, sizeof(nm));
        cache_get_field_content(i, "admin", ad, g_SQL_handle, sizeof(ad));
        cache_get_field_content(i, "reason", rs, g_SQL_handle, sizeof(rs));

        Cd_Spell(cache_get_field_content_int(i, "until_time") - gettime(), left, sizeof(left));

        format(row, sizeof(row), ""WHITE_E"%s\t"GREY_E"%s\t"YELLOW_E"%s\t"GREY_E"%s\n", nm, ad, left, rs);
        strcat(s, row);
    }

    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS, ""ORANGE_E"server: "WHITE_E"Cooldowns", s, "Close", "");
    return 1;
}
