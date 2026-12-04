// =============================================================================
//                     Watching what a cheat actually does
// =============================================================================
// Before anything can be detected it has to be measured. A detector written
// from a guess about how fast a speed hack makes somebody run will either miss
// it or ban a man on a fast bike, and there is no way to tell which until it
// has already done one of them.
//
// So this records, rather than judges. It takes the handful of numbers a cheat
// has to move in order to work -- how far a man travels in a tick, how often
// he can pull a trigger, whether his health goes up on its own, what he is
// carrying -- and writes down anything unusual with the name of whatever is
// being tested at the time.
//
// Nothing here bans, kicks or warns. When the numbers are in, the detector
// gets written against them, and then this stays on as the thing that proves
// the detector is still right.

#define WATCH_FILE          "cheatlog.txt"
#define WATCH_LEVEL         8       // Server Manager and above

// What counts as worth writing down. Deliberately generous: the point of a
// recording session is to catch the shape of the thing, not to be right about
// the threshold on the first night.
#define WATCH_FOOT_SPEED    12.0    // metres a second on foot; a sprint is ~7
#define WATCH_TELEPORT      200.0   // past this it is the server moving him, not him
#define WATCH_CAR_SPEED     110.0   // metres a second in a vehicle
#define WATCH_JUMP          40.0    // metres between two updates
#define WATCH_FIRE_GAP      60      // milliseconds between shots of one weapon
#define WATCH_HEAL          2.0     // health or armour gained with no pickup

new gWatchOn;                       // 1 while a session is being recorded
new gWatchSeen;                     // how many staff have /watchme turned on
new gWatchWhat[48];                 // what is being tested

new Float:gWatchLastX[MAX_PLAYERS];
new Float:gWatchLastY[MAX_PLAYERS];
new Float:gWatchLastZ[MAX_PLAYERS];
new gWatchLastAt[MAX_PLAYERS];

new Float:gWatchHp[MAX_PLAYERS];
new Float:gWatchArm[MAX_PLAYERS];

new gWatchShotAt[MAX_PLAYERS];
new gWatchShotWith[MAX_PLAYERS];

