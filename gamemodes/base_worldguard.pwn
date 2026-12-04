// =============================================================================
//                          Everyone in the same world
// =============================================================================
// A virtual world is invisible. Two men standing on the same corner in two
// different worlds each see an empty street, and neither of them has any way to
// find out why -- there is nothing on the screen that says it. Every complaint
// that begins "he was there and then he was not" has ended here.
//
// Worlds are owned by systems: Cops and Robbers is 20, a house interior has its
// own, an island has its own, a VIP world is rented, the cells are 710 upwards.
// While one of those systems is holding a player, the world it gave him is
// right. The moment none of them is holding him he belongs in freeroam, and
// freeroam is world 0 -- not "usually 0", not "0 unless he came from somewhere
// else". Nothing else is a legal place to stand.
//
// So this asks one question, twice a second, about every man on the server: is
// there anything holding your world? If there is, it says nothing. If there is
// not and the world is not 0, it puts him back and writes down what happened,
// because a guard that fixes silently hides the bug that needed the guard.

// Director and above. Staff below this cross into another world by joining what
// is happening there, the way a player does -- and if they need to watch from
// outside, that is what /spec is.
#define WG_CROSS_LEVEL      9

// How many times each world has had to be undone, so a path that keeps leaking
// shows up as a number rather than as a player saying "sometimes".
#define WG_SEEN_MAX         12

new gWgWorld[WG_SEEN_MAX];
new gWgCount[WG_SEEN_MAX];

stock Wg_Note(world)
{
    for(new i = 0; i < WG_SEEN_MAX; i++)
    {
        if(gWgWorld[i] == world) { gWgCount[i]++; return 1; }

        if(!gWgCount[i])
        {
            gWgWorld[i] = world;
            gWgCount[i] = 1;
            return 1;
        }
    }
    return 0;
}

// Something has a claim on this man's world. Everything listed here is a system
// that puts a player somewhere on purpose; anything not listed here is a bug.
stock Wg_Held(playerid)
{
    // Not in the game yet. The login screen and class selection are their own
    // worlds and nothing should be tidying them.
    if(pLogged[playerid] == false) return 1;
    if(pSpawned[playerid] == 0) return 1;
    if(pSpectating[playerid] != -1) return 1;
    if(playerSpectated[playerid] != 0) return 1;

    // Inside a room. Interiors are given worlds so two people in the same
    // burger shop do not share it, and that is the whole point of them.
    if(GetPlayerInterior(playerid) != 0) return 1;
    if(IsInHouse{playerid} != 0) return 1;
    if(GetPVarInt(playerid, "HousePreview")) return 1;

    // In something.
    if(InDM[playerid] != 0) return 1;
    if(doingStunt[playerid] != 0) return 1;
    if(RaceParticipant[playerid] != 0) return 1;
    if(InEvent[playerid] != 0) return 1;
    if(InDuel[playerid] != -1) return 1;
    if(ParticipatingWar[playerid] == 1) return 1;
    if(pGZWar[playerid] != -1) return 1;
    if(GetPVarInt(playerid, "ParticipatingHG") == 1) return 1;
    if(pJail[playerid] > 0) return 1;

    // Somewhere that is a place rather than a game: an island out at sea, or a
    // VIP world somebody is paying for.
    // The island's world, not the square of land in it -- the water around it
    // is part of the place, and a man swimming is not lost.
    new iw = GetPlayerVirtualWorld(playerid);

    if(iw >= ISL_WORLD_BASE && iw <= ISL_WORLD_BASE + ISL_MAX) return 1;
    if(VW_Of(playerid) != -1) return 1;

    // A police station, which has a world each so the four cities never share
    // a cell block.
    new w = GetPlayerVirtualWorld(playerid);

    if(w >= PD_WORLD_BASE && w < PD_WORLD_BASE + PD_CITIES) return 1;

    return 0;
}

// How close to the edge of the city before he is told, and how often he is
// told while he stays there.
#define WG_EDGE             55.0
#define WG_EDGE_EVERY       2

new gWgSaid[MAX_PLAYERS];

// Near the wall of whichever city the round is in. Only in Cops and Robbers,
// because that is the only place a wall exists.
stock Wg_Edge(playerid)
{
    if(InDM[playerid] != 13) return 0;
    if(GetPlayerInterior(playerid) != 0) return 0;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    if(x > gCnrBounds[gCnrCity][0] - WG_EDGE) return 1;
    if(x < gCnrBounds[gCnrCity][1] + WG_EDGE) return 1;
    if(y > gCnrBounds[gCnrCity][2] - WG_EDGE) return 1;
    if(y < gCnrBounds[gCnrCity][3] + WG_EDGE) return 1;

    return 0;
}

