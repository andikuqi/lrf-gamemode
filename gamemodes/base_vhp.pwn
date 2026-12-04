// =============================================================================
//                      How much car is left, on the car
// =============================================================================
// In a derby and in Cops and Robbers the state of the other man's vehicle is
// the whole tactical picture: whether to keep ramming or to break off. Reading
// it off the paintwork is guesswork, so it is written across the car itself.
//
// Not in freeroam. There it would be forty labels hanging over a car park,
// telling nobody anything.

#define VHP_FIRE            250.0   // the health at which a vehicle is alight
#define VHP_RANGE           18.0    // metres; close enough to be in the fight
#define VHP_TICK            250     // milliseconds between refreshes

new Text3D:gVehHpLabel[MAX_VEHICLES];
new gVehHpShown[MAX_VEHICLES];       // the value on the label, to avoid rewriting
new Float:gVehHpRaw[MAX_VEHICLES];   // the real figure, for undoing a friendly bullet

// Puts a vehicle back to the condition it was in a moment ago. Returns 0 when
// nothing is remembered about it, so the caller can fall back.
stock VehHpRestore(vehicleid)
{
    if(vehicleid < 1 || vehicleid >= MAX_VEHICLES) return 0;
    if(gVehHpRaw[vehicleid] <= 0.0) return 0;

    SetVehicleHealth(vehicleid, gVehHpRaw[vehicleid]);
    return 1;
}

// -----------------------------------------------------------------------------

// True while this vehicle is in something where the damage matters.
stock VehHpWanted(vehicleid)
{
    if(vehicleid < 1 || vehicleid >= MAX_VEHICLES) return 0;

    foreach(new i : Player)
    {
        if(GetPlayerVehicleID(i) != vehicleid) continue;
        if(GetPlayerState(i) != PLAYER_STATE_DRIVER) continue;

        if(InDM[i] == 13) return 1;             // Cops and Robbers
        if(doingStunt[i] == 19) return 1;       // Derby

        return 0;
    }
    return 0;
}

stock VehHpDrop(vehicleid)
{
    if(gVehHpLabel[vehicleid] == Text3D:0) return 0;

    DestroyDynamic3DTextLabel(gVehHpLabel[vehicleid]);
    gVehHpLabel[vehicleid] = Text3D:0;
    gVehHpShown[vehicleid] = 0;
    gVehHpRaw[vehicleid] = 0.0;
    return 1;
}

stock VehHpClearAll()
{
    for(new v = 1; v < MAX_VEHICLES; v++) VehHpDrop(v);
    return 1;
}

// Green while it will take another hit, red when the next one ends it. Below
// 25 the car is already on fire, so the red starts well before that.
stock VehHpColour(pct)
{
    if(pct > 70) return 0x00FF00FF;
    if(pct > 40) return 0xFFFF00FF;
    return 0xFF3030FF;
}

#define VHP_CRASH_TICK      200     // milliseconds between speed samples
#define VHP_CRASH_FLOOR     28.0    // km/h lost in one sample before it counts
#define VHP_CRASH_BITE      4.0     // health per km/h beyond that
#define VHP_CAR_FLOOR       36.0    // four wheels take some of it from the game
#define VHP_CAR_BITE        2.5     // so the hand-applied share is smaller
#define VHP_CRASH_MIN       300.0   // a crash alone never sets a vehicle on fire

new Float:gBikeSpeed[MAX_PLAYERS];

// The two-wheelers. Pedal bikes are left out: nobody fights on a BMX, and
// falling off one is punishment enough.
stock bool:VehHpIsBike(model)
{
    switch(model)
    {
        case 448, 461, 462, 463, 468, 521, 522, 523, 581, 586: return true;
    }
    return false;
}

// A crash is a large speed loss in a fifth of a second. Braking cannot do it;
// a wall can, and so can another car.
forward VehHpCrashTick();
public VehHpCrashTick()
{
    new Float:vx, Float:vy, Float:vz, Float:hp, Float:now, Float:lost;

    foreach(new i : Player)
    {
        new v = GetPlayerVehicleID(i);

        if(v < 1 || GetPlayerState(i) != PLAYER_STATE_DRIVER
            || (InDM[i] != 13 && doingStunt[i] != 19))
        {
            gBikeSpeed[i] = 0.0;
            continue;
        }

        new bool:bike = VehHpIsBike(GetVehicleModel(v));

        GetVehicleVelocity(v, vx, vy, vz);
        now = floatsqroot(vx * vx + vy * vy + vz * vz) * 180.0;

        lost = gBikeSpeed[i] - now;
        gBikeSpeed[i] = now;

        if(lost <= (bike ? VHP_CRASH_FLOOR : VHP_CAR_FLOOR)) continue;

        GetVehicleHealth(v, hp);

        if(bike) hp -= (lost - VHP_CRASH_FLOOR) * VHP_CRASH_BITE;
        else     hp -= (lost - VHP_CAR_FLOOR) * VHP_CAR_BITE;

        // The crash dents it; what finishes it off is somebody else.
        if(hp < VHP_CRASH_MIN) hp = VHP_CRASH_MIN;

        SetVehicleHealth(v, hp);
        gVehHpRaw[v] = hp;
    }
    return 1;
}

