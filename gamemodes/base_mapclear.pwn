// =============================================================================
//                    Taking Rockstar's own buildings away
// =============================================================================
// The map San Andreas ships with lives in the client, not in the streamer, so
// the server cannot see it, cannot list it, and cannot tell you the model id of
// the wall you are standing in front of. The only handle SA-MP gives is
// RemoveBuildingForPlayer, and with a model of -1 it means "everything of
// Rockstar's within this far of this point".
//
// Which turns the whole problem into: where, and how far. Both of those are
// things you know while standing in front of the thing and nobody knows from
// anywhere else -- so they are set by standing there and saying so, and the
// list of spheres is kept in a file.
//
// One hard rule, and it comes from SA-MP rather than from here: the client can
// be told to forget a building but never to remember it. So a patch shows the
// moment it is made -- everyone in the game is told -- but undoing one only
// takes effect for whoever connects after it.
//
// The other thing worth knowing is that the sphere matches a building by the
// origin of its model, not by the wall you are looking at. For a large
// building that origin can be tens of metres away, which is why a small radius
// so often finds nothing. /clearmodel is the way out of that: name the model
// and the radius can be as wide as it needs to be without taking the road.

#define MC_MAX              40
#define MC_FILE             "mapclear.txt"
#define MC_STAFF_LEVEL      8

new Float:gMcAt[MC_MAX][4];         // x, y, z, radius
new gMcModel[MC_MAX];               // which model, or -1 for all of Rockstar's
new gMcN;

