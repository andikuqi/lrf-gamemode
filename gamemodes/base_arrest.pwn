// =============================================================================
//                        Walking up to a suspect and taking him
// =============================================================================
// The arrest itself was already here -- /ar, the jail, the thirty seconds, the
// /bc to break out of it. What was missing is everything around it: getting
// close enough to matter, the pistol held on him, his hands going up, and the
// few seconds where he can still talk his way out.
//
// So this does not replace cmd_ar. It stands in front of it: the key, the
// distance, the animations, the countdown and the moment of safety, and then
// the arrest that was always there.

// The one gun this round does not have. Kept as a name so there is one place
// to change it, and so the reason reads at every door it is checked in.
#define CNR_BANNED_GUN      24      // Desert Eagle

#define ARR_REACH           1.0     // how close a cop has to be
#define ARR_HOLD            4000    // how long he is held before the jail
#define ARR_POSE_SYNC       400     // before the keys are taken, so the pose lands
#define ARR_BC_WINDOW       3       // seconds in which /bc still works
#define ARR_COOLDOWN        1500    // before the same cop can take another
#define ARR_SAY_EVERY       6000    // how often the prompt repeats

// A suspect this cop could take right now, or INVALID_PLAYER_ID.
stock Arr_TargetOf(playerid)
{
    if(GetPVarInt(playerid, "Cop") == 0) return INVALID_PLAYER_ID;

    // Riding in the suspect's own car. No reach to measure -- they are in the
    // same vehicle -- and the man at the wheel is the one being taken.
    if(GetPlayerState(playerid) == PLAYER_STATE_PASSENGER)
    {
        new v = GetPlayerVehicleID(playerid);

        if(v < 1) return INVALID_PLAYER_ID;

        foreach(new i : Player)
        {
            if(i == playerid) continue;
            if(GetPlayerVehicleID(i) != v) continue;
            if(GetPlayerState(i) != PLAYER_STATE_DRIVER) continue;

            if(GetPVarInt(i, "Robber") == 0 || GetPVarInt(i, "Cop") != 0) continue;
            if(pJail[i] != 0 || pSpawned[i] != 1) continue;

            // The same rule as on the street: one or two stars is a ticket.
            if(GetPlayerWantedLevel(i) < 3) continue;

            return i;
        }
        return INVALID_PLAYER_ID;
    }

    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return INVALID_PLAYER_ID;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    foreach(new i : Player)
    {
        if(i == playerid) continue;
        if(GetPVarInt(i, "Robber") == 0 || GetPVarInt(i, "Cop") != 0) continue;
        if(pJail[i] != 0 || pSpawned[i] != 1) continue;

        // One or two stars is a ticket. Ask_TargetOf picks him up instead,
        // and the same H does nothing here rather than jailing a man over a
        // parking offence.
        if(GetPlayerWantedLevel(i) < 3) continue;

        if(GetPlayerInterior(i) != GetPlayerInterior(playerid)) continue;
        if(GetPlayerVirtualWorld(i) != GetPlayerVirtualWorld(playerid)) continue;
        if(IsPlayerInAnyVehicle(i)) continue;

        if(IsPlayerInRangeOfPoint(playerid, ARR_REACH, x, y, z) || 1)
        {
            new Float:tx, Float:ty, Float:tz;

            GetPlayerPos(i, tx, ty, tz);

            if(VectorSize(x - tx, y - ty, z - tz) <= ARR_REACH) return i;
        }
    }
    return INVALID_PLAYER_ID;
}

// Said while a cop is standing over somebody, not oftener than every few
// seconds -- it is a reminder, not a siren.
stock Arr_OnUpdate(playerid)
{
    new t = Arr_TargetOf(playerid);

    if(t == INVALID_PLAYER_ID) return 0;

    new msg[110];

    format(msg, sizeof(msg), "Press H to Arrest %s(%d)", pName[t], t);

    // The same grey box the street dealers use. It was a line in chat every
    // six seconds, which is a wall of red text by the end of a chase.
    Deal_Prompt(playerid, msg, 2000000 + t);
    return 1;
}

stock Arr_OnKey(playerid, newkeys)
{
    if(!(newkeys & (KEY_CTRL_BACK | KEY_SUBMISSION))) return 0;

    new t = Arr_TargetOf(playerid);

    if(t == INVALID_PLAYER_ID) return 0;

    if(GetTickCount() - GetPVarInt(playerid, "ArrLast") < ARR_COOLDOWN)
        return 1;   // still taking the last one; the key is used either way

    // Already in his hands. The poses below carry their own freeze and are
    // meant to be struck once -- re-applying them is what made the hands-up
    // and the levelled pistol restart over and over for as long as the key
    // was held.
    if(GetPVarInt(t, "BeingArrested")) return 1;

    SetPVarInt(playerid, "ArrLast", GetTickCount());

    // Nothing posed here. A pose applied before the freeze reaches the other
    // screens for an instant and then falls away, which is the second-long
    // animation Void saw; applied after it, in Arr_HoldStill below, it holds
    // for everyone until the arrest is over. Once, there, and nowhere else.

    // Both of them stand still for it. On a short delay, because the poses
    // have to reach the other screens before the sync stops.
    SetTimerEx("Arr_HoldStill", ARR_POSE_SYNC, false, "ii", playerid, t);

    // The officer gets his own legs back when the arrest is over; the suspect
    // is let go by the jail, or by breaking the cuffs.
    SetTimerEx("Arr_Unfreeze", ARR_HOLD, false, "i", playerid);

    // White, because for these few seconds he is nobody's target.
    SetPVarInt(t, "ArrColour", GetPlayerColor(t));
    SetPlayerColor(t, 0xFFFFFFFF);
    SetPVarInt(t, "BeingArrested", 1);

    // The window in which he can still get out of it.
    SetPVarInt(t, "ArrCount", ARR_BC_WINDOW);
    Arr_Tick(t);

    // The box has been answered; it comes back when the key would work again.
    Deal_PromptMute(playerid, ARR_HOLD + ARR_COOLDOWN);

    // And the jail waits for the pose to finish. Created after the unfreeze
    // timer above so it runs after it, on the same tick.
    SetTimerEx("Arr_Finish", ARR_HOLD, false, "ii", playerid, t);

    return 1;
}

// Four seconds later: the cell, if he is still in the officer's hands.
forward Arr_Finish(cop, suspect);
public Arr_Finish(cop, suspect)
{
    // Out of the fight and into a cell: his allowance starts again with him.
    VipUsesReset(suspect);

    // Both of them hear it: the one who made the arrest and the one who
    // is now sitting in the back of the car.
    PlayerPlaySound(suspect, 1057, 0.0, 0.0, 0.0);
    PlayerPlaySound(cop, 1057, 0.0, 0.0, 0.0);

    if(!IsPlayerConnected(cop) || !IsPlayerConnected(suspect)) return;

    // He broke the cuffs inside the window, or somebody else got to him.
    if(!GetPVarInt(suspect, "BeingArrested")) return;

    // Everything the arrest has always done -- the jail, the money, the score,
    // the line in chat.
    Arr_Take(cop);

    // If it did not take after all, the pose and the freeze come off again, or
    // he is left standing with his hands up for nothing.
    if(!GetPVarInt(suspect, "Cuffed")) Arr_Release(suspect);
}


// -----------------------------------------------------------------------------
//                          the big words on the screen
// -----------------------------------------------------------------------------
// Sits above the middle, where it is read without covering the man you are
// pointing a gun at. One per player, hidden by a timer that only fires if
// nothing newer has taken its place.

#define ARR_BIG_X           320.0
#define ARR_BIG_Y           168.0

// The game's own big line -- gametext style 3, the one VIEWING and YOU HAVE
// ROBBED are written in.
//
// This was a player textdraw for a while, built to stop two messages wiping
// each other out, and then spent three rounds of tuning trying to imitate a
// look the game will simply hand over: fonts, letter sizes, outlines, a black
// plate behind it. One channel solves the wiping on its own -- each line
// replaces the one before it, which is what a single voice should do.
//
// Not const: GameTextForPlayer takes a writable string.
stock Arr_Big(playerid, text[], ms)
{
    GameTextForPlayer(playerid, text, ms, 3);
    return 1;
}

// Nothing on screen, now. A space rather than an empty string, because the
// game ignores an empty one.
stock Arr_BigClear(playerid)
{
    GameTextForPlayer(playerid, " ", 1, 3);
    return 1;
}

// Taking the keys, once the pose has had time to travel.
forward Arr_HoldStill(cop, suspect);
public Arr_HoldStill(cop, suspect)
{
    // The pose is struck in Arr_OnKey, plays for this short delay, and is then
    // re-applied here -- AFTER the freeze, not before. Freezing a player snaps
    // him back to the idle stance and drops whatever animation he was in, so a
    // pose applied before the freeze reaches the other screens for an instant
    // and then vanishes, which is exactly what Void was seeing. Applied after
    // the freeze it holds, and holds for everyone.
    // The freeze first, then the pose. This is the only place either man is
    // posed: before the freeze it would show for an instant and vanish.
    if(IsPlayerConnected(cop))
    {
        TogglePlayerControllable(cop, false);

        // The pistol, levelled and held: loop off, freeze on, forced to sync.
        ApplyAnimation(cop, "PED", "gun_stand", 4.0, 0, 0, 0, 1, 0, 1);
    }

    // Only if he is still being held -- four seconds is long enough for him to
    // have broken the cuffs already.
    if(IsPlayerConnected(suspect) && GetPVarInt(suspect, "BeingArrested"))
    {
        TogglePlayerControllable(suspect, false);

        // Hands up, held on the last frame so it does not loop or restart --
        // it stays exactly as it lands until the cell takes him.
        ApplyAnimation(suspect, "ROB_BANK", "SHP_HandsUp_Scr", 4.0, 0, 0, 0, 1, 0, 1);
    }
}

forward Arr_Unfreeze(playerid);
public Arr_Unfreeze(playerid)
{
    if(!IsPlayerConnected(playerid)) return;

    ClearAnimations(playerid, 1);
    TogglePlayerControllable(playerid, true);
}

