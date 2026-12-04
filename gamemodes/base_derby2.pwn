// =============================================================================
//                      What the derby says while it happens
// =============================================================================
// The round itself was fine and the telling of it was not. A man fell off a
// map and read "[DERBY] Void(0) has fell off the map!" in the same grey as
// everything else, then sat looking at a static camera until the round ended.
//
// So: the drop is announced across the middle of the screen where he is
// already looking, the chat line is in his own colour and says how long he
// lasted, he watches the rest of the fight from inside it, and when it is over
// everybody gets the same board -- winner first, then whoever lasted longest.

#define DRB_NAMES           11

new const gDrbMapName[DRB_NAMES][] =
{
    "Sport Car Madness", "Skyscraper", "Rocky Roads", "Tropical Roads",
    "Mine Madness", "Egypt", "Ramp Tower", "Waterfall",
    "Sports Car Madness 2", "Flatline Park", "WaterFall 2"
};

// When the round began, so every survival time is measured from one clock
// rather than from whenever each man happened to spawn.
new gDrbStart;

// Seconds each player lasted, and the order they went out in. Place 0 means
// still alive; the winner is given the best place when the round is decided.
new gDrbAlive[MAX_PLAYERS];
new gDrbPlace[MAX_PLAYERS];
new gDrbOut;                            // how many have gone out so far

// Who a dropped player is watching.
new gDrbWatch[MAX_PLAYERS];

stock Derby_MapName(out[], size)
{
    new i = CurrentDerbyMap - 1;

    if(i < 0 || i >= DRB_NAMES) return format(out, size, "the derby");

    return format(out, size, "%s", gDrbMapName[i]);
}

// hh:mm:ss. A derby never runs an hour, but the leading 00: is what makes the
// three parts read as a time.
stock Derby_Clock(secs, out[], size)
{
    if(secs < 0) secs = 0;

    return format(out, size, "%02d:%02d:%02d", secs / 3600, (secs / 60) % 60, secs % 60);
}

stock Derby_RoundStart()
{
    gDrbStart = gettime();
    gDrbOut = 0;

    foreach(new i : Player)
    {
        gDrbAlive[i] = 0;
        gDrbPlace[i] = 0;

        // A camera left over from the round before is why somebody found
        // himself watching a stranger the moment a new one started.
        if(gDrbWatch[i] != INVALID_PLAYER_ID) Derby_StopWatching(i);

        gDrbWatch[i] = INVALID_PLAYER_ID;

        // A car a player owns belongs in freeroam. If one has found its way
        // into the derby world -- and one had, which is how an Infernus ended
        // up on a derby map -- it goes back out. The round gives everybody the
        // same car on purpose.
        for(new k = 0; k < 2; k++)
        {
            new v = PlayerVehicle[i][k];

            if(v < 1 || v >= MAX_VEHICLES) continue;
            if(GetVehicleVirtualWorld(v) != DERBY_WORLD) continue;

            SetVehicleVirtualWorld(v, 0);
        }
    }
    return 1;
}

// Somebody still in it, other than the man asking. INVALID_PLAYER_ID when the
// round is down to nobody, which the caller has to handle.
stock Derby_NextAlive(playerid, from, dir)
{
    new n = 0;

    for(new step = 1; step <= MAX_PLAYERS; step++)
    {
        n = from + (dir * step);

        while(n < 0) n += MAX_PLAYERS;

        n = n % MAX_PLAYERS;

        if(n == playerid) continue;
        if(!IsPlayerConnected(n)) continue;
        if(doingStunt[n] != 19 || !DerbyWinner[n]) continue;

        return n;
    }
    return INVALID_PLAYER_ID;
}

stock Derby_Watch(playerid, who)
{
    if(who == INVALID_PLAYER_ID) return 0;

    gDrbWatch[playerid] = who;

    SetPlayerVirtualWorld(playerid, DERBY_WORLD);

    // A man in a car is watched through the car, or the camera sits on the
    // ground where he used to stand.
    if(IsPlayerInAnyVehicle(who)) PlayerSpectateVehicle(playerid, GetPlayerVehicleID(who));
    else PlayerSpectatePlayer(playerid, who);

    new t[110];

    format(t, sizeof(t), "~w~WATCHING ~y~%s~n~~w~~h~A ~s~and ~w~~h~S ~s~to change", pName[who]);

    InfoTD_MSG(playerid, 4000, t);
    return 1;
}

