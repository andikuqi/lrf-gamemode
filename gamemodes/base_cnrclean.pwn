// =============================================================================
//        Keeping freeroam mapping out of the cops-and-robbers round
// =============================================================================
// An object created with world -1 is in every world, and cops and robbers is
// world 20 on the same San Andreas. Years of freeroam mapping was therefore
// standing in the middle of the round -- ramps in the desert, blocks at the
// airport, whatever somebody built in San Fierro.
//
// Anything in every world that sits inside one of the four city boxes is put
// into world 0 instead. Freeroam keeps it; the round does not get it. Nothing
// outside those boxes is touched, because nothing outside them is ever seen
// from inside a round.
//
// Runtime only: no map file is edited, so undoing this is removing the call.

#define CNRC_DELAY          20000   // after the filterscripts have loaded

stock CnrClean_InACity(Float:x, Float:y)
{
    for(new c = 0; c < CNR_CITIES; c++)
    {
        // x max, x min, y max, y min -- the order the bounds are written in.
        if(x > gCnrBounds[c][0] || x < gCnrBounds[c][1]) continue;
        if(y > gCnrBounds[c][2] || y < gCnrBounds[c][3]) continue;

        return 1;
    }

    return 0;
}

forward CnrClean_Run();
public CnrClean_Run()
{
    new top = Streamer_GetUpperBound(STREAMER_TYPE_OBJECT);
    new moved = 0, looked = 0;
    new worlds[1];

    worlds[0] = 0;

    printf("[CNRCLEAN] walking %d objects...", top);

    for(new i = 0; i <= top; i++)
    {
        if(!IsValidDynamicObject(i)) continue;

        looked++;

        // "Every world" is a one-entry list holding -1. Anything with a longer
        // list, or a list holding a real world, already belongs somewhere on
        // purpose and is left alone.
        if(Streamer_GetArrayDataLength(STREAMER_TYPE_OBJECT, i, E_STREAMER_WORLD_ID) > 1) continue;
        if(!Streamer_IsInArrayData(STREAMER_TYPE_OBJECT, i, E_STREAMER_WORLD_ID, -1)) continue;

        new Float:x = Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_X);
        new Float:y = Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_Y);

        if(!CnrClean_InACity(x, y)) continue;

        Streamer_SetArrayData(STREAMER_TYPE_OBJECT, i, E_STREAMER_WORLD_ID, worlds, 1);
        moved++;
    }

    printf("[CNRCLEAN] %d of %d objects moved out of the CnR worlds into freeroam.", moved, looked);
    return 1;
}

