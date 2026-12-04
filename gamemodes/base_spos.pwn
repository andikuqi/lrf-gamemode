// -----------------------------------------------------------------------------
// Saved positions
// -----------------------------------------------------------------------------
// One saved spot was enough when it was a way back from a fall. Twenty named
// ones is a different thing: a list of the places somebody actually goes.
//
// /spos and /lpos open the same list. Which one you typed decides what
// picking a row does -- save over it, or go to it. Nothing else about them
// differs, so there is one panel to learn rather than two.

#define SPOS_MAX            20
#define SPOS_NAME_LEN       24

#define SPOS_LIST_DIALOG    31540
#define SPOS_SLOT_DIALOG    31541
#define SPOS_NAME_DIALOG    31542
#define SPOS_COLOR_DIALOG   31543

enum e_spos
{
    Float:sp_x, Float:sp_y, Float:sp_z, Float:sp_a,
    sp_int, sp_world,
    sp_colour,
    sp_name[SPOS_NAME_LEN]
}

new pSavedPos[MAX_PLAYERS][SPOS_MAX][e_spos];
new pSposSlot[MAX_PLAYERS];
new bool:pSposLoading[MAX_PLAYERS];     // which command opened the list

// The colours a row can be given. Names first, so the menu reads as words.
new const gSposColourName[][12] =
{
    "White", "Lime", "Blue", "Yellow", "Orange", "Red", "Pink", "Grey"
};

new const gSposColour[] =
{
    0xFFFFFF, 0x00FF00, 0x33CCFF, 0xFFFF00, 0xFF8C00, 0xFF4444, 0xFF66CC, 0xBABABA
};

// -----------------------------------------------------------------------------

stock SposClear(playerid)
{
    for(new i = 0; i < SPOS_MAX; i++)
    {
        pSavedPos[playerid][i][sp_x] = 0.0;
        pSavedPos[playerid][i][sp_y] = 0.0;
        pSavedPos[playerid][i][sp_z] = 0.0;
        pSavedPos[playerid][i][sp_a] = 0.0;
        pSavedPos[playerid][i][sp_int] = 0;
        pSavedPos[playerid][i][sp_world] = 0;
        pSavedPos[playerid][i][sp_colour] = 0;
        pSavedPos[playerid][i][sp_name][0] = EOS;
    }
    pSposSlot[playerid] = 0;
    pSposLoading[playerid] = false;
    return 1;
}

stock SposUsed(playerid, i)
{
    return !(pSavedPos[playerid][i][sp_x] == 0.0 && pSavedPos[playerid][i][sp_y] == 0.0);
}

stock SposCreateTable()
{
    mysql_query(g_SQL_handle,
        "CREATE TABLE IF NOT EXISTS player_positions ( \
            reg_id INT NOT NULL, slot TINYINT NOT NULL, \
            x FLOAT NOT NULL DEFAULT 0, y FLOAT NOT NULL DEFAULT 0, z FLOAT NOT NULL DEFAULT 0, \
            a FLOAT NOT NULL DEFAULT 0, interior INT NOT NULL DEFAULT 0, world INT NOT NULL DEFAULT 0, \
            colour TINYINT NOT NULL DEFAULT 0, name VARCHAR(24) NOT NULL DEFAULT '', \
            PRIMARY KEY (reg_id, slot))", false);
    return 1;
}

// Written as it changes. The primary key makes it an upsert, so there is no
// delete to arrive after the write that replaced it.
stock SposSave(playerid, i)
{
    if(!pRegID[playerid]) return 0;
    if(i < 0 || i >= SPOS_MAX) return 0;

    new q[400];
    mysql_format(g_SQL_handle, q, sizeof(q),
        "INSERT INTO player_positions (reg_id,slot,x,y,z,a,interior,world,colour,name) \
         VALUES (%d,%d,%.4f,%.4f,%.4f,%.4f,%d,%d,%d,'%e') \
         ON DUPLICATE KEY UPDATE x=VALUES(x),y=VALUES(y),z=VALUES(z),a=VALUES(a), \
         interior=VALUES(interior),world=VALUES(world),colour=VALUES(colour),name=VALUES(name)",
        pRegID[playerid], i,
        pSavedPos[playerid][i][sp_x], pSavedPos[playerid][i][sp_y], pSavedPos[playerid][i][sp_z],
        pSavedPos[playerid][i][sp_a], pSavedPos[playerid][i][sp_int], pSavedPos[playerid][i][sp_world],
        pSavedPos[playerid][i][sp_colour], pSavedPos[playerid][i][sp_name]);

    MySQL_updateQuery(q);
    return 1;
}

