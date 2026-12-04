// =============================================================================
//                    Taking score off a group, and giving it
// =============================================================================
// A group that cheated its way up a zone war has to be brought back down, and
// until now that meant editing the database by hand. These are the two commands
// that do it, and the two that do it to a group nobody in is online.
//
// Everything is asked for a step at a time -- the group, the amount, the reason
// -- because a single command line with three arguments is how somebody takes a
// million points off the wrong group at two in the morning. Three panels are
// slower and that is the point.
//
// Who may use them:
//
//   /gscubscore    Senior Admin and above       online groups, by list number
//   /gaddscore    Lead Admin and above         online groups, by list number
//   /ogroups      Lead Admin and above         every group there has ever been
//   /ogscubscore   Lead Admin and above         offline groups, by real group id
//   /ogaddscore   Lead Admin and above         offline groups, by real group id
//
// Taking away needs a lower rank than giving, on purpose: an unfair punishment
// is argued about and reversed, an unfair reward quietly stands.

#define GSC_SUB_LEVEL        6       // Senior Admin
#define GSC_ADD_LEVEL        7       // Lead Admin
#define GSC_OFFLINE_LEVEL    7       // Lead Admin, for anything touching offline groups

#define GSC_MAX_AMOUNT       50000000

#define GSCD_GROUP           4740    // which group
#define GSCD_AMOUNT          4741    // how much
#define GSCD_REASON          4742    // and why
#define GSCD_OGROUPS         4743    // the offline browser

#define GSC_PER_PAGE         30      // rows in one page of /ogroups

// What the man doing it is part-way through, kept between the three panels.
// Mode is 1 subtract, 2 add; offline is 1 when the id typed is a real group id
// rather than a line number from /groups.
new gscMode[MAX_PLAYERS];
new gscOffline[MAX_PLAYERS];
new gscGroup[MAX_PLAYERS];
new gscAmount[MAX_PLAYERS];

// -----------------------------------------------------------------------------

// PAWN cannot hand a literal back from a function, so the word is written
// into the caller's buffer instead.
stock Gsc_Word(playerid, out[], len)
{
    if(gscMode[playerid] == 1) format(out, len, "subscored");
    else format(out, len, "scored");
    return 1;
}

stock Gsc_AskGroup(playerid)
{
    new title[80], body[300];

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s a group",
        (gscMode[playerid] == 1) ? ("Subscore") : ("Score"));

    if(gscOffline[playerid])
        format(body, sizeof(body), ""WHITE_E"Type the group's own ID.\n\n"GREY_E"That is the five figure number beside the name in "WHITE_E"/ogroups"GREY_E", not the line number from "WHITE_E"/groups"GREY_E".");
    else
        format(body, sizeof(body), ""WHITE_E"Type the group's line number.\n\n"GREY_E"That is the number in the first column of "WHITE_E"/groups"GREY_E", which lists the groups with somebody online.");

    return ShowPlayerDialog(playerid, GSCD_GROUP, DIALOG_STYLE_INPUT, title, body, "Next", "Cancel");
}