// Panels, doors and lights only. Tyres are left alone: shooting them out is
// a thing somebody aimed for, not scenery.
hook OnVehicleDamageStatusUpdate(vehicleid, playerid)
{
    new panels, doors, lights, tyres;
    GetVehicleDamageStatus(vehicleid, panels, doors, lights, tyres);

    // Legendary and Emperor ride on tyres a bullet cannot flatten. Only a
    // bullet, though: a spike strip has just marked them, and that mark is
    // what tells the two apart.
    if(tyres && pPremium[playerid] >= 4 && gettime() >= GetPVarInt(playerid, "SpikedUntil"))
    {
        UpdateVehicleDamageStatus(vehicleid, panels, doors, lights, 0);
        tyres = 0;
    }

    // Straightened out wherever it happened -- freeroam included.
    if(panels || doors || lights)
    {
        UpdateVehicleDamageStatus(vehicleid, 0, 0, 0, tyres);

        // And the bodywork itself, which the damage status does not describe.
        // The dents are worked out by the client from the collision, and the
        // only call that clears them is RepairVehicle -- which also sets the
        // health to 1000 and would throw the whole VIP percentage away.
        //
        // So the health is read first and put back afterwards: the car comes
        // out straight and the number carries on falling, which is what the
        // figure over the roof is there to show.
        new Float:keep;

        GetVehicleHealth(vehicleid, keep);
        RepairVehicle(vehicleid);
        SetVehicleHealth(vehicleid, keep);

        // RepairVehicle puts the tyres back too, so anything that was meant to
        // stay flat is flattened again.
        if(tyres) UpdateVehicleDamageStatus(vehicleid, 0, 0, 0, tyres);
    }

    if(!VehHpWanted(vehicleid)) return 1;

    // Something just hit it. Read it now rather than at the next tick.
    VehHpRefresh(vehicleid, GetPlayerVirtualWorld(playerid));
    return 1;
}

// Reads one vehicle and puts the answer on it. `world` is the world to raise
// the label in the first time, which only the caller knows.
stock VehHpRefresh(v, world)
{
    new Float:hp, hpnow, text[16];

    if(v < 1 || v >= MAX_VEHICLES) return 0;

    GetVehicleHealth(v, hp);
    gVehHpRaw[v] = hp;

    // 250 is where a vehicle catches fire, so that is nought, not 25.
    //
    // Above full the scale would be misleading -- armour puts a car at 2000
    // and that is meant to read as 200%, not 233% -- so past 1000 it is
    // simply the health over ten.
    if(hp > 1000.0) hpnow = floatround(hp / 10.0);
    else hpnow = floatround((hp - VHP_FIRE) / ((1000.0 - VHP_FIRE) / 100.0));

    if(hpnow < 0) hpnow = 0;
    // The top of the VIP ladder is 250%, and the bar was cut at 200 -- so an
    // Emperor's car read 200% and stayed there while the first fifty per cent
    // was taken off it.
    if(hpnow > 250) hpnow = 250;

    if(gVehHpLabel[v] != Text3D:0 && gVehHpShown[v] == hpnow) return 1;

    format(text, sizeof(text), "%d%%", hpnow);

    if(gVehHpLabel[v] == Text3D:0)
    {
        // Attached to the vehicle, so it follows it without a timer moving
        // it, and only drawn for whoever is close enough to be in the fight.
        gVehHpLabel[v] = CreateDynamic3DTextLabel(text, VehHpColour(hpnow),
            0.0, 0.0, 0.30, VHP_RANGE, INVALID_PLAYER_ID, v, 0, world);
    }
    else UpdateDynamic3DTextLabelText(gVehHpLabel[v], VehHpColour(hpnow), text);

    gVehHpShown[v] = hpnow;
    return 1;
}

forward VehHpTick();
public VehHpTick()
{
    foreach(new i : Player)
    {
        new v = GetPlayerVehicleID(i);

        if(v < 1 || GetPlayerState(i) != PLAYER_STATE_DRIVER) continue;
        if(InDM[i] != 13 && doingStunt[i] != 19) continue;

        VehHpRefresh(v, GetPlayerVirtualWorld(i));
    }

    // Anything that has left the fight, or been left, loses its label.
    for(new v = 1; v < MAX_VEHICLES; v++)
    {
        if(gVehHpLabel[v] == Text3D:0) continue;
        if(VehHpWanted(v)) continue;

        VehHpDrop(v);
    }
    return 1;
}

stock VehHpStart()
{
    for(new v = 0; v < MAX_VEHICLES; v++)
    {
        gVehHpLabel[v] = Text3D:0;
        gVehHpShown[v] = 0;
        gVehHpRaw[v] = 0.0;
    }

    SetTimer("VehHpTick", VHP_TICK, true);
    SetTimer("VehHpCrashTick", VHP_CRASH_TICK, true);
    return 1;
}
