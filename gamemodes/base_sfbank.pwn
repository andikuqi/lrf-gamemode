// =============================================================================
//                    The way in and out of the San Fierro bank
// =============================================================================
// The seven bank doors all led into the same stock GTA room. The one in Queens
// now leads somewhere built for it instead -- the objects live in the sfbank
// filterscript, in virtual world 700, and everything a player actually touches
// lives here: where they land, where they walk out, and where the teller is.
//
// None of those three is guessed. They are set from inside the game, standing
// on the spot, and written to a file so a restart does not lose them.

#define SFB_WORLD           700
#define SFB_FILE            "sfbank.cfg"
#define SFB_DELFILE         "sfbank_del.txt"
#define SFB_DEL_MAX         60      // pieces that can be taken out of the room
#define SFB_DEL_REACH       7.0     // metres; arm's length plus a step
#define SFB_STAFF_LEVEL     8

#define GD_SHOP_DIALOG      8892
#define DD_SHOP_DIALOG      8893

#define DD_PACKET_PRICE     2500    // one packet, to the dealer
#define DD_PACKET_MAX       500     // as much as anybody may carry
#define SFB_EXIT_MODEL      1318    // the yellow arrow, same as the houses
#define B2_WORLD            701     // the Los Santos branch
// The street the doors stand in. Cops and robbers runs in world 20, and
// that is the only place an arms den or a drug den means anything -- so
// the doors, their blips and their signs live there and nowhere else.
// They were world -1 while the cities were being built, so that whoever
// was placing them could see them.
#define SFB_STREET_WORLD    20

#define GD_WORLD            702     // the arms dealers, under the map
#define XB_MAX              10      // banks added from inside the game
#define DEN_MAX             8       // ways into the two dens, across all cities

// What the sign over each of those doors says.
#define SFB_GUNS_SIGN       "Guns Factory"
#define SFB_DRUGS_SIGN      "Drugs Factory"
#define SFB_SELL_SIGN       "Sell Drug to Factory"
#define DEN_FILE            "den_doors.txt"
#define XB_FILE             "banks_extra.txt"
#define DD_WORLD            703     // the dealers

// Back onto the pavement in Queens, where the door is.
#define SFB_OUT_X           -1553.1549
#define SFB_OUT_Y           1168.3955
#define SFB_OUT_Z           7.1875
#define SFB_OUT_A           90.9583

new Float:gSfbSpawn[4] = {1370.8, -23.3, 1000.9, 0.0};
new Float:gSfbExit[3]  = {0.0, 0.0, 0.0};
new Float:gSfbTeller[3] = {0.0, 0.0, 0.0};

new Float:gSfbDel[SFB_DEL_MAX][3];  // what was taken out, by position
new gSfbDelN;

new gSfbExitCP = -1;             // now a pickup: the yellow exit arrow
new gSfbTellerCP = -1;
new gSfbRobCP = -1;

new Float:gSfbRob[3] = {0.0, 0.0, 0.0};

// The corner bank in Los Santos is a building on the street, not a room of its
// own, so its two spots live in the ordinary world alongside everybody else.
new Float:gCbTeller[3] = {0.0, 0.0, 0.0};
new Float:gCbRob[3] = {0.0, 0.0, 0.0};

new gCbTellerCP = -1;
new gCbRobCP = -1;

new Float:gB2Spawn[4] = {1104.2, 1056.7, -20.0, 0.0};
new Float:gB2Exit[3] = {0.0, 0.0, 0.0};
new Float:gB2Teller[3] = {0.0, 0.0, 0.0};
new Float:gB2Rob[3] = {0.0, 0.0, 0.0};

new gB2ExitPU = -1;
new gB2TellerCP = -1;
new gB2RobCP = -1;

#define B2_GATE_MAX         4       // the gate, and whatever is bolted to it
#define B2_GATE_FILE        "sfbank_gate.txt"
#define B2_GATE_SWING       90.0    // a quarter turn, like a door
#define B2_GATE_SPEED       1.1     // slow enough to watch it swing
#define B2_GATE_STEPS       6       // short moves round the arc, not one chord
#define B2_GATE_STEP_MS     110
#define B2_GATE_HOLD        4000    // milliseconds it stays open

new Float:gB2Gate[3] = {0.0, 0.0, 0.0};     // kept for the older saved file

new Float:gB2GateAt[B2_GATE_MAX][3];        // where each piece stands
new Float:gB2GateRot[B2_GATE_MAX][3];       // and which way it faces, shut
new gB2GateN;
new bool:gB2GateOpen;

new Float:gB2Hinge[2];              // the point it turns about, when one is set
new bool:gB2HingeSet;

new Float:gB2OpenAt[3];             // where it stands when open, if it slides
new bool:gB2SlideSet;

new Float:gB2Width = 2.0;           // how wide the gate is, so its edge is found
new gB2Edge = 0;                    // which of the four edges it hangs from
new gB2Dir = 1;                     // and which way round it swings

new Text3D:gB2GateSign = Text3D:INVALID_3DTEXT_ID;

new Float:gGdDoor[3] = {0.0, 0.0, 0.0};      // out in the city
new Float:gGdSpawn[4] = {-721.9, 1452.6, -94.1, 0.0};
new Float:gGdExit[3] = {0.0, 0.0, 0.0};

new gGdDoorCP = -1;
new gGdIcon = -1;
new Text3D:gGdLbl = Text3D:INVALID_3DTEXT_ID;

// Which blip each den puts on the radar. Set with /denicon, kept in the file.
// 19 is the skull the game uses for an enemy attack; 26 is the other gun.
new gGdIconId = 26;
new gGdExitPU = -1;

new Float:gDenDoor[DEN_MAX][3];
new gDenKind[DEN_MAX];              // 0 the arms place, 1 the dealers
new gDenPU[DEN_MAX];
new Text3D:gDenLbl[DEN_MAX];
new gDenIcon[DEN_MAX];
new gDenN;

new Float:gXBank[XB_MAX][3];
new gXBankCP[XB_MAX];
new gXBankIcon[XB_MAX];
new Text3D:gXBankLbl[XB_MAX];
new gXBankRoom[XB_MAX];             // 0 the shared room, 1 the one with the vault
new gXBankN;

new Float:gGdShop[3] = {0.0, 0.0, 0.0};
new Float:gDdShop[3] = {0.0, 0.0, 0.0};

// Where the factory buys back. The label over it is what tells the two
// counters apart from across the room.
new Float:gDdSell[3] = {0.0, 0.0, 0.0};

new gGdShopCP = -1;
new gDdShopCP = -1;
new gDdSellCP = -1;
new gDdSellIcon = -1;
new Text3D:gDdSellLbl = Text3D:INVALID_3DTEXT_ID;

#define SFB_SELL_ICON       0            // the plain square
#define SFB_SELL_COLOUR     0xFFFF00FF   // yellow, so it is not a door

new Float:gDdDoor[3] = {0.0, 0.0, 0.0};
new Float:gDdSpawn[4] = {1540.4, 97.3, -3.9, 0.0};
new Float:gDdExit[3] = {0.0, 0.0, 0.0};

new gDdDoorCP = -1;
new gDdIcon = -1;
new Text3D:gDdLbl = Text3D:INVALID_3DTEXT_ID;
new gDdIconId = 19;
new gDdExitPU = -1;

new Float:gCbSign[3] = {0.0, 0.0, 0.0};
new Text3D:gCbSignLabel = Text3D:INVALID_3DTEXT_ID;

// A robbery ring is drawn for the people it means something to, and for nobody
// else. Called whenever the rings are rebuilt or somebody walks in on them.
// True when the player is standing in one of the two rooms, whichever world
// they happen to have set. Each room is far from everything else, so a box
// round it is all the test that is needed.
stock bool:SFB_InRoom(playerid, world)
{
    if(GetPlayerVirtualWorld(playerid) == world) return true;

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    if(world == SFB_WORLD)
        return (x > 1330.0 && x < 1450.0 && y > -70.0 && y < 5.0 && z > 990.0 && z < 1020.0);

    if(world == GD_WORLD)
        return (x > -745.0 && x < -700.0 && y > 1430.0 && y < 1480.0 && z > -100.0 && z < -75.0);

    if(world == DD_WORLD)
        return (x > 1515.0 && x < 1575.0 && y > 70.0 && y < 126.0 && z > -12.0 && z < 15.0);

    return (x > 1085.0 && x < 1125.0 && y > 1030.0 && y < 1082.0 && z > -32.0 && z < -4.0);
}

stock SFB_ShowRobTo(playerid)
{
    new bool:cnr = (InDM[playerid] == 13);

    if(gSfbRobCP != -1) Streamer_ToggleItem(playerid, STREAMER_TYPE_CP, gSfbRobCP, cnr);
    if(gCbRobCP != -1) Streamer_ToggleItem(playerid, STREAMER_TYPE_CP, gCbRobCP, cnr);
    if(gB2RobCP != -1) Streamer_ToggleItem(playerid, STREAMER_TYPE_CP, gB2RobCP, cnr);
    return 1;
}

// -----------------------------------------------------------------------------

