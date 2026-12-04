// =============================================================================
//                        The way people walk in the round
// =============================================================================
// I said this could not be done. It can, and Void was right to push back: the
// pedestrians in single player use their own walk animations, and those are in
// the PED library like everything else -- so they can be put on a player.
//
// The catch is that a walk animation is not a state you set once. The game
// re-applies its own every time the player takes a step, so the style has to be
// put back on a loop for as long as he is walking, and taken off the moment he
// stops. That is what the timer below is: not an effect, a repair, three times
// a second.
//
// Only in Cops and Robbers. Everywhere else -- freeroam, the arenas, the races
// -- the game's own walk stays, because this costs a small packet per walking
// player and a stunt server does not need it.
//
// Based on the technique in Mergevos/samp-walking-styles, written into the
// shape of this gamemode rather than included, because that include hooks
// OnPlayerUpdate, OnPlayerConnect and OnGameModeInit, all three of which this
// gamemode already defines itself.

#define WALK_LIB            "PED"
#define WALK_RECHECK        200             // how often it is put back on

// One family, three paces. Changing the style is changing these three names
// together -- WALK_gang1 / RUN_gang1, WOMAN_walknorm / WOMAN_runnorm, and so on.
// The ordinary man's group, whole. Changing the style means changing these
// three together -- they are one family, not three settings.
#define WALK_ANIM           "walk_civi"
#define WALK_ANIM_RUN       "run_civi"
#define WALK_ANIM_SPRINT    "sprint_panic"  // and not sprint_civi, which is CJ's

// What pace he is going at: 0 standing, 1 walking, 2 running, 3 sprinting.
#define WALK_PACE_STILL     0
#define WALK_PACE_WALK      1
#define WALK_PACE_RUN       2
#define WALK_PACE_SPRINT    3

// The animation indexes the game uses for its own walking. If the player is
// doing anything else -- aiming, climbing, swimming, being arrested -- his
// index is not in here and the style is left alone, so nothing ever cuts an
// animation short that was doing something.
// The walking set and the running set together. Running has indexes of its own
// -- 1222 through 1236 -- and none of the walk-only ones, which is why running
// never picked the style up.
static const gWalkIndex[] =
{
    1222, 1223, 1224, 1225, 1226, 1227, 1228, 1229, 1230,   // running
    1232, 1233, 1236,
    1231, 1276, 1278, 1280, 1458                            // walking
};

new gWalkTimer[MAX_PLAYERS];

// How fast each pace plays. Read off the screen, not calculated.
new Float:gWalkDelta[4] = {4.1, 4.1, 4.6, 4.6};

stock Walk_Reset(playerid)
{
    gWalkTimer[playerid] = -1;
    return 1;
}

stock Walk_IsWalking(playerid)
{
    new index = GetPlayerAnimationIndex(playerid);

    for(new i = 0; i < sizeof(gWalkIndex); i++)
        if(index == gWalkIndex[i]) return 1;

    return 0;
}

// The uniforms. Everything else in the round keeps the walk it came with.
stock Walk_IsUniform(skin)
{
    switch(skin)
    {
        case 265, 266, 267, 280, 281, 282, 283, 284, 288, 306, 307, 309: return 1;  // police
        case 285, 286, 287: return 1;                                               // SWAT
    }
    return 0;
}

// Whether this man should be walking like a pedestrian at all.
// Off. Everybody keeps CJ's own walk, which is what the game gives them and
// what every skin was animated for. /walkstyleall turns it back on.
new bool:gWalkOn = false;

stock Walk_Wants(playerid)
{
    if(!gWalkOn) return 0;

    if(InDM[playerid] != 13) return 0;              // Cops and Robbers only

    // /walkstyle turns it off for one man who does not want it.
    if(GetPVarInt(playerid, "WalkOff")) return 0;
    if(!Walk_IsUniform(GetPlayerSkin(playerid))) return 0;
    if(pJail[playerid] > 0) return 0;
    if(GetPVarInt(playerid, "BeingArrested")) return 0;
    if(GetPVarInt(playerid, "Tased")) return 0;
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return 0;

    return 1;
}

// Which pace he is going at, or nothing at all.
stock Walk_Pace(playerid)
{
    new keys, ud, lr;

    GetPlayerKeys(playerid, keys, ud, lr);

    // Aiming has its own set of animations and they carry the gun. Replacing
    // one of those would leave him pointing a pistol at the floor. On foot the
    // aim key arrives as KEY_HANDBRAKE -- the same bit, named for the car.
    if(keys & KEY_HANDBRAKE) return WALK_PACE_STILL;

    if(!ud && !lr) return WALK_PACE_STILL;

    if(keys & KEY_WALK) return WALK_PACE_WALK;

    return WALK_PACE_STILL;
}

stock Walk_AnimFor(pace, out[], len)
{
    switch(pace)
    {
        case WALK_PACE_WALK:   format(out, len, WALK_ANIM);
        case WALK_PACE_SPRINT: format(out, len, WALK_ANIM_SPRINT);
        default:               format(out, len, WALK_ANIM_RUN);
    }
    return 1;
}

// The ending frame: one application, nothing looping, nothing locked, nothing
// frozen. This is what hands him back to himself. Clearing the animation
// instead leaves the last looping one still carrying him, which is the walk
// that would not stop when the key came up.
stock Walk_Settle(playerid)
{
    new anim[24];

    Walk_AnimFor(GetPVarInt(playerid, "WalkPace"), anim, sizeof(anim));

    ApplyAnimation(playerid, WALK_LIB, anim, 4.0, 0, 0, 0, 0, 1);

    DeletePVar(playerid, "WalkPace");
    return 1;
}

