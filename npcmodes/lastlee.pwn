// LastRideFreeroam -- the bot that sits, and keeps saying so.
//
// Where he is, what he wears and what he is doing are all decided by the
// gamemode. None of that reaches anybody else on its own: other players are
// drawn from the sync packets a client sends, and this client sends one only
// when it moves itself.
//
// So once a second he moves himself to exactly where he already is. Nothing
// moves on anybody's screen; a packet goes out saying he is there, and that
// packet is the whole reason he can be seen at all.

#include <a_npc>

forward Hold();

new gHolding = 0;

main()
{
    print("LastLee: connected.");
}

public OnNPCModeInit()
{
    // Nothing to play back: he is not walking anywhere.
    return 1;
}

public OnNPCSpawn()
{
    if(gHolding) return 1;

    gHolding = 1;
    SetTimer("Hold", 1000, 1);
    return 1;
}

public Hold()
{
    new Float:x, Float:y, Float:z, Float:a;

    GetMyPos(x, y, z);
    GetMyFacingAngle(a);

    SetMyPos(x, y, z);
    SetMyFacingAngle(a);
    return 1;
}

public OnNPCModeExit() return 1;