// The countdown under the words, one a second.
forward Arr_Tick(playerid);
public Arr_Tick(playerid)
{
    if(!IsPlayerConnected(playerid)) return;
    if(!GetPVarInt(playerid, "BeingArrested")) return;

    new left = GetPVarInt(playerid, "ArrCount");

    if(left <= 0)
    {
        Arr_BigClear(playerid);
        return;
    }

    new t[90];

    format(t, sizeof(t), "~w~TYPE ~b~/BC ~w~TO BREAK CUFFS~n~~w~%d", left);
    Arr_Big(playerid, t, 1100);

    SetPVarInt(playerid, "ArrCount", left - 1);
    SetTimerEx("Arr_Tick", 1000, false, "i", playerid);
}

// Called when he is jailed, or when he breaks out of it -- either way the hold
// is over and he is his own colour again.
stock Arr_Release(playerid)
{
    if(!GetPVarInt(playerid, "BeingArrested")) return 0;

    DeletePVar(playerid, "BeingArrested");
    DeletePVar(playerid, "ArrCount");

    TogglePlayerControllable(playerid, true);
    SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    ClearAnimations(playerid, 1);

    new c = GetPVarInt(playerid, "ArrColour");

    if(c) SetPlayerColor(playerid, c);

    DeletePVar(playerid, "ArrColour");
    Arr_BigClear(playerid);
    return 1;
}

// /bc only works inside the window. After it the words are gone and so is the
// chance, which is what makes the three seconds worth anything.
stock Arr_CanBreak(playerid)
{
    if(!GetPVarInt(playerid, "BeingArrested")) return 1;   // not ours to judge

    return (GetPVarInt(playerid, "ArrCount") > 0);
}


// -----------------------------------------------------------------------------
//                     how wanted he is, in the colour of his name
// -----------------------------------------------------------------------------

#define WANTED_TICKET       0xFFDD00FF      // one or two: a fine, not a chase
#define WANTED_CRIMINAL     0xFF8000FF      // three or four
#define WANTED_HUNTED       0xDD1111FF      // five or six

// How long the jail holds him, by what he was carrying when they caught him.
stock Arr_JailSeconds(playerid)
{
    switch(GetPlayerWantedLevel(playerid))
    {
        case 0..3: return 40;
        case 4, 5: return 70;
    }
    return 90;
}

// The colour of the trade a man is in, which is what he wears until he
// has three stars on him. These are the colours the join gives him, in
// one place so the two cannot drift apart.
// The health he had when they took him -- but never nothing.
//
// That figure is stored by a cop's arrest and by nothing else. A man who
// reaches a cell another way -- /cnr on his own side, a reconnect with time
// still to serve, a robbery that ended in handcuffs -- has no stored figure,
// and GetPVarFloat hands back 0.0 for a PVar that was never set. Restoring
// that set his health to nothing, so breaking out killed him where he landed.
stock Arr_HealthBack(playerid)
{
    new Float:h = GetPVarFloat(playerid, "pHealth");

    // Nothing stored, or stored as dead: he walks out whole.
    if(h < 1.0) h = 100.0;

    SetPlayerHealth(playerid, h);
    DeletePVar(playerid, "pHealth");
    return 1;
}

// The colour his own lines come to him in. A kill forces three stars, so in
// practice this is orange or red and nothing else -- which is what Void
// expected to see.
stock Arr_OwnColour(playerid)
{
    new w = GetPlayerWantedLevel(playerid);

    if(w >= 6) return WANTED_HUNTED;
    if(w >= 3) return WANTED_CRIMINAL;
    if(w >= 1) return WANTED_TICKET;

    return 0xFFFFFFFF;
}

stock Arr_TradeColour(playerid)
{
    if(GetPVarInt(playerid, "Lawyer") != 0) return 0xFFD700FF;

    switch(GetPVarInt(playerid, "Robber"))
    {
        case 2: return COLOR_ORANGE2;   // drugs
        case 3: return COLOR_RED;       // guns
    }

    return 0xFFFFFFFF;
}

stock Arr_WantedColour(playerid)
{
    // Cops keep their own colour, and so does anybody being held: white means
    // "not a target" and that has to survive a wanted level.
    if(GetPVarInt(playerid, "Cop") != 0) return 0;
    if(GetPVarInt(playerid, "Robber") == 0 && GetPVarInt(playerid, "Lawyer") == 0) return 0;
    if(GetPVarInt(playerid, "BeingArrested")) return 0;
    if(pJail[playerid] > 0) return 0;       // white while he is held

    new w = GetPlayerWantedLevel(playerid), c;

    // A dealer or a lawyer with nothing on him is ivory -- at work, not on the
    // run. The moment a star lands he is on the same ladder as everybody else:
    // yellow, yellow, orange, red.
    if(w == 0 && (GetPVarInt(playerid, "Robber") >= 2 || GetPVarInt(playerid, "Lawyer") != 0))
    {
        c = COLOR_IVORY;
    }
    else switch(w)
    {
        case 0:       c = 0xFFFFFFFF;       // nothing on him yet
        case 1, 2:    c = WANTED_TICKET;    // a fine
        case 3, 4, 5: c = WANTED_CRIMINAL;  // wanted
        default:      c = WANTED_HUNTED;    // all six: hunted
    }

    // Hidden from the radar: alpha zero takes the blip off without touching
    // anything else. This is applied here because the wanted-level tick sets
    // the colour whenever his stars move, and would otherwise put him back on
    // the map a second after he hid.
    if(GetPVarInt(playerid, "VipRadarHide")) c &= 0xFFFFFF00;

    SetPlayerColor(playerid, c);

    // Chat reads pColor, which is the account colour and never moved, so a man
    // showing yellow in the scoreboard was still white in chat. ChatColour()
    // in the gamemode asks for the live one while a round is on; this is the
    // colour it finds.

    // A player being held remembers the colour to go back to.
    if(GetPVarInt(playerid, "ArrColour")) SetPVarInt(playerid, "ArrColour", c);

    return c;
}

// ============================== BRIBING A COP ==============================
//
// The other half of Ask_*: there a cop asks a suspect for a ticket, here a
// suspect offers a cop money to look the other way.
//
// Y offers, and the offer costs nothing. Only the cop's H moves any money or
// touches any wanted level -- otherwise a man could clear his record by
// shouting at an officer who never agreed to anything.

// What a bribe costs depends on what he is worth: three or four stars is
// fifteen thousand, five or six is thirty. A man who is nearly hunted pays
// twice as much to stop being it.
#define BRIBE_LOW           15000
#define BRIBE_HIGH          30000
#define BRIBE_RANGE         30.0
#define BRIBE_SAY_WAIT      60000   // once, then a minute -- it was filling the chat
#define BRIBE_OFFER_LIFE    15      // seconds an offer stands

// Fifteen thousand at three or four stars, thirty at five or six.
stock Bribe_Price(playerid)
{
    return (GetPlayerWantedLevel(playerid) >= 5) ? (BRIBE_HIGH) : (BRIBE_LOW);
}

// The nearest cop worth offering to, or INVALID_PLAYER_ID.
stock Bribe_CopNear(playerid)
{
    if(InDM[playerid] != 13) return INVALID_PLAYER_ID;
    if(GetPVarInt(playerid, "Cop") != 0) return INVALID_PLAYER_ID;
    if(GetPVarInt(playerid, "BeingArrested")) return INVALID_PLAYER_ID;

    // An admin's punishment is not for sale. A round's cell can be bought out
    // of; a staff jail cannot, or /jail would be worth exactly $30,000.
    if(GetPVarInt(playerid, "JailedByAdmin")) return INVALID_PLAYER_ID;

    // A man in a cell may offer, and an officer standing in the cells is the
    // one this is worth most to. Serving time is not a reason to refuse -- it
    // is the reason to try. Stars are only required of somebody still out:
    // being held is its own thing to buy your way out of.
    // Three stars. One or two is a ticket and nothing else -- a man who can
    // pay a fine has nothing to buy his way out of, and offering him a bribe
    // at that point turned every parking fine into a negotiation.
    if(pJail[playerid] <= 0 && GetPlayerWantedLevel(playerid) < 3)
        return INVALID_PLAYER_ID;

    new best = INVALID_PLAYER_ID, Float:bestd = BRIBE_RANGE, Float:x, Float:y, Float:z;

    foreach(new i : Player)
    {
        if(i == playerid) continue;
        if(InDM[i] != 13) continue;
        if(GetPVarInt(i, "Cop") == 0) continue;
        if(pJail[i] > 0) continue;
        if(GetPlayerVirtualWorld(i) != GetPlayerVirtualWorld(playerid)) continue;
        if(GetPlayerInterior(i) != GetPlayerInterior(playerid)) continue;

        GetPlayerPos(i, x, y, z);

        new Float:d = GetPlayerDistanceFromPoint(playerid, x, y, z);

        // The nearest one, because that is the one he is standing in front of.
        if(d < bestd)
        {
            bestd = d;
            best = i;
        }
    }

    return best;
}

// Said in chat, once in a while, about whichever cop is closest.
stock Bribe_Tick(playerid)
{
    new cop = Bribe_CopNear(playerid);

    if(cop == INVALID_PLAYER_ID) return 0;

    // One line per cop per twenty seconds. Walking past a patrol should not
    // fill the chat with the same offer.
    new key[24];

    format(key, sizeof(key), "BribeSaid%d", cop);

    if(GetTickCount() - GetPVarInt(playerid, key) < BRIBE_SAY_WAIT) return 0;

    SetPVarInt(playerid, key, GetTickCount());

    new m[144];

    format(m, sizeof(m), ""RED_E"Press "WHITE_E"Y "RED_E"to Offer a Bribe to "WHITE_E"%s(%d)", pName[cop], cop);
    SendClientMessage(playerid, COLOR_RED, m);
    return 1;
}

// The suspect's Y: puts the offer on both screens and nothing more.
stock Bribe_OnKey(playerid, newkeys)
{
    if(!(newkeys & KEY_YES)) return 0;

    new cop = Bribe_CopNear(playerid);

    if(cop == INVALID_PLAYER_ID) return 0;

    if(pCash[playerid] < Bribe_Price(playerid))
    {
        Arr_Big(playerid, "~r~NOT ENOUGH MONEY", 3000);
        return 1;
    }

    SetPVarInt(cop, "BribeFrom", playerid + 1);
    SetPVarInt(cop, "BribeUntil", gettime() + BRIBE_OFFER_LIFE);

    new big[144];

    format(big, sizeof(big), "~g~OFFERED $%s BRIBE~n~~g~TO ~w~%s", ToCurrency(Bribe_Price(playerid)), pName[cop]);
    Arr_Big(playerid, big, 4000);

    format(big, sizeof(big), "~r~PRESS ~w~H ~r~TO ACCEPT BRIBE~n~~w~$%s", ToCurrency(Bribe_Price(playerid)));
    Arr_Big(cop, big, 5000);

    PlayerPlaySound(cop, 1057, 0.0, 0.0, 0.0);
    return 1;
}