// One line, timestamped, with whoever it is about and what was being tested.
stock Watch_Write(playerid, const what[])
{
    new File:f = fopen(WATCH_FILE, io_append);

    if(!f) return 0;

    new line[300], h, m, s;

    gettime(h, m, s);

    format(line, sizeof(line), "[%02d:%02d:%02d] [%s] %s(%d): %s\r\n",
        h, m, s, gWatchOn ? (gWatchWhat) : ("live"), pName[playerid], playerid, what);

    fwrite(f, line);
    fclose(f);

    // On the screen too, for whoever is running the test.
    foreach(new i : Player)
    {
        if(pAdmin[i] < WATCH_LEVEL) continue;
        if(!GetPVarInt(i, "WatchSee")) continue;

        new t[300];

        format(t, sizeof(t), ""RED_E"[WATCH] "WHITE_E"%s(%d)"GREY_E": %s", pName[playerid], playerid, what);
        SendClientMessage(i, COLOR_GREY, t);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                          how a man is moving
// -----------------------------------------------------------------------------
// Called from OnPlayerUpdate, which arrives about thirty times a second, so
// the arithmetic here is kept to a subtraction and a compare.

stock Watch_OnUpdate(playerid)
{
    // Nothing is being recorded and nobody is watching. This is the normal
    // state of the server and it must be free.
    if(!gWatchOn && !gWatchSeen) return 0;

    new now = GetTickCount(), was = gWatchLastAt[playerid];

    if(was == 0)
    {
        GetPlayerPos(playerid, gWatchLastX[playerid], gWatchLastY[playerid], gWatchLastZ[playerid]);
        gWatchLastAt[playerid] = now;
        return 0;
    }

    new gap = now - was;

    // Under a tenth of a second the distance is too small to divide by
    // sensibly, and over two seconds he has probably been loading something.
    if(gap < 100) return 0;

    // Three ways an honest player moves faster than he can run. All three
    // were flooding the log, and none of them is a cheat.
    //
    //   Surfing -- standing on a moving vehicle. He is on foot and doing
    //   whatever the car is doing.
    //   A jetpack, which is not a vehicle and is meant to be fast.
    //   Falling, which is faster than running by a long way.
    new bool:excused = false;

    if(GetPlayerSurfingVehicleID(playerid) != INVALID_VEHICLE_ID) excused = true;
    if(GetPlayerSurfingObjectID(playerid) != INVALID_OBJECT_ID) excused = true;
    if(GetPlayerSpecialAction(playerid) == SPECIAL_ACTION_USEJETPACK) excused = true;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    new Float:moved = VectorSize(x - gWatchLastX[playerid], y - gWatchLastY[playerid], z - gWatchLastZ[playerid]);



    new Float:dz = z - gWatchLastZ[playerid];

    gWatchLastX[playerid] = x;
    gWatchLastY[playerid] = y;
    gWatchLastZ[playerid] = z;
    gWatchLastAt[playerid] = now;

    if(gap > 2000) return 0;

    // Dropping. Not running.
    if(dz < -3.0) excused = true;

    if(excused) return 0;

    // Five kilometres between two updates is the server putting him somewhere,
    // not him getting there. Nothing to write down; the next sample starts
    // from where he landed.
    if(moved > WATCH_TELEPORT) return 0;

    new Float:speed = moved / (float(gap) / 1000.0);

    new t[190];

    // A jump is not a speed. It is being somewhere else, which is a different
    // thing entirely and worth its own line.
    if(moved > WATCH_JUMP)
    {
        format(t, sizeof(t), "moved %.0fm in %dms (%s)", moved, gap,
            IsPlayerInAnyVehicle(playerid) ? ("in a vehicle") : ("on foot"));

        return Watch_Write(playerid, t);
    }

    if(IsPlayerInAnyVehicle(playerid))
    {
        if(speed > WATCH_CAR_SPEED)
        {
            format(t, sizeof(t), "vehicle speed %.1f m/s (model %d)", speed, GetVehicleModel(GetPlayerVehicleID(playerid)));
            Watch_Write(playerid, t);
        }
        return 1;
    }

    if(speed > WATCH_FOOT_SPEED)
    {
        format(t, sizeof(t), "on foot at %.1f m/s over %dms [state %d, surfveh %d, surfobj %d, action %d, dz %.1f, anim %d]",
            speed, gap, GetPlayerState(playerid),
            GetPlayerSurfingVehicleID(playerid), GetPlayerSurfingObjectID(playerid),
            GetPlayerSpecialAction(playerid), z - gWatchLastZ[playerid],
            GetPlayerAnimationIndex(playerid));

        Watch_Write(playerid, t);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                          how often he can shoot
// -----------------------------------------------------------------------------
// Every weapon has a rate the game will not go faster than. Anything under it
// did not come from the game.

stock Watch_OnShot(playerid, weaponid)
{
    new now = GetTickCount();

    if(gWatchShotWith[playerid] == weaponid && gWatchShotAt[playerid] != 0)
    {
        new gap = now - gWatchShotAt[playerid];

        if(gap < WATCH_FIRE_GAP && gap >= 0)
        {
            new t[150];

            format(t, sizeof(t), "weapon %d fired twice %dms apart", weaponid, gap);
            Watch_Write(playerid, t);
        }
    }

    gWatchShotWith[playerid] = weaponid;
    gWatchShotAt[playerid] = now;
    return 1;
}

// -----------------------------------------------------------------------------
//                       health that arrives from nowhere
// -----------------------------------------------------------------------------
// Sampled once a second rather than watched, because the server hands out
// health legitimately in a dozen places and this only has to notice the man
// who never stops having it.

forward Watch_Tick();
public Watch_Tick()
{
    if(!gWatchOn && !gWatchSeen) return 1;

    foreach(new i : Player)
    {
        new Float:hp, Float:arm;

        GetPlayerHealth(i, hp);
        GetPlayerArmour(i, arm);

        if(gWatchHp[i] > 0.0 && hp > gWatchHp[i] + WATCH_HEAL && !GOD[i])
        {
            new t[150];

            format(t, sizeof(t), "health rose %.0f -> %.0f in a second", gWatchHp[i], hp);
            Watch_Write(i, t);
        }

        if(gWatchArm[i] > 0.0 && arm > gWatchArm[i] + WATCH_HEAL)
        {
            new t[150];

            format(t, sizeof(t), "armour rose %.0f -> %.0f in a second", gWatchArm[i], arm);
            Watch_Write(i, t);
        }

        gWatchHp[i] = hp;
        gWatchArm[i] = arm;
    }
    return 1;
}

stock Watch_OnConnect(playerid)
{
    gWatchLastAt[playerid] = 0;
    gWatchShotAt[playerid] = 0;
    gWatchShotWith[playerid] = -1;
    gWatchHp[playerid] = 0.0;
    gWatchArm[playerid] = 0.0;
    return 1;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

CMD:cheattest(playerid, params[])
{
    if(pAdmin[playerid] < WATCH_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    new what[48];

    // No name closes the session. Everything after it is still recorded, just
    // filed under "live" instead of under whatever was being tried.
    if(sscanf(params, "s[48]", what))
    {
        if(!gWatchOn) return Usage(playerid, "/cheattest <what you are about to run>  -  or /cheattest off to stop");

        format(what, sizeof(what), "%s", gWatchWhat);

        gWatchOn = 0;

        new t[190];

        format(t, sizeof(t), ""RED_E"Server: "GREY_E"Recording of "WHITE_E"%s "GREY_E"closed. It is written in "WHITE_E"%s"GREY_E".", what, WATCH_FILE);
        SendClientMessage(playerid, COLOR_GREY, t);

        Watch_Write(playerid, "---- session closed ----");
        return 1;
    }

    if(!strcmp(what, "off", true))
    {
        gWatchOn = 0;
        return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Recording closed.");
    }

    format(gWatchWhat, sizeof(gWatchWhat), "%s", what);

    gWatchOn = 1;

    if(!GetPVarInt(playerid, "WatchSee"))
    {
        SetPVarInt(playerid, "WatchSee", 1);
        gWatchSeen++;
    }

    Watch_Write(playerid, "---- session opened ----");

    new t[220];

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"Recording as "WHITE_E"%s"GREY_E". Everything unusual goes to "WHITE_E"%s"GREY_E" and to your chat.", gWatchWhat, WATCH_FILE);
    SendClientMessage(playerid, COLOR_GREY, t);

    SendClientMessage(playerid, COLOR_GREY, ""GREY_E"Run it now. "WHITE_E"/cheattest"GREY_E" on its own when you are done.");
    return 1;
}

// Watching without recording a session -- for seeing whether an ordinary
// evening trips any of this.
CMD:watchme(playerid)
{
    if(pAdmin[playerid] < WATCH_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    if(GetPVarInt(playerid, "WatchSee"))
    {
        DeletePVar(playerid, "WatchSee");

        if(gWatchSeen > 0) gWatchSeen--;

        return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"You will not see the watch lines.");
    }

    SetPVarInt(playerid, "WatchSee", 1);
    gWatchSeen++;
    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Watch lines will appear in your chat.");
}