stock B2_GateSave()
{
    new File:f = fopen(B2_GATE_FILE, io_write), line[140];

    if(!f) return 0;

    if(gB2HingeSet)
    {
        format(line, sizeof(line), "hinge %f %f\r\n", gB2Hinge[0], gB2Hinge[1]);
        fwrite(f, line);
    }

    if(gB2SlideSet)
    {
        format(line, sizeof(line), "slide %f %f %f\r\n", gB2OpenAt[0], gB2OpenAt[1], gB2OpenAt[2]);
        fwrite(f, line);
    }

    format(line, sizeof(line), "swing %d %d %f\r\n", gB2Edge, gB2Dir, gB2Width);
    fwrite(f, line);

    for(new i = 0; i < gB2GateN; i++)
    {
        format(line, sizeof(line), "%f %f %f %f %f %f\r\n",
            gB2GateAt[i][0], gB2GateAt[i][1], gB2GateAt[i][2],
            gB2GateRot[i][0], gB2GateRot[i][1], gB2GateRot[i][2]);
        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock B2_GateLoad()
{
    new File:f = fopen(B2_GATE_FILE, io_read), line[140];

    gB2GateN = 0;
    gB2HingeSet = false;
    gB2SlideSet = false;
    if(!f) return 0;

    while(fread(f, line) && gB2GateN < B2_GATE_MAX)
    {
        new tag[8];

        new e, d;
        new Float:w;

        if(!sscanf(line, "s[8]ddf", tag, e, d, w) && !strcmp(tag, "swing", true))
        {
            gB2Edge = e;
            gB2Dir = d;
            gB2Width = w;
            continue;
        }

        new Float:a1, Float:a2, Float:a3;

        if(!sscanf(line, "s[8]fff", tag, a1, a2, a3) && !strcmp(tag, "slide", true))
        {
            gB2OpenAt[0] = a1, gB2OpenAt[1] = a2, gB2OpenAt[2] = a3;
            gB2SlideSet = true;
            continue;
        }

        if(!sscanf(line, "s[8]ff", tag, a1, a2) && !strcmp(tag, "hinge", true))
        {
            gB2Hinge[0] = a1, gB2Hinge[1] = a2;
            gB2HingeSet = true;
            continue;
        }

        if(sscanf(line, "ffffff",
            gB2GateAt[gB2GateN][0], gB2GateAt[gB2GateN][1], gB2GateAt[gB2GateN][2],
            gB2GateRot[gB2GateN][0], gB2GateRot[gB2GateN][1], gB2GateRot[gB2GateN][2]))
            continue;

        gB2GateN++;
    }

    fclose(f);
    return gB2GateN;
}

// Green, over the gate, in the branch only.
stock B2_GateSign()
{
    if(gB2GateSign != Text3D:INVALID_3DTEXT_ID)
    {
        DestroyDynamic3DTextLabel(gB2GateSign);
        gB2GateSign = Text3D:INVALID_3DTEXT_ID;
    }

    if(!gB2GateN) return 0;

    gB2GateSign = CreateDynamic3DTextLabel(""WHITE_E"Type {32CD32}/open", -1,
        gB2GateAt[0][0], gB2GateAt[0][1], gB2GateAt[0][2] + 0.4, 12.0,
        .testlos = 0, .worldid = B2_WORLD);
    return 1;
}

stock SFB_DelSave()
{
    new File:f = fopen(SFB_DELFILE, io_write), line[80];

    if(!f) return 0;

    for(new i = 0; i < gSfbDelN; i++)
    {
        format(line, sizeof(line), "%f %f %f\r\n", gSfbDel[i][0], gSfbDel[i][1], gSfbDel[i][2]);
        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock SFB_DelLoad()
{
    new File:f = fopen(SFB_DELFILE, io_read), line[80];

    gSfbDelN = 0;
    if(!f) return 0;

    while(fread(f, line) && gSfbDelN < SFB_DEL_MAX)
    {
        if(sscanf(line, "fff", gSfbDel[gSfbDelN][0], gSfbDel[gSfbDelN][1], gSfbDel[gSfbDelN][2]))
            continue;

        gSfbDelN++;
    }

    fclose(f);
    return gSfbDelN;
}

// Walks every object the streamer knows about, keeps the ones standing in this
// room, and answers with the one nearest a point. -1 when nothing is close.
stock SFB_NearestObject(Float:px, Float:py, Float:pz, Float:range, world = SFB_WORLD)
{
    new best = -1, Float:bestd = range;
    new Float:x, Float:y, Float:z;

    new top = Streamer_GetUpperBound(STREAMER_TYPE_OBJECT);

    for(new id = 1; id < top; id++)
    {
        if(!IsValidDynamicObject(id)) continue;
        if(Streamer_GetIntData(STREAMER_TYPE_OBJECT, id, E_STREAMER_WORLD_ID) != world) continue;

        Streamer_GetItemPos(STREAMER_TYPE_OBJECT, id, x, y, z);

        new Float:d = VectorSize(px - x, py - y, pz - z);
        if(d >= bestd) continue;

        bestd = d;
        best = id;
    }
    return best;
}

// The room is rebuilt from the filterscript on every load, so everything that
// was taken out has to be taken out again.
forward SFB_Purge();
public SFB_Purge()
{
    new gone = 0;

    for(new i = 0; i < gSfbDelN; i++)
    {
        new id = SFB_NearestObject(gSfbDel[i][0], gSfbDel[i][1], gSfbDel[i][2], 0.4, SFB_WORLD);
        if(id == -1) id = SFB_NearestObject(gSfbDel[i][0], gSfbDel[i][1], gSfbDel[i][2], 0.4, B2_WORLD);
        if(id == -1) continue;

        DestroyDynamicObject(id);
        gone++;
    }

    if(gone) printf("[SFBANK] %d of %d removed pieces taken out again.", gone, gSfbDelN);
    return 1;
}

stock SFB_Save()
{
    new File:f = fopen(SFB_FILE, io_write), line[160];

    if(!f) return 0;

    format(line, sizeof(line), "spawn %f %f %f %f\r\n",
        gSfbSpawn[0], gSfbSpawn[1], gSfbSpawn[2], gSfbSpawn[3]);
    fwrite(f, line);

    format(line, sizeof(line), "exit %f %f %f\r\n", gSfbExit[0], gSfbExit[1], gSfbExit[2]);
    fwrite(f, line);

    format(line, sizeof(line), "teller %f %f %f\r\n", gSfbTeller[0], gSfbTeller[1], gSfbTeller[2]);
    fwrite(f, line);

    format(line, sizeof(line), "rob %f %f %f\r\n", gSfbRob[0], gSfbRob[1], gSfbRob[2]);
    fwrite(f, line);

    format(line, sizeof(line), "cbteller %f %f %f\r\n", gCbTeller[0], gCbTeller[1], gCbTeller[2]);
    fwrite(f, line);

    format(line, sizeof(line), "cbrob %f %f %f\r\n", gCbRob[0], gCbRob[1], gCbRob[2]);
    fwrite(f, line);

    format(line, sizeof(line), "cbsign %f %f %f\r\n", gCbSign[0], gCbSign[1], gCbSign[2]);
    fwrite(f, line);

    format(line, sizeof(line), "b2spawn %f %f %f %f\r\n", gB2Spawn[0], gB2Spawn[1], gB2Spawn[2], gB2Spawn[3]);
    fwrite(f, line);

    format(line, sizeof(line), "b2exit %f %f %f\r\n", gB2Exit[0], gB2Exit[1], gB2Exit[2]);
    fwrite(f, line);

    format(line, sizeof(line), "b2teller %f %f %f\r\n", gB2Teller[0], gB2Teller[1], gB2Teller[2]);
    fwrite(f, line);

    format(line, sizeof(line), "b2rob %f %f %f\r\n", gB2Rob[0], gB2Rob[1], gB2Rob[2]);
    fwrite(f, line);

    format(line, sizeof(line), "b2gate %f %f %f\r\n", gB2Gate[0], gB2Gate[1], gB2Gate[2]);
    fwrite(f, line);

    format(line, sizeof(line), "gddoor %f %f %f\r\n", gGdDoor[0], gGdDoor[1], gGdDoor[2]);
    fwrite(f, line);

    format(line, sizeof(line), "denicons %f %f 0.0\r\n", float(gGdIconId), float(gDdIconId));
    fwrite(f, line);

    format(line, sizeof(line), "gdspawn %f %f %f %f\r\n", gGdSpawn[0], gGdSpawn[1], gGdSpawn[2], gGdSpawn[3]);
    fwrite(f, line);

    format(line, sizeof(line), "gdexit %f %f %f\r\n", gGdExit[0], gGdExit[1], gGdExit[2]);
    fwrite(f, line);

    format(line, sizeof(line), "dddoor %f %f %f\r\n", gDdDoor[0], gDdDoor[1], gDdDoor[2]);
    fwrite(f, line);

    format(line, sizeof(line), "ddspawn %f %f %f %f\r\n", gDdSpawn[0], gDdSpawn[1], gDdSpawn[2], gDdSpawn[3]);
    fwrite(f, line);

    format(line, sizeof(line), "ddexit %f %f %f\r\n", gDdExit[0], gDdExit[1], gDdExit[2]);
    fwrite(f, line);

    format(line, sizeof(line), "gdshop %f %f %f\r\n", gGdShop[0], gGdShop[1], gGdShop[2]);
    fwrite(f, line);

    format(line, sizeof(line), "ddshop %f %f %f\r\n", gDdShop[0], gDdShop[1], gDdShop[2]);
    fwrite(f, line);

    format(line, sizeof(line), "ddsell %f %f %f\r\n", gDdSell[0], gDdSell[1], gDdSell[2]);
    fwrite(f, line);

    fclose(f);
    return 1;
}

// The two checkpoints are torn down and put back whenever one of them moves,
// which is rare enough that doing it the simple way costs nothing.
stock SFB_Rebuild()
{
    if(gSfbExitCP != -1) { DestroyDynamicPickup(gSfbExitCP); gSfbExitCP = -1; }
    if(gSfbTellerCP != -1) { DestroyDynamicCP(gSfbTellerCP); gSfbTellerCP = -1; }
    if(gSfbRobCP != -1) { DestroyDynamicCP(gSfbRobCP); gSfbRobCP = -1; }

    // The same arrow that stands inside every house on the server.
    if(gSfbExit[2] != 0.0)
        gSfbExitCP = CreateDynamicPickup(SFB_EXIT_MODEL, 1,
            gSfbExit[0], gSfbExit[1], gSfbExit[2], SFB_WORLD, -1, -1, 20.0);

    if(gSfbTeller[2] != 0.0)
        gSfbTellerCP = CreateDynamicCP(gSfbTeller[0], gSfbTeller[1], gSfbTeller[2],
            1.4, SFB_WORLD, -1, -1, 40.0);

    if(gSfbRob[2] != 0.0)
        gSfbRobCP = CreateDynamicCP(gSfbRob[0], gSfbRob[1], gSfbRob[2],
            1.6, SFB_WORLD, -1, -1, 40.0);

    if(gCbTellerCP != -1) { DestroyDynamicCP(gCbTellerCP); gCbTellerCP = -1; }
    if(gCbRobCP != -1) { DestroyDynamicCP(gCbRobCP); gCbRobCP = -1; }

    if(gCbTeller[2] != 0.0)
        gCbTellerCP = CreateDynamicCP(gCbTeller[0], gCbTeller[1], gCbTeller[2],
            1.4, -1, -1, -1, 40.0);

    if(gCbRob[2] != 0.0)
        gCbRobCP = CreateDynamicCP(gCbRob[0], gCbRob[1], gCbRob[2],
            1.6, -1, -1, -1, 40.0);

    if(gB2ExitPU != -1) { DestroyDynamicPickup(gB2ExitPU); gB2ExitPU = -1; }
    if(gB2TellerCP != -1) { DestroyDynamicCP(gB2TellerCP); gB2TellerCP = -1; }
    if(gB2RobCP != -1) { DestroyDynamicCP(gB2RobCP); gB2RobCP = -1; }

    if(gB2Exit[2] != 0.0)
        gB2ExitPU = CreateDynamicPickup(SFB_EXIT_MODEL, 1,
            gB2Exit[0], gB2Exit[1], gB2Exit[2], B2_WORLD, -1, -1, 20.0);

    if(gB2Teller[2] != 0.0)
        gB2TellerCP = CreateDynamicCP(gB2Teller[0], gB2Teller[1], gB2Teller[2],
            1.4, B2_WORLD, -1, -1, 40.0);

    if(gB2Rob[2] != 0.0)
        gB2RobCP = CreateDynamicCP(gB2Rob[0], gB2Rob[1], gB2Rob[2],
            1.6, B2_WORLD, -1, -1, 40.0);

    if(gGdDoorCP != -1) { DestroyDynamicPickup(gGdDoorCP); gGdDoorCP = -1; }
    if(gGdIcon != -1) { DestroyDynamicMapIcon(gGdIcon); gGdIcon = -1; }

    if(gGdLbl != Text3D:INVALID_3DTEXT_ID)
    {
        DestroyDynamic3DTextLabel(gGdLbl);
        gGdLbl = Text3D:INVALID_3DTEXT_ID;
    }
    if(gGdExitPU != -1) { DestroyDynamicPickup(gGdExitPU); gGdExitPU = -1; }

    // Drawn in every world. The side that deals arms only exists in Cops and
    // Robbers, so the door used to be drawn there and nowhere else -- but that
    // makes it invisible to whoever is laying the city out around it.
    if(gGdDoor[2] != 0.0)
    {
        gGdDoorCP = CreateDynamicPickup(19607, 1, gGdDoor[0], gGdDoor[1], gGdDoor[2],
            SFB_STREET_WORLD, -1, -1, 40.0);

        if(gGdIconId > 0)
            gGdIcon = CreateDynamicMapIcon(gGdDoor[0], gGdDoor[1], gGdDoor[2],
                gGdIconId, 0, SFB_STREET_WORLD, -1, -1, 400.0, MAPICON_GLOBAL);

        gGdLbl = CreateDynamic3DTextLabel(SFB_GUNS_SIGN, 0xFFFFFFFF,
            gGdDoor[0], gGdDoor[1], gGdDoor[2] + 1.0, 16.0,
            INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, SFB_STREET_WORLD);
    }

    if(gGdExit[2] != 0.0)
        gGdExitPU = CreateDynamicPickup(SFB_EXIT_MODEL, 1,
            gGdExit[0], gGdExit[1], gGdExit[2], GD_WORLD, -1, -1, 20.0);

    if(gDdDoorCP != -1) { DestroyDynamicPickup(gDdDoorCP); gDdDoorCP = -1; }
    if(gDdIcon != -1) { DestroyDynamicMapIcon(gDdIcon); gDdIcon = -1; }

    if(gDdLbl != Text3D:INVALID_3DTEXT_ID)
    {
        DestroyDynamic3DTextLabel(gDdLbl);
        gDdLbl = Text3D:INVALID_3DTEXT_ID;
    }
    if(gDdExitPU != -1) { DestroyDynamicPickup(gDdExitPU); gDdExitPU = -1; }

    if(gDdDoor[2] != 0.0)
    {
        gDdDoorCP = CreateDynamicPickup(19607, 1, gDdDoor[0], gDdDoor[1], gDdDoor[2],
            SFB_STREET_WORLD, -1, -1, 40.0);

        if(gDdIconId > 0)
            gDdIcon = CreateDynamicMapIcon(gDdDoor[0], gDdDoor[1], gDdDoor[2],
                gDdIconId, 0, SFB_STREET_WORLD, -1, -1, 400.0, MAPICON_GLOBAL);

        gDdLbl = CreateDynamic3DTextLabel(SFB_DRUGS_SIGN, 0xFFFFFFFF,
            gDdDoor[0], gDdDoor[1], gDdDoor[2] + 1.0, 16.0,
            INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, SFB_STREET_WORLD);
    }

    if(gDdExit[2] != 0.0)
        gDdExitPU = CreateDynamicPickup(SFB_EXIT_MODEL, 1,
            gDdExit[0], gDdExit[1], gDdExit[2], DD_WORLD, -1, -1, 20.0);

    for(new i = 0; i < XB_MAX; i++)
    {
        if(gXBankCP[i] != -1) { DestroyDynamicCP(gXBankCP[i]); gXBankCP[i] = -1; }

        if(gXBankIcon[i] != -1) { DestroyDynamicMapIcon(gXBankIcon[i]); gXBankIcon[i] = -1; }

        if(gXBankLbl[i] != Text3D:INVALID_3DTEXT_ID)
        {
            DestroyDynamic3DTextLabel(gXBankLbl[i]);
            gXBankLbl[i] = Text3D:INVALID_3DTEXT_ID;
        }

        if(i >= gXBankN) continue;

        // The word follows the room: the one with the vault is a Federal Bank,
        // and the others are banks.
        gXBankLbl[i] = CreateDynamic3DTextLabel(
            (gXBankRoom[i] == 1) ? ("Federal Bank") : ("Bank"), COLOR_GREEN,
            gXBank[i][0], gXBank[i][1], gXBank[i][2] + 1.0, 60.0, .testlos = 1);

        // The same dollar the other seven wear, and visible from anywhere.
        gXBankIcon[i] = CreateDynamicMapIcon(gXBank[i][0], gXBank[i][1], gXBank[i][2],
            52, 0, -1, -1, -1, 200.0, MAPICON_GLOBAL);

        // A bank in the street belongs to every world, the way the other seven
        // do -- money is money in either mode.
        gXBankCP[i] = CreateDynamicCP(gXBank[i][0], gXBank[i][1], gXBank[i][2],
            2.0, -1, -1, -1, 75.0);
    }

    for(new i = 0; i < DEN_MAX; i++)
    {
        if(gDenPU[i] != -1) { DestroyDynamicPickup(gDenPU[i]); gDenPU[i] = -1; }
        if(gDenIcon[i] != -1) { DestroyDynamicMapIcon(gDenIcon[i]); gDenIcon[i] = -1; }

        if(gDenLbl[i] != Text3D:INVALID_3DTEXT_ID)
        {
            DestroyDynamic3DTextLabel(gDenLbl[i]);
            gDenLbl[i] = Text3D:INVALID_3DTEXT_ID;
        }

        if(i >= gDenN) continue;

        // The CnR street, the same as the first two.
        gDenPU[i] = CreateDynamicPickup(19607, 1,
            gDenDoor[i][0], gDenDoor[i][1], gDenDoor[i][2],
            SFB_STREET_WORLD, -1, -1, 40.0);

        gDenLbl[i] = CreateDynamic3DTextLabel(
            (gDenKind[i] == 1) ? (SFB_DRUGS_SIGN) : (SFB_GUNS_SIGN), 0xFFFFFFFF,
            gDenDoor[i][0], gDenDoor[i][1], gDenDoor[i][2] + 1.0, 16.0,
            INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, SFB_STREET_WORLD);

        // The same blip the den's first door carries, so a second way in reads
        // as the same place rather than as something new.
        new which = (gDenKind[i] == 1) ? (gDdIconId) : (gGdIconId);

        if(which > 0)
            gDenIcon[i] = CreateDynamicMapIcon(
                gDenDoor[i][0], gDenDoor[i][1], gDenDoor[i][2],
                which, 0, SFB_STREET_WORLD, -1, -1, 400.0, MAPICON_GLOBAL);
    }

    if(gGdShopCP != -1) { DestroyDynamicCP(gGdShopCP); gGdShopCP = -1; }
    if(gDdShopCP != -1) { DestroyDynamicCP(gDdShopCP); gDdShopCP = -1; }

    if(gDdSellCP != -1) { DestroyDynamicCP(gDdSellCP); gDdSellCP = -1; }
    if(gDdSellIcon != -1) { DestroyDynamicMapIcon(gDdSellIcon); gDdSellIcon = -1; }

    if(gDdSellLbl != Text3D:INVALID_3DTEXT_ID)
    {
        DestroyDynamic3DTextLabel(gDdSellLbl);
        gDdSellLbl = Text3D:INVALID_3DTEXT_ID;
    }

    if(gGdShop[2] != 0.0)
        gGdShopCP = CreateDynamicCP(gGdShop[0], gGdShop[1], gGdShop[2], 1.4, GD_WORLD, -1, -1, 40.0);

    if(gDdShop[2] != 0.0)
        gDdShopCP = CreateDynamicCP(gDdShop[0], gDdShop[1], gDdShop[2], 1.4, DD_WORLD, -1, -1, 40.0);

    if(gDdSell[2] != 0.0)
    {
        gDdSellCP = CreateDynamicCP(gDdSell[0], gDdSell[1], gDdSell[2], 1.4, DD_WORLD, -1, -1, 40.0);

        // Head height above the ring, which sits a metre below the feet that
        // set it -- so the sign reads at eye level from anywhere in the room.
        gDdSellLbl = CreateDynamic3DTextLabel(SFB_SELL_SIGN, 0xFFFFFFFF,
            gDdSell[0], gDdSell[1], gDdSell[2] + 1.6, 16.0,
            INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, DD_WORLD);

        // Only inside the room, and only for whoever is in it -- the counter
        // is upstairs, and this is how somebody standing at the door knows.
        gDdSellIcon = CreateDynamicMapIcon(gDdSell[0], gDdSell[1], gDdSell[2],
            SFB_SELL_ICON, SFB_SELL_COLOUR, DD_WORLD, -1, -1, 200.0, MAPICON_LOCAL);
    }

    if(gCbSignLabel != Text3D:INVALID_3DTEXT_ID)
    {
        DestroyDynamic3DTextLabel(gCbSignLabel);
        gCbSignLabel = Text3D:INVALID_3DTEXT_ID;
    }

    if(gCbSign[2] != 0.0)
        gCbSignLabel = CreateDynamic3DTextLabel(""GREEN_E"Federal Bank", COLOR_GREEN,
            gCbSign[0], gCbSign[1], gCbSign[2], 60.0, .testlos = 0, .worldid = -1);

    // New rings, so everybody has to be told again who may see them.
    foreach(new i : Player) SFB_ShowRobTo(i);
    return 1;
}

stock SFB_Load()
{
    new File:f = fopen(SFB_FILE, io_read), line[160], what[16], read = 0;
    new Float:a, Float:b, Float:c, Float:d;

    if(f)
    {
        while(fread(f, line))
        {
            // Four numbers is a spawn, three is a spot. Anything else is a
            // line we did not write.
            if(!sscanf(line, "s[16]ffff", what, a, b, c, d))
            {
                if(!strcmp(what, "spawn", true))
                    gSfbSpawn[0] = a, gSfbSpawn[1] = b, gSfbSpawn[2] = c, gSfbSpawn[3] = d, read++;
                else if(!strcmp(what, "ddspawn", true))
                    gDdSpawn[0] = a, gDdSpawn[1] = b, gDdSpawn[2] = c, gDdSpawn[3] = d, read++;
                else if(!strcmp(what, "gdspawn", true))
                    gGdSpawn[0] = a, gGdSpawn[1] = b, gGdSpawn[2] = c, gGdSpawn[3] = d, read++;
                else if(!strcmp(what, "b2spawn", true))
                    gB2Spawn[0] = a, gB2Spawn[1] = b, gB2Spawn[2] = c, gB2Spawn[3] = d, read++;

                continue;
            }

            if(sscanf(line, "s[16]fff", what, a, b, c)) continue;

            if(!strcmp(what, "exit", true)) gSfbExit[0] = a, gSfbExit[1] = b, gSfbExit[2] = c, read++;
            else if(!strcmp(what, "teller", true)) gSfbTeller[0] = a, gSfbTeller[1] = b, gSfbTeller[2] = c, read++;
            else if(!strcmp(what, "rob", true)) gSfbRob[0] = a, gSfbRob[1] = b, gSfbRob[2] = c, read++;
            else if(!strcmp(what, "cbteller", true)) gCbTeller[0] = a, gCbTeller[1] = b, gCbTeller[2] = c, read++;
            else if(!strcmp(what, "cbrob", true)) gCbRob[0] = a, gCbRob[1] = b, gCbRob[2] = c, read++;
            else if(!strcmp(what, "cbsign", true)) gCbSign[0] = a, gCbSign[1] = b, gCbSign[2] = c, read++;
            else if(!strcmp(what, "b2exit", true)) gB2Exit[0] = a, gB2Exit[1] = b, gB2Exit[2] = c, read++;
            else if(!strcmp(what, "b2teller", true)) gB2Teller[0] = a, gB2Teller[1] = b, gB2Teller[2] = c, read++;
            else if(!strcmp(what, "b2rob", true)) gB2Rob[0] = a, gB2Rob[1] = b, gB2Rob[2] = c, read++;
            else if(!strcmp(what, "b2gate", true)) gB2Gate[0] = a, gB2Gate[1] = b, gB2Gate[2] = c, read++;
            else if(!strcmp(what, "gddoor", true)) gGdDoor[0] = a, gGdDoor[1] = b, gGdDoor[2] = c, read++;
            else if(!strcmp(what, "denicons", true)) gGdIconId = floatround(a), gDdIconId = floatround(b), read++;
            else if(!strcmp(what, "gdexit", true)) gGdExit[0] = a, gGdExit[1] = b, gGdExit[2] = c, read++;
            else if(!strcmp(what, "dddoor", true)) gDdDoor[0] = a, gDdDoor[1] = b, gDdDoor[2] = c, read++;
            else if(!strcmp(what, "ddexit", true)) gDdExit[0] = a, gDdExit[1] = b, gDdExit[2] = c, read++;
            else if(!strcmp(what, "gdshop", true)) gGdShop[0] = a, gGdShop[1] = b, gGdShop[2] = c, read++;
            else if(!strcmp(what, "ddshop", true)) gDdShop[0] = a, gDdShop[1] = b, gDdShop[2] = c, read++;
            else if(!strcmp(what, "ddsell", true)) gDdSell[0] = a, gDdSell[1] = b, gDdSell[2] = c, read++;
        }
        fclose(f);

        printf("[SFBANK] %d spots read back.", read);
    }

    SFB_Rebuild();
    SFB_DelLoad();
    B2_GateLoad();
    B2_GateSign();

    // The interior is rebuilt by its filterscript, so the ids are only worth
    // asking for once it has finished.
    SetTimer("B2_GateResolve", 8000, false);
    SetTimer("B2_GateResolve", 40000, false);   // again, once the filterscripts have rebuilt

    // The filterscript may not have built the room yet when this runs.
    SetTimer("SFB_Purge", 6000, false);
    SetTimer("SFB_Purge", 38000, false);        // again, for the same reason

    printf("[SFBANK] spawn %.1f %.1f %.1f, exit %s, teller %s",
        gSfbSpawn[0], gSfbSpawn[1], gSfbSpawn[2],
        (gSfbExit[2] != 0.0) ? ("set") : ("NOT SET"),
        (gSfbTeller[2] != 0.0) ? ("set") : ("NOT SET"));
    return 1;
}

// -----------------------------------------------------------------------------

// Called when somebody walks into the checkpoint outside the Queens bank.
stock SFB_Enter(playerid)
{
    if(gettime() < GetPVarInt(playerid, "BankDeaf")) return 0;

    printf("[BANKIN] %d walked into the San Fierro bank", playerid);
    SetPVarInt(playerid, "InStore", 90);

    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, SFB_WORLD);
    Streamer_UpdateEx(playerid, gSfbSpawn[0], gSfbSpawn[1], gSfbSpawn[2], SFB_WORLD, 0);

    // A step into the hall rather than onto the mat.
    SetPlayerPosition(playerid,
        Door_StepX(gSfbSpawn[0], gSfbSpawn[3]),
        Door_StepY(gSfbSpawn[1], gSfbSpawn[3]),
        gSfbSpawn[2], gSfbSpawn[3]);

    SetPlayerVirtualWorld(playerid, SFB_WORLD);

    // Four hundred metres above the band where San Andreas keeps its own
    // interiors, so a number of its own draws nothing but a blank radar.
    SetPlayerInterior(playerid, 1);

    SFB_ShowRobTo(playerid);
    CnrWorldChanged(playerid);

    printf("[BANKIN] %d world %d interior %d at %.1f %.1f %.1f", playerid,
        GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid),
        gB2Spawn[0], gB2Spawn[1], gB2Spawn[2]);

    if(GetPVarInt(playerid, "Robber") != 0)

    return 1;
}

stock SFB_Leave(playerid, Float:fx = 0.0, Float:fy = 0.0, Float:fz = 0.0)
{
    SetPlayerVirtualWorld(playerid, GetPVarInt(playerid, "BankWorld"));
    SetPlayerInterior(playerid, 0);

    // Out of the door they came in by, when we know it. One room can serve
    // several banks that way.
    if(GetPVarInt(playerid, "BankDoor"))
    {
        SetPlayerPosition(playerid,
            GetPVarFloat(playerid, "BankDoorX"),
            GetPVarFloat(playerid, "BankDoorY"),
            GetPVarFloat(playerid, "BankDoorZ"),
            GetPVarFloat(playerid, "BankDoorA"));

        DeletePVar(playerid, "BankDoor");
    }
    else if(fz != 0.0) SetPlayerPosition(playerid, fx, fy, fz + 1.0, 0.0);
    // And out onto the pavement a step clear of the door, looking away from it.
    else SetPlayerPosition(playerid,
        Door_StepX(SFB_OUT_X, SFB_OUT_A),
        Door_StepY(SFB_OUT_Y, SFB_OUT_A),
        SFB_OUT_Z, SFB_OUT_A);

    SetPVarInt(playerid, "InStore", 0);
    DeletePVar(playerid, "BankWorld");

    // The door is deaf for a moment, so stepping out of it does not walk them
    // straight back in.
    SetPVarInt(playerid, "BankDeaf", gettime() + 2);

    CnrWorldChanged(playerid);
    return 1;
}

// Where they were standing when they walked in, so they come back to it.
stock SFB_RememberDoor(playerid)
{
    // The bank is named after the door, because the room cannot know where it
    // is: every bank in the round shares an interior, and the number that
    // marks one answered "Bank in Esplanade East (SF)" whichever door you came
    // through -- so a bank in Roca Escalante said it was in San Fierro.
    //
    // Here rather than in either entrance, because there are two of those and
    // this is the one line both of them run.
    {
        new named[64];

        // Just the GTA zone the door stands in -- no city tag, because the
        // CnR city a bank "belongs to" does not line up with GTA geography (a
        // Las Venturas district is the bank the round calls its own), so the
        // tag only ever argued with itself. Void's call: the plain zone name.
        format(named, sizeof(named), "Bank in %s", GetPlayerLocation(playerid));

        SetPVarString(playerid, "StoreNamed", named);
    }

    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // The world they were standing in is part of where they came from.
    SetPVarInt(playerid, "BankWorld", GetPlayerVirtualWorld(playerid));

    // One step back out of the ring they walked into, turned round to face the
    // way they came -- which is the street, since that is where they walked in
    // from. Landing on the ring itself would send them straight back in, and
    // the door is deaf for two seconds afterwards for the same reason.
    x += floatsin(a, degrees) * 1.4;
    y -= floatcos(a, degrees) * 1.4;
    a += 180.0;

    SetPVarFloat(playerid, "BankDoorX", x);
    SetPVarFloat(playerid, "BankDoorY", y);
    SetPVarFloat(playerid, "BankDoorZ", z);
    SetPVarFloat(playerid, "BankDoorA", a);
    SetPVarInt(playerid, "BankDoor", 1);
    return 1;
}

// The Los Santos branch, shared by two doors.
stock B2_Enter(playerid)
{
    if(gettime() < GetPVarInt(playerid, "BankDeaf")) return 0;

    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, B2_WORLD);
    Streamer_UpdateEx(playerid, gB2Spawn[0], gB2Spawn[1], gB2Spawn[2], B2_WORLD, 0);

    SetPlayerPosition(playerid, gB2Spawn[0], gB2Spawn[1], gB2Spawn[2], gB2Spawn[3]);
    SetPlayerVirtualWorld(playerid, B2_WORLD);
    SetPlayerInterior(playerid, 1);   // a plain radar, the way a room should have

    SFB_ShowRobTo(playerid);
    CnrWorldChanged(playerid);

    if(GetPVarInt(playerid, "Robber") != 0)

    return 1;
}

stock Den_Save()
{
    new File:f = fopen(DEN_FILE, io_write), line[90];

    if(!f) return 0;

    for(new i = 0; i < gDenN; i++)
    {
        format(line, sizeof(line), "%d %f %f %f\r\n", gDenKind[i],
            gDenDoor[i][0], gDenDoor[i][1], gDenDoor[i][2]);
        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock Den_Load()
{
    new File:f = fopen(DEN_FILE, io_read), line[90];

    gDenN = 0;
    for(new i = 0; i < DEN_MAX; i++) gDenPU[i] = -1, gDenIcon[i] = -1, gDenLbl[i] = Text3D:INVALID_3DTEXT_ID;

    if(!f) return 0;

    while(fread(f, line) && gDenN < DEN_MAX)
    {
        if(sscanf(line, "dfff", gDenKind[gDenN],
            gDenDoor[gDenN][0], gDenDoor[gDenN][1], gDenDoor[gDenN][2])) continue;

        gDenN++;
    }

    fclose(f);

    printf("[DENS] %d extra doors.", gDenN);
    return gDenN;
}

stock XBank_Save()
{
    new File:f = fopen(XB_FILE, io_write), line[90];

    if(!f) return 0;

    for(new i = 0; i < gXBankN; i++)
    {
        format(line, sizeof(line), "%f %f %f %d\r\n",
            gXBank[i][0], gXBank[i][1], gXBank[i][2], gXBankRoom[i]);
        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock XBank_Load()
{
    new File:f = fopen(XB_FILE, io_read), line[90];

    gXBankN = 0;
    for(new i = 0; i < XB_MAX; i++)
    {
        gXBankCP[i] = -1;
        gXBankIcon[i] = -1;
        gXBankLbl[i] = Text3D:INVALID_3DTEXT_ID;
    }

    if(!f) return 0;

    while(fread(f, line) && gXBankN < XB_MAX)
    {
        // Lines written before a bank could choose its room have three numbers.
        gXBankRoom[gXBankN] = 0;

        if(sscanf(line, "fffd", gXBank[gXBankN][0], gXBank[gXBankN][1], gXBank[gXBankN][2], gXBankRoom[gXBankN])
            && sscanf(line, "fff", gXBank[gXBankN][0], gXBank[gXBankN][1], gXBank[gXBankN][2]))
            continue;

        gXBankN++;
    }

    fclose(f);

    printf("[BANKS] %d added banks.", gXBankN);
    return gXBankN;
}

stock GD_Enter(playerid)
{
    if(gettime() < GetPVarInt(playerid, "BankDeaf")) return 0;

    printf("[DENIN] %d walked into the arms place", playerid);

    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, GD_WORLD);
    Streamer_UpdateEx(playerid, gGdSpawn[0], gGdSpawn[1], gGdSpawn[2], GD_WORLD, 0);

    SetPlayerPosition(playerid, gGdSpawn[0], gGdSpawn[1], gGdSpawn[2], gGdSpawn[3]);
    SetPlayerVirtualWorld(playerid, GD_WORLD);
    SetPlayerInterior(playerid, 1);   // a plain radar, the way a room should have

    CnrWorldChanged(playerid);
    return 1;
}

stock DD_Enter(playerid)
{
    if(gettime() < GetPVarInt(playerid, "BankDeaf")) return 0;

    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, DD_WORLD);
    Streamer_UpdateEx(playerid, gDdSpawn[0], gDdSpawn[1], gDdSpawn[2], DD_WORLD, 1);

    SetPlayerPosition(playerid, gDdSpawn[0], gDdSpawn[1], gDdSpawn[2], gDdSpawn[3]);
    SetPlayerVirtualWorld(playerid, DD_WORLD);
    SetPlayerInterior(playerid, 1);   // a plain radar, the way a room should have

    CnrWorldChanged(playerid);
    return 1;
}

// Returns 1 when the checkpoint was one of ours, so the gamemode's own switch
// -- which matches on raw checkpoint ids -- never sees it.
stock SFB_OnPickup(playerid, pickupid)
{
    for(new i = 0; i < gDenN; i++)
    {
        if(gDenPU[i] == -1 || pickupid != gDenPU[i]) continue;

        if(gDenKind[i] == 1) DD_Enter(playerid);
        else GD_Enter(playerid);

        return 1;
    }

    if(pickupid == gGdDoorCP && gGdDoorCP != -1)
    {
        GD_Enter(playerid);
        return 1;
    }

    if(pickupid == gDdDoorCP && gDdDoorCP != -1)
    {
        DD_Enter(playerid);
        return 1;
    }

    // Each arrow knows the door of its own room, for when nothing is remembered.
    if(pickupid == gSfbExitCP && gSfbExitCP != -1)
        return SFB_Leave(playerid);

    if(pickupid == gB2ExitPU && gB2ExitPU != -1)
        return SFB_Leave(playerid, 1550.1409, -1790.7477, 15.2916);

    if(pickupid == gGdExitPU && gGdExitPU != -1)
        return SFB_Leave(playerid, gGdDoor[0], gGdDoor[1], gGdDoor[2]);

    if(pickupid == gDdExitPU && gDdExitPU != -1)
        return SFB_Leave(playerid, gDdDoor[0], gDdDoor[1], gDdDoor[2]);

    return 0;
}

stock SFB_OnEnterCP(playerid, checkpointid)
{
    for(new i = 0; i < gXBankN; i++)
    {
        if(gXBankCP[i] == -1 || checkpointid != gXBankCP[i]) continue;

        if(gXBankRoom[i] == 1) SFB_Enter(playerid);
        else B2_Enter(playerid);

        return 1;
    }

    if(checkpointid == gGdShopCP && gGdShopCP != -1)
    {
        // Robber flag 3 is the gun dealers, set when they joined that side.
        if(GetPVarInt(playerid, "Robber") != 3)
            return Error(playerid, "This counter belongs to the gun dealers.");

        // The counter sells crates now, not single guns -- see base_deals.pwn.
        Deal_ShowCounter(playerid);
        return 1;
    }

    if(checkpointid == gDdSellCP && gDdSellCP != -1)
    {
        // Open to anybody carrying: the point of it is the man who bought a
        // packet in the street and walked it back here.
        Deal_SellToFactory(playerid);
        return 1;
    }

    if(checkpointid == gDdShopCP && gDdShopCP != -1)
    {
        // Robber flag 2 is the drug dealers.
        if(GetPVarInt(playerid, "Robber") != 2)
            return Error(playerid, "This counter belongs to the drug dealers.");

        // The counter sells boxes now, one at a time -- see base_deals.pwn.
        Deal_ShowDrugCounter(playerid);
        return 1;
    }

    if((checkpointid == gSfbRobCP && gSfbRobCP != -1)
        || (checkpointid == gCbRobCP && gCbRobCP != -1)
        || (checkpointid == gB2RobCP && gB2RobCP != -1))
    {
        // Hidden from everyone else, but a stray step into it should still do
        // nothing rather than promise something that will not work.
        if(InDM[playerid] != 13) return 1;

        // Red for the command, white for the rest, so the eye goes to the
        // thing that has to be typed.
        return 1;
    }

    if((checkpointid == gSfbTellerCP && gSfbTellerCP != -1)
        || (checkpointid == gCbTellerCP && gCbTellerCP != -1)
        || (checkpointid == gB2TellerCP && gB2TellerCP != -1))
    {
        ShowPlayerDialog(playerid, 126, DIALOG_STYLE_LIST, ""ORANGE_E"server: "LB_E"Bank",
            "Deposit Money\nWithdraw Money\nCheck Balance", "Select", "Cancel");
        return 1;
    }

    return 0;
}

// -----------------------------------------------------------------------------
//                    setting the three spots from inside
// -----------------------------------------------------------------------------

// Somewhere to stand while placing the other two.
CMD:bankinside(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    // Where you were standing, so /bankout brings you back to it.
    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, SFB_WORLD);
    Streamer_UpdateEx(playerid, gSfbSpawn[0], gSfbSpawn[1], gSfbSpawn[2], SFB_WORLD, 0);

    SetPlayerPosition(playerid, gSfbSpawn[0], gSfbSpawn[1], gSfbSpawn[2], gSfbSpawn[3]);
    SetPlayerVirtualWorld(playerid, SFB_WORLD);

    // Four hundred metres above the band where San Andreas keeps its own
    // interiors, so a number of its own draws nothing but a blank radar.
    SetPlayerInterior(playerid, 1);

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Inside the SF bank. "WHITE_E"/setbankspawn /setbankexit /setbankcp /setbankrob"GREY_E", /bankdel to remove a piece, /bankout to leave.");
    return 1;
}

CMD:bankout(playerid)
{
    new w = GetPlayerVirtualWorld(playerid);

    if(w != SFB_WORLD && w != B2_WORLD && w != GD_WORLD && w != DD_WORLD)
        return Error(playerid, "You are not inside one of the interiors!");

    return SFB_Leave(playerid);
}

// Where a player lands when they come through the door.
CMD:setbankspawn(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    if(!SFB_InRoom(playerid, SFB_WORLD))
        return Error(playerid, "Stand inside the bank first - use /bankinside.");

    GetPlayerPos(playerid, gSfbSpawn[0], gSfbSpawn[1], gSfbSpawn[2]);
    GetPlayerFacingAngle(playerid, gSfbSpawn[3]);

    SFB_Save();
    return GameTextForPlayer(playerid, "~g~ENTRANCE SET", 3000, 3);
}

// The checkpoint that takes them back out to Queens.
CMD:setbankexit(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    if(!SFB_InRoom(playerid, SFB_WORLD))
        return Error(playerid, "Stand inside the bank first - use /bankinside.");

    GetPlayerPos(playerid, gSfbExit[0], gSfbExit[1], gSfbExit[2]);

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~EXIT SET", 3000, 3);
}

// The teller: deposit, withdraw, balance.
CMD:setbankcp(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    if(!SFB_InRoom(playerid, SFB_WORLD))
        return Error(playerid, "Stand inside the bank first - use /bankinside.");

    GetPlayerPos(playerid, gSfbTeller[0], gSfbTeller[1], gSfbTeller[2]);
    gSfbTeller[2] -= 1.0;   // down to the floor they are standing on

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~TELLER SET", 3000, 3);
}

// Whatever is in front of you, gone -- and gone after a restart too.
CMD:bankdel(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    if(!SFB_InRoom(playerid, SFB_WORLD) && !SFB_InRoom(playerid, B2_WORLD))
        return Error(playerid, "Stand inside one of the bank interiors first.");

    if(gSfbDelN >= SFB_DEL_MAX)
        return Error(playerid, "That is as much of the bank as can be taken out.");

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    // A step forward, so it takes what you are looking at rather than the
    // floor you are standing on.
    new Float:a;
    GetPlayerFacingAngle(playerid, a);

    x += floatsin(-a, degrees) * 1.2;
    y += floatcos(-a, degrees) * 1.2;

    new world = SFB_InRoom(playerid, B2_WORLD) ? B2_WORLD : SFB_WORLD;

    new id = SFB_NearestObject(x, y, z + 0.8, SFB_DEL_REACH, world);
    if(id == -1) return Error(playerid, "There is no piece of the bank near enough.");

    new Float:ox, Float:oy, Float:oz, model;

    Streamer_GetItemPos(STREAMER_TYPE_OBJECT, id, ox, oy, oz);
    model = Streamer_GetIntData(STREAMER_TYPE_OBJECT, id, E_STREAMER_MODEL_ID);

    gSfbDel[gSfbDelN][0] = ox;
    gSfbDel[gSfbDelN][1] = oy;
    gSfbDel[gSfbDelN][2] = oz;
    gSfbDelN++;

    DestroyDynamicObject(id);
    SFB_DelSave();

    new t[110];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Removed model "YELLOW_E"%d "WHITE_E"at "GREY_E"%.2f %.2f %.2f"WHITE_E". "GREY_E"(/bankundel puts everything back)", model, ox, oy, oz);
    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Everything taken out of the room, back in.
CMD:bankundel(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    gSfbDelN = 0;
    SFB_DelSave();

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"The removals are cleared. They come back when the interior next reloads.");
    return 1;
}

// Where a robbery starts. Stand there and say so.
CMD:setbankrob(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    if(!SFB_InRoom(playerid, SFB_WORLD))
        return Error(playerid, "Stand inside the bank first - use /bankinside.");

    GetPlayerPos(playerid, gSfbRob[0], gSfbRob[1], gSfbRob[2]);
    gSfbRob[2] -= 1.0;   // down to the floor they are standing on

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~ROBBERY POINT SET", 3000, 3);
}

// -----------------------------------------------------------------------------
//                   the corner bank, on the street in Los Santos
// -----------------------------------------------------------------------------

CMD:cbank(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPosition(playerid, 1462.0, -1137.0, 24.0, 0.0);

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"At the corner bank. "WHITE_E"/setcbcp"GREY_E" for the teller, "WHITE_E"/setcbrob"GREY_E" for the robbery.");
    return 1;
}

CMD:setcbcp(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    GetPlayerPos(playerid, gCbTeller[0], gCbTeller[1], gCbTeller[2]);
    gCbTeller[2] -= 1.0;   // down to the floor they are standing on

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~TELLER SET", 3000, 3);
}

CMD:setcbrob(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    GetPlayerPos(playerid, gCbRob[0], gCbRob[1], gCbRob[2]);
    gCbRob[2] -= 1.0;   // down to the floor they are standing on

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~ROBBERY POINT SET", 3000, 3);
}

// Stand at the door, facing out, and the name goes above you.
CMD:setfedlabel(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    GetPlayerPos(playerid, gCbSign[0], gCbSign[1], gCbSign[2]);
    gCbSign[2] += 0.6;      // a little over head height, so it clears the door

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~FEDERAL BANK SIGN SET", 3000, 3);
}

// -----------------------------------------------------------------------------
//                      the Los Santos branch, from inside
// -----------------------------------------------------------------------------

CMD:bank2inside(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    // Where you were standing, so /bankout brings you back to it.
    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, B2_WORLD);
    Streamer_UpdateEx(playerid, gB2Spawn[0], gB2Spawn[1], gB2Spawn[2], B2_WORLD, 0);

    SetPlayerPosition(playerid, gB2Spawn[0], gB2Spawn[1], gB2Spawn[2], gB2Spawn[3]);
    SetPlayerVirtualWorld(playerid, B2_WORLD);
    SetPlayerInterior(playerid, 1);   // a plain radar, the way a room should have

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Inside the LS branch. "WHITE_E"/setb2spawn /setb2exit /setb2cp /setb2rob"GREY_E", /bankout to leave.");
    return 1;
}

