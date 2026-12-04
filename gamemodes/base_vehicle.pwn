// =============================================================================
//                          VEHICLE - music and extras
// =============================================================================
// Anything that belongs to the car rather than to the player. Kept out of the
// main script because that file is already fifty thousand lines.
//
// Note for anyone adding to this file: it is included late in main.inc, so the
// server's `dot` bullet and the Usage() macro must not be used here -- both
// hold a raw non-ASCII byte that sends the compiler into a literal table
// runaway from this position in the chain. Plain SendClientMessage is safe.

// A stream belongs to the vehicle, not to whoever started it, so a passenger
// climbing in afterwards hears what is already playing and the driver leaving
// does not take it with him.
new gVehMusic[MAX_VEHICLES][128];

stock VehMusicClear(vehicleid)
{
    if(vehicleid < 1 || vehicleid >= MAX_VEHICLES) return 0;
    gVehMusic[vehicleid][0] = EOS;
    return 1;
}

stock VehMusicPlayFor(playerid, vehicleid)
{
    if(vehicleid < 1 || vehicleid >= MAX_VEHICLES) return 0;
    if(isnull(gVehMusic[vehicleid])) return 0;

    // Marked so climbing out only silences a car stream, never the jukebox
    // somebody started for themselves in /music.
    SetPVarInt(playerid, "VehMusicOn", 1);
    PlayAudioStreamForPlayer(playerid, gVehMusic[vehicleid]);
    return 1;
}

// Everyone riding in it, driver and passengers alike.
stock VehMusicToAll(vehicleid, url[])
{
    foreach(new ii : Player)
    {
        if(GetPlayerVehicleID(ii) != vehicleid) continue;

        if(isnull(url))
        {
            DeletePVar(ii, "VehMusicOn");
            StopAudioStreamForPlayer(ii);
        }
        else
        {
            SetPVarInt(ii, "VehMusicOn", 1);
            PlayAudioStreamForPlayer(ii, url);
        }
    }
    return 1;
}

CMD:vmusic(playerid, params[])
{
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
        return GameTextForPlayer(playerid, "~y~YOU MUST BE DRIVING", 4000, 3);

    // The usage goes on screen rather than into chat, so a bare command does
    // not read like something said to everyone.
    if(isnull(params)) return GameTextForPlayer(playerid, "~b~/vmusic ~w~URL", 5000, 3);

    new vehicleid = GetPlayerVehicleID(playerid), line[200];

    if(vehicleid < 1 || vehicleid >= MAX_VEHICLES) return 0;
    if(strlen(params) > 120) return GameTextForPlayer(playerid, "~y~THAT LINK IS TOO LONG", 4000, 3);

    format(gVehMusic[vehicleid], 128, "%s", params);
    VehMusicToAll(vehicleid, gVehMusic[vehicleid]);

    format(line, sizeof(line), ""SERVER_INITIALS" "LB_E"Playing in this vehicle: "WHITE_E"%s", params);
    SendClientMessage(playerid, -1, line);
    return 1;
}