// The cop's H: this is the half that costs money.
//
// H is not one key. On foot the client sends a different bit from the one it
// sends in a car, so all three are tested -- the same mask base_service uses.
stock Bribe_OnKeyAccept(playerid, newkeys)
{
    if(!(newkeys & (KEY_CTRL_BACK | KEY_SUBMISSION | KEY_CROUCH))) return 0;
    if(!GetPVarInt(playerid, "BribeFrom")) return 0;

    new from = GetPVarInt(playerid, "BribeFrom") - 1;

    // Taken or expired, it is gone either way: one H, one answer.
    DeletePVar(playerid, "BribeFrom");

    if(gettime() > GetPVarInt(playerid, "BribeUntil")) return 1;
    if(!IsPlayerConnected(from)) return 1;

    // He may have spent it between offering and being taken up on it.
    if(pCash[from] < Bribe_Price(playerid))
    {
        Arr_Big(playerid, "~r~HE CANNOT PAY", 3000);
        return 1;
    }

    GivePlayerCash(from, -Bribe_Price(playerid));
    GivePlayerCash(playerid, Bribe_Price(playerid));

    // What the money was for.
    //
    // Out of the cell if he was in one, and out properly: the clock cleared,
    // the counter off his screen, his things back, and put down at the release
    // spot. Anything that still asked "is he in jail?" afterwards would have
    // said yes to a man standing in the street.
    if(pJail[from] > 0)
    {
        pJail[from] = 0;

        DeletePVar(from, "JailedByAdmin");
        DeletePVar(from, "HasEscaped");

        Arr_JailHudHide(from);
        Arr_JailOver(from);
        Jail_PutFree(from);
    }

    SetPlayerWantedLevel(from, 0);
    Arr_WantedColour(from);

    Arr_Big(playerid, "~g~BRIBE ACCEPTED", 4000);
    Arr_Big(from, "~g~BRIBE ACCEPTED", 4000);

    PlayerPlaySound(playerid, 1052, 0.0, 0.0, 0.0);
    PlayerPlaySound(from, 1052, 0.0, 0.0, 0.0);
    return 1;
}

// The boundary, kept right wherever he has wandered to.
//
// Every door that moves a man indoors has to put the fence back, and three of
// them have now been fixed in turn -- the venues, the cells, the bank -- each
// written without knowing about the others. This does it for all of them and
// for any door added later.
//
// The answer only reaches the client when it changes, so this is a comparison
// a second and nothing more.
stock Arr_BoundsTick(playerid)
{
    // A door moved him within the last few seconds. Let the teleport land.
    if(GetPVarInt(playerid, "BoundsHold") > gettime()) return 0;

    // Which fence he should be behind: the city he is playing in, or none.
    // The city is part of the answer because a round that moves to another
    // city needs the boundary redrawn without anything else changing.
    new want = 0;

    if(GetPlayerInterior(playerid) == 0 && GetPlayerVirtualWorld(playerid) == 20)
        want = gCnrCity + 1;

    if(GetPVarInt(playerid, "BoundsAt") == want + 1) return 0;

    // The same answer twice before anything is sent.
    //
    // A man walking out of the police station or a bank is on the street as
    // far as the server is concerned while his own game is still indoors, and
    // handing him the city's box in that moment is what makes his client
    // shout. One tick of patience outlives any teleport.
    if(GetPVarInt(playerid, "BoundsWant") != want + 1)
    {
        SetPVarInt(playerid, "BoundsWant", want + 1);
        return 0;
    }

    // A box is only ever handed to somebody already inside it.
    //
    // The warning is drawn by the client, against wherever the client thinks
    // it is. A man who has just walked out of a bank is on the street as far
    // as the server is concerned and still in the bank as far as his own game
    // is concerned, for as long as the teleport takes to arrive. Hand him the
    // city's box in that gap and his client compares it against the bank and
    // shouts. Waiting a fixed half-second only moves the gap; this removes it.
    if(want)
    {
        new Float:x, Float:y, Float:z;

        GetPlayerPos(playerid, x, y, z);

        if(x < gCnrBounds[gCnrCity][1] || x > gCnrBounds[gCnrCity][0]
            || y < gCnrBounds[gCnrCity][3] || y > gCnrBounds[gCnrCity][2])
            return 0;   // not landed yet -- try again in a second
    }

    SetPVarInt(playerid, "BoundsAt", want + 1);

    if(want) CnrDrawBounds(playerid);
    else SetPlayerWorldBounds(playerid, 20000.0, -20000.0, 20000.0, -20000.0);

    return 1;
}

// Called once a second from the gamemode's own timer, because a wanted level
// falls and rises from a dozen places and chasing every one of them would be
// a dozen chances to miss one.
forward Arr_ColourTick();
public Arr_ColourTick()
{
    foreach(new i : Player)
    {
        if(InDM[i] != 13) continue;

        // Before the wanted-level test below, which skips everybody whose
        // stars have not moved -- and a man standing next to a cop is usually
        // one of those.
        Bribe_Tick(i);
        Arr_BoundsTick(i);

        // A jetpack carried in from freeroam. /jp refuses inside a round, but
        // nothing stopped a man spawning one outside and walking in with it.
        if(pAdmin[i] < 10 && GetPlayerSpecialAction(i) == SPECIAL_ACTION_USEJETPACK)
            SetPlayerSpecialAction(i, SPECIAL_ACTION_NONE);

        new w = GetPlayerWantedLevel(i);

        if(GetPVarInt(i, "ArrWanted") == w) continue;

        SetPVarInt(i, "ArrWanted", w);
        Arr_WantedColour(i);

        // A clean record takes the red word off his head with it.
        if(w == 0) Deal_UnmarkWanted(i);
    }
    return 1;
}



// -----------------------------------------------------------------------------
//                        who may be shot, and who may not
// -----------------------------------------------------------------------------
// Anybody in the round with nothing on his record is a civilian -- a robber who
// has done nothing yet, a dealer walking to work, a lawyer. Civilians are not
// targets, and neither is a man in a cell. The police are always a target,
// which is what makes them the police.
//
// Teams already stop a man shooting his own side. This is the other half: it
// stops him shooting somebody who has not started yet.

#define ARR_RULE_SAID       4000    // how often the same man is told

// 1 when the shot should not land.
stock Arr_Protected(playerid, issuerid)
{
    if(!IsPlayerConnected(issuerid) || playerid == issuerid) return 0;
    if(InDM[playerid] != 13 || InDM[issuerid] != 13) return 0;

    // Two men in the same trade. A gun dealer does not shoot a gun dealer, a
    // drug dealer does not shoot a drug dealer, and a lawyer certainly does
    // not shoot a lawyer.
    if(GetPVarInt(playerid, "Lawyer") != 0 && GetPVarInt(issuerid, "Lawyer") != 0) return 1;

    new mine = GetPVarInt(playerid, "Robber"), his = GetPVarInt(issuerid, "Robber");

    if(mine >= 2 && mine == his) return 1;

    // A cop is a target from the moment he puts the uniform on.
    if(GetPVarInt(playerid, "Cop") != 0) return 0;

    if(pJail[playerid] > 0) return 1;

    return (GetPlayerWantedLevel(playerid) == 0);
}

// Said, and the gun taken out of his hands. Being told is not much of a rule;
// standing there with empty hands in the middle of a street is.
stock Arr_SayCivilian(issuerid)
{
    SetPlayerArmedWeapon(issuerid, 0);      // fists

    if(GetTickCount() - GetPVarInt(issuerid, "CivSaid") < ARR_RULE_SAID) return 0;

    SetPVarInt(issuerid, "CivSaid", GetTickCount());

    Arr_Big(issuerid, "~r~CANNOT KILL CIVILIANS", 3000);

    SendClientMessage(issuerid, COLOR_GREY,
        ""RED_E"Server: "WHITE_E"He has nothing on him. "GREY_E"Wait until he does something, or leave him alone.");

    return 1;
}

// -----------------------------------------------------------------------------
//                  asking, before taking: surrender and the ticket
// -----------------------------------------------------------------------------
// An arrest needs a metre. Most of a chase happens further away than that, and
// through a windscreen -- so there has to be something a cop can do at twenty
// metres besides shoot.
//
// Two things, and which one it is depends on how wanted the man is. One or two
// stars is a fine: pay it and walk. Three and up is a chase: surrender or be
// taken. Both are offered with the same key.

#define ASK_REACH           30.0    // how far a cop can call out
// Fifteen seconds between one asking and the next, for both. Said once, then
// again later -- a prompt that repeats every tick stops being read.
#define ASK_SURRENDER_WAIT  40000   // the surrender call repeats every forty seconds
#define ASK_TICKET_WAIT     20000   // the ticket call repeats every twenty seconds

// A thousand a star: 1,000 for one, 2,000 for two. It was a flat 1,500, which
// charged the same for being half as wanted.
#define ASK_TICKET_PER_STAR 1000
#define ASK_TICKET_GRACE    60      // seconds to pay before it costs a star

// The man a cop is calling out to: nearest robber in reach, in the same world.
stock Ask_TargetOf(playerid)
{
    if(GetPVarInt(playerid, "Cop") == 0) return INVALID_PLAYER_ID;

    new Float:x, Float:y, Float:z, best = INVALID_PLAYER_ID, Float:bestd = ASK_REACH;

    GetPlayerPos(playerid, x, y, z);

    foreach(new i : Player)
    {
        if(i == playerid) continue;
        if(GetPVarInt(i, "Robber") == 0 || GetPVarInt(i, "Cop") != 0) continue;
        if(pJail[i] != 0 || pSpawned[i] != 1) continue;
        if(GetPlayerVirtualWorld(i) != GetPlayerVirtualWorld(playerid)) continue;
        if(GetPlayerWantedLevel(i) < 1) continue;

        new Float:tx, Float:ty, Float:tz;

        GetPlayerPos(i, tx, ty, tz);

        new Float:d = VectorSize(x - tx, y - ty, z - tz);

        if(d < bestd) bestd = d, best = i;
    }
    return best;
}

