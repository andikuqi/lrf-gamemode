// =============================================================================
//                        The counter inside Ammu-Nation
// =============================================================================
// A ring at the counter, H to open it, and the guns behind categories rather
// than one list forty rows long. Set per room, like the till: every door named
// Ammu-Nation opens onto the same shop, so the counter is set once.
//
// The prices are a first pass. Void will say what each should be; changing them
// is the table below and nothing else.

#define GS_FILE             "gun_shop.txt"
#define GS_STAFF_LEVEL      8
#define GS_SIZE             1.4

#define DIALOG_GS_MAIN      4710
#define DIALOG_GS_LIST      4711

#define GS_CATS             8

new const gGsCat[GS_CATS][] =
{
    "Health & Armor",
    "Sniper Rifles",
    "Assault Rifles",
    "SMGs",
    "Shotguns",
    "Pistols",
    "Melee Weapons",
    "VIP Weapons"
};

// weapon id, ammo, price. A weapon id of 0 is health, 1 is armour -- neither is
// a real weapon and both are handled apart.
new const gGsItem[GS_CATS][6][3] =
{
    // The same money the police counter asks. Ammu was seven to ten times it
    // for the same weapon -- an M4 at 55,000 here and 5,000 at the station.
    {{0, 100, 500},   {1, 100, 1000},  {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}},
    {{34, 50, 7000},  {33, 50, 7000},  {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}},
    {{30, 300, 5000}, {31, 300, 5000}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}},
    {{28, 300, 2500}, {29, 300, 2500}, {32, 300, 2500}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}},
    {{25, 100, 3500}, {26, 100, 3500}, {27, 150, 3500}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}},
    {{22, 200, 1500}, {23, 200, 1500}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}},
    {{4, 1, 1000},    {5, 1, 1000},    {2, 1, 1000},  {8, 1, 1000},  {9, 1, 1000},  {-1, 0, 0}},
    // No Desert Eagle. It sat here at 90,000 and it is not something this
    // server sells at any price.
    {{35, 10, 250000},{37, 500, 150000}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}, {-1, 0, 0}}
};

new const gGsName[GS_CATS][6][] =
{
    {"Full Health", "Full Armour", "", "", "", ""},
    {"Sniper Rifle", "Country Rifle", "", "", "", ""},
    {"AK-47", "M4", "", "", "", ""},
    {"Micro SMG", "MP5", "Tec-9", "", "", ""},
    {"Shotgun", "Sawn-off", "Combat Shotgun", "", "", ""},
    {"9mm", "Silenced 9mm", "", "", "", ""},
    {"Knife", "Baseball Bat", "Golf Club", "Katana", "Chainsaw", ""},
    {"Rocket Launcher", "Flamethrower", "", "", "", ""}
};

new Float:gGsAt[VEN_MAX][3];
new gGsCP[VEN_MAX];

