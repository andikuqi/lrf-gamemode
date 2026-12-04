// =============================================================================
//                      The black market: boxes and what they cost
// =============================================================================
// A gun dealer buys crates at the arms house and carries them until somebody
// wants one. He can hold ten, all of one kind -- a man walking around with the
// whole catalogue is a shop, not a dealer.
//
// What makes it a decision rather than a tax: selling to a clean buyer costs
// nothing, selling to somebody already wanted puts three stars on the dealer.
// He can see which he is dealing with before he agrees, because a wanted name
// is coloured -- yellow, orange, red -- by the arrest code.

#define DEAL_PROMPT_TD      0
#define DEAL_MAX_BOXES      10
#define DEAL_REACH          1.5     // how close a buyer has to stand

#define DEAL_KINDS          5

#define DIALOG_GUNBOX       4720
#define DIALOG_DRUGBOX      4721

// Mini one, two, three, then the two that need VIP.
new const gBoxName[DEAL_KINDS][] =
{
    "Mini Box 1", "Mini Box 2", "Mini Box 3", "Full Box 1", "Full Box 2"
};

// weapon, ammo -- four slots, 0 where a box carries fewer.
new const gBoxGun[DEAL_KINDS][4][2] =
{
    {{29, 350}, {27, 45},  {9, 1},    {0, 0}},      // MP5, Combat, Chainsaw
    {{30, 550}, {28, 450}, {22, 120}, {0, 0}},      // AK-47, Uzi, Pistol
    {{31, 350}, {32, 350}, {25, 30},  {0, 0}},      // M4, Tec-9, Shotgun
    {{34, 40},  {31, 750}, {26, 150}, {4, 1}},      // Sniper, M4, Sawn-off, Knife
    {{34, 40},  {30, 750}, {28, 550}, {9, 1}}       // Sniper, AK-47, Uzi, Chainsaw
};

// What the dealer pays, and what he asks. The gap is his living; the second
// number is what keeps Ammu-Nation worth walking into -- a box undercuts the
// counter without making it pointless.
new const gBoxBuy[DEAL_KINDS]  = {12000, 12000, 12000, 40000, 40000};
new const gBoxSell[DEAL_KINDS] = {25000, 25000, 25000, 75000, 75000};

// The last two are VIP only.
#define DEAL_FIRST_FULL     3

#define DEAL_TD_X           17.0
#define DEAL_TD_Y           232.0   // just above the middle of the screen
#define DEAL_TD_LX          0.26
#define DEAL_TD_LY          1.25
#define DEAL_TD_WRAP        34      // characters before it becomes two lines

// Roughly how wide a character is on screen at that letter size. Measured off
// the prompt in the screenshots rather than worked out; it only has to be close
// enough that the box does not cut a word or trail off into black.
#define DEAL_TD_CHARW       15.0

new PlayerText:gDealTD[MAX_PLAYERS];
new bool:gDealTDUp[MAX_PLAYERS];
new gDealShown[MAX_PLAYERS];        // so the same line is not pushed every tick

// The trade written over a dealer's head. Declared up here with the rest of
// the per-player state, because the disconnect tidy-up runs long before the
// code that puts them up.
new Text3D:gRoleLbl[MAX_PLAYERS];
new gRoleLblUp[MAX_PLAYERS];        // 0 none, otherwise which word is up

// -----------------------------------------------------------------------------
//                        the grey box near the corner
// -----------------------------------------------------------------------------
// The one from the screenshot: dark panel, white text, sitting above the
// minimap where a prompt is read without looking away from what you are doing.

