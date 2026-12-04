// =============================================================================
//                      Riding on the roof is not playing
// =============================================================================
// Surfing is standing on a vehicle somebody else is driving while it moves. In
// a minigame it is not a trick, it is a way of being somewhere the round did
// not put you: over a wall, on top of a building, out of the arena.
//
// It is not cheating and there is no client to blame for it, so nobody is
// warned and nobody is banned. The round simply stops applying to a man who
// has stopped playing it: he is put out of the minigame and left standing in
// freeroam, where riding on a roof harms nothing.
//
// A second or two of it is an accident -- a bad landing, a lift from a friend.
// The clock only runs while he is up there and the vehicle is actually moving,
// and it goes back to nought the moment either stops being true.

#define SURF_HOLD           2000    // milliseconds up there before he is out
#define SURF_TICK           500     // milliseconds between looks
#define SURF_MOVING         12.0    // km/h; below this the vehicle is parked

// When he first got up there, or 0 for a man with both feet on the ground.
new gSurfSince[MAX_PLAYERS];

// What he sees. A chat line goes under whatever the round is saying and is
// gone by the time he wonders what happened, so this stops in front of him.
//
// NO_DIALOG because there is nothing to answer. He is not off the server --
// he is standing in freeroam, which the box says.
stock Surf_KickBox(playerid, const reason[])
{
    new body[190];

    // Built like the warn box, because it is the same kind of news and two
    // boxes that say the same sort of thing should not look like two servers.
    format(body, sizeof(body), "You got kicked from the minigame\n\nReason: {F6F6F6}%s{FFFFFF}\n\nYou are back in freeroam. Nothing has been taken off your account.", reason);

    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        ""RED_E"KICKED", body, "Close", "");

    PlayerPlaySound(playerid, 1186, 0.0, 0.0, 0.0);
    return 1;
}

stock SurfReset(playerid)
{
    gSurfSince[playerid] = 0;
    return 1;
}

// The rounds this applies to. Freeroam is not one of them -- surfing a friend's
// car across Los Santos is half of what freeroam is for.
stock bool:SurfInRound(playerid)
{
    if(InDM[playerid] >= 1) return true;
    if(doingStunt[playerid] >= 1) return true;

    return false;
}

forward SurfTick();
public SurfTick()
{
    new Float:vx, Float:vy, Float:vz;

    foreach(new i : Player)
    {
        new v = GetPlayerSurfingVehicleID(i);

        // On his own feet, or in a seat, or not in a round this applies to.
        if(v == INVALID_VEHICLE_ID || !SurfInRound(i)) { gSurfSince[i] = 0; continue; }

        // Standing on a parked car is not going anywhere, so it is not the
        // thing this is for.
        GetVehicleVelocity(v, vx, vy, vz);

        new Float:kmh = floatsqroot(vx * vx + vy * vy + vz * vz) * 180.0;

        if(kmh < SURF_MOVING)
        {
            gSurfSince[i] = 0;
            continue;
        }

        // Written down once, when the clock starts. Void surfed in a round and
        // was never thrown out: if this line never appears, the game is not
        // reporting him as surfing at all and the fault is above here, not in
        // the two seconds below.
        if(!gSurfSince[i])
        {
            gSurfSince[i] = GetTickCount();

            printf("[SURF] %s(%d) up on vehicle %d doing %.0f km/h", pName[i], i, v, kmh);
            continue;
        }
        if(GetTickCount() - gSurfSince[i] < SURF_HOLD) continue;

        gSurfSince[i] = 0;

        // The guards on /leavedm are there to stop a robber walking out of an
        // arrest. They are not there to keep a man in a round he is riding on
        // the roof of, so this one time they stand aside.
        SetPVarInt(i, "ForceLeave", 1);
        cmd_leavedm(i);
        DeletePVar(i, "ForceLeave");

        Surf_KickBox(i, "Surfly");
    }
    return 1;
}


// =============================================================================
//                      Moving in a way a man cannot move
// =============================================================================
// The other half of the same problem. Surfing puts somebody where the round
// did not; so does a client that simply moves him. Same answer, same reason
// given, and no accusation attached to either.

// 250ms x 4 strikes = one second. Taking the samples faster rather than
// taking fewer of them: four confirmations is what keeps a laggy frame from
// throwing somebody out, and halving that to go quicker would be buying the
// speed with the accuracy.
#define FLY_TICK            250     // milliseconds between samples
#define FLY_SPEED           26.0    // metres a second flat; a sprint is about 6
// Per second, not per sample -- written as a per-sample figure it silently
// doubled in leniency the moment the tick got shorter.
#define FLY_RISE            16.0    // metres of climb a second, unaided
// A change of world, not a jump.
//
// This used to be a "that is a teleport, ignore it" filter, judged by distance:
// anything further than N metres in a sample was thrown away. That was wrong in
// principle and it hid the cheat in practice. A recording of surfly in a
// deathmatch moved 25 to 76 metres per half-second sample, every sample -- and
// every one of them was being discarded as a teleport, which is why nobody was
// ever removed.
//
// A teleport and a cheat are not told apart by how far. They are told apart by
// how often: a teleport is one sample, the cheat is twenty in a row. So
// distance excuses nothing now, and the run of four below does the telling.
//
// All that is left here is a cap for an actual change of world -- the log holds
// one jump of 6,125 metres, which is somebody arriving somewhere else, not
// somebody moving.
#define FLY_WORLD           1000.0  // metres; beyond this he is simply elsewhere

