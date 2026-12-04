// =============================================================================
//              Arriving and leaving, where it matters who did
// =============================================================================
// A VIP world and an island are small rooms. Somebody appearing in one is
// worth a line to the people already standing there -- and to nobody else,
// because to the rest of the server it is a name in a place they cannot see.
//
// This watches the virtual world rather than hooking the commands. There are
// half a dozen ways out of a VIP world -- the command, the owner's kick, a
// teleport, a death, the world being closed -- and every one of them changes
// this one number.

#define VIPA_NONE           0
#define VIPA_WORLD          1
#define VIPA_ISLAND         2

// The world each player was in when this last looked.
new gVipaWas[MAX_PLAYERS];

// Which kind of room a world id is, if it is one at all.
stock Vipa_Kind(world)
{
    if(world >= VW_FIRST && world < VW_FIRST + VW_COUNT) return VIPA_WORLD;
    if(world >= ISL_WORLD_BASE && world < ISL_WORLD_BASE + ISL_MAX) return VIPA_ISLAND;

    return VIPA_NONE;
}

// Said to the room, and to the man. He is not in the room he just left, so
// the loop would miss him, and leaving without being told you left is worse
// than being told twice.
stock Vipa_Say(playerid, world, kind, const what[])
{
    new t[140];

    format(t, sizeof(t), ""YELLOW_E"%s: %s(%d) %s!",
        (kind == VIPA_ISLAND) ? ("VIP ISLAND") : ("VIP WORLD"),
        pName[playerid], playerid, what);

    foreach(new i : Player)
    {
        if(i == playerid) continue;
        if(GetPlayerVirtualWorld(i) != world) continue;

        SendClientMessage(i, COLOR_YELLOW, t);
    }

    return SendClientMessage(playerid, COLOR_YELLOW, t);
}

stock Vipa_Reset(playerid)
{
    gVipaWas[playerid] = 0;
    return 1;
}

// Called from OnPlayerUpdate. Not a hook: YSI numbers those per file and
// this one collided with another module's.
stock Vipa_Tick(playerid)
{
    new now = GetPlayerVirtualWorld(playerid);

    if(now == gVipaWas[playerid]) return 1;

    new was = gVipaWas[playerid];

    gVipaWas[playerid] = now;

    new left = Vipa_Kind(was), came = Vipa_Kind(now);

    if(left != VIPA_NONE) Vipa_Say(playerid, was, left, "left");
    if(came != VIPA_NONE) Vipa_Say(playerid, now, came, "joined");

    return 1;
}
