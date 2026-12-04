// =============================================================================
//                       GROUP PANELS - browse, stats, members
// =============================================================================
// /groups lists every group with a member online, clicking one opens its
// stats, and from there the member table with roles and ranks.

#define GROUPLIST_DIALOG    8820
#define GROUPSTATS_DIALOG   8821

#define MAX_GROUPLIST       60

#define GROUP_NUMBER_BASE   110000

// Filled in by base_gzone.pwn, which is included after this file. It has to
// be a global: a forwarded function receives arrays by value, so anything it
// wrote into an out[] parameter would be lost on the way back.
new gZoneText[1500];
forward GroupZonesFill(groupid);

stock GroupNumberOf(groupid)
{
    return GROUP_NUMBER_BASE + groupid - 1;
}

new gListMap[MAX_PLAYERS][MAX_GROUPLIST];
new gListPicked[MAX_PLAYERS];

// The colour a group picked for itself, or white when it never set one.
stock GetGroupPlace(groupid)
{
    new gq[200], place = 1;

    format(gq, sizeof(gq),
        "SELECT COUNT(*)+1 AS n FROM `groups` WHERE gScore > (SELECT gScore FROM `groups` WHERE gID=%d)", groupid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) place = cache_get_field_content_int(0, "n");

    return place;
}

stock GetGroupColorFor(groupid)
{
    new gq[96], col = 0xFFFFFF;

    format(gq, sizeof(gq), "SELECT gColor FROM `groups` WHERE gID=%d", groupid);
    mysql_query(g_SQL_handle, gq, true);

    if(cache_num_rows() > 0)
    {
        col = cache_get_field_content_int(0, "gColor");
        if(col < 0 || col > 0xFFFFFF) col = (col >>> 8);
        col &= 0xFFFFFF;
        if(col == 0) col = 0xFFFFFF;
    }
    return col;
}

// The short form, for anywhere a full name would not fit. Falls back to the
// name when a group never set one.
stock GetGroupTagFor(groupid, out[], size)
{
    new gq[96];
    out[0] = EOS;

    format(gq, sizeof(gq), "SELECT gTag,gName FROM `groups` WHERE gID=%d", groupid);
    mysql_query(g_SQL_handle, gq, true);

    if(cache_num_rows() > 0)
    {
        cache_get_field_content(0, "gTag", out, g_SQL_handle, size);
        if(isnull(out)) cache_get_field_content(0, "gName", out, g_SQL_handle, size);
    }
    return 1;
}

stock GetGroupNameFor(groupid, out[], size)
{
    new gq[96];
    out[0] = EOS;

    format(gq, sizeof(gq), "SELECT gName FROM `groups` WHERE gID=%d", groupid);
    mysql_query(g_SQL_handle, gq, true);

    if(cache_num_rows() > 0) cache_get_field_content(0, "gName", out, g_SQL_handle, size);
    return 1;
}

stock CountGroupOnline(groupid)
{
    new n = 0;
    foreach(new ii : Player)
    {
        if(pGroupID[ii] == groupid) n++;
    }
    return n;
}

// -----------------------------------------------------------------------------
//                                  /groups
// -----------------------------------------------------------------------------
CMD:groups(playerid)
{
    new list[2400], entry[160], gname[512], shown = 0;
    new seen[MAX_GROUPLIST], seenc = 0;

    foreach(new ii : Player)
    {
        if(pGroupID[ii] < 1) continue;
        if(shown >= MAX_GROUPLIST) break;

        // One row per group, not per member.
        new bool:dupe = false;
        for(new k = 0; k < seenc; k++)
        {
            if(seen[k] == pGroupID[ii]) { dupe = true; break; }
        }
        if(dupe) continue;

        new idx = shown;

        seen[seenc++] = pGroupID[ii];
        gListMap[playerid][shown] = pGroupID[ii];
        shown++;

        GetGroupNameFor(pGroupID[ii], gname, sizeof(gname));
        format(entry, sizeof(entry), ""WHITE_E"%d\t{%06x}%s\t"WHITE_E"%d\n",
            idx, GetGroupColorFor(pGroupID[ii]), gname, CountGroupOnline(pGroupID[ii]));
        strcat(list, entry);
    }

    if(shown == 0)
        return SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY_E"There are no groups online!");

    format(entry, sizeof(entry), "{FFFFFF}ID\t{FFFFFF}Name\t{FFFFFF}Members Online");
    strins(list, entry, 0);
    strins(list, "\n", strlen(entry));

    ShowPlayerDialog(playerid, GROUPLIST_DIALOG, DIALOG_STYLE_TABLIST_HEADERS, ""WHITE_E"Online Groups", list, "Stats", "Cancel");
    return true;
}