stock Derby_StopWatching(playerid)
{
    if(gDrbWatch[playerid] == INVALID_PLAYER_ID) return 0;

    gDrbWatch[playerid] = INVALID_PLAYER_ID;

    TogglePlayerSpectating(playerid, 0);
    return 1;
}

// A and S, or the arrows -- whatever a player reaches for.
stock Derby_OnKey(playerid, newkeys)
{
    if(gDrbWatch[playerid] == INVALID_PLAYER_ID) return 0;

    new dir = 0;

    if(newkeys & KEY_ANALOG_LEFT || newkeys & KEY_LEFT) dir = -1;
    else if(newkeys & KEY_ANALOG_RIGHT || newkeys & KEY_RIGHT) dir = 1;
    else if(newkeys & KEY_WALK) dir = 1;

    if(!dir) return 0;

    new who = Derby_NextAlive(playerid, gDrbWatch[playerid], dir);

    if(who == INVALID_PLAYER_ID) return 0;

    Derby_Watch(playerid, who);
    return 1;
}

stock Drb_TagColour(playerid)
{
    switch(pPremium[playerid])
    {
        case 1: return 0x00FFFF;
        case 2: return 0x3BBD44;
        case 3: return 0xDB881A;
        case 4: return 0xFFD700;
        case 5: return 0xFF0000;
    }
    return 0xFFFFFF;
}

stock Drb_TagsHide(playerid)
{
    if(vip3D[playerid] != Text3D:-1)
    {
        DestroyDynamic3DTextLabel(vip3D[playerid]);
        vip3D[playerid] = Text3D:-1;
    }

    if(group3D[playerid] != Text3D:-1)
    {
        DestroyDynamic3DTextLabel(group3D[playerid]);
        group3D[playerid] = Text3D:-1;
    }

    if(admin3D[playerid] != Text3D:-1)
    {
        DestroyDynamic3DTextLabel(admin3D[playerid]);
        admin3D[playerid] = Text3D:-1;
    }
    return 1;
}

// Put back on the way out. The spawn code builds these too, but leaving a
// derby is not a spawn -- the player is set back down where he was.
stock Drb_TagsShow(playerid)
{
    Drb_TagsHide(playerid);

    switch(pPremium[playerid])
    {
        case 1: vip3D[playerid] = CreateDynamic3DTextLabel("{00FFFF}Royal VIP", 0xFFFFFFFF, 0, 0, -0.50, 20.0, playerid, INVALID_VEHICLE_ID, 1);
        case 2: vip3D[playerid] = CreateDynamic3DTextLabel("{3BBD44}Prime VIP", 0xFFFFFFFF, 0, 0, -0.50, 20.0, playerid, INVALID_VEHICLE_ID, 1);
        case 3: vip3D[playerid] = CreateDynamic3DTextLabel("{DB881A}Elite VIP", 0xFFFFFFFF, 0, 0, -0.50, 20.0, playerid, INVALID_VEHICLE_ID, 1);
        case 4: vip3D[playerid] = CreateDynamic3DTextLabel("{FFD700}Legendary VIP", 0xFFFFFFFF, 0, 0, -0.50, 20.0, playerid, INVALID_VEHICLE_ID, 1);
        case 5: vip3D[playerid] = CreateDynamic3DTextLabel("{FF0000}Emperor VIP", 0xFFFFFFFF, 0, 0, -0.50, 20.0, playerid, INVALID_VEHICLE_ID, 1);
    }

    if(pGroupID[playerid] != -1 && !isnull(pGTag[playerid]))
    {
        new gtagtext[48];

        format(gtagtext, sizeof(gtagtext), "{%06x}%s", Drb_TagColour(playerid), pGTag[playerid]);

        group3D[playerid] = CreateDynamic3DTextLabel(gtagtext, 0xFFFFFFFF, 0, 0, -0.75, 20.0, playerid, INVALID_VEHICLE_ID, 1);
    }
    return 1;
}