stock Gsc_AskAmount(playerid)
{
    new title[80], body[260], gname[512];

    GetGroupNameFor(gscGroup[playerid], gname, sizeof(gname));

    // No name means no such group. Better to say so here than to run an UPDATE
    // that quietly matches no rows and looks like it worked.
    if(isnull(gname))
    {
        gscMode[playerid] = 0;
        return Error(playerid, "There is no group with that ID. Check it in /ogroups.");
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s", gname);

    format(body, sizeof(body), ""WHITE_E"How much score?\n\n"GREY_E"A plain number, no commas. Up to "WHITE_E"%d"GREY_E".", GSC_MAX_AMOUNT);

    return ShowPlayerDialog(playerid, GSCD_AMOUNT, DIALOG_STYLE_INPUT, title, body, "Next", "Cancel");
}

stock Gsc_AskReason(playerid)
{
    new title[80], body[300], gname[512];

    GetGroupNameFor(gscGroup[playerid], gname, sizeof(gname));

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s", gname);

    format(body, sizeof(body), ""WHITE_E"Why?\n\n"GREY_E"The group reads this word for word, so write it for them and not for the log.");

    return ShowPlayerDialog(playerid, GSCD_REASON, DIALOG_STYLE_INPUT, title, body, "Do it", "Cancel");
}

// -----------------------------------------------------------------------------
//                                carrying it out
// -----------------------------------------------------------------------------

stock Gsc_Apply(playerid, const reason[])
{
    new gid = gscGroup[playerid], amount = gscAmount[playerid];
    new gname[512], q[220], t[300], word[12];

    Gsc_Word(playerid, word, sizeof(word));

    GetGroupNameFor(gid, gname, sizeof(gname));

    // The database is the record; the panels are only how it was asked for.
    mysql_format(g_SQL_handle, q, sizeof(q),
        "UPDATE `groups` SET gScore = GREATEST(0, gScore %s %d) WHERE gID = %d",
        (gscMode[playerid] == 1) ? ("-") : ("+"), amount, gid);

    MySQL_updateQuery(q);

    // Everybody in that group is told, whether they were the one who cheated
    // or not -- a group punishment that only some of them hear about turns
    // into a rumour.
    format(t, sizeof(t), ""WHITE_E"Your group got %s%s "YELLOW_E"%s "WHITE_E"score\n\n"GREY_E"Reason: "WHITE_E"%s\n"GREY_E"Admin: "WHITE_E"%s(%d)",
        word, (gscMode[playerid] == 1) ? (":") : (" with"),
        ToCurrency(amount), reason, pName[playerid], playerid);

    new told = 0;

    foreach(new i : Player)
    {
        if(pGroupID[i] != gid) continue;

        ShowPlayerDialog(i, NO_DIALOG, DIALOG_STYLE_MSGBOX,
            ""RED_E"Admin Message", t, "OK", "");

        told++;
    }

    // And the server hears it, the way it hears a ban.
    format(t, sizeof(t), ""RED_E"STAFF: "ADMINACTION_E"%s(%d) has %s group \"%s\""ADMINACTION_E" with %s (Reason: %s)",
        pName[playerid], playerid, word, gname, ToCurrency(amount), reason);

    SendClientMessageToAll(COLOR_GREY, t);

    format(t, sizeof(t), "4STAFF:3 %s(%d) has %s group \"%s\" with %s (Reason: %s)",
        pName[playerid], playerid, word, gname, ToCurrency(amount), reason);

    IRC_GroupSay(ircGroup, IRC_CHANNEL, t), IRC_GroupSay(ircGroup, IRC_aCHANNEL, t);

    printf("[GSCORE] %s(%d) %s group %d (%s) by %d -- %s",
        pName[playerid], playerid, word, gid, gname, amount, reason);

    format(t, sizeof(t), ""RED_E"Server: "WHITE_E"Done. "GREY_E"%d member%s of that group %s online to hear it.",
        told, (told == 1) ? ("") : ("s"), (told == 1) ? ("was") : ("were"));

    SendClientMessage(playerid, COLOR_GREY, t);

    gscMode[playerid] = 0;
    return 1;
}

// -----------------------------------------------------------------------------
//                              the four commands
// -----------------------------------------------------------------------------

CMD:gsubscore(playerid)
{
    if(pAdmin[playerid] < GSC_SUB_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    gscMode[playerid] = 1;
    gscOffline[playerid] = 0;

    return Gsc_AskGroup(playerid);
}

CMD:gaddscore(playerid)
{
    if(pAdmin[playerid] < GSC_ADD_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    gscMode[playerid] = 2;
    gscOffline[playerid] = 0;

    return Gsc_AskGroup(playerid);
}

CMD:ogsubscore(playerid)
{
    if(pAdmin[playerid] < GSC_OFFLINE_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    gscMode[playerid] = 1;
    gscOffline[playerid] = 1;

    return Gsc_AskGroup(playerid);
}

CMD:ogaddscore(playerid)
{
    if(pAdmin[playerid] < GSC_OFFLINE_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    gscMode[playerid] = 2;
    gscOffline[playerid] = 1;

    return Gsc_AskGroup(playerid);
}

// -----------------------------------------------------------------------------
//                        every group there has ever been
// -----------------------------------------------------------------------------
// /groups only knows the ones with somebody online. This one reads the table,
// so a group that has not been seen in a year is still reachable.

CMD:ogroups(playerid, params[])
{
    if(pAdmin[playerid] < GSC_OFFLINE_LEVEL) return Error(playerid, "You are not authorized to use this command!");

    new page;

    if(sscanf(params, "D(1)", page)) page = 1;
    if(page < 1) page = 1;

    SetPVarInt(playerid, "OgPage", page);

    new q[190];

    format(q, sizeof(q),
        "SELECT gID, gName, gScore, gColor FROM `groups` ORDER BY gScore DESC LIMIT %d OFFSET %d",
        GSC_PER_PAGE, (page - 1) * GSC_PER_PAGE);

    mysql_tquery(g_SQL_handle, q, "Gsc_ShowOffline", "i", playerid);
    return 1;
}

forward Gsc_ShowOffline(playerid);
public Gsc_ShowOffline(playerid)
{
    new rows = cache_num_rows(), page = GetPVarInt(playerid, "OgPage");

    if(!rows)
    {
        if(page > 1) return Error(playerid, "That is past the last page.");

        return Error(playerid, "There are no groups at all yet.");
    }

    new s[3600], row[200], title[80];

    strcat(s, ""GREY_E"Group name  |  ID  |  Score\n\n");

    for(new i = 0; i < rows; i++)
    {
        new gname[512], gid, colour, score;

        gid = cache_get_field_content_int(i, "gID");
        score = cache_get_field_content_int(i, "gScore");
        colour = cache_get_field_content_int(i, "gColor");

        if(colour < 0 || colour > 0xFFFFFF) colour = (colour >>> 8);

        colour &= 0xFFFFFF;

        if(colour == 0) colour = 0xFFFFFF;

        cache_get_field_content(i, "gName", gname, g_SQL_handle, sizeof(gname));

        // Nothing here is picked from -- the numbers are read and typed into
        // /ogscubscore, which is why the id is the column that stands out.
        format(row, sizeof(row), "{%06x}%s  "GREY_E"|  "WHITE_E"%d  "GREY_E"|  %s\n",
            colour, gname, gid, ToCurrency(score));

        strcat(s, row);
    }

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"All Groups "GREY_E"(page %d)", page);

    return ShowPlayerDialog(playerid, GSCD_OGROUPS, DIALOG_STYLE_MSGBOX,
        title, s, ">>", "Cancel");
}

// -----------------------------------------------------------------------------
//                              the panels answer
// -----------------------------------------------------------------------------

stock Gsc_OnDialog(playerid, dialogid, response, listitem, inputtext[])
{
    #pragma unused listitem

    if(dialogid == GSCD_OGROUPS)
    {
        // The right-hand button cancels; the left one turns the page.
        if(!response) return 1;

        new page[8];

        format(page, sizeof(page), "%d", GetPVarInt(playerid, "OgPage") + 1);

        cmd_ogroups(playerid, page);
        return 1;
    }

    if(dialogid == GSCD_GROUP)
    {
        if(!response) { gscMode[playerid] = 0; return 1; }

        new n = strval(inputtext);

        if(!IsNumeric(inputtext) || n < 0)
            return Gsc_AskGroup(playerid);

        if(gscOffline[playerid])
        {
            gscGroup[playerid] = n;
        }
        else
        {
            // A line number from /groups, which each player holds his own
            // copy of -- so it only means anything to the man who typed it.
            if(n >= MAX_GROUPLIST) return Gsc_AskGroup(playerid);

            gscGroup[playerid] = gListMap[playerid][n];

            if(gscGroup[playerid] < 1)
            {
                Error(playerid, "No group sits on that line. Open /groups and read the number again.");
                gscMode[playerid] = 0;
                return 1;
            }
        }

        return Gsc_AskAmount(playerid);
    }

    if(dialogid == GSCD_AMOUNT)
    {
        if(!response) { gscMode[playerid] = 0; return 1; }

        new n = strval(inputtext);

        if(!IsNumeric(inputtext) || n < 1 || n > GSC_MAX_AMOUNT)
            return Gsc_AskAmount(playerid);

        gscAmount[playerid] = n;

        return Gsc_AskReason(playerid);
    }

    if(dialogid == GSCD_REASON)
    {
        if(!response) { gscMode[playerid] = 0; return 1; }

        if(strlen(inputtext) < 3) return Gsc_AskReason(playerid);

        return Gsc_Apply(playerid, inputtext);
    }

    return 0;
}