stock Gs_Save()
{
    new File:f = fopen(GS_FILE, io_write), line[120];

    if(!f) return 0;

    for(new i = 0; i < gVenN; i++)
    {
        if(gGsAt[i][2] == 0.0) continue;

        format(line, sizeof(line), "%f %f %f %s\r\n",
            gGsAt[i][0], gGsAt[i][1], gGsAt[i][2], gVen[i][vName]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

// Somebody behind the counter.
//
// An Actor and not an NPC: it needs no bot, no player slot and no connection,
// it simply stands there and cannot be shot or moved. 179 is the game's own
// Ammu-Nation shopkeeper.
#define GS_CLERK_SKIN       179

// Where Void stood and typed /save. Guessing an offset from the ring put him
// in the middle of the floor.
//
// This takes every Ammu-Nation room to be the same interior, which is how the
// venues work -- one room, a different virtual world per shop. A shop laid out
// differently would need a position of its own.
#define GS_CLERK_X          316.1080
#define GS_CLERK_Y          -133.9247
#define GS_CLERK_Z          999.6016
#define GS_CLERK_A          88.8417

new gGsClerk[VEN_MAX];

stock Gs_Rebuild()
{
    for(new i = 0; i < VEN_MAX; i++)
    {
        if(gGsCP[i] != -1) { DestroyDynamicCP(gGsCP[i]); gGsCP[i] = -1; }

        if(gGsClerk[i] > 0 && IsValidActor(gGsClerk[i]))
        {
            DestroyActor(gGsClerk[i]);
            gGsClerk[i] = 0;
        }

        if(i >= gVenN || gGsAt[i][2] == 0.0) continue;

        gGsCP[i] = CreateDynamicCP(gGsAt[i][0], gGsAt[i][1], gGsAt[i][2],
            GS_SIZE, VEN_WORLD_BASE + i, -1, -1, 40.0);

        gGsClerk[i] = CreateActor(GS_CLERK_SKIN,
            GS_CLERK_X, GS_CLERK_Y, GS_CLERK_Z, GS_CLERK_A);

        if(gGsClerk[i] > 0)
        {
            // The counter is a room of its own, like every venue.
            SetActorVirtualWorld(gGsClerk[i], VEN_WORLD_BASE + i);

            // He is scenery. Nobody shoots the shopkeeper.
            SetActorInvulnerable(gGsClerk[i], true);
        }
    }
    return 1;
}

stock Gs_Load()
{
    new File:f = fopen(GS_FILE, io_read), line[140];

    for(new i = 0; i < VEN_MAX; i++)
    {
        gGsCP[i] = -1;
        gGsAt[i][0] = 0.0, gGsAt[i][1] = 0.0, gGsAt[i][2] = 0.0;
    }

    new read = 0;

    if(f)
    {
        while(fread(f, line))
        {
            new Float:x, Float:y, Float:z, name[28];

            if(sscanf(line, "fffs[28]", x, y, z, name)) continue;

            for(new i = 0; i < gVenN; i++)
            {
                if(strcmp(gVen[i][vName], name, true)) continue;
                if(Ven_Group(i) != i) continue;

                gGsAt[i][0] = x, gGsAt[i][1] = y, gGsAt[i][2] = z;
                read++;
                break;
            }
        }
        fclose(f);
    }

    Gs_Rebuild();

    printf("[GUNSHOP] %d counters.", read);
    return read;
}

stock Gs_Under(playerid)
{
    if(!GetPVarInt(playerid, "VenIn")) return -1;

    new g = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);

    if(gGsAt[g][2] == 0.0) return -1;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    if(VectorSize(x - gGsAt[g][0], y - gGsAt[g][1], z - gGsAt[g][2]) > GS_SIZE) return -1;

    return g;
}

stock Gs_OnCP(playerid, checkpointid)
{
    for(new i = 0; i < gVenN; i++)
    {
        if(gGsCP[i] == -1 || checkpointid != gGsCP[i]) continue;

        SendClientMessage(playerid, COLOR_GREY,
            ""RED_E">> Press "WHITE_E"H"RED_E" to Buy Guns");

        return 1;
    }
    return 0;
}

stock Gs_Menu(playerid)
{
    new s[400], row[60];

    for(new c = 0; c < GS_CATS; c++)
    {
        format(row, sizeof(row), ""WHITE_E"%s\n", gGsCat[c]);
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, DIALOG_GS_MAIN, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"Ammu-Nation", s, "Open", "Close");
}

stock Gs_OnKey(playerid, newkeys)
{
    if(!(newkeys & (KEY_CTRL_BACK | KEY_SUBMISSION))) return 0;
    if(Gs_Under(playerid) == -1) return 0;

    Gs_Menu(playerid);
    return 1;
}

stock Gs_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid != DIALOG_GS_MAIN && dialogid != DIALOG_GS_LIST) return 0;
    if(!response) return 1;

    if(Gs_Under(playerid) == -1)
        return Error(playerid, "You have to be standing at the counter.");

    if(dialogid == DIALOG_GS_MAIN)
    {
        if(listitem < 0 || listitem >= GS_CATS) return 1;

        SetPVarInt(playerid, "GsCat", listitem);

        new s[500], row[90];

        for(new i = 0; i < 6; i++)
        {
            if(gGsItem[listitem][i][0] == -1) break;

            format(row, sizeof(row), ""WHITE_E"%s\t"GREEN_E"$%s\n",
                gGsName[listitem][i], ToCurrency(gGsItem[listitem][i][2]));

            strcat(s, row);
        }

        return ShowPlayerDialog(playerid, DIALOG_GS_LIST, DIALOG_STYLE_TABLIST,
            gGsCat[listitem], s, "Buy", "Back");
    }

    new c = GetPVarInt(playerid, "GsCat");

    if(c < 0 || c >= GS_CATS) return 1;
    if(listitem < 0 || listitem >= 6) return 1;

    new w = gGsItem[c][listitem][0];

    if(w == -1) return 1;

    new cost = gGsItem[c][listitem][2];

    if(pCash[playerid] < cost)
    {
        new e[150];

        format(e, sizeof(e), ""RED_E"Server: "WHITE_E"That costs "GREEN_E"$%s"WHITE_E" and you have "GREEN_E"$%s"WHITE_E".",
            ToCurrency(cost), ToCurrency(pCash[playerid]));

        return SendClientMessage(playerid, COLOR_GREY, e);
    }

    GivePlayerCash(playerid, -cost);

    // 0 and 1 are not weapons.
    if(w == 0) SetPlayerHealth(playerid, 100.0);
    else if(w == 1) SetPlayerArmour(playerid, 100.0);
    else if(w == 24)
    {
        // Should be unreachable -- it is not on any shelf. Kept so that adding
        // it back by accident does not quietly arm the whole server.
        return Error(playerid, "The Desert Eagle is not sold here.");
    }
    else GivePlayerWeapon(playerid, w, gGsItem[c][listitem][1]);

    // Nothing said. He picked it off a menu and watched the money go; a line
    // of chat per weapon only fills the screen while he is buying three.
    return 1;
}

CMD:setgunshop(playerid, params[])
{
    if(pAdmin[playerid] < GS_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!GetPVarInt(playerid, "VenIn")) return Error(playerid, "Go inside the shop and stand at the counter.");

    new Float:up;

    if(sscanf(params, "F(0.0)", up)) up = 0.0;

    new g = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);

    GetPlayerPos(playerid, gGsAt[g][0], gGsAt[g][1], gGsAt[g][2]);
    gGsAt[g][2] += up;

    Gs_Save();
    Gs_Rebuild();

    new t[200];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The counter of "YELLOW_E"%s "WHITE_E"is here. "GREY_E"Too high? "WHITE_E"/setgunshop -1"GREY_E".",
        gVen[g][vName]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

CMD:delgunshop(playerid)
{
    if(pAdmin[playerid] < GS_STAFF_LEVEL) return Error(playerid, "You are not authorized to use this command!");
    if(!GetPVarInt(playerid, "VenIn")) return Error(playerid, "Go inside the shop whose counter you want gone.");

    new g = Ven_Group(GetPVarInt(playerid, "VenIn") - 1);

    gGsAt[g][0] = 0.0, gGsAt[g][1] = 0.0, gGsAt[g][2] = 0.0;

    Gs_Save();
    Gs_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "WHITE_E"That counter is gone.");
}