// The car the round just gave him, wearing whatever he has saved of that same
// model. Nothing about how it drives changes -- only how it looks.
stock Derby_Dress(playerid, vehicleid, model)
{
    if(!VehOk(vehicleid)) return 0;
    if(pRegID[playerid] < 1) return 0;

    new q[200];

    format(q, sizeof(q),
        "SELECT colour1,colour2,paintjob,mods FROM player_vehicles WHERE reg_id=%d AND model=%d LIMIT 1",
        pRegID[playerid], model);

    mysql_query(g_SQL_handle, q, true);

    if(!cache_num_rows()) return 0;

    new c1 = cache_get_field_content_int(0, "colour1");
    new c2 = cache_get_field_content_int(0, "colour2");
    new pj = cache_get_field_content_int(0, "paintjob");
    new mods[140];

    cache_get_field_content(0, "mods", mods, g_SQL_handle, sizeof(mods));

    ChangeVehicleColor(vehicleid, c1, c2);

    if(pj >= 0 && pj <= 2) ChangeVehiclePaintjob(vehicleid, pj);

    // Stored as seventeen numbers separated by commas, in slot order.
    new part[10], pos = 0, k = 0;

    while(mods[pos] != EOS && k < 17)
    {
        new len = 0;

        while(mods[pos] != EOS && mods[pos] != ',' && len < 9) part[len++] = mods[pos++];

        part[len] = EOS;

        if(mods[pos] == ',') pos++;

        new comp = strval(part);

        // The nitro slot is left alone: the round gives everybody one.
        if(comp >= 1000 && comp <= 1193 && comp != 1008 && comp != 1009 && comp != 1010)
            AddVehicleComponent(vehicleid, comp);

        k++;
    }
    return 1;
}

// =============================================================================
// nothing falls apart in here
// =============================================================================
// A derby is decided by who is still on the map, not by whose car burned. Cars
// that catch fire take the decision away from the driver -- and a car that has
// lost its doors and bonnet is hard to aim.
//
// The health is held above the point where a car starts to burn and the visible
// damage is wiped, so the panel percentage still falls and the car still
// drives. Called from the tick that already checks who has fallen off.
stock Derby_KeepWhole(playerid)
{
    new v = GetPlayerVehicleID(playerid);

    if(!VehOk(v)) return 0;

    new Float:hp;

    GetVehicleHealth(v, hp);

    // 250 is where the engine catches. Everything above it is bodywork.
    if(hp < 320.0) SetVehicleHealth(v, 320.0);

    UpdateVehicleDamageStatus(v, 0, 0, 0, 0);
    return 1;
}

// -----------------------------------------------------------------------------

// One man out. Everything that happens at that moment lives here.
// How many are in this derby, dropped or still driving.
stock Derby_Field()
{
    new n = 0;

    foreach(new i : Player) if(doingStunt[i] == 19) n++;

    return n;
}

stock Derby_Dropped(playerid)
{
    new secs = gettime() - gDrbStart, clock[12], map[32], t[190];

    gDrbAlive[playerid] = secs;
    gDrbPlace[playerid] = ++gDrbOut;

    Derby_Clock(secs, clock, sizeof(clock));
    Derby_MapName(map, sizeof(map));

    // In his own colour, to the people who are in it. Nobody outside the derby
    // has any use for this.
    #pragma unused map

    // Where he came, out of how many -- the last man out is second, and so on
    // back up the field.
    new field = Derby_Field(), place = (field - gDrbOut) + 1;

    format(t, sizeof(t), "{%06x}* %s(%d) has dropped \"EZ NOOB\" (position: %d/%d - time: %s)",
        pColor[playerid], pName[playerid], playerid, place, field, clock);

    foreach(new ii : Player) if(doingStunt[ii] == 19) SendClientMessage(ii, COLOR_WHITE, t);

    // And across the screen, for everybody still driving.
    new big[144];

    format(big, sizeof(big), "~w~%s~n~~r~DROPPED", pName[playerid]);

    foreach(new ii : Player)
        if(doingStunt[ii] == 19 && ii != playerid) InfoTD_MSG(ii, 2500, big);

    format(big, sizeof(big), "~r~YOU DROPPED~n~~w~%s", clock);

    InfoTD_MSG(playerid, 3500, big);

    // Then he watches the rest of it rather than a fixed camera.
    new who = Derby_NextAlive(playerid, playerid, 1);

    if(who != INVALID_PLAYER_ID)
    {
        TogglePlayerSpectating(playerid, 1);
        Derby_Watch(playerid, who);
    }
    return 1;
}

