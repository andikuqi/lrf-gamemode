// =============================================================================
//                      Score, split by where it was earned
// =============================================================================
// One number told you a man had 3,000 score. It could not tell you whether he
// got it in the derby or robbing banks. These six can.
//
// Nothing here decides how much a thing is worth -- that is still whatever the
// mode already gave. All this does is ask where he was standing when he earned
// it, and put the same number in that bucket as well.
//
// Points taken away go nowhere: a punishment was not earned in a minigame, and
// subtracting it from one would make a man look worse at the derby because he
// swore in chat.

#define SC_FREEROAM         0
#define SC_DM               1
#define SC_CNR              2
#define SC_DERBY            3
#define SC_RACES            4
#define SC_FALLOUT          5
#define SC_SLOTS            6

new pModeScore[MAX_PLAYERS][SC_SLOTS];

// The column each bucket lives in.
stock Score_Column(slot, out[], size)
{
    switch(slot)
    {
        case SC_DM:         return format(out, size, "dm_score");
        case SC_CNR:        return format(out, size, "cnr_score");
        case SC_DERBY:      return format(out, size, "derby_score");
        case SC_RACES:      return format(out, size, "races_score");
        case SC_FALLOUT:    return format(out, size, "fallouts_score");
    }

    return format(out, size, "freeroam_score");
}

// Where he is, in the only terms this cares about. The order matters: a derby
// happens inside a stunt area and a race participant is also standing in
// freeroam, so the narrower answer is given first and freeroam is what is left
// when nothing else claims him.
stock Score_Where(playerid)
{
    if(InDerby[playerid] != 0 || doingStunt[playerid] == 19) return SC_DERBY;
    if(doingStunt[playerid] == 18) return SC_FALLOUT;
    if(RaceParticipant[playerid] != 0) return SC_RACES;
    if(InDM[playerid] == 13) return SC_CNR;
    if(InDM[playerid] != 0) return SC_DM;

    return SC_FREEROAM;
}

// Called from GivePlayerScore, which is further down the file than this is.
forward Score_Add(playerid, amount);
public Score_Add(playerid, amount)
{
    if(amount <= 0) return 0;
    if(!pLogged[playerid]) return 0;

    // No account, nothing to write against -- the bot is logged in but
    // has no row, and reg_id 0 belongs to nobody.
    if(pRegID[playerid] < 1) return 0;

    new slot = Score_Where(playerid), col[20], q[160];

    pModeScore[playerid][slot] += amount;

    Score_Column(slot, col, sizeof(col));

    format(q, sizeof(q), "UPDATE players SET %s=%d WHERE reg_id=%d",
        col, pModeScore[playerid][slot], pRegID[playerid]);

    MySQL_updateQuery(q);
    return 1;
}

// Nothing about the last man in this slot is true of this one.
stock Score_Reset(playerid)
{
    for(new i = 0; i < SC_SLOTS; i++) pModeScore[playerid][i] = 0;

    return 1;
}

// Read out of the row the login already fetched. It must be called while that
// cache is still the live one -- a second query would replace it.
stock Score_Load(playerid)
{
    pModeScore[playerid][SC_FREEROAM] = cache_get_field_content_int(0, "freeroam_score");
    pModeScore[playerid][SC_DM]       = cache_get_field_content_int(0, "dm_score");
    pModeScore[playerid][SC_CNR]      = cache_get_field_content_int(0, "cnr_score");
    pModeScore[playerid][SC_DERBY]    = cache_get_field_content_int(0, "derby_score");
    pModeScore[playerid][SC_RACES]    = cache_get_field_content_int(0, "races_score");
    pModeScore[playerid][SC_FALLOUT]  = cache_get_field_content_int(0, "fallouts_score");

    return 1;
}

// An address on the local network belongs to no country, and the lookup
// says "private range" -- which is a fact about the network, not about the
// man. Anything that is not a country reads as the United States.
stock Country_Nice(country[], size)
{
    if(strlen(country) < 2 || strfind(country, "private", true) != -1
        || strcmp(country, "Unknown", true) == 0)
        return format(country, size, "United States Of America");

    return 1;
}