CMD:setb2spawn(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "Stand inside the LS branch first - use /bank2inside.");

    GetPlayerPos(playerid, gB2Spawn[0], gB2Spawn[1], gB2Spawn[2]);
    GetPlayerFacingAngle(playerid, gB2Spawn[3]);

    SFB_Save();
    return GameTextForPlayer(playerid, "~g~ENTRANCE SET", 3000, 3);
}

CMD:setb2exit(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "Stand inside the LS branch first - use /bank2inside.");

    GetPlayerPos(playerid, gB2Exit[0], gB2Exit[1], gB2Exit[2]);

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~EXIT SET", 3000, 3);
}

CMD:setb2cp(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "Stand inside the LS branch first - use /bank2inside.");

    GetPlayerPos(playerid, gB2Teller[0], gB2Teller[1], gB2Teller[2]);
    gB2Teller[2] -= 1.0;

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~TELLER SET", 3000, 3);
}

CMD:setb2rob(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "Stand inside the LS branch first - use /bank2inside.");

    GetPlayerPos(playerid, gB2Rob[0], gB2Rob[1], gB2Rob[2]);
    gB2Rob[2] -= 1.0;

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~ROBBERY POINT SET", 3000, 3);
}

// -----------------------------------------------------------------------------
//                              the vault gate
// -----------------------------------------------------------------------------

