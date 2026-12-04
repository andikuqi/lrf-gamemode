// =============================================================================
//                        The counter inside the station
// =============================================================================
// Where a policeman arms himself. One red mark on the floor of each station,
// and the rest is a menu: rifles, carbines, submachine guns, sidearms, batons,
// and a locked cabinet at the bottom for the people who paid for it.
//
// The heavy things in that cabinet are limited to one purchase a map. Not by
// price -- money is not scarce here -- but by the round: a rocket launcher you
// can buy again the moment you fire it is a rocket launcher nobody else can
// play against.

#define PDS_MENU            8900
#define PDS_ITEMS           8901

#define PDS_FILE            "pd_shop.txt"
#define PDS_STAFF_LEVEL     8

#define PDS_CATS            9

new gSpikeModel = 2899;     // changed from inside the game with /spikemodel
#define PDS_SPIKE_MAX       3       // carried at once
#define PDS_SPIKE_LIFE      60      // seconds it stays on the road
#define PDS_SPIKE_WIDE      7.0     // metres across, both lanes of a road
#define PDS_SPIKE_PIECES    2       // laid end to end, and cleared together
#define PDS_SPIKE_BITE      2.2     // how close a wheel has to come
#define PDS_MAX_ITEMS       6

// The tiers, as the rest of the server counts them.
#define VIP_ELITE           3
#define VIP_LEGENDARY       4
#define VIP_EMPEROR         5

new Float:gPdShop[PD_CITIES][3];
new gPdShopCP[PD_CITIES];

new const gPdsCat[PDS_CATS][] =
{
    "Health and Armor",
    "Sniper Rifles", "Assault Rifles", "Shotguns", "SMGs", "Pistols",
    "Melee Weapons", "Equipment", "VIP Weapons"
};

// weapon id, ammo, price, the tier it needs, and whether it is once a map.
new const gPdsItem[PDS_CATS][PDS_MAX_ITEMS][5] =
{
    // 901 is full health, 902 tops up whatever is already in hand.
    { {901, 100, 500, 0, 0}, {902, 0, 1000, 0, 0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0} },

    { {34, 50, 7000, 0, 0}, {33, 50, 7000, 0, 0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0} },
    { {30, 300, 5000, 0, 0}, {31, 300, 5000, 0, 0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0} },
    { {25, 100, 3500, 0, 0}, {26, 100, 3500, 0, 0}, {27, 100, 3500, 0, 0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0} },
    { {29, 300, 2500, 0, 0}, {32, 300, 2500, 0, 0}, {28, 300, 2500, 0, 0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0} },
    // The silenced pistol is an ordinary weapon; the taser is /taser, bought
    // on the equipment shelf.
    { {22, 150, 1500, 0, 0}, {24, 150, 1500, 0, 0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0} },

    // The whole rack: baton, bat, knife, katana, chainsaw, and the two that
    // are not weapons at all but end up used as them anyway.
    { {3, 1, 1000, 0, 0}, {5, 1, 1000, 0, 0}, {4, 1, 1000, 0, 0},
      {8, 1, 1000, 0, 0}, {9, 1, 1000, 0, 0}, {42, 500, 1000, 0, 0} },

    // Not a weapon, so it carries an id of its own.
    { {900, 1, 35000, 0, 0}, {903, 5, 20000, 0, 0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0}, {0,0,0,0,0} },

    // The cabinet. Every one of these is once a map.
    { {35, 3, 250000, VIP_EMPEROR, 1},          // RPG-7
      {36, 2, 300000, VIP_EMPEROR, 1},          // the one that follows vehicles
      {37, 500, 150000, VIP_LEGENDARY, 1},      // Flamethrower
      {18, 2, 60000, VIP_ELITE, 1},             // Molotov
      {39, 2, 80000, VIP_ELITE, 1},             // Satchel charges, and the button
      {0,0,0,0,0} }
};

new const gPdsName[PDS_CATS][PDS_MAX_ITEMS][] =
{
    { "Health", "Armor", "", "", "", "" },
    { "Sniper Rifle", "Country Rifle", "", "", "", "" },
    { "AK-47", "M4", "", "", "", "" },
    { "Shotgun", "Sawn-Off Shotgun", "Combat Shotgun", "", "", "" },
    { "MP5", "Tec-9", "Micro SMG", "", "", "" },
    { "9mm", "Desert Eagle", "", "", "", "" },
    { "Nightstick", "Baseball Bat", "Knife", "Katana", "Chainsaw", "Fire Extinguisher" },
    { "Spike Strip", "Taser", "", "", "", "" },
    { "RPG-7", "Heat-Seeking RPG", "Flamethrower", "Molotov Cocktail", "Remote Mine", "" }
};

