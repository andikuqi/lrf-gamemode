// =============================================================================
//                    Garages and petrol pumps you drive onto
// =============================================================================
// A red ring on the ground at a mechanic or a pump. Drive onto it and the chat
// says which key to press; press it and a panel opens with what can be done to
// the car you are sitting in.
//
// Where the rings go is not written here. Somebody stands at the pump, says so,
// and it is kept in a file -- the same way the venues, the map patches and the
// two mechanic yards are placed.
//
// The key is H, which is KEY_SUBMISSION. That key already does something while
// driving -- it is the free nitro and the speed boost -- so the check here runs
// first and stops there when it has opened a panel, and otherwise lets the
// boost happen exactly as it did before.

#define SV_MAX              60
#define SV_FILE             "service.txt"
#define SV_STAFF_LEVEL      8
// The street a cops-and-robbers round runs in, the same one the arms and
// drug dens were moved to.
#define SV_WORLD            20

#define SV_CP_SIZE          3.5

#define SV_MECH             0
#define SV_FUEL             1

#define DIALOG_SERVICE      4700
#define DIALOG_REFUEL       4701

// Prices. Void set the two that matter -- bulletproof tyres at 450,000 and a
// full tank at 3,500. The other three are chosen here, small enough that
// repairing is never a decision and only the tyres are.
#define SV_PRICE_REPAIR     2500
#define SV_PRICE_ARMOUR     5000
#define SV_PRICE_NITRO      3500
#define SV_PRICE_TYRES      450000
#define SV_PRICE_FUEL       3500

// A repaired car is 1000. Armour takes it to 2000 -- twice the life -- and
// will not go on over a damaged one, because it would be paying to keep the
// dents.
#define SV_FULL             1000.0
#define SV_ARMOURED         2000.0

// How long the pump takes, counted down on screen.
#define SV_FUEL_SECONDS     5

// -----------------------------------------------------------------------------
//                                  petrol
// -----------------------------------------------------------------------------
// It burns while the car moves, not while the clock runs -- sitting at a
// roadblock or waiting in the base should not cost anything, and a tank that
// empties itself while you stand still only ever feels like a bug.
//
// The rate is set so that a tank is about thirty-five minutes of real driving.
// Ten to fifteen, which is what Void first asked for, works out at four to six
// visits to a pump every hour; that stops being tension and becomes an errand.
// Change SV_TANK_MINUTES and nothing else needs touching.
//
// Cops and Robbers only. In freeroam it would be a tax on standing around.

// Set with /fuelbar tank <minutes>. Thirty-five is the figure the design
// argument above lands on; one minute is what you want while testing it.
// Written above every ring, white, readable from the road. The second line is
// how you use it, so nobody has to be told twice.
#define SV_LABEL_MECH       "Vehicle Service"
#define SV_LABEL_FUEL       "Gas Station"

#define SV_LABEL_UP         1.2     // metres above the ring
#define SV_LABEL_RANGE      40.0    // far enough to read while driving in

new Text3D:gSvSign[SV_MAX];

new Float:gSvTank = 35.0;
#define SV_LOW_AT           20.0    // per cent; where the warning comes
#define SV_CNR              13      // InDM value for Cops and Robbers

// Per cent of a tank burned per second per km/h, so that a tank lasts the set
// number of minutes at 100 km/h.
stock Float:Sv_Burn() return 100.0 / (gSvTank * 60.0) / 100.0;

new Float:gSvFuel[MAX_VEHICLES];
new bool:gSvFuelSet[MAX_VEHICLES];
// The gauge is a stack of small boxes rather than one box that changes size,
// because a textdraw cannot be moved after it is made -- and a single box can
// only ever shrink towards its own top corner, which is the wrong way for a
// fuel gauge. Segments empty from the top, and an empty one is simply not
// shown, so what is left of the tank shows through to the game behind it.
// Right of the minimap with a gap, and small: the reference Void gave is the
// thin yellow strip beside the speedometer on another server, which is about a
// third the height of the map and a few pixels across. Only the yellow one --
// the white and red bars next to it there are health and armour, which this
// server already shows elsewhere.
//
// Square ends. A rounded textdraw does not exist, and the trick for faking one
// -- stepping the end segments in -- reads at this size as a bar broken into
// pieces rather than a rounded one. Straight is better than nearly round.
#define SV_BAR_SEGS         10
#define SV_BAR_FILE         "fuelbar.txt"

// x, the bottom edge, the width, and how tall one segment is. Ten segments, so
// the whole gauge is ten times the last number.
new Float:gSvBarCfg[4] = {145.0, 415.0, 2.5, 5.5};

