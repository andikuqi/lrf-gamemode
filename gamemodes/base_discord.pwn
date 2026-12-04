// =============================================================================
//                          Talking to Discord, safely
// =============================================================================
// The server cannot speak to Discord itself. SA-MP's own HTTP() does plain
// HTTP and Discord will only take HTTPS, and no plugin here does TLS -- so
// every "call the webhook from PAWN" answer is a dead end before it starts.
//
// What the server can do is write down what it wants said. A row goes into
// discord_queue; a small program on the machine reads the rows, posts them to
// the webhook for that channel, and marks them sent. The webhook URLs never
// enter the gamemode, which matters: a webhook URL is a password, and anybody
// who has one can post anything into the channel forever.
//
// The queue is also what makes this survive being offline. Discord being down,
// the relay not running, the token being rotated -- the rows wait, and when
// the relay comes back it says everything in the order it happened.

#define DSC_TEXT_LEN        400

// The channels, as the relay knows them. The name is what maps to a webhook in
// the config file, so these strings and that file have to agree.
#define DSC_ADMIN           "admin-logs"
#define DSC_VIP             "vip-membership"
#define DSC_STAFF           "admin-membership"
#define DSC_APPEALS         "ban-appeals"

stock Dsc_Tables()
{
    mysql_query(g_SQL_handle,
        "CREATE TABLE IF NOT EXISTS discord_queue ( \
            id INT NOT NULL AUTO_INCREMENT PRIMARY KEY, \
            channel VARCHAR(32) NOT NULL, \
            content VARCHAR(500) NOT NULL, \
            made_at INT NOT NULL, \
            sent_at INT NOT NULL DEFAULT 0, \
            KEY unsent (sent_at, id) )", false);

    return 1;
}

// Colour codes are for a game screen. In Discord they are noise, and {FFFFFF}
// happens to be six characters that look like a typo to everybody reading.
stock Dsc_Strip(const in[], out[], size)
{
    new n = 0, i = 0, len = strlen(in);

    while(i < len && n < size - 1)
    {
        // {RRGGBB}
        if(in[i] == '{')
        {
            new close = i + 7;

            if(close < len && in[close] == '}') { i = close + 1; continue; }
        }

        // ~r~, ~n~ and the rest of the game-text codes.
        if(in[i] == '~' && i + 2 < len && in[i + 2] == '~') { i += 3; continue; }

        out[n++] = in[i++];
    }

    out[n] = EOS;
    return n;
}

// One line for Discord. Everything goes through here, so there is one place
// that knows what the table looks like.
stock Dsc_Say(const channel[], const text[])
{
    new clean[DSC_TEXT_LEN], q[700];

    Dsc_Strip(text, clean, sizeof(clean));

    // A line that is only spaces after the colours came off says nothing.
    new any = 0;

    for(new i = 0; clean[i] != EOS; i++) if(clean[i] > ' ') { any = 1; break; }

    if(!any) return 0;

    mysql_format(g_SQL_handle, q, sizeof(q),
        "INSERT INTO discord_queue (channel,content,made_at) VALUES ('%e','%e',%d)",
        channel, clean, gettime());

    MySQL_updateQuery(q);
    return 1;
}

// -----------------------------------------------------------------------------
//                            the things worth saying
// -----------------------------------------------------------------------------

// Somebody paid, in cookies or on the website, and now holds a tier. The
// website writes its own row straight into discord_queue -- this is the
// in-game half, so the channel reads the same either way.
// A card in #vip-membership. The relay turns "@vip|name|account|tier|days" into
// the card; days 0 is permanent.
stock Dsc_VipBought(playerid, tier, days)
{
    if(tier <= 0) return 0;

    new t[120];

    format(t, sizeof(t), "@vip|%s|%d|%d|%d", pName[playerid], pRegID[playerid], tier, days);

    return Dsc_Say(DSC_VIP, t);
}

// A card in #admin-membership: "@admin|name|account|rank|level|level before".
// From 0 is a new member of staff; from anything else is a promotion.
stock Dsc_AdminMade(playerid, const rank[], level, before)
{
    new t[120];

    format(t, sizeof(t), "@admin|%s|%d|%s|%d|%d", pName[playerid], pRegID[playerid], rank, level, before);

    return Dsc_Say(DSC_STAFF, t);
}

// -----------------------------------------------------------------------------

// What is waiting, and what has gone. If the channel is silent this says which
// half is broken: rows piling up means the relay is not running, no rows at
// all means the server is not writing them.
CMD:discordqueue(playerid)
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    mysql_query(g_SQL_handle,
        "SELECT COUNT(*) AS n FROM discord_queue WHERE sent_at=0", true);

    new waiting = cache_num_rows() ? (cache_get_field_content_int(0, "n")) : (0);

    mysql_query(g_SQL_handle,
        "SELECT COUNT(*) AS n FROM discord_queue WHERE sent_at>0", true);

    new sent = cache_num_rows() ? (cache_get_field_content_int(0, "n")) : (0);

    new t[200];

    format(t, sizeof(t), ""GREY_E"Discord queue: "WHITE_E"%d "GREY_E"waiting, "WHITE_E"%d "GREY_E"sent. %s",
        waiting, sent,
        (waiting > 40) ? (""RED_E"The relay is not running.") : (""GREY_E"Healthy."));

    return SendClientMessage(playerid, COLOR_GREY, t);
}

// A line typed by hand, for testing the whole chain end to end.
CMD:discordsay(playerid, params[])
{
    if(pAdmin[playerid] < 9) return Error(playerid, "You are not authorized to use this command!");

    new chan[32], text[220];

    if(sscanf(params, "s[32]s[220]", chan, text))
        return Usage(playerid, "/discordsay <admin-logs/vip-membership/admin-membership/ban-appeals> <text>");

    Dsc_Say(chan, text);

    return SendClientMessage(playerid, COLOR_GREY,
        ""GREY_E"Queued. It is posted within a minute, or "WHITE_E"/discordqueue"GREY_E" says why not.");
}