// Whether this is a fine or a chase.
stock bool:Ask_IsTicket(target) return (GetPlayerWantedLevel(target) <= 2);

// What this man's stars cost to forgive.
stock Ask_TicketPrice(target)
{
    new w = GetPlayerWantedLevel(target);

    if(w > 2) w = 2;
    if(w < 1) w = 1;

    return w * ASK_TICKET_PER_STAR;
}

// A name in capitals, for the lines drawn across a screen.
stock Ask_Shout(const from[], out[], size)
{
    format(out, size, "%s", from);

    for(new i = 0; out[i] != EOS && i < size; i++)
        if('a' <= out[i] <= 'z') out[i] -= 32;

    return 1;
}

// A ticket he has been handed and not yet paid. It sits in the grey box for
// the whole minute he has to answer it, rather than flashing once across the
// middle of the screen and being gone.
stock Ask_OnTicketUpdate(playerid)
{
    if(!GetPVarInt(playerid, "TicketBy")) return 0;

    new t[90];

    // What he was actually asked for, not a fixed figure.
    new owed = GetPVarInt(playerid, "TicketPrice");

    if(owed < 1) owed = Ask_TicketPrice(playerid);

    format(t, sizeof(t), "Press Y to Pay the Ticket: $%s", ToCurrency(owed));

    Deal_Prompt(playerid, t, 6000001);
    return 1;
}

stock Ask_OnUpdate(playerid)
{
    new t = Ask_TargetOf(playerid);

    if(t == INVALID_PLAYER_ID) return 0;

    // The arrest prompt already covers arm's length; this is for everything
    // beyond it, and for a cop who is still in his car.
    if(!IsPlayerInAnyVehicle(playerid) && Arr_TargetOf(playerid) == t) return 0;

    new msg[140], ticket = Ask_IsTicket(t) ? 1 : 0;
    new wait = ticket ? ASK_TICKET_WAIT : ASK_SURRENDER_WAIT;

    // One line per man per window. This moved out of the grey box and into
    // chat, and Deal_PromptMute below only ever muted the box -- so nothing
    // was holding the chat line back and it went out on every tick, ten deep.
    new key[24];

    format(key, sizeof(key), "%s%d", ticket ? ("AskSaidT") : ("AskSaidS"), t);

    if(GetTickCount() - GetPVarInt(playerid, key) < wait) return 0;

    SetPVarInt(playerid, key, GetTickCount());

    // In chat, in red, with the key in white -- the shape every other prompt
    // in the round uses.
    if(ticket)
        format(msg, sizeof(msg), ""RED_E">> Press "WHITE_E"Y"RED_E" to Ask %s(%d) To Pay Ticket: %s$",
            pName[t], t, ToCurrency(Ask_TicketPrice(t)));
    else
        format(msg, sizeof(msg), ""RED_E">> Press "WHITE_E"Y"RED_E" to Ask %s(%d) To Surrender!",
            pName[t], t);

    SendClientMessage(playerid, -1, msg);

    Deal_PromptMute(playerid, ticket ? ASK_TICKET_WAIT : ASK_SURRENDER_WAIT);
    return 1;
}

stock Ask_OnKey(playerid, newkeys)
{
    if(!(newkeys & KEY_YES)) return 0;

    new t = Ask_TargetOf(playerid);

    if(t == INVALID_PLAYER_ID) return 0;

    new ticket = Ask_IsTicket(t) ? 1 : 0;
    new wait = ticket ? ASK_TICKET_WAIT : ASK_SURRENDER_WAIT;

    // Per man, not per cop: two officers should not be able to shout twice as
    // often at the same suspect.
    new key[24];

    format(key, sizeof(key), "%s%d", ticket ? ("AskT") : ("AskS"), t);

    if(GetTickCount() - GetPVarInt(playerid, key) < wait) return 1;

    SetPVarInt(playerid, key, GetTickCount());

    // What the cop is called, from the suspect's side.
    new rank[20];

    format(rank, sizeof(rank), "%s", (GetPVarInt(playerid, "Cop") == 2) ? ("SERGEANT") : ("OFFICER"));

    new g[144], msg[144];

    if(ticket)
    {
        SetPVarInt(t, "TicketBy", playerid + 1);
        SetPVarInt(t, "TicketAt", gettime());


        new price = Ask_TicketPrice(t), shout[MAX_PLAYER_NAME];

        SetPVarInt(t, "TicketPrice", price);

        // The officer is told what he has done.
        Ask_Shout(pName[t], shout, sizeof(shout));

        format(g, sizeof(g), "~g~ASKED %s~n~~g~TO PAY THE TICKET", shout);
        Arr_Big(playerid, g, 3000);

        // The suspect is told what is being asked and which key answers it.
        format(g, sizeof(g), "~r~PRESS ~w~Y ~r~TO PAY~n~~r~TICKET: ~w~%s$", ToCurrency(price));
        Arr_Big(t, g, 4000);

        Deal_PromptMute(playerid, ASK_TICKET_WAIT);
    }
    else
    {
        new shout[MAX_PLAYER_NAME], rank[12], rankshout[12];

        // The officer: what he has just done.
        Ask_Shout(pName[t], shout, sizeof(shout));

        format(g, sizeof(g), "~r~ASKED %s~n~~r~TO SURRENDER", shout);
        Arr_Big(playerid, g, 3000);

        // The suspect: who is asking, by rank.
        switch(GetPVarInt(playerid, "Cop"))
        {
            case 2: rank = "Sergeant";
            default: rank = "Officer";
        }

        Ask_Shout(rank, rankshout, sizeof(rankshout));
        Ask_Shout(pName[playerid], shout, sizeof(shout));

        format(g, sizeof(g), "~r~ASKED TO SURRENDER~n~~r~BY %s %s", rankshout, shout);
        Arr_Big(t, g, 5000);

        // And the box that offered it goes down until it can be offered again.
        Deal_PromptMute(playerid, ASK_SURRENDER_WAIT);
    }
    return 1;
}

// The suspect's own Y: pays what he was asked for.
stock Ask_OnKeyPay(playerid, newkeys)
{
    if(!(newkeys & KEY_YES)) return 0;
    if(!GetPVarInt(playerid, "TicketBy")) return 0;

    new cop = GetPVarInt(playerid, "TicketBy") - 1;

    new price = GetPVarInt(playerid, "TicketPrice");

    if(price < 1) price = Ask_TicketPrice(playerid);

    if(pCash[playerid] < price)
    {
        Arr_Big(playerid, "~r~NOT ENOUGH MONEY", 3000);
        return 1;
    }

    GivePlayerCash(playerid, -price);
    GivePlayerCash(cop, price);

    DeletePVar(playerid, "TicketPrice");

    SetPlayerWantedLevel(playerid, 0);

    DeletePVar(playerid, "TicketBy");
    DeletePVar(playerid, "TicketAt");

    // The way Void wants it: a big "$X TICKET PAID BY NAME" across the screen
    // for both of them, and not a line in the chat. The blue crime-report line
    // that used to go here is gone.
    new shout[MAX_PLAYER_NAME], g[144];

    Ask_Shout(pName[playerid], shout, sizeof(shout));

    format(g, sizeof(g), "~g~$%s ~w~TICKET PAID BY~n~~y~%s", ToCurrency(price), shout);

    Arr_Big(playerid, g, 4000);

    if(IsPlayerConnected(cop)) Arr_Big(cop, g, 4000);
    return 1;
}

// -----------------------------------------------------------------------------
// Once a second: the unpaid ticket, and the wanted level cooling off.
// -----------------------------------------------------------------------------

#define WANTED_DECAY        180     // seconds without a star being added

forward Ask_Tick();
public Ask_Tick()
{
    new now = gettime();

    foreach(new i : Player)
    {
        // Before the CnR test, not after: a man who has just left the round
        // still has a word over his head and it has to come down.
        Deal_RoleLabel(i);

        if(InDM[i] != 13) continue;

        // A ticket ignored. One star is let go -- it is a parking fine. Two is
        // somebody who has decided not to answer, and that is worth a star.
        if(GetPVarInt(i, "TicketBy") && now - GetPVarInt(i, "TicketAt") >= ASK_TICKET_GRACE)
        {
            new w = GetPlayerWantedLevel(i);

            DeletePVar(i, "TicketBy");
            DeletePVar(i, "TicketAt");

            if(w == 2)
            {
                SetPlayerWantedLevel(i, 3);

                new msg[170];

                format(msg, sizeof(msg), ""BLUE_E"Crime Reports: "BLUE_E"Suspect "GREY_E"%s(%d) avoided paying the ticket. Location: %s",
                    pName[i], i, GetPlayerLocation(i));

                SendCNRMessage(COLOR_GREY2, msg);
                GameTextForPlayer(i, "~r~WANTED", 3000, 5);
            }
        }

        // And a star falls off every three minutes clear of trouble.
        new w = GetPlayerWantedLevel(i);

        if(w < 1) { DeletePVar(i, "WantedSince"); continue; }

        if(GetPVarInt(i, "WantedLast") != w)
        {
            SetPVarInt(i, "WantedLast", w);
            SetPVarInt(i, "WantedSince", now);
            continue;
        }

        if(now - GetPVarInt(i, "WantedSince") < WANTED_DECAY) continue;

        SetPlayerWantedLevel(i, w - 1);
        SetPVarInt(i, "WantedSince", now);
        SetPVarInt(i, "WantedLast", w - 1);

        // Heard as well as seen. Three quiet minutes is long enough that a star
        // falling off without a sound goes unnoticed.
        PlayerPlaySound(i, 1058, 0.0, 0.0, 0.0);

    }
    return 1;
}

// A robbery is what turns a fine into a criminal record.
stock Ask_RobberyWanted(playerid)
{
    new w = GetPlayerWantedLevel(playerid);

    // One or two stars is still a ticket; a robbery is not. Three and up simply
    // gets worse by one.
    SetPlayerWantedLevel(playerid, (w < 3) ? (3) : (w + 1));

    DeletePVar(playerid, "TicketBy");
    DeletePVar(playerid, "TicketAt");
    return 1;
}