// A driver's version of the same question. A car does 200km/h and leaves the
// ground, so neither speed nor height proves anything -- but a car that moves
// while reporting no speed was not driven there, it was placed there.
#define FLY_PLACED          6.0     // metres moved in one sample...
#define FLY_STILL           10.0    // ...while the car says it is doing this
// Four samples at 500ms is two seconds of it, after the one that only reads
// where he is standing. Three at 700 was nearly three seconds, and felt like
// five by the time the message arrived.
#define FLY_STRIKES         4       // samples in a row before he is out

new Float:gFlyAt[MAX_PLAYERS][3];
new gFlyHad[MAX_PLAYERS];           // whether the last sample is worth anything
new gFlyHits[MAX_PLAYERS];

// Only the strikes go. The position stays, because a player who is excused
// still has to be measurable -- the first recording printed moved 0.00 on
// every excused line while the position in the same line moved metres, and
// that was this function throwing the reference away.
stock FlyReset(playerid)
{
    gFlyHits[playerid] = 0;
    return 1;
}

// Where he is now becomes where he was. Called once a sample, for everybody.
stock FlyMark(playerid, Float:x, Float:y, Float:z)
{
    gFlyAt[playerid][0] = x;
    gFlyAt[playerid][1] = y;
    gFlyAt[playerid][2] = z;
    gFlyHad[playerid] = 1;
    return 1;
}

// Anything here can move a player without him cheating, so it clears the count
// rather than adding to it.
stock bool:FlyExcused(playerid)
{
    if(!SurfInRound(playerid)) return true;
    if(pSpectating[playerid] != -1) return true;

    // A driver is NOT excused any more -- that line is what made this useless
    // in a derby, where everybody is driving. A passenger is: he is not the
    // one steering.
    new st = GetPlayerState(playerid);

    if(st != PLAYER_STATE_ONFOOT && st != PLAYER_STATE_DRIVER) return true;

    // Standing on something that is itself moving. Surfing has its own check.
    if(GetPlayerSurfingVehicleID(playerid) != INVALID_VEHICLE_ID) return true;
    if(GetPlayerSurfingObjectID(playerid) != INVALID_OBJECT_ID) return true;

    switch(GetPlayerSpecialAction(playerid))
    {
        case SPECIAL_ACTION_USEJETPACK,
             SPECIAL_ACTION_ENTER_VEHICLE, SPECIAL_ACTION_EXIT_VEHICLE: return true;
    }

    // An open parachute carries a man a long way sideways and down.
    if(GetPlayerWeapon(playerid) == 46) return true;

    return false;
}

// =============================================================================
//                      Finding out what surfly looks like
// =============================================================================
// Three detectors written, three walked away from. Rather than guess a fourth,
// this records what the server actually sees for one player: his state, how far
// he moved between samples, what his vehicle says its speed was, and what SA-MP
// reports him as surfing.
//
// Void runs /flywatch on himself, turns the cheat on for ten seconds, and the
// server log then holds the shape of it. It stops by itself after two minutes.

#define FLY_WATCH_FOR       120     // seconds before it gives up on its own

new gFlyWatch[MAX_PLAYERS];         // gettime() it stops, or 0

CMD:flywatch(playerid, params[])
{
    if(pAdmin[playerid] < 10) return Error(playerid, "You are not authorized to use this command!");

    new t;

    if(sscanf(params, "k<player_name>", t))
        return Usage(playerid, "/flywatch <ID/Name>  -  records what the server sees, for two minutes");

    if(t == INVALID_PLAYER_ID || !IsPlayerConnected(t)) return Error(playerid, "Player not connected!");

    if(gFlyWatch[t])
    {
        gFlyWatch[t] = 0;

        return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Recording stopped.");
    }

    gFlyWatch[t] = gettime() + FLY_WATCH_FOR;

    new m[144];

    format(m, sizeof(m), ""RED_E"Server: "GREY_E"Recording %s(%d) for two minutes. "WHITE_E"Turn the cheat on now"GREY_E" -- it goes to the server log as [FLYWATCH].",
        pName[t], t);

    return SendClientMessage(playerid, COLOR_GREY, m);
}

