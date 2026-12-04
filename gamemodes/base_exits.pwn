// =============================================================================
//                    The way out of the game's own interiors
// =============================================================================
// The shops, the casinos, the halls -- everything San Andreas came with -- had
// a red ring on the floor to leave by. On this server a ring means something
// happens where you stand, and a way out is the yellow arrow. Ours have been
// arrows all along; these are the last ones that were not.
//
// The checkpoints themselves are untouched in the list that made them, because
// that list's order is how the gamemode knows one door from another. They are
// simply put somewhere nobody stands, and the arrow that replaced each one
// tells the gamemode its checkpoint was entered. Nothing about what any of
// these doors does had to be read, let alone rewritten.

#define EXIT_ARROW          1318

new Float:gExitAt[][3] =
{
    {-2637.6900, 1404.2400, 906.4600},   // RPC Exit -- Pleasure Domes, the doorway
    {967.5002, -53.1265, 1001.1246},   // RPC Exit
    {0.0, 0.0, 9999.0},                // was the headquarters exit -- gone with it
    {2305.3713, -16.0632, 26.7496},   // Roca/LV Bank Exit
    {0.0, 0.0, 9999.0},                // was the 4 Dragons exit -- the venue places its own
    {0.0, 0.0, 9999.0},                // was the Caligula's exit -- the venue places its own
    {2575.7275, -1302.3394, 1060.9844},   // Robbers HQ Exit
    {207.6495, -111.2668, 1005.1328},   // Binco Exit
    {363.0013, -75.2988, 1001.5078},   // Burger Shot Exit
    {364.9849, -11.8441, 1001.8516},   // Cluckin Bell Exit
    {372.3303, -133.5167, 1001.4922},   // Well Stackd Pizza Exit
    {-26.6171, -58.2687, 1003.5469},   // 24/7 Exit
    {-1842.5950, 21.9902, 1061.1436}   // LVAir Exit
};

new const gExitCP[] = { 7, 9, 11, 37, 39, 43, 58, 84, 85, 86, 87, 88, 89 };
new const gExitWorld[] = { -1, 10, -1, -1, -1, -1, 20, -1, -1, -1, -1, -1, -1 };
new const gExitInt[] = { -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1 };

new gExitPU[sizeof(gExitCP)];

stock Exits_Build()
{
    for(new i = 0; i < sizeof(gExitCP); i++)
    {
        if(gExitPU[i] > 0) DestroyDynamicPickup(gExitPU[i]);

        gExitPU[i] = CreateDynamicPickup(EXIT_ARROW, 1,
            gExitAt[i][0], gExitAt[i][1], gExitAt[i][2],
            gExitWorld[i], gExitInt[i], -1, 30.0);
    }

    printf("[EXITS] %d interior doors turned into arrows.", sizeof(gExitCP));
    return 1;
}

// Returns 1 when the arrow was one of these, so nothing else looks at it.
stock Exits_OnPickup(playerid, pickupid)
{
    for(new i = 0; i < sizeof(gExitCP); i++)
    {
        if(gExitPU[i] == -1 || pickupid != gExitPU[i]) continue;

        // The checkpoint it replaced, told to the code that has always
        // handled it.
        CallLocalFunction("OnPlayerEnterDynamicCP", "ii", playerid, gExitCP[i]);
        return 1;
    }
    return 0;
}

// Whether an arrow is one of these, without acting on it.
stock Exits_IsOne(pickupid)
{
    for(new i = 0; i < sizeof(gExitCP); i++)
        if(gExitPU[i] != -1 && pickupid == gExitPU[i]) return 1;

    return 0;
}

// The nearest of the game's own arrows, if one is close enough to be the way
// out of the room somebody is standing in.
stock Exits_NearOne(Float:x, Float:y, Float:z, &Float:ex, &Float:ey, &Float:ez)
{
    for(new i = 0; i < sizeof(gExitAt); i++)
    {
        if(VectorSize(x - gExitAt[i][0], y - gExitAt[i][1], z - gExitAt[i][2]) > 8.0) continue;

        ex = gExitAt[i][0], ey = gExitAt[i][1], ez = gExitAt[i][2];
        return 1;
    }
    return 0;
}

// -----------------------------------------------------------------------------
//                      rings found by where they stand
// -----------------------------------------------------------------------------

new const Float:gExitHunt[][3] =
{
    {-25.4077, -188.2529, 1003.5469}    // the 24/7
    // The casino used to be hunted here too, and an arrow left where its ring
    // had been. It is a venue now: its way out is wherever /setvenueout says,
    // and a second arrow three metres from the first is only confusing.
};

new gHuntPU[sizeof(gExitHunt)];
new gHuntCP[sizeof(gExitHunt)];