// Each piece is found again by where it was standing when it was named. It
// never moves far -- a quarter turn on the spot -- so a small radius finds it
// whether the gate is open or shut.
// One step of the swing: the gate is put where it should be after `at` steps
// out of B2_GATE_STEPS, and told to travel there. Each step is a short chord,
// and six short chords along an arc read as an arc.
stock B2_GateStep(at, bool:opening)
{
    new Float:done = float(at) / float(B2_GATE_STEPS);
    if(!opening) done = 1.0 - done;             // counting back down from open

    // A slide: every piece moves the same way by the same amount, so the gate
    // keeps its shape and simply travels.
    if(gB2SlideSet)
    {
        new Float:mx = (gB2OpenAt[0] - gB2GateAt[0][0]) * done;
        new Float:my = (gB2OpenAt[1] - gB2GateAt[0][1]) * done;
        new Float:mz = (gB2OpenAt[2] - gB2GateAt[0][2]) * done;

        for(new i = 0; i < gB2GateN; i++)
        {
            new sid = B2_GatePiece(i);
            if(sid == -1) continue;

            MoveDynamicObject(sid,
                gB2GateAt[i][0] + mx, gB2GateAt[i][1] + my, gB2GateAt[i][2] + mz,
                B2_GATE_SPEED, gB2GateRot[i][0], gB2GateRot[i][1], gB2GateRot[i][2]);
        }
        return 1;
    }

    new Float:ang = B2_GATE_SWING * done * float(gB2Dir);
    new Float:c = floatcos(ang, degrees), Float:sn = floatsin(ang, degrees);

    // The edge it hangs from: half its width along its own line, on whichever
    // side has been chosen. A gate set by hand overrides this.
    new Float:hx = gB2Hinge[0], Float:hy = gB2Hinge[1];

    if(!gB2HingeSet)
    {
        new Float:half = gB2Width / 2.0;

        // North, south, east, west of the gate's middle. One of the four is
        // the edge it should hang from; the others swing it into a wall.
        switch(gB2Edge)
        {
            case 0: hx = gB2GateAt[0][0] + half, hy = gB2GateAt[0][1];
            case 1: hx = gB2GateAt[0][0] - half, hy = gB2GateAt[0][1];
            case 2: hx = gB2GateAt[0][0], hy = gB2GateAt[0][1] + half;
            default: hx = gB2GateAt[0][0], hy = gB2GateAt[0][1] - half;
        }
    }

    for(new i = 0; i < gB2GateN; i++)
    {
        new id = B2_GatePiece(i);
        if(id == -1) continue;

        new Float:x = gB2GateAt[i][0], Float:y = gB2GateAt[i][1];

        new Float:dx = x - hx, Float:dy = y - hy;

        x = hx + dx * c - dy * sn;
        y = hy + dx * sn + dy * c;

        MoveDynamicObject(id, x, y, gB2GateAt[i][2] + (ang != 0.0 ? 0.001 : 0.0),
            B2_GATE_SPEED, gB2GateRot[i][0], gB2GateRot[i][1], gB2GateRot[i][2] + ang);
    }
    return 1;
}