stock Wg_Music(playerid)
{
    // An island stream, off the island.
    new mw = GetPlayerVirtualWorld(playerid);

    if(GetPVarInt(playerid, "IslMusicOn")
        && (mw < ISL_WORLD_BASE || mw > ISL_WORLD_BASE + ISL_MAX))
        Isl_MusicStop(playerid);

    // A VIP world stream, outside that world.
    if(GetPVarInt(playerid, "VwMusicOn") && VW_Of(playerid) == -1)
        VW_MusicStop(playerid);

    // A house stream, outside the house.
    if(GetPVarInt(playerid, "HouseMusicOn") && IsInHouse{playerid} == 0)
        HouseMusic_OnLeave(playerid);

    // A car stream, out of the car.
    if(GetPVarInt(playerid, "VehMusicOn"))
    {
        new st = GetPlayerState(playerid);

        if(st != PLAYER_STATE_DRIVER && st != PLAYER_STATE_PASSENGER)
        {
            DeletePVar(playerid, "VehMusicOn");
            StopAudioStreamForPlayer(playerid);
        }
    }
    return 1;
}

forward WorldGuardTick();
public WorldGuardTick()
{
    new now = gettime();

    foreach(new i : Player)
    {
        Wg_Music(i);

        // Standing on an island that is shut to him, however he arrived.
        Isl_Sweep(i);

        if(Wg_Edge(i))
        {
            if(now - gWgSaid[i] >= WG_EDGE_EVERY)
            {
                Notice_MSG(i, 2200, "~w~STAY WITHIN THE ~r~WORLD BOUNDRIES");
                gWgSaid[i] = now;
            }
        }

        new w = GetPlayerVirtualWorld(i);

        if(w == 0) continue;
        if(Wg_Held(i)) continue;

        // Nothing owns him and he is not in freeroam. The vehicle goes with
        // him -- a car left behind in world 12 is a car nobody can see.
        SetPlayerVirtualWorld(i, 0);

        if(GetPlayerState(i) == PLAYER_STATE_DRIVER)
            SetVehicleVirtualWorld(GetPlayerVehicleID(i), 0);

        Wg_Note(w);

        printf("[WORLD] %s(%d) was standing in world %d with nothing holding him. Put back in freeroam.",
            pName[i], i, w);
    }
    return 1;
}

// What the guard has had to undo since the last restart. If one world keeps
// appearing, whatever sends players there is the thing to fix -- the guard is
// only catching it.
CMD:worldlog(playerid)
{
    if(pAdmin[playerid] < 5) return Error(playerid, "You are not authorized to use this command!");

    new t[144], any = 0;

    for(new i = 0; i < WG_SEEN_MAX; i++)
    {
        if(!gWgCount[i]) continue;

        format(t, sizeof(t), ""GREY_E"World "WHITE_E"%d"GREY_E": put back "WHITE_E"%d"GREY_E" times.",
            gWgWorld[i], gWgCount[i]);

        SendClientMessage(playerid, COLOR_GREY, t);
        any++;
    }

    if(!any) return SendClientMessage(playerid, COLOR_GREY,
        ""GREY_E"Nobody has been found in a world that was not theirs.");

    return 1;
}

// Where a man actually is, when the answer to "why can I not see him" is not
// on the screen anywhere.
CMD:whereis(playerid, params[])
{
    if(pAdmin[playerid] < 3) return Error(playerid, "You are not authorized to use this command!");

    new id;

    if(sscanf(params, "k<player_name>", id))
        return Usage(playerid, "/whereis <player name/ID>  -  which world and interior he is in");

    if(id == INVALID_PLAYER_ID || !IsPlayerConnected(id))
        return Error(playerid, "Player not connected!");

    new t[190];

    format(t, sizeof(t), ""GREY_E"%s "WHITE_E"is in world "YELLOW_E"%d"WHITE_E", interior "YELLOW_E"%d"WHITE_E". %s",
        pName[id], GetPlayerVirtualWorld(id), GetPlayerInterior(id),
        Wg_Held(id) ? (""GREY_E"Something is holding it.") : (""RED_E"Nothing is holding it."));

    return SendClientMessage(playerid, COLOR_GREY, t);
}