stock Deal_TDMake(playerid)
{
    if(gDealTDUp[playerid]) return 0;

    gDealTD[playerid] = CreatePlayerTextDraw(playerid, DEAL_TD_X, DEAL_TD_Y, "_");

    PlayerTextDrawFont(playerid, gDealTD[playerid], 1);
    PlayerTextDrawLetterSize(playerid, gDealTD[playerid], DEAL_TD_LX, DEAL_TD_LY);
    PlayerTextDrawColor(playerid, gDealTD[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, gDealTD[playerid], 0);
    PlayerTextDrawSetShadow(playerid, gDealTD[playerid], 0);
    PlayerTextDrawUseBox(playerid, gDealTD[playerid], 1);
    PlayerTextDrawBoxColor(playerid, gDealTD[playerid], 0x00000099);
    PlayerTextDrawTextSize(playerid, gDealTD[playerid], 250.0, 0.0);

    gDealTDUp[playerid] = true;
    gDealShown[playerid] = 0;
    return 1;
}

// The longest line in the string, not counting the colour codes, which take
// three characters each and draw nothing.
// Where the ~...~ run starting at i ends, or -1 if it does not close. Steps
// over colour codes and key tokens alike when measuring, because neither one
// takes the room its characters suggest.
stock Deal_TokenEnd(const text[], i)
{
    if(text[i] != '~') return -1;

    for(new k = i + 1; text[k] && k <= i + 30; k++)
        if(text[k] == '~') return k;

    return -1;
}

stock Deal_Longest(const text[])
{
    new longest = 0, n = 0;

    for(new i = 0; text[i]; i++)
    {
        new e = Deal_TokenEnd(text, i);

        if(e != -1)
        {
            // ~n~ ends a line. A colour takes no room at all. A key token --
            // ~k~~VEHICLE_ENTER_EXIT~ -- draws as the player's own key, so it
            // is counted as the few characters a key name really is.
            if(text[i + 1] == 'n' && e == i + 2)
            {
                if(n > longest) longest = n;
                n = 0;
            }
            else if(e > i + 2) n += 5;

            i = e;
            continue;
        }
        n++;
    }

    if(n > longest) longest = n;
    return longest;
}

// Breaks a long prompt at the space nearest its middle, so the two lines come
// out about even rather than one word hanging under a full one.
stock Deal_Wrap(const text[], out[], len)
{
    new n = strlen(text);

    // Measured as it draws, not as it is stored.
    if(Deal_Longest(text) <= DEAL_TD_WRAP)
    {
        format(out, len, "%s", text);
        return 1;
    }

    new mid = n / 2, best = -1;

    for(new i = 0; text[i]; i++)
    {
        if(text[i] != ' ') continue;
        // No abs() in this compiler's library, so the distance is squared
        // instead -- the nearest space is the nearest space either way.
        new da = (i - mid) * (i - mid), db = (best - mid) * (best - mid);

        if(best == -1 || da < db) best = i;
    }

    if(best == -1)
    {
        format(out, len, "%s", text);
        return 1;
    }

    new head[160], k = best;

    if(k > 159) k = 159;

    for(new i = 0; i < k; i++) head[i] = text[i];

    head[k] = EOS;

    format(out, len, "%s~n~%s", head, text[best + 1]);
    return 2;
}

// Takes the box down and keeps it down for a while. Called the moment a key
// is pressed, with the same cooldown that key is under -- so the prompt comes
// back exactly when pressing it would do something again.
stock Deal_PromptMute(playerid, ms)
{
    SetPVarInt(playerid, "PromptMute", GetTickCount() + ms);
    Deal_PromptHide(playerid);
    return 1;
}

stock Deal_Prompt(playerid, text[], key)
{
    new till = GetPVarInt(playerid, "PromptMute");

    if(till)
    {
        if(GetTickCount() < till)
        {
            Deal_PromptHide(playerid);
            return 0;
        }

        DeletePVar(playerid, "PromptMute");
    }

    Deal_TDMake(playerid);

    // Nothing changed, so nothing is sent.
    if(gDealShown[playerid] == key) return 1;

    gDealShown[playerid] = key;

    new shown[220];

    Deal_Wrap(text, shown, sizeof(shown));

    // A shown player textdraw does not take a new size, so it goes down first.
    PlayerTextDrawHide(playerid, gDealTD[playerid]);

    PlayerTextDrawSetString(playerid, gDealTD[playerid], shown);

    PlayerTextDrawTextSize(playerid, gDealTD[playerid],
        DEAL_TD_X + float(Deal_Longest(shown)) * DEAL_TD_LX * DEAL_TD_CHARW + 10.0, 0.0);

    PlayerTextDrawShow(playerid, gDealTD[playerid]);
    return 1;
}

stock Deal_PromptHide(playerid)
{
    if(!gDealTDUp[playerid] || !gDealShown[playerid]) return 0;

    gDealShown[playerid] = 0;
    PlayerTextDrawHide(playerid, gDealTD[playerid]);
    return 1;
}

stock Deal_OnDisconnect(playerid)
{
    if(!gDealTDUp[playerid]) return 0;

    PlayerTextDrawHide(playerid, gDealTD[playerid]);
    PlayerTextDrawDestroy(playerid, gDealTD[playerid]);

    gDealTDUp[playerid] = false;
    gDealShown[playerid] = 0;

    if(gRoleLblUp[playerid])
    {
        DestroyDynamic3DTextLabel(gRoleLbl[playerid]);
        gRoleLblUp[playerid] = 0;
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                              what he is carrying
// -----------------------------------------------------------------------------

stock Deal_Columns()
{
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN box_kind INT NOT NULL DEFAULT -1", false);
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN box_count INT NOT NULL DEFAULT 0", false);
    return 1;
}

stock Deal_Save(playerid)
{
    if(pRegID[playerid] < 1) return 0;

    new q[160];

    format(q, sizeof(q), "UPDATE players SET box_kind=%d, box_count=%d WHERE reg_id=%d",
        GetPVarInt(playerid, "BoxKind") - 1, GetPVarInt(playerid, "BoxCount"), pRegID[playerid]);

    MySQL_updateQuery(q);
    return 1;
}

stock Deal_Load(playerid)
{
    if(pRegID[playerid] < 1) return 0;

    new q[140];

    format(q, sizeof(q), "SELECT box_kind, box_count FROM players WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() < 1) return 0;

    // Kept one higher than the real thing, so that "nothing" is a plain zero.
    SetPVarInt(playerid, "BoxKind", cache_get_field_content_int(0, "box_kind") + 1);
    SetPVarInt(playerid, "BoxCount", cache_get_field_content_int(0, "box_count"));
    return 1;
}

stock Deal_Kind(playerid) return GetPVarInt(playerid, "BoxKind") - 1;
stock Deal_Count(playerid) return GetPVarInt(playerid, "BoxCount");

// -----------------------------------------------------------------------------
//                             buying at the counter
// -----------------------------------------------------------------------------

stock Deal_ShowCounter(playerid)
{
    new s[700], row[130], have = Deal_Count(playerid), kind = Deal_Kind(playerid);

    format(row, sizeof(row), ""GREY_E"Box\tHolds\tPrice\n");
    strcat(s, row);

    for(new i = 0; i < DEAL_KINDS; i++)
    {
        new tag[40];

        tag[0] = EOS;

        if(i >= DEAL_FIRST_FULL) format(tag, sizeof(tag), " "PURPLE_E"(VIP)");

        format(row, sizeof(row), ""WHITE_E"%s%s\t"GREY_E"%d guns\t"GREEN_E"$%s\n",
            gBoxName[i], tag, (i >= DEAL_FIRST_FULL) ? (4) : (3), ToCurrency(gBoxBuy[i]));

        strcat(s, row);
    }

    new title[110];

    if(have > 0)
        format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Arms  "GREY_E"(carrying %d %s)", have, gBoxName[kind]);
    else
        format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Arms");

    return ShowPlayerDialog(playerid, DIALOG_GUNBOX, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Buy", "Close");
}

stock Deal_OnCounter(playerid, listitem)
{
    // A policeman does not buy from the black market. There was a system for
    // catching one who tried; not being able to is simpler and harder to argue
    // with.
    if(GetPVarInt(playerid, "Cop") != 0)
        return Error(playerid, "A police officer cannot buy from here.");

    if(listitem < 0 || listitem >= DEAL_KINDS) return 1;

    if(listitem >= DEAL_FIRST_FULL && pPremium[playerid] < 2)
        return Error(playerid, "The full boxes are for VIP. Check /vip.");

    new have = Deal_Count(playerid), kind = Deal_Kind(playerid);

    // One kind at a time: a dealer carrying the whole catalogue is a shop.
    if(have > 0 && kind != listitem)
    {
        new e[170];

        format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"You are carrying %s. Sell those before taking a different kind.", gBoxName[kind]);
        return SendClientMessage(playerid, COLOR_GREY3, e);
    }

    if(have >= DEAL_MAX_BOXES)
        return Error(playerid, "Ten is as many as anybody will carry.");

    if(pCash[playerid] < gBoxBuy[listitem])
    {
        new e[150];

        format(e, sizeof(e), ""RED_E"Server: "WHITE_E"That costs "GREEN_E"$%s"WHITE_E" and you have "GREEN_E"$%s"WHITE_E".",
            ToCurrency(gBoxBuy[listitem]), ToCurrency(pCash[playerid]));

        return SendClientMessage(playerid, COLOR_GREY, e);
    }

    GivePlayerCash(playerid, -gBoxBuy[listitem]);

    SetPVarInt(playerid, "BoxKind", listitem + 1);
    SetPVarInt(playerid, "BoxCount", have + 1);
    Deal_Save(playerid);

    // Same as the drugs: the counter says it in its title.
    return Deal_ShowCounter(playerid);
}

// -----------------------------------------------------------------------------
//                               selling in the street
// -----------------------------------------------------------------------------

// The nearest dealer with something to sell, or INVALID_PLAYER_ID.
stock Deal_SellerNear(playerid)
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    foreach(new i : Player)
    {
        if(i == playerid) continue;
        if(GetPVarInt(i, "Robber") != 3) continue;      // gun dealers only
        if(Deal_Count(i) < 1) continue;
        if(GetPlayerVirtualWorld(i) != GetPlayerVirtualWorld(playerid)) continue;
        if(GetPlayerInterior(i) != GetPlayerInterior(playerid)) continue;

        new Float:tx, Float:ty, Float:tz;

        GetPlayerPos(i, tx, ty, tz);

        if(VectorSize(x - tx, y - ty, z - tz) <= DEAL_REACH) return i;
    }
    return INVALID_PLAYER_ID;
}

stock Deal_OnUpdate(playerid)
{
    new sel = Deal_SellerNear(playerid);

    if(sel == INVALID_PLAYER_ID) return 0;

    new kind = Deal_Kind(sel), t[140];

    format(t, sizeof(t), "LALT Buy %s: $%s", gBoxName[kind], ToCurrency(gBoxSell[kind]));

    // The key is the seller and the kind: the line only changes when one does.
    return Deal_Prompt(playerid, t, (sel + 1) * 100 + kind + 1);
}

stock Deal_OnKey(playerid, newkeys)
{
    if(!(newkeys & KEY_WALK)) return 0;

    new sel = Deal_SellerNear(playerid);

    if(sel == INVALID_PLAYER_ID) return 0;

    // A dealer does not buy from a dealer.
    if(GetPVarInt(playerid, "Robber") == 3)
        return Error(playerid, "Cannot buy from another gun dealer.");

    new kind = Deal_Kind(sel), price = gBoxSell[kind];

    if(pCash[playerid] < price)
    {
        GameTextForPlayer(playerid, "~r~NOT ENOUGH MONEY", 3000, 5);
        return 1;
    }

    GivePlayerCash(playerid, -price);
    GivePlayerCash(sel, price);

    for(new g = 0; g < 4; g++)
    {
        if(!gBoxGun[kind][g][0]) break;

        GivePlayerWeapon(playerid, gBoxGun[kind][g][0], gBoxGun[kind][g][1]);
    }

    SetPVarInt(sel, "BoxCount", Deal_Count(sel) - 1);

    if(Deal_Count(sel) < 1) SetPVarInt(sel, "BoxKind", 0);

    Deal_Save(sel);

    // Arming a man the police already want makes you one of them.
    new w = GetPlayerWantedLevel(playerid);

    if(w >= 3)
    {
        // A cop buying on the black market is a bent cop; the star is meant.
        Wanted_AllowCop(sel);
        SetPlayerWantedLevel(sel, 3);

        SendClientMessage(sel, COLOR_GREY,
            ""RED_E"Server: "GREY_E"You armed a wanted man. Three stars on you.");

        // Nothing on the radio. He has his three stars and he knows what for;
        // reading his name and his street out to the men hunting him as well
        // made selling to a wanted man a thing nobody could do twice.
        //
        // (The line also carried a ~n~, which is a gametext newline and
        // printed as those three characters in the middle of the sentence.)
    }

    new t[170];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"for "GREEN_E"$%s"GREY_E".", gBoxName[kind], ToCurrency(price));
    SendClientMessage(playerid, COLOR_GREY, t);

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"Sold a %s to "WHITE_E"%s(%d)"GREY_E". "WHITE_E"%d"GREY_E" left.",
        gBoxName[kind], pName[playerid], playerid, Deal_Count(sel));

    SendClientMessage(sel, COLOR_GREY, t);

    Deal_PromptHide(playerid);
    return 1;
}

CMD:i(playerid) return cmd_inventory(playerid);
CMD:inventory(playerid)
{
    new have = Deal_Count(playerid);

    // Nothing said. This used to be a red ERROR line, and it turned up in the
    // middle of other things for a command nobody had meant to run.
    if(have < 1) return 1;

    new kind = Deal_Kind(playerid), s[500], row[120];

    format(row, sizeof(row), ""WHITE_E"%s "GREY_E"x"WHITE_E"%d"GREY_E", worth "GREEN_E"$%s"GREY_E" each.\n\n",
        gBoxName[kind], have, ToCurrency(gBoxSell[kind]));

    strcat(s, row);
    strcat(s, ""GREY_E"Each one holds:\n");

    for(new g = 0; g < 4; g++)
    {
        if(!gBoxGun[kind][g][0]) break;

        new wname[32];

        GetWeaponName(gBoxGun[kind][g][0], wname, sizeof(wname));

        format(row, sizeof(row), ""WHITE_E"%s "GREY_E"with %d rounds\n", wname, gBoxGun[kind][g][1]);


        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        ""ORANGE_E"server: "WHITE_E"Inventory", s, "Close", "");
}


// -----------------------------------------------------------------------------
//                                  the drugs
// -----------------------------------------------------------------------------
// Two kinds, four boxes of each is as much as anybody carries, and one kind at
// a time -- the same rule the guns follow, and for the same reason.

#define DRUG_KINDS          7
#define DRUG_MAX_BOXES      4

new const gDrugName[DRUG_KINDS][] =
{
    "Weed Box", "Cocaine Box", "Crack Box", "Meth Box",
    "Opium Box", "Heroin Box", "Fentanyl Box"
};

// What a box holds, what the dealer pays for it, and what he asks in the
// street. The ladder runs one way the whole length of it: fewer packets in
// a box, more money in each, and more on him to lose when he is caught.
// Weed is the volume trade at the bottom; fentanyl is two packets worth
// more than a whole box of weed.
new const gDrugPackets[DRUG_KINDS] = {    10,     6,     7,     5,     4,     3,      2 };
new const gDrugBuy[DRUG_KINDS]     = {  8000, 15000, 17000, 20000, 26000, 34000,  45000 };
new const gDrugSell[DRUG_KINDS]    = { 18000, 34000, 38000, 46000, 60000, 80000, 110000 };

stock Deal_DrugColumns()
{
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN drug_kind INT NOT NULL DEFAULT -1", false);
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN drug_count INT NOT NULL DEFAULT 0", false);
    return 1;
}

stock Deal_DrugSave(playerid)
{
    if(pRegID[playerid] < 1) return 0;

    new q[160];

    format(q, sizeof(q), "UPDATE players SET drug_kind=%d, drug_count=%d WHERE reg_id=%d",
        GetPVarInt(playerid, "DrugKind") - 1, GetPVarInt(playerid, "DrugCount"), pRegID[playerid]);

    MySQL_updateQuery(q);
    return 1;
}

stock Deal_DrugLoad(playerid)
{
    if(pRegID[playerid] < 1) return 0;

    new q[140];

    format(q, sizeof(q), "SELECT drug_kind, drug_count FROM players WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() < 1) return 0;

    SetPVarInt(playerid, "DrugKind", cache_get_field_content_int(0, "drug_kind") + 1);
    SetPVarInt(playerid, "DrugCount", cache_get_field_content_int(0, "drug_count"));
    return 1;
}

stock Deal_DrugKind(playerid) return GetPVarInt(playerid, "DrugKind") - 1;
stock Deal_DrugCount(playerid) return GetPVarInt(playerid, "DrugCount");


// -----------------------------------------------------------------------------
//                        the packet changes hands
// -----------------------------------------------------------------------------
// A dealer buys a box at the counter and sells it in the street, the same way
// the gun dealers work. What is different is what the buyer walks away with:
// not a weapon that is used and gone, but the box itself, which he can carry
// back to the factory and sell on.
//
// So there are three prices and two profits. The dealer earns the difference
// between the counter and the street; the man in the street earns the
// difference between the street and the factory.
//
// The factory does not buy from dealers. If it did, a dealer would take a box
// off the counter, walk it back through the same door and pocket the lot
// without ever meeting anybody -- and the street, which is the whole point of
// the side, would never be used.

#define DRUG_FACTORY_OVER   15000   // what the factory pays over the street

stock Deal_FactoryPays(kind) return gDrugSell[kind] + DRUG_FACTORY_OVER;


// -----------------------------------------------------------------------------
//                       what dealing costs the man doing it
// -----------------------------------------------------------------------------
// Selling in the street is a crime and it shows on the seller, not the buyer.
// Selling to somebody the police already want is a worse one, and it starts at
// three stars rather than climbing to them.
//
// Carrying a packet is not a crime. Selling it to the factory is -- and for a
// policeman or a lawyer it is the end of a career rather than a fine, so the
// first time is only ever a suspicion and the second is a name over his head.

new Text3D:gWantedLbl[MAX_PLAYERS];
new gWantedLblUp[MAX_PLAYERS];

// The red word over a bent officer. It stays until his record is clean again.
stock Deal_MarkWanted(playerid)
{
    if(gWantedLblUp[playerid]) return 0;

    gWantedLbl[playerid] = CreateDynamic3DTextLabel("WANTED!", 0xFF0000FF,
        0.0, 0.0, 0.4, 30.0, playerid, INVALID_VEHICLE_ID, 1);

    gWantedLblUp[playerid] = 1;
    return 1;
}

stock Deal_UnmarkWanted(playerid)
{
    if(!gWantedLblUp[playerid]) return 0;

    DestroyDynamic3DTextLabel(gWantedLbl[playerid]);
    gWantedLblUp[playerid] = 0;
    return 1;
}

// -----------------------------------------------------------------------------
//                       what a man does, over his head
// -----------------------------------------------------------------------------
// Only the trades: a robber is not labelled, because a robber who has not done
// anything yet is exactly a man in the street and that is the point of him.

stock Deal_RoleTag(playerid, out[], len)
{
    out[0] = EOS;

    if(InDM[playerid] != 13) return 0;
    if(GetPVarInt(playerid, "Cop") != 0) return 0;

    if(GetPVarInt(playerid, "Lawyer") != 0)
    {
        format(out, len, "Lawyer");
        return 3;
    }

    switch(GetPVarInt(playerid, "Robber"))
    {
        case 2: { format(out, len, "Drug Dealer"); return 1; }
        case 3: { format(out, len, "Guns Dealer"); return 2; }
    }
    return 0;
}

// Put up, changed and taken down as the man changes sides. Called once a
// second rather than from the join code, because a side is set in a dozen
// places and one of them would always be missed.
stock Deal_RoleLabel(playerid)
{
    new tag[16], kind = Deal_RoleTag(playerid, tag, sizeof(tag));

    if(gRoleLblUp[playerid] == kind) return 0;

    if(gRoleLblUp[playerid])
    {
        DestroyDynamic3DTextLabel(gRoleLbl[playerid]);
        gRoleLblUp[playerid] = 0;
    }

    if(!kind) return 1;

    // Higher than the WANTED word, so a wanted dealer wears both without one
    // sitting on the other.
    gRoleLbl[playerid] = CreateDynamic3DTextLabel(tag, 0xFFFFFFFF,
        0.0, 0.0, 0.7, 30.0, playerid, INVALID_VEHICLE_ID, 1);

    gRoleLblUp[playerid] = kind;
    return 1;
}

// What the radio calls him.
stock Deal_RoleWord(playerid, out[], len)
{
    if(GetPVarInt(playerid, "Cop") == 2) format(out, len, "Swat Sergeant");
    else if(GetPVarInt(playerid, "Cop") != 0) format(out, len, "Officer");
    else if(GetPVarInt(playerid, "Lawyer") != 0) format(out, len, "Lawyer");
    else format(out, len, "Suspect");

    return 1;
}

stock Deal_Stars(playerid, want)
{
    new w = want;

    if(w > 6) w = 6;

    Wanted_AllowCop(playerid);
    SetPlayerWantedLevel(playerid, w);

    // The colour tick repaints on a change; this saves it the second.
    DeletePVar(playerid, "ArrWanted");
    Arr_WantedColour(playerid);
    return w;
}

// The street: the seller wears it.
stock Deal_DrugSellerWanted(sel, buyerw)
{
    new w = GetPlayerWantedLevel(sel), hard = (buyerw >= 3);

    // Supplying a wanted criminal starts at three; everything else climbs.
    if(hard && w < 3) w = 3;
    else w = w + 1;

    Deal_Stars(sel, w);

    // Nor for a packet. Same reasoning as the guns above: the stars are the
    // punishment, and a dealer whose every sale is announced is a dealer with
    // one sale in him.
    #pragma unused hard

    return 1;
}

// The factory: whoever walked the packet back in.
stock Deal_FactoryWanted(playerid)
{
    new bent = (GetPVarInt(playerid, "Cop") != 0 || GetPVarInt(playerid, "Lawyer") != 0);

    if(!bent)
    {
        // The star is the whole of it now. Nothing on the radio.
        Deal_Stars(playerid, GetPlayerWantedLevel(playerid) + 1);
        return 1;
    }

    // A badge or a licence. Once is a rumour; twice is a fact.
    new n = GetPVarInt(playerid, "DrugSeen") + 1;

    SetPVarInt(playerid, "DrugSeen", n);

    if(n == 1)
    {
        // He is told, and only he is told. The counter still runs underneath:
        // once is a rumour, twice is a record.
        SendClientMessage(playerid, COLOR_GREY,
            ""RED_E"Server: "WHITE_E"Somebody saw you. "GREY_E"Once is a rumour. Do it again and it is a record.");

        return 1;
    }

    new w = GetPlayerWantedLevel(playerid);

    // Caught for the second time: three, whatever he had. After that it climbs
    // one at a time like everybody else.
    if(n == 2) w = 3;
    else w = (w < 3) ? (3) : (w + 1);

    Deal_Stars(playerid, w);
    Deal_MarkWanted(playerid);

    // Three stars, and the only person told is him. If the round ever needs
    // to know which officer is dealing, this is the line to bring back.
    GameTextForPlayer(playerid, "~r~WANTED!", 4000, 5);
    return 1;
}

// The nearest drug dealer with something to sell.
stock Deal_DrugSellerNear(playerid)
{
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    foreach(new i : Player)
    {
        if(i == playerid) continue;
        if(GetPVarInt(i, "Robber") != 2) continue;      // drug dealers only
        if(Deal_DrugCount(i) < 1) continue;
        if(GetPlayerVirtualWorld(i) != GetPlayerVirtualWorld(playerid)) continue;
        if(GetPlayerInterior(i) != GetPlayerInterior(playerid)) continue;

        new Float:tx, Float:ty, Float:tz;

        GetPlayerPos(i, tx, ty, tz);

        if(VectorSize(x - tx, y - ty, z - tz) <= DEAL_REACH) return i;
    }
    return INVALID_PLAYER_ID;
}

stock Deal_DrugOnUpdate(playerid)
{
    // A man already carrying one kind cannot take another, so he is not
    // offered one.
    new have = Deal_DrugCount(playerid), mine = Deal_DrugKind(playerid);

    new sel = Deal_DrugSellerNear(playerid);

    if(sel == INVALID_PLAYER_ID) return 0;

    new kind = Deal_DrugKind(sel);

    if(have > 0 && mine != kind) return 0;

    new t[140];

    format(t, sizeof(t), "LALT Buy %s: $%s", gDrugName[kind], ToCurrency(gDrugSell[kind]));

    Deal_Prompt(playerid, t, (sel + 1) * 1000 + kind + 1);
    return 1;
}

stock Deal_DrugOnKey(playerid, newkeys)
{
    if(!(newkeys & KEY_WALK)) return 0;

    new sel = Deal_DrugSellerNear(playerid);

    if(sel == INVALID_PLAYER_ID) return 0;

    if(GetPVarInt(playerid, "Robber") == 2)
        return Error(playerid, "Cannot buy from another drug dealer.");

    new kind = Deal_DrugKind(sel), price = gDrugSell[kind];
    new have = Deal_DrugCount(playerid), mine = Deal_DrugKind(playerid);

    if(have > 0 && mine != kind)
    {
        new e[170];

        format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"You are carrying %s. Sell those before taking a different kind.",
            gDrugName[mine]);

        return SendClientMessage(playerid, COLOR_GREY, e);
    }

    if(pCash[playerid] < price)
    {
        GameTextForPlayer(playerid, "~r~NOT ENOUGH MONEY", 3000, 5);
        return 1;
    }

    GivePlayerCash(playerid, -price);
    GivePlayerCash(sel, price);

    // The box itself moves across; that is what makes the next sale possible.
    SetPVarInt(playerid, "DrugKind", kind + 1);
    SetPVarInt(playerid, "DrugCount", have + 1);
    Deal_DrugSave(playerid);

    SetPVarInt(sel, "DrugCount", Deal_DrugCount(sel) - 1);

    if(Deal_DrugCount(sel) < 1) SetPVarInt(sel, "DrugKind", 0);

    Deal_DrugSave(sel);

    new t[200];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%s "GREY_E"for "GREEN_E"$%s"GREY_E". The factory pays "GREEN_E"$%s"GREY_E" for it.",
        gDrugName[kind], ToCurrency(price), ToCurrency(Deal_FactoryPays(kind)));

    SendClientMessage(playerid, COLOR_GREY, t);

    format(t, sizeof(t), ""RED_E"Server: "GREY_E"Sold a %s to "WHITE_E"%s(%d)"GREY_E". "WHITE_E"%d"GREY_E" left.",
        gDrugName[kind], pName[playerid], playerid, Deal_DrugCount(sel));

    SendClientMessage(sel, COLOR_GREY, t);

    // The buyer's record decides what this costs the seller.
    Deal_DrugSellerWanted(sel, GetPlayerWantedLevel(playerid));

    Deal_PromptHide(playerid);
    return 1;
}