stock Exits_Hunt()
{
    new found = 0, top = Streamer_GetUpperBound(STREAMER_TYPE_CP);

    for(new i = 0; i < sizeof(gExitHunt); i++)
    {
        gHuntPU[i] = -1;
        gHuntCP[i] = -1;
    }

    for(new cp = 0; cp <= top; cp++)
    {
        new Float:x, Float:y, Float:z;

        if(!Streamer_GetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_X, x)) continue;

        Streamer_GetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_Y, y);
        Streamer_GetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_Z, z);

        for(new i = 0; i < sizeof(gExitHunt); i++)
        {
            if(gHuntCP[i] != -1) continue;
            if(VectorSize(x - gExitHunt[i][0], y - gExitHunt[i][1], z - gExitHunt[i][2]) > 1.5) continue;

            // Out of the way rather than destroyed: the order these were made
            // in is how the gamemode tells one from another.
            Streamer_SetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_X, 0.0);
            Streamer_SetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_Y, 0.0);
            Streamer_SetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_Z, 9999.0);

            gHuntCP[i] = cp;

            gHuntPU[i] = CreateDynamicPickup(EXIT_ARROW, 1,
                gExitHunt[i][0], gExitHunt[i][1], gExitHunt[i][2], -1, -1, -1, 30.0);

            found++;
            break;
        }
    }

    printf("[EXITS] %d more rings found by position and turned into arrows.", found);
    return found;
}

// Same as the thirteen: the arrow speaks for the ring it replaced.
stock Exits_OnHuntPickup(playerid, pickupid)
{
    for(new i = 0; i < sizeof(gExitHunt); i++)
    {
        if(gHuntPU[i] == -1 || pickupid != gHuntPU[i]) continue;
        if(gHuntCP[i] == -1) return 1;

        CallLocalFunction("OnPlayerEnterDynamicCP", "ii", playerid, gHuntCP[i]);
        return 1;
    }
    return 0;
}

stock Exits_IsHunted(pickupid)
{
    for(new i = 0; i < sizeof(gExitHunt); i++)
        if(gHuntPU[i] != -1 && pickupid == gHuntPU[i]) return 1;

    return 0;
}

// The nearest way out of either list -- the thirteen known by id and the ones
// found by position. A venue whose door lands on one of these does not need an
// arrow of its own, and two arrows half a metre apart is what asking the older
// function alone produced.
stock Exits_NearAny(Float:x, Float:y, Float:z, &Float:ex, &Float:ey, &Float:ez)
{
    if(Exits_NearOne(x, y, z, ex, ey, ez)) return 1;

    for(new i = 0; i < sizeof(gExitHunt); i++)
    {
        if(VectorSize(x - gExitHunt[i][0], y - gExitHunt[i][1], z - gExitHunt[i][2]) > 8.0) continue;

        ex = gExitHunt[i][0], ey = gExitHunt[i][1], ez = gExitHunt[i][2];
        return 1;
    }
    return 0;
}

// -----------------------------------------------------------------------------
//                  the Regular Players Club, set from inside
// -----------------------------------------------------------------------------

new Float:gRpcSpawn[4] = {-2632.1000, 1404.2400, 906.4600, 270.0000};

stock Rpc_Save()
{
    new File:f = fopen("rpc.txt", io_write), line[120];

    if(!f) return 0;

    format(line, sizeof(line), "spawn %f %f %f %f\r\n",
        gRpcSpawn[0], gRpcSpawn[1], gRpcSpawn[2], gRpcSpawn[3]);
    fwrite(f, line);

    format(line, sizeof(line), "exit %f %f %f\r\n", gExitAt[0][0], gExitAt[0][1], gExitAt[0][2]);
    fwrite(f, line);

    fclose(f);
    return 1;
}

stock Rpc_Load()
{
    new File:f = fopen("rpc.txt", io_read), line[120];

    if(!f) return 0;

    while(fread(f, line))
    {
        new tag[8], Float:a, Float:b, Float:c, Float:d;

        if(!sscanf(line, "s[8]ffff", tag, a, b, c, d) && !strcmp(tag, "spawn", true))
        {
            gRpcSpawn[0] = a, gRpcSpawn[1] = b, gRpcSpawn[2] = c, gRpcSpawn[3] = d;
            continue;
        }

        if(!sscanf(line, "s[8]fff", tag, a, b, c) && !strcmp(tag, "exit", true))
        {
            gExitAt[0][0] = a, gExitAt[0][1] = b, gExitAt[0][2] = c;
        }
    }

    fclose(f);

    printf("[RPC] spawn %.1f %.1f %.1f, way out %.1f %.1f %.1f.",
        gRpcSpawn[0], gRpcSpawn[1], gRpcSpawn[2], gExitAt[0][0], gExitAt[0][1], gExitAt[0][2]);

    return 1;
}

// Where the club puts you when you walk in.
CMD:setrpcspawn(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    GetPlayerPos(playerid, gRpcSpawn[0], gRpcSpawn[1], gRpcSpawn[2]);
    GetPlayerFacingAngle(playerid, gRpcSpawn[3]);

    Rpc_Save();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"The club drops you here now. "GREY_E"Walk out and back in to see it.");
}

// And where the arrow that leaves it stands.
CMD:setrpcexit(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    GetPlayerPos(playerid, gExitAt[0][0], gExitAt[0][1], gExitAt[0][2]);

    Rpc_Save();
    Exits_Build();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"The way out is here now.");
}