// -----------------------------------------------------------------------------

// The board at the end. Winner first, then whoever lasted longest, with the
// time each of them stayed alive.
// The board, line by line, in chat.
//
// It was a dialog, and a dialog is the one thing that cannot survive here:
// ShowDerbyVotingDialog opens in the same breath, and a second dialog closes
// the first. The results flashed up and were gone before anybody read them.
stock Derby_SayBoard(playerid, const text[])
{
    new line[160], p = 0, c = 0;

    while(text[p] != EOS)
    {
        if(text[p] == 10)
        {
            line[c] = EOS;

            if(c > 0) SendClientMessage(playerid, COLOR_WHITE, line);

            c = 0;
        }
        else if(c < sizeof(line) - 1)
        {
            line[c++] = text[p];
        }

        p++;
    }

    line[c] = EOS;

    if(c > 0) SendClientMessage(playerid, COLOR_WHITE, line);
    return 1;
}

// The three beats at the end of a round.
#define DERBY_WIN_TIME          (3000)   // the winner's name, alone
#define DERBY_BOARD_TIME        (4000)   // the board, before the next map
#define DERBY_SCENE_TIME        (5000)   // the next map's view, before the countdown
#define DERBY_WAIT_TIME         (8000)   // look again when nobody is here

// Which map is next. The maps run in order and come round again, so nobody
// waits on a vote that two people were always going to decide between them.
static gDrbOrder = 0;

// Held between the winner's three seconds and the board that follows them.
static gDrbWinnerId = INVALID_PLAYER_ID;

// The "waiting for one more" timer. It has to be held rather than fired and
// forgotten: a second player arriving starts a map directly, and a forgotten
// timer then started another one on top of it.
static gDrbWait = -1;

static bool:gDrbVoteQueued = false;

// CheckDerby has branches where nobody won and nothing is shown -- an empty
// round, or a round everybody left. Those must not leave the people standing
// there with no vote, so CheckDerby asks whether the board took the job.
stock Derby_VoteWasQueued()
{
    return (gDrbVoteQueued) ? (1) : (0);
}

// The last beat: the cars go, everybody is put in the staging area, and the
// next map is called. This is also what the board's timer lands on.
// Cars away, everybody in the staging area. This happens between the winner's
// name and the table, not after both: Void wants the name over the map that
// was won and the table over the scene, which is what UIF does.
stock Drb_ToStaging()
{
    foreach(new ii : Player)
    {
        if(doingStunt[ii] != 19) continue;

        RemovePlayerFromVehicle(ii);

        if(pSpawnVehicle[ii] != -1)
        {
            DestroyVehicle(pSpawnVehicle[ii]);
            pSpawnVehicle[ii] = -1;
        }

        SetPlayerVirtualWorld(ii, DERBY_WORLD);
        SetPlayerDerbyStaticMeshes(ii);
        TogglePlayerControllable(ii, false);
    }
    return 1;
}

// Start the next map, but not this instant. Everything that wants a map
// goes through here so the gap before one is the same wherever it came from:
// the board finishing, or a second player walking in.
stock Derby_Soon(ms)
{
    if(gDrbWait != -1)
    {
        KillTimer(gDrbWait);
        gDrbWait = -1;
    }

    if(IsDerbyRunning) return 0;
    if(derbyCountdown != -1) return 0;

    gDrbVoteQueued = true;
    gDrbWait = SetTimer("Derby_WaitTick", ms, false);
    return 1;
}

