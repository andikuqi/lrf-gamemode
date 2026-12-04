// -----------------------------------------------------------------------------
// VIP worlds
// -----------------------------------------------------------------------------
// A virtual world is a copy of San Andreas that only the people in it can see.
// The gamemode already uses low numbers for houses and interiors and 32000 and
// up for zone wars, so these sit in their own block where nothing else builds:
// a VIP who takes one gets an empty map to run an event on.
//
// A world is held by whoever claimed it, for as long as they are online. When
// they leave it opens again -- nothing is stored, because a world nobody is
// standing in is not worth keeping.

#define VW_FIRST            26000   // world ids reserved for this
#define VW_COUNT            10
#define VW_MIN_TIER         1       // Royal VIP and above

#define VW_LIST_DIALOG      31520
#define VW_MENU_DIALOG      31521
#define VW_KICK_DIALOG      31522

enum e_vipworld
{
    vw_owner,               // reg id, or 0 for free
    vw_ownerid,             // player id while they are online
    vw_open,                // anyone may teleport in
    vw_vehicles,
    vw_weapons
}

new gVipWorld[VW_COUNT][e_vipworld];

#define VW_MAX_KICKED       20

// Registration ids the owner has shown the door. A closed world keeps everyone
// out anyway; this is for an open one, where the door is otherwise unlocked.
new gVipKicked[VW_COUNT][VW_MAX_KICKED];

// -----------------------------------------------------------------------------

stock VW_Reset(w)
{
    gVipWorld[w][vw_owner] = 0;
    gVipWorld[w][vw_ownerid] = INVALID_PLAYER_ID;
    gVipWorld[w][vw_open] = 1;
    gVipWorld[w][vw_vehicles] = 1;
    gVipWorld[w][vw_weapons] = 1;

    for(new k = 0; k < VW_MAX_KICKED; k++) gVipKicked[w][k] = 0;
    return 1;
}

stock VW_IsKicked(w, reg)
{
    if(!reg) return 0;

    for(new k = 0; k < VW_MAX_KICKED; k++)
        if(gVipKicked[w][k] == reg) return 1;

    return 0;
}

stock VW_AddKicked(w, reg)
{
    if(VW_IsKicked(w, reg)) return 1;

    for(new k = 0; k < VW_MAX_KICKED; k++)
    {
        if(gVipKicked[w][k]) continue;
        gVipKicked[w][k] = reg;
        return 1;
    }
    return 0;   // the list is full, which takes twenty people
}

stock VW_ResetAll()
{
    for(new w = 0; w < VW_COUNT; w++) VW_Reset(w);
    return 1;
}

// Which VIP world a player is standing in, or -1 for none of them.
stock VW_Of(playerid)
{
    new world = GetPlayerVirtualWorld(playerid) - VW_FIRST;

    if(world < 0 || world >= VW_COUNT) return -1;
    return world;
}

// The world a player holds, which is not always the one they are standing in.
stock VW_HeldBy(playerid)
{
    if(!pRegID[playerid]) return -1;

    for(new w = 0; w < VW_COUNT; w++)
        if(gVipWorld[w][vw_owner] == pRegID[playerid]) return w;

    return -1;
}

// Everything a world was holding open goes back when its owner disconnects.
stock VW_Release(playerid)
{
    new w = VW_HeldBy(playerid);
    if(w == -1) return 0;

    // Anyone still inside is put back into the open world rather than left in
    // a copy of San Andreas with nobody in it.
    foreach(new i : Player)
    {
        if(GetPlayerVirtualWorld(i) != VW_FIRST + w) continue;

        VW_MusicStop(i);
        SetPlayerVirtualWorld(i, 0);
        GameTextForPlayer(i, "~y~VIP WORLD CLOSED", 4000, 3);
    }

    VW_Reset(w);
    return 1;
}

stock VW_Tier(playerid)
{
    if(pPremium[playerid] < VW_MIN_TIER)
    {
        return VipNeed(playerid, VW_MIN_TIER);
    }
    return 1;
}

// -----------------------------------------------------------------------------
// The list
// -----------------------------------------------------------------------------
// This is the answer to "how would anybody know a world is taken": every world
// says who holds it and whether it is open, before you pick one.

stock ShowVipWorldList(playerid)
{
    new s[900], row[110], name[MAX_PLAYER_NAME];

    for(new w = 0; w < VW_COUNT; w++)
    {
        if(!gVipWorld[w][vw_owner])
        {
            format(row, sizeof(row), ""WHITE_E"World %d  -  "LG_E"free\n", w + 1);
            strcat(s, row);
            continue;
        }

        if(gVipWorld[w][vw_ownerid] != INVALID_PLAYER_ID)
            format(name, sizeof(name), "%s", pName[gVipWorld[w][vw_ownerid]]);
        else format(name, sizeof(name), "someone");

        format(row, sizeof(row), ""WHITE_E"World %d  -  %s%s "GREY_E"(%s)\n",
            w + 1,
            gVipWorld[w][vw_open] ? (""YELLOW_E"") : (""RED_E""),
            name,
            gVipWorld[w][vw_open] ? ("open") : ("closed"));
        strcat(s, row);
    }

    strcat(s, ""GREY_E"Back to the normal world\n");

    return ShowPlayerDialog(playerid, VW_LIST_DIALOG, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"VIP Worlds", s, "Enter", "Close");
}

