// =============================================================================
//              Taking away objects the server put on the map
// =============================================================================
// /clearhere deals with Rockstar's own buildings, which live in the client and
// can only be un-told once per connection. This is the other half: the objects
// the server itself creates -- filterscript maps, decorations, whatever was
// built years ago and is now in the way.
//
// Those the server does own, so they can be destroyed properly and at once,
// for everybody, with no reconnecting. What has to be remembered is which
// ones, because every restart builds them all again. So the list is kept by
// position and model, and re-applied after everything is created.
//
// It deliberately does not touch objects placed with /b -- those have /brem
// and a database row of their own, and taking them out from underneath that
// would leave the two disagreeing.

#define OW_MAX              200
#define OW_FILE             "objwipe.txt"
#define OW_STAFF_LEVEL      8

new Float:gOwAt[OW_MAX][3];
new gOwModel[OW_MAX];
new gOwN;

stock ObjWipe_Save()
{
    new File:f = fopen(OW_FILE, io_write), line[90];

    if(!f) return 0;

    for(new i = 0; i < gOwN; i++)
    {
        format(line, sizeof(line), "%d %f %f %f\r\n",
            gOwModel[i], gOwAt[i][0], gOwAt[i][1], gOwAt[i][2]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

// One object: the one standing at this spot with this model. Matched close, so
// a different object that happens to be nearby is left alone.
stock ObjWipe_One(model, Float:x, Float:y, Float:z)
{
    new top = Streamer_GetUpperBound(STREAMER_TYPE_OBJECT), hit = 0;

    for(new o = 0; o <= top; o++)
    {
        new Float:ox, Float:oy, Float:oz;

        if(!IsValidDynamicObject(o)) continue;
        if(Streamer_GetIntData(STREAMER_TYPE_OBJECT, o, E_STREAMER_MODEL_ID) != model) continue;

        GetDynamicObjectPos(o, ox, oy, oz);

        if(VectorSize(ox - x, oy - y, oz - z) > 0.5) continue;

        DestroyDynamicObject(o);
        hit++;
    }

    return hit;
}

// Everything on the list, once the maps have finished building.
stock ObjWipe_Apply()
{
    new gone = 0;

    for(new i = 0; i < gOwN; i++)
        gone += ObjWipe_One(gOwModel[i], gOwAt[i][0], gOwAt[i][1], gOwAt[i][2]);

    printf("[OBJWIPE] %d of %d remembered objects taken away again.", gone, gOwN);
    return gone;
}

stock ObjWipe_Load()
{
    new File:f = fopen(OW_FILE, io_read), line[90];

    gOwN = 0;

    if(f)
    {
        while(fread(f, line) && gOwN < OW_MAX)
        {
            new model;
            new Float:x, Float:y, Float:z;

            if(sscanf(line, "dfff", model, x, y, z)) continue;

            gOwModel[gOwN] = model;
            gOwAt[gOwN][0] = x, gOwAt[gOwN][1] = y, gOwAt[gOwN][2] = z;

            gOwN++;
        }
        fclose(f);
    }

    return gOwN;
}

stock NearbyObjects(playerid, Float:x, Float:y, Float:z, Float:range, items[], maxitems)
{
    new n = Streamer_GetNearbyItems(x, y, z, STREAMER_TYPE_OBJECT,
        items, maxitems, range, GetPlayerVirtualWorld(playerid));

    if(n > 0) return (n > maxitems) ? maxitems : n;

    // Nothing in this world alone -- try the ones built for all of them.
    n = Streamer_GetNearbyItems(x, y, z, STREAMER_TYPE_OBJECT, items, maxitems, range, -1);

    return (n > maxitems) ? maxitems : n;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

// The nearest one the server made. /bwhat first, if you want to know what it
// is before it goes.
CMD:delobj(playerid, params[])
{
    if(pAdmin[playerid] < OW_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gOwN >= OW_MAX) return Error(playerid, "That is as many as this remembers.");

    new Float:range;

    if(sscanf(params, "f", range)) range = 8.0;
    if(range < 1.0 || range > 60.0) return Error(playerid, "Somewhere between one metre and sixty.");

    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    new items[64], n = NearbyObjects(playerid, px, py, pz, range, items, sizeof(items));

    if(n <= 0) return Error(playerid, "Nothing of the server's within that far -- try /delobj 20.");

    new best = -1;
    new Float:bestd = 99999.0;

    for(new i = 0; i < n; i++)
    {
        new Float:ox, Float:oy, Float:oz;

        if(!IsValidDynamicObject(items[i])) continue;

        // Anything placed with /b belongs to that system, and it can take it
        // away itself with /brem.
        if(Build_SlotOfObject(items[i]) != -1) continue;

        GetDynamicObjectPos(items[i], ox, oy, oz);

        new Float:d = VectorSize(px - ox, py - oy, pz - oz);
        if(d >= bestd) continue;

        bestd = d;
        best = items[i];
    }

    if(best == -1) return Error(playerid, "Nothing near you that this should touch -- objects placed with /b have /brem.");

    new model = Streamer_GetIntData(STREAMER_TYPE_OBJECT, best, E_STREAMER_MODEL_ID);

    GetDynamicObjectPos(best, gOwAt[gOwN][0], gOwAt[gOwN][1], gOwAt[gOwN][2]);
    gOwModel[gOwN] = model;
    gOwN++;

    DestroyDynamicObject(best);
    ObjWipe_Save();

    new t[200];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Model "YELLOW_E"%d "WHITE_E"gone, %.1fm away. "GREY_E"It stays gone through restarts. "WHITE_E"/undelobj"GREY_E" brings it back.",
        model, bestd);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:delobjlist(playerid)
{
    if(pAdmin[playerid] < OW_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gOwN) return Error(playerid, "Nothing of the server's has been taken away.");

    new s[1400], row[110], Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"#\tModel\tWhere\tDistance\n");

    for(new i = 0; i < gOwN && i < 25; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d\t"YELLOW_E"%d\t"GREY_E"%.0f %.0f\t%.0fm\n",
            i + 1, gOwModel[i], gOwAt[i][0], gOwAt[i][1],
            VectorSize(px - gOwAt[i][0], py - gOwAt[i][1], pz - gOwAt[i][2]));

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Objects taken away", s, "Close", "");
}

// Forgets one, so the next restart builds it again. It cannot be put back on
// the spot -- the object is already destroyed -- which is what the message says.
CMD:undelobj(playerid, params[])
{
    if(pAdmin[playerid] < OW_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gOwN) return Error(playerid, "Nothing of the server's has been taken away.");

    new n;

    if(sscanf(params, "d", n)) n = gOwN;
    if(n < 1 || n > gOwN) return Error(playerid, "There is no entry with that number.");

    n--;
    gOwN--;

    if(n != gOwN)
    {
        gOwModel[n] = gOwModel[gOwN];
        for(new k = 0; k < 3; k++) gOwAt[n][k] = gOwAt[gOwN][k];
    }

    ObjWipe_Save();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"Forgotten. "GREY_E"It comes back the next time the server starts.");
}


// What map objects are standing near you, and where. Nothing is changed -- this
// is for naming a thing so it can be dealt with.
CMD:objhere(playerid, params[])
{
    if(pAdmin[playerid] < OW_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:r;

    if(sscanf(params, "F(8.0)", r)) r = 8.0;
    if(r < 1.0 || r > 60.0) return Error(playerid, "Between one metre and sixty.");

    new Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    new s[1400], row[140], found = 0;

    strcat(s, ""GREY_E"Model\tWhere\tTurned\tAway\n");

    for(new i = 0, top = Streamer_GetUpperBound(STREAMER_TYPE_OBJECT); i < top; i++)
    {
        new Float:x, Float:y, Float:z;

        if(!Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_X, x)) continue;

        Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_Y, y);
        Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_Z, z);

        new Float:d = VectorSize(px - x, py - y, pz - z);

        if(d > r) continue;

        new Float:rz;

        Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_R_Z, rz);

        format(row, sizeof(row), ""WHITE_E"%d\t"GREY_E"%.2f %.2f %.2f\t%.0f\t%.1fm\n",
            Streamer_GetIntData(STREAMER_TYPE_OBJECT, i, E_STREAMER_MODEL_ID), x, y, z, rz, d);

        if(strlen(s) < 1250) strcat(s, row);

        found++;

        printf("[OBJHERE] model %d at %.2f %.2f %.2f rz %.1f -- %.1fm from %s",
            Streamer_GetIntData(STREAMER_TYPE_OBJECT, i, E_STREAMER_MODEL_ID), x, y, z, rz, d, pName[playerid]);
    }

    if(!found) return Error(playerid, "Nothing of the server's within that far.");

    new title[90];

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Objects within %.0fm", r);

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS, title, s, "Close", "");
}