CMD:vsmusic(playerid)
{
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
        return GameTextForPlayer(playerid, "~y~YOU MUST BE DRIVING", 4000, 3);

    new vehicleid = GetPlayerVehicleID(playerid);
    if(vehicleid < 1 || vehicleid >= MAX_VEHICLES) return 0;

    if(isnull(gVehMusic[vehicleid])) return GameTextForPlayer(playerid, "~y~NOTHING IS PLAYING", 4000, 3);

    VehMusicToAll(vehicleid, "");
    VehMusicClear(vehicleid);

    GameTextForPlayer(playerid, "~r~MUSIC STOPPED", 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                              callback plumbing
// -----------------------------------------------------------------------------
// Climbing in picks up whatever the car is playing; climbing out stops it,
// which is why the stream is not left running on somebody standing in a field.
stock VehMusic_OnStateChange(playerid, newstate, oldstate)
{
    if(newstate == PLAYER_STATE_DRIVER || newstate == PLAYER_STATE_PASSENGER)
    {
        VehMusicPlayFor(playerid, GetPlayerVehicleID(playerid));
        return 1;
    }

    if(oldstate == PLAYER_STATE_DRIVER || oldstate == PLAYER_STATE_PASSENGER)
    {
        // Only silence somebody who was actually listening to a car, or this
        // would cut off the jukebox in /music every time anyone parked.
        if(GetPVarInt(playerid, "VehMusicOn") == 1)
        {
            DeletePVar(playerid, "VehMusicOn");
            StopAudioStreamForPlayer(playerid);
        }
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                              neon
// -----------------------------------------------------------------------------
// Six colours, and a tube down each of the four sides. A bike is too narrow to
// carry more than one, so it keeps the single tube it always had.
//
// The objects belong to the player rather than to the vehicle, which is how the
// old code had it: one set each, moved to whatever they are driving.

// -----------------------------------------------------------------------------
// What colour is that car
// -----------------------------------------------------------------------------
// SA:MP can set a vehicle's colour and paintjob but will not give either back.
// These remember what was set, so /plate can rebuild a car after the respawn
// a plate change needs, and /scar can save what the car actually looks like.

new gVehCol1[MAX_VEHICLES] = {-1, ...};
new gVehCol2[MAX_VEHICLES] = {-1, ...};
new gVehPaint[MAX_VEHICLES] = {3, ...};   // 3 is the game's "no paintjob"

stock VehColour(vehicleid, colour1, colour2)
{
    if(vehicleid > 0 && vehicleid < MAX_VEHICLES)
    {
        gVehCol1[vehicleid] = colour1;
        gVehCol2[vehicleid] = colour2;
    }
    return ChangeVehicleColor(vehicleid, colour1, colour2);
}

stock VehPaint(vehicleid, paintjobid)
{
    if(vehicleid > 0 && vehicleid < MAX_VEHICLES) gVehPaint[vehicleid] = paintjobid;
    return ChangeVehiclePaintjob(vehicleid, paintjobid);
}

// Everything this id was carrying, dropped.
//
// SA-MP hands vehicle ids out again, and nothing here was ever wiped -- so a
// note saying "red, paintjob 2" outlived the car it was about and was read
// back as the truth about whatever took its place. Called at the moment a car
// is made, which is the moment an id changes hands.
stock VehForget(vehicleid)
{
    if(vehicleid > 0 && vehicleid < MAX_VEHICLES)
    {
        gVehCol1[vehicleid] = -1;
        gVehCol2[vehicleid] = -1;
        gVehPaint[vehicleid] = 3;
    }
    return 1;
}

// Write down what a car already is, without repainting it.
//
// VehColour() is for changing a colour and recording it in one go. This is for
// a car created with its colours already passed to CreateVehicle: the paint is
// on it, only the note is missing. -1 stays -1 -- that means "nobody has said",
// and it is what tells /scar to leave the saved colour alone.
stock VehColourNote(vehicleid, colour1, colour2)
{
    if(vehicleid > 0 && vehicleid < MAX_VEHICLES)
    {
        gVehCol1[vehicleid] = colour1;
        gVehCol2[vehicleid] = colour2;
    }
    return 1;
}

// What a car is wearing, for whoever has to put it back on.
stock VehColour1(vehicleid) return (vehicleid > 0 && vehicleid < MAX_VEHICLES) ? gVehCol1[vehicleid] : -1;
stock VehColour2(vehicleid) return (vehicleid > 0 && vehicleid < MAX_VEHICLES) ? gVehCol2[vehicleid] : -1;
stock VehPaintOf(vehicleid) return (vehicleid > 0 && vehicleid < MAX_VEHICLES) ? gVehPaint[vehicleid] : 3;

stock NeonModelFor(colour)
{
    switch(colour)
    {
        case 1: return 18647;       // red
        case 2: return 18648;       // blue
        case 3: return 18649;       // green
        case 4: return 18650;       // yellow
        case 5: return 18652;       // white
        case 6: return 18651;       // pink
    }
    return 0;
}

stock NeonColourName(colour, out[], size)
{
    switch(colour)
    {
        case 1: format(out, size, "Red");
        case 2: format(out, size, "Blue");
        case 3: format(out, size, "Green");
        case 4: format(out, size, "Yellow");
        case 5: format(out, size, "White");
        case 6: format(out, size, "Pink");
        default: format(out, size, "None");
    }
    return 1;
}

stock NeonClear(playerid)
{
    for(new i = 0; i < 4; i++)
    {
        if(IsValidDynamicObject(NeonObject[i][playerid])) DestroyDynamicObject(NeonObject[i][playerid]);
        NeonObject[i][playerid] = 0;
    }
    DeletePVar(playerid, "Neon");
    return 1;
}

stock NeonApply(playerid, vehicleid, colour)
{
    new model = NeonModelFor(colour);

    NeonClear(playerid);

    if(vehicleid < 1 || model == 0) return 0;

    SetPVarInt(playerid, "Neon", colour);

    if(IsBikeModel(GetVehicleModel(vehicleid)))
    {
        NeonObject[0][playerid] = CreateDynamicObject(model, 0, 0, 0, 0, 0, 0);
        AttachDynamicObjectToVehicle(NeonObject[0][playerid], vehicleid, 0.0, 0.0, -0.675, 0.0, 0.0, 0.0);
        return 1;
    }

    // Along each side, then across the nose and the tail. The two crossways
    // tubes are turned a quarter turn so they lie the width of the car.
    NeonObject[0][playerid] = CreateDynamicObject(model, 0, 0, 0, 0, 0, 0);
    AttachDynamicObjectToVehicle(NeonObject[0][playerid], vehicleid, -0.8, 0.0, -0.70, 0.0, 0.0, 0.0);

    NeonObject[1][playerid] = CreateDynamicObject(model, 0, 0, 0, 0, 0, 0);
    AttachDynamicObjectToVehicle(NeonObject[1][playerid], vehicleid, 0.8, 0.0, -0.70, 0.0, 0.0, 0.0);

    NeonObject[2][playerid] = CreateDynamicObject(model, 0, 0, 0, 0, 0, 0);
    AttachDynamicObjectToVehicle(NeonObject[2][playerid], vehicleid, 0.0, 2.05, -0.70, 0.0, 0.0, 90.0);

    NeonObject[3][playerid] = CreateDynamicObject(model, 0, 0, 0, 0, 0, 0);
    AttachDynamicObjectToVehicle(NeonObject[3][playerid], vehicleid, 0.0, -1.7, -0.70, 0.0, 0.0, 90.0);
    return 1;
}
