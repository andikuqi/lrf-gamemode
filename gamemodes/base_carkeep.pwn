// =============================================================================
//              A car stays where it is left, and comes back when it burns
// =============================================================================
// SA-MP has one setting for both of these and it is the wrong shape. The
// respawn delay says "put it back after N seconds of nobody being in it",
// which does two things at once: it takes a car away from wherever somebody
// parked it, and it brings a burnt one back. Void wants those separated.
//
//   Left in the street  ->  it stays there. Somebody drove it to the corner it
//                           is on; that is where it is now, and the map is the
//                           better for cars being where people leave them.
//
//   Burnt out           ->  it goes back to the spot it was placed on, at once.
//                           Nobody is waiting two minutes for a car that is a
//                           black shell in the middle of a chase.
//
// So the delay is turned off entirely and the death is handled here instead.
//
// And a parked car with nobody in it cannot be shot to pieces. That is not a
// fight, it is somebody emptying a magazine into the scenery so that whoever
// comes along next has to walk. Explosives still work -- a rocket is a
// decision, a stray burst of MP5 is not.

#define KEEP_MAX            MAX_VEHICLES

// A vehicle id that is really a vehicle. CreateVehicle returns 65535 when the
// pool is full, which is greater than zero and passed every `> 0` test in the
// server -- so a car that was never made was recorded as made, and the command
// that asked for it said it had worked.
stock bool:VehOk(v)
{
    return (v > 0 && v < MAX_VEHICLES);
}

// Which vehicles this applies to: the ones Void placed. Everything else --
// private vehicles, minigame cars, the old map traffic -- keeps whatever
// behaviour it already had.
new bool:gKeepCar[KEEP_MAX];

stock Keep_Mark(v)
{
    if(v < 1 || v >= KEEP_MAX) return 0;

    gKeepCar[v] = true;
    return 1;
}

stock Keep_Forget(v)
{
    if(v < 1 || v >= KEEP_MAX) return 0;

    gKeepCar[v] = false;
    return 1;
}

stock bool:Keep_Is(v)
{
    if(v < 1 || v >= KEEP_MAX) return false;

    return gKeepCar[v];
}

// Nobody in any seat. A driver or a passenger both count -- a man riding in
// the back is still somebody the car belongs to for now.
stock bool:Keep_Empty(v)
{
    foreach(new i : Player) if(GetPlayerVehicleID(i) == v) return false;

    return true;
}

// Called from OnVehicleDeath. The creation position is the spot it was placed
// on, which is exactly where it should reappear.
// Respawned, and left in the world it was in. Everything that respawns a
// vehicle goes through here.
stock RespawnKeepingWorld(v)
{
    if(!VehOk(v)) return 0;

    // Read first: after the respawn the vehicle says world 0 whatever it was.
    new world = GetVehicleVirtualWorld(v);

    SetVehicleToRespawn(v);

    if(world != 0) SetVehicleVirtualWorld(v, world);

    return 1;
}

stock Keep_OnDeath(v)
{
    if(!Keep_Is(v)) return 0;

    // The respawn puts it back the way CreateVehicle left it, which means
    // world zero -- freeroam -- however it had been placed since.
    RespawnKeepingWorld(v);

    return 1;
}

// Called from OnPlayerWeaponShot. Returning true tells the caller to refuse
// the shot, so the vehicle takes nothing at all.
stock bool:Keep_BlockShot(hittype, hitid)
{
    if(hittype != BULLET_HIT_TYPE_VEHICLE) return false;
    if(hitid < 1 || hitid >= KEEP_MAX) return false;

    // Somebody is in it: this is a fight and the bullets count.
    if(!Keep_Empty(hitid)) return false;

    return true;
}

stock Keep_Start()
{
    for(new v = 0; v < KEEP_MAX; v++) gKeepCar[v] = false;

    return 1;
}