// H in the cell is the same H as everywhere else. /escape still works for
// anybody who prefers to type it.
stock Arr_OnKeyEscape(playerid, newkeys)
{
    if(!(newkeys & (KEY_CTRL_BACK | KEY_SUBMISSION))) return 0;
    if(pJail[playerid] == 0) return 0;

    // Crouch and H arrive as the same key, so this fires every time a man
    // ducks in his cell. He is only told anything if there is something to
    // tell: one attempt, and after that the key does nothing at all.
    if(GetPVarInt(playerid, "HasEscaped") == 1) return 1;
    if(GetPVarInt(playerid, "JailedByAdmin") == 1) return 1;

    cmd_escape(playerid);
    return 1;
}



// -----------------------------------------------------------------------------
//                     the property desk: guns in, guns out
// -----------------------------------------------------------------------------
// Nothing walks into a cell armed, and nothing that walked in stays behind. What
// he was carrying is written down, taken off him, and handed back at the gate --
// whether he walks out at the end of his time or climbs out early.
//
// The same two lines are what a disconnect writes to the database, so they are
// written once here and used from both.

// What he is carrying, as "24:300,29:800".
stock Arr_GunsWrite(playerid, guns[], len)
{
    new part[24];

    guns[0] = EOS;

    for(new sl = 0; sl < 13; sl++)
    {
        new w, a;

        GetPlayerWeaponData(playerid, sl, w, a);

        if(w < 1 || a < 1) continue;

        // The Desert Eagle is not a weapon of this round. The shops refuse to
        // sell it and the armoury refuses to issue it, so a man carrying one
        // brought it in from freeroam -- and writing it down here is what made
        // the round keep handing it back to him after every death, every
        // sentence and every change of side.
        if(w == CNR_BANNED_GUN) continue;

        format(part, sizeof(part), "%s%d:%d", (guns[0] == EOS) ? ("") : (","), w, a);
        strcat(guns, part, len);
    }
    return 1;
}

// What he is holding, with the banned one taken out of it. Done here as well
// as in Arr_GunsWrite, because rows written before that rule existed still
// have one in them.
stock Arr_GunsStrip(playerid)
{
    new guns[200], w, a, n = 0;

    for(new sl = 0; sl < 13; sl++)
    {
        GetPlayerWeaponData(playerid, sl, w, a);

        if(w == CNR_BANNED_GUN) n++;
    }

    if(!n) return 0;

    // SA-MP cannot take one weapon off a man. Everything he holds is written
    // down -- without that one, Arr_GunsWrite sees to it -- then cleared, then
    // given back.
    Arr_GunsWrite(playerid, guns, sizeof(guns));

    ResetPlayerWeapons(playerid);

    if(guns[0] != EOS) Arr_GunsGive(playerid, guns);

    return 1;
}

// And back again.
stock Arr_GunsGive(playerid, const guns[])
{
    new at = 0, part[24], n = 0;

    while(guns[at])
    {
        new k = 0;

        while(guns[at] && guns[at] != ',' && k < 23) part[k++] = guns[at++];

        part[k] = EOS;

        if(guns[at] == ',') at++;

        new colon = strfind(part, ":");

        if(colon == -1) continue;

        part[colon] = EOS;

        GivePlayerWeapon(playerid, strval(part), strval(part[colon + 1]));
        n++;
    }
    return n;
}

// Taken at the door.
stock Arr_LockerIn(playerid)
{
    new guns[200], have[200];

    Arr_GunsWrite(playerid, guns, sizeof(guns));
    GetPVarString(playerid, "JailGuns", have, sizeof(have));

    // A man shot dead while wanted loses his guns to the death itself, and the
    // cell only reaches him a second and a half later with his hands already
    // empty. His list is written down at the moment of death instead, so if
    // the locker already holds something and he is carrying nothing, this
    // leaves it alone -- otherwise it files that emptiness over the real list
    // and he walks out of the cell with fists.
    if(have[0] != EOS && guns[0] == EOS)
    {
        ResetPlayerWeapons(playerid);
        return 1;
    }

    SetPVarString(playerid, "JailGuns", guns);

    ResetPlayerWeapons(playerid);
    return 1;
}

// Handed back at it. Fists are all a cell holds, so this is the only way a man
// leaving one is armed again.
stock Arr_LockerOut(playerid)
{
    // One car a life in the round, and OnPlayerSpawn is what resets a life --
    // but walking out of a cell is not a spawn, so a man who had called his
    // car before the arrest served the sentence and came out still owing it.
    // Out of jail is a fresh life for this, the same as dying is.
    DeletePVar(playerid, "CarUsedThisLife");

    new guns[200];

    GetPVarString(playerid, "JailGuns", guns, sizeof(guns));

    DeletePVar(playerid, "JailGuns");

    if(guns[0] == EOS) return 0;

    return Arr_GunsGive(playerid, guns);
}


// -----------------------------------------------------------------------------
//                        the clock in the corner of the cell
// -----------------------------------------------------------------------------
// The time left was said in the middle of the screen once a second, which is
// forty flashes for the shortest sentence. It sits in the bottom right corner
// now and counts down quietly.

new PlayerText:gJailTD[MAX_PLAYERS];

// The clock. Its own draw so it can be read from across the room.
new PlayerText:gJailNumTD[MAX_PLAYERS];
new gJailTDUp[MAX_PLAYERS];

// Whether this man may still try the door.
stock Arr_CanEscape(playerid)
{
    if(InDM[playerid] != 13) return 0;
    if(GetPVarInt(playerid, "JailedByAdmin") != 0) return 0;
    if(GetPVarInt(playerid, "HasEscaped") != 0) return 0;

    // The first three seconds and no longer. The moment the door closes is the
    // moment the chance goes with it.
    if(GetPVarInt(playerid, "JailSay") < 1) return 0;

    return 1;
}

// Two seconds after the door shuts, once, in chat.
//
// It used to sit on the screen for three seconds, where it argued with
// everything else the round draws in that spot. Chat holds still and keeps a
// history, which is what a line telling you which key to press wants.
// The siren at the cells.
//
// An escape had a line of chat and nothing else -- the one event in the round
// that everybody nearby should hear before they read it. 6001 is the alert
// siren; three rings over six seconds, for whoever is close enough to the
// cells for it to mean something.
#define JAIL_ALARM_SOUND    6001
#define JAIL_ALARM_RANGE    70.0

forward Jail_Alarm(Float:x, Float:y, Float:z, world, left);
public Jail_Alarm(Float:x, Float:y, Float:z, world, left)
{
    if(left <= 0) return 1;

    foreach(new i : Player)
    {
        if(GetPlayerVirtualWorld(i) != world) continue;
        if(!IsPlayerInRangeOfPoint(i, JAIL_ALARM_RANGE, x, y, z)) continue;

        PlayerPlaySound(i, JAIL_ALARM_SOUND, x, y, z);
    }

    SetTimerEx("Jail_Alarm", 2000, false, "ffffi", x, y, z, world, left - 1);
    return 1;
}

forward Jail_SayEscape(playerid);
public Jail_SayEscape(playerid)
{
    if(!IsPlayerConnected(playerid)) return;
    if(pJail[playerid] <= 0) return;
    if(InDM[playerid] != 13) return;
    if(GetPVarInt(playerid, "JailedByAdmin") != 0) return;
    if(GetPVarInt(playerid, "HasEscaped") != 0) return;

    // And he has to be standing in the cell. A carried sentence is handed back
    // when he walks into the round again -- minutes after the arrest, from the
    // locker rather than from a pair of handcuffs -- and this line went out
    // either way, so Punisher read it on the street with his time already
    // served. No cell, no offer.
    new Float:cx = GetPVarFloat(playerid, "CellX");
    new Float:cy = GetPVarFloat(playerid, "CellY");
    new Float:cz = GetPVarFloat(playerid, "CellZ");

    if(cx == 0.0 && cy == 0.0) return;
    if(!IsPlayerInRangeOfPoint(playerid, 40.0, cx, cy, cz)) return;

    // The window opens here, because this is the moment he is told about it.
    //
    // Arr_CanEscape has always ended with "JailSay < 1 -> no", and JailSay was
    // set nowhere in the whole codebase. So the test never passed, this line
    // was never printed and H was never accepted: the escape was gated behind
    // a flag nobody ever raised.
    SetPVarInt(playerid, "JailSay", 1);

    SendClientMessage(playerid, -1,
        ""RED_E">> Press "WHITE_E"H "RED_E"to Escape From Jail");
}

stock Arr_JailHud(playerid, secs)
{
    // The counter belongs to the round. A man who has ended up outside CnR
    // was still watching it tick down in his corner.
    if(InDM[playerid] != 13)
    {
        Arr_JailHudHide(playerid);
        return 0;
    }

    new t[80];

    // Nothing on screen about escaping. Jail_SayEscape says it once in chat,
    // two seconds after he arrives.
    Deal_PromptHide(playerid);

    new num[24];

    // No label, and no leading newlines. This used to be pushed down two
    // lines from 352, which landed it exactly on top of the seconds. It has
    // its own place below them now.
    if(Arr_CanEscape(playerid))
        format(t, sizeof(t), "~y~H ~w~to escape");
    else
        t[0] = EOS;

    format(num, sizeof(num), "%d:%02d", secs / 60, secs % 60);

    if(!gJailTDUp[playerid])
    {
        // Below the clock, not above it and not through it.
        gJailTD[playerid] = CreatePlayerTextDraw(playerid, 512.0, 394.0, t);

        PlayerTextDrawAlignment(playerid, gJailTD[playerid], 1);
        PlayerTextDrawTextSize(playerid, gJailTD[playerid], 628.0, 0.0);
        PlayerTextDrawFont(playerid, gJailTD[playerid], 2);
        PlayerTextDrawLetterSize(playerid, gJailTD[playerid], 0.28, 1.4);
        PlayerTextDrawColor(playerid, gJailTD[playerid], 0xFFFFFFFF);
        PlayerTextDrawSetOutline(playerid, gJailTD[playerid], 1);
        PlayerTextDrawSetShadow(playerid, gJailTD[playerid], 0);
        PlayerTextDrawBackgroundColor(playerid, gJailTD[playerid], 0x000000DD);

        // Under the word, in the heading face, at twice the height. Font 3 is
        // Pricedown -- the same face the rest of the big text on screen uses.
        gJailNumTD[playerid] = CreatePlayerTextDraw(playerid, 505.0, 360.0, num);

        PlayerTextDrawAlignment(playerid, gJailNumTD[playerid], 1);
        PlayerTextDrawFont(playerid, gJailNumTD[playerid], 3);
        PlayerTextDrawLetterSize(playerid, gJailNumTD[playerid], 0.78, 3.20);
        PlayerTextDrawColor(playerid, gJailNumTD[playerid], 0xFFFFFFFF);
        PlayerTextDrawSetOutline(playerid, gJailNumTD[playerid], 2);
        PlayerTextDrawSetShadow(playerid, gJailNumTD[playerid], 0);
        PlayerTextDrawBackgroundColor(playerid, gJailNumTD[playerid], 0x000000FF);
        PlayerTextDrawSetProportional(playerid, gJailNumTD[playerid], 1);

        gJailTDUp[playerid] = 1;
    }
    else
    {
        PlayerTextDrawSetString(playerid, gJailTD[playerid], t);
        PlayerTextDrawSetString(playerid, gJailNumTD[playerid], num);
    }

    PlayerTextDrawShow(playerid, gJailTD[playerid]);
    PlayerTextDrawShow(playerid, gJailNumTD[playerid]);
    return 1;
}

