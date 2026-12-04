// =============================================================================
//                        Telling the staff, and remembering
// =============================================================================
// Every detection that gets written from here on needs the same two things:
// somewhere to say what it saw, and somewhere for that to be looked up later.
// This is both, built before any of the detections, so none of them has to
// invent its own way of shouting.
//
// It says it as LastLee, in admin chat only. A player who is being watched
// should not know he is being watched -- the moment he does, he stops doing
// the thing that would have proved it.
//
// And it never accuses. "might be using" is the strongest thing a server-side
// check has any business saying: every one of these is a measurement that a
// human still has to look at. The alert exists to send somebody to /spec, not
// to replace him.

#define AC_MEMORY           10      // flags remembered per player
#define AC_QUIET            60      // seconds before the same flag repeats
#define AC_FILE             "anticheat.txt"

new acWhat[MAX_PLAYERS][AC_MEMORY][24];     // what it was
new acWhen[MAX_PLAYERS][AC_MEMORY];         // when, in server time
new acNote[MAX_PLAYERS][AC_MEMORY][48];     // the number that caused it
new acCount[MAX_PLAYERS];                   // how many are held
new acLast[MAX_PLAYERS][AC_MEMORY];         // when this kind was last said

// -----------------------------------------------------------------------------

stock Ac_Reset(playerid)
{
    acCount[playerid] = 0;

    for(new i = 0; i < AC_MEMORY; i++)
    {
        acWhat[playerid][i][0] = EOS;
        acNote[playerid][i][0] = EOS;
        acWhen[playerid][i] = 0;
        acLast[playerid][i] = 0;
    }
    return 1;
}

// Where in the ring this kind of flag lives, so repeats of the same thing are
// counted rather than filling the whole memory with one word.
stock Ac_SlotOf(playerid, const what[])
{
    for(new i = 0; i < acCount[playerid]; i++)
        if(!strcmp(acWhat[playerid][i], what, true)) return i;

    if(acCount[playerid] < AC_MEMORY) return acCount[playerid]++;

    // Full: the oldest goes.
    new oldest = 0;

    for(new i = 1; i < AC_MEMORY; i++)
        if(acWhen[playerid][i] < acWhen[playerid][oldest]) oldest = i;

    return oldest;
}

// -----------------------------------------------------------------------------
//                                the alert
// -----------------------------------------------------------------------------
// `what` is the name of the cheat as a person would say it -- "AimBot",
// "Rapid Fire". `note` is the measurement behind it, which is what somebody
// reading /check a day later actually needs.

stock Ac_Alert(playerid, const what[], const note[] = "")
{
    if(!IsPlayerConnected(playerid)) return 0;

    new slot = Ac_SlotOf(playerid, what), now = gettime();

    // Said once, then held for a minute. A cheat that trips a check trips it
    // forty times a second, and forty lines tell an admin nothing that one
    // line did not.
    new quiet = (now - acLast[playerid][slot] < AC_QUIET);

    format(acWhat[playerid][slot], 24, "%s", what);
    format(acNote[playerid][slot], 48, "%s", note);

    acWhen[playerid][slot] = now;

    // The file remembers everything, whether or not the chat was told.
    new File:f = fopen(AC_FILE, io_append), line[220], h, m, s;

    if(f)
    {
        gettime(h, m, s);

        format(line, sizeof(line), "[%02d:%02d:%02d] %s(%d) %s%s%s\r\n",
            h, m, s, pName[playerid], playerid, what,
            (note[0] != EOS) ? (" -- ") : (""), note);

        fwrite(f, line);
        fclose(f);
    }

    if(quiet) return 1;

    acLast[playerid][slot] = now;

    new t[160];

    // Two lines, because SA-MP will not show a chat message longer than 144
    // characters and the colour codes count towards it. The first version of
    // this was about 176 and the client dropped it silently -- the log had it
    // and nobody's screen did.
    // No name in front of it. This is the server reporting a measurement,
    // not the bot gossiping, and a name there made it read as the second one.
    format(t, sizeof(t), "{046875}[ADMIN CHAT] "WHITE_E"Player %s(%d) "GREY_E"might be using "RED_E"\"%s\"",
        pName[playerid], playerid, what);

    SendAdminMessage(COLOR_WHITE, t);

    format(t, sizeof(t), "{046875}[ADMIN CHAT] "WHITE_E"/spec "GREY_E"or "WHITE_E"/check %d "GREY_E"to see the player logs!", playerid);

    SendAdminMessage(COLOR_WHITE, t);

    format(t, sizeof(t), "4[AC]2 LastLee:1 %s(%d) might be using \"%s\" (%s)",
        pName[playerid], playerid, what, (note[0] != EOS) ? (note) : ("no detail"));

    IRC_GroupSay(ircGroup, IRC_aCHANNEL, t);

    printf("[ANTICHEAT] %s(%d) might be using \"%s\" %s", pName[playerid], playerid, what, note);
    return 1;
}

// -----------------------------------------------------------------------------
//                                  /check
// -----------------------------------------------------------------------------
// What a player has been flagged for this session, newest first, with the
// number behind each one. An empty list is an answer too: it is what an
// honest player looks like.

// Appended to the bottom of /check, which is the page an admin already opens.
// Returns the number of flags so the caller can say something when there are
// none -- an empty record is worth printing, not worth hiding.
stock Ac_Append(target, out[], size)
{
    new row[190];

    if(!IsPlayerConnected(target))
    {
        strcat(out, "\n"GREY_E"Not online, so there is no anticheat record to show.\n", size);
        return -1;
    }

    if(acCount[target] == 0)
    {
        strcat(out, "\n"GREY_E"Anticheat: nothing. Has not tripped a check since connecting.\n", size);
        return 0;
    }

    strcat(out, "\n"RED_E"Anticheat\n", size);

    new now = gettime();

    for(new i = 0; i < acCount[target]; i++)
    {
        format(row, sizeof(row), ""RED_E"%s "GREY_E"- %d min ago"WHITE_E" %s\n",
            acWhat[target][i], (now - acWhen[target][i]) / 60,
            isnull(acNote[target][i]) ? ("") : (acNote[target][i]));

        if(strlen(out) < size - 200) strcat(out, row, size);
    }

    strcat(out, ""GREY_E"Each line is a measurement, not a verdict. Watch with "WHITE_E"/spec"GREY_E".\n", size);
    return acCount[target];
}

// A staff member testing the wording without waiting for a cheat to turn up.
CMD:actest(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new what[24];

    if(sscanf(params, "s[24]", what)) format(what, sizeof(what), "AimBot");

    return Ac_Alert(playerid, what, "typed by hand, not measured");
}