CMD:vworld(playerid)
{
    if(!VW_Tier(playerid)) return 1;
    if(!CanPlayerTeleport(playerid)) return 1;

    return ShowVipWorldList(playerid);
}

// One stream per world, set by whoever owns it. Empty means silence.
new gVwMusic[VW_COUNT][160];

// Started on the way in and stopped on the way out, for that player only --
// everybody else in the world is already listening to it.
stock VW_Music(playerid, w)
{
    if(w < 0 || w >= VW_COUNT) return 0;
    if(!strlen(gVwMusic[w])) return 0;

    PlayAudioStreamForPlayer(playerid, gVwMusic[w]);
    SetPVarInt(playerid, "VwMusicOn", 1);
    return 1;
}

stock VW_MusicStop(playerid)
{
    if(!GetPVarInt(playerid, "VwMusicOn")) return 0;

    StopAudioStreamForPlayer(playerid);
    DeletePVar(playerid, "VwMusicOn");
    return 1;
}

CMD:vwmusic(playerid, params[])
{
    new w = VW_HeldBy(playerid);

    if(w == -1) return Error(playerid, "You do not own a VIP world.");

    new url[160];

    if(sscanf(params, "s[160]", url))
    {
        if(strlen(gVwMusic[w]))
        {
            new cur[200];

            format(cur, sizeof(cur), ""RED_E"Server: "GREY_E"Playing "WHITE_E"%s"GREY_E". "WHITE_E"/vwmusic off"GREY_E" stops it.", gVwMusic[w]);

            return SendClientMessage(playerid, COLOR_GREY, cur);
        }

        return Usage(playerid, "/vwmusic <url>  -  plays for everybody in your world; /vwmusic off stops it");
    }

    if(!strcmp(url, "off", true))
    {
        gVwMusic[w][0] = EOS;

        foreach(new i : Player)
            if(GetPlayerVirtualWorld(i) == VW_FIRST + w) VW_MusicStop(i);

        return SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"Music off "GREY_E"in your world.");
    }

    format(gVwMusic[w], 160, "%s", url);

    // Everybody already standing in it hears it now rather than at the next
    // time they walk back in.
    foreach(new i : Player)
    {
        if(GetPlayerVirtualWorld(i) != VW_FIRST + w) continue;

        VW_MusicStop(i);
        VW_Music(i, w);
    }

    new t[200];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Music on "GREY_E"in your world. "WHITE_E"/vwmusic off"GREY_E" stops it.");

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