// Hidden, never destroyed. A destroyed player textdraw that was on screen
// leaves its ghost behind until the man reconnects; hiding one does not.
stock Arr_JailHudHide(playerid)
{
    if(!gJailTDUp[playerid]) return 0;

    PlayerTextDrawHide(playerid, gJailTD[playerid]);
    PlayerTextDrawHide(playerid, gJailNumTD[playerid]);
    return 1;
}

// A reconnect takes his player textdraws with it, so the slot starts empty.
stock Arr_JailHudReset(playerid)
{
    gJailTDUp[playerid] = 0;

    // The big line is a gametext now and has nothing to reset: a reconnect
    // takes it with him.
    return 1;
}

// Everything a man leaving a cell gets back at once: his guns, his colour and
// the corner of his screen.
stock Arr_JailOver(playerid)
{
    // The door, from the inside.
    PlayerPlaySound(playerid, 1058, 0.0, 0.0, 0.0);

    Arr_JailHudHide(playerid);
    Arr_LockerOut(playerid);

    // The colour tick only repaints on a change, and his wanted level has not
    // changed -- it was taken off him at the door. So it is said here.
    DeletePVar(playerid, "ArrWanted");
    Arr_WantedColour(playerid);
    return 1;
}


// -----------------------------------------------------------------------------
//                                 taking a car
// -----------------------------------------------------------------------------
// Every car on the street belongs to somebody. Taking one is worth a star, and
// three is as far as that goes on its own: a man who spends the round hopping
// between parked cars is a nuisance, not a hunted criminal, and the police have
// better things to chase.
//
// The report says where he is and how far that is from you, because "vehicle
// theft in Idlewood" is only useful to whoever knows where Idlewood is.

// =============================================================================
// a record belongs to the side it was earned on
// =============================================================================
// Stars are the police's account of a robber. A man who leaves the police and
// comes back as a gun dealer is a new person as far as the round is concerned
// -- and a cop carrying three stars from his last life is being hunted by his
// own side.
//
// Everything that says "wanted" is cleared together: the level the client
// draws, the colour that follows it, the note kept for a reconnect, and the
// timer that decides when the next star may be given.
stock Arr_ClearWanted(playerid)
{
    SetPlayerWantedLevel(playerid, 0);

    DeletePVar(playerid, "ArrWanted");
    DeletePVar(playerid, "TheftSaid");

    Arr_WantedColour(playerid);

    // And the copy kept for a man who drops out mid-chase, or it comes back
    // with him at his next connect.
    if(pRegID[playerid] > 0)
    {
        new q[120];

        format(q, sizeof(q), "UPDATE players SET cnr_wanted=0 WHERE reg_id=%d", pRegID[playerid]);
        MySQL_updateQuery(q);
    }
    return 1;
}

#define THEFT_MAX_STARS     3
#define THEFT_QUIET         8000    // between reports on the same man

// How long before the SAME car counts as a theft again. It was a minute, so a
// man who parked, robbed a shop and got back on the bike he rode in on was
// stealing it a second time. A day is "never again" for one session.
#define THEFT_SAME_CAR      86400

// One crime, told to everybody in the round, with the distance worked out for
// each of them separately -- a street name is only useful to somebody who knows
// how far away it is.
//
// "where" is what goes in front of the place: "On Bike at " for a theft, or
// nothing at all for a crime committed standing up.
// Where a player is on the map, which is not always where the game has put
// him. Every interior in San Andreas sits far outside the city it belongs to,
// so a man robbing a bank from inside one was reported as two kilometres away
// by somebody standing at its front door. His blip does not move when he walks
// through a door, and neither does this: the last place he stood outdoors is
// the answer, and it is the one the radar is already giving everybody.
stock Arr_StreetPos(playerid, &Float:x, &Float:y, &Float:z)
{
    GetPlayerPos(playerid, x, y, z);

    if(GetPlayerInterior(playerid) == 0) return 1;

    // Indoors, and never seen outdoors -- spawned straight into a room. There
    // is nothing better to say than where he actually is.
    if(!GetPVarType(playerid, "StreetX")) return 1;

    x = GetPVarFloat(playerid, "StreetX");
    y = GetPVarFloat(playerid, "StreetY");
    z = GetPVarFloat(playerid, "StreetZ");
    return 1;
}


stock Arr_CrimeReport(playerid, const headline[], const where[])
{
    new Float:x, Float:y, Float:z;

    Arr_StreetPos(playerid, x, y, z);

    foreach(new i : Player)
    {
        if(InDM[i] != 13 || i == playerid) continue;

        new Float:ox, Float:oy, Float:oz;

        Arr_StreetPos(i, ox, oy, oz);

        new line[220];

        format(line, sizeof(line), ""BLUE_E"Location: "GREY_E"%s%s, "BLUE_E"Distance: "GREY_E"%0.0fm",
            where, GetPlayerLocation(playerid),
            VectorSize(x - ox, y - oy, z - oz));

        SendClientMessage(i, COLOR_GREY2, headline);
        SendClientMessage(i, COLOR_GREY2, line);
    }
    return 1;
}


// One line, with the distance worked out for whoever is reading it. Used by
// the robberies, where a second line would push the previous report off the
// screen for no gain.
stock Arr_CrimeLine(playerid, const what[])
{
    new Float:x, Float:y, Float:z;

    Arr_StreetPos(playerid, x, y, z);

    foreach(new i : Player)
    {
        if(InDM[i] != 13 || i == playerid) continue;

        new Float:ox, Float:oy, Float:oz;

        Arr_StreetPos(i, ox, oy, oz);

        new line[230];

        format(line, sizeof(line), ""BLUE_E"Crime Reports: "GREY_E"%s "BLUE_E"Distance: "GREY_E"%0.0fm",
            what, VectorSize(x - ox, y - oy, z - oz));

        SendClientMessage(i, COLOR_GREY2, line);
    }
    return 1;
}


// Whether he is on his feet, in a car, or on a bike. Named the way a radio
// call would name it, because that is what this is.
stock Arr_Footing(playerid, out[], len)
{
    if(GetPlayerState(playerid) == PLAYER_STATE_DRIVER
        || GetPlayerState(playerid) == PLAYER_STATE_PASSENGER)
    {
        new v = GetPlayerVehicleID(playerid);

        new m = GetVehicleModel(v);

        if(Arr_IsHeli(m)) format(out, len, "On Helicopter");
        else if(IsBikeModel(m)) format(out, len, "On Bike");
        else format(out, len, "On Car");

        return 1;
    }

    format(out, len, "On Foot");
    return 1;
}