stock SposLoad(playerid)
{
    SposClear(playerid);
    if(!pRegID[playerid]) return 0;

    new q[140];
    format(q, sizeof(q), "SELECT * FROM player_positions WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    for(new r = 0; r < rows; r++)
    {
        new i = cache_get_field_content_int(r, "slot");
        if(i < 0 || i >= SPOS_MAX) continue;

        pSavedPos[playerid][i][sp_x] = cache_get_field_content_float(r, "x");
        pSavedPos[playerid][i][sp_y] = cache_get_field_content_float(r, "y");
        pSavedPos[playerid][i][sp_z] = cache_get_field_content_float(r, "z");
        pSavedPos[playerid][i][sp_a] = cache_get_field_content_float(r, "a");
        pSavedPos[playerid][i][sp_int] = cache_get_field_content_int(r, "interior");
        pSavedPos[playerid][i][sp_world] = cache_get_field_content_int(r, "world");
        pSavedPos[playerid][i][sp_colour] = cache_get_field_content_int(r, "colour");
        cache_get_field_content(r, "name", pSavedPos[playerid][i][sp_name], g_SQL_handle, SPOS_NAME_LEN);
    }
    return rows;
}

// -----------------------------------------------------------------------------

stock ShowSposList(playerid, bool:loading)
{
    pSposLoading[playerid] = loading;

    new s[1400], row[90], name[SPOS_NAME_LEN];

    for(new i = 0; i < SPOS_MAX; i++)
    {
        if(!SposUsed(playerid, i))
        {
            format(row, sizeof(row), ""GREY_E"%d.  empty\n", i + 1);
            strcat(s, row);
            continue;
        }

        if(pSavedPos[playerid][i][sp_name][0] == EOS)
            format(name, sizeof(name), "Position %d", i + 1);
        else format(name, sizeof(name), "%s", pSavedPos[playerid][i][sp_name]);

        format(row, sizeof(row), "{%06x}%d.  %s\n",
            gSposColour[pSavedPos[playerid][i][sp_colour] % sizeof(gSposColour)], i + 1, name);
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, SPOS_LIST_DIALOG, DIALOG_STYLE_LIST,
        loading ? (""ORANGE_E"server: "WHITE_E"Go To A Position") : (""ORANGE_E"server: "WHITE_E"Save Your Position"),
        s, loading ? ("Go") : ("Save"), "Close");
}

stock ShowSposSlot(playerid)
{
    new i = pSposSlot[playerid];
    if(i < 0 || i >= SPOS_MAX) return 0;

    new title[64];
    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Position %d", i + 1);

    return ShowPlayerDialog(playerid, SPOS_SLOT_DIALOG, DIALOG_STYLE_LIST, title,
        ""dot"Go there\n"dot"Save over it\n"dot"Rename it\n"dot"Colour\n"dot""GREY_E"Clear it", "Select", "Back");
}

stock ShowSposColours(playerid)
{
    new s[300], row[40];

    for(new c = 0; c < sizeof(gSposColour); c++)
    {
        format(row, sizeof(row), "{%06x}%s\n", gSposColour[c], gSposColourName[c]);
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, SPOS_COLOR_DIALOG, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"Colour", s, "Select", "Back");
}

// -----------------------------------------------------------------------------

// True when the player is somewhere a position may be taken or returned to.
stock SposAllowed(playerid)
{
    if(doingStunt[playerid] != 0) return Error(playerid, "You can't use this here!");
    if(InDM[playerid] != 0) return Error(playerid, "You can't use this while in a DM!");
    if(RaceParticipant[playerid] != 0) return Error(playerid, "You can't use this while racing!");
    if(pSpectating[playerid] != -1) return Error(playerid, "You can't use this while spectating!");
    if(InDuel[playerid] != -1) return Error(playerid, "You can't use this while dueling!");
    if(pSpawned[playerid] == 0) return Error(playerid, "You must be spawned to use this command!");

    return 1;
}

stock SposStore(playerid, i)
{
    if(i < 0 || i >= SPOS_MAX) return 0;

    GetPlayerPos(playerid, pSavedPos[playerid][i][sp_x], pSavedPos[playerid][i][sp_y], pSavedPos[playerid][i][sp_z]);
    GetPlayerFacingAngle(playerid, pSavedPos[playerid][i][sp_a]);
    pSavedPos[playerid][i][sp_int] = GetPlayerInterior(playerid);
    pSavedPos[playerid][i][sp_world] = GetPlayerVirtualWorld(playerid);

    SposSave(playerid, i);

    new t[80];
    format(t, sizeof(t), "~g~POSITION ~w~%d ~g~SAVED", i + 1);
    GameTextForPlayer(playerid, t, 3000, 3);
    return 1;
}

stock SposGo(playerid, i)
{
    if(i < 0 || i >= SPOS_MAX) return 0;
    if(!SposUsed(playerid, i)) return Error(playerid, "Nothing is saved in that slot!");
    if(GetPlayerState(playerid) == PLAYER_STATE_PASSENGER)
        return Error(playerid, "You can't do this from the passenger seat!");

    // Whatever they are driving comes with them, or they arrive inside it.
    if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER)
    {
        new v = GetPlayerVehicleID(playerid);
        SetVehiclePos(v, pSavedPos[playerid][i][sp_x], pSavedPos[playerid][i][sp_y], pSavedPos[playerid][i][sp_z]);
        SetVehicleZAngle(v, pSavedPos[playerid][i][sp_a]);
        LinkVehicleToInterior(v, pSavedPos[playerid][i][sp_int]);
        SetVehicleVirtualWorld(v, pSavedPos[playerid][i][sp_world]);
    }
    else SetPlayerPos(playerid, pSavedPos[playerid][i][sp_x], pSavedPos[playerid][i][sp_y], pSavedPos[playerid][i][sp_z]);

    SetPlayerFacingAngle(playerid, pSavedPos[playerid][i][sp_a]);
    SetPlayerInterior(playerid, pSavedPos[playerid][i][sp_int]);
    SetPlayerVirtualWorld(playerid, pSavedPos[playerid][i][sp_world]);
    SetCameraBehindPlayer(playerid);

    new t[80];
    format(t, sizeof(t), "~b~POSITION ~w~%d", i + 1);
    GameTextForPlayer(playerid, t, 3000, 3);
    return 1;
}

