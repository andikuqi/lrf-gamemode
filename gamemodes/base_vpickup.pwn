// -----------------------------------------------------------------------------
//                              VIP pickups
// -----------------------------------------------------------------------------
// /cvp drops one where the player stands, /vpu lists what they have put down.
//
// Health and Armour give something back and then wait; the rest are ornaments.
// The Arrow is the odd one: it comes in a pair, and walking into either end
// asks for /enter to be taken to the other -- the same door the tower terrace
// uses, but placed by a player anywhere they like.
//
// This file holds no macro that pastes a raw high byte into a literal; see the
// header of base_vehicle.pwn for why that matters.

#define VP_LIST             31060   // which kind to drop
#define VP_MINE             31061   // what this player has out
#define VP_WHAT             31062   // go to it, or take it away
#define VP_ARROW_ASK        31063   // this end, or the other one

#define VP_MAX_EACH         20      // per player, all kinds together

// kinds
#define VPK_HEALTH          0
#define VPK_ARMOUR          1
#define VPK_SKULL           2
#define VPK_MONEY           3
#define VPK_BADGE           4
#define VPK_ARROW           5       // the way in
#define VPK_ARROW_OUT       6       // where the last way in comes out
#define VPK_COUNT           7

// A pickup that gives something waits a while before it gives again.
#define VP_REFILL           30

enum e_vpick
{
    vpID,
    vpOwner,
    vpKind,
    Float:vpX, Float:vpY, Float:vpZ, Float:vpA,
    vpWorld, vpInterior,
    Float:vpPX, Float:vpPY, Float:vpPZ, Float:vpPA,
    vpPairSet,
    vpPickup,
    Text3D:vpLabel
};

new vpInfo[MAX_PLAYERS][VP_MAX_EACH][e_vpick];
new vpCount[MAX_PLAYERS];
new pVPPick[MAX_PLAYERS];           // row being looked at
new pVPArrowEnd[MAX_PLAYERS];       // 1 in, 2 out, while one is being placed

// 1254 is the skull; 1247 is the bribe star, which is the police badge --
// both of them were 1247, so the skull came out as a second badge.
static const vpModel[VPK_COUNT] = {1240, 1242, 1254, 1550, 1247, 19607, 19605};
static const vpName[VPK_COUNT][16] = {
    "Health", "Armour", "Skull", "Money", "Police Badge", "Arrow in", "Arrow out"
};

stock VPErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

// -----------------------------------------------------------------------------
//                          putting one in the world
// -----------------------------------------------------------------------------
stock VP_Destroy(playerid, i)
{
    if(vpInfo[playerid][i][vpPickup] != 0)
    {
        DestroyDynamicPickup(vpInfo[playerid][i][vpPickup]);
        vpInfo[playerid][i][vpPickup] = 0;
    }

    if(IsValidDynamic3DTextLabel(vpInfo[playerid][i][vpLabel]))
    {
        DestroyDynamic3DTextLabel(vpInfo[playerid][i][vpLabel]);
        vpInfo[playerid][i][vpLabel] = Text3D:-1;
    }
    return 1;
}

stock VP_Build(playerid, i)
{
    new k = vpInfo[playerid][i][vpKind];

    VP_Destroy(playerid, i);

    vpInfo[playerid][i][vpPickup] = CreateDynamicPickup(vpModel[k], 23,
        vpInfo[playerid][i][vpX], vpInfo[playerid][i][vpY], vpInfo[playerid][i][vpZ],
        vpInfo[playerid][i][vpWorld], vpInfo[playerid][i][vpInterior]);

    // Only the arrow says anything; the rest are recognised by their shape.
    if(k == VPK_ARROW && vpInfo[playerid][i][vpPairSet])
    {
        vpInfo[playerid][i][vpLabel] = CreateDynamic3DTextLabel(""LB_E"Teleport", -1,
            vpInfo[playerid][i][vpX], vpInfo[playerid][i][vpY], vpInfo[playerid][i][vpZ] + 0.6, 10.0,
            INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0,
            vpInfo[playerid][i][vpWorld], vpInfo[playerid][i][vpInterior]);
    }
    return 1;
}