// Frame thickness, set with /fuelbar edge. 0 means no frame.
// Nailed to zero: there is no frame any more. The code below still has the
// path for one, and putting it back is this number and four command branches.
new Float:gSvEdge = 0.0;

// How far the frame stands off the bar. A box carries padding of its own, so
// touching it exactly puts the black over the yellow -- this pushes it clear.
new Float:gSvGap = 1.5;

// The ends are set apart from the sides: a box's width is exact but its height
// is padded, so one number cannot give both the same thickness.
new Float:gSvEdgeY = 0.2;

// How solid the frame is, 0 to 255. The lines cannot be drawn thinner than a
// box will draw, so this is what is left: 255 is flat black, 100 is a shadow.
new gSvDark = 170;

new PlayerText:gSvBar[MAX_PLAYERS][SV_BAR_SEGS];
new PlayerText:gSvFrame[MAX_PLAYERS][4];    // left, right, top, bottom
new bool:gSvFrameUp[MAX_PLAYERS];           // whether those four exist
new bool:gSvBarUp[MAX_PLAYERS];
new gSvBarShown[MAX_PLAYERS];
new bool:gSvBarKill[MAX_PLAYERS];   // hidden, waiting to be destroyed
new bool:gSvBarOff;                 // /fuelbar off -- draws nothing at all

#define SV_ICON_MECH        27      // the spanner, as on a mod garage
#define SV_ICON_FUEL        55      // the blue car, as on Wang's
#define SV_ICON_RANGE       200.0

new Float:gSvAt[SV_MAX][3];
new gSvKind[SV_MAX];
new gSvCP[SV_MAX];
new gSvIcon[SV_MAX];
new gSvN;

// Per vehicle, and deliberately not saved: paid for once, gone when the car is.
new bool:gSvTyres[MAX_VEHICLES];