// Move the nearest map object a little. Nothing is saved by this -- the numbers
// it prints are meant to be written into the map, which is the only place a
// change to it lasts.
CMD:nudgeobj(playerid, params[])
{
    if(pAdmin[playerid] < OW_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new way[8]; new Float:how;

    if(sscanf(params, "s[8]f", way, how))
        return Usage(playerid, "/nudgeobj <left/right/fwd/back/up/turn> <amount>  -  metres, or degrees for turn");

    new Float:px, Float:py, Float:pz, Float:pa;

    GetPlayerPos(playerid, px, py, pz);
    GetPlayerFacingAngle(playerid, pa);

    // Right and left of where you are looking, not of the map.
    new Float:fx = -floatsin(pa, degrees), Float:fy = floatcos(pa, degrees);
    new Float:sx = floatcos(pa, degrees), Float:sy = floatsin(pa, degrees);

    new Float:dx, Float:dy, Float:dz, Float:drz;

    if(!strcmp(way, "right", true)) dx = sx * how, dy = sy * how;
    else if(!strcmp(way, "left", true)) dx = -sx * how, dy = -sy * how;
    else if(!strcmp(way, "fwd", true)) dx = fx * how, dy = fy * how;
    else if(!strcmp(way, "back", true)) dx = -fx * how, dy = -fy * how;
    else if(!strcmp(way, "up", true)) dz = how;
    else if(!strcmp(way, "turn", true)) drz = how;
    else return Usage(playerid, "/nudgeobj <left/right/fwd/back/up/turn> <amount>");

    new best = -1; new Float:bestd = 6.0;

    for(new i = 0, top = Streamer_GetUpperBound(STREAMER_TYPE_OBJECT); i < top; i++)
    {
        new Float:x, Float:y, Float:z;

        if(!Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_X, x)) continue;

        Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_Y, y);
        Streamer_GetFloatData(STREAMER_TYPE_OBJECT, i, E_STREAMER_Z, z);

        new Float:d = VectorSize(px - x, py - y, pz - z);

        if(d < bestd) bestd = d, best = i;
    }

    if(best == -1) return Error(playerid, "Nothing of the server\"s within six metres.");

    new Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz;

    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_X, x);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_Y, y);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_Z, z);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_R_X, rx);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_R_Y, ry);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_R_Z, rz);

    x += dx; y += dy; z += dz; rz += drz;

    while(rz < 0.0) rz += 360.0;
    while(rz >= 360.0) rz -= 360.0;

    Streamer_SetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_X, x);
    Streamer_SetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_Y, y);
    Streamer_SetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_Z, z);
    Streamer_SetFloatData(STREAMER_TYPE_OBJECT, best, E_STREAMER_R_Z, rz);

    new model = Streamer_GetIntData(STREAMER_TYPE_OBJECT, best, E_STREAMER_MODEL_ID);

    printf("[NUDGE] model %d now %.4f %.4f %.4f  rx %.1f ry %.1f rz %.4f",
        model, x, y, z, rx, ry, rz);

    new t[200];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%d "GREY_E"at "YELLOW_E"%.2f %.2f %.2f"GREY_E", turned "YELLOW_E"%.0f"GREY_E". Say when it sits right.",
        model, x, y, z, rz);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// -----------------------------------------------------------------------------