stock VW_Enter(playerid, w)
{
    if(w < 0 || w >= VW_COUNT) return 0;

    // A free world belongs to whoever walks into it first.
    if(!gVipWorld[w][vw_owner])
    {
        new held = VW_HeldBy(playerid);
        if(held != -1 && held != w) VW_Release(playerid);

        gVipWorld[w][vw_owner] = pRegID[playerid];
        gVipWorld[w][vw_ownerid] = playerid;
        gVipWorld[w][vw_open] = 1;
        gVipWorld[w][vw_vehicles] = 1;
        gVipWorld[w][vw_weapons] = 1;

        GameTextForPlayer(playerid, "~g~VIP WORLD ~w~IS YOURS~n~~y~/vwmenu", 5000, 3);
    }
    else if(gVipWorld[w][vw_owner] != pRegID[playerid])
    {
        if(!gVipWorld[w][vw_open])
            return Error(playerid, "That VIP world is closed!");

        if(VW_IsKicked(w, pRegID[playerid]))
            return Error(playerid, "You have been removed from that VIP world!");
    }

    SetPlayerVirtualWorld(playerid, VW_FIRST + w);

    // Whatever the world says goes, from the moment somebody arrives in it.
    if(!gVipWorld[w][vw_weapons]) ResetPlayerWeapons(playerid);

    // Including what it sounds like.
    VW_MusicStop(playerid);
    VW_Music(playerid, w);

    new t[90];
    format(t, sizeof(t), "~g~VIP WORLD ~w~%d", w + 1);
    GameTextForPlayer(playerid, t, 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
// The owner's menu
// -----------------------------------------------------------------------------

stock ShowVipWorldMenu(playerid)
{
    new w = VW_HeldBy(playerid);
    if(w == -1) return Error(playerid, "You do not hold a VIP world! Take one with /vworld.");

    new s[400], row[90], title[64];

    format(row, sizeof(row), "%s%s Vip World\n",
        gVipWorld[w][vw_open] ? (""LG_E"") : (""RED_E""),
        gVipWorld[w][vw_open] ? ("Close") : ("Open"));
    strcat(s, row);

    format(row, sizeof(row), "%s%s Vip World Vehicles\n",
        gVipWorld[w][vw_vehicles] ? (""LG_E"") : (""RED_E""),
        gVipWorld[w][vw_vehicles] ? ("Disable") : ("Enable"));
    strcat(s, row);

    format(row, sizeof(row), "%s%s Vip World Weapons\n",
        gVipWorld[w][vw_weapons] ? (""LG_E"") : (""RED_E""),
        gVipWorld[w][vw_weapons] ? ("Disable") : ("Enable"));
    strcat(s, row);

    strcat(s, ""YELLOW_E"Remove a player\n");
    strcat(s, ""GREY_E"Give the world back\n");

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"VIP World %d", w + 1);
    return ShowPlayerDialog(playerid, VW_MENU_DIALOG, DIALOG_STYLE_LIST, title, s, "Select", "Close");
}

// Puts somebody out of the world you hold, and keeps them out.
CMD:vwkick(playerid, params[])
{
    new w = VW_HeldBy(playerid);
    if(w == -1) return Error(playerid, "You do not hold a VIP world!");

    new target;
    if(sscanf(params, "u", target) || !IsPlayerConnected(target))
        return Usage(playerid, "/vwkick <player>");

    if(target == playerid) return Error(playerid, "You cannot remove yourself from your own world!");
    if(VW_Of(target) != w) return Error(playerid, "That player is not in your VIP world!");

    VW_AddKicked(w, pRegID[target]);

    VW_MusicStop(target);
    SetPlayerVirtualWorld(target, 0);
    GameTextForPlayer(target, "~r~REMOVED FROM THE VIP WORLD", 4000, 3);

    new t[90];
    format(t, sizeof(t), "~g~%s ~w~REMOVED", pName[target]);
    return GameTextForPlayer(playerid, t, 4000, 3);
}

CMD:vwmenu(playerid)
{
    if(!VW_Tier(playerid)) return 1;
    return ShowVipWorldMenu(playerid);
}

// Says the same thing to everyone standing in the world, since a rule that only
// the owner can see is a rule nobody else understands breaking.
stock VW_Announce(w, const text[])
{
    foreach(new i : Player)
    {
        if(GetPlayerVirtualWorld(i) != VW_FIRST + w) continue;
        GameTextForPlayer(i, text, 4000, 3);
    }
    return 1;
}

// -----------------------------------------------------------------------------
// The rules, enforced from the places that would break them
// -----------------------------------------------------------------------------

// True when the world will not let this player teleport in behind its owner.
stock VW_BlocksTeleport(playerid, otherid)
{
    new w = VW_Of(otherid);

    if(w == -1) return 0;

    // Standing next to somebody in a closed world is still standing in it. It
    // is the world that is shut, not the person.
    if(!gVipWorld[w][vw_open])
        return (gVipWorld[w][vw_owner] != pRegID[playerid]);

    return VW_IsKicked(w, pRegID[playerid]);
}

// The owner is never stopped by their own rule -- they are the one running
// whatever the rule is for.
stock VW_IsOwner(playerid)
{
    new w = VW_Of(playerid);

    if(w == -1) return 0;
    return (gVipWorld[w][vw_owner] == pRegID[playerid]);
}

// Commands that put a vehicle under somebody, by name. Kept as a list because
// there are a dozen ways to spawn one and they do not share a single function.
stock VW_IsVehicleCmd(const cmd[])
{
    static const spawners[][] =
    {
        "/v", "/veh", "/vehicle", "/car", "/lcar", "/scar", "/nrg"
    };

    for(new i = 0; i < sizeof(spawners); i++)
        if(!strcmp(cmd, spawners[i], true)) return 1;

    return 0;
}

stock VW_IsWeaponCmd(const cmd[])
{
    static const givers[][] =
    {
        "/w", "/weapons", "/weapon", "/wset"
    };

    for(new i = 0; i < sizeof(givers); i++)
        if(!strcmp(cmd, givers[i], true)) return 1;

    return 0;
}

// Answers the whole question for OnPlayerCommandText: is this command refused
// here, and what should the player be told.
stock VW_CommandBlocked(playerid, const cmd[])
{
    new w = VW_Of(playerid);

    if(w == -1) return 0;
    if(VW_IsOwner(playerid)) return 0;

    if(!gVipWorld[w][vw_vehicles] && VW_IsVehicleCmd(cmd))
    {
        GameTextForPlayer(playerid, "~r~VEHICLE ARE DISABLED", 4000, 3);
        return 1;
    }

    if(!gVipWorld[w][vw_weapons] && VW_IsWeaponCmd(cmd))
    {
        GameTextForPlayer(playerid, "~r~WEAPONS ARE DISABLED", 4000, 3);
        return 1;
    }

    return 0;
}

stock VW_VehiclesAllowed(playerid)
{
    new w = VW_Of(playerid);

    if(w == -1) return 1;
    if(VW_IsOwner(playerid)) return 1;
    return gVipWorld[w][vw_vehicles];
}

stock VW_WeaponsAllowed(playerid)
{
    new w = VW_Of(playerid);

    if(w == -1) return 1;
    return gVipWorld[w][vw_weapons];
}