new pPdsCat[MAX_PLAYERS];       // the category they are looking at
new pPdsAt[MAX_PLAYERS];        // and which station it belongs to

// -----------------------------------------------------------------------------

stock PDS_Save()
{
    new File:f = fopen(PDS_FILE, io_write), line[110];

    if(!f) return 0;

    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gPdShop[c][2] == 0.0) continue;

        format(line, sizeof(line), "shop %d %f %f %f\r\n", c,
            gPdShop[c][0], gPdShop[c][1], gPdShop[c][2]);
        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock PDS_Rebuild()
{
    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gPdShopCP[c] != -1) { DestroyDynamicCP(gPdShopCP[c]); gPdShopCP[c] = -1; }

        // In the station's own world and interior, where the station is.
        if(gPdShop[c][2] != 0.0)
            gPdShopCP[c] = CreateDynamicCP(gPdShop[c][0], gPdShop[c][1], gPdShop[c][2],
                1.4, PD_WORLD_BASE + c, gPdInterior[c], -1, 30.0);
    }
    return 1;
}

stock PDS_Load()
{
    new File:f = fopen(PDS_FILE, io_read), line[110], what[8];
    new c, Float:x, Float:y, Float:z, read = 0;

    for(new i = 0; i < PD_CITIES; i++)
    {
        gPdShopCP[i] = -1;
        gPdShop[i][2] = 0.0;
    }

    if(f)
    {
        while(fread(f, line))
        {
            if(sscanf(line, "s[8]dfff", what, c, x, y, z)) continue;
            if(strcmp(what, "shop", true)) continue;
            if(c < 0 || c >= PD_CITIES) continue;

            gPdShop[c][0] = x, gPdShop[c][1] = y, gPdShop[c][2] = z;
            read++;
        }
        fclose(f);
    }

    PDS_Rebuild();

    printf("[PDSHOP] %d counters placed.", read);
    return read;
}

// -----------------------------------------------------------------------------
//                          once a map, and only once
// -----------------------------------------------------------------------------

// The name a purchase is remembered under. One per weapon, so a Molotov and a
// grenade are two separate allowances.
stock PDS_BoughtKey(cat, item, key[], size)
{
    format(key, size, "PdsBought_%d_%d", cat, item);
    return 1;
}

stock bool:PDS_HasBought(playerid, cat, item)
{
    new key[24];
    PDS_BoughtKey(cat, item, key, sizeof(key));

    return (GetPVarInt(playerid, key) != 0);
}

stock PDS_MarkBought(playerid, cat, item)
{
    new key[24];
    PDS_BoughtKey(cat, item, key, sizeof(key));

    SetPVarInt(playerid, key, 1);
    return 1;
}

// Called when the round moves to another city: everybody's allowance is new.
stock PDS_NewMap()
{
    new key[24];

    foreach(new i : Player)
        for(new c = 0; c < PDS_CATS; c++)
            for(new n = 0; n < PDS_MAX_ITEMS; n++)
            {
                PDS_BoughtKey(c, n, key, sizeof(key));
                DeletePVar(i, key);
            }

    return 1;
}

// -----------------------------------------------------------------------------
//                                 the panels
// -----------------------------------------------------------------------------

stock PDS_TierColour(tier)
{
    switch(tier)
    {
        case 1: return 0xFFFF00;    // Royal
        case 2: return 0x3BBD44;    // Prime
        case 3: return 0xDB881A;    // Elite
        case 4: return 0xFFD700;    // Legendary
        case 5: return 0xFF0000;    // Emperor
    }
    return 0xF6F6F6;
}

// A refusal that says what would have been needed, in that tier's own colour.
stock PDS_NeedTier(playerid, tier)
{
    new label[32], s[300];

    GetVipTierLabel(tier, label, sizeof(label));

    format(s, sizeof(s), "{F6F6F6}This item is for {%06x}%s{F6F6F6}%s only.\n\n"GREY_E"Your tier: %s",
        PDS_TierColour(tier), label, (tier == VIP_EMPEROR) ? ("") : (" or above"),
        (pPremium[playerid] > 0) ? ("see /vip") : ("none"));

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        ""ORANGE_E"server: "WHITE_E"VIP Weapons", s, "Cancel", "");
}

