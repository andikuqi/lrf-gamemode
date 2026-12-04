// People standing in the street, and what happens when you mug one.
//
// Actors, like the Ammu clerk: no bot, no player slot, no connection. They
// stand where they are put, cannot be shot and cannot be moved. Placed from
// anywhere, they exist in world 20 only -- the round's street.

#define PED_MAX             40
#define PED_WORLD           20
#define PED_FILE            "streetpeds.txt"
#define PED_ADMIN           8
#define PED_NEAR            2.5         // how close you must be to mug one
#define PED_STREAM          120.0
#define PED_COOLDOWN        60          // seconds before he has anything again

// Pocket money. A till is worth twenty times this, and that is the point:
// mugging is the small crime you commit because somebody is standing there.
#define PED_MIN             400
#define PED_MAX_TAKE        1800

// Ordinary people. Nobody in uniform, nobody who looks like a dealer.
new const gPedSkins[] =
{
    1, 2, 7, 14, 23, 29, 41, 56, 60, 72,
    87, 98, 101, 128, 141, 152, 171, 186, 199, 211
};

new Float:gPedAt[PED_MAX][4];
new gPedSkin[PED_MAX];
new gPedActor[PED_MAX];
new gPedTaken[PED_MAX];             // gettime() when he was last robbed
new gPedN;

stock Ped_Rebuild()
{
    for(new i = 0; i < PED_MAX; i++)
    {
        if(gPedActor[i] > 0 && IsValidActor(gPedActor[i]))
        {
            DestroyActor(gPedActor[i]);
            gPedActor[i] = 0;
        }

        if(i >= gPedN) continue;

        gPedActor[i] = CreateActor(gPedSkin[i],
            gPedAt[i][0], gPedAt[i][1], gPedAt[i][2], gPedAt[i][3]);

        if(gPedActor[i] <= 0) continue;

        SetActorVirtualWorld(gPedActor[i], PED_WORLD);

        // Scenery. Shooting the scenery is not a mechanic.
        SetActorInvulnerable(gPedActor[i], true);
    }

    return 1;
}