new bool:gB2Swinging;
new gB2SwingAt;
new bool:gB2SwingOpen;

forward B2_GateSwingTick();
public B2_GateSwingTick()
{
    if(!gB2Swinging) return 0;

    gB2SwingAt++;
    B2_GateStep(gB2SwingAt, gB2SwingOpen);

    if(gB2SwingAt >= B2_GATE_STEPS)
    {
        gB2Swinging = false;
        return 1;
    }

    SetTimer("B2_GateSwingTick", B2_GATE_STEP_MS, false);
    return 1;
}

stock B2_GateSwing(bool:opening)
{
    gB2Swinging = true;
    gB2SwingAt = 0;
    gB2SwingOpen = opening;

    B2_GateStep(0, opening);
    SetTimer("B2_GateSwingTick", B2_GATE_STEP_MS, false);
    return 1;
}

forward B2_GateShut();
public B2_GateShut()
{
    if(!gB2GateOpen) return 0;

    B2_GateSwing(false);
    gB2GateOpen = false;
    return 1;
}

new gB2GateObj[B2_GATE_MAX] = {-1, ...};

stock B2_GatePiece(i)
{
    if(gB2GateObj[i] != -1 && IsValidDynamicObject(gB2GateObj[i])) return gB2GateObj[i];
    return -1;
}