// -----------------------------------------------------------------------------
//                              group stats page
// -----------------------------------------------------------------------------
stock ShowGroupStats(playerid, groupid)
{
    new s[3600], title[80], gname[512], gtag[128], gq[128];
    new gscore = 0, gmembers = 0, gvip = 0;

    format(gq, sizeof(gq), "SELECT gName,gTag,gScore FROM `groups` WHERE gID=%d", groupid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() == 0) return Error(playerid, "That group no longer exists!");

    cache_get_field_content(0, "gName", gname, g_SQL_handle, sizeof(gname));
    cache_get_field_content(0, "gTag", gtag, g_SQL_handle, sizeof(gtag));
    gscore = cache_get_field_content_int(0, "gScore");

    format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM players WHERE group_id=%d", groupid);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) gmembers = cache_get_field_content_int(0, "n");

    // The group's VIP bonus follows its highest tier online.
    foreach(new ii : Player)
    {
        if(pGroupID[ii] != groupid) continue;
        if(pPremium[ii] > gvip) gvip = pPremium[ii];
    }

    format(title, sizeof(title), ""ORANGE_E"server: {%06x}%s", GetGroupColorFor(groupid), gname);

    strcat(s, "{00FF00}General\n");
    // The real row in the groups table -- what /ogroups shows and what the
    // score commands ask for. The old display number was derived and led
    // nowhere.
    format(gq, sizeof(gq), ""WHITE_E"Group ID: {00FF00}%d\n", groupid);
    strcat(s, gq);
    format(gq, sizeof(gq), ""WHITE_E"Group Rank: {00FF00}%d\n", GetGroupPlace(groupid));
    strcat(s, gq);
    format(gq, sizeof(gq), ""WHITE_E"Score: {00FF00}%s\n", ToCurrency(gscore));
    strcat(s, gq);
    format(gq, sizeof(gq), ""WHITE_E"Tag: {00FF00}%s\n", gtag);
    strcat(s, gq);



    GroupZonesFill(groupid);
    strcat(s, "\n{00FF00}Zones:\n");
    strcat(s, gZoneText);

    strcat(s, "\n"YELLOW_E"Members Online:\n\n");
    strcat(s, AppendGroupOnline(groupid));

    gListPicked[playerid] = groupid;
    ShowPlayerDialog(playerid, GROUPSTATS_DIALOG, DIALOG_STYLE_MSGBOX, title, s, "Back", "Close");
    return 1;
}

// Whoever is on right now, best rank first, each with the title their leader
// gave them. The hierarchy is not shown here -- that is what /grole is for.
stock AppendGroupOnline(groupid)
{
    new out[1200], row[200], gq[256];
    new pname[32], prank[48], regid, shown = 0;

    out[0] = EOS;

    format(gq, sizeof(gq),
        "SELECT reg_id,group_role FROM players WHERE group_id=%d ORDER BY group_rank DESC, name ASC LIMIT 60", groupid);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows; i++)
    {
        regid = cache_get_field_content_int(i, "reg_id");
        cache_get_field_content(i, "group_role", prank, g_SQL_handle, sizeof(prank));

        new onlineid = -1;
        foreach(new ii : Player)
        {
            if(pRegID[ii] == regid) { onlineid = ii; break; }
        }
        if(onlineid == -1) continue;

        format(pname, sizeof(pname), "%s", pName[onlineid]);

        new pcol = pColor[onlineid];
        if(pcol < 0 || pcol > 0xFFFFFF) pcol = (pcol >>> 8);
        pcol &= 0xFFFFFF;
        if(pcol == 0) pcol = 0xF6F6F6;

        if(isnull(prank)) format(prank, sizeof(prank), ""GREY_E"-");
        else ParseColorTags(prank, sizeof(prank));

        shown++;
        format(row, sizeof(row), ""WHITE_E"%d - {%06x}%s"WHITE_E"(%d) - %s\n", shown, pcol, pname, onlineid, prank);
        if(strlen(out) < 1000) strcat(out, row);
    }

    if(shown == 0) strcat(out, ""GREY_E"nobody\n");
    return out;
}

static const gRoleNoGroup[]   = "You are not in a group!";

// Roles and ranks are handed out from /gpanel now, not typed into chat, and
// they are created in the panels /gcrole and /gcrank open.

stock GroupErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

stock CanManageGroup(playerid)
{
    if(pGroupID[playerid] < 1) return 0;
    return (pGroupRank[playerid] >= 5);
}

CMD:mygroup(playerid)
{
    if(pGroupID[playerid] < 1) return GroupErr(playerid, gRoleNoGroup);
    return ShowGroupStats(playerid, pGroupID[playerid]);
}

CMD:groles(playerid) return cmd_grole(playerid);
CMD:grole(playerid)
{
    if(pGroupID[playerid] < 1) return GroupErr(playerid, gRoleNoGroup);

    new s[600], row[80], rname[26];
    for(new r = 6; r >= 1; r--)
    {
        format(rname, sizeof(rname), "%s", GetGroupRank(pGroupID[playerid], r));
        ParseColorTags(rname, sizeof(rname));
        format(row, sizeof(row), ""WHITE_E"%d\t"RED_E"%s\n", r, rname);
        strcat(s, row);
    }

    ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"Group Roles", s, "Close", "");
    return 1;
}
