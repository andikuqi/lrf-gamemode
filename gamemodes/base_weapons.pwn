// =============================================================================
//                        /w  -  weapons and weapon sets
// =============================================================================
// Weapons are free. /w opens the default armoury or one of three saved sets;
// a set can be loaded in one go, or edited weapon by weapon.
//
// This is deliberately separate from the older /guns dialogs in the main script:
// those still charge money and are still reachable, and threading an edit mode
// through them would have meant surgery on a fifty-thousand-line file.

// The server's "dot" bullet macro holds a raw 0x95 byte. Concatenating it with
// another string literal is fine in the files included early in main.inc, but
// in the ones included late it sends pawncc into a literal-table runaway that
// ate 3.9 GB before being killed -- verified by moving one identical line
// between base_Group.pwn (fine) and base_gzone.pwn (runaway). This is the same
// bullet in pure ASCII, so it can be used anywhere.
#define wdot "{F2F853}- {F0F0F0}"

#define WSET_DIALOG         8840    // the list of sets
#define WSET_CHOOSE         8841    // load or edit this set
#define WSET_CATS           8842    // weapon categories
#define WSET_PICK           8843    // one category's weapons, +0 .. +4
#define WSET_MORE           8849    // add another weapon?

#define WSET_SLOTS          3
#define WSET_MAX            10      // weapons a set can hold
#define WSET_CATCOUNT       5

// A ten minute war on 60000 rounds is unlimited in every way that matters, and
// costs nothing to keep topped up.
#define WSET_WAR_AMMO       60000
#define WSET_AMMO           500
#define WSET_AMMO_SPECIAL   10

new pWSet[MAX_PLAYERS][WSET_SLOTS][WSET_MAX];
new pWSetCount[MAX_PLAYERS][WSET_SLOTS];
new pWEdit[MAX_PLAYERS];            // slot being edited, or -1
new pWLoaded[MAX_PLAYERS];          // slot last loaded, or -1
new bool:pWRead[MAX_PLAYERS];       // sets already fetched this session
new pWActive[MAX_PLAYERS];          // 0-2 a saved set, 3 the default kit, -1 none
new pFightStyle[MAX_PLAYERS];       // fstyle from the account row, 0 when unset
new pWasInDM[MAX_PLAYERS];          // last tick's minigame, to spot the way out

static const wCatSize[WSET_CATCOUNT] = {4, 3, 3, 3, 9};

// Weapon ids per category, padded with zeroes.
static const wCatGun[WSET_CATCOUNT][9] = {
    {30, 31, 33, 34, 0, 0, 0, 0, 0},
    {29, 28, 32, 0, 0, 0, 0, 0, 0},
    {25, 26, 27, 0, 0, 0, 0, 0, 0},
    {22, 23, 24, 0, 0, 0, 0, 0, 0},
    {2, 3, 4, 6, 8, 9, 10, 11, 14}
};

// Names and labels are written out as literals rather than held in tables. A
// three-dimensional const array of strings sends pawncc 3.10.10 into a literal
// table runaway that reports itself hundreds of lines away from the cause.
stock WeaponCatName(cat, out[], size)
{
    switch(cat)
    {
        case 0: format(out, size, "Assault Rifles");
        case 1: format(out, size, "Submachine Guns");
        case 2: format(out, size, "Shotguns");
        case 3: format(out, size, "Pistols");
        case 4: format(out, size, "Melee Weapons");
        default: format(out, size, "-");
    }
    return 1;
}

stock WeaponCatList(cat, out[], size)
{
    out[0] = EOS;

    switch(cat)
    {
        case 0: strcat(out, ""wdot"AK-47\n"wdot"M4\n"wdot"Country Rifle\n"wdot"Sniper Rifle", size);
        case 1: strcat(out, ""wdot"MP-5\n"wdot"UZI\n"wdot"TEC-9", size);
        case 2: strcat(out, ""wdot"Regular Shotgun\n"wdot"Sawnoff Shotgun\n"wdot"Combat Shotgun", size);
        case 3: strcat(out, ""wdot"9mm Pistol\n"wdot"Silenced 9mm\n"wdot"Desert Eagle", size);
        case 4: strcat(out, ""wdot"Golf Club\n"wdot"Nightstick\n"wdot"Knife\n"wdot"Shovel\n"wdot"Katana\n"wdot"Chainsaw\n"wdot"Double-ended Dildo\n"wdot"Silver Vibrator\n"wdot"Flowers", size);
    }
    return 1;
}

// Which category a weapon belongs to, or -1 when it is not one we hand out.
stock WeaponCatOf(gun)
{
    for(new c = 0; c < WSET_CATCOUNT; c++)
    {
        for(new i = 0; i < wCatSize[c]; i++)
        {
            if(wCatGun[c][i] == gun) return c;
        }
    }
    return -1;
}

stock WErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

// Melee has no ammunition, guns get plenty, and a war gets so much it may as
// well be endless.
stock WeaponAmmoFor(playerid, gun)
{
    // Melee has no magazine; the number only decides how many swings the
    // game thinks are left, and ten is plenty.
    if(gun <= 15) return WSET_AMMO_SPECIAL;

    // A zone war, a deathmatch or a duel: nobody should lose one of those for
    // running dry.
    if(pGZWar[playerid] != -1) return WSET_WAR_AMMO;
    if(InDM[playerid] != 0) return WSET_WAR_AMMO;
    if(InDuel[playerid] != -1) return WSET_WAR_AMMO;

    return WSET_AMMO;
}

stock WSet_Reset(playerid)
{
    for(new k = 0; k < WSET_SLOTS; k++) pWSetCount[playerid][k] = 0;
    pWEdit[playerid] = -1;
    pWLoaded[playerid] = -1;
    pWActive[playerid] = -1;
    pFightStyle[playerid] = 0;
    pWRead[playerid] = false;
    return 1;
}

// Remembered across sessions, so a player comes back holding what they left
// with instead of empty handed.
stock WSet_Remember(playerid, what)
{
    new gq[128];

    pWActive[playerid] = what;
    if(pRegID[playerid] < 1) return 0;

    format(gq, sizeof(gq), "UPDATE players SET wsetlast=%d WHERE reg_id=%d", what, pRegID[playerid]);
    return MySQL_updateQuery(gq);
}

// Hands back whatever the player last chose. Used on login and on every
// respawn inside a zone war, where the normal spawn kit would override it.
// Called when godmode goes off as well as on spawn, since turning it on is
// what stripped the guns in the first place.
stock WSet_GiveActive(playerid)
{
    if(GOD[playerid] == 1) return 0;
    if(pWActive[playerid] == 3) return WSet_GiveDefault(playerid);
    if(pWActive[playerid] < 0 || pWActive[playerid] >= WSET_SLOTS) return 0;
    if(pWSetCount[playerid][pWActive[playerid]] < 1) return 0;

    // The set replaces what is in your hands. Handing it over without this
    // left the spawn kit underneath it, so the default guns kept coming back.
    ResetPlayerWeapons(playerid);

    new slot = pWActive[playerid];
    for(new i = 0; i < pWSetCount[playerid][slot]; i++)
    {
        new gun = pWSet[playerid][slot][i];
        GivePlayerWeapon(playerid, gun, WeaponAmmoFor(playerid, gun));
    }
    pWLoaded[playerid] = slot;
    return 1;
}