// The second counter inside the factory: everything he is carrying, at once.
stock Deal_SellToFactory(playerid)
{
    new have = Deal_DrugCount(playerid);

    if(have < 1) return Error(playerid, "You are carrying nothing to sell.");

    // The men who buy at the counter sell in the street. Letting them sell
    // back here would be a circle with money in it and nobody in the way.
    if(GetPVarInt(playerid, "Robber") == 2)
        return Error(playerid, "The factory does not buy from its own dealers. Sell it in the street.");

    new kind = Deal_DrugKind(playerid), each = Deal_FactoryPays(kind);
    new paid = each * have;

    GivePlayerCash(playerid, paid);

    SetPVarInt(playerid, "DrugKind", 0);
    SetPVarInt(playerid, "DrugCount", 0);
    Deal_DrugSave(playerid);

    new t[210];

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"%d %s "GREY_E"at "GREEN_E"$%s "GREY_E"each. "GREEN_E"$%s "GREY_E"paid.",
        have, gDrugName[kind], ToCurrency(each), ToCurrency(paid));

    SendClientMessage(playerid, COLOR_GREY, t);

    GameTextForPlayer(playerid, "~g~SOLD TO THE FACTORY", 3000, 5);

    Deal_FactoryWanted(playerid);
    return 1;
}