//                              /objwhy
// -----------------------------------------------------------------------------
// /objhere says what is near you. This says why you cannot see it.
//
// Kept rather than thrown away after the Chill Spot 1 hunt: every guess made
// from outside the server that evening was wrong, and three of them cost a
// build and a gmx each. Three seconds in game beats all of it.

CMD:objwhy(playerid, params[])
{
    #pragma unused params

    if(pAdmin[playerid] < OW_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:x, Float:y, Float:z, line[180];
    new wd = GetPlayerVirtualWorld(playerid), it = GetPlayerInterior(playerid);

    GetPlayerPos(playerid, x, y, z);

    format(line, sizeof(line), ""BLUE_E"OBJWHY: "GREY_E"world %d, interior %d, standing at %0.1f %0.1f %0.1f",
        wd, it, x, y, z);
    SendClientMessage(playerid, COLOR_GREY2, line);

    format(line, sizeof(line), ""BLUE_E"Streaming on for you: "GREY_E"%s   "BLUE_E"you see: "GREY_E"%d   "BLUE_E"server holds: "GREY_E"%d",
        (Streamer_IsToggleItemUpdate(playerid, STREAMER_TYPE_OBJECT)) ? ("yes") : ("NO -- THAT IS THE FAULT"),
        Streamer_CountVisibleItems(playerid, STREAMER_TYPE_OBJECT, 0),
        Streamer_CountItems(STREAMER_TYPE_OBJECT, 1));
    SendClientMessage(playerid, COLOR_GREY2, line);

    new top = Streamer_GetUpperBound(STREAMER_TYPE_OBJECT);
    new near = 0, mine = 0, drawn = 0;

    for(new o = 0; o < top; o++)
    {
        new Float:ox, Float:oy, Float:oz;

        if(!Streamer_GetFloatData(STREAMER_TYPE_OBJECT, o, E_STREAMER_X, ox)) continue;

        Streamer_GetFloatData(STREAMER_TYPE_OBJECT, o, E_STREAMER_Y, oy);
        Streamer_GetFloatData(STREAMER_TYPE_OBJECT, o, E_STREAMER_Z, oz);

        if(VectorSize(ox - x, oy - y, oz - z) > 100.0) continue;

        near++;

        // -1 in either field means everywhere, which is why both tests allow
        // it. An object recorded in one world is invisible in every other, and
        // that is the commonest reason a place looks empty.
        new ow = Streamer_GetIntData(STREAMER_TYPE_OBJECT, o, E_STREAMER_WORLD_ID);
        new oi = Streamer_GetIntData(STREAMER_TYPE_OBJECT, o, E_STREAMER_INTERIOR_ID);

        if((ow != wd && ow != -1) || (oi != it && oi != -1)) continue;

        mine++;

        if(Streamer_GetItemInternalID(playerid, STREAMER_TYPE_OBJECT, o) != INVALID_OBJECT_ID) drawn++;
    }

    format(line, sizeof(line), ""BLUE_E"Within 100m: "GREY_E"%d   "BLUE_E"in your world+interior: "GREY_E"%d   "BLUE_E"drawn for you: "GREY_E"%d",
        near, mine, drawn);
    SendClientMessage(playerid, COLOR_GREY2, line);

    if(!near)
        SendClientMessage(playerid, COLOR_GREY2, ""BLUE_E"OBJWHY: "GREY_E"Nothing here exists at all. They were never created.");
    else if(!mine)
        SendClientMessage(playerid, COLOR_GREY2, ""BLUE_E"OBJWHY: "GREY_E"They are here, in another world or interior. That is the fault.");
    else if(!drawn)
        SendClientMessage(playerid, COLOR_GREY2, ""BLUE_E"OBJWHY: "GREY_E"Yours to see, and none drawn -- the client is refusing them.");
    else
        SendClientMessage(playerid, COLOR_GREY2, ""BLUE_E"OBJWHY: "GREY_E"They are being sent to you. Whatever is wrong is not the streamer.");

    return 1;
}

