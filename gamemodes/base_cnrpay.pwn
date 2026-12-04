// =============================================================================
//                        What Cops and Robbers pays
// =============================================================================
// Every payout in the round, in one table, so that changing what a bank is
// worth is changing one number rather than hunting seven copies of the same
// block through two thousand lines.
//
// It was seven copies. The robbery reward was a switch over random(7) where
// each branch hardcoded an amount and then repeated the same ten lines of
// message, IRC, counter and database write. Adding a VIP tier to that would
// have meant forty-two branches.
//
// The tiers run 0 to 5: nobody, Royal, Prime, Elite, Legendary, Emperor. Where
// the plan gives one figure for a rank, both the cop and the SWAT column carry
// it; they only separate from Elite upwards, which is where SWAT starts being
// worth more than the uniform it replaces.

#define PAY_TIERS           6

#define PAY_SHOP            0
#define PAY_BANK            1
#define PAY_FEDERAL         2
#define PAY_VENUE           3
#define PAY_CASINO          4
#define PAY_ARREST          5       // cop
#define PAY_ARREST_SWAT     6
#define PAY_STOPROB         7       // cop
#define PAY_STOPROB_SWAT    8
#define PAY_KILL            9

#define PAY_KINDS           10

// The low and the high of each, per tier. A robbery pays somewhere between.
new const gPayLow[PAY_KINDS][PAY_TIERS] =
{
//   none      Royal     Prime     Elite     Legend    Emperor
    {  10000,    12000,    15000,    20000,    25000,    30000},   // shop
    { 100000,   190000,   240000,   450000,   730000,   920000},   // bank
    { 200000,   350000,   500000,   730000,   920000,  1300000},   // federal
    {  10000,    25000,    40000,    50000,    72000,    90000},   // venue
    {  80000,   120000,   150000,   180000,   220000,   300000},   // casino
    {   6500,     8500,    10000,    12000,    15000,    25000},   // arrest, cop
    {   6500,     8500,    10000,    17000,    22000,    30000},   // arrest, swat
    {  11500,    13500,    15000,    20000,    25000,    45000},   // stopped a robbery, cop
    {  11500,    13500,    15000,    30000,    40000,    75000},   // stopped a robbery, swat
    {   4500,     4500,     4500,     4500,     4500,     4500}    // a kill
};

new const gPayHigh[PAY_KINDS][PAY_TIERS] =
{
    {  25000,    30000,    35000,    45000,    55000,    70000},   // shop
    { 190000,   240000,   450000,   700000,   900000,  1200000},   // bank
    { 400000,   500000,   650000,   800000,  1100000,  2000000},   // federal
    {  25000,    40000,    50000,    70000,    82000,   100000},   // venue
    { 100000,   150000,   180000,   210000,   300000,   500000},   // casino
    {   6500,     8500,    10000,    12000,    15000,    25000},   // arrest, cop
    {   6500,     8500,    10000,    17000,    22000,    30000},   // arrest, swat
    {  11500,    13500,    15000,    20000,    25000,    45000},   // stopped a robbery, cop
    {  11500,    13500,    15000,    30000,    40000,    75000},   // stopped a robbery, swat
    {   4500,     4500,     4500,     4500,     4500,     4500}    // a kill
};

// Cookies come with the federal bank and nothing else.
#define PAY_FED_COOKIES     2

// One line of a price list: "$190,000 - $240,000", or just the figure when
// the low and the high are the same. For the VIP pages, which have no player
// to ask about and want a tier straight.
stock Pay_RangeText(kind, tier, out[], size)
{
    out[0] = EOS;

    if(kind < 0 || kind >= PAY_KINDS) return 0;
    if(tier < 0 || tier >= PAY_TIERS) return 0;

    new lo = gPayLow[kind][tier], hi = gPayHigh[kind][tier];

    if(lo == hi) format(out, size, "$%s", ToCurrency(lo));
    else format(out, size, "$%s - $%s", ToCurrency(lo), ToCurrency(hi));

    return 1;
}