stock Ped_Save()
{
    new File:f = fopen(PED_FILE, io_write), line[120];

    if(!f) return 0;

    for(new i = 0; i < gPedN; i++)
    {
        format(line, sizeof(line), "ped %d %f %f %f %f\r\n",
            gPedSkin[i], gPedAt[i][0], gPedAt[i][1], gPedAt[i][2], gPedAt[i][3]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock Ped_Load()
{
    new File:f = fopen(PED_FILE, io_read), line[120];

    gPedN = 0;

    if(!f) return 0;

    while(fread(f, line))
    {
        new tag[8], sk, Float:d[4];

        if(sscanf(line, "s[8]dffff", tag, sk, d[0], d[1], d[2], d[3])) continue;
        if(strcmp(tag, "ped", true)) continue;
        if(gPedN >= PED_MAX) break;

        gPedSkin[gPedN] = sk;
        gPedAt[gPedN][0] = d[0];
        gPedAt[gPedN][1] = d[1];
        gPedAt[gPedN][2] = d[2];
        gPedAt[gPedN][3] = d[3];
        gPedN++;
    }

    fclose(f);

    printf("[PEDS] %d people standing in the street.", gPedN);
    return Ped_Rebuild();
}

// The nearest one worth mugging, or -1.
stock Ped_Near(playerid)
{
    if(InDM[playerid] != 13) return -1;
    if(GetPlayerVirtualWorld(playerid) != PED_WORLD) return -1;
    if(GetPlayerInterior(playerid) != 0) return -1;

    // Police do not mug people.
    if(GetPVarInt(playerid, "Cop") != 0) return -1;
    if(pJail[playerid] > 0) return -1;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    for(new i = 0; i < gPedN; i++)
    {
        if(VectorSize(gPedAt[i][0] - x, gPedAt[i][1] - y, gPedAt[i][2] - z) > PED_NEAR)
            continue;

        return i;
    }

    return -1;
}

// Shown in the round's prompt box while he is standing next to somebody.
stock Ped_OnUpdate(playerid)
{
    new i = Ped_Near(playerid);

    if(i == -1) return 0;

    if(gettime() - gPedTaken[i] < PED_COOLDOWN) return 0;

    // The key is the pedestrian, so the box only redraws when it changes.
    Deal_Prompt(playerid, "Press H to Mug this person", 7000000 + i);
    return 1;
}

// H, at the end of the chain: an arrest, an escape, a till and a bribe all
// mean more than this.
stock Ped_OnKey(playerid, newkeys)
{
    if(!(newkeys & (KEY_CTRL_BACK | KEY_SUBMISSION | KEY_CROUCH))) return 0;

    new i = Ped_Near(playerid);

    if(i == -1) return 0;

    new left = PED_COOLDOWN - (gettime() - gPedTaken[i]);

    if(left > 0)
    {
        new w[80];

        format(w, sizeof(w), "~y~NOTHING LEFT~n~~w~%ds", left);
        Arr_Big(playerid, w, 2000);
        return 1;
    }

    gPedTaken[i] = gettime();

    new took = PED_MIN + random(PED_MAX_TAKE - PED_MIN);

    GivePlayerCash(playerid, took);

    // Hands up, for as long as the animation holds.
    if(gPedActor[i] > 0 && IsValidActor(gPedActor[i]))
        ApplyActorAnimation(gPedActor[i], "ROB_BANK", "SHP_HandsUp_Scr", 4.0, 0, 0, 0, 1, 0);

    new m[96];

    format(m, sizeof(m), "~g~MUGGED~n~~w~$%s", ToCurrency(took));
    Arr_Big(playerid, m, 3000);

    PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);

    // One star, and the street hears about it. Robbing a person in the open is
    // a small crime, but it is a crime somebody can watch you commit.
    if(GetPlayerWantedLevel(playerid) < 1) SetPlayerWantedLevel(playerid, 1);

    Arr_WantedColour(playerid);
    Arr_Radio(playerid, "Mugging", "");

    Deal_PromptHide(playerid);
    return 1;
}

// -----------------------------------------------------------------------------
//                               placing them
// -----------------------------------------------------------------------------

CMD:setped(playerid)
{
    if(pAdmin[playerid] < PED_ADMIN)
        return Error(playerid, "You are not authorized to use this command!");

    if(gPedN >= PED_MAX)
        return Error(playerid, "There is no room for another person in the street.");

    new Float:x, Float:y, Float:z, Float:a;

    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    gPedSkin[gPedN] = gPedSkins[random(sizeof(gPedSkins))];
    gPedAt[gPedN][0] = x;
    gPedAt[gPedN][1] = y;
    gPedAt[gPedN][2] = z;
    gPedAt[gPedN][3] = a;
    gPedN++;

    Ped_Save();
    Ped_Rebuild();

    new m[144];

    format(m, sizeof(m), ""RED_E"Server: "GREY_E"Person placed (%d of %d). They exist in the round, not in freeroam.",
        gPedN, PED_MAX);

    return SendClientMessage(playerid, COLOR_GREY, m);
}

CMD:delped(playerid)
{
    if(pAdmin[playerid] < PED_ADMIN)
        return Error(playerid, "You are not authorized to use this command!");

    new Float:x, Float:y, Float:z, best = -1, Float:bestd = 8.0;

    GetPlayerPos(playerid, x, y, z);

    for(new i = 0; i < gPedN; i++)
    {
        new Float:d = VectorSize(gPedAt[i][0] - x, gPedAt[i][1] - y, gPedAt[i][2] - z);

        if(d < bestd) bestd = d, best = i;
    }

    if(best == -1) return Error(playerid, "Stand next to the person you want removed.");

    gPedN--;

    if(best != gPedN)
    {
        gPedSkin[best] = gPedSkin[gPedN];
        gPedAt[best][0] = gPedAt[gPedN][0];
        gPedAt[best][1] = gPedAt[gPedN][1];
        gPedAt[best][2] = gPedAt[gPedN][2];
        gPedAt[best][3] = gPedAt[gPedN][3];
    }

    Ped_Save();
    Ped_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Person removed.");
}

CMD:pedlist(playerid)
{
    if(pAdmin[playerid] < PED_ADMIN)
        return Error(playerid, "You are not authorized to use this command!");

    if(!gPedN) return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Nobody placed in the street yet.");

    new s[1400], row[140];

    for(new i = 0; i < gPedN; i++)
    {
        new cc = CnrCityAt(gPedAt[i][0], gPedAt[i][1]);

        format(row, sizeof(row), ""WHITE_E"%d. "LB_E"%s  "GREY_E"skin %d  %0.1f %0.1f %0.1f\n",
            i + 1, (cc == -1) ? ("outside") : (gCnrCityName[cc]),
            gPedSkin[i], gPedAt[i][0], gPedAt[i][1], gPedAt[i][2]);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        "People in the street", s, "Close", "");
}
