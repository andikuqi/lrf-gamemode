// =============================================================================
//                  Drowning the server from inside a player slot
// =============================================================================
// Pawn.RakNet lets the server count its own incoming traffic, which is the one
// kind of flood a gamemode can do anything about.
//
// It is worth being exact about what this is not. A DDoS arrives at the network
// card from machines that never joined the server: no player slot, no name, and
// PAWN is never asked about a single packet of it. Nothing written in here can
// touch that -- it has to be filtered before it reaches the server, which is
// the host's job and the reason anti-DDoS is a line on a hosting invoice.
//
// What this stops is somebody who is in the server, in a slot, sending far more
// than a client sends. The host cannot help with that one, because to the host
// he is a paying customer's player.
//
// The numbers are deliberately generous. A client on foot or in a car sends
// roughly thirty to fifty packets a second and a handful of RPCs; a laggy
// client or a busy frame can spike well above its average. Anything under these
// is left alone entirely -- the cost of a false positive here is a real player
// desynced, which is worse than a flood that gets through for one more second.

#define FLOOD_WINDOW        1000    // milliseconds counted as one window
// Raised after the first live run flagged the Founder at 301 packets while he
// was standing in the street. RakNet counts everything that arrives, including
// acknowledgements, and a busy client gets nearer three hundred than I thought.
// A false positive here costs a real player, so the ceiling sits well clear of
// anything a client does.
#define FLOOD_PACKETS       900     // packets in a window before it is a flood
#define FLOOD_RPCS          250     // RPCs in a window before it is a flood
#define FLOOD_STRIKES       3       // windows in a row before he is put off

new gFldOpened[MAX_PLAYERS];        // when this window started
new gFldPackets[MAX_PLAYERS];
new gFldRpcs[MAX_PLAYERS];
new gFldStrikes[MAX_PLAYERS];
new gFldShut[MAX_PLAYERS];          // true once this window has been closed

stock Fld_Reset(playerid)
{
    gFldOpened[playerid] = 0;
    gFldPackets[playerid] = 0;
    gFldRpcs[playerid] = 0;
    gFldStrikes[playerid] = 0;
    gFldShut[playerid] = 0;
    return 1;
}

// No connect or disconnect hook: y_hooks will not take a second one of either
// from another file in this build. It is not needed -- the window is cut by
// the clock, and a window that passes without a flood clears the strikes, so a
// new player in a reused slot is clean within a second of arriving.

// Counts one thing, and answers whether the server should still listen to it.
//
// `kind` is only for the wording of the alert. Returning 0 drops this packet;
// the connection stays open, so a client that stops flooding simply carries on
// and never knows it was throttled.
stock Fld_Count(playerid, bool:rpc)
{
    if(playerid < 0 || playerid >= MAX_PLAYERS) return 1;

    new now = GetTickCount();

    // A new window. Whatever the last one decided is forgotten except the
    // strike count, which is what makes three bad seconds different from one.
    if(now - gFldOpened[playerid] >= FLOOD_WINDOW)
    {
        if(!gFldShut[playerid]) gFldStrikes[playerid] = 0;

        gFldOpened[playerid] = now;
        gFldPackets[playerid] = 0;
        gFldRpcs[playerid] = 0;
        gFldShut[playerid] = 0;
    }

    if(rpc) gFldRpcs[playerid]++;
    else    gFldPackets[playerid]++;

    if(gFldPackets[playerid] <= FLOOD_PACKETS && gFldRpcs[playerid] <= FLOOD_RPCS)
        return 1;

    // Over. Everything else this second is dropped on the floor.
    if(gFldShut[playerid]) return 0;

    gFldShut[playerid] = 1;
    gFldStrikes[playerid]++;

    new note[48];

    format(note, sizeof(note), "%d packets, %d rpc in a second",
        gFldPackets[playerid], gFldRpcs[playerid]);

    // The anticheat says it the way it says everything else: a measurement in
    // admin chat, not an accusation, and written to the file either way.
    Ac_Alert(playerid, "Packet Flood", note);

    if(gFldStrikes[playerid] < FLOOD_STRIKES) return 0;

    // Three seconds of it. He is not playing, so the slot goes back.
    new m[144];

    format(m, sizeof(m), ""RED_E"* %s(%d) was kicked. "WHITE_E"Reason: flooding the server (%s)",
        pName[playerid], playerid, note);

    SendAdminMessage(COLOR_WHITE, m);

    printf("[FLOOD] kicked %s(%d) -- %s", pName[playerid], playerid, note);

    Fld_Reset(playerid);
    Kick(playerid);
    return 0;
}

public OnIncomingPacket(playerid, packetid, BitStream:bs)
{
    #pragma unused packetid
    #pragma unused bs

    return Fld_Count(playerid, false);
}

public OnIncomingRPC(playerid, rpcid, BitStream:bs)
{
    #pragma unused rpcid
    #pragma unused bs

    return Fld_Count(playerid, true);
}

// =============================================================================
//                            Who is tripping checks
// =============================================================================
// /check answers for one player. Nothing answered for all of them, so an admin
// coming on duty had to already suspect somebody before he could look anything
// up. This is the other way round: the server says who is worth looking at.
//
// An empty page is the normal page. It is also the one worth printing.

CMD:cheaters(playerid) return cmd_aclist(playerid);
CMD:aclist(playerid)
{
    // Senior Admin, which is what the admin tool says. A command the window
    // calls rank six and the server hands to rank one is a lie somewhere.
    if(pAdmin[playerid] < 6) return Error(playerid, "You are not authorized to use this command!");

    new out[1500], row[180], found = 0, now = gettime();

    // The header goes in first: PAWN cannot add two strings together.
    out = "Player\tLast flag\tWhen\tFlags\n";

    foreach(new i : Player)
    {
        if(acCount[i] == 0) continue;

        // The newest flag of his, and how many he has in all.
        new newest = 0;

        for(new k = 1; k < acCount[i]; k++)
            if(acWhen[i][k] > acWhen[i][newest]) newest = k;

        format(row, sizeof(row), ""WHITEP_E"%s(%d)\t"RED_E"%s\t"GREY_E"%d min\t"WHITE_E"%d\n",
            pName[i], i, acWhat[i][newest], (now - acWhen[i][newest]) / 60, acCount[i]);

        if(strlen(out) < sizeof(out) - 200) strcat(out, row);

        found++;
    }

    if(!found)
        return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"Anticheat",
            "\n"GREY_E"Nobody online has tripped a check this session.\n\nThis is what an honest server looks like.", "Close", "");

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
        ""ORANGE_E"server: "WHITE_E"Anticheat "GREY_E"- who has tripped something",
        out, "Close", "");
}