forward Walk_Tick(playerid);
public Walk_Tick(playerid)
{
    gWalkTimer[playerid] = -1;

    if(!Walk_Wants(playerid)) return Walk_Settle(playerid);

    new pace = Walk_Pace(playerid);

    // Off the ground -- a jump, a fall, a stumble -- whether or not he is
    // still holding a direction. Step aside and leave him alone; settling is
    // what gives him back to the game for good, and he has not finished.
    if(!Walk_IsWalking(playerid)) return;

    if(pace != WALK_PACE_STILL)
    {
        new anim[24];

        Walk_AnimFor(pace, anim, sizeof(anim));

        // Remembered so that stopping settles into the pose he was actually
        // in, rather than always into a walk.
        SetPVarInt(playerid, "WalkPace", pace);

        // Put back on every time round, and not only when the pace changed:
        // the game re-applies its own on every step, so this is a repair
        // rather than a setting. Changing pace is handled by the same line,
        // because the name is worked out fresh each tick.
        ApplyAnimation(playerid, WALK_LIB, anim, gWalkDelta[pace], 1, 1, 1, 1, 1);

        gWalkTimer[playerid] = SetTimerEx("Walk_Tick", WALK_RECHECK, false, "i", playerid);
        return;
    }

    Walk_Settle(playerid);
}

// Called from OnPlayerUpdate. Nothing calls this any more.
//
// The note that used to be here had it backwards: UsePlayerPedAnims() is what
// gives every skin CJ's own walk, and leaving it out is what makes each one
// walk like the pedestrian it was modelled as. It is called in
// OnGameModeInit now.
//
// The module is kept only so the animation names and indexes are written down
// somewhere.
stock Walk_OnUpdate(playerid)
{
    return 0;
#pragma unused playerid
}

stock Walk_OnUpdateOld(playerid)
{
    if(gWalkTimer[playerid] != -1) return 0;    // the loop already has him
    if(!Walk_Wants(playerid)) return 0;

    new pace = Walk_Pace(playerid);

    if(pace == WALK_PACE_STILL) return 0;

    // Only take over from one of the game's own movement animations. Anything
    // else he is doing -- climbing, swimming, being hit -- is left alone.
    if(!Walk_IsWalking(playerid)) return 0;

    Walk_Tick(playerid);
    return 1;
}

// -----------------------------------------------------------------------------
//                       measuring, rather than guessing
// -----------------------------------------------------------------------------
// The list of movement indexes above came from somebody else's include and
// covers walking. If running or sprinting turns out not to be in it, this is
// how the real numbers are read off a moving player rather than guessed at.

CMD:animprobe(playerid)
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new on = GetPVarInt(playerid, "AnimProbe") ? 0 : 1;

    SetPVarInt(playerid, "AnimProbe", on);

    if(!on) return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"Probe off.");

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"Probe on. "GREY_E"Walk, run and sprint a few seconds each; the numbers go to the log as "WHITE_E"[ANIMPROBE]"GREY_E".");
}

stock Walk_Probe(playerid)
{
    if(!GetPVarInt(playerid, "AnimProbe")) return 0;

    new index = GetPlayerAnimationIndex(playerid);

    if(index == GetPVarInt(playerid, "AnimLast")) return 0;

    SetPVarInt(playerid, "AnimLast", index);

    new keys, ud, lr;

    GetPlayerKeys(playerid, keys, ud, lr);

    printf("[ANIMPROBE] %s index %d  keys %d  ud %d  lr %d  pace %d",
        pName[playerid], index, keys, ud, lr, Walk_Pace(playerid));

    return 1;
}


// -----------------------------------------------------------------------------
//                             turning it off
// -----------------------------------------------------------------------------

// Off for everybody until it is right. This turns it on for one player, so it
// can be looked at again without a whole round wearing a broken walk.
// The whole thing, for the server. Off by default.
CMD:walkstyleall(playerid)
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    gWalkOn = !gWalkOn;

    if(!gWalkOn)
    {
        foreach(new i : Player) Walk_Settle(i);

        return SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"Walking styles off. "GREY_E"Everybody uses the game's own walk.");
    }

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"Walking styles on "GREY_E"for police skins in Cops and Robbers.");
}

CMD:walkstyle(playerid)
{
    if(InDM[playerid] != 13) return Error(playerid, "This is a Cops and Robbers thing.");

    new off = GetPVarInt(playerid, "WalkOff") ? 0 : 1;

    SetPVarInt(playerid, "WalkOff", off);

    if(off)
    {
        Walk_Settle(playerid);

        return SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"Walking style off. "GREY_E"You move the way the game moves you.");
    }

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"Walking style on. "GREY_E"Hold the walk key to see it.");
}


// The animation speed for one pace, set while looking at it.
CMD:walkspeed(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new what[10]; new Float:d;

    if(sscanf(params, "s[10]f", what, d))
        return Usage(playerid, "/walkspeed <walk/run/sprint> <speed>  -  4.1 is the default, higher is faster");

    new pace = -1;

    if(!strcmp(what, "walk", true)) pace = WALK_PACE_WALK;
    else if(!strcmp(what, "run", true)) pace = WALK_PACE_RUN;
    else if(!strcmp(what, "sprint", true)) pace = WALK_PACE_SPRINT;

    if(pace == -1) return Usage(playerid, "/walkspeed <walk/run/sprint> <speed>");
    if(d < 1.0 || d > 20.0) return Error(playerid, "Between one and twenty.");

    gWalkDelta[pace] = d;

    new t[170];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"plays at "YELLOW_E"%.1f"GREY_E". Walk %.1f, run %.1f, sprint %.1f.",
        what, d, gWalkDelta[WALK_PACE_WALK], gWalkDelta[WALK_PACE_RUN], gWalkDelta[WALK_PACE_SPRINT]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