stock PDS_NoVip(playerid)
{
    new s[400];

    strcat(s, "{F6F6F6}You cannot access "WHITE_E"VIP Weapons{F6F6F6}.\n\n");
    strcat(s, ""GREY_E"NOTE: "WHITE_E"you must visit "LB_E""HOUSE_VIP_URL);

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        ""ORANGE_E"server: "WHITE_E"VIP Weapons", s, "Cancel", "");
}

stock PDS_ShowMenu(playerid)
{
    new s[300], row[60];

    for(new c = 0; c < PDS_CATS; c++)
    {
        format(row, sizeof(row), "%s%s\n",
            (c == PDS_CATS - 1) ? (""WHITE_E"") : (""WHITE_E""), gPdsCat[c]);
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, PDS_MENU, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"Police Equipment", s, "Select", "Close");
}

stock PDS_ShowItems(playerid, cat)
{
    if(cat < 0 || cat >= PDS_CATS) return 0;

    new s[700], row[160], title[80];

    pPdsCat[playerid] = cat;

    strcat(s, ""GREY_E"Item\tPrice\n");

    for(new i = 0; i < PDS_MAX_ITEMS; i++)
    {
        if(gPdsItem[cat][i][0] == 0) continue;

        // The Desert Eagle is not something a policeman carries in this mode.
        if(gPdsItem[cat][i][0] == 24) continue;

        new tag[40];
        tag[0] = EOS;

        if(gPdsItem[cat][i][3] > 0)
        {
            new label[32];
            GetVipTierLabel(gPdsItem[cat][i][3], label, sizeof(label));

            format(tag, sizeof(tag), " {%06x}(%s)", PDS_TierColour(gPdsItem[cat][i][3]), label);
        }

        format(row, sizeof(row), ""WHITE_E"%s%s\t"GREEN_E"$%s\n",
            gPdsName[cat][i], tag, ToCurrency(gPdsItem[cat][i][2]));

        strcat(s, row);
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s", gPdsCat[cat]);

    return ShowPlayerDialog(playerid, PDS_ITEMS, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Buy", "Back");
}

// The row a player clicked is not the row in the table, because the Desert
// Eagle is skipped and empty slots are skipped.
stock PDS_ItemAtRow(cat, row)
{
    new seen = 0;

    for(new i = 0; i < PDS_MAX_ITEMS; i++)
    {
        if(gPdsItem[cat][i][0] == 0) continue;
        if(gPdsItem[cat][i][0] == 24) continue;

        if(seen == row) return i;
        seen++;
    }
    return -1;
}

stock PDS_Buy(playerid, cat, item)
{
    new tier = gPdsItem[cat][item][3];

    // The cabinet at the bottom is shut to everybody without a tier at all.
    if(tier > 0 && pPremium[playerid] < 1) return PDS_NoVip(playerid);
    if(tier > 0 && pPremium[playerid] < tier) return PDS_NeedTier(playerid, tier);

    if(gPdsItem[cat][item][4] && PDS_HasBought(playerid, cat, item))
        return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Police Equipment",
            "{F6F6F6}You can buy this item next Map.", "Cancel", "");

    if(pCash[playerid] < gPdsItem[cat][item][2])
        return Error(playerid, "You cannot afford that.");

    // Health, and a refill for every gun already carried.
    if(gPdsItem[cat][item][0] == 901 || gPdsItem[cat][item][0] == 902)
    {
        if(pCash[playerid] < gPdsItem[cat][item][2]) return Error(playerid, "You cannot afford that.");

        GivePlayerCash(playerid, -gPdsItem[cat][item][2]);

        if(gPdsItem[cat][item][0] == 901) SetPlayerHealth(playerid, 100.0);
        else SetPlayerArmour(playerid, 100.0);

        PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);
        return PDS_ShowItems(playerid, cat);
    }

    // Three strips is as many as anybody carries.
    // 903 is the taser: not a weapon at all, the right to use /taser.
    if(gPdsItem[cat][item][0] == 903)
    {
        GivePlayerCash(playerid, -gPdsItem[cat][item][2]);

        SetPVarInt(playerid, "HasTaser", 1);

        PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);

        SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"Taser. "GREY_E"Stand next to a suspect and type "WHITE_E"/taser"GREY_E". He is on the ground for five seconds, and it charges for fifteen.");

        return 1;
    }

    if(gPdsItem[cat][item][0] == 900)
    {
        if(GetPVarInt(playerid, "Spikes") >= PDS_SPIKE_MAX)
            return Error(playerid, "You are already carrying three.");

        GivePlayerCash(playerid, -gPdsItem[cat][item][2]);
        SetPVarInt(playerid, "Spikes", GetPVarInt(playerid, "Spikes") + 1);

        PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);

        new st[120];
        format(st, sizeof(st), ""RED_E"Server: "WHITE_E"%d "GREY_E"spike strips. "WHITE_E"/spike "GREY_E"lays one down.",
            GetPVarInt(playerid, "Spikes"));

        SendClientMessage(playerid, COLOR_GREY, st);
        return PDS_ShowItems(playerid, cat);
    }

    GivePlayerCash(playerid, -gPdsItem[cat][item][2]);
    GivePlayerWeapon(playerid, gPdsItem[cat][item][0], gPdsItem[cat][item][1]);

    if(gPdsItem[cat][item][4]) PDS_MarkBought(playerid, cat, item);

    // No line in chat: the sound, the money and the weapon in hand say it.
    PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);

    return PDS_ShowItems(playerid, cat);
}