stock VP_BuildAll(playerid)
{
    for(new i = 0; i < vpCount[playerid]; i++) VP_Build(playerid, i);
    return 1;
}

stock VP_DestroyAll(playerid)
{
    for(new i = 0; i < vpCount[playerid]; i++) VP_Destroy(playerid, i);
    vpCount[playerid] = 0;
    return 1;
}

stock VP_Load(playerid)
{
    new q[200];

    VP_DestroyAll(playerid);
    if(pRegID[playerid] < 1) return 0;

    format(q, sizeof(q), "SELECT * FROM vip_pickups WHERE reg_id=%d ORDER BY vp_id ASC LIMIT %d",
        pRegID[playerid], VP_MAX_EACH);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows; i++)
    {
        vpInfo[playerid][i][vpID]       = cache_get_field_content_int(i, "vp_id");
        vpInfo[playerid][i][vpOwner]    = cache_get_field_content_int(i, "reg_id");
        vpInfo[playerid][i][vpKind]     = cache_get_field_content_int(i, "kind");
        vpInfo[playerid][i][vpX]        = cache_get_field_content_float(i, "x");
        vpInfo[playerid][i][vpY]        = cache_get_field_content_float(i, "y");
        vpInfo[playerid][i][vpZ]        = cache_get_field_content_float(i, "z");
        vpInfo[playerid][i][vpA]        = cache_get_field_content_float(i, "a");
        vpInfo[playerid][i][vpWorld]    = cache_get_field_content_int(i, "world");
        vpInfo[playerid][i][vpInterior] = cache_get_field_content_int(i, "interior");
        vpInfo[playerid][i][vpPX]       = cache_get_field_content_float(i, "pair_x");
        vpInfo[playerid][i][vpPY]       = cache_get_field_content_float(i, "pair_y");
        vpInfo[playerid][i][vpPZ]       = cache_get_field_content_float(i, "pair_z");
        vpInfo[playerid][i][vpPA]       = cache_get_field_content_float(i, "pair_a");
        vpInfo[playerid][i][vpPairSet]  = cache_get_field_content_int(i, "pair_set");
        vpInfo[playerid][i][vpPickup]   = 0;
        vpInfo[playerid][i][vpLabel]    = Text3D:-1;
    }

    vpCount[playerid] = rows;
    return VP_BuildAll(playerid);
}

stock VP_Save(playerid, i)
{
    new q[420];

    if(vpInfo[playerid][i][vpID] > 0)
    {
        format(q, sizeof(q),
            "UPDATE vip_pickups SET x=%f,y=%f,z=%f,a=%f,world=%d,interior=%d,pair_x=%f,pair_y=%f,pair_z=%f,pair_a=%f,pair_set=%d WHERE vp_id=%d",
            vpInfo[playerid][i][vpX], vpInfo[playerid][i][vpY], vpInfo[playerid][i][vpZ], vpInfo[playerid][i][vpA],
            vpInfo[playerid][i][vpWorld], vpInfo[playerid][i][vpInterior],
            vpInfo[playerid][i][vpPX], vpInfo[playerid][i][vpPY], vpInfo[playerid][i][vpPZ], vpInfo[playerid][i][vpPA],
            vpInfo[playerid][i][vpPairSet], vpInfo[playerid][i][vpID]);
        return MySQL_updateQuery(q);
    }

    format(q, sizeof(q),
        "INSERT INTO vip_pickups (reg_id,kind,x,y,z,a,world,interior,pair_x,pair_y,pair_z,pair_a,pair_set,created) \
         VALUES (%d,%d,%f,%f,%f,%f,%d,%d,%f,%f,%f,%f,%d,%d)",
        pRegID[playerid], vpInfo[playerid][i][vpKind],
        vpInfo[playerid][i][vpX], vpInfo[playerid][i][vpY], vpInfo[playerid][i][vpZ], vpInfo[playerid][i][vpA],
        vpInfo[playerid][i][vpWorld], vpInfo[playerid][i][vpInterior],
        vpInfo[playerid][i][vpPX], vpInfo[playerid][i][vpPY], vpInfo[playerid][i][vpPZ], vpInfo[playerid][i][vpPA],
        vpInfo[playerid][i][vpPairSet], gettime());

    // Blocking: cache_insert_id has nothing to read after a threaded query, and
    // a pickup with no id is one that can never be moved or deleted again.
    mysql_query(g_SQL_handle, q, true);
    vpInfo[playerid][i][vpID] = cache_insert_id();
    return 1;
}