stock Deal_ShowDrugCounter(playerid)
{
    new s[500], row[130], have = Deal_DrugCount(playerid), kind = Deal_DrugKind(playerid);

    strcat(s, ""GREY_E"Box\tHolds\tPrice\n");

    for(new i = 0; i < DRUG_KINDS; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%s\t"GREY_E"%d packets\t"GREEN_E"$%s\n",
            gDrugName[i], gDrugPackets[i], ToCurrency(gDrugBuy[i]));

        strcat(s, row);
    }

    new title[110];

    if(have > 0)
        format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Supply  "GREY_E"(carrying %d %s)", have, gDrugName[kind]);
    else
        format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Supply");

    return ShowPlayerDialog(playerid, DIALOG_DRUGBOX, DIALOG_STYLE_TABLIST_HEADERS,
        title, s, "Buy", "Close");
}

stock Deal_OnDrugCounter(playerid, listitem)
{
    if(listitem < 0 || listitem >= DRUG_KINDS) return 1;

    new have = Deal_DrugCount(playerid), kind = Deal_DrugKind(playerid);

    if(have > 0 && kind != listitem)
    {
        new e[180];

        format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"You are carrying %s. Sell those before taking a different kind.", gDrugName[kind]);
        return SendClientMessage(playerid, COLOR_GREY3, e);
    }

    if(have >= DRUG_MAX_BOXES)
        return Error(playerid, "Four boxes is as much as anybody carries.");

    if(pCash[playerid] < gDrugBuy[listitem])
    {
        new e[150];

        format(e, sizeof(e), ""RED_E"Server: "WHITE_E"That costs "GREEN_E"$%s"WHITE_E" and you have "GREEN_E"$%s"WHITE_E".",
            ToCurrency(gDrugBuy[listitem]), ToCurrency(pCash[playerid]));

        return SendClientMessage(playerid, COLOR_GREY, e);
    }

    GivePlayerCash(playerid, -gDrugBuy[listitem]);

    SetPVarInt(playerid, "DrugKind", listitem + 1);
    SetPVarInt(playerid, "DrugCount", have + 1);
    Deal_DrugSave(playerid);

    // Nothing in chat: the counter reopens with what he is carrying in its
    // own title, which is the same fact one line higher up the screen.
    return Deal_ShowDrugCounter(playerid);
}
