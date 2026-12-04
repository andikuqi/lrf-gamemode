// =============================================================================
//                  Choosing a uniform, the way a class screen does
// =============================================================================
// The grid of little figures is the wrong shape for this: a uniform is worn,
// so it should be looked at on the player wearing it, full size, one at a time.
// This is the class-selection screen rebuilt out of textdraws -- arrows either
// side, the side's name on the left, and a button underneath.
//
// The player stands where the game put them and cannot move until they choose,
// which is the whole point: nobody is dropped into the street mid-decision.

#define CNRSKIN_MAX         16
#define CNRSKIN_MSEL        8790    // extraid for a VIP's own uniform grid

// The same two lists the text files hold. Kept here as well because a VIP's
// grid is built one card at a time, with his own face at the front.
new const gCnrCopSkins[]  = {265, 266, 267, 280, 281, 282, 283, 284, 288, 306, 307, 309};
new const gCnrSwatSkins[] = {285, 286, 287};

new pCnrSkinList[MAX_PLAYERS][CNRSKIN_MAX];
new pCnrSkinCount[MAX_PLAYERS];
new pCnrSkinAt[MAX_PLAYERS];
new bool:pCnrSkinOn[MAX_PLAYERS];

new PlayerText:cnrTdLeft[MAX_PLAYERS] = {PlayerText:INVALID_TEXT_DRAW, ...};
new PlayerText:cnrTdRight[MAX_PLAYERS] = {PlayerText:INVALID_TEXT_DRAW, ...};
new PlayerText:cnrTdPick[MAX_PLAYERS] = {PlayerText:INVALID_TEXT_DRAW, ...};
new PlayerText:cnrTdName[MAX_PLAYERS] = {PlayerText:INVALID_TEXT_DRAW, ...};

// -----------------------------------------------------------------------------

stock CnrSkinHide(playerid)
{
    if(!pCnrSkinOn[playerid]) return 0;

    if(cnrTdLeft[playerid] != PlayerText:INVALID_TEXT_DRAW) PlayerTextDrawDestroy(playerid, cnrTdLeft[playerid]);
    if(cnrTdRight[playerid] != PlayerText:INVALID_TEXT_DRAW) PlayerTextDrawDestroy(playerid, cnrTdRight[playerid]);
    if(cnrTdPick[playerid] != PlayerText:INVALID_TEXT_DRAW) PlayerTextDrawDestroy(playerid, cnrTdPick[playerid]);
    if(cnrTdName[playerid] != PlayerText:INVALID_TEXT_DRAW) PlayerTextDrawDestroy(playerid, cnrTdName[playerid]);

    cnrTdLeft[playerid] = PlayerText:INVALID_TEXT_DRAW;
    cnrTdRight[playerid] = PlayerText:INVALID_TEXT_DRAW;
    cnrTdPick[playerid] = PlayerText:INVALID_TEXT_DRAW;
    cnrTdName[playerid] = PlayerText:INVALID_TEXT_DRAW;

    CancelSelectTextDraw(playerid);
    TogglePlayerControllable(playerid, true);

    // Whatever ends the choosing, nobody is left standing in the sky, and the
    // clock goes back to the server's.
    CnrSkinLand(playerid);
    SetPlayerTime(playerid, (gettime() / 3600) % 24, 0);
    SetCameraBehindPlayer(playerid);

    pCnrSkinOn[playerid] = false;
    return 1;
}

// Called as a player connects: the ids kept here belonged to whoever had the
// slot before, and their textdraws are already gone.
stock CnrSkinReset(playerid)
{
    cnrTdLeft[playerid] = PlayerText:INVALID_TEXT_DRAW;
    cnrTdRight[playerid] = PlayerText:INVALID_TEXT_DRAW;
    cnrTdPick[playerid] = PlayerText:INVALID_TEXT_DRAW;
    cnrTdName[playerid] = PlayerText:INVALID_TEXT_DRAW;
    pCnrSkinOn[playerid] = false;
    pCnrSkinCount[playerid] = 0;
    return 1;
}

stock CnrSkinWear(playerid)
{
    new i = pCnrSkinAt[playerid];

    if(i < 0 || i >= pCnrSkinCount[playerid]) return 0;
    SetPlayerSkin(playerid, pCnrSkinList[playerid][i]);
    return 1;
}