stock VP_Remove(playerid, i)
{
    new q[120];

    if(i < 0 || i >= vpCount[playerid]) return 0;

    VP_Destroy(playerid, i);

    if(vpInfo[playerid][i][vpID] > 0)
    {
        format(q, sizeof(q), "DELETE FROM vip_pickups WHERE vp_id=%d", vpInfo[playerid][i][vpID]);
        MySQL_updateQuery(q);
    }

    for(new k = i; k < vpCount[playerid] - 1; k++) vpInfo[playerid][k] = vpInfo[playerid][k + 1];
    vpCount[playerid]--;
    return 1;
}

// -----------------------------------------------------------------------------
//                                  commands
// -----------------------------------------------------------------------------
stock VP_Allowed(playerid)
{
    if(!VipNotInRound(playerid)) return 0;

    if(pPremium[playerid] < 4)
    {
        ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"VIP Command",
            "{FFFFFF}This command is for {FFD700}Legendary VIP {FFFFFF}or above.\n\n"GREY_E"To get VIP check: "LB_E""HOUSE_VIP_URL"",
            "OK", "");
        return 0;
    }
    return 1;
}

CMD:cvp(playerid)
{
    if(!VP_Allowed(playerid)) return 1;

    if(vpCount[playerid] >= VP_MAX_EACH)
        return GameTextForPlayer(playerid, "~y~YOU HAVE PUT DOWN ENOUGH", 4000, 3);

    new s[200];
    for(new k = 0; k < VPK_COUNT; k++)
    {
        new row[32];
        format(row, sizeof(row), ""WHITE_E"%s\n", vpName[k]);
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, VP_LIST, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"VIP Pickup", s, "Place", "Cancel");
}

CMD:vpu(playerid)
{
    if(!VP_Allowed(playerid)) return 1;

    // The same hint, in the same corner, in the same words as the labels, the
    // signs and the actors. It used to be a gametext across the middle of the
    // screen saying something else entirely.
    if(vpCount[playerid] == 0)
    {
        VipUsage(playerid, "Vip Pickups Empty");
        return 1;
    }

    new s[900], row[110];

    for(new i = 0; i < vpCount[playerid]; i++)
    {
        format(row, sizeof(row), ""WHITE_E"%d. "GREY_E"%s   "WHITE_E"%.0f %.0f %.0f\n",
            i + 1, vpName[vpInfo[playerid][i][vpKind]],
            vpInfo[playerid][i][vpX], vpInfo[playerid][i][vpY], vpInfo[playerid][i][vpZ]);
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, VP_MINE, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"VIP Pickups", s, "Select", "Close");
}

// The newest arrow that still has nowhere to come out, or -1.
stock VP_LastOpenArrow(playerid)
{
    for(new i = vpCount[playerid] - 1; i >= 0; i--)
    {
        if(vpInfo[playerid][i][vpKind] != VPK_ARROW) continue;
        if(vpInfo[playerid][i][vpPairSet]) continue;
        return i;
    }
    return -1;
}