// -----------------------------------------------------------------------------
//                              hooks and commands
// -----------------------------------------------------------------------------

// Returns 1 when the checkpoint was the counter.
stock PDS_OnEnterCP(playerid, checkpointid)
{
    for(new c = 0; c < PD_CITIES; c++)
    {
        if(gPdShopCP[c] == -1 || checkpointid != gPdShopCP[c]) continue;

        // The counter is theirs. A robber standing on it is standing in a
        // police station, which is his business, but the till is not.
        if(GetPVarInt(playerid, "Cop") == 0)
        {
            SendClientMessage(playerid, COLOR_GREY,
                ""RED_E"Server: "GREY_E"This counter belongs to the police.");
            return 1;
        }

        pPdsAt[playerid] = c + 1;

        SendClientMessage(playerid, COLOR_GREY,
            ""RED_E">> Press "WHITE_E"H"RED_E" to Buy Police Equipment");
        return 1;
    }
    return 0;
}

stock PDS_OnLeaveCP(playerid, checkpointid)
{
    for(new c = 0; c < PD_CITIES; c++)
        if(gPdShopCP[c] != -1 && checkpointid == gPdShopCP[c]) pPdsAt[playerid] = 0;

    return 0;
}

// H, while standing on the mark.
stock PDS_OnKey(playerid)
{
    if(!pPdsAt[playerid]) return 0;
    if(GetPVarInt(playerid, "Cop") == 0) return 0;
    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return 0;

    PDS_ShowMenu(playerid);
    return 1;
}

stock PDS_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid == PDS_MENU)
    {
        if(!response) return 1;
        return PDS_ShowItems(playerid, listitem);
    }

    if(dialogid == PDS_ITEMS)
    {
        if(!response) return PDS_ShowMenu(playerid);

        new item = PDS_ItemAtRow(pPdsCat[playerid], listitem);
        if(item == -1) return 1;

        return PDS_Buy(playerid, pPdsCat[playerid], item);
    }

    return 0;
}

