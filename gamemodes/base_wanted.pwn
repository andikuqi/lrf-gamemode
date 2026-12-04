// =============================================================================
//                     Who may be wanted, and who may not
// =============================================================================
// A star belongs to a criminal. The police were collecting them from the same
// events the robbers do -- a car taken from the street, a helicopter, a body
// on the ground -- and a cop with three stars is chased by his own side.
//
// Every SetPlayerWantedLevel in the gamemode goes through here. The police are
// refused, except where the code says outright that this one is meant: a cop
// buying or selling on the black market is a bent cop, and the stars are the
// whole point of it.

stock Wanted_Set(playerid, level)
{
    if(level > 0 && GetPVarInt(playerid, "Cop") != 0 && !GetPVarInt(playerid, "CopCrime"))
        return 1;

    DeletePVar(playerid, "CopCrime");

    return SetPlayerWantedLevel(playerid, level);
}

// Said by the black market before it asks for a star, and by nothing else.
stock Wanted_AllowCop(playerid) return SetPVarInt(playerid, "CopCrime", 1);

#define SetPlayerWantedLevel(%0,%1) Wanted_Set(%0,%1)