stock CnrSkinShow(playerid, sidename[], bool:swat)
{
    // A VIP gets his own face on the first card. Everybody else gets the
    // shared list, which is the same grid it has always been.
    if(pPremium[playerid] >= 1)
    {
        new cards[CNRSKIN_MAX], n = 0;

        cards[n++] = GetPlayerSkin(playerid);

        if(swat) for(new i = 0; i < sizeof(gCnrSwatSkins) && n < CNRSKIN_MAX; i++)
        {
            if(gCnrSwatSkins[i] == cards[0]) continue;      // no card twice
            cards[n++] = gCnrSwatSkins[i];
        }
        else for(new i = 0; i < sizeof(gCnrCopSkins) && n < CNRSKIN_MAX; i++)
        {
            if(gCnrCopSkins[i] == cards[0]) continue;
            cards[n++] = gCnrCopSkins[i];
        }

        ShowModelSelectionMenuEx(playerid, cards, n,
            swat ? ("Choose your SWAT uniform") : ("Choose your uniform"), CNRSKIN_MSEL);

        return 1;
    }

    // The grid, once, as he joins. The old arrow screen is below and unused;
    // it is left in place because it also lands the player and sets the time,
    // which the join code still leans on.
    ShowModelSelectionMenu(playerid, swat ? (swatskinlist) : (copskinlist),
        swat ? ("Choose your SWAT uniform") : ("Choose your uniform"));

    return 1;
}