// Found once, while everything is still where it was written down. Anything
// further than half a metre from its recorded spot is something else.
forward B2_GateResolve();
public B2_GateResolve()
{
    new found = 0;

    for(new i = 0; i < gB2GateN; i++)
    {
        gB2GateObj[i] = SFB_NearestObject(gB2GateAt[i][0], gB2GateAt[i][1], gB2GateAt[i][2], 0.5, B2_WORLD);
        if(gB2GateObj[i] != -1) found++;
    }

    gB2GateOpen = false;

    if(gB2GateN) printf("[SFBANK] gate: %d of %d pieces found.", found, gB2GateN);
    return 1;
}

CMD:setb2gate(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "Stand inside the LS branch first - use /bank2inside.");

    if(gB2GateN >= B2_GATE_MAX)
        return Error(playerid, "The gate already has all the pieces it can hold - /clearb2gate to start again.");

    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // A step forward, so it takes the gate rather than the floor.
    x -= floatsin(a, degrees) * 1.2;
    y += floatcos(a, degrees) * 1.2;

    new id = SFB_NearestObject(x, y, z + 0.8, 6.0, B2_WORLD);
    if(id == -1) return Error(playerid, "There is nothing close enough to be part of the gate.");

    new i = gB2GateN;

    Streamer_GetItemPos(STREAMER_TYPE_OBJECT, id, gB2GateAt[i][0], gB2GateAt[i][1], gB2GateAt[i][2]);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, id, E_STREAMER_R_X, gB2GateRot[i][0]);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, id, E_STREAMER_R_Y, gB2GateRot[i][1]);
    Streamer_GetFloatData(STREAMER_TYPE_OBJECT, id, E_STREAMER_R_Z, gB2GateRot[i][2]);

    gB2GateObj[i] = id;
    gB2GateN++;
    gB2GateOpen = false;

    B2_GateSave();
    B2_GateSign();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Piece "YELLOW_E"%d "WHITE_E"added (model "YELLOW_E"%d"WHITE_E"). "GREY_E"Add the keypad the same way, then /open.",
        gB2GateN, Streamer_GetIntData(STREAMER_TYPE_OBJECT, id, E_STREAMER_MODEL_ID));
    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:clearb2gate(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    for(new i = 0; i < B2_GATE_MAX; i++) gB2GateObj[i] = -1;

    gB2GateN = 0;
    gB2GateOpen = false;

    B2_GateSave();
    B2_GateSign();

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"The gate is forgotten. Name its pieces again with /setb2gate.");
    return 1;
}

// Down into the floor and back up again, which is how every gate on the server
// gets out of the way.
// Answers /open when somebody is standing in the branch, and says whether it
// did, so the house gate is left to the command that already handles it.
stock B2_TryOpen(playerid)
{
    if(!SFB_InRoom(playerid, B2_WORLD)) return 0;
    if(!gB2GateN) return Error(playerid, "The gate has not been set yet.");

    if(gB2GateOpen) return GameTextForPlayer(playerid, "~y~ALREADY OPEN", 1500, 3);

    B2_GateSwing(true);
    gB2GateOpen = true;

    printf("[GATE] opened by %d in world %d: %d piece(s), hinge %d, slide %d",
        playerid, GetPlayerVirtualWorld(playerid), gB2GateN, gB2HingeSet, gB2SlideSet);

    // It shuts itself, so nobody has to remember to.
    SetTimer("B2_GateShut", B2_GATE_HOLD, false);

    GameTextForPlayer(playerid, "~g~GATE OPEN", 2000, 3);
    return 1;
}

CMD:closegate(playerid)
{
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "There is no gate here to close.");
    if(!gB2GateOpen) return Error(playerid, "The gate is already closed.");

    return B2_TryOpen(playerid);
}

// Stand where the gate is hinged -- the edge it should turn on -- and say so.
CMD:setb2hinge(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "Stand inside the LS branch first - use /bank2inside.");

    new Float:hx, Float:hy, Float:z;
    GetPlayerPos(playerid, hx, hy, z);

    // Measured against the gate itself: too close to its middle and the swing
    // is invisible, because the gate barely travels.
    new Float:reach = VectorSize(hx - gB2GateAt[0][0], hy - gB2GateAt[0][1], 0.0);

    if(reach < 0.9)
    {
        new w[190];
        format(w, sizeof(w), ""RED_E"Server: "GREY_E"That is %.1fm from the middle of the gate. Stand at the edge it should hang from -- a metre or two to one side.", reach);

        return SendClientMessage(playerid, COLOR_GREY, w);
    }

    gB2Hinge[0] = hx;
    gB2Hinge[1] = hy;
    gB2HingeSet = true;

    B2_GateSave();
    return GameTextForPlayer(playerid, "~g~HINGE SET", 3000, 3);
}

// -----------------------------------------------------------------------------
//                    the arms dealers, from inside and out
// -----------------------------------------------------------------------------

// Stand at the door you want and say so.
CMD:setgunsdoor(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    GetPlayerPos(playerid, gGdDoor[0], gGdDoor[1], gGdDoor[2]);
    gGdDoor[2] -= 1.0;      // down to the floor they are standing on

    SFB_Save();
    SFB_Rebuild();

    new t[130];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The arms door is here. "GREY_E"%.1f %.1f %.1f",
        gGdDoor[0], gGdDoor[1], gGdDoor[2]);
    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:gunsinside(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    // Where you were standing, so /bankout brings you back to it.
    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, GD_WORLD);
    Streamer_UpdateEx(playerid, gGdSpawn[0], gGdSpawn[1], gGdSpawn[2], GD_WORLD, 0);

    SetPlayerPosition(playerid, gGdSpawn[0], gGdSpawn[1], gGdSpawn[2], gGdSpawn[3]);
    SetPlayerVirtualWorld(playerid, GD_WORLD);
    SetPlayerInterior(playerid, 1);   // a plain radar, the way a room should have

    CnrWorldChanged(playerid);

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Inside the arms place. "WHITE_E"/setgunsspawn /setgunsexit"GREY_E", /bankout to leave.");
    return 1;
}

CMD:setgunsspawn(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, GD_WORLD)) return Error(playerid, "Stand inside it first - use /gunsinside.");

    GetPlayerPos(playerid, gGdSpawn[0], gGdSpawn[1], gGdSpawn[2]);
    GetPlayerFacingAngle(playerid, gGdSpawn[3]);

    SFB_Save();
    return GameTextForPlayer(playerid, "~g~ENTRANCE SET", 3000, 3);
}

CMD:setgunsexit(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, GD_WORLD)) return Error(playerid, "Stand inside it first - use /gunsinside.");

    GetPlayerPos(playerid, gGdExit[0], gGdExit[1], gGdExit[2]);

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~EXIT SET", 3000, 3);
}

// -----------------------------------------------------------------------------
//                       the dealers, from inside and out
// -----------------------------------------------------------------------------

CMD:setdrugsdoor(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    GetPlayerPos(playerid, gDdDoor[0], gDdDoor[1], gDdDoor[2]);
    gDdDoor[2] -= 1.0;

    SFB_Save();
    SFB_Rebuild();

    new t[130];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The dealers' door is here. "GREY_E"%.1f %.1f %.1f",
        gDdDoor[0], gDdDoor[1], gDdDoor[2]);
    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:drugsinside(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    // Where you were standing, so /bankout brings you back to it.
    SFB_RememberDoor(playerid);

    SetPlayerVirtualWorld(playerid, DD_WORLD);
    Streamer_UpdateEx(playerid, gDdSpawn[0], gDdSpawn[1], gDdSpawn[2], DD_WORLD, 1);

    SetPlayerPosition(playerid, gDdSpawn[0], gDdSpawn[1], gDdSpawn[2], gDdSpawn[3]);
    SetPlayerVirtualWorld(playerid, DD_WORLD);
    SetPlayerInterior(playerid, 1);   // a plain radar, the way a room should have

    CnrWorldChanged(playerid);

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Inside the dealers' place. "WHITE_E"/setdrugsspawn /setdrugsexit"GREY_E", /bankout to leave.");
    return 1;
}

CMD:setdrugsspawn(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, DD_WORLD)) return Error(playerid, "Stand inside it first - use /drugsinside.");

    GetPlayerPos(playerid, gDdSpawn[0], gDdSpawn[1], gDdSpawn[2]);
    GetPlayerFacingAngle(playerid, gDdSpawn[3]);

    SFB_Save();
    return GameTextForPlayer(playerid, "~g~ENTRANCE SET", 3000, 3);
}

CMD:setdrugsexit(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, DD_WORLD)) return Error(playerid, "Stand inside it first - use /drugsinside.");

    GetPlayerPos(playerid, gDdExit[0], gDdExit[1], gDdExit[2]);

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~EXIT SET", 3000, 3);
}

// -----------------------------------------------------------------------------
//                              the two counters
// -----------------------------------------------------------------------------