stock WSet_Parse(playerid, slot, text[])
{
    new idx = 0, part[8], pos = 0;

    pWSetCount[playerid][slot] = 0;

    while(text[pos] != EOS && idx < WSET_MAX)
    {
        new len = 0;
        while(text[pos] != EOS && text[pos] != ',' && len < 7) part[len++] = text[pos++];
        part[len] = EOS;
        if(text[pos] == ',') pos++;

        if(!len) continue;

        new gun = strval(part);
        if(gun < 1 || gun > 46) continue;
        pWSet[playerid][slot][idx++] = gun;
    }

    pWSetCount[playerid][slot] = idx;
    return idx;
}

stock WSet_Load(playerid)
{
    new gq[128], text[140];

    // Only the contents are cleared here; WSet_Reset would also clear the
    // already-read flag that brought us in.
    for(new k = 0; k < WSET_SLOTS; k++) pWSetCount[playerid][k] = 0;
    pWEdit[playerid] = -1;
    pWLoaded[playerid] = -1;

    if(pRegID[playerid] < 1) return 0;

    format(gq, sizeof(gq), "SELECT wset1,wset2,wset3,wsetlast,godmode,fstyle FROM players WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() == 0) return 0;

    // The three fields are pulled out before any parsing, since nothing in
    // WSet_Parse may run a query that would replace the active cache.
    new all[WSET_SLOTS][140];
    cache_get_field_content(0, "wset1", all[0], g_SQL_handle, 140);
    cache_get_field_content(0, "wset2", all[1], g_SQL_handle, 140);
    cache_get_field_content(0, "wset3", all[2], g_SQL_handle, 140);

    pWActive[playerid] = cache_get_field_content_int(0, "wsetlast");
    pFightStyle[playerid] = cache_get_field_content_int(0, "fstyle");
    new hadgod = cache_get_field_content_int(0, "godmode");

    for(new k = 0; k < WSET_SLOTS; k++)
    {
        format(text, sizeof(text), "%s", all[k]);
        WSet_Parse(playerid, k, text);
    }

    // Godmode is restored before the weapons, because turning it on wipes them.
    if(hadgod == 1 && GOD[playerid] == 0)
    {
        GOD[playerid] = 1;
        SetPlayerHealth(playerid, 9999);
    }
    else WSet_GiveActive(playerid);

    UpdateGodBadge(playerid);
    return 1;
}

// Read once per session, on the first spawn -- by then the account row has been
// fetched and reg_id is known.
stock WSet_OnSpawn(playerid)
{
    if(pLogged[playerid] == false || pRegID[playerid] < 1) return 1;

    if(!pWRead[playerid])
    {
        pWRead[playerid] = true;
        WSet_Load(playerid);
    }

    // Reapplied on every spawn, since the game does not carry it through.
    if(pFightStyle[playerid] > 0) SetPlayerFightingStyle(playerid, pFightStyle[playerid]);
    return 1;
}

stock WSet_Save(playerid, slot)
{
    new gq[256], text[140], part[8], col[12];

    if(pRegID[playerid] < 1) return 0;

    text[0] = EOS;
    for(new i = 0; i < pWSetCount[playerid][slot]; i++)
    {
        format(part, sizeof(part), "%s%d", (i == 0) ? ("") : (","), pWSet[playerid][slot][i]);
        strcat(text, part);
    }

    // The column name is built first so mysql_format only has the value to
    // escape and cannot mistake one specifier for the other.
    format(col, sizeof(col), "wset%d", slot + 1);
    mysql_format(g_SQL_handle, gq, sizeof(gq), "UPDATE players SET %s='%e' WHERE reg_id=%d",
        col, text, pRegID[playerid]);
    return MySQL_updateQuery(gq);
}

// Loading a set replaces what the player is carrying. Without the reset the
// old guns stayed on, which is why a weapon put in set 1 seemed to turn up in
// every other set as well.
// Godmode and weapons are meant to be mutually exclusive, so every path that
// hands guns out checks this rather than trusting the panel alone.
stock WeapNeedGodOff(playerid)
{
    GameTextForPlayer(playerid, "~y~YOU NEED GODMODE:~r~OFF", 4000, 3);
    return 1;
}

stock WSet_Give(playerid, slot)
{
    if(GOD[playerid] == 1) return WeapNeedGodOff(playerid);
    if(pWSetCount[playerid][slot] < 1)
        return GameTextForPlayer(playerid, "~y~THAT WEAPON SET IS EMPTY", 4000, 3);

    ResetPlayerWeapons(playerid);

    for(new i = 0; i < pWSetCount[playerid][slot]; i++)
    {
        new gun = pWSet[playerid][slot][i];
        GivePlayerWeapon(playerid, gun, WeaponAmmoFor(playerid, gun));
    }

    pWLoaded[playerid] = slot;
    WSet_Remember(playerid, slot);
    GameTextForPlayer(playerid, "~g~WEAPON SET LOADED", 3000, 3);
    return 1;
}

// Chainsaw, M4, MP5 and a sawn-off -- the loadout on the first row of /w.
stock WSet_GiveDefault(playerid)
{
    static const wDefault[4] = {9, 31, 29, 26};

    if(GOD[playerid] == 1) return WeapNeedGodOff(playerid);

    ResetPlayerWeapons(playerid);

    for(new i = 0; i < 4; i++)
        GivePlayerWeapon(playerid, wDefault[i], WeaponAmmoFor(playerid, wDefault[i]));

    pWLoaded[playerid] = -1;
    WSet_Remember(playerid, 3);
    GameTextForPlayer(playerid, "~g~DEFAULT WEAPONS", 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                                  the panels
// -----------------------------------------------------------------------------
stock ShowWeaponSets(playerid)
{
    new s[500], row[160];

    pWEdit[playerid] = -1;

    strcat(s, ""WHITE_E"Default Weapon Set\n");

    for(new k = 0; k < WSET_SLOTS; k++)
    {
        if(pWLoaded[playerid] == k)
            format(row, sizeof(row), "{00FF00}Weapon Set %d (loaded)\n", k + 1);
        else if(pWSetCount[playerid][k] < 1)
            format(row, sizeof(row), ""WHITE_E"Weapon Set %d "GREY_E"(empty)\n", k + 1);
        else
            format(row, sizeof(row), ""WHITE_E"Weapon Set %d\n", k + 1);

        strcat(s, row);
    }

    ShowPlayerDialog(playerid, WSET_DIALOG, DIALOG_STYLE_LIST, ""YELLOW_E"server: "RED_E"Weapons", s, "Select", "Cancel");
    return 1;
}

// The edit menu: wipe the set, or pick a category to put something in it.
stock ShowWeaponCats(playerid)
{
    new s[600], row[120], cname[24], title[80];

    strcat(s, ""RED_E"Reset Weapon Set\n");

    for(new c = 0; c < WSET_CATCOUNT; c++)
    {
        WeaponCatName(c, cname, sizeof(cname));
        format(row, sizeof(row), ""WHITE_E"%s\n", cname);
        strcat(s, row);
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Weapon Set %d "GREY_E"(%d/%d)",
        pWEdit[playerid] + 1, pWSetCount[playerid][pWEdit[playerid]], WSET_MAX);

    ShowPlayerDialog(playerid, WSET_CATS, DIALOG_STYLE_LIST, title, s, "OK", "Back");
    return 1;
}

stock ShowWeaponPicks(playerid, cat)
{
    new s[600], title[80], cname[24];

    WeaponCatName(cat, cname, sizeof(cname));
    WeaponCatList(cat, s, sizeof(s));

    format(title, sizeof(title), ""ORANGE_E"%s "GREY_E"[set %d]", cname, pWEdit[playerid] + 1);

    ShowPlayerDialog(playerid, WSET_PICK + cat, DIALOG_STYLE_LIST, title, s, "OK", "Back");
    return 1;
}

stock ShowWeaponMore(playerid)
{
    ShowPlayerDialog(playerid, WSET_MORE, DIALOG_STYLE_MSGBOX, ""YELLOW_E"server: "RED_E"Weapons",
        ""WHITE_E"Do you want to add another weapon to this Weapon Set?", "Yes", "No");
    return 1;
}

// One weapon per category: picking a second rifle swaps out the first rather
// than filling the set with four of the same thing.
stock WSet_AddGun(playerid, gun)
{
    new slot = pWEdit[playerid], cat = WeaponCatOf(gun);

    if(slot < 0 || slot >= WSET_SLOTS) return 0;

    for(new i = 0; i < pWSetCount[playerid][slot]; i++)
    {
        if(WeaponCatOf(pWSet[playerid][slot][i]) != cat) continue;

        pWSet[playerid][slot][i] = gun;
        WSet_Save(playerid, slot);
        GameTextForPlayer(playerid, "~g~WEAPON REPLACED", 2500, 3);
        return 1;
    }

    if(pWSetCount[playerid][slot] >= WSET_MAX)
    {
        new t[80];
        format(t, sizeof(t), "That set already holds %d weapons!", WSET_MAX);
        return WErr(playerid, t);
    }

    pWSet[playerid][slot][pWSetCount[playerid][slot]++] = gun;
    WSet_Save(playerid, slot);

    GameTextForPlayer(playerid, "~g~WEAPON ADDED", 2500, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                                 the commands
// -----------------------------------------------------------------------------
CMD:w(playerid)
{
    if(pLogged[playerid] == false) return WErr(playerid, "You must be logged in to use this!");
    if(GOD[playerid] == 1) return WeapNeedGodOff(playerid);

    if(pGZWar[playerid] == -1 && (InDM[playerid] != 0 || doingStunt[playerid] != 0
        || InEvent[playerid] != 0 || InDuel[playerid] != -1
        || GetPVarInt(playerid, "ParticipatingHG") == 1))
        return GameTextForPlayer(playerid, "~y~NOT ALLOWED HERE", 4000, 3);

    return ShowWeaponSets(playerid);
}

CMD:wclear(playerid, params[])
{
    new slot;

    if(sscanf(params, "d", slot) || slot < 1 || slot > WSET_SLOTS)
        return WErr(playerid, "Use /wclear (1-3) to empty a weapon set!");

    pWSetCount[playerid][slot - 1] = 0;
    if(pWLoaded[playerid] == slot - 1) pWLoaded[playerid] = -1;
    WSet_Save(playerid, slot - 1);

    GameTextForPlayer(playerid, "~y~WEAPONS RESET", 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                              dialog plumbing
// -----------------------------------------------------------------------------
// Returns 1 when the dialog belonged to this system.
stock WSet_OnDialog(playerid, dialogid, response, listitem)
{
    if(dialogid == WSET_DIALOG)
    {
        if(!response) return 1;

        if(listitem == 0)
        {
            pWEdit[playerid] = -1;
            return WSet_GiveDefault(playerid);
        }

        pWEdit[playerid] = listitem - 1;
        ShowPlayerDialog(playerid, WSET_CHOOSE, DIALOG_STYLE_MSGBOX, ""YELLOW_E"server: "RED_E"Weapons",
            ""WHITE_E"Do you want to load or edit this weapon set?", "Load", "Edit");
        return 1;
    }

    if(dialogid == WSET_CHOOSE)
    {
        new slot = pWEdit[playerid];
        if(slot < 0 || slot >= WSET_SLOTS) return 1;

        // Load is the left button, edit the right one.
        if(response)
        {
            pWEdit[playerid] = -1;
            WSet_Give(playerid, slot);
            return ShowWeaponSets(playerid);
        }

        return ShowWeaponCats(playerid);
    }

    if(dialogid == WSET_CATS)
    {
        if(!response) return ShowWeaponSets(playerid);
        if(pWEdit[playerid] < 0) return 1;

        if(listitem == 0)
        {
            pWSetCount[playerid][pWEdit[playerid]] = 0;
            if(pWLoaded[playerid] == pWEdit[playerid]) pWLoaded[playerid] = -1;
            WSet_Save(playerid, pWEdit[playerid]);

            // Emptying the set has to take the guns out of your hands too,
            // otherwise "reset" only reset the list.
            ResetPlayerWeapons(playerid);
            pWActive[playerid] = -1;

            GameTextForPlayer(playerid, "~y~WEAPONS RESET", 3000, 3);
            return ShowWeaponCats(playerid);
        }

        new cat = listitem - 1;
        if(cat < 0 || cat >= WSET_CATCOUNT) return 1;

        return ShowWeaponPicks(playerid, cat);
    }

    if(dialogid >= WSET_PICK && dialogid < (WSET_PICK + WSET_CATCOUNT))
    {
        new cat = dialogid - WSET_PICK;

        if(!response) return ShowWeaponCats(playerid);
        if(listitem < 0 || listitem >= wCatSize[cat]) return 1;

        WSet_AddGun(playerid, wCatGun[cat][listitem]);
        return ShowWeaponMore(playerid);
    }

    if(dialogid == WSET_MORE)
    {
        if(response) return ShowWeaponCats(playerid);

        pWEdit[playerid] = -1;
        return 1;
    }

    return 0;
}

// -----------------------------------------------------------------------------
//                      VIP allowances inside CnR
// -----------------------------------------------------------------------------
// In freeroam these commands change nothing, so they stay unlimited. Inside CnR
// they decide fights, so each tier gets a fixed number per life.

#define VUSE_FIX            0
#define VUSE_HEAL           1
#define VUSE_JP             2
#define VUSE_HEALOTHER      3

#define VUSE_KINDS          4

new pVipUses[MAX_PLAYERS][VUSE_KINDS];

// Healing somebody else. Legendary once a life, Emperor twice, and nobody
// below them -- this is the one thing on the list that decides a fight for
// a man who is not in it.
stock VipHealOtherUses(tier)
{
    switch(tier)
    {
        case 4: return 1;
        case 5: return 2;
    }

    return 0;
}

stock VipUsesAllowed(tier, what)
{
    if(tier < 1) return 0;
    if(tier > 5) tier = 5;

    // Repairs have their own ladder. Heals and jetpacks are still one per
    // tier, which nobody has asked to change.
    if(what == VUSE_FIX) return VipFixUses(tier);
    if(what == VUSE_HEAL) return VipHealUses(tier);
    if(what == VUSE_JP) return VipJpUses(tier);
    if(what == VUSE_HEALOTHER) return VipHealOtherUses(tier);

    return tier;
}

stock VipUsesReset(playerid)
{
    for(new i = 0; i < VUSE_KINDS; i++) pVipUses[playerid][i] = 0;

    // /vflip counts a clock of its own rather than drawing on the allowance
    // above, so it has to be let go of here too. Void asked for the whole set
    // to come back together: /vfix, /vheal, /vheal2, /vjp and /vflip.
    DeletePVar(playerid, "VFlipLeft");
    return 1;
}

// Whether he was in CnR the last time anybody looked. Five different places
// put a man into CnR and as many take him out again; watching the answer is
// one line instead of nine, and it cannot be forgotten in a tenth.
new bool:pVipWasCnR[MAX_PLAYERS];

hook OnPlayerUpdate(playerid)
{
    // Either kind of round. A man who spent his repairs in Cops and Robbers
    // would otherwise walk into a derby with none.
    new bool:here = (VipRepairHere(playerid)) ? (true) : (false);

    if(here != pVipWasCnR[playerid])
    {
        pVipWasCnR[playerid] = here;
        VipUsesReset(playerid);
    }

    return 1;
}

stock VipInCnR(playerid)
{
    return (InDM[playerid] == 13);
}

// Where a repair counts: the round, or a derby. The derby was left out because
// VipHereAllowed is written for Cops and Robbers, and /vfix went through it.
//
// Only the repair uses this. Healing and the jetpack stay inside the round --
// a derby is decided by what is left of your car, and handing out health in
// there would decide it differently.
stock VipRepairHere(playerid)
{
    if(VipInCnR(playerid)) return 1;

    // Not in a derby. The whole point of the round is a car that is falling
    // apart; repairing it on a key is the one thing that ends it. /vflip stays
    // -- putting a car back on its wheels is not undoing damage.

    return 0;
}

// Returns how many are left after this one, or -1 when there were none.
stock VipUsesTake(playerid, what)
{
    if(!VipInCnR(playerid)) return 9999;

    new cap = VipUsesAllowed(pPremium[playerid], what);
    if(pVipUses[playerid][what] >= cap) return -1;

    pVipUses[playerid][what]++;
    return cap - pVipUses[playerid][what];
}

// -----------------------------------------------------------------------------
//                              VIP conveniences
// -----------------------------------------------------------------------------
// Cops and robbers only.
//
// They used to work in freeroam as well, where a repair decides nothing and
// there is nothing to spend an allowance on. Everywhere else -- a war, a duel,
// an event -- they would simply be cheating. So the answer is the same
// everywhere but CnR, and it is given on screen rather than in chat.
stock VipHereAllowed(playerid)
{
    if(!VipInCnR(playerid)) return 0;

    if(pGZWar[playerid] != -1) return 0;
    if(doingStunt[playerid] != 0) return 0;
    if(InEvent[playerid] != 0) return 0;
    if(InDuel[playerid] != -1) return 0;
    if(ParticipatingWar[playerid] == 1) return 0;
    if(GetPVarInt(playerid, "ParticipatingHG") == 1) return 0;

    // 13 is CnR, which is allowed; every other DM is not.
    if(InDM[playerid] != 0 && InDM[playerid] != 13) return 0;
    return 1;
}

stock VipHereDenied(playerid)
{
    return GameTextForPlayer(playerid, "~y~YOU CANNOT PERFORM THIS COMMAND HERE", 4000, 3);
}

// What a VIP repair leaves the car sitting at, whatever it was before. Above
// a hundred is real armour: the car takes that much more before it burns.
stock VipFixPct(tier)
{
    switch(tier)
    {
        case 1: return 100;     // Royal
        case 2: return 125;     // Prime
        case 3: return 150;     // Elite
        case 4: return 200;     // Legendary
        case 5: return 250;     // Emperor
    }
    return 0;
}

// How many repairs a tier gets per life. It is not the tier number: Elite and
// Legendary both get three, and the difference between them is what each one
// is worth, not how many there are.
// How much armour a heal puts on with it. Royal gets none -- a vest is
// what the tiers above it are paying for.
stock VipArmourPct(tier)
{
    switch(tier)
    {
        case 2: return 50;
        case 3: return 75;
        case 4: return 90;
        case 5: return 100;
    }
    return 0;
}

// How many heals a tier gets per life. Royal and Prime one, then up.
stock VipHealUses(tier)
{
    switch(tier)
    {
        case 1: return 1;
        case 2: return 1;
        case 3: return 2;
        case 4: return 3;
        case 5: return 4;
    }
    return 0;
}

stock VipFixUses(tier)
{
    switch(tier)
    {
        case 1: return 1;
        case 2: return 2;
        case 3: return 3;
        case 4: return 4;
        case 5: return 5;
    }
    return 0;
}

// Jetpacks per life. An Emperor is not counted -- 9999 is a number nobody
// reaches in a round, and his screen never shows it.
#define VIP_JP_UNLIMITED    9999

stock VipJpUses(tier)
{
    switch(tier)
    {
        case 1: return 1;
        case 2: return 3;
        case 3: return 4;
        case 4: return 5;
        case 5: return VIP_JP_UNLIMITED;
    }
    return 0;
}

// How much health a heal restores. Unchanged -- only the vehicle ladder moved.
stock VipRestorePct(tier)
{
    switch(tier)
    {
        case 1: return 50;
        case 2: return 60;
        case 3: return 75;
        case 4: return 90;
        case 5: return 100;
    }
    return 0;
}


// ====================== THE OTHER FOUR VIP COMMANDS ========================
//
// /hide belongs to a round. /push, /swap and /magnet belong to freeroam and
// nowhere else: reaching into a derby, a duel or a war with them would decide
// somebody else's round for him.

#define VIP_HIDE_TIER       4       // Legendary and above
#define VIP_HIDE_CD         300     // seconds between uses
#define VIP_HIDE_SECS       0       // 0 = a toggle; set it to time out instead

#define VIP_PUSH_CD         300
#define VIP_PUSH_RANGE      12.0
#define VIP_PUSH_FORCE      0.55

#define VIP_SWAP_CD         300
#define VIP_SWAP_RANGE      150.0

#define VIP_MAGNET_CD       600
#define VIP_MAGNET_FOR      180     // seconds a magnet holds
#define VIP_MAGNET_GAP      3.5     // how far he may drift before being pulled

// Freeroam, and nothing that has a round running.
stock VipInFreeroam(playerid)
{
    if(InDM[playerid] != 0) return 0;
    if(doingStunt[playerid] != 0) return 0;
    if(InDuel[playerid] != -1) return 0;
    if(pGZWar[playerid] != -1) return 0;
    if(InEvent[playerid] != 0) return 0;
    if(ParticipatingWar[playerid] == 1) return 0;
    if(GetPVarInt(playerid, "ParticipatingHG") == 1) return 0;

    return 1;
}

stock VipFreeroamOnly(playerid)
{
    if(VipInFreeroam(playerid)) return 0;

    GameTextForPlayer(playerid, "~r~FREEROAM ONLY", 3000, 3);
    return 1;
}

// One clock per command, named so two of them never share.
// Returns the seconds still to wait, or 0 -- and starts the clock when it is 0.
stock VipCd(playerid, const what[], secs)
{
    new key[24];

    format(key, sizeof(key), "VipCd%s", what);

    new left = GetPVarInt(playerid, key) - gettime();

    if(left > 0) return left;

    SetPVarInt(playerid, key, gettime() + secs);
    return 0;
}

stock VipCdSay(playerid, left)
{
    new t[80];

    format(t, sizeof(t), "~r~WAIT ~w~%d:%02d", left / 60, left % 60);
    GameTextForPlayer(playerid, t, 3000, 3);
    return 1;
}

// A target who is here, playing, and not himself.
stock VipTargetOK(playerid, t)
{
    if(t == INVALID_PLAYER_ID || !IsPlayerConnected(t))
        return Error(playerid, "Player not connected!");

    if(t == playerid)
        return Error(playerid, "That is you.");

    if(!pSpawned[t])
        return Error(playerid, "That player has not spawned yet.");

    if(!VipInFreeroam(t))
        return Error(playerid, "That player is in a minigame - leave him out of it.");

    return -1;      // -1 means fine; anything else is the Error's return
}

// How many pushes a tier gets in one window. Royal gets none.
// Swaps in one window, by tier: Royal none, then one more each step up.
// Void's figures -- Emperor four, Legendary three, Elite two, Prime one.
stock VipSwapUses(tier)
{
    switch(tier)
    {
        case 2: return 1;   // Prime
        case 3: return 2;   // Elite
        case 4: return 3;   // Legendary
        case 5: return 4;   // Emperor
    }
    return 0;               // Royal, and nobody
}

stock VipPushUses(tier)
{
    switch(tier)
    {
        case 2: return 1;   // Prime
        case 3: return 2;   // Elite
        case 4: return 3;   // Legendary
        case 5: return 4;   // Emperor
    }
    return 0;
}

// ---------------------------------------------------------------- /push ----
CMD:push(playerid, params[])
{
    if(pPremium[playerid] < 2) return RequireVipTier(playerid, 2);
    if(VipFreeroamOnly(playerid)) return 1;

    new uses = VipPushUses(pPremium[playerid]);

    if(uses < 1) return Error(playerid, "Royal VIP does not have /push.");

    new t;

    if(sscanf(params, "k<player_name>", t)) return Usage(playerid, "/push <ID/Name>");

    new bad = VipTargetOK(playerid, t);

    if(bad != -1) return bad;

    new Float:x1, Float:y1, Float:z1, Float:x2, Float:y2, Float:z2;

    GetPlayerPos(playerid, x1, y1, z1);
    GetPlayerPos(t, x2, y2, z2);

    if(!IsPlayerInRangeOfPoint(t, VIP_PUSH_RANGE, x1, y1, z1))
        return Error(playerid, "He is too far away to push.");

    // A pool of pushes, refilled by the cooldown rather than spent one clock
    // at a time: four shoves and then five minutes, which is what was asked.
    new spent = GetPVarInt(playerid, "VipPushSpent");
    new left = VipCd(playerid, "Push", VIP_PUSH_CD);

    if(left == 0) spent = 0;        // the window rolled over

    if(spent >= uses)
    {
        new wait = GetPVarInt(playerid, "VipCdPush") - gettime();

        return VipCdSay(playerid, (wait > 0) ? (wait) : (1));
    }

    SetPVarInt(playerid, "VipPushSpent", spent + 1);

    // Away from me, in the direction he already is.
    new Float:dx = x2 - x1, Float:dy = y2 - y1;
    new Float:d = floatsqroot((dx * dx) + (dy * dy));

    if(d < 0.2) d = 0.2;

    SetPlayerVelocity(t, (dx / d) * VIP_PUSH_FORCE, (dy / d) * VIP_PUSH_FORCE, 0.18);

    new m[128];

    format(m, sizeof(m), "~b~PUSHED ~w~%s~n~~b~%d LEFT", pName[t], uses - (spent + 1));
    GameTextForPlayer(playerid, m, 3000, 3);

    format(m, sizeof(m), "~y~%s ~w~PUSHED YOU", pName[playerid]);
    GameTextForPlayer(t, m, 3000, 3);

    PlayerPlaySound(t, 1130, 0.0, 0.0, 0.0);
    return 1;
}

// ---------------------------------------------------------------- /swap ----
CMD:swap(playerid, params[])
{
    if(pPremium[playerid] < 2) return RequireVipTier(playerid, 2);
    if(VipFreeroamOnly(playerid)) return 1;

    new uses = VipSwapUses(pPremium[playerid]);

    if(uses < 1) return Error(playerid, "Royal VIP does not have /swap.");

    new t;

    if(sscanf(params, "k<player_name>", t)) return Usage(playerid, "/swap <ID/Name>");

    new bad = VipTargetOK(playerid, t);

    if(bad != -1) return bad;

    if(GetPVarInt(t, "SwapsOff"))
        return Error(playerid, "That player has /swapsoff on -- he is not to be swapped.");

    new Float:x1, Float:y1, Float:z1, Float:a1;
    new Float:x2, Float:y2, Float:z2, Float:a2;

    GetPlayerPos(playerid, x1, y1, z1);
    GetPlayerFacingAngle(playerid, a1);
    GetPlayerPos(t, x2, y2, z2);
    GetPlayerFacingAngle(t, a2);

    if(!IsPlayerInRangeOfPoint(t, VIP_SWAP_RANGE, x1, y1, z1))
        return Error(playerid, "He is too far away to swap with.");

    // A pool of swaps refilled by the cooldown rather than one clock each,
    // which is how /push spends its own.
    new spent = GetPVarInt(playerid, "VipSwapSpent");
    new left = VipCd(playerid, "Swap", VIP_SWAP_CD);

    if(left == 0) spent = 0;        // the window rolled over

    if(spent >= uses)
    {
        new wait = GetPVarInt(playerid, "VipCdSwap") - gettime();

        return VipCdSay(playerid, (wait > 0) ? (wait) : (1));
    }

    SetPVarInt(playerid, "VipSwapSpent", spent + 1);

    // Interiors and worlds go with the position, or one of them lands in a
    // room the other one is not in.
    new i1 = GetPlayerInterior(playerid), w1 = GetPlayerVirtualWorld(playerid);
    new i2 = GetPlayerInterior(t), w2 = GetPlayerVirtualWorld(t);

    SetPlayerInterior(playerid, i2);
    SetPlayerVirtualWorld(playerid, w2);
    SetPlayerPosition(playerid, x2, y2, z2, a2);

    SetPlayerInterior(t, i1);
    SetPlayerVirtualWorld(t, w1);
    SetPlayerPosition(t, x1, y1, z1, a1);

    new m[128];

    format(m, sizeof(m), "~b~SWAPPED WITH ~w~%s~n~~b~%d LEFT", pName[t], uses - (spent + 1));
    GameTextForPlayer(playerid, m, 3000, 3);

    format(m, sizeof(m), "~y~%s ~w~SWAPPED WITH YOU", pName[playerid]);
    GameTextForPlayer(t, m, 3000, 3);

    PlayerPlaySound(playerid, 1057, 0.0, 0.0, 0.0);
    PlayerPlaySound(t, 1057, 0.0, 0.0, 0.0);
    return 1;
}

// -------------------------------------------------------------- /magnet ----
// He is pulled back whenever he gets further away than the gap, for three
// minutes. Not a constant teleport: that would make him unplayable and would
// fight his own movement every tick.
forward VipMagnetTick(playerid);
public VipMagnetTick(playerid)
{
    new t = GetPVarInt(playerid, "MagnetOn") - 1;

    if(t < 0) return 1;

    if(!IsPlayerConnected(playerid) || !IsPlayerConnected(t))
        return VipMagnetOff(playerid);

    if(gettime() >= GetPVarInt(playerid, "MagnetUntil"))
    {
        GameTextForPlayer(t, "~g~MAGNET OVER", 3000, 3);
        return VipMagnetOff(playerid);
    }

    // Out of freeroam on either side ends it -- he is not being dragged into
    // somebody's derby.
    if(!VipInFreeroam(playerid) || !VipInFreeroam(t)) return VipMagnetOff(playerid);

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    if(!IsPlayerInRangeOfPoint(t, VIP_MAGNET_GAP, x, y, z))
    {
        new Float:a;

        GetPlayerFacingAngle(playerid, a);

        SetPlayerInterior(t, GetPlayerInterior(playerid));
        SetPlayerVirtualWorld(t, GetPlayerVirtualWorld(playerid));
        SetPlayerPosition(t, x, y, z + 0.6, a);
    }

    SetTimerEx("VipMagnetTick", 1000, false, "i", playerid);
    return 1;
}

stock VipMagnetOff(playerid)
{
    DeletePVar(playerid, "MagnetOn");
    DeletePVar(playerid, "MagnetUntil");
    return 1;
}

CMD:magnet(playerid, params[])
{
    if(pPremium[playerid] < 1) return RequireVipTier(playerid, 1);
    if(VipFreeroamOnly(playerid)) return 1;

    // Already holding one.
    if(GetPVarInt(playerid, "MagnetOn"))
    {
        VipMagnetOff(playerid);
        return GameTextForPlayer(playerid, "~g~MAGNET OFF", 3000, 3);
    }

    new t;

    if(sscanf(params, "k<player_name>", t)) return Usage(playerid, "/magnet <ID/Name>");

    new bad = VipTargetOK(playerid, t);

    if(bad != -1) return bad;

    if(GetPVarInt(t, "MagsOff"))
        return Error(playerid, "That player has /magsoff on -- he is not to be magneted.");

    new left = VipCd(playerid, "Magnet", VIP_MAGNET_CD);

    if(left > 0) return VipCdSay(playerid, left);

    SetPVarInt(playerid, "MagnetOn", t + 1);
    SetPVarInt(playerid, "MagnetUntil", gettime() + VIP_MAGNET_FOR);

    SetTimerEx("VipMagnetTick", 1000, false, "i", playerid);

    new m[128];

    format(m, sizeof(m), "~b~MAGNET ON ~w~%s~n~~b~3 MINUTES", pName[t]);
    GameTextForPlayer(playerid, m, 4000, 3);

    format(m, sizeof(m), "~y~%s ~w~HAS YOU ON A MAGNET~n~~w~3 MINUTES", pName[playerid]);
    GameTextForPlayer(t, m, 4000, 3);

    PlayerPlaySound(t, 1057, 0.0, 0.0, 0.0);
    return 1;
}

// ---------------------------------------------------------------- /hide ----
// The whole of /hide now. The staff list moved to /ahide.
// ------------------------------------------------- /magsoff, /swapsoff ----
// A man who does not want to be somebody else's toy says so once. These are
// not VIP commands on purpose: the people they protect are the ones without
// the tier, and a power you cannot refuse is not a perk, it is a nuisance.
//
// Held for the session rather than the account -- it is a mood, not a setting.
CMD:magsoff(playerid)
{
    new on = GetPVarInt(playerid, "MagsOff") ? 0 : 1;

    SetPVarInt(playerid, "MagsOff", on);

    if(on)
    {
        SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY2_E"Nobody can put a magnet on you now. "WHITE_E"/magsoff "GREY2_E"again to allow it.");
        return GameTextForPlayer(playerid, "~g~MAGNET: OFF", 3000, 3);
    }

    SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY2_E"You can be magneted again.");
    return GameTextForPlayer(playerid, "~y~MAGNET: ON", 3000, 3);
}

CMD:swapsoff(playerid)
{
    new on = GetPVarInt(playerid, "SwapsOff") ? 0 : 1;

    SetPVarInt(playerid, "SwapsOff", on);

    if(on)
    {
        SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY2_E"Nobody can swap places with you now. "WHITE_E"/swapsoff "GREY2_E"again to allow it.");
        return GameTextForPlayer(playerid, "~g~SWAP: OFF", 3000, 3);
    }

    SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY2_E"You can be swapped again.");
    return GameTextForPlayer(playerid, "~y~SWAP: ON", 3000, 3);
}

CMD:hide(playerid)
{
    if(!VipInCnR(playerid))
        return Error(playerid, "/hide works inside a Cops and Robbers round. Staff: /ahide.");

    if(pPremium[playerid] < VIP_HIDE_TIER)
    {
        return RequireVipTier(playerid, VIP_HIDE_TIER);
    }

    if(GetPVarInt(playerid, "VipRadarHide"))
    {
        DeletePVar(playerid, "VipRadarHide");
        Arr_WantedColour(playerid);

        return GameTextForPlayer(playerid, "~g~BACK ON THE RADAR", 3000, 3);
    }

    new left = VipCd(playerid, "Hide", VIP_HIDE_CD);

    if(left > 0) return VipCdSay(playerid, left);

    SetPVarInt(playerid, "VipRadarHide", 1);

    // The colour is the blip. Alpha zero takes the dot off every radar while
    // the name over his head stays exactly as it was.
    Arr_WantedColour(playerid);

    GameTextForPlayer(playerid, "~g~HIDDEN FROM RADAR~n~~w~/hide again to show", 4000, 3);
    return 1;
}

// ------------------------------------------------------------------ laser --
// The four laser models the toy already used, named rather than drawn out of
// a hat. That is the whole difference: it was random(4), so nobody could keep
// the colour he liked.

#define VLASER_SLOT         ATTACHOBJECT_SLOT_CUSTOM

new const gVLaser[][] =
{
    {19080}, {19081}, {19082}, {19083}
};

new const gVLaserName[][] =
{
    "red", "green", "blue", "white"
};

// What Void typed. The VIP commands are all v-something, but nobody reaches
// for /vlaser when the thing is called a laser.
CMD:laser(playerid, params[]) return cmd_vlaser(playerid, params);

CMD:vlaser(playerid, params[])
{
    if(pPremium[playerid] < 1) return RequireVipTier(playerid, 1);

    new word[10];

    if(sscanf(params, "s[10]", word))
        return Usage(playerid, "/vlaser <red/green/blue/white/off>");

    if(!strcmp(word, "off", true))
    {
        if(IsPlayerAttachedObjectSlotUsed(playerid, VLASER_SLOT))
            RemovePlayerAttachedObject(playerid, VLASER_SLOT);

        DeletePVar(playerid, "VLaser");
        return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Laser off.");
    }

    new pick = -1;

    for(new i = 0; i < sizeof(gVLaserName); i++)
        if(!strcmp(word, gVLaserName[i], true)) pick = i;

    if(pick == -1)
        return Usage(playerid, "/vlaser <red/green/blue/white/off>");

    // Bone 6 is the weapon hand -- the same place and the same offsets the toy
    // used, so it sits on the gun exactly as it always did.
    SetPlayerAttachedObject(playerid, VLASER_SLOT, gVLaser[pick][0], 6,
        0.075554, 0.019184, 0.018647, 90.0, 0.0, 90.0, 1.0, 1.0, 1.0);

    SetPVarInt(playerid, "VLaser", pick + 1);

    new m[96];

    format(m, sizeof(m), ""RED_E"Server: "GREY_E"Laser on, %s. "WHITE_E"/vlaser off "GREY_E"to take it off.", gVLaserName[pick]);
    return SendClientMessage(playerid, COLOR_GREY, m);
}

// ------------------------------------------------------------ healing a man --
// Written together, because that is how Void asks for it: /vheal2 7 heals
// player 7. /vheal 7 does the same thing -- both reach the same code -- but a
// command with its own name reads as its own thing.
CMD:vheal2(playerid, params[])
{
    // Healing another player is Legendary and Emperor only, so /vheal2 -- which
    // is always aimed at somebody else -- is gated here up front, rather than
    // letting a lower tier through to be told no further in.
    if(pPremium[playerid] < 4) return RequireVipTier(playerid, 4);

    if(isnull(params))
        return Usage(playerid, "/vheal2 <ID/Name>  -  heals somebody standing next to you");

    return cmd_vheal(playerid, params);
}

// /vheal on its own is his own health, as it always was. With a name or an id
// it is somebody else's, and that comes out of an allowance of its own.

CMD:vheal(playerid, params[])
{
    if(pPremium[playerid] < 1) return RequireVipTier(playerid, 1);
    if(!VipHereAllowed(playerid)) return VipHereDenied(playerid);

    // Nothing after the command: heal himself, the way it has always worked.
    if(isnull(params)) return VipHealSelf(playerid);

    if(VipHealOtherUses(pPremium[playerid]) < 1)
        return Error(playerid, "Only Legendary and Emperor can heal another player.");

    new t;

    if(sscanf(params, "k<player_name>", t))
        return Usage(playerid, "/vheal <ID/Name>  -  or /vheal on its own to heal yourself");

    if(t == INVALID_PLAYER_ID || !IsPlayerConnected(t))
        return Error(playerid, "Player not connected!");

    if(t == playerid) return VipHealSelf(playerid);

    if(!pSpawned[t]) return Error(playerid, "That player has not spawned yet.");

    // Close enough to reach him. Healing somebody across the city is not a
    // hand on the shoulder, it is a spell.
    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    if(!IsPlayerInRangeOfPoint(t, 8.0, x, y, z))
        return Error(playerid, "Stand next to him.");

    new Float:cur;

    GetPlayerHealth(t, cur);

    if(cur >= 99.0) return Error(playerid, "He is already whole.");

    new left = VipUsesTake(playerid, VUSE_HEALOTHER);

    if(left == -1) return GameTextForPlayer(playerid, "~r~NO HEALS2 LEFT", 4000, 3);

    // Health and the vest. One of the two is half a heal, and the tier is
    // sold as a heal.
    SetPlayerHealth(t, 100.0);
    SetPlayerArmour(t, 100.0);

    new m[128];

    format(m, sizeof(m), "~b~HEALED ~w~%s~n~~b~%d LEFT", pName[t], left);
    GameTextForPlayer(playerid, m, 3000, 3);

    format(m, sizeof(m), "~g~%s ~w~HEALED YOU", pName[playerid]);
    GameTextForPlayer(t, m, 3000, 3);

    PlayerPlaySound(playerid, 1057, 0.0, 0.0, 0.0);
    PlayerPlaySound(t, 1057, 0.0, 0.0, 0.0);
    return 1;
}

// How much car a tier is given.
//
// A hundred is an ordinary vehicle. SA-MP is content with more than its usual
// 1000 and the bar above the roof already divides anything over 1000 by ten,
// so 250 shows as 250% with nothing else changed.
//
// These figures are a proposal: Void asked for a percentage by tier and did
// not name them. Royal is barely above ordinary, Emperor is plainly hard to
// kill, and the whole ladder is this one function.
stock VipCarHp(tier)
{
    switch(tier)
    {
        case 1: return 110;     // Royal
        case 2: return 130;     // Prime
        case 3: return 160;     // Elite
        case 4: return 200;     // Legendary
        case 5: return 250;     // Emperor
    }

    return 100;
}

// Applied to whatever car he has just been given -- his own in the round, or
// the one a derby map handed him. Both land in pSpawnVehicle, which is why
// this only has to know about that.
stock VipCarHpApply(playerid)
{
    if(pPremium[playerid] < 1) return 0;

    new v = pSpawnVehicle[playerid];

    if(v < 1 || v >= MAX_VEHICLES) return 0;

    new pct = VipCarHp(pPremium[playerid]);

    if(pct <= 100) return 0;

    SetVehicleHealth(v, 10.0 * float(pct));
    return 1;
}

CMD:vfix(playerid)
{
    if(pPremium[playerid] < 1) return RequireVipTier(playerid, 1);

    // The round or a derby, rather than the round alone.
    if(!VipRepairHere(playerid))
        return Error(playerid, "This works in Cops and Robbers only.");

    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER)
        return GameTextForPlayer(playerid, "~y~YOU ARE NOT DRIVING", 3000, 3);

    new left = VipUsesTake(playerid, VUSE_FIX);
    if(left == -1) return GameTextForPlayer(playerid, "~r~NO FIXES LEFT", 4000, 3);

    new v = GetPlayerVehicleID(playerid), pct = VipFixPct(pPremium[playerid]);

    RepairVehicle(v);
    SetVehicleHealth(v, 10.0 * float(pct));

    new t[80];
    if(VipInCnR(playerid)) format(t, sizeof(t), "~b~YOU FIXED YOUR CAR: ~w~%d FIXES LEFT", left);
    else format(t, sizeof(t), "~b~YOU FIXED YOUR CAR: ~w~%d%%", pct);

    GameTextForPlayer(playerid, t, 3000, 3);
    PlayerPlaySound(playerid, 1057, 0.0, 0.0, 0.0);
    return 1;
}

// What /vheal has always done, moved into a function so the command can
// choose between this and healing somebody else. The two guards it used to
// carry are on the command now, which is the only way in.
stock VipHealSelf(playerid)
{
    new pct = VipRestorePct(pPremium[playerid]);
    new Float:cur, Float:want = float(pct);

    GetPlayerHealth(playerid, cur);
    if(want <= cur) return GameTextForPlayer(playerid, "~y~YOU ARE ALREADY HEALTHIER THAN THAT", 4000, 3);

    new left = VipUsesTake(playerid, VUSE_HEAL);
    if(left == -1) return GameTextForPlayer(playerid, "~r~NO HEALS LEFT", 4000, 3);

    SetPlayerHealth(playerid, want);

    // And the vest that goes with it.
    new arm = VipArmourPct(pPremium[playerid]);
    new Float:curarm;

    GetPlayerArmour(playerid, curarm);

    if(float(arm) > curarm) SetPlayerArmour(playerid, float(arm));

    new t[80];
    if(VipInCnR(playerid)) format(t, sizeof(t), "~b~YOU HEALED YOURSELF~n~~w~%d LEFT", left);
    else format(t, sizeof(t), "~b~YOU HEALED YOURSELF: ~w~%d%%", pct);
    GameTextForPlayer(playerid, t, 3000, 3);
    PlayerPlaySound(playerid, 1057, 0.0, 0.0, 0.0);
    return 1;
}

CMD:vjp(playerid) return cmd_vipjp(playerid);
CMD:vipjp(playerid)
{
    if(pPremium[playerid] < 1) return RequireVipTier(playerid, 1);
    if(!VipHereAllowed(playerid)) return VipHereDenied(playerid);

    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT)
        return GameTextForPlayer(playerid, "~y~YOU MUST BE ON FOOT", 3000, 3);

    new left = VipUsesTake(playerid, VUSE_JP);
    if(left == -1) return GameTextForPlayer(playerid, "~r~NO JETPACKS LEFT", 4000, 3);

    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_USEJETPACK);

    new t[80];

    // An Emperor has no count to read, so he is not shown one.
    if(pPremium[playerid] == 5) format(t, sizeof(t), "~b~JETPACK SPAWNED");
    else if(VipInCnR(playerid)) format(t, sizeof(t), "~b~JETPACK~n~~w~%d LEFT", left);
    else format(t, sizeof(t), "~b~JETPACK");

    GameTextForPlayer(playerid, t, 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                          vehicle condition readout
// -----------------------------------------------------------------------------
// A vehicle runs from 1000 down to 250, where it catches fire, so the number on
// screen is simply health divided by ten. The colour is the warning.

new PlayerText:pVehTD[MAX_PLAYERS];
new bool:pVehTDMade[MAX_PLAYERS];
new pVehShown[MAX_PLAYERS];         // last percentage pushed, -1 when hidden
new pVehLast[MAX_PLAYERS];          // vehicle the nitro was last fitted to

stock VehHealthColor(pct)
{
    // Anything a VIP repair pushed above a hundred stays lime until it wears
    // back down into the normal bands.
    if(pct > 100) return 0x00FF00FF;
    if(pct <= 25) return 0xFF0000FF;
    if(pct <= 30) return 0xFF6600FF;
    if(pct <= 40) return 0xFFA500FF;
    if(pct <= 60) return 0xFFFF00FF;
    return 0x00FF00FF;
}

forward VehHealthTick(playerid);
public VehHealthTick(playerid)
{
    // The condition is read off the label on the car itself now, so nothing is
    // drawn in the corner. What is left here is the nitro.
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER || !VipInCnR(playerid))
    {
        pVehLast[playerid] = 0;
        return 1;
    }

    new vid = GetPlayerVehicleID(playerid);

    // Every VIP drives with nitro in CnR. Fitted once per vehicle, not every
    // second, or it would be a packet storm.
    if(pPremium[playerid] >= 1 && pVehLast[playerid] != vid)
    {
        pVehLast[playerid] = vid;
        AddVehicleComponent(vid, 1010);
    }

    return 1;
}

stock VehHealthReset(playerid)
{
    pVehTDMade[playerid] = false;
    pVehShown[playerid] = -1;
    return 1;
}

// -----------------------------------------------------------------------------
//                              hit marker
// -----------------------------------------------------------------------------
// Shooting somebody plays a tick and puts their name and remaining condition at
// the top of the screen. Health and armour together, so the number runs from
// 200 down to nothing and you can see the vest go before the man does.

#define HIT_SOUND           17802
#define HIT_HOLD            1500    // milliseconds the readout stays up

new PlayerText:pHitTD[MAX_PLAYERS];
new PlayerText:pHitPct[MAX_PLAYERS];
new bool:pHitMade[MAX_PLAYERS];
new pHitUntil[MAX_PLAYERS];
new pHitShown[MAX_PLAYERS];

// The client reports a hit it has landed before it reports the health that
// followed it. Between those two messages every further hit reads the same
// stale figure, so a burst of four looked like one. Damage is added up against
// the last figure the server actually gave us until it gives us a new one.
new pHitTarget[MAX_PLAYERS];
new Float:pHitBase[MAX_PLAYERS];
new Float:pHitSpent[MAX_PLAYERS];

stock HitUpper(text[])
{
    for(new i = 0; text[i] != EOS; i++)
    {
        if('a' <= text[i] <= 'z') text[i] -= 32;
    }
    return 1;
}

stock HitMarkerColor(pts)
{
    if(pts <= 25) return 0xFF0000FF;
    if(pts <= 60) return 0xFF6600FF;
    if(pts <= 100) return 0xFFFF00FF;
    return 0x00FF00FF;
}

stock HitMarker(playerid, targetid, Float:dealt)
{
    new t[64], Float:hp, Float:ar;

    if(!IsPlayerConnected(targetid)) return 0;

    // The godmode flag stays set when a player walks into a deathmatch, but in
    // there it stops nothing -- he bleeds like anyone else. Reading the flag on
    // its own is what put GOD over a man whose health was going down.
    new bool:untouchable = (GOD[targetid] == 1 && InDM[targetid] == 0
        && pGZWar[targetid] == -1 && doingStunt[targetid] == 0 && InEvent[targetid] == 0);

    if(!pHitMade[playerid])
    {
        // The name ends where the number begins, so the pair reads centred.
        pHitTD[playerid] = CreatePlayerTextDraw(playerid, 320.0, 86.0, "-");
        PlayerTextDrawFont(playerid, pHitTD[playerid], 1);
        PlayerTextDrawLetterSize(playerid, pHitTD[playerid], 0.40, 2.0);
        PlayerTextDrawAlignment(playerid, pHitTD[playerid], 3);
        PlayerTextDrawColor(playerid, pHitTD[playerid], 0xFFFF00FF);
        PlayerTextDrawSetShadow(playerid, pHitTD[playerid], 0);
        PlayerTextDrawSetOutline(playerid, pHitTD[playerid], 1);

        pHitPct[playerid] = CreatePlayerTextDraw(playerid, 320.0, 86.0, "-");
        PlayerTextDrawFont(playerid, pHitPct[playerid], 1);
        PlayerTextDrawLetterSize(playerid, pHitPct[playerid], 0.40, 2.0);
        PlayerTextDrawAlignment(playerid, pHitPct[playerid], 1);
        PlayerTextDrawColor(playerid, pHitPct[playerid], 0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid, pHitPct[playerid], 0);
        PlayerTextDrawSetOutline(playerid, pHitPct[playerid], 1);

        pHitMade[playerid] = true;
        pHitShown[playerid] = -1;
    }

    GetPlayerHealth(targetid, hp);
    GetPlayerArmour(targetid, ar);

    // Health and armour together: the vest is what the first bullets go into,
    // so counting only health would read as no damage at all until it broke.
    new pts = floatround(hp + ar);

    // A new man, or one who has healed, starts from whatever he is on now.
    // Otherwise the figure is only allowed to fall -- a sync arriving late
    // must not make him look healthier than the last thing that was shown.
    if(targetid == pHitTarget[playerid] && pHitShown[playerid] != -1
        && pts > pHitShown[playerid] && (pts - pHitShown[playerid]) < 20)
        pts = pHitShown[playerid];

    pHitTarget[playerid] = targetid;

    if(pts < 0) pts = 0;
    if(pts > 200) pts = 200;

    format(t, sizeof(t), "%s:", pName[targetid]);
    HitUpper(t);
    PlayerTextDrawSetString(playerid, pHitTD[playerid], t);
    PlayerTextDrawShow(playerid, pHitTD[playerid]);

    if(untouchable) format(t, sizeof(t), "GOD");
    else format(t, sizeof(t), "%d%%", pts);

    PlayerTextDrawColor(playerid, pHitPct[playerid], untouchable ? 0x15D4EDFF : 0xFFFFFFFF);
    PlayerTextDrawSetString(playerid, pHitPct[playerid], t);
    PlayerTextDrawShow(playerid, pHitPct[playerid]);

    pHitUntil[playerid] = GetTickCount() + HIT_HOLD;
    pHitShown[playerid] = pts;

    // Only ever heard on a hit landing. Nothing else in the game plays it.
    PlayerPlaySound(playerid, HIT_SOUND, 0.0, 0.0, 0.0);

    SetTimerEx("HitMarkerOff", HIT_HOLD + 50, false, "i", playerid);
    return 1;
}

// Subtracting the two tick counts rather than comparing them keeps this honest
// across the wrap at twenty five days.
forward HitMarkerOff(playerid);
public HitMarkerOff(playerid)
{
    if(!IsPlayerConnected(playerid) || !pHitMade[playerid]) return 1;
    if(pHitShown[playerid] == -1) return 1;
    if((GetTickCount() - pHitUntil[playerid]) < 0) return 1;

    PlayerTextDrawHide(playerid, pHitTD[playerid]);
    PlayerTextDrawHide(playerid, pHitPct[playerid]);
    pHitShown[playerid] = -1;
    return 1;
}

// Cleared by the same one second tick that runs everything else.
forward HitMarkerTick(playerid);
public HitMarkerTick(playerid)
{
    if(!pHitMade[playerid] || pHitShown[playerid] == -1) return 1;
    if((GetTickCount() - pHitUntil[playerid]) < 0) return 1;

    PlayerTextDrawHide(playerid, pHitTD[playerid]);
    PlayerTextDrawHide(playerid, pHitPct[playerid]);
    pHitShown[playerid] = -1;
    return 1;
}

stock HitMarkerReset(playerid)
{
    pHitTarget[playerid] = INVALID_PLAYER_ID;
    pHitBase[playerid] = 0.0;
    pHitSpent[playerid] = 0.0;
    pHitMade[playerid] = false;
    pHitShown[playerid] = -1;
    pHitUntil[playerid] = 0;
    return 1;
}

// Godmode cannot be switched on inside CnR or any DM, so the only way a set can
// go missing there is the minigame handing out its own guns. Stepping back into
// freeroam is the moment to give the player his own loadout again.
forward WSetDMTick(playerid);
public WSetDMTick(playerid)
{
    new now = InDM[playerid];

    if(now == pWasInDM[playerid]) return 1;

    new was = pWasInDM[playerid];
    pWasInDM[playerid] = now;

    if(was != 0 && now == 0 && GOD[playerid] == 0) WSet_GiveActive(playerid);
    return 1;
}