stock Service_Save()
{
    new File:f = fopen(SV_FILE, io_write), line[80];

    if(!f) return 0;

    for(new i = 0; i < gSvN; i++)
    {
        format(line, sizeof(line), "%f %f %f %d\r\n",
            gSvAt[i][0], gSvAt[i][1], gSvAt[i][2], gSvKind[i]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock Service_Rebuild()
{
    for(new i = 0; i < SV_MAX; i++)
    {
        if(gSvCP[i] != -1) { DestroyDynamicCP(gSvCP[i]); gSvCP[i] = -1; }
        if(gSvIcon[i] != -1) { DestroyDynamicMapIcon(gSvIcon[i]); gSvIcon[i] = -1; }

        if(gSvSign[i] != Text3D:-1)
        {
            DestroyDynamic3DTextLabel(gSvSign[i]);
            gSvSign[i] = Text3D:-1;
        }

        if(i >= gSvN) continue;

        // The round's street and nowhere else. These were world -1 -- every
        // world -- on the reasoning that a garage is a garage anywhere. But
        // fuel and repairs are a cops-and-robbers thing, so in freeroam they
        // were rings and map icons that did nothing for anybody standing on
        // them.
        gSvCP[i] = CreateDynamicCP(gSvAt[i][0], gSvAt[i][1], gSvAt[i][2],
            SV_CP_SIZE, SV_WORLD, -1, -1, 60.0);

        gSvIcon[i] = CreateDynamicMapIcon(gSvAt[i][0], gSvAt[i][1], gSvAt[i][2],
            (gSvKind[i] == SV_FUEL) ? (SV_ICON_FUEL) : (SV_ICON_MECH),
            0, SV_WORLD, -1, -1, SV_ICON_RANGE, MAPICON_LOCAL);

        // The same world as the ring, and never attached to anybody -- it
        // belongs to the place, not to whoever happens to be standing on it.
        gSvSign[i] = CreateDynamic3DTextLabel(
            (gSvKind[i] == SV_FUEL) ? (SV_LABEL_FUEL) : (SV_LABEL_MECH),
            0xFFFFFFFF,
            gSvAt[i][0], gSvAt[i][1], gSvAt[i][2] + SV_LABEL_UP,
            SV_LABEL_RANGE, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, SV_WORLD);
    }
    return 1;
}

stock Service_Load()
{
    new File:f = fopen(SV_FILE, io_read), line[80];

    for(new i = 0; i < SV_MAX; i++)
        gSvCP[i] = -1, gSvIcon[i] = -1, gSvSign[i] = Text3D:-1;

    gSvN = 0;

    if(f)
    {
        while(fread(f, line) && gSvN < SV_MAX)
        {
            new Float:x, Float:y, Float:z, kind;

            if(sscanf(line, "fffD(0)", x, y, z, kind)) continue;

            gSvAt[gSvN][0] = x, gSvAt[gSvN][1] = y, gSvAt[gSvN][2] = z;
            gSvKind[gSvN] = kind;

            gSvN++;
        }
        fclose(f);
    }

    Service_Rebuild();
    SvBar_Load();

    printf("[SERVICE] %d points. Gauge at %.0f %.0f, %.1f wide.",
        gSvN, gSvBarCfg[0], gSvBarCfg[1], gSvBarCfg[2]);
    return gSvN;
}

// Which point the player is standing in, or -1. Worked out from the position
// rather than remembered from the ring, so there is no state to go stale and no
// leave handler to get wrong.
stock Service_Under(playerid)
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    for(new i = 0; i < gSvN; i++)
    {
        if(VectorSize(x - gSvAt[i][0], y - gSvAt[i][1], z - gSvAt[i][2]) <= SV_CP_SIZE)
            return i;
    }
    return -1;
}

stock Service_OnCP(playerid, checkpointid)
{
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 0;

    for(new i = 0; i < gSvN; i++)
    {
        if(gSvCP[i] == -1 || checkpointid != gSvCP[i]) continue;

        // Once every few seconds at most -- driving on and off the ring was
        // printing it every time.
        if(GetTickCount() - GetPVarInt(playerid, "SvSaid") < 8000) return 1;

        SetPVarInt(playerid, "SvSaid", GetTickCount());

        if(gSvKind[i] == SV_FUEL)
            SendClientMessage(playerid, COLOR_GREY, ""RED_E">> Press "WHITE_E"H"RED_E" to Fuel your Vehicle");
        else
            SendClientMessage(playerid, COLOR_GREY, ""RED_E">> Press "WHITE_E"H"RED_E" to Service your Vehicle");

        return 1;
    }
    return 0;
}

stock Service_Panel(playerid, i)
{
    new s[420], t[110];

    // A pump sells petrol and nothing else.
    if(gSvKind[i] == SV_FUEL)
    {
        format(s, sizeof(s), ""WHITE_E"Refuel\t"GREEN_E"$%s\n", ToCurrency(SV_PRICE_FUEL));

        return ShowPlayerDialog(playerid, DIALOG_REFUEL, DIALOG_STYLE_TABLIST,
            ""ORANGE_E"server: "WHITE_E"Petrol", s, "Buy", "Close");
    }

    new vid = GetPlayerVehicleID(playerid);

    format(s, sizeof(s), ""WHITE_E"Repair vehicle\t"GREEN_E"$%s\n", ToCurrency(SV_PRICE_REPAIR));

    format(t, sizeof(t), ""WHITE_E"Add Armor\t"GREEN_E"$%s\n", ToCurrency(SV_PRICE_ARMOUR));
    strcat(s, t);

    format(t, sizeof(t), ""WHITE_E"Add Nitro\t"GREEN_E"$%s\n", ToCurrency(SV_PRICE_NITRO));
    strcat(s, t);

    if(gSvTyres[vid]) format(t, sizeof(t), ""GREY_E"Bulletproof Tires\t"GREY_E"already on this car\n");
    else format(t, sizeof(t), ""WHITE_E"Bulletproof Tires\t"GREEN_E"$%s\n", ToCurrency(SV_PRICE_TYRES));

    strcat(s, t);

    return ShowPlayerDialog(playerid, DIALOG_SERVICE, DIALOG_STYLE_TABLIST,
        ""ORANGE_E"server: "WHITE_E"Mechanic", s, "Buy", "Close");
}

// Runs before the gamemode's own H, and only takes the key when there is a
// panel to open.
stock Service_OnKey(playerid, newkeys)
{
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 0;

    new i = Service_Under(playerid);

    if(i == -1) return 0;

    // KEY_CROUCH is H in a vehicle, and everything this file does is done
    // from a vehicle.
    if(!(newkeys & (KEY_CTRL_BACK | KEY_SUBMISSION | KEY_CROUCH))) return 0;

    Service_Panel(playerid, i);
    return 1;
}

stock Service_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid != DIALOG_SERVICE && dialogid != DIALOG_REFUEL) return 0;
    if(!response) return 1;

    // Driven off while the panel was open.
    new i = Service_Under(playerid);

    if(i == -1 || GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
        return Error(playerid, "You have to be sitting in the car, on the ring.");

    new vid = GetPlayerVehicleID(playerid), cost, Float:hp;

    GetVehicleHealth(vid, hp);

    if(dialogid == DIALOG_REFUEL)
    {
        if(pCash[playerid] < SV_PRICE_FUEL)
            return Error(playerid, "You don't have enough money for a tank of petrol.");

        GivePlayerCash(playerid, -SV_PRICE_FUEL);

        gSvFuel[vid] = 100.0;
        gSvFuelSet[vid] = true;

        SetPVarInt(playerid, "SvFuelLeft", SV_FUEL_SECONDS);
        Service_FuelStep(playerid);
        return 1;
    }

    switch(listitem)
    {
        case 0: cost = SV_PRICE_REPAIR;
        case 1:
        {
            // Armour over a dented car would be paying to keep the dents.
            if(hp < SV_FULL)
                return GameTextForPlayer(playerid, "~r~REPAIR FIRST", 3000, 4);

            cost = SV_PRICE_ARMOUR;
        }
        case 2:
        {
            // Already fitted -- say so and take nothing.
            if(GetVehicleComponentInSlot(vid, CARMODTYPE_NITRO))
                return GameTextForPlayer(playerid, "~y~ALREADY BOUGHT", 3000, 4);

            cost = SV_PRICE_NITRO;
        }
        case 3:
        {
            if(gSvTyres[vid]) return GameTextForPlayer(playerid, "~y~ALREADY BOUGHT", 3000, 4);

            cost = SV_PRICE_TYRES;
        }
        default: return 1;
    }

    if(pCash[playerid] < cost)
    {
        new t[150];

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"That costs "GREEN_E"$%s"WHITE_E" and you have "GREEN_E"$%s"WHITE_E".",
            ToCurrency(cost), ToCurrency(pCash[playerid]));

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    GivePlayerCash(playerid, -cost);

    switch(listitem)
    {
        case 0:
        {
            RepairVehicle(vid);
            GameTextForPlayer(playerid, "~y~REPAIRED", 3000, 4);
        }
        case 1:
        {
            SetVehicleHealth(vid, SV_ARMOURED);
            GameTextForPlayer(playerid, "~y~ADDED ARMOR", 3000, 4);
        }
        case 2:
        {
            // 1010 is the ten-charge one, which is as much as the game has.
            AddVehicleComponent(vid, 1010);
            GameTextForPlayer(playerid, "~y~ADDED NITRO", 3000, 4);
        }
        case 3:
        {
            gSvTyres[vid] = true;
            GameTextForPlayer(playerid, "~y~ADDED BULLETPROOF TIRES", 3000, 4);
        }
    }
    return 1;
}

// The pump takes a few seconds, counted down where the player is looking.
forward Service_FuelStep(playerid);
public Service_FuelStep(playerid)
{
    new left = GetPVarInt(playerid, "SvFuelLeft"), t[40];

    if(left <= 0)
    {
        DeletePVar(playerid, "SvFuelLeft");
        return GameTextForPlayer(playerid, "~y~FULL TANK", 2000, 4);
    }

    format(t, sizeof(t), "~y~REFUELING~n~~w~%d", left);
    GameTextForPlayer(playerid, t, 1100, 4);

    SetPVarInt(playerid, "SvFuelLeft", left - 1);
    SetTimerEx("Service_FuelStep", 1000, false, "i", playerid);
    return 1;
}


// Paid for with the car, so it goes with the car -- blown up, respawned, or
// simply left behind and taken by somebody else.
stock Service_OnVehicleGone(vehicleid)
{
    gSvTyres[vehicleid] = false;

    // A car you have just been given is a car with a full tank.
    gSvFuel[vehicleid] = 100.0;
    gSvFuelSet[vehicleid] = true;
    return 1;
}

// Bulletproof tyres are not something SA-MP has, so they are put back as fast
// as they are shot out.
stock Service_OnDamage(vehicleid)
{
    if(!gSvTyres[vehicleid]) return 0;

    new panels, doors, lights, tyres;

    GetVehicleDamageStatus(vehicleid, panels, doors, lights, tyres);

    if(!tyres) return 0;

    UpdateVehicleDamageStatus(vehicleid, panels, doors, lights, 0);
    return 1;
}

// -----------------------------------------------------------------------------
//                          putting the rings down
// -----------------------------------------------------------------------------

CMD:addservice(playerid, params[])
{
    if(pAdmin[playerid] < SV_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gSvN >= SV_MAX) return Error(playerid, "That is as many service points as there is room for.");

    new what[8];

    if(sscanf(params, "s[8]", what)) return Usage(playerid, "/addservice mech | fuel");

    new kind = -1;

    if(!strcmp(what, "mech", true)) kind = SV_MECH;
    else if(!strcmp(what, "fuel", true)) kind = SV_FUEL;
    else return Usage(playerid, "/addservice mech | fuel");

    GetPlayerPos(playerid, gSvAt[gSvN][0], gSvAt[gSvN][1], gSvAt[gSvN][2]);
    gSvKind[gSvN] = kind;
    gSvN++;

    Service_Save();
    Service_Rebuild();

    new t[200];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s point "YELLOW_E"%d"WHITE_E" is where you stand. "GREY_E"Drive onto it and press H.",
        (kind == SV_FUEL) ? ("Petrol") : ("Mechanic"), gSvN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:services(playerid)
{
    if(pAdmin[playerid] < SV_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gSvN) return Error(playerid, "There are no service points yet. /addservice mech");

    new s[1400], row[110], Float:px, Float:py, Float:pz;

    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"#\tWhat\tWhere\tDistance\n");

    for(new i = 0; i < gSvN; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d\t"GREY_E"%s\t"WHITE_E"%.0f %.0f\t"GREY_E"%.0fm\n",
            i + 1, (gSvKind[i] == SV_FUEL) ? ("Petrol") : ("Mechanic"),
            gSvAt[i][0], gSvAt[i][1],
            VectorSize(px - gSvAt[i][0], py - gSvAt[i][1], pz - gSvAt[i][2]));

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Service points", s, "Close", "");
}

CMD:delservice(playerid, params[])
{
    if(pAdmin[playerid] < SV_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/delservice <number from /services>");
    if(n < 1 || n > gSvN) return Error(playerid, "There is no such service point.");

    n--;

    for(new i = n; i < gSvN - 1; i++)
    {
        gSvAt[i][0] = gSvAt[i + 1][0];
        gSvAt[i][1] = gSvAt[i + 1][1];
        gSvAt[i][2] = gSvAt[i + 1][2];
        gSvKind[i] = gSvKind[i + 1];
    }

    gSvN--;

    Service_Save();
    Service_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That point is gone.");
}


// -----------------------------------------------------------------------------
//                          the gauge beside the minimap
// -----------------------------------------------------------------------------
// A box of the dark the rest of the interface uses, and a yellow one inside it
// whose width is the fuel. Made once, the first time it is wanted.

stock Service_BarMake(playerid)
{
    if(gSvBarUp[playerid] || gSvBarKill[playerid]) return 0;

    for(new n = 0; n < SV_BAR_SEGS; n++)
    {
        // n = 0 is the bottom of the gauge.
        // No gap between segments: the lit part has to read as one bar, not
        // as a row of blocks.
        //
        // n + 1, because a box hangs downwards from its y: the bottom segment
        // has to start one segment above the bottom line to end on it.
        new Float:y = gSvBarCfg[1] - gSvBarCfg[3] * float(n + 1);

        gSvBar[playerid][n] = CreatePlayerTextDraw(playerid, gSvBarCfg[0], y, "_");

        PlayerTextDrawUseBox(playerid, gSvBar[playerid][n], 1);
        PlayerTextDrawTextSize(playerid, gSvBar[playerid][n], gSvBarCfg[0] + gSvBarCfg[2], 0.0);
        PlayerTextDrawLetterSize(playerid, gSvBar[playerid][n], 0.0, gSvBarCfg[3] / 10.0);
        PlayerTextDrawColor(playerid, gSvBar[playerid][n], 0x00000000);
    }

    // The frame: four thin black bars, nothing in between them.
    new Float:h = gSvBarCfg[3] * float(SV_BAR_SEGS);
    new Float:top = gSvBarCfg[1] - h;
    new Float:e = gSvEdge, Float:g = gSvGap;

    // The rectangle the frame runs around: the bar, pushed out by the gap.
    new Float:l = gSvBarCfg[0] - g, Float:r = gSvBarCfg[0] + gSvBarCfg[2] + g;
    new Float:t = top - g, Float:b = gSvBarCfg[1] + g;

    // Four hairlines round the edge and nothing in the middle, so the spent
    // part of the gauge shows the game through it.
    if(e <= 0.0)
    {
        gSvFrameUp[playerid] = false;

        gSvBarUp[playerid] = true;
        gSvBarShown[playerid] = -1;
        return 1;
    }

    // left, right. No overshoot: a box already draws wider and taller than it
    // is asked for, which is what closes the corners -- adding to it only put
    // ears on the top and bottom.
    Service_Edge(playerid, 0, l - e, t, e, b - t);
    Service_Edge(playerid, 1, r, t, e, b - t);

    // top, bottom -- run past the sides so the corners overlap rather than
    // meet, which is what was leaving them open
    Service_Edge(playerid, 2, l - e - e, t - gSvEdgeY, (r - l) + (e + e) * 2.0, gSvEdgeY);
    Service_Edge(playerid, 3, l - e - e, b, (r - l) + (e + e) * 2.0, gSvEdgeY);

    gSvFrameUp[playerid] = true;
    gSvBarUp[playerid] = true;
    gSvBarShown[playerid] = -1;
    return 1;
}

stock Service_Edge(playerid, n, Float:x, Float:y, Float:w, Float:h)
{
    gSvFrame[playerid][n] = CreatePlayerTextDraw(playerid, x, y, "_");

    PlayerTextDrawUseBox(playerid, gSvFrame[playerid][n], 1);
    PlayerTextDrawBoxColor(playerid, gSvFrame[playerid][n], gSvDark & 0xFF);
    PlayerTextDrawTextSize(playerid, gSvFrame[playerid][n], x + w, 0.0);
    PlayerTextDrawLetterSize(playerid, gSvFrame[playerid][n], 0.0, h / 10.0);
    PlayerTextDrawColor(playerid, gSvFrame[playerid][n], 0x00000000);
    return 1;
}

stock Service_BarShow(playerid, Float:pct)
{
    if(gSvBarOff) return Service_BarHide(playerid);

    Service_BarMake(playerid);

    // How many segments are still alight. Never quite nought while there is a
    // drop left, so the gauge does not read empty before it is.
    new lit = floatround(pct / (100.0 / SV_BAR_SEGS), floatround_ceil);

    if(lit > SV_BAR_SEGS) lit = SV_BAR_SEGS;
    if(lit < 0) lit = 0;

    // Nothing else to track: yellow below, red above, and where the two meet
    // is the reading.
    if(gSvBarShown[playerid] == lit) return 1;

    gSvBarShown[playerid] = lit;

    if(gSvFrameUp[playerid]) for(new n = 0; n < 4; n++) PlayerTextDrawShow(playerid, gSvFrame[playerid][n]);

    for(new n = 0; n < SV_BAR_SEGS; n++)
    {
        // Yellow for what is left in the tank, red for what has gone.
        PlayerTextDrawBoxColor(playerid, gSvBar[playerid][n],
            (n < lit) ? (0xFFDD00FF) : (0xCC1111FF));

        PlayerTextDrawShow(playerid, gSvBar[playerid][n]);
    }
    return 1;
}

stock Service_BarHide(playerid)
{
    if(!gSvBarUp[playerid]) return 0;

    if(gSvFrameUp[playerid]) for(new n = 0; n < 4; n++) PlayerTextDrawHide(playerid, gSvFrame[playerid][n]);

    for(new n = 0; n < SV_BAR_SEGS; n++)
        PlayerTextDrawHide(playerid, gSvBar[playerid][n]);

    gSvBarShown[playerid] = -1;
    return 1;
}

stock Service_OnDisconnect(playerid)
{
    if(!gSvBarUp[playerid]) return 0;

    if(gSvFrameUp[playerid]) for(new n = 0; n < 4; n++)
    {
        PlayerTextDrawHide(playerid, gSvFrame[playerid][n]);
        PlayerTextDrawDestroy(playerid, gSvFrame[playerid][n]);
    }

    for(new n = 0; n < SV_BAR_SEGS; n++)
    {
        PlayerTextDrawHide(playerid, gSvBar[playerid][n]);
        PlayerTextDrawDestroy(playerid, gSvBar[playerid][n]);
    }

    gSvBarUp[playerid] = false;
    return 1;
}

// Once a second: burn what was driven, draw the gauge, warn once when it gets
// low, and cut the engine when there is nothing left.
forward Service_FuelTick();
public Service_FuelTick()
{
    new Float:vx, Float:vy, Float:vz;

    foreach(new i : Player)
    {
        SvBar_Reap(i);

        new v = GetPlayerVehicleID(i);

        if(v < 1 || GetPlayerState(i) != PLAYER_STATE_DRIVER || InDM[i] != SV_CNR)
        {
            Service_BarHide(i);
            continue;
        }

        if(!gSvFuelSet[v]) { gSvFuel[v] = 100.0; gSvFuelSet[v] = true; }

        GetVehicleVelocity(v, vx, vy, vz);

        // The same conversion the speedometer uses.
        new Float:kmh = floatsqroot(vx * vx + vy * vy + vz * vz) * 180.0;

        if(kmh > 1.0)
        {
            gSvFuel[v] -= kmh * Sv_Burn();

            if(gSvFuel[v] < 0.0) gSvFuel[v] = 0.0;
        }

        Service_BarShow(i, gSvFuel[v]);

        if(gSvFuel[v] <= 0.0)
        {
            new engine, lights, alarm, doors, bonnet, boot, objective;

            GetVehicleParamsEx(v, engine, lights, alarm, doors, bonnet, boot, objective);

            if(engine == 1)
            {
                SetVehicleParamsEx(v, 0, lights, alarm, doors, bonnet, boot, objective);
                GameTextForPlayer(i, "~r~OUT OF FUEL", 4000, 4);
            }
            continue;
        }

        // Said once per tank, not once a second.
        if(gSvFuel[v] <= SV_LOW_AT)
        {
            if(GetPVarInt(i, "SvWarned") != v)
            {
                SetPVarInt(i, "SvWarned", v);
                GameTextForPlayer(i, "~r~LOW FUEL", 4000, 4);
                SendClientMessage(i, COLOR_GREY, ""RED_E">> "WHITE_E"You are running low in fuel.");

                // 1057 -- the same one a private message makes, so it is a
                // sound the players here already read as "look at the screen".
                PlayerPlaySound(i, 1057, 0.0, 0.0, 0.0);
            }
        }
        else if(GetPVarInt(i, "SvWarned") == v) DeletePVar(i, "SvWarned");
    }
    return 1;
}


// -----------------------------------------------------------------------------
//                          tuning the gauge in place
// -----------------------------------------------------------------------------

stock SvBar_Save()
{
    new File:f = fopen(SV_BAR_FILE, io_write), line[90];

    if(!f) return 0;

    format(line, sizeof(line), "%f %f %f %f %f %f %f %f %d\r\n",
        gSvBarCfg[0], gSvBarCfg[1], gSvBarCfg[2], gSvBarCfg[3], gSvTank, gSvEdge, gSvGap, gSvEdgeY, gSvDark);

    fwrite(f, line);
    fclose(f);
    return 1;
}

stock SvBar_Load()
{
    new File:f = fopen(SV_BAR_FILE, io_read), line[90];

    if(!f) return 0;

    // The tank is optional: a file written before it existed simply keeps the
    // thirty-five minutes it was set to in code.
    if(fread(f, line)) sscanf(line, "ffffF(35.0)F(0.5)F(1.5)F(0.4)D(170)", gSvBarCfg[0], gSvBarCfg[1], gSvBarCfg[2], gSvBarCfg[3], gSvTank, gSvEdge, gSvGap, gSvEdgeY, gSvDark);

    gSvEdge = 0.0;   // no frame, whatever an older file says
    if(gSvTank < 0.2) gSvTank = 0.2;

    fclose(f);
    return 1;
}

// Thrown away so the next tick builds it again with the new numbers.
stock SvBar_Redo(playerid)
{
    if(!gSvBarUp[playerid] || gSvBarKill[playerid]) return 0;

    // Hide now. The destroy waits a beat -- see SvBar_Reap.
    if(gSvFrameUp[playerid]) for(new n = 0; n < 4; n++) PlayerTextDrawHide(playerid, gSvFrame[playerid][n]);

    for(new n = 0; n < SV_BAR_SEGS; n++)
        PlayerTextDrawHide(playerid, gSvBar[playerid][n]);

    gSvBarKill[playerid] = true;
    gSvBarShown[playerid] = -1;
    return 1;
}

// A tick after the hide, which is long enough for the client to have stopped
// drawing them. Destroying them any sooner leaves the old gauge on the screen
// with nothing left that can hide it.
stock SvBar_Reap(playerid)
{
    if(!gSvBarKill[playerid]) return 0;

    if(gSvFrameUp[playerid]) for(new n = 0; n < 4; n++) PlayerTextDrawDestroy(playerid, gSvFrame[playerid][n]);

    for(new n = 0; n < SV_BAR_SEGS; n++)
        PlayerTextDrawDestroy(playerid, gSvBar[playerid][n]);

    gSvFrameUp[playerid] = false;
    gSvBarKill[playerid] = false;
    gSvBarUp[playerid] = false;
    return 1;
}

CMD:fuelbar(playerid, params[])
{
    if(pAdmin[playerid] < SV_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new what[8], Float:v, t[220];

    if(sscanf(params, "s[8]F(0.0)", what, v))
    {
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"x "YELLOW_E"%.1f"WHITE_E", bottom "YELLOW_E"%.1f"WHITE_E", width "YELLOW_E"%.1f"WHITE_E", segment "YELLOW_E"%.1f"WHITE_E" (x10 tall). "GREY_E"/fuelbar off | on | tank | x | y | w | h <number>",
            gSvBarCfg[0], gSvBarCfg[1], gSvBarCfg[2], gSvBarCfg[3]);

        return SendClientMessage(playerid, COLOR_GREY, t);
    }



    // The test that settles where a second gauge comes from.
    if(!strcmp(what, "off", true) || !strcmp(what, "on", true))
    {
        gSvBarOff = (what[1] == 'f' || what[1] == 'F');

        foreach(new i : Player) Service_BarHide(i);

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The gauge is %s. "GREY_E"Anything still on the screen is left over from a restart and cannot be reached from here -- a reconnect clears it.",
            gSvBarOff ? ("off") : ("on"));

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    if(!strcmp(what, "tank", true))
    {
        if(v < 0.2) return Error(playerid, "A tank has to last at least a fifth of a minute.");

        gSvTank = v;
        SvBar_Save();

        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"A tank is "YELLOW_E"%.1f"WHITE_E" minutes of driving now. "GREY_E"Refuel to start on a full one.", gSvTank);
        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    if(!strcmp(what, "x", true)) gSvBarCfg[0] = v;
    else if(!strcmp(what, "y", true)) gSvBarCfg[1] = v;
    else if(!strcmp(what, "w", true)) gSvBarCfg[2] = v;
    else if(!strcmp(what, "h", true)) gSvBarCfg[3] = v;
    else return Usage(playerid, "/fuelbar off | on | tank | x | y | w | h <number>");

    SvBar_Save();

    // Everybody's, so it is not just the admin who sees the new one.
    foreach(new i : Player) SvBar_Redo(i);

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"x "YELLOW_E"%.1f"WHITE_E", bottom "YELLOW_E"%.1f"WHITE_E", width "YELLOW_E"%.1f"WHITE_E", segment "YELLOW_E"%.1f"WHITE_E".",
        gSvBarCfg[0], gSvBarCfg[1], gSvBarCfg[2], gSvBarCfg[3]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}


// A gamemode restart forgets these, but the client does not: the old gauge goes
// on being drawn with nothing left that can hide it, and the new script builds
// another beside it. One per recompile, which is where the second one came
// from. So they are taken off the screen before the restart, while they still
// belong to somebody.
stock Service_OnGameModeExit()
{
    foreach(new i : Player)
    {
        if(!gSvBarUp[i]) continue;

        if(gSvFrameUp[i]) for(new n = 0; n < 4; n++) PlayerTextDrawHide(i, gSvFrame[i][n]);

        for(new n = 0; n < SV_BAR_SEGS; n++)
            PlayerTextDrawHide(i, gSvBar[i][n]);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                     what the server actually sees
// -----------------------------------------------------------------------------
// The fuel gauge and the health percentage both refuse to appear, and both are
// guarded by conditions that read correctly in the source. Rather than argue
// with the code, this prints every one of those conditions as the server has
// them at the moment it is asked.
//
// Read-only. It changes nothing and decides nothing.

CMD:svdebug(playerid)
{
    // Stripped to nothing but markers. The function entered last time and its
    // last line never ran, with no run-time error logged -- so it stops
    // somewhere in the middle for a reason the log has not shown yet. Each
    // line below prints before the statement after it, so whichever marker is
    // last in the log is the statement that killed it.
    printf("[SV] 1 entered, pAdmin=%d", pAdmin[playerid]);

    new v = GetPlayerVehicleID(playerid);

    printf("[SV] 2 vehicle=%d", v);

    new under = Service_Under(playerid);

    printf("[SV] 3 ring=%d", under);

    new t[220];

    format(t, sizeof(t), "state %d InDM %d need %d veh %d ring %d",
        GetPlayerState(playerid), InDM[playerid], SV_CNR, v, under);

    printf("[SV] 4 formatted: %s", t);

    SendClientMessage(playerid, COLOR_GREY, t);

    printf("[SV] 5 sent");

    printf("[SV] 6 baroff=%d barup=%d lit=%d", gSvBarOff ? 1 : 0, gSvBarUp[playerid] ? 1 : 0, gSvBarShown[playerid]);

    if(v >= 1) printf("[SV] 7 fuel=%.1f known=%d", gSvFuel[v], gSvFuelSet[v] ? 1 : 0);
    else printf("[SV] 7 on foot, no fuel to read");

    if(v >= 1) printf("[SV] 8 hplabel=%d shown=%d", (gVehHpLabel[v] != Text3D:0) ? 1 : 0, gVehHpShown[v]);
    else printf("[SV] 8 on foot, no label to read");

    printf("[SV] 9 world=%d interior=%d -- reached the end", GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));

    return 1;
}