stock SFB_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid == GD_SHOP_DIALOG)
    {
        if(!response) return 1;

        static const gun[7] = { 24, 25, 29, 30, 31, 34, 0 };
        static const ammo[7] = { 200, 100, 400, 500, 500, 50, 0 };
        static const cost[7] = { 12000, 15000, 18000, 32000, 38000, 45000, 10000 };

        if(listitem < 0 || listitem > 6) return 1;
        if(pCash[playerid] < cost[listitem])
            return Error(playerid, "You cannot afford that.");

        GivePlayerCash(playerid, -cost[listitem]);

        // The last row is armour rather than a weapon.
        if(gun[listitem] == 0) SetPlayerArmour(playerid, 100.0);
        else GivePlayerWeapon(playerid, gun[listitem], ammo[listitem]);

        PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);
        return GameTextForPlayer(playerid, "~g~BOUGHT", 2000, 3);
    }

    if(dialogid == DD_SHOP_DIALOG)
    {
        if(!response) return 1;

        static const lot[4] = { 10, 25, 50, 100 };

        if(listitem < 0 || listitem > 3) return 1;

        new have = GetPVarInt(playerid, "Drugs");
        if(have + lot[listitem] > DD_PACKET_MAX)
            return Error(playerid, "You cannot carry that many.");

        new price = DD_PACKET_PRICE * lot[listitem];
        if(pCash[playerid] < price) return Error(playerid, "You cannot afford that.");

        GivePlayerCash(playerid, -price);
        SetPVarInt(playerid, "Drugs", have + lot[listitem]);

        new t[110];
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"You now carry "YELLOW_E"%d "WHITE_E"packets.", have + lot[listitem]);
        SendClientMessage(playerid, COLOR_GREY, t);

        PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);
        return 1;
    }

    return 0;
}

CMD:setgunsshop(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, GD_WORLD)) return Error(playerid, "Stand inside it first - use /gunsinside.");

    GetPlayerPos(playerid, gGdShop[0], gGdShop[1], gGdShop[2]);
    gGdShop[2] -= 1.0;

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~ARMS COUNTER SET", 3000, 3);
}

// The buy-back counter. Stand at it the way you stood at the other one.
CMD:setdrugssell(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, DD_WORLD)) return Error(playerid, "Stand inside it first - use /drugsinside.");

    GetPlayerPos(playerid, gDdSell[0], gDdSell[1], gDdSell[2]);
    gDdSell[2] -= 1.0;

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~SELL COUNTER SET", 3000, 3);
}

CMD:setdrugsshop(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, DD_WORLD)) return Error(playerid, "Stand inside it first - use /drugsinside.");

    GetPlayerPos(playerid, gDdShop[0], gDdShop[1], gDdShop[2]);
    gDdShop[2] -= 1.0;

    SFB_Save();
    SFB_Rebuild();
    return GameTextForPlayer(playerid, "~g~SUPPLY COUNTER SET", 3000, 3);
}

// What a dealer is carrying.
CMD:drugs(playerid)
{
    new t[110];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"You are carrying "YELLOW_E"%d "WHITE_E"packets.",
        GetPVarInt(playerid, "Drugs"));

    return SendClientMessage(playerid, COLOR_GREY, t);
}

// -----------------------------------------------------------------------------
//                            banks added by hand
// -----------------------------------------------------------------------------

CMD:addbank(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    if(gXBankN >= XB_MAX) return Error(playerid, "That is as many extra banks as there is room for.");

    GetPlayerPos(playerid, gXBank[gXBankN][0], gXBank[gXBankN][1], gXBank[gXBankN][2]);
    gXBank[gXBankN][2] -= 1.0;      // down to the floor they are standing on

    gXBankRoom[gXBankN] = 0;
    gXBankN++;

    XBank_Save();
    SFB_Rebuild();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Bank "YELLOW_E"%d "WHITE_E"is here. "GREY_E"It leads into the same room as the Los Santos ones.",
        gXBankN);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:banklist(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    if(!gXBankN) return Error(playerid, "No banks have been added by hand yet.");

    new s[700], row[110], Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"#\tWhere\tRoom\tDistance\n");

    for(new i = 0; i < gXBankN; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d\t"GREY_E"%.0f %.0f\t%s\t%.0fm\n", i + 1,
            gXBank[i][0], gXBank[i][1],
            (gXBankRoom[i] == 1) ? ("Federal") : ("shared"),
            VectorSize(px - gXBank[i][0], py - gXBank[i][1], pz - gXBank[i][2]));

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Added banks", s, "Close", "");
}

CMD:delbank(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/delbank <number from /banklist>");
    if(n < 1 || n > gXBankN) return Error(playerid, "There is no bank with that number.");

    n--;

    // The last one fills the hole, so the list stays packed.
    gXBankN--;

    if(n != gXBankN)
    {
        gXBank[n][0] = gXBank[gXBankN][0];
        gXBank[n][1] = gXBank[gXBankN][1];
        gXBank[n][2] = gXBank[gXBankN][2];
        gXBankRoom[n] = gXBankRoom[gXBankN];
    }

    XBank_Save();
    SFB_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That bank is gone.");
}

// Which of the two rooms a hand-placed bank opens onto.
CMD:bankroom(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n, what[8];

    if(sscanf(params, "ds[8]", n, what))
        return Usage(playerid, "/bankroom <number from /banklist> <ls/sf>  -  sf is the one with the vault");

    if(n < 1 || n > gXBankN) return Error(playerid, "There is no bank with that number.");

    new room = -1;
    if(!strcmp(what, "ls", true)) room = 0;
    else if(!strcmp(what, "sf", true)) room = 1;

    if(room == -1) return Usage(playerid, "/bankroom <number> <ls/sf>");

    gXBankRoom[n - 1] = room;

    XBank_Save();
    SFB_Rebuild();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Bank "YELLOW_E"%d "WHITE_E"opens onto the %s. "GREY_E"Its sign now reads %s.",
        n, (room == 1) ? ("room with the vault") : ("shared room"),
        (room == 1) ? ("Federal Bank") : ("Bank"));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Stand where the gate should be when it is open, and it slides there instead
// of swinging. The first piece is the one measured from, so the rest keep
// their spacing.
CMD:setb2open(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!SFB_InRoom(playerid, B2_WORLD)) return Error(playerid, "Stand inside the LS branch first - use /bank2inside.");
    if(!gB2GateN) return Error(playerid, "Name the gate first with /setb2gate.");

    new Float:z;
    GetPlayerPos(playerid, gB2OpenAt[0], gB2OpenAt[1], z);

    // The height it is at now, not the height of whoever set it.
    gB2OpenAt[2] = gB2GateAt[0][2];
    gB2SlideSet = true;

    B2_GateSave();

    SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"The gate slides here when it opens. "GREY_E"/open to watch it.");
    return 1;
}

// Back to swinging, if the slide turns out worse.
CMD:clearb2open(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    gB2SlideSet = false;
    B2_GateSave();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"The gate swings again.");
}

// Which edge the gate hangs from. One of the two looks right and the other
// swings into the wall; there is no telling which from here.
CMD:b2flip(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    gB2Edge = (gB2Edge + 1) % 4;
    gB2HingeSet = false;        // the worked-out edge, not one set by hand
    gB2SlideSet = false;

    B2_GateSave();

    new t[140];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Edge "YELLOW_E"%d of 4"WHITE_E". "GREY_E"/open to see it, /b2flip again for the next one.", gB2Edge + 1);

    return SendClientMessage(playerid, COLOR_GREY, t);
}

// For a gate that is not two metres wide.
CMD:b2width(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:w;

    if(sscanf(params, "f", w))
    {
        new t[110];
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The gate is set to "YELLOW_E"%.1fm "WHITE_E"wide.", gB2Width);

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    if(w < 0.5 || w > 12.0) return Error(playerid, "Somewhere between half a metre and twelve.");

    gB2Width = w;
    gB2HingeSet = false;
    gB2SlideSet = false;

    B2_GateSave();

    new t[110];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The gate is "YELLOW_E"%.1fm "WHITE_E"wide. "GREY_E"/open to see it.", w);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// The same edge, the other way round.
CMD:b2dir(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    gB2Dir = -gB2Dir;
    gB2SlideSet = false;

    B2_GateSave();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"The gate swings the other way now. "GREY_E"/open to see it.");
}

// -----------------------------------------------------------------------------
//                       more ways into the two dens
// -----------------------------------------------------------------------------

CMD:adddendoor(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new what[8];

    if(sscanf(params, "s[8]", what))
        return Usage(playerid, "/adddendoor <guns/drugs>  -  another way into that place");

    new kind = -1;
    if(!strcmp(what, "guns", true)) kind = 0;
    else if(!strcmp(what, "drugs", true)) kind = 1;

    if(kind == -1) return Usage(playerid, "/adddendoor <guns/drugs>");
    if(gDenN >= DEN_MAX) return Error(playerid, "That is as many doors as there is room for.");

    GetPlayerPos(playerid, gDenDoor[gDenN][0], gDenDoor[gDenN][1], gDenDoor[gDenN][2]);
    gDenDoor[gDenN][2] -= 1.0;      // down to the floor they are standing on

    gDenKind[gDenN] = kind;
    gDenN++;

    Den_Save();
    SFB_Rebuild();

    new t[150];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Door "YELLOW_E"%d "WHITE_E"into the %s is here. "GREY_E"It shows in Cops and Robbers only.",
        gDenN, (kind == 1) ? ("dealers") : ("arms place"));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:dendoors(playerid)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!gDenN) return Error(playerid, "No extra den doors yet.");

    new s[700], row[110], Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);

    strcat(s, ""GREY_E"#\tPlace\tWhere\tDistance\n");

    for(new i = 0; i < gDenN; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d\t%s\t"GREY_E"%.0f %.0f\t%.0fm\n", i + 1,
            (gDenKind[i] == 1) ? ("dealers") : ("arms"),
            gDenDoor[i][0], gDenDoor[i][1],
            VectorSize(px - gDenDoor[i][0], py - gDenDoor[i][1], pz - gDenDoor[i][2]));

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Den doors", s, "Close", "");
}

CMD:deldendoor(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/deldendoor <number from /dendoors>");
    if(n < 1 || n > gDenN) return Error(playerid, "There is no door with that number.");

    n--;
    gDenN--;

    if(n != gDenN)
    {
        gDenDoor[n][0] = gDenDoor[gDenN][0];
        gDenDoor[n][1] = gDenDoor[gDenN][1];
        gDenDoor[n][2] = gDenDoor[gDenN][2];
        gDenKind[n] = gDenKind[gDenN];
    }

    Den_Save();
    SFB_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That door is gone.");
}

CMD:prison(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    SetPlayerInterior(playerid, 1);     // anything but zero, and the radar goes blank
    SetPlayerVirtualWorld(playerid, 0);

    SetPlayerPos(playerid, 1531.3000, 1352.2000, 1511.7000);
    SetPlayerFacingAngle(playerid, 0.0);
    SetCameraBehindPlayer(playerid);

    // Once every ten seconds. It was saying itself on every entry, and while
    // somebody is laying out cells that is four times a minute for nothing.
    if(GetTickCount() - GetPVarInt(playerid, "PrisonSaid") > 10000)
    {
        SetPVarInt(playerid, "PrisonSaid", GetTickCount());

        SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"Inside the prison block. "GREY_E"It has no door yet -- say where you want one and it gets a venue.");
    }
    return 1;
}

// How far around the old workshop to clear stock Los Santos away. Zero leaves
// it alone; twelve is where it started. It only takes effect on a fresh

stock SfMech_Write(Float:x, Float:y, Float:z, Float:rot)
{
    new File:f = fopen("sfmech.txt", io_write), line[90];

    if(!f) return 0;

    format(line, sizeof(line), "%f %f %f %f\r\n", x, y, z, rot);
    fwrite(f, line);
    fclose(f);

    // The yard is built by the filterscript, so that is what has to build it
    // again. Everything else in there is static and comes back identical.
    SendRconCommand("unloadfs triad");
    SendRconCommand("loadfs triad");
    return 1;
}

