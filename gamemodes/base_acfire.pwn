// =============================================================================
//                     Firing faster than the gun can fire
// =============================================================================
// Every weapon in this game has a rate it will not exceed. A rapid fire cheat
// works by ignoring it -- which means the evidence is a single number, the
// milliseconds between two shots, and there is nothing to interpret.
//
// The hard part is not the measurement. It is knowing what the real minimum
// is, and that is not something to take from a table on the internet: this
// server runs at ninety frames, on a particular build, with players on a
// particular connection, and the number that matters is the one it actually
// produces.
//
// So this learns before it judges. In learning mode it records the fastest
// honest interval it has ever seen for each weapon and does nothing else.
// When those numbers have settled after real play, they become the thresholds
// -- with a margin, because the fastest thing a player did once is not the
// line to ban at.

#define ACF_OFF             0
#define ACF_LEARN           1       // record the fastest honest interval
#define ACF_ON              2       // and act on it

#define ACF_MARGIN          70      // per cent of the honest minimum to allow
#define ACF_STREAK          3       // impossible shots in a row before saying so
#define ACF_FILE            "acfire.txt"

new acfMode = ACF_LEARN;

// Last shot, per player per weapon, so switching guns does not look like speed.
new acfLastShot[MAX_PLAYERS][47];
new acfStreak[MAX_PLAYERS][47];

// The fastest gap ever seen for each weapon, across everybody. Starts
// impossibly high so the first honest shot sets it.
new acfFloor[47] = {99999, ...};

// A weapon this is worth watching. Anything that is not a gun with a rate --
// fists, melee, the rocket launchers, the flamethrower -- is left alone.
stock bool:Acf_Watched(w)
{
    switch(w)
    {
        case 22 .. 34: return true;     // pistols through the sniper rifle
        case 38: return true;           // minigun
    }
    return false;
}

stock Acf_Name(w, out[], len)
{
    switch(w)
    {
        case 22: format(out, len, "Colt 45");
        case 23: format(out, len, "Silenced 9mm");
        case 24: format(out, len, "Desert Eagle");
        case 25: format(out, len, "Shotgun");
        case 26: format(out, len, "Sawn-Off");
        case 27: format(out, len, "Combat Shotgun");
        case 28: format(out, len, "Micro SMG");
        case 29: format(out, len, "MP5");
        case 30: format(out, len, "AK-47");
        case 31: format(out, len, "M4");
        case 32: format(out, len, "Tec-9");
        case 33: format(out, len, "Country Rifle");
        case 34: format(out, len, "Sniper Rifle");
        case 38: format(out, len, "Minigun");
        default: format(out, len, "weapon %d", w);
    }
    return 1;
}

stock Acf_Reset(playerid)
{
    for(new w = 0; w < 47; w++)
    {
        acfLastShot[playerid][w] = 0;
        acfStreak[playerid][w] = 0;
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                              every shot fired
// -----------------------------------------------------------------------------

stock Acf_OnShot(playerid, weaponid)
{
    if(acfMode == ACF_OFF) return 0;
    if(!Acf_Watched(weaponid)) return 0;

    new now = GetTickCount(), was = acfLastShot[playerid][weaponid];

    acfLastShot[playerid][weaponid] = now;

    if(was == 0) return 0;

    new gap = now - was;

    // A tick count that has wrapped, or a shot from before a reconnect.
    if(gap <= 0 || gap > 5000) return 0;

    if(acfMode == ACF_LEARN)
    {
        // The fastest anybody has managed honestly. Nothing is said and
        // nothing is judged; this is the number being collected.
        if(gap < acfFloor[weaponid]) acfFloor[weaponid] = gap;

        return 0;
    }

    // Nothing learned for this weapon yet, so there is nothing to compare
    // against and no honest way to accuse anybody.
    if(acfFloor[weaponid] >= 99999) return 0;

    new allowed = (acfFloor[weaponid] * ACF_MARGIN) / 100;

    if(gap >= allowed)
    {
        acfStreak[playerid][weaponid] = 0;
        return 0;
    }

    // One impossible gap is a hiccup in the network. Three in a row is a gun
    // that is not obeying the game.
    acfStreak[playerid][weaponid]++;

    if(acfStreak[playerid][weaponid] < ACF_STREAK) return 0;

    acfStreak[playerid][weaponid] = 0;

    new wname[24], note[48];

    Acf_Name(weaponid, wname, sizeof(wname));

    format(note, sizeof(note), "%s at %dms, honest floor %dms", wname, gap, acfFloor[weaponid]);

    Ac_Alert(playerid, "Rapid Fire", note);
    return 1;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

CMD:rapidfire(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new what[10], t[240];

    if(sscanf(params, "s[10]", what))
    {
        format(t, sizeof(t), ""RED_E"Server: "GREY_E"Rapid fire watching is "WHITE_E"%s"GREY_E". "WHITE_E"/rapidfire off | learn | on | stats | forget",
            (acfMode == ACF_ON) ? ("armed") : ((acfMode == ACF_LEARN) ? ("learning") : ("off")));

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    if(!strcmp(what, "stats", true))
    {
        new s[900], row[110], wname[24], n = 0;

        strcat(s, ""GREY_E"Weapon\tFastest honest\tWould flag under\n");

        for(new w = 0; w < 47; w++)
        {
            if(acfFloor[w] >= 99999) continue;

            Acf_Name(w, wname, sizeof(wname));

            format(row, sizeof(row), ""WHITE_E"%s\t%dms\t%dms\n",
                wname, acfFloor[w], (acfFloor[w] * ACF_MARGIN) / 100);

            strcat(s, row);
            n++;
        }

        if(!n) return Error(playerid, "Nothing learned yet. Somebody has to fire a gun first.");

        strcat(s, "\n"GREY_E"These are measured on this server, not copied from a table.\n");
        strcat(s, ""GREY_E"Let them settle over real play before arming.");

        return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
            ""ORANGE_E"server: "WHITE_E"Rapid Fire -- what has been learned", s, "OK", "");
    }

    if(!strcmp(what, "forget", true))
    {
        for(new w = 0; w < 47; w++) acfFloor[w] = 99999;

        return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Everything learned has been cleared. It starts again from the next shot.");
    }

    if(!strcmp(what, "off", true)) acfMode = ACF_OFF;
    else if(!strcmp(what, "learn", true)) acfMode = ACF_LEARN;
    else if(!strcmp(what, "on", true)) acfMode = ACF_ON;
    else return Usage(playerid, "/rapidfire off | learn | on | stats | forget");

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"Rapid fire watching is now "WHITE_E"%s"GREY_E".",
        (acfMode == ACF_ON) ? ("armed -- staff are told when a gun beats its own rate") :
        ((acfMode == ACF_LEARN) ? ("learning -- recording honest rates, saying nothing") : ("off")));

    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[ACFIRE] %s(%d) set the mode to %d", pName[playerid], playerid, acfMode);
    return 1;
}