stock CnrSkinShowOld(playerid, sidename[], bool:swat)
{
    // Everyone the LVPD puts on the street, and the unit that turns up when it
    // stops being ordinary policing.
    static const cop[] = { 265, 266, 267, 280, 281, 282, 283, 284 };
    static const swt[] = { 285, 287, 286 };

    new n = 0;

    // Their own face first, so staying as you are is one of the choices.
    pCnrSkinList[playerid][n++] = GetPlayerSkin(playerid);

    if(swat) { for(new i = 0; i < sizeof(swt); i++) pCnrSkinList[playerid][n++] = swt[i]; }
    else     { for(new i = 0; i < sizeof(cop); i++) pCnrSkinList[playerid][n++] = cop[i]; }

    pCnrSkinCount[playerid] = n;
    pCnrSkinAt[playerid] = 0;
    pCnrSkinOn[playerid] = true;

    TogglePlayerControllable(playerid, false);

    // The join code sets the spawn a moment after this runs, so the taking of
    // it waits a tick. Everything else -- team, weapons, colour -- is already
    // theirs; only the arriving is postponed.
    SetTimerEx("CnrSkinStage", 300, false, "i", playerid);

    // The side, on the left, where the class screen puts it.
    cnrTdLeft[playerid] = CreatePlayerTextDraw(playerid, 230.0, 300.0, "<");
    PlayerTextDrawFont(playerid, cnrTdLeft[playerid], 1);
    PlayerTextDrawLetterSize(playerid, cnrTdLeft[playerid], 0.90, 3.20);
    PlayerTextDrawColor(playerid, cnrTdLeft[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, cnrTdLeft[playerid], 1);
    PlayerTextDrawSetSelectable(playerid, cnrTdLeft[playerid], true);
    PlayerTextDrawTextSize(playerid, cnrTdLeft[playerid], 268.0, 40.0);

    cnrTdRight[playerid] = CreatePlayerTextDraw(playerid, 400.0, 300.0, ">");
    PlayerTextDrawFont(playerid, cnrTdRight[playerid], 1);
    PlayerTextDrawLetterSize(playerid, cnrTdRight[playerid], 0.90, 3.20);
    PlayerTextDrawColor(playerid, cnrTdRight[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, cnrTdRight[playerid], 1);
    PlayerTextDrawSetSelectable(playerid, cnrTdRight[playerid], true);
    PlayerTextDrawTextSize(playerid, cnrTdRight[playerid], 438.0, 40.0);

    cnrTdPick[playerid] = CreatePlayerTextDraw(playerid, 280.0, 380.0, "SELECT");
    PlayerTextDrawFont(playerid, cnrTdPick[playerid], 2);
    PlayerTextDrawLetterSize(playerid, cnrTdPick[playerid], 0.40, 1.70);
    PlayerTextDrawColor(playerid, cnrTdPick[playerid], 0xFFFFFFFF);
    PlayerTextDrawSetOutline(playerid, cnrTdPick[playerid], 1);
    PlayerTextDrawUseBox(playerid, cnrTdPick[playerid], 1);
    PlayerTextDrawBoxColor(playerid, cnrTdPick[playerid], 0x00000055);
    PlayerTextDrawSetSelectable(playerid, cnrTdPick[playerid], true);
    PlayerTextDrawTextSize(playerid, cnrTdPick[playerid], 400.0, 40.0);

    PlayerTextDrawShow(playerid, cnrTdLeft[playerid]);
    PlayerTextDrawShow(playerid, cnrTdRight[playerid]);
    PlayerTextDrawShow(playerid, cnrTdPick[playerid]);

    SelectTextDraw(playerid, 0xFFFF00AA);

    CnrSkinWear(playerid);
    return 1;
}

// Above Las Venturas, out of the way of everything. Nothing is streamed this
// high, so the backdrop is sky and the player is the only thing in the frame.
#define CNRSTAGE_X          2161.8206
#define CNRSTAGE_Y          1671.8610
#define CNRSTAGE_Z          10.8203

forward CnrSkinStage(playerid);
public CnrSkinStage(playerid)
{
    if(!pCnrSkinOn[playerid]) return 0;

    // Where the join put them, kept until they are ready to go there.
    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);

    SetPVarFloat(playerid, "CnrSpawnX", x);
    SetPVarFloat(playerid, "CnrSpawnY", y);
    SetPVarFloat(playerid, "CnrSpawnZ", z);
    SetPVarFloat(playerid, "CnrSpawnA", a);
    SetPVarInt(playerid, "CnrSpawnSet", 1);

    SetPlayerPos(playerid, CNRSTAGE_X, CNRSTAGE_Y, CNRSTAGE_Z);
    SetPlayerFacingAngle(playerid, 0.0);

    // Again, and after the teleport: a freeze applied before one is undone by
    // the move, and the player starts falling.
    TogglePlayerControllable(playerid, false);

    // The world holds still too -- fixed hour, clear sky.
    SetPlayerTime(playerid, 12, 0);
    SetPlayerWeather(playerid, 10);

    // In front of them and a little above, so the uniform is what is seen.
    // In front of them, not behind: a uniform is judged by the face above it.
    SetPlayerCameraPos(playerid, CNRSTAGE_X, CNRSTAGE_Y + 3.6, CNRSTAGE_Z + 0.8);
    SetPlayerCameraLookAt(playerid, CNRSTAGE_X, CNRSTAGE_Y, CNRSTAGE_Z + 0.6);
    return 1;
}

// Down from the stage and into the game, at the spot the join picked.
stock CnrSkinLand(playerid)
{
    if(!GetPVarInt(playerid, "CnrSpawnSet")) return 0;

    SetPlayerPos(playerid,
        GetPVarFloat(playerid, "CnrSpawnX"),
        GetPVarFloat(playerid, "CnrSpawnY"),
        GetPVarFloat(playerid, "CnrSpawnZ"));

    SetPlayerFacingAngle(playerid, GetPVarFloat(playerid, "CnrSpawnA"));
    DeletePVar(playerid, "CnrSpawnSet");
    return 1;
}

// Returns 1 when the click was one of ours, so the rest of the handler is left
// alone.
stock CnrSkinClick(playerid, PlayerText:clicked)
{
    if(!pCnrSkinOn[playerid]) return 0;

    if(clicked == cnrTdLeft[playerid])
    {
        pCnrSkinAt[playerid]--;
        if(pCnrSkinAt[playerid] < 0) pCnrSkinAt[playerid] = pCnrSkinCount[playerid] - 1;

        CnrSkinWear(playerid);
        SelectTextDraw(playerid, 0xFFFF00AA);
        return 1;
    }

    if(clicked == cnrTdRight[playerid])
    {
        pCnrSkinAt[playerid]++;
        if(pCnrSkinAt[playerid] >= pCnrSkinCount[playerid]) pCnrSkinAt[playerid] = 0;

        CnrSkinWear(playerid);
        SelectTextDraw(playerid, 0xFFFF00AA);
        return 1;
    }

    if(clicked == cnrTdPick[playerid])
    {
        SetPVarInt(playerid, "CnRSkin", GetPlayerSkin(playerid));

        CnrSkinLand(playerid);
        CnrSkinHide(playerid);

        GameTextForPlayer(playerid, "~g~GOOD LUCK", 2500, 3);
        return 1;
    }

    return 0;
}