// The last beat: the next map's view stands for five seconds first.
forward Derby_VoteNow();
public Derby_VoteNow()
{
    Derby_Soon(DERBY_SCENE_TIME);
    return 1;
}

// The waiting timer's own landing place. Derby_VoteNow was being used for
// this, and Derby_VoteNow destroys cars and moves people -- which is right at
// the end of a round and wrong while nothing is happening.
forward Derby_WaitTick();
public Derby_WaitTick()
{
    gDrbWait = -1;

    Derby_StartNext();
    return 1;
}

// The next map in the rotation, announced, with the five second countdown the
// maps have always used. Each map has a countdown function of its own --
// derbyCD for the first and derbyCDn for the rest -- so the name is built.
stock Derby_StartNext()
{
    // Whatever was waiting, it is being answered now.
    if(gDrbWait != -1)
    {
        KillTimer(gDrbWait);
        gDrbWait = -1;
    }

    // One map at a time. Without these two a join during a countdown, or
    // during a round, started a second map underneath the first.
    if(IsDerbyRunning) return 0;
    if(derbyCountdown != -1) return 0;

    // Nobody to play it. Look again rather than starting a map for one man.
    if(CurrentDerbyPlayers < 2)
    {
        foreach(new ii : Player)
            if(doingStunt[ii] == 19)
                InfoTD_MSG(ii, 4000, "~y~WAITING FOR ONE MORE~n~~w~~h~/derby ~s~brings somebody in");

        gDrbVoteQueued = true;
        gDrbWait = SetTimer("Derby_WaitTick", DERBY_WAIT_TIME, false);
        return 1;
    }

    // Every spawn point, free again. This used to be done by CheckDerby, which
    // only runs when a round ENDS -- so a map started by a join found them all
    // marked used and left everybody standing in the air with no car.
    ClearDerbySpawns();

    if(++gDrbOrder > DRB_NAMES || gDrbOrder < 1) gDrbOrder = 1;

    CurrentDerbyMap = gDrbOrder;

    new m[40], t[160], fn[16];

    Derby_MapName(m, sizeof(m));

    // Nothing in chat. The countdown is already across the screen, and the
    // map's name with it, so this line was the same fact said twice.
    #pragma unused t

    if(derbyCountdown != -1)
    {
        KillTimer(derbyCountdown);
        derbyCountdown = -1;
    }

    // Five, which is what Void asked for twice.
    derbycd = 5;

    if(gDrbOrder == 1) fn = "derbyCD";
    else format(fn, sizeof(fn), "derbyCD%d", gDrbOrder);

    derbyCountdown = SetTimer(fn, 1000, true);
    return 1;
}

// The board, once the winner has had the screen to himself.
forward Derby_BoardNow();
public Derby_BoardNow()
{
    new w = gDrbWinnerId;

    gDrbWinnerId = INVALID_PLAYER_ID;

    // The scene first, then the table over it.
    Drb_ToStaging();

    Derby_ShowBoard(w);
    return 1;
}

// The first beat. Nobody is moved and no car is destroyed -- that is the whole
// point, because the map they fought on is what should be behind the name.
stock Derby_RoundOver(winner)
{
    gDrbWinnerId = winner;

    // The chain is running, so CheckDerby does not need to start anything.
    gDrbVoteQueued = true;

    new big[96];

    if(winner != INVALID_PLAYER_ID)
        format(big, sizeof(big), "~y~WINNER~n~~w~%s", pName[winner]);

    foreach(new ii : Player)
    {
        if(doingStunt[ii] != 19) continue;

        TogglePlayerControllable(ii, false);

        // Style 3: the one VIEWING and You won are drawn in, which is what
        // Void asked for. Style 0 drew it across the middle, over the board.
        if(winner != INVALID_PLAYER_ID) GameTextForPlayer(ii, big, DERBY_WIN_TIME, 3);
    }

    SetTimer("Derby_BoardNow", DERBY_WIN_TIME, false);
    return 1;
}