stock SfMech_Read(&Float:x, &Float:y, &Float:z, &Float:rot)
{
    new File:f = fopen("sfmech.txt", io_read), line[90];

    x = -2892.7747, y = 460.0579, z = 4.9141, rot = 0.0;

    if(!f) return 0;

    if(fread(f, line)) sscanf(line, "ffff", x, y, z, rot);

    fclose(f);
    return 1;
}
stock LvMech_Write(Float:x, Float:y, Float:z, Float:rot)
{
    new File:f = fopen("lvmech.txt", io_write), line[90];

    if(!f) return 0;

    format(line, sizeof(line), "%f %f %f %f\r\n", x, y, z, rot);
    fwrite(f, line);
    fclose(f);

    // The yard is built by the filterscript, so that is what has to build it
    // again. Everything else in there is static and comes back identical.
    SendRconCommand("unloadfs triad");
    SendRconCommand("loadfs triad");
    return 1;
}
stock LvMech_Read(&Float:x, &Float:y, &Float:z, &Float:rot)
{
    new File:f = fopen("lvmech.txt", io_read), line[90];

    x = 2100.0, y = 1400.0, z = 10.5, rot = 0.0;

    if(!f) return 0;

    if(fread(f, line)) sscanf(line, "ffff", x, y, z, rot);

    fclose(f);
    return 1;
}
stock DsMech_Write(Float:x, Float:y, Float:z, Float:rot)
{
    new File:f = fopen("dsmech.txt", io_write), line[90];

    if(!f) return 0;

    format(line, sizeof(line), "%f %f %f %f\r\n", x, y, z, rot);
    fwrite(f, line);
    fclose(f);

    // The yard is built by the filterscript, so that is what has to build it
    // again. Everything else in there is static and comes back identical.
    SendRconCommand("unloadfs triad");
    SendRconCommand("loadfs triad");
    return 1;
}
stock DsMech_Read(&Float:x, &Float:y, &Float:z, &Float:rot)
{
    new File:f = fopen("dsmech.txt", io_read), line[90];

    x = -300.0, y = 1050.0, z = 19.5, rot = 0.0;

    if(!f) return 0;

    if(fread(f, line)) sscanf(line, "ffff", x, y, z, rot);

    fclose(f);
    return 1;
}

// Where the San Fierro mechanic stands and which way it faces.
//
//   /sfmech              what it is now
//   /sfmech here         bring it to your feet, floor and all
//   /sfmech rot 90       turn it, on the spot
//   /sfmech up -1.5      nudge it down a metre and a half
stock Mech_Move(playerid, params[], which)
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new Float:x, Float:y, Float:z, Float:rot, what[8], rest[48], Float:v, t[240], use[80];
    new name[3];

    // 0 San Fierro, 1 Las Venturas, 2 the desert.
    format(name, sizeof(name), "%s", (which == 2) ? ("ds") : ((which == 1) ? ("lv") : ("sf")));
    format(use, sizeof(use), "/%smech go | here | at <x y z> | rot <degrees> | up <metres>", name);

    if(which == 2) DsMech_Read(x, y, z, rot);
    else if(which == 1) LvMech_Read(x, y, z, rot);
    else SfMech_Read(x, y, z, rot);

    if(sscanf(params, "s[8]S()[48]", what, rest))
    {
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The yard is at "YELLOW_E"%.1f %.1f %.1f"WHITE_E", turned "YELLOW_E"%.0f"WHITE_E" degrees. "GREY_E"%s",
            x, y, z, rot, use);

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    // Standing in it is the quickest way to see what a change did.
    if(!strcmp(what, "go", true))
    {
        SetPlayerInterior(playerid, 0);
        SetPlayerVirtualWorld(playerid, 0);
        SetPlayerPos(playerid, x, y, z + 1.5);

        return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"There it is.");
    }

    if(!strcmp(what, "here", true))
    {
        GetPlayerPos(playerid, x, y, z);
    }
    else if(!strcmp(what, "at", true))
    {
        if(sscanf(rest, "fff", x, y, z)) return Usage(playerid, use);
    }
    else if(!strcmp(what, "rot", true))
    {
        if(sscanf(rest, "f", v)) return Usage(playerid, use);

        rot = v;

        while(rot < 0.0) rot += 360.0;
        while(rot >= 360.0) rot -= 360.0;
    }
    else if(!strcmp(what, "up", true))
    {
        if(sscanf(rest, "f", v)) return Usage(playerid, use);

        z += v;
    }
    else return Usage(playerid, use);

    if(which == 2) DsMech_Write(x, y, z, rot);
    else if(which == 1) LvMech_Write(x, y, z, rot);
    else SfMech_Write(x, y, z, rot);

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The yard is at "YELLOW_E"%.1f %.1f %.1f"WHITE_E", turned "YELLOW_E"%.0f"WHITE_E" degrees. "GREY_E"Rebuilding now -- give it a second, then "WHITE_E"/%smech go"GREY_E".",
        x, y, z, rot, name);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:sfmech(playerid, params[]) return Mech_Move(playerid, params, 0);
CMD:lvmech(playerid, params[]) return Mech_Move(playerid, params, 1);
CMD:dsmech(playerid, params[]) return Mech_Move(playerid, params, 2);


// -----------------------------------------------------------------------------
//              the Los Santos bank beside the police station
// -----------------------------------------------------------------------------

new gLsBankCP = -1;
new gLsBankIcon = -1;
new Text3D:gLsBankLabel = Text3D:INVALID_3DTEXT_ID;
new Float:gLsBankAt[3] = {1550.1409, -1790.7477, 15.2916};

// The sign and the map dot were made alongside the checkpoint and never moved
// with it. Rather than hunt for them too, they are made again here and the
// originals are pushed out of sight -- destroying them would renumber whatever
// was made after, and this server counts on that order.
stock LsBank_Dress()
{
    if(gLsBankIcon != -1) DestroyDynamicMapIcon(gLsBankIcon);
    if(gLsBankLabel != Text3D:INVALID_3DTEXT_ID) DestroyDynamic3DTextLabel(gLsBankLabel);

    gLsBankIcon = CreateDynamicMapIcon(gLsBankAt[0], gLsBankAt[1], gLsBankAt[2],
        52, 1, -1, -1, -1, 200.0);

    gLsBankLabel = CreateDynamic3DTextLabel("Bank", COLOR_GREEN,
        gLsBankAt[0], gLsBankAt[1], gLsBankAt[2], 60.0,
        INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1);

    return 1;
}

stock LsBank_Save()
{
    new File:f = fopen("lsbank.txt", io_write), line[70];

    if(!f) return 0;

    format(line, sizeof(line), "%f %f %f\r\n", gLsBankAt[0], gLsBankAt[1], gLsBankAt[2]);
    fwrite(f, line);
    fclose(f);
    return 1;
}

// Find it where the gamemode put it, then move it to wherever it has been set.
stock LsBank_Load()
{
    new File:f = fopen("lsbank.txt", io_read), line[70];

    if(f)
    {
        new Float:x, Float:y, Float:z;

        if(fread(f, line) && !sscanf(line, "fff", x, y, z))
        {
            gLsBankAt[0] = x, gLsBankAt[1] = y, gLsBankAt[2] = z;
        }
        fclose(f);
    }

    new top = Streamer_GetUpperBound(STREAMER_TYPE_CP);

    for(new cp = 0; cp <= top; cp++)
    {
        new Float:x, Float:y, Float:z;

        if(!Streamer_GetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_X, x)) continue;

        Streamer_GetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_Y, y);
        Streamer_GetFloatData(STREAMER_TYPE_CP, cp, E_STREAMER_Z, z);

        if(VectorSize(x - 1550.1409, y - (-1790.7477), z - 15.2916) > 1.0) continue;

        gLsBankCP = cp;
        break;
    }

    if(gLsBankCP == -1) return 0;

    Streamer_SetFloatData(STREAMER_TYPE_CP, gLsBankCP, E_STREAMER_X, gLsBankAt[0]);
    Streamer_SetFloatData(STREAMER_TYPE_CP, gLsBankCP, E_STREAMER_Y, gLsBankAt[1]);
    Streamer_SetFloatData(STREAMER_TYPE_CP, gLsBankCP, E_STREAMER_Z, gLsBankAt[2]);

    LsBank_HideOld();
    LsBank_Dress();

    printf("[LSBANK] door at %.1f %.1f %.1f (checkpoint %d).",
        gLsBankAt[0], gLsBankAt[1], gLsBankAt[2], gLsBankCP);

    return 1;
}

// The sign and the dot the gamemode made at the old kerb, moved somewhere
// nobody stands rather than destroyed.
stock LsBank_HideOld()
{
    new top = Streamer_GetUpperBound(STREAMER_TYPE_3D_TEXT_LABEL);

    for(new i = 0; i <= top; i++)
    {
        new Float:x, Float:y, Float:z;

        if(!Streamer_GetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, i, E_STREAMER_X, x)) continue;

        Streamer_GetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, i, E_STREAMER_Y, y);
        Streamer_GetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, i, E_STREAMER_Z, z);

        if(VectorSize(x - 1550.1409, y - (-1790.7477), z - 15.2916) > 1.0) continue;

        Streamer_SetFloatData(STREAMER_TYPE_3D_TEXT_LABEL, i, E_STREAMER_Z, 9999.0);
        break;
    }

    top = Streamer_GetUpperBound(STREAMER_TYPE_MAP_ICON);

    for(new i = 0; i <= top; i++)
    {
        new Float:x, Float:y, Float:z;

        if(!Streamer_GetFloatData(STREAMER_TYPE_MAP_ICON, i, E_STREAMER_X, x)) continue;

        Streamer_GetFloatData(STREAMER_TYPE_MAP_ICON, i, E_STREAMER_Y, y);
        Streamer_GetFloatData(STREAMER_TYPE_MAP_ICON, i, E_STREAMER_Z, z);

        if(VectorSize(x - 1550.1409, y - (-1790.7477), z - 15.2916) > 1.0) continue;

        Streamer_SetFloatData(STREAMER_TYPE_MAP_ICON, i, E_STREAMER_Z, 9999.0);
        break;
    }

    return 1;
}

// Stand where the door should be.
CMD:setlsbank(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(gLsBankCP == -1) return Error(playerid, "That bank's checkpoint was not found at startup.");

    GetPlayerPos(playerid, gLsBankAt[0], gLsBankAt[1], gLsBankAt[2]);

    Streamer_SetFloatData(STREAMER_TYPE_CP, gLsBankCP, E_STREAMER_X, gLsBankAt[0]);
    Streamer_SetFloatData(STREAMER_TYPE_CP, gLsBankCP, E_STREAMER_Y, gLsBankAt[1]);
    Streamer_SetFloatData(STREAMER_TYPE_CP, gLsBankCP, E_STREAMER_Z, gLsBankAt[2]);

    LsBank_Dress();
    LsBank_Save();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That bank's door, sign and map dot are all here now. "GREY_E"They stay through restarts.");
}


// Which blip each den shows. Only somebody looking at the radar can say which
// number is the skull, and which is the gun that is not Ammu-Nation's -- so it
// is a number to turn rather than one for me to guess at.
CMD:denicon(playerid, params[])
{
    if(pAdmin[playerid] < SFB_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new what[8], id;

    if(sscanf(params, "s[8]d", what, id))
        return Usage(playerid, "/denicon <drugs/guns> <icon number 0-63, 0 for none>");

    if(id < 0 || id > 63) return Error(playerid, "Icons run from 0 to 63.");

    if(!strcmp(what, "drugs", true)) gDdIconId = id;
    else if(!strcmp(what, "guns", true)) gGdIconId = id;
    else return Usage(playerid, "/denicon <drugs/guns> <icon number 0-63, 0 for none>");

    SFB_Save();
    SFB_Rebuild();

    new t[180];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The %s den shows icon "YELLOW_E"%d"WHITE_E" on the radar. "GREY_E"Try numbers until it is the one you mean.", what, id);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