stock VP_Place(playerid, kind, bool:pairend)
{
    new i = vpCount[playerid];
    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    // GetPlayerPos answers with the middle of the player, which is about where
    // San Andreas floats its own pickups -- chest height, not at the feet.
    // Dropping it half a metre put every one of them down in the tarmac.
    //
    // The arrows are the exception: they mark a spot on the floor that
    // somebody walks into, so they sit at his feet.
    if(kind == VPK_ARROW || kind == VPK_ARROW_OUT) z -= 0.9;

    if(pairend)
    {
        // The other end of an arrow already dropped.
        new k = pVPPick[playerid];
        if(k < 0 || k >= vpCount[playerid]) return -1;

        vpInfo[playerid][k][vpPX] = x;
        vpInfo[playerid][k][vpPY] = y;
        vpInfo[playerid][k][vpPZ] = z;
        vpInfo[playerid][k][vpPA] = a;
        vpInfo[playerid][k][vpPairSet] = 1;

        VP_Build(playerid, k);
        VP_Save(playerid, k);
        return k;
    }

    if(i >= VP_MAX_EACH) return -1;

    vpInfo[playerid][i][vpID]       = 0;
    vpInfo[playerid][i][vpOwner]    = pRegID[playerid];
    vpInfo[playerid][i][vpKind]     = kind;
    vpInfo[playerid][i][vpX]        = x;
    vpInfo[playerid][i][vpY]        = y;
    vpInfo[playerid][i][vpZ]        = z;
    vpInfo[playerid][i][vpA]        = a;
    vpInfo[playerid][i][vpWorld]    = GetPlayerVirtualWorld(playerid);
    vpInfo[playerid][i][vpInterior] = GetPlayerInterior(playerid);
    vpInfo[playerid][i][vpPairSet]  = 0;
    vpInfo[playerid][i][vpPickup]   = 0;
    vpInfo[playerid][i][vpLabel]    = Text3D:-1;

    vpCount[playerid] = i + 1;

    VP_Build(playerid, i);
    VP_Save(playerid, i);
    return i;
}

// -----------------------------------------------------------------------------
//                          walking into one
// -----------------------------------------------------------------------------
// Returns 1 when the pickup belonged to this system.
stock VP_OnPickup(playerid, pickupid)
{
    foreach(new ii : Player)
    {
        for(new i = 0; i < vpCount[ii]; i++)
        {
            if(vpInfo[ii][i][vpPickup] != pickupid) continue;

            switch(vpInfo[ii][i][vpKind])
            {
                case VPK_HEALTH:
                {
                    new Float:hp;
                    GetPlayerHealth(playerid, hp);
                    if(hp >= 99.0) return 1;

                    SetPlayerHealth(playerid, 100.0);
                    GameTextForPlayer(playerid, "~g~HEALTH", 2000, 3);
                }
                case VPK_ARMOUR:
                {
                    new Float:ar;
                    GetPlayerArmour(playerid, ar);
                    if(ar >= 99.0) return 1;

                    SetPlayerArmour(playerid, 100.0);
                    GameTextForPlayer(playerid, "~b~ARMOUR", 2000, 3);
                }
                case VPK_ARROW:
                {
                    if(!vpInfo[ii][i][vpPairSet]) return 1;
                    GameTextForPlayer(playerid, "~w~Type ~b~/enter ~w~to teleport", 3000, 3);
                }
            }
            return 1;
        }
    }
    return 0;
}

// Which arrow end the player is standing on: 1 this side, 2 the far side.
stock VP_ArrowAt(playerid, &owner, &row)
{
    foreach(new ii : Player)
    {
        for(new i = 0; i < vpCount[ii]; i++)
        {
            if(vpInfo[ii][i][vpKind] != VPK_ARROW) continue;
            if(!vpInfo[ii][i][vpPairSet]) continue;
            if(GetPlayerVirtualWorld(playerid) != vpInfo[ii][i][vpWorld]) continue;
            if(GetPlayerInterior(playerid) != vpInfo[ii][i][vpInterior]) continue;

            if(IsPlayerInRangeOfPoint(playerid, 2.5, vpInfo[ii][i][vpX], vpInfo[ii][i][vpY], vpInfo[ii][i][vpZ]))
            {
                owner = ii; row = i;
                return 1;
            }

            if(IsPlayerInRangeOfPoint(playerid, 2.5, vpInfo[ii][i][vpPX], vpInfo[ii][i][vpPY], vpInfo[ii][i][vpPZ]))
            {
                owner = ii; row = i;
                return 2;
            }
        }
    }
    return 0;
}

// Called from /enter, before the house door and the terrace get their turn.
stock VP_OnEnter(playerid)
{
    new owner, row;

    switch(VP_ArrowAt(playerid, owner, row))
    {
        case 1:
        {
            SetPlayerPos(playerid, vpInfo[owner][row][vpPX], vpInfo[owner][row][vpPY], vpInfo[owner][row][vpPZ] + 1.0);
            SetPlayerFacingAngle(playerid, vpInfo[owner][row][vpPA]);
            SetCameraBehindPlayer(playerid);
            return 1;
        }
        case 2:
        {
            SetPlayerPos(playerid, vpInfo[owner][row][vpX], vpInfo[owner][row][vpY], vpInfo[owner][row][vpZ] + 1.0);
            SetPlayerFacingAngle(playerid, vpInfo[owner][row][vpA]);
            SetCameraBehindPlayer(playerid);
            return 1;
        }
    }
    return 0;
}