// One slot emptied, in memory and in the table. The dialog and the command
// both come through here so they cannot drift apart.
stock SposClearOne(playerid, i)
{
    if(i < 0 || i >= SPOS_MAX) return 0;

    pSavedPos[playerid][i][sp_x] = 0.0;
    pSavedPos[playerid][i][sp_y] = 0.0;
    pSavedPos[playerid][i][sp_z] = 0.0;
    pSavedPos[playerid][i][sp_a] = 0.0;
    pSavedPos[playerid][i][sp_int] = 0;
    pSavedPos[playerid][i][sp_world] = 0;
    pSavedPos[playerid][i][sp_name][0] = EOS;
    pSavedPos[playerid][i][sp_colour] = 0;

    SposSave(playerid, i);
    return 1;
}

CMD:delpos(playerid, params[]) return cmd_dpos(playerid, params);
CMD:dpos(playerid, params[])
{
    new i;

    if(sscanf(params, "d", i))
    {
        // No number: show him what he has, so he can read the number off it.
        new used = 0;

        for(new k = 0; k < SPOS_MAX; k++) if(SposUsed(playerid, k)) used++;

        if(!used) return Error(playerid, "You have no saved positions.");

        return ShowSposList(playerid, false);
    }

    i--;    // the list is numbered from one

    if(i < 0 || i >= SPOS_MAX)
    {
        // Error() only takes a literal, and this one has a number in it.
        new u[90];

        format(u, sizeof(u), ""RED_E"ERROR: "GREY3_E"The slots run from 1 to %d.", SPOS_MAX);
        return SendClientMessage(playerid, COLOR_GREY3, u);
    }

    if(!SposUsed(playerid, i)) return Error(playerid, "Nothing is saved in that slot.");

    new name[SPOS_NAME_LEN];

    format(name, sizeof(name), "%s", pSavedPos[playerid][i][sp_name]);

    SposClearOne(playerid, i);

    new t[160];

    if(name[0] == EOS)
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Position "YELLOW_E"%d "WHITE_E"is gone.", i + 1);
    else
        format(t, sizeof(t), ""RED_E"Server: "YELLOW_E"%s "WHITE_E"(slot %d) is gone.", name, i + 1);

    SendClientMessage(playerid, COLOR_GREY, t);

    GameTextForPlayer(playerid, "~r~POSITION CLEARED", 3000, 3);
    return 1;
}

CMD:spos(playerid)
{
    if(!SposAllowed(playerid)) return 1;
    return ShowSposList(playerid, false);
}

CMD:l(playerid) return cmd_lpos(playerid);
CMD:lp(playerid) return cmd_lpos(playerid);
CMD:lpos(playerid)
{
    if(!SposAllowed(playerid)) return 1;
    return ShowSposList(playerid, true);
}
