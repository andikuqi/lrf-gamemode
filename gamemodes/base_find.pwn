// =============================================================================
//                            Finding somebody
// =============================================================================
// A piece of a name is enough. The box takes it, the table answers it, and Go
// takes you to whoever you picked -- through /goto, so a man who may not
// teleport out of where he is standing still may not.
//
// The account id is in the table because that is the number /oban is written
// against, and looking it up was the reason this command exists.

#define FIND_DIALOG         8990
#define FIND_OSTATS         8991
#define FIND_LIST           8992

#define FIND_MAX            40

// Who is on which row of the table he is looking at.
new gFindRow[MAX_PLAYERS][FIND_MAX];
new gFindRows[MAX_PLAYERS];

// The box. A name after the command skips it, which is what the second line
// of the box says.
CMD:find(playerid, params[])
{
    if(!isnull(params)) return Find_Show(playerid, params);

    return ShowPlayerDialog(playerid, FIND_DIALOG, DIALOG_STYLE_INPUT,
        ""ORANGE_E"server: "WHITE_E"Find Player",
        ""WHITE_E"Please enter a part of the player name to find.\n\n"GREY_E"Shortcut Command: "WHITE_E"/find [part of player name]",
        "Find", "Cancel");
}

// The table. One row per man online whose name carries the piece that was
// typed, in the order the server holds them.
stock Find_Show(playerid, const want[])
{
    new s[1500], row[160], lower[32];

    gFindRows[playerid] = 0;

    // The header row of the table, which the rest is written onto.
    format(s, sizeof(s), ""GREY_E"ID\t"GREY_E"Name\t"GREY_E"Account\n");

    format(lower, sizeof(lower), "%s", want);

    for(new i = 0; i < strlen(lower); i++) lower[i] = tolower(lower[i]);

    foreach(new i : Player)
    {
        new name[MAX_PLAYER_NAME], low[MAX_PLAYER_NAME];

        GetPlayerName(i, name, sizeof(name));
        format(low, sizeof(low), "%s", name);

        for(new k = 0; k < strlen(low); k++) low[k] = tolower(low[k]);

        if(strfind(low, lower, true) == -1) continue;
        if(gFindRows[playerid] >= FIND_MAX) break;

        format(row, sizeof(row), ""WHITE_E"%d\t{%06x}%s\t"GREY_E"%d\n", i, pColor[i] >>> 8, name, pRegID[i]);

        if(strlen(s) + strlen(row) >= sizeof(s) - 2) break;

        strcat(s, row);

        gFindRow[playerid][gFindRows[playerid]] = i;
        gFindRows[playerid]++;
    }

    if(!gFindRows[playerid])
    {
        new none[160];

        format(none, sizeof(none), ""RED_E"Server: "GREY_E"Nobody online has "WHITE_E"%s "GREY_E"in their name.", want);
        return SendClientMessage(playerid, COLOR_GREY, none);
    }

    new title[64];

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Find Player (%d)", gFindRows[playerid]);

    return ShowPlayerDialog(playerid, FIND_LIST, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Go", "Cancel");
}

// A row picked, and Go pressed. /goto answers for whether he is allowed.
stock Find_Go(playerid, row)
{
    if(row < 0 || row >= gFindRows[playerid]) return 1;

    new who = gFindRow[playerid][row], id[8];

    if(!IsPlayerConnected(who)) return Error(playerid, "That player has left.");

    format(id, sizeof(id), "%d", who);

    // /goto by name: it is written further down the file than this is, so it
    // is called the way anything earlier calls anything later.
    return CallLocalFunction("cmd_goto", "is", playerid, id);
}

// The same door into /ostats: a name or an account id, asked for rather than
// explained.
stock Find_AskOstats(playerid)
{
    return ShowPlayerDialog(playerid, FIND_OSTATS, DIALOG_STYLE_INPUT,
        ""ORANGE_E"server: "WHITE_E"Offline statistics",
        ""WHITE_E"Please enter an account name, or an account id.\n\n"GREY_E"Both work: "WHITE_E"Void"GREY_E", or "WHITE_E"10015"GREY_E".",
        "Look", "Cancel");
}