// The whole money block for one tier, ready to strcat onto a dialog. Ranks
// below Elite are paid the same in a uniform as in SWAT gear, so those two
// lines are one until they separate.
stock Pay_InfoBlock(tier, out[], size)
{
    new a[32], b[32], c[32], d[32], e[32], f[32], g[32];

    Pay_RangeText(PAY_BANK, tier, a, sizeof(a));
    Pay_RangeText(PAY_FEDERAL, tier, b, sizeof(b));
    Pay_RangeText(PAY_VENUE, tier, c, sizeof(c));
    Pay_RangeText(PAY_CASINO, tier, d, sizeof(d));
    Pay_RangeText(PAY_ARREST, tier, e, sizeof(e));
    Pay_RangeText(PAY_STOPROB, tier, f, sizeof(f));
    Pay_RangeText(PAY_KILL, tier, g, sizeof(g));

    format(out, size,
        ""WHITE_E"Bank robbery - {00FF00}%s\n"WHITE_E"Federal bank - {00FF00}%s "WHITE_E"once per city\n"WHITE_E"Venue robbery - {00FF00}%s\n"WHITE_E"Casino robbery - {00FF00}%s\n",
        a, b, c, d);

    new tail[256];

    if(gPayLow[PAY_ARREST][tier] == gPayLow[PAY_ARREST_SWAT][tier]
        && gPayLow[PAY_STOPROB][tier] == gPayLow[PAY_STOPROB_SWAT][tier])
    {
        format(tail, sizeof(tail),
            ""WHITE_E"Arrest - {00FF00}%s\n"WHITE_E"Stop a robbery - {00FF00}%s\n"WHITE_E"Kill a cop or a player - {00FF00}%s\n",
            e, f, g);
    }
    else
    {
        new es[32], fs[32];

        Pay_RangeText(PAY_ARREST_SWAT, tier, es, sizeof(es));
        Pay_RangeText(PAY_STOPROB_SWAT, tier, fs, sizeof(fs));

        format(tail, sizeof(tail),
            ""WHITE_E"Arrest as a cop - {00FF00}%s  "WHITE_E"as SWAT - {00FF00}%s\n"WHITE_E"Stop a robbery as a cop - {00FF00}%s  "WHITE_E"as SWAT - {00FF00}%s\n"WHITE_E"Kill a cop or a player - {00FF00}%s\n",
            e, es, f, fs, g);
    }

    strcat(out, tail, size);
    return 1;
}

stock Pay_Tier(playerid)
{
    new t = pPremium[playerid];

    if(t < 0) t = 0;
    if(t >= PAY_TIERS) t = PAY_TIERS - 1;

    return t;
}

// The amount, rolled inside the range for that tier. A fixed figure has the
// same low and high, so it comes back unchanged without a special case.
stock Pay_Amount(playerid, kind)
{
    if(kind < 0 || kind >= PAY_KINDS) return 0;

    new t = Pay_Tier(playerid);
    new lo = gPayLow[kind][t], hi = gPayHigh[kind][t];

    if(hi <= lo) return lo;

    // Rounded to the nearest hundred, so a robbery reads as money rather than
    // as a random number.
    return ((lo + random(hi - lo)) / 100) * 100;
}

// Which of the columns above a place belongs to. The ids are the old
// hand-written list; anything from 900 up is a venue, which is the newer
// system and numbers itself.
// The same question, for a place that has a name rather than one of the
// old numbers. Every casino a player can rob is a venue now, and a venue
// was being paid the shop-and-clothes rate whatever was inside it.
//
// The name is passed in because this file is included six ahead of the
// one that holds the venues, and cannot ask them anything.
stock Pay_KindOfStoreNamed(store, const name[])
{
    if(store >= 900 && strfind(name, "Casino", true) != -1) return PAY_CASINO;

    return Pay_KindOfStore(store);
}

stock Pay_KindOfStore(store)
{
    if(store >= 900) return PAY_VENUE;

    switch(store)
    {
        case 800: return PAY_FEDERAL;
        case 3, 7, 8, 10: return PAY_CASINO;
        case 5, 6, 90, 91, 92, 93, 94, 95, 96: return PAY_BANK;
    }
    return PAY_SHOP;
}

// What the radio and the chat call it.
stock Pay_KindName(kind, out[], len)
{
    switch(kind)
    {
        case PAY_BANK: format(out, len, "Bank Robbery");
        case PAY_FEDERAL: format(out, len, "Federal Bank Robbery");
        case PAY_VENUE: format(out, len, "Robbery");
        case PAY_CASINO: format(out, len, "Casino Robbery");
        default: format(out, len, "Robbery");
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                      the federal bank, once per city
// -----------------------------------------------------------------------------
// The biggest payout in the round, so it is the one worth locking. A player
// gets one attempt per city, and the lock lifts when the round moves -- which
// is what makes moving city worth waiting for.

new gPayFedDone[MAX_PLAYERS];       // which city he last took it in, plus one

stock Pay_FedReset(playerid)
{
    gPayFedDone[playerid] = 0;
    return 1;
}

// Everybody's lock is lifted when the round moves. Called from the city change.
stock Pay_FedNewCity()
{
    foreach(new i : Player) gPayFedDone[i] = 0;

    return 1;
}

stock bool:Pay_FedAllowed(playerid)
{
    return (gPayFedDone[playerid] != gCnrCity + 1);
}

stock Pay_FedTaken(playerid)
{
    gPayFedDone[playerid] = gCnrCity + 1;
    return 1;
}