// Two lines to everybody in the round, the second carrying the distance worked
// out for whoever is reading it.
//
//   Crime Reported: Robbery  Suspect: Slobo_1(53)
//   Location: On Foot, Las Venturas Bank in Roca Escalante  Distance: 340m
//
// "place" is what sits between the footing and the zone -- the name of a shop
// for a robbery, empty for anything that happened in the street.
// Who the radio says was on the receiving end. A policeman is a rank and a
// name; everybody else is just a name.
stock Arr_VictimName(playerid, out[], len)
{
    switch(GetPVarInt(playerid, "Cop"))
    {
        case 1: format(out, len, "Officer %s(%d)", pName[playerid], playerid);
        case 2: format(out, len, "Swat Sergeant %s(%d)", pName[playerid], playerid);
        default: format(out, len, "%s(%d)", pName[playerid], playerid);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                          stars, and who earns them
// -----------------------------------------------------------------------------
// A policeman and a SWAT sergeant never carry a wanted level. Everything below
// goes through here so that is true in one place rather than in nine.
stock bool:Arr_TakesStars(playerid)
{
    if(GetPVarInt(playerid, "Cop") != 0) return false;

    return true;
}

// Stealing a car is a crime for a robber and a day's work for everybody else.
// A dealer, a lawyer or an officer can drive whatever they find.
stock bool:Arr_TakesTheftStars(playerid)
{
    if(!Arr_TakesStars(playerid)) return false;
    if(GetPVarInt(playerid, "Lawyer") != 0) return false;
    if(GetPVarInt(playerid, "Robber") >= 2) return false;    // dealers

    return true;
}

// A first offence is worth three at once -- a man who has just shot somebody
// is not one star's worth of wanted. After that it is one at a time.
//
// `jump` is false for car theft, which is one each from the first: taking a
// bike should not put somebody most of the way to hunted.
stock Arr_Stars(playerid, add, bool:jump = true)
{
    if(!Arr_TakesStars(playerid)) return 0;

    new w = GetPlayerWantedLevel(playerid);

    if(jump && w == 0) w = 3;
    else w += add;

    if(w > 6) w = 6;

    SetPlayerWantedLevel(playerid, w);

    return w;
}

// What the man who did it reads, and nobody else. The room gets the crime
// report; this is his own copy, in the colour his name is wearing -- orange
// while he is worth a ticket, red once he is hunted.
stock Arr_Confess(playerid, const what[])
{
    if(GetPVarInt(playerid, "Cop") != 0) return 0;

    new t[144];

    format(t, sizeof(t), "{%06x}>> You have commited a crime (%s)",
        Arr_OwnColour(playerid) >>> 8, what);

    return SendClientMessage(playerid, -1, t);
}

// The two colours the specification asks for by name, kept here so the lines
// below cannot drift apart from each other.
#define ARR_AQUA            0x00FFFFFF
// The blue the crime reports use, so a kill reads as part of the same voice
// rather than as a second one.
#define ARR_KILLBLUE        0x004BFFFF

// What a takedown prints: three lines, each with its own job.
//
//   the kill itself, to the round                            blue
//   who took him, to the round                               aqua
//   what the officer earned, to the officer alone            lime
//
// They are written together because they are read together, and because the
// rank -- Officer or Sergeant -- has to be the same word in both of them.
stock Arr_Takedown(copid, suspect, weaponid, paid)
{
    new rank[10], wname[32], t[190];
    new Float:x, Float:y, Float:z, Float:sx, Float:sy, Float:sz;

    switch(GetPVarInt(copid, "Cop"))
    {
        case 2: rank = "Sergeant";
        default: rank = "Officer";
    }

    GetWeaponName(weaponid, wname, sizeof(wname));

    GetPlayerPos(copid, x, y, z);
    GetPlayerPos(suspect, sx, sy, sz);

    format(t, sizeof(t), "{%06x}* %s(%d) has killed %s(%d) (Weapon: %s) (Distance: %0.0fm)",
        ARR_KILLBLUE >>> 8, pName[copid], copid, pName[suspect], suspect, wname,
        VectorSize(x - sx, y - sy, z - sz));

    foreach(new i : Player) if(InDM[i] == 13) SendClientMessage(i, -1, t);

    format(t, sizeof(t), "{%06x}* %s(%d) has been taken down by %s: %s(%d)",
        ARR_AQUA >>> 8, pName[suspect], suspect, rank, pName[copid], copid);

    foreach(new i : Player) if(InDM[i] == 13) SendClientMessage(i, -1, t);

    // His own copy, and nobody else's.
    format(t, sizeof(t), ""LIME_E">> You have taken down %s(%d) and recieve %s$",
        pName[suspect], suspect, ToCurrency(paid));

    SendClientMessage(copid, -1, t);
    return 1;
}

// Somebody has been shot at.
//
// A rifle lands eight hits a second and a crime report for each would be a wall
// of blue, so the first shot on a man is reported and the next fifteen seconds
// of shooting at him are not.
#define ASSAULT_QUIET       15      // seconds before the same pair is reported again

stock Arr_Assault(playerid, victim)
{
    if(InDM[playerid] != 13 || InDM[victim] != 13) return 0;
    if(GetPVarInt(playerid, "Cop") != 0) return 0;      // an officer firing is not a crime
    if(playerid == victim) return 0;

    new key[24];

    format(key, sizeof(key), "AsltOn%d", victim);

    if(gettime() < GetPVarInt(playerid, key)) return 0;

    SetPVarInt(playerid, key, gettime() + ASSAULT_QUIET);

    Arr_Stars(playerid, 1);
    Arr_Radio(playerid, "Assault With A Weapon", "", victim);
    Arr_Confess(playerid, "Assault With A Weapon");

    return 1;
}

// `victim` is optional: a robbery has none, a murder does.
stock Arr_Radio(playerid, const what[], const place[], victim = INVALID_PLAYER_ID)
{
    new Float:x, Float:y, Float:z, foot[10], head[190];

    Arr_StreetPos(playerid, x, y, z);
    Arr_Footing(playerid, foot, sizeof(foot));

    // What to call the man this is about. A policeman reporting a takedown is
    // not a suspect, and the field was calling him one.
    new who[10];

    switch(GetPVarInt(playerid, "Cop"))
    {
        case 1: who = "Officer";
        case 2: who = "Sergeant";
        default: who = "Suspect";
    }

    if(victim != INVALID_PLAYER_ID && IsPlayerConnected(victim))
    {
        new vic[48];

        Arr_VictimName(victim, vic, sizeof(vic));

        format(head, sizeof(head), ""BLUE_E"Crime Reports: "GREY_E"%s  "BLUE_E"%s: "GREY_E"%s(%d)  "BLUE_E"Victim: "GREY_E"%s",
            what, who, pName[playerid], playerid, vic);
    }
    else format(head, sizeof(head), ""BLUE_E"Crime Reports: "GREY_E"%s  "BLUE_E"%s: "GREY_E"%s(%d)",
        what, who, pName[playerid], playerid);

    // A policeman doing his job is not a crime report. Void: "nese polici
    // gjuan dike -- sdel hiq". A takedown is still announced, because that is
    // the round telling everybody somebody went down.
    if(GetPVarInt(playerid, "Cop") != 0 && strcmp(what, "Takedown", true) != 0) return 0;

    foreach(new i : Player)
    {
        // The man it is about reads it too, and his own copy says
        // "Distance: 0m" -- the distance from himself to himself. That is how
        // UIF had it and how Void wants it back: he sees word for word what
        // the round was told about him. Everybody else reads their own
        // distance from him.
        if(InDM[i] != 13) continue;

        new Float:ox, Float:oy, Float:oz;

        Arr_StreetPos(i, ox, oy, oz);

        new line[240];

        if(place[0] == EOS)
            format(line, sizeof(line), ""BLUE_E"Location: "GREY_E"%s, %s  "BLUE_E"Distance: "GREY_E"%0.0fm",
                foot, GetPlayerLocation(playerid),
                VectorSize(x - ox, y - oy, z - oz));
        else
            // The place names itself -- "Bank in Esplanade East (SF)" -- and that
            // is the name. It used to be followed by the GTA zone underneath
            // it, which read as a bank inside a college.
            format(line, sizeof(line), ""BLUE_E"Location: "GREY_E"%s, %s  "BLUE_E"Distance: "GREY_E"%0.0fm",
                foot, place,
                VectorSize(x - ox, y - oy, z - oz));

        SendClientMessage(i, COLOR_GREY2, head);
        SendClientMessage(i, COLOR_GREY2, line);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                        what the radio calls people
// -----------------------------------------------------------------------------
// A policeman is not a name, he is a rank and a name -- which is the whole
// reason shooting one is reported differently from shooting anybody else.

stock Arr_CallName(playerid, out[], len)
{
    switch(GetPVarInt(playerid, "Cop"))
    {
        case 1: format(out, len, "Officer_%s(%d)", pName[playerid], playerid);
        case 2: format(out, len, "Sergeant_%s(%d)", pName[playerid], playerid);
        default: format(out, len, "%s(%d)", pName[playerid], playerid);
    }
    return 1;
}

// One call, in the two lines the radio always uses:
//
//   Crime Reports: Assault With A Weapon  Suspect: Slobo_1(53)  Victim: Officer_Void(0)
//   Location: On Foot, Roca Escalante  Distance: 340m
//
// The distance is worked out for whoever is reading it, so every officer sees
// how far he is from it rather than how far somebody else is.
stock Arr_Say(suspect, const what[], victim = INVALID_PLAYER_ID, const place[] = "")
{
    new Float:x, Float:y, Float:z, foot[10], head[220], sname[40];

    GetPlayerPos(suspect, x, y, z);
    Arr_Footing(suspect, foot, sizeof(foot));
    Arr_CallName(suspect, sname, sizeof(sname));

    if(victim != INVALID_PLAYER_ID && IsPlayerConnected(victim))
    {
        new vname[40];

        Arr_CallName(victim, vname, sizeof(vname));

        format(head, sizeof(head), ""BLUE_E"Crime Reports: "GREY_E"%s  "BLUE_E"Suspect: "GREY_E"%s  "BLUE_E"Victim: "LB_E"%s",
            what, sname, vname);
    }
    else format(head, sizeof(head), ""BLUE_E"Crime Reports: "GREY_E"%s  "BLUE_E"Suspect: "GREY_E"%s", what, sname);

    foreach(new i : Player)
    {
        // The suspect reads his own sheet too, at 0m, exactly as the rest of
        // the round reads theirs.
        if(InDM[i] != 13) continue;

        new Float:ox, Float:oy, Float:oz, line[240];

        GetPlayerPos(i, ox, oy, oz);

        if(place[0] == EOS)
            format(line, sizeof(line), ""BLUE_E"Location: "GREY_E"%s, %s  "BLUE_E"Distance: "GREY_E"%0.0fm",
                foot, GetPlayerLocation(suspect), VectorSize(x - ox, y - oy, z - oz));
        else
            format(line, sizeof(line), ""BLUE_E"Location: "GREY_E"%s, %s in %s  "BLUE_E"Distance: "GREY_E"%0.0fm",
                foot, place, GetPlayerLocation(suspect), VectorSize(x - ox, y - oy, z - oz));

        SendClientMessage(i, COLOR_GREY2, head);
        SendClientMessage(i, COLOR_GREY2, line);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                          shooting at somebody
// -----------------------------------------------------------------------------
// Reported the first time it happens, and then not again -- a firefight is one
// crime, not forty. It becomes news again when it is a different man, when the
// two of them have separated, or after five minutes, because by then it is a
// new incident rather than the same one still going on.

#define ASSAULT_AGAIN       300     // seconds before the same pair is news again
#define ASSAULT_MOVED       150.0   // or this far from where it was reported

stock Arr_OnShot(suspect, victim)
{
    if(!IsPlayerConnected(victim) || suspect == victim) return 0;
    if(InDM[suspect] != 13 || InDM[victim] != 13) return 0;

    new Float:x, Float:y, Float:z;

    GetPlayerPos(suspect, x, y, z);

    new last = GetPVarInt(suspect, "AsltVic") - 1;

    if(last == victim)
    {
        // The same fight, still in the same place and still recent.
        if(gettime() - GetPVarInt(suspect, "AsltAt") < ASSAULT_AGAIN)
        {
            new Float:ax = GetPVarFloat(suspect, "AsltX");
            new Float:ay = GetPVarFloat(suspect, "AsltY");

            if(VectorSize(x - ax, y - ay, 0.0) < ASSAULT_MOVED) return 0;
        }
    }

    SetPVarInt(suspect, "AsltVic", victim + 1);
    SetPVarInt(suspect, "AsltAt", gettime());
    SetPVarFloat(suspect, "AsltX", x);
    SetPVarFloat(suspect, "AsltY", y);

    Arr_Say(suspect, "Assault With A Weapon", victim);
    return 1;
}

// -----------------------------------------------------------------------------
//                              and killing him
// -----------------------------------------------------------------------------
// The same act has two names depending on who did it. A robber shooting a man
// dead is a murder; an officer doing it is the job, and the radio says so.

stock Arr_OnKilled(victim, killer)
{
    if(!IsPlayerConnected(killer) || killer == victim) return 0;
    if(InDM[killer] != 13 || InDM[victim] != 13) return 0;

    // The fight is over, so the next shot at anybody is news again.
    DeletePVar(killer, "AsltVic");

    // A policeman's takedown is not a crime report. It was printing
    // "Suspect: Officer_(America)(2)", which calls the man doing his job the
    // suspect, and Arr_Takedown already tells the round who went down in three
    // lines of its own. Only a murder is reported from here.
    if(GetPVarInt(killer, "Cop") != 0) return 1;

    Arr_Say(killer, "Murder", victim);
    return 1;
}

stock Arr_ReportTheft(playerid, vehicleid)
{
    #pragma unused vehicleid

    return Arr_Say(playerid, "Vehicle Theft");
}

// Called the moment he takes the wheel.
// The nine the game flies. Everything else is a car as far as this is
// concerned.
stock bool:Arr_IsHeli(model)
{
    switch(model)
    {
        case 417, 425, 447, 469, 487, 488, 497, 548, 563: return true;
    }
    return false;
}

stock Arr_OnDrive(playerid, vehicleid)
{
    if(InDM[playerid] != 13) return 0;
    if(GetPVarInt(playerid, "Cop") != 0) return 0;      // theirs to drive
    if(pJail[playerid] > 0) return 0;

    // His own, and the one he just climbed out of.
    if(vehicleid == pSpawnVehicle[playerid]) return 0;
    if(vehicleid == pLastVehicle[playerid]) return 0;

    // And the ones he bought, and the one /lcar handed him.
    if(Car_PVSlotOf(playerid, vehicleid) != -1) return 0;
    if(vehicleid == pCarVeh[playerid]) return 0;

    new w = GetPlayerWantedLevel(playerid);

    // Only the no-fly-zone rule lives here now. Ordinary car theft is handled
    // by the theft check in OnPlayerStateChange -- this one used to do it as
    // well, which starred every theft twice and starred the /lcar car once,
    // because it never knew about pCarVeh. That duplicate is gone; the
    // helicopter stays, since the other check only knows about street cars.
    if(Arr_IsHeli(GetVehicleModel(vehicleid)) && w < 3)
    {
        SetPlayerWantedLevel(playerid, 3);

        SetPVarInt(playerid, "TheftSaid", GetTickCount());

        Arr_Say(playerid, "Violating non Fly-Zone");
        return 1;
    }

    return 0;
}

// -----------------------------------------------------------------------------
//                  what leaving in the middle of it costs you
// -----------------------------------------------------------------------------
// Quitting while the police are behind you was the cheapest escape in the game:
// come back clean, with nothing on your record and nothing lost. So the wanted
// level and the guns are written down when a robber leaves, and given back when
// he returns -- and if he left with three stars on him, he returns in a cell.
//
// Three columns on the players table, added once and ignored afterwards.

#define ARR_CARRY_JAIL      3       // stars at which leaving means a cell

// Which side a man is on, as one number. The guns are kept against it, so a
// robber's rifle does not walk into the police station on his next life.
stock Arr_Side(playerid)
{
    if(GetPVarInt(playerid, "Cop") != 0) return 1;
    if(GetPVarInt(playerid, "Lawyer") != 0) return 2;

    new r = GetPVarInt(playerid, "Robber");

    if(r != 0) return 2 + r;    // 3 robber, 4 drugs, 5 guns

    return 0;
}

stock Arr_CarryColumns()
{
    // Harmless every time but the first; the result is not checked on purpose.
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN cnr_wanted INT NOT NULL DEFAULT 0", false);
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN cnr_jail INT NOT NULL DEFAULT 0", false);
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN cnr_guns VARCHAR(200) NOT NULL DEFAULT ''", false);

    // Armour is part of what he paid for, so it is kept beside the guns. A
    // PVar would not do: it dies with the connection, which is the one moment
    // this has to survive.
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN cnr_armour INT NOT NULL DEFAULT 0", false);

    // The side the guns were bought on.
    mysql_query(g_SQL_handle, "ALTER TABLE players ADD COLUMN cnr_side INT NOT NULL DEFAULT 0", false);
    return 1;
}

// Written as it is left: leaving is not a way to put a gun down either.
stock Arr_CarrySave(playerid)
{
    if(InDM[playerid] != 13) return 0;
    if(pRegID[playerid] < 1) return 0;

    // Everybody in the round, not only the robbers: since nothing is issued
    // any more, every gun on every side was bought with somebody's money.

    new guns[200];

    // A man who quits from a cell is carrying nothing -- it is all at the
    // property desk. Reading his hands there would lose the lot.
    if(pJail[playerid] > 0) GetPVarString(playerid, "JailGuns", guns, sizeof(guns));
    else Arr_GunsWrite(playerid, guns, sizeof(guns));

    printf("[CARRY] saving %s(%d): guns \"%s\"", pName[playerid], playerid, guns);

    new w = GetPlayerWantedLevel(playerid);

    // Already in a cell, or wanted enough that the cell is where he belongs.
    new jail = 0;

    // Only a man already in a cell carries the sentence out and back in with
    // him. Being wanted is not being arrested: the police or SWAT have to have
    // taken you. Leaving with stars on you used to book you a cell on the way
    // back in, which is how a robber nobody had ever caught -- one bank job and
    // a reconnect -- found himself serving time.
    if(pJail[playerid] > 0) jail = pJail[playerid];

    new q[400];

    new Float:ar;

    GetPlayerArmour(playerid, ar);

    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE players SET cnr_wanted=%d, cnr_jail=%d, cnr_guns='%e', cnr_armour=%d, cnr_side=%d WHERE reg_id=%d",
        w, jail, guns, floatround(ar), Arr_Side(playerid), pRegID[playerid]);

    MySQL_updateQuery(q);
    return 1;
}

// Read back on the way in. Nothing here happens to a player who left with a
// clean record, which is most of them.
stock Arr_CarryLoad(playerid)
{
    if(pRegID[playerid] < 1) return 0;

    new q[160];

    format(q, sizeof(q), "SELECT cnr_wanted, cnr_jail, cnr_guns, cnr_armour, cnr_side FROM players WHERE reg_id=%d", pRegID[playerid]);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() < 1) return 0;

    new w = cache_get_field_content_int(0, "cnr_wanted");
    new jail = cache_get_field_content_int(0, "cnr_jail");
    new guns[200];

    cache_get_field_content(0, "cnr_guns", guns, g_SQL_handle, sizeof(guns));

    SetPVarInt(playerid, "CarryArmour", cache_get_field_content_int(0, "cnr_armour"));

    // Bought on one side, given back only on that side. The record below is
    // about the man and follows him whatever he joins as; the guns and the
    // vest are kit, and kit stays where it was paid for.
    new side = cache_get_field_content_int(0, "cnr_side");

    if(side != 0 && side != Arr_Side(playerid))
    {
        // The guns stay with him. Nothing is issued in this round -- every one
        // of them was bought with his own money -- so coming back on another
        // side is no reason to take them off him. The vest still belongs to
        // the side that handed it out.
        SetPVarInt(playerid, "CarryArmour", 0);

        // And the sentence. A robber who was arrested, left, and came back as
        // a policeman was being put straight into the cells -- the kit knew it
        // belonged to a side and the jail did not. A sentence is no more
        // transferable than a shotgun.
        jail = 0;
    }

    if(!w && !jail && guns[0] == EOS) return 0;

    SetPVarInt(playerid, "CarryWanted", w);
    SetPVarInt(playerid, "CarryJail", jail);
    SetPVarString(playerid, "CarryGuns", guns);

    // Cleared now rather than after it is applied: if the server falls over
    // between the two, better that he loses it than gets it twice.
    format(q, sizeof(q), "UPDATE players SET cnr_wanted=0, cnr_jail=0, cnr_guns='', cnr_armour=0, cnr_side=0 WHERE reg_id=%d", pRegID[playerid]);
    MySQL_updateQuery(q);
    return 1;
}

// Given back the first time he joins Cops and Robbers again.
stock Arr_CarryApply(playerid)
{
    // Belt to the braces above: a policeman is never put in his own cells,
    // however the record got there.
    if(GetPVarInt(playerid, "Cop") != 0) SetPVarInt(playerid, "CarryJail", 0);

    // Read it here rather than at login: this is the only moment it matters,
    // and it keeps the login path untouched.
    Arr_CarryLoad(playerid);

    // And the car he is owed comes back with him. One car a life, a life is
    // reset by a spawn, and walking back into the round is neither a spawn nor
    // a death -- so a man who left by /fr after calling his car came back
    // still owing it, and was told to wait for a respawn that never came.
    DeletePVar(playerid, "CarUsedThisLife");

    // A man who left with nothing on his record still left with his guns,
    // now that nothing is issued -- so the carry runs whenever there is
    // anything at all to give back.
    if(!GetPVarInt(playerid, "CarryWanted") && !GetPVarInt(playerid, "CarryJail")
        && !GetPVarInt(playerid, "CarryArmour"))
    {
        new check[200];

        GetPVarString(playerid, "CarryGuns", check, sizeof(check));

        if(check[0] == EOS) return 0;
    }

    new w = GetPVarInt(playerid, "CarryWanted");
    new jail = GetPVarInt(playerid, "CarryJail");
    new guns[200];

    GetPVarString(playerid, "CarryGuns", guns, sizeof(guns));

    printf("[CARRY] giving back to %s(%d): guns \"%s\", wanted %d, jail %d, armour %d",
        pName[playerid], playerid, guns, w, jail, GetPVarInt(playerid, "CarryArmour"));

    DeletePVar(playerid, "CarryWanted");
    DeletePVar(playerid, "CarryJail");
    DeletePVar(playerid, "CarryGuns");

    if(w > 0) SetPlayerWantedLevel(playerid, w);

    new ar = GetPVarInt(playerid, "CarryArmour");

    if(ar > 0) SetPlayerArmour(playerid, float(ar));

    DeletePVar(playerid, "CarryArmour");

    // The guns, as they were -- unless he is going straight back into a cell,
    // in which case they go to the property desk instead of into his hands.
    if(jail > 0) SetPVarString(playerid, "JailGuns", guns);
    else Arr_GunsGive(playerid, guns);

    if(jail > 0)
    {
        pJail[playerid] = jail;

        printf("[JAIL] %s(%d) got %d seconds -- carried back from a previous session",
            pName[playerid], playerid, jail);
        pJailTimer[playerid] = SetTimerEx("JailPlayer", 1500, false, "i", playerid);
    }
    return 1;
}