CMD:setpdshop(playerid)
{
    if(pAdmin[playerid] < PDS_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    new c = GetPVarInt(playerid, "PdCity") - 1;
    if(c < 0) return Error(playerid, "Use /pdinside <ls/sf/lv> first, so I know which station you mean.");

    GetPlayerPos(playerid, gPdShop[c][0], gPdShop[c][1], gPdShop[c][2]);
    gPdShop[c][2] -= 1.0;   // down to the floor they are standing on

    PDS_Save();
    PDS_Rebuild();

    new t[130];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"The "YELLOW_E"%s "WHITE_E"station counter is here.", gPdCityName[c]);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// -----------------------------------------------------------------------------
//                              the spike strips
// -----------------------------------------------------------------------------

#define PDS_SPIKES_MAX      30      // on the ground at once, server-wide

new gSpikeObj[PDS_SPIKES_MAX][2];   // one strip, with a slot spare
new Float:gSpikeAt[PDS_SPIKES_MAX][3];
new gSpikeUntil[PDS_SPIKES_MAX];
new gSpikeBy[PDS_SPIKES_MAX];

stock PDS_SpikeClear(i)
{
    if(!gSpikeUntil[i]) return 0;

    for(new h = 0; h < PDS_SPIKE_PIECES; h++)
    {
        if(!gSpikeObj[i][h]) continue;

        DestroyDynamicObject(gSpikeObj[i][h]);
        gSpikeObj[i][h] = 0;
    }

    gSpikeUntil[i] = 0;
    return 1;
}

// Every second: anything that has run out goes, and any wheel close enough to
// what is left loses its tyres.
forward PDS_SpikeTick();
public PDS_SpikeTick()
{
    new now = gettime();

    for(new i = 0; i < PDS_SPIKES_MAX; i++)
    {
        if(!gSpikeUntil[i]) continue;

        if(gSpikeUntil[i] < now) { PDS_SpikeClear(i); continue; }

        foreach(new p : Player)
        {
            new v = GetPlayerVehicleID(p);

            if(v < 1 || GetPlayerState(p) != PLAYER_STATE_DRIVER) continue;
            if(p == gSpikeBy[i]) continue;      // not your own

            new Float:x, Float:y, Float:z;
            GetVehiclePos(v, x, y, z);

            // The strip runs forward from where it was laid, so the reach is
            // its whole length rather than a circle round its start.
            if(VectorSize(x - gSpikeAt[i][0], y - gSpikeAt[i][1], z - gSpikeAt[i][2])
                > 9.0 + PDS_SPIKE_BITE) continue;

            new panels, doors, lights, tyres;
            GetVehicleDamageStatus(v, panels, doors, lights, tyres);

            if(tyres == 15) continue;           // already flat

            UpdateVehicleDamageStatus(v, panels, doors, lights, 15);
            GameTextForPlayer(p, "~r~TYRES BLOWN", 2500, 3);

            // Bulletproof tyres are proof against bullets. This was not one.
            SetPVarInt(p, "SpikedUntil", now + 4);
        }
    }
    return 1;
}

// Laid across the road in front of the officer, two metres wide.
CMD:spike(playerid)
{
    if(GetPVarInt(playerid, "Spikes") < 1)
        return Error(playerid, "You have no spike strips. Buy them at a station.");

    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
        return Error(playerid, "Not from a vehicle.");

    new slot = -1;
    for(new i = 0; i < PDS_SPIKES_MAX; i++) if(!gSpikeUntil[i]) { slot = i; break; }

    if(slot == -1) return Error(playerid, "There are too many strips on the road already.");

    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // From the feet outwards, along the way they are looking.
    gSpikeAt[slot][0] = x;
    gSpikeAt[slot][1] = y;
    gSpikeAt[slot][2] = z - 0.1;

    // Laid end to end along the line across the road, from one side to the
    // other, so there is no lane left to drive round it in.
    // How long one piece is, so the first one can start at the feet rather than
    // straddle them.
    new Float:len = 4.4;

    for(new h = 0; h < PDS_SPIKE_PIECES; h++)
    {
        new Float:ahead = (len / 2.0) + (float(h) * len);

        gSpikeObj[slot][h] = CreateDynamicObject(gSpikeModel,
            x - floatsin(a, degrees) * ahead,
            y + floatcos(a, degrees) * ahead,
            z - 0.9, 0.0, 0.0, a, GetPlayerVirtualWorld(playerid), -1, -1, 120.0);
    }

    printf("[SPIKE] by %d at %.1f %.1f %.1f world %d -> obj %d (%s) and %d (%s)",
        playerid, x, y, z - 0.1, GetPlayerVirtualWorld(playerid),
        gSpikeObj[slot][0], IsValidDynamicObject(gSpikeObj[slot][0]) ? ("ok") : ("INVALID"),
        gSpikeObj[slot][1], IsValidDynamicObject(gSpikeObj[slot][1]) ? ("ok") : ("INVALID"));

    gSpikeUntil[slot] = gettime() + PDS_SPIKE_LIFE;
    gSpikeBy[slot] = playerid;

    SetPVarInt(playerid, "Spikes", GetPVarInt(playerid, "Spikes") - 1);

    new t[130];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Strip down. "GREY_E"%d seconds, %d left.",
        PDS_SPIKE_LIFE, GetPVarInt(playerid, "Spikes"));

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}

// Until one of them is seen to render, the model is worth being able to change
// without a recompile.
CMD:spikemodel(playerid, params[])
{
    if(pAdmin[playerid] < PDS_STAFF_LEVEL)
        return Error(playerid, "You are not authorized to use this command!");

    new m;

    if(sscanf(params, "d", m))
    {
        new t[120];
        format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Spike model is "YELLOW_E"%d"WHITE_E". "GREY_E"Try 2899, 2892, 1593, 2900.", gSpikeModel);

        return SendClientMessage(playerid, COLOR_GREY, t);
    }

    gSpikeModel = m;

    new t[110];
    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Spike model is now "YELLOW_E"%d"WHITE_E".", m);

    SendClientMessage(playerid, COLOR_GREY, t);
    return 1;
}
