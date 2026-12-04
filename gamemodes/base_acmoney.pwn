// =============================================================================
//                         Money the server did not give
// =============================================================================
// A money hack does not steal from anybody. It writes a number into the
// player's own copy of the game -- and on a server that never checks, that
// number is the only one there is.
//
// This one already keeps its own: pCash[playerid] is what the server believes,
// written every time money changes hands and saved to the database. The client
// is only ever shown it. Nothing was comparing the two.
//
// So: every few seconds, ask the client what it thinks it has. If it disagrees
// with the server, the server wins -- the number snaps back to what it was,
// which is what a player sees as his money falling off. And if the client
// claimed more than the server ever gave it, LastLee says so.
//
// Correcting downwards needs no judgement and cannot be wrong: it is the
// server restoring its own record. The alert is the part that involves a
// person, so it waits for the mismatch to happen twice.

#define ACM_OFF             0
#define ACM_ON              1

#define ACM_TICK            3000    // milliseconds between checks
#define ACM_NOTICE          1000    // money over the server's figure worth saying
#define ACM_TWICE           2       // times in a row before LastLee speaks

new acmMode = ACM_ON;
new acmStreak[MAX_PLAYERS];
new acmSnapped[MAX_PLAYERS];        // how often this player has been corrected

stock Acm_Reset(playerid)
{
    acmStreak[playerid] = 0;
    acmSnapped[playerid] = 0;
    return 1;
}

forward Acm_Tick();
public Acm_Tick()
{
    if(acmMode == ACM_OFF) return 1;

    foreach(new i : Player)
    {
        if(!pLogged[i]) continue;
        if(!pSpawned[i]) continue;

        new have = GetPlayerMoney(i), should = pCash[i];

        if(have == should)
        {
            acmStreak[i] = 0;
            continue;
        }

        // The server's number is the only one that was ever real. Whether the
        // difference is a hack or a stray line of code somewhere, this is the
        // right answer to it.
        SetPlayerMoney(i, should);

        acmSnapped[i]++;

        // Short of the server's figure is not a hack -- it is money the server
        // took without telling the client, and it has just been given back.
        if(have <= should + ACM_NOTICE)
        {
            acmStreak[i] = 0;
            continue;
        }

        acmStreak[i]++;

        if(acmStreak[i] < ACM_TWICE) continue;

        acmStreak[i] = 0;

        new note[64];

        format(note, sizeof(note), "claimed %s, server had %s", ToCurrency(have), ToCurrency(should));

        Ac_Alert(i, "Money Hack", note);
    }
    return 1;
}

stock Acm_Start()
{
    for(new i = 0; i < MAX_PLAYERS; i++) Acm_Reset(i);

    SetTimer("Acm_Tick", ACM_TICK, true);
    return 1;
}

// -----------------------------------------------------------------------------

CMD:moneyhack(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new what[8], t[220];

    if(isnull(params) || sscanf(params, "s[8]", what))
    {
        format(t, sizeof(t), ""RED_E"Server: "GREY_E"The money check is "WHITE_E"%s"GREY_E". "WHITE_E"/moneyhack off | on",
            (acmMode == ACM_ON) ? ("on -- the client is corrected to the server's figure") : ("off"));

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    if(!strcmp(what, "off", true)) acmMode = ACM_OFF;
    else if(!strcmp(what, "on", true)) acmMode = ACM_ON;
    else return Usage(playerid, "/moneyhack off | on");

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"The money check is now "WHITE_E"%s"GREY_E".",
        (acmMode == ACM_ON) ? ("on") : ("off"));

    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[ACMONEY] %s(%d) set the money check %s", pName[playerid], playerid, (acmMode == ACM_ON) ? ("on") : ("off"));
    return 1;
}