forward FlyTick();
public FlyTick()
{
    new Float:x, Float:y, Float:z, Float:dx, Float:dy, Float:flat, Float:rise;

    foreach(new i : Player)
    {
        // The recorder runs before the excuses, because the excuses are the
        // thing most likely to be wrong -- a player who is being let off needs
        // to show up in the log saying so.
        if(gFlyWatch[i])
        {
            if(gettime() > gFlyWatch[i]) gFlyWatch[i] = 0;
            else
            {
                new Float:wx, Float:wy, Float:wz, Float:wvx, Float:wvy, Float:wvz;
                new wv = GetPlayerVehicleID(i), Float:wkmh = 0.0;

                GetPlayerPos(i, wx, wy, wz);

                if(wv > 0)
                {
                    GetVehicleVelocity(wv, wvx, wvy, wvz);
                    wkmh = floatsqroot(wvx * wvx + wvy * wvy + wvz * wvz) * 180.0;
                }

                new Float:wmv = 0.0, Float:wrs = 0.0;

                if(gFlyHad[i])
                {
                    wmv = floatsqroot((wx - gFlyAt[i][0]) * (wx - gFlyAt[i][0])
                                    + (wy - gFlyAt[i][1]) * (wy - gFlyAt[i][1]));
                    wrs = wz - gFlyAt[i][2];
                }

                printf("[FLYWATCH] %s(%d) state %d veh %d kmh %.1f pos %.1f %.1f %.1f moved %.2f rose %.2f surfveh %d surfobj %d action %d indm %d stunt %d excused %d",
                    pName[i], i, GetPlayerState(i), wv, wkmh, wx, wy, wz, wmv, wrs,
                    GetPlayerSurfingVehicleID(i), GetPlayerSurfingObjectID(i),
                    GetPlayerSpecialAction(i), InDM[i], doingStunt[i],
                    FlyExcused(i) ? 1 : 0);
            }
        }

        GetPlayerPos(i, x, y, z);

        new bool:first = (gFlyHad[i] == 0);

        dx = x - gFlyAt[i][0];
        dy = y - gFlyAt[i][1];
        rise = z - gFlyAt[i][2];

        flat = floatsqroot(dx * dx + dy * dy);

        // Measured for everybody, judged only for some. The mark is moved
        // before any of the ways out below, so the next sample has something
        // to measure against whatever happens to this one.
        FlyMark(i, x, y, z);

        if(first) continue;

        if(FlyExcused(i)) { FlyReset(i); continue; }

        // Somewhere else entirely -- a world or interior change. Nothing can be
        // read from it, so the sample is dropped. Everything smaller is judged,
        // however large, because a single big step cannot reach four in a row
        // and the cheat reaches it in two seconds.
        if(flat > FLY_WORLD || rise > FLY_WORLD || rise < -FLY_WORLD)
        {
            gFlyHits[i] = 0;
            continue;
        }

        new bool:wrong = false;

        if(GetPlayerState(i) == PLAYER_STATE_DRIVER)
        {
            // Did the car move further than it says it was travelling? That is
            // the only thing a car cannot do by itself.
            new v = GetPlayerVehicleID(i), Float:vx, Float:vy, Float:vz;

            if(v > 0)
            {
                GetVehicleVelocity(v, vx, vy, vz);

                new Float:kmh = floatsqroot(vx * vx + vy * vy + vz * vz) * 180.0;

                if(flat > FLY_PLACED && kmh < FLY_STILL) wrong = true;
            }
        }
        else
        {
            if(flat > (FLY_SPEED * (FLY_TICK / 1000.0))) wrong = true;
                if(rise > (FLY_RISE * (FLY_TICK / 1000.0))) wrong = true;
        }

        // Decay, not reset. A client that moves a player moves him in bursts,
        // so one clean sample in the middle used to wipe everything before it
        // and the count never reached three. Now a man who is over the line
        // two samples out of three still gets there, and one odd sample on a
        // laggy frame still fades out on its own.
        if(!wrong)
        {
            if(gFlyHits[i] > 0) gFlyHits[i]--;
            continue;
        }

        if(++gFlyHits[i] < FLY_STRIKES) continue;

        FlyReset(i);

        // Same door surfing uses: the guards on /leavedm are there to keep a
        // robber from walking out of an arrest, not to hold a man in a round
        // he is flying over.
        SetPVarInt(i, "ForceLeave", 1);
        cmd_leavedm(i);
        DeletePVar(i, "ForceLeave");

        // The player is told; so is the staff. Moving like that is not an
        // accident the way a bad landing on a roof is.
        new note[48];

        format(note, sizeof(note), "%.0fm flat, %.0fm up in %dms", flat, rise, FLY_TICK);

        Ac_Alert(i, "Speed/Fly", note);

        Surf_KickBox(i, "Speed/Fly");
    }
    return 1;
}

stock SurfStart()
{
    for(new i = 0; i < MAX_PLAYERS; i++) gSurfSince[i] = 0;

    for(new i = 0; i < MAX_PLAYERS; i++) FlyReset(i);

    SetTimer("SurfTick", SURF_TICK, true);
    SetTimer("FlyTick", FLY_TICK, true);
    return 1;
}
