// =============================================================================
//                       The lawyer, and what a record costs
// =============================================================================
// The fourth way to play the round. A lawyer carries no gun and robs nothing;
// what he sells is a clean record. A man with stars on him walks up, presses
// the same key the street dealers use, and pays to have them taken off.
//
// The price rises with the record, and steeply between two stars and three --
// that is the line between a fine and a criminal, and it should hurt to cross
// back over it.
//
// The prompt shares the grey box near the minimap with the black market. Only
// one of them can be within reach at a time, so they never fight over it.

#define LAW_REACH           2.5     // close enough to hand something over
#define LAW_COOLDOWN        2000    // one press, one clearing

// By stars: one through six.
new const gLawPrice[7] = { 0, 2000, 3500, 7000, 8500, 10000, 12500 };

// The nearest lawyer, or INVALID_PLAYER_ID.
stock Law_Near(playerid)
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    foreach(new i : Player)
    {
        if(i == playerid) continue;
        if(InDM[i] != 13) continue;
        if(GetPVarInt(i, "Lawyer") == 0) continue;
        if(pJail[i] > 0) continue;
        if(GetPlayerVirtualWorld(i) != GetPlayerVirtualWorld(playerid)) continue;
        if(GetPlayerInterior(i) != GetPlayerInterior(playerid)) continue;

        new Float:tx, Float:ty, Float:tz;

        GetPlayerPos(i, tx, ty, tz);

        if(VectorSize(x - tx, y - ty, z - tz) <= LAW_REACH) return i;
    }
    return INVALID_PLAYER_ID;
}

// Whether this man has anything a lawyer can help with.
stock Law_Client(playerid)
{
    if(InDM[playerid] != 13) return 0;
    if(pJail[playerid] > 0) return 0;               // that is not a lawyer's job
    if(GetPVarInt(playerid, "Cop") != 0) return 0;  // the police keep their own
    if(GetPVarInt(playerid, "Lawyer") != 0) return 0;

    new w = GetPlayerWantedLevel(playerid);

    return (w >= 1 && w <= 6);
}

// 1 when the box is ours this tick, so the black market leaves it alone.
stock Law_OnUpdate(playerid)
{
    if(!Law_Client(playerid)) return 0;

    new law = Law_Near(playerid);

    if(law == INVALID_PLAYER_ID) return 0;

    new w = GetPlayerWantedLevel(playerid), t[140];

    format(t, sizeof(t), "LALT Remove the Wanted Levels: $%s", ToCurrency(gLawPrice[w]));

    // The key is the lawyer and the record, so the line is only pushed when
    // one of the two changes.
    Deal_Prompt(playerid, t, -((law + 1) * 10 + w));
    return 1;
}

stock Law_OnKey(playerid, newkeys)
{
    if(!(newkeys & KEY_WALK)) return 0;
    if(!Law_Client(playerid)) return 0;

    new law = Law_Near(playerid);

    // Nothing used to be said here, so a man with stars standing in the right
    // building pressed the key and the server simply did not answer -- and he
    // had no way to tell whether the lawyer was too far away, was not a
    // lawyer, or was not online at all.
    if(law == INVALID_PLAYER_ID)
    {
        new any = 0;

        foreach(new i : Player)
        {
            if(i == playerid) continue;
            if(InDM[i] != 13) continue;
            if(GetPVarInt(i, "Lawyer") == 0) continue;
            if(pJail[i] > 0) continue;

            any++;
        }

        if(any) GameTextForPlayer(playerid, "~y~NO LAWYER HERE~n~~w~stand next to one", 4000, 3);
        else GameTextForPlayer(playerid, "~y~NO LAWYER IS WORKING~n~~w~somebody has to take the job", 4000, 3);

        return 1;
    }

    if(GetTickCount() - GetPVarInt(playerid, "LawAt") < LAW_COOLDOWN) return 1;

    SetPVarInt(playerid, "LawAt", GetTickCount());

    new w = GetPlayerWantedLevel(playerid), price = gLawPrice[w];

    if(pCash[playerid] < price)
    {
        GameTextForPlayer(playerid, "~r~NOT ENOUGH MONEY", 3000, 5);

        new t[150];

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"wants "GREEN_E"$%s"GREY_E" for that record.",
            pName[law], ToCurrency(price));

        SendClientMessage(playerid, COLOR_GREY, t);
        return 1;
    }

    GivePlayerCash(playerid, -price);
    GivePlayerCash(law, price);

    SetPlayerWantedLevel(playerid, 0);

    // The colour tick only repaints on a change, and this is one it should not
    // have to wait a second to notice.
    DeletePVar(playerid, "ArrWanted");
    Arr_WantedColour(playerid);

    // A ticket he was carrying is settled with the rest of it.
    DeletePVar(playerid, "TicketBy");
    DeletePVar(playerid, "TicketAt");

    Deal_PromptHide(playerid);

    new t[190];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"cleared "WHITE_E"%d star%s "GREY_E"off you for "GREEN_E"$%s"GREY_E".",
        pName[law], w, (w == 1) ? ("") : ("s"), ToCurrency(price));

    SendClientMessage(playerid, COLOR_GREY, t);

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"You cleared "WHITE_E"%d star%s "GREY_E"off "WHITE_E"%s(%d)"GREY_E" for "GREEN_E"$%s"GREY_E".",
        w, (w == 1) ? ("") : ("s"), pName[playerid], playerid, ToCurrency(price));

    SendClientMessage(law, COLOR_GREY, t);

    // The police used to be told here. COP RADIO is gone from the round --
    // the stars coming off his name is the only notice they get now, which is
    // arguably what a lawyer is being paid for.
    return 1;
}

// What a lawyer charges, so nobody has to guess before walking over.
CMD:lawyer(playerid) return cmd_lawprices(playerid);
CMD:lawprices(playerid)
{
    new s[500], row[90];

    strcat(s, ""GREY_E"Wanted level\tWhat it costs to clear\n");

    for(new w = 1; w <= 6; w++)
    {
        format(row, sizeof(row), ""WHITE_E"%d star%s\t"GREEN_E"$%s\n",
            w, (w == 1) ? ("") : ("s"), ToCurrency(gLawPrice[w]));

        strcat(s, row);
    }

    strcat(s, ""GREY_E"\tWalk up to a lawyer and press "WHITE_E"LALT"GREY_E".\n");

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Lawyers", s, "Close", "");
}