stock MapClear_Save()
{
    new File:f = fopen(MC_FILE, io_write), line[90];

    if(!f) return 0;

    for(new i = 0; i < gMcN; i++)
    {
        format(line, sizeof(line), "%f %f %f %f %d\r\n",
            gMcAt[i][0], gMcAt[i][1], gMcAt[i][2], gMcAt[i][3], gMcModel[i]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock MapClear_Load()
{
    new File:f = fopen(MC_FILE, io_read), line[90];

    gMcN = 0;

    if(f)
    {
        while(fread(f, line) && gMcN < MC_MAX)
        {
            new Float:x, Float:y, Float:z, Float:r, model;

            // The model is optional: every line written before it existed
            // means all of them, which is what -1 says.
            if(sscanf(line, "ffffD(-1)", x, y, z, r, model)) continue;

            gMcAt[gMcN][0] = x, gMcAt[gMcN][1] = y;
            gMcAt[gMcN][2] = z, gMcAt[gMcN][3] = r;
            gMcModel[gMcN] = model;

            gMcN++;
        }
        fclose(f);
    }

    printf("[MAPCLEAR] %d patches of the stock map taken out.", gMcN);
    return gMcN;
}

// Said once per connection, before the player has streamed anything in.
// Everyone who is already here, so a patch shows at once rather than at the
// next reconnect.
stock MapClear_Now(Float:x, Float:y, Float:z, Float:r, model = -1)
{
    for(new i = 0, j = GetPlayerPoolSize(); i <= j; i++)
    {
        if(!IsPlayerConnected(i)) continue;

        RemoveBuildingForPlayer(i, model, x, y, z, r);
    }
    return 1;
}

stock MapClear_OnConnect(playerid)
{
    for(new i = 0; i < gMcN; i++)
        RemoveBuildingForPlayer(playerid, gMcModel[i], gMcAt[i][0], gMcAt[i][1], gMcAt[i][2], gMcAt[i][3]);

    return 1;
}

// -----------------------------------------------------------------------------
//                                 commands
// -----------------------------------------------------------------------------

// Stand in front of what is in the way and say how far around you it should go.
CMD:clearhere(playerid, params[])
{
    if(pAdmin[playerid] < MC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gMcN >= MC_MAX) return Error(playerid, "That is as many patches as there is room for.");

    new Float:r;

    if(sscanf(params, "f", r)) r = 15.0;
    if(r < 1.0 || r > 100.0) return Error(playerid, "Somewhere between one metre and a hundred.");

    GetPlayerPos(playerid, gMcAt[gMcN][0], gMcAt[gMcN][1], gMcAt[gMcN][2]);
    gMcAt[gMcN][3] = r;
    gMcModel[gMcN] = -1;
    gMcN++;

    MapClear_Save();
    MapClear_Now(gMcAt[gMcN - 1][0], gMcAt[gMcN - 1][1], gMcAt[gMcN - 1][2], r);

    new t[240];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Patch "YELLOW_E"%d"WHITE_E", %.0fm around where you stand. "GREY_E"Nothing gone? The model's origin is further off than %.0fm -- try a wider one.",
        gMcN, r, r);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:clearlist(playerid)
{
    if(pAdmin[playerid] < MC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gMcN) return Error(playerid, "Nothing has been taken out of the stock map.");

    new s[1200], row[110], Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"#\tWhere\tHow far\tDistance\n");

    for(new i = 0; i < gMcN; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d\t"GREY_E"%.0f %.0f\t"WHITE_E"%.0fm\t"GREY_E"%.0fm\n",
            i + 1, gMcAt[i][0], gMcAt[i][1], gMcAt[i][3],
            VectorSize(px - gMcAt[i][0], py - gMcAt[i][1], pz - gMcAt[i][2]));

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Map patches", s, "Close", "");
}

// Took too much out -- the road went with it, or the ground. The building comes
// back for anyone who connects after this, which includes you once you rejoin.
CMD:clearundo(playerid, params[])
{
    if(pAdmin[playerid] < MC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gMcN) return Error(playerid, "Nothing has been taken out of the stock map.");

    new n;

    if(sscanf(params, "d", n)) n = gMcN;
    if(n < 1 || n > gMcN) return Error(playerid, "There is no patch with that number.");

    n--;
    gMcN--;

    if(n != gMcN)
        for(new k = 0; k < 4; k++) gMcAt[n][k] = gMcAt[gMcN][k];

    MapClear_Save();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That patch is gone. "GREY_E"Reconnect and the buildings are back.");
}

// Standing on the thing is not always where you want the sphere. This puts one
// wherever you say, which is how to keep it off the ground: pick a point up in
// the building rather than down at your feet.
CMD:clearat(playerid, params[])
{
    if(pAdmin[playerid] < MC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gMcN >= MC_MAX) return Error(playerid, "That is as many patches as there is room for.");

    new Float:x, Float:y, Float:z, Float:r;

    if(sscanf(params, "ffff", x, y, z, r))
        return Usage(playerid, "/clearat <x> <y> <z> <metres>");

    if(r < 1.0 || r > 100.0) return Error(playerid, "Somewhere between one metre and a hundred.");

    gMcAt[gMcN][0] = x, gMcAt[gMcN][1] = y, gMcAt[gMcN][2] = z, gMcAt[gMcN][3] = r;
    gMcModel[gMcN] = -1;
    gMcN++;

    MapClear_Save();
    MapClear_Now(x, y, z, r);

    new t[220];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Patch "YELLOW_E"%d"WHITE_E", %.0fm around %.0f %.0f %.0f.",
        gMcN, r, x, y, z);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// A wide sphere is only dangerous because it takes the road and the ground with
// the wall. Naming the model makes it safe: nothing else is touched, so the
// radius can be as generous as it needs to be to reach the model's origin.
//
// Kept in the same list as the rest, so /clearlist and /clearundo work on it.
CMD:clearmodel(playerid, params[])
{
    if(pAdmin[playerid] < MC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gMcN >= MC_MAX) return Error(playerid, "That is as many patches as there is room for.");

    new model, Float:r;

    if(sscanf(params, "dF(60.0)", model, r))
        return Usage(playerid, "/clearmodel <model> [metres, 60 by default]");

    if(model < 1) return Error(playerid, "That is not a model number.");
    if(r < 1.0 || r > 300.0) return Error(playerid, "Somewhere between one metre and three hundred.");

    GetPlayerPos(playerid, gMcAt[gMcN][0], gMcAt[gMcN][1], gMcAt[gMcN][2]);
    gMcAt[gMcN][3] = r;
    gMcModel[gMcN] = model;
    gMcN++;

    MapClear_Save();
    MapClear_Now(gMcAt[gMcN - 1][0], gMcAt[gMcN - 1][1], gMcAt[gMcN - 1][2], r, model);

    new t[220];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Patch "YELLOW_E"%d"WHITE_E": model "YELLOW_E"%d"WHITE_E" within %.0fm. "GREY_E"Only that model is touched.",
        gMcN, model, r);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// Clear a sphere out along the line you are looking, rather than around your
// feet. /clearaim 20 3 means "twenty metres ahead, three metres across".
CMD:clearaim(playerid, params[])
{
    if(pAdmin[playerid] < MC_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gMcN >= MC_MAX) return Error(playerid, "That is as many patches as there is room for.");

    new Float:far, Float:r;

    if(sscanf(params, "fF(4.0)", far, r))
        return Usage(playerid, "/clearaim <metres ahead> [radius, 4 by default]  -  aim at it first");

    if(far < 1.0 || far > 300.0) return Error(playerid, "Somewhere between one metre and three hundred ahead.");
    if(r < 1.0 || r > 100.0) return Error(playerid, "A radius between one metre and a hundred.");

    new Float:cx, Float:cy, Float:cz, Float:fx, Float:fy, Float:fz;

    GetPlayerCameraPos(playerid, cx, cy, cz);
    GetPlayerCameraFrontVector(playerid, fx, fy, fz);

    gMcAt[gMcN][0] = cx + fx * far;
    gMcAt[gMcN][1] = cy + fy * far;
    gMcAt[gMcN][2] = cz + fz * far;
    gMcAt[gMcN][3] = r;
    gMcModel[gMcN] = -1;
    gMcN++;

    MapClear_Save();
    MapClear_Now(gMcAt[gMcN - 1][0], gMcAt[gMcN - 1][1], gMcAt[gMcN - 1][2], r);

    new t[230];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Patch "YELLOW_E"%d"WHITE_E", %.0fm across at "YELLOW_E"%.0f %.0f %.0f"WHITE_E". "GREY_E"Nothing gone? Its model starts further off -- aim further or widen it.",
        gMcN, r, gMcAt[gMcN - 1][0], gMcAt[gMcN - 1][1], gMcAt[gMcN - 1][2]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