// -----------------------------------------------------------------------------
//                                  dialogs
// -----------------------------------------------------------------------------
stock VP_OnDialog(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused inputtext

    if(dialogid == VP_LIST)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= VPK_COUNT) return 1;

        // The way out belongs to the last way in that has none.
        if(listitem == VPK_ARROW_OUT)
        {
            new k = VP_LastOpenArrow(playerid);
            if(k == -1) return GameTextForPlayer(playerid, "~y~PLACE AN ARROW IN FIRST", 4000, 3);

            pVPPick[playerid] = k;
            VP_Place(playerid, VPK_ARROW, true);

            GameTextForPlayer(playerid, "~g~ARROW OUT PLACED", 4000, 3);
            return 1;
        }

        new i = VP_Place(playerid, listitem, false);
        if(i == -1) return GameTextForPlayer(playerid, "~y~YOU HAVE PUT DOWN ENOUGH", 4000, 3);

        if(listitem == VPK_ARROW)
        {
            pVPPick[playerid] = i;
            GameTextForPlayer(playerid, "~g~ARROW IN PLACED~n~~w~now place the arrow out", 5000, 3);
            return 1;
        }

        GameTextForPlayer(playerid, "~g~PLACED", 3000, 3);
        return 1;
    }

    if(dialogid == VP_ARROW_ASK)
    {
        if(!response) return 1;

        new i = VP_Place(playerid, VPK_ARROW, true);
        if(i == -1) return GameTextForPlayer(playerid, "~y~THAT ARROW IS GONE", 4000, 3);

        GameTextForPlayer(playerid, "~g~ARROW OUT PLACED", 4000, 3);
        return 1;
    }

    if(dialogid == VP_MINE)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= vpCount[playerid]) return 1;

        pVPPick[playerid] = listitem;

        new s[200];
        strcat(s, ""WHITE_E"Go to it\n");
        if(vpInfo[playerid][listitem][vpKind] == VPK_ARROW)
            strcat(s, ""WHITE_E"Set where it comes out\n");
        strcat(s, ""RED_E"Take it away");

        return ShowPlayerDialog(playerid, VP_WHAT, DIALOG_STYLE_LIST,
            ""ORANGE_E"server: "WHITE_E"VIP Pickup", s, "Select", "Back");
    }

    if(dialogid == VP_WHAT)
    {
        if(!response) return cmd_vpu(playerid);

        new i = pVPPick[playerid];
        if(i < 0 || i >= vpCount[playerid]) return 1;

        new bool:isarrow = (vpInfo[playerid][i][vpKind] == VPK_ARROW);

        if(listitem == 0)
        {
            SetPlayerVirtualWorld(playerid, vpInfo[playerid][i][vpWorld]);
            SetPlayerInterior(playerid, vpInfo[playerid][i][vpInterior]);
            SetPlayerPos(playerid, vpInfo[playerid][i][vpX], vpInfo[playerid][i][vpY], vpInfo[playerid][i][vpZ] + 1.0);
            SetCameraBehindPlayer(playerid);
            return 1;
        }

        if(isarrow && listitem == 1)
        {
            return ShowPlayerDialog(playerid, VP_ARROW_ASK, DIALOG_STYLE_MSGBOX,
                ""ORANGE_E"server: "WHITE_E"VIP Pickup",
                ""WHITE_E"Walk to where it should come out\nand press Set.", "Set", "Later");
        }

        VP_Remove(playerid, i);
        GameTextForPlayer(playerid, "~r~TAKEN AWAY", 3000, 3);
        return 1;
    }

    return 0;
}

stock VP_OnConnect(playerid)
{
    vpCount[playerid] = 0;
    pVPPick[playerid] = 0;
    pVPArrowEnd[playerid] = 0;
    return 1;
}

stock VP_OnDisconnect(playerid)
{
    // The world keeps only what its owner is here to answer for.
    VP_DestroyAll(playerid);
    return 1;
}