// =============================================================================
//                        The results, as a panel
// =============================================================================
// Not a dialog. A dialog has a button, takes the mouse and is a thing you
// answer; this is a thing you look at while the next map loads. Same shape as
// the board at the end of a zone war, so the server has one way of showing a
// result rather than two.

#define DRB_TD_BG           0
#define DRB_TD_TITLE        1
#define DRB_TD_HNAME        2
#define DRB_TD_HTIME        3
#define DRB_TD_ROW          4           // name and time, per row
#define DRB_TD_ROWS         20
#define DRBTD_COUNT         (DRB_TD_ROW + DRB_TD_ROWS * 2)

// Eight pixels below where it was. The first name was sitting on the NAME
// heading, which read as one line rather than two.
#define DRB_ROW_TOP         158.0
#define DRB_ROW_STEP        10.6

new PlayerText:drbTD[MAX_PLAYERS][DRBTD_COUNT];
new bool:drbTDMade[MAX_PLAYERS];

stock Drb_TdMake(playerid)
{
    if(drbTDMade[playerid]) return 1;

    new PlayerText:td;

    // The box behind everything.
    td = CreatePlayerTextDraw(playerid, 150.0, 120.0, "_");
    PlayerTextDrawUseBox(playerid, td, 1);
    // Half. The scene behind it is meant to be part of the picture.
    PlayerTextDrawBoxColor(playerid, td, 0x00000080);
    PlayerTextDrawLetterSize(playerid, td, 0.0, 27.4);
    PlayerTextDrawTextSize(playerid, td, 490.0, 0.0);
    PlayerTextDrawColor(playerid, td, 0);
    drbTD[playerid][DRB_TD_BG] = td;

    // The map, across the top.
    td = CreatePlayerTextDraw(playerid, 320.0, 126.0, "-");
    PlayerTextDrawFont(playerid, td, 2);
    PlayerTextDrawLetterSize(playerid, td, 0.32, 1.7);
    PlayerTextDrawAlignment(playerid, td, 2);
    PlayerTextDrawColor(playerid, td, 0xFFD700FF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    drbTD[playerid][DRB_TD_TITLE] = td;

    // The two column headings, grey, the way the zone board has them.
    td = CreatePlayerTextDraw(playerid, 168.0, 143.0, "NAME");
    PlayerTextDrawFont(playerid, td, 2);
    PlayerTextDrawLetterSize(playerid, td, 0.23, 1.2);
    PlayerTextDrawColor(playerid, td, 0xBABABAFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    drbTD[playerid][DRB_TD_HNAME] = td;

    td = CreatePlayerTextDraw(playerid, 400.0, 143.0, "TIME");
    PlayerTextDrawFont(playerid, td, 2);
    PlayerTextDrawLetterSize(playerid, td, 0.23, 1.2);
    PlayerTextDrawColor(playerid, td, 0xBABABAFF);
    PlayerTextDrawSetShadow(playerid, td, 0);
    PlayerTextDrawSetOutline(playerid, td, 1);
    drbTD[playerid][DRB_TD_HTIME] = td;

    for(new r = 0; r < DRB_TD_ROWS; r++)
    {
        new Float:y = DRB_ROW_TOP + (r * DRB_ROW_STEP);

        td = CreatePlayerTextDraw(playerid, 168.0, y, "-");
        PlayerTextDrawFont(playerid, td, 2);
        PlayerTextDrawLetterSize(playerid, td, 0.26, 1.4);
        PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid, td, 0);
        PlayerTextDrawSetOutline(playerid, td, 1);
        drbTD[playerid][DRB_TD_ROW + r * 2] = td;

        td = CreatePlayerTextDraw(playerid, 400.0, y, "-");
        PlayerTextDrawFont(playerid, td, 2);
        PlayerTextDrawLetterSize(playerid, td, 0.26, 1.4);
        PlayerTextDrawColor(playerid, td, 0xFFFFFFFF);
        PlayerTextDrawSetShadow(playerid, td, 0);
        PlayerTextDrawSetOutline(playerid, td, 1);
        drbTD[playerid][DRB_TD_ROW + r * 2 + 1] = td;
    }

    drbTDMade[playerid] = true;
    return 1;
}

stock Drb_TdHide(playerid)
{
    if(!drbTDMade[playerid]) return 0;

    for(new i = 0; i < DRBTD_COUNT; i++)
        PlayerTextDrawHide(playerid, drbTD[playerid][i]);

    return 1;
}

// Everybody's comes down together.
forward Derby_BoardOff();
public Derby_BoardOff()
{
    foreach(new ii : Player) Drb_TdHide(ii);

    return 1;
}

stock Derby_ShowBoard(winner)
{
    new map[40], clock[12], line[160];
    new names[DRB_TD_ROWS][MAX_PLAYER_NAME + 8], times[DRB_TD_ROWS][12], shown = 0;

    Derby_MapName(map, sizeof(map));

    if(winner != INVALID_PLAYER_ID)
    {
        Derby_Clock(gettime() - gDrbStart, clock, sizeof(clock));

        format(names[shown], MAX_PLAYER_NAME + 8, "1  %s", pName[winner]);
        format(times[shown], 12, "%s", clock);

        shown++;
    }

    // Latest out first, which is the order they finished in.
    for(new place = gDrbOut; place >= 1 && shown < DRB_TD_ROWS; place--)
    {
        foreach(new ii : Player)
        {
            if(gDrbPlace[ii] != place) continue;
            if(shown >= DRB_TD_ROWS) break;

            Derby_Clock(gDrbAlive[ii], clock, sizeof(clock));

            format(names[shown], MAX_PLAYER_NAME + 8, "%d  %s", shown + 1, pName[ii]);
            format(times[shown], 12, "%s", clock);

            shown++;
        }
    }

    // The panel, to everybody who was in it.
    foreach(new ii : Player)
    {
        if(doingStunt[ii] != 19) continue;

        Drb_TdMake(ii);

        PlayerTextDrawSetString(ii, drbTD[ii][DRB_TD_TITLE], map);

        for(new r = 0; r < DRB_TD_ROWS; r++)
        {
            new nm[MAX_PLAYER_NAME + 8], tm[12];

            if(r < shown)
            {
                format(nm, sizeof(nm), "%s", names[r]);
                format(tm, sizeof(tm), "%s", times[r]);
            }
            else nm[0] = ' ', nm[1] = EOS, tm[0] = ' ', tm[1] = EOS;

            // The winner's row in gold, the rest white.
            new colour = (r == 0 && winner != INVALID_PLAYER_ID) ? (0xFFD700FF) : (0xFFFFFFFF);

            PlayerTextDrawColor(ii, drbTD[ii][DRB_TD_ROW + r * 2], colour);
            PlayerTextDrawColor(ii, drbTD[ii][DRB_TD_ROW + r * 2 + 1], colour);

            PlayerTextDrawSetString(ii, drbTD[ii][DRB_TD_ROW + r * 2], nm);
            PlayerTextDrawSetString(ii, drbTD[ii][DRB_TD_ROW + r * 2 + 1], tm);
        }

        for(new i = 0; i < DRBTD_COUNT; i++) PlayerTextDrawShow(ii, drbTD[ii][i]);
    }

    // One line in chat, and only one. The table itself is on the screen, and
    // printing it twice is what Void has been asking me to stop doing.
    if(winner != INVALID_PLAYER_ID)
    {
        Derby_Clock(gettime() - gDrbStart, clock, sizeof(clock));

        format(line, sizeof(line), "{%06x}* %s(%d) is the winner (position: 1/%d - time: %s)",
            pColor[winner], pName[winner], winner, Derby_Field(), clock);

        foreach(new ii : Player) if(doingStunt[ii] == 19) SendClientMessage(ii, COLOR_WHITE, line);
    }

    // And the vote waits behind it rather than closing it on the same frame.
    gDrbVoteQueued = true;

    SetTimer("Derby_BoardOff", DERBY_BOARD_TIME, false);
    SetTimer("Derby_VoteNow", DERBY_BOARD_TIME, false);
    return 1;
}

