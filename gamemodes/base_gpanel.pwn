// =============================================================================
//                     /gpanel  -  group member management
// =============================================================================
// One place to run a group from: the member table, and from a member row the
// role, the rank and the boot. Roles and ranks are made in their own panels
// rather than typed into chat.
//
// Role  = the six level hierarchy, stored as rank_1..rank_6 on the group and
//         as players.group_rank on the member. This is what grants power.
// Rank  = a title the leadership invents, kept in the group_ranks table and
//         stored per member in players.group_role.

#define GP_LIST             8850    // the member table
#define GP_PLAYER           8851    // what to do with one member
#define GP_ROLE             8852    // pick a role
#define GP_RANK             8853    // pick a rank
#define GP_KICK             8854    // reason for the boot
#define GP_CROLE            8855    // pick which role level to rename
#define GP_CROLE2           8856    // ...and its new name
#define GP_CRANK            8857    // create a rank
#define GP_GIVE             8858    // hand the group over
#define GP_RANKEDIT         8859    // pick a rank to change
#define GP_RANKWHAT         8860    // ...rename it or drop it
#define GP_RANKNAME         8861    // ...its new name

#define GP_PER_PAGE         30
#define GP_MAX_RANKS        40

#define GP_MIN_ROLE         5       // Leader and Owner only
#define GP_ROLE_OWNER       6
#define GP_ROLE_LEADER      5

#define IVORY_E             "{FFFFF0}"

new pGPPage[MAX_PLAYERS];
new pGPRowReg[MAX_PLAYERS][GP_PER_PAGE];
new pGPRows[MAX_PLAYERS];
new pGPTarget[MAX_PLAYERS];                     // reg_id of the chosen member
new pGPTargetName[MAX_PLAYERS][MAX_PLAYER_NAME];
new pGPRankId[MAX_PLAYERS][GP_MAX_RANKS];       // rank ids on the last rank list
new pGPRankRows[MAX_PLAYERS];
new pGPLevel[MAX_PLAYERS];                      // role level being renamed

stock GPErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

// The in-game id of the member being worked on, or -1 when they are offline.
stock GPTargetId(playerid)
{
    foreach(new ii : Player)
    {
        if(pRegID[ii] == pGPTarget[playerid]) return ii;
    }
    return -1;
}

// True when that title is the one the group's Owner is wearing.
stock bool:GPIsOwnerRank(groupid, const name[])
{
    new gq[200], owned[48];

    format(gq, sizeof(gq), "SELECT group_role FROM players WHERE group_id=%d AND group_rank=%d LIMIT 1",
        groupid, GP_ROLE_OWNER);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() == 0) return false;

    cache_get_field_content(0, "group_role", owned, g_SQL_handle, sizeof(owned));
    if(isnull(owned)) return false;
    return (strcmp(owned, name, true) == 0);
}

stock GPCanManage(playerid)
{
    if(pGroupID[playerid] < 1) return 0;
    return (pGroupRank[playerid] >= GP_MIN_ROLE);
}

// The slot a group holds in the /groups list right now. It is not stored
// anywhere -- it is simply the order the online groups come out in, so it
// shifts when a group empties out and somebody logs back in later.
stock GetGroupSlot(groupid)
{
    new seen[64], seenc = 0;

    foreach(new ii : Player)
    {
        if(pGroupID[ii] < 1) continue;

        new bool:dupe = false;
        for(new k = 0; k < seenc; k++)
        {
            if(seen[k] == pGroupID[ii]) { dupe = true; break; }
        }
        if(dupe) continue;

        if(pGroupID[ii] == groupid) return seenc;
        if(seenc < sizeof(seen)) seen[seenc++] = pGroupID[ii];
    }
    return -1;
}

// Talk is the group shade, anything that happened to a member is red.
stock GroupSay(groupid, const message[], bool:action)
{
    new line[240], body[200], slot = GetGroupSlot(groupid);

    format(body, sizeof(body), "%s", message);
    StripColorTags(body, sizeof(body));

    if(action) format(line, sizeof(line), ""RED_E"(GROUP) [%d] %s", slot, body);
    else format(line, sizeof(line), "{F2AA4B}(GROUP) [%d] %s", slot, body);

    foreach(new ii : Player)
    {
        if(pGroupID[ii] == groupid) SendClientMessage(ii, -1, line);
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                              the member table
// -----------------------------------------------------------------------------
new pGPRankN[MAX_PLAYERS];                  // how many rows the list showed
new pGPRankAt[MAX_PLAYERS];                 // the one being changed

stock ShowGPanel(playerid, page)
{
    new s[3600], row[220], gq[300], title[100], gname[512];
    new pname[32], prank[48], pcol, prole, plast, regid;

    if(pGroupID[playerid] < 1) return GPErr(playerid, "You are not in a group!");

    new total = 0;
    format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM players WHERE group_id=%d", pGroupID[playerid]);
    mysql_query(g_SQL_handle, gq, true);
    if(cache_num_rows() > 0) total = cache_get_field_content_int(0, "n");

    new pages = (total + GP_PER_PAGE - 1) / GP_PER_PAGE;
    if(pages < 1) pages = 1;
    if(page < 0) page = pages - 1;
    if(page >= pages) page = 0;
    pGPPage[playerid] = page;

    // The six role names come first: looking one up inside the member loop
    // would run a query and wipe the cache the loop is reading from.
    new rolename[7][26];
    for(new r = 1; r <= 6; r++) format(rolename[r], 26, "%s", GetGroupRank(pGroupID[playerid], r));

    GetGroupNameFor(pGroupID[playerid], gname, sizeof(gname));
    format(title, sizeof(title), "{%06x}%s "GREY_E"(page %d/%d)", GetGroupColorFor(pGroupID[playerid]), gname, page + 1, pages);

    strcat(s, ""GREY_E"ID\tPlayer\tRank\tRole\tStatus\n");

    format(gq, sizeof(gq),
        "SELECT reg_id,name,color,group_rank,group_role,last_seen FROM players WHERE group_id=%d ORDER BY group_rank DESC, name ASC LIMIT %d OFFSET %d",
        pGroupID[playerid], GP_PER_PAGE, page * GP_PER_PAGE);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();
    pGPRows[playerid] = rows;

    for(new i = 0; i < rows; i++)
    {
        regid = cache_get_field_content_int(i, "reg_id");
        cache_get_field_content(i, "name", pname, g_SQL_handle, sizeof(pname));
        cache_get_field_content(i, "group_role", prank, g_SQL_handle, sizeof(prank));
        pcol = cache_get_field_content_int(i, "color");
        prole = cache_get_field_content_int(i, "group_rank");
        plast = cache_get_field_content_int(i, "last_seen");

        pGPRowReg[playerid][i] = regid;

        if(pcol < 0 || pcol > 0xFFFFFF) pcol = (pcol >>> 8);
        pcol &= 0xFFFFFF;
        if(pcol == 0) pcol = 0xF6F6F6;

        if(isnull(prank)) format(prank, sizeof(prank), ""GREY_E"-");
        else ParseColorTags(prank, sizeof(prank));

        new rname[26];
        if(prole >= 1 && prole <= 6) format(rname, sizeof(rname), "%s", rolename[prole]);
        else format(rname, sizeof(rname), "-");
        ParseColorTags(rname, sizeof(rname));

        new onlineid = -1;
        foreach(new ii : Player)
        {
            if(pRegID[ii] == regid) { onlineid = ii; break; }
        }

        new status[40], who[48];

        if(onlineid != -1)
        {
            format(status, sizeof(status), "{00FF00}Active "WHITE_E"(now)");
            format(who, sizeof(who), "{%06x}%s"WHITE_E"(%d)", pcol, pname, onlineid);
        }
        else
        {
            format(who, sizeof(who), "{%06x}%s", pcol, pname);

            if(plast == 0) format(status, sizeof(status), ""GREY_E"(never)");
            else
            {
                new ago = (gettime() - plast) / 3600;
                if(ago < 1) format(status, sizeof(status), ""GREY_E"(under an hour ago)");
                else if(ago < 24) format(status, sizeof(status), ""GREY_E"(%d hour%s ago)", ago, (ago == 1) ? ("") : ("s"));
                else format(status, sizeof(status), ""GREY_E"(%d day%s ago)", ago / 24, (ago / 24 == 1) ? ("") : ("s"));
            }
        }

        format(row, sizeof(row), ""WHITE_E"%d.\t%s\t%s\t"RED_E"%s\t%s\n",
            (page * GP_PER_PAGE) + i + 1, who, prank, rname, status);
        strcat(s, row);
    }

    if(rows == 0) strcat(s, ""GREY_E"-\t-\t-\t-\t-\n");

    // The right hand button pages forward while there is somewhere to go, and
    // is the way out once there is not.
    if(pages > 1) ShowPlayerDialog(playerid, GP_LIST, DIALOG_STYLE_TABLIST_HEADERS, title, s, "Cancel", ">>");
    else ShowPlayerDialog(playerid, GP_LIST, DIALOG_STYLE_TABLIST_HEADERS, title, s, "Cancel", "");
    return 1;
}

CMD:gpanel(playerid) return ShowGPanel(playerid, 0);
CMD:gmanage(playerid) return ShowGPanel(playerid, 0);

// -----------------------------------------------------------------------------
//                              one member
// -----------------------------------------------------------------------------
stock ShowGPPlayer(playerid)
{
    new s[300], title[80];

    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s", pGPTargetName[playerid]);

    strcat(s, ""YELLOW_E"Change Rank\n");
    strcat(s, ""YELLOW_E"Change Role\n");
    strcat(s, ""RED_E"Kick Player\n");

    // Only the Owner has a group to give, and only to somebody else.
    if(pGroupRank[playerid] >= GP_ROLE_OWNER && pGPTarget[playerid] != pRegID[playerid])
        strcat(s, ""LG_E"Make Owner\n");

    ShowPlayerDialog(playerid, GP_PLAYER, DIALOG_STYLE_LIST, title, s, "Cancel", ">>");
    return 1;
}

stock ShowGPRoles(playerid)
{
    new s[600], row[80], rname[26];

    for(new r = 6; r >= 1; r--)
    {
        format(rname, sizeof(rname), "%s", GetGroupRank(pGroupID[playerid], r));
        ParseColorTags(rname, sizeof(rname));
        format(row, sizeof(row), ""WHITE_E"%d - "RED_E"%s\n", r, rname);
        strcat(s, row);
    }

    ShowPlayerDialog(playerid, GP_ROLE, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Change Role", s, "OK", "EXIT");
    return 1;
}

stock ShowGPRanks(playerid)
{
    new s[2000], row[80], gq[128], name[48];

    pGPRankRows[playerid] = 0;

    format(gq, sizeof(gq), "SELECT rank_id,name FROM group_ranks WHERE group_id=%d ORDER BY rank_id ASC LIMIT %d",
        pGroupID[playerid], GP_MAX_RANKS);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows; i++)
    {
        pGPRankId[playerid][i] = cache_get_field_content_int(i, "rank_id");
        cache_get_field_content(i, "name", name, g_SQL_handle, sizeof(name));
        ParseColorTags(name, sizeof(name));

        format(row, sizeof(row), "%s\n", name);
        strcat(s, row);
    }
    pGPRankRows[playerid] = rows;

    // The last entry always clears the title rather than setting one.
    strcat(s, ""GREY_E"(no rank)\n");

    ShowPlayerDialog(playerid, GP_RANK, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Change Rank", s, "OK", "EXIT");
    return 1;
}

// -----------------------------------------------------------------------------
//                          making roles and ranks
// -----------------------------------------------------------------------------
// The six roles are fixed. What a group calls its own people goes in the ranks,
// which is what /granks is for.
CMD:gcrole(playerid)
{
    return GPErr(playerid, "The six roles are set by the server and cannot be renamed. Use /granks for your own names.");
}

CMD:gcrank(playerid)
{
    if(!GPCanManage(playerid)) return GPErr(playerid, "Only the Leader or the Owner can do that!");

    new s[300];
    strcat(s, ""WHITE_E"Type the name of the new rank.\n\n");
    strcat(s, ""GREY_E"Colours work here: "WHITE_E"<red>Enforcer "GREY_E"or "WHITE_E"<#00FF00>Veteran\n");

    ShowPlayerDialog(playerid, GP_CRANK, DIALOG_STYLE_INPUT, ""ORANGE_E"server: "WHITE_E"Create a group rank",
        s, "Save", "Exit");
    return 1;
}

// -----------------------------------------------------------------------------
//                              dialog plumbing
// -----------------------------------------------------------------------------
stock GPanel_OnDialog(playerid, dialogid, response, listitem, inputtext[])
{
    new gq[300], line[200], gname[512];

    if(dialogid == GP_LIST)
    {
        if(!response)
        {
            // ">>" only exists when there is a next page to go to.
            if(pGPRows[playerid] >= GP_PER_PAGE || pGPPage[playerid] > 0)
                return ShowGPanel(playerid, pGPPage[playerid] + 1);
            return 1;
        }

        if(listitem < 0 || listitem >= pGPRows[playerid]) return 1;
        if(!GPCanManage(playerid)) return GPErr(playerid, "Only the Leader or the Owner can manage members!");

        pGPTarget[playerid] = pGPRowReg[playerid][listitem];

        format(gq, sizeof(gq), "SELECT name FROM players WHERE reg_id=%d", pGPTarget[playerid]);
        mysql_query(g_SQL_handle, gq, true);
        if(cache_num_rows() == 0) return GPErr(playerid, "That account no longer exists!");
        cache_get_field_content(0, "name", pGPTargetName[playerid], g_SQL_handle, MAX_PLAYER_NAME);

        return ShowGPPlayer(playerid);
    }

    if(dialogid == GP_PLAYER)
    {
        if(!response) return 1;

        switch(listitem)
        {
            case 0: return ShowGPRanks(playerid);
            case 1: return ShowGPRoles(playerid);
            case 2:
            {
                new s[300];
                strcat(s, ""WHITE_E"Type a short reason for kicking this player.\n");
                ShowPlayerDialog(playerid, GP_KICK, DIALOG_STYLE_INPUT, ""ORANGE_E"server: "RED_E"Kick Player",
                    s, "OK", "EXIT");
                return 1;
            }
            case 3:
            {
                if(pGroupRank[playerid] < GP_ROLE_OWNER) return 1;
                if(pGPTarget[playerid] == pRegID[playerid]) return 1;

                new s[400];
                format(s, sizeof(s), ""WHITE_E"Hand the group to "YELLOW_E"%s"WHITE_E"?\n\n"GREY_E"They become the Owner and you become the Leader. There is no way to take it back yourself.", pGPTargetName[playerid]);

                ShowPlayerDialog(playerid, GP_GIVE, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "RED_E"Transfer Owner",
                    s, "Hand it over", "Cancel");
                return 1;
            }
        }
        return 1;
    }

    if(dialogid == GP_GIVE)
    {
        if(!response) return ShowGPanel(playerid, pGPPage[playerid]);

        if(pGroupRank[playerid] < GP_ROLE_OWNER) return GPErr(playerid, "Only the Owner can do that!");
        if(pGPTarget[playerid] == pRegID[playerid]) return 1;

        // Both writes, in order, so the group is never left with two Owners
        // nor with none.
        format(gq, sizeof(gq), "UPDATE players SET group_rank=%d WHERE reg_id=%d", GP_ROLE_OWNER, pGPTarget[playerid]);
        mysql_query(g_SQL_handle, gq, false);

        format(gq, sizeof(gq), "UPDATE players SET group_rank=%d WHERE reg_id=%d", GP_ROLE_LEADER, pRegID[playerid]);
        mysql_query(g_SQL_handle, gq, false);

        foreach(new ii : Player)
        {
            if(pRegID[ii] == pGPTarget[playerid]) pGroupRank[ii] = GP_ROLE_OWNER;
        }
        pGroupRank[playerid] = GP_ROLE_LEADER;

        new tid = GPTargetId(playerid), who[48];
        if(tid != -1) format(who, sizeof(who), "%s(%d)", pGPTargetName[playerid], tid);
        else format(who, sizeof(who), "%s", pGPTargetName[playerid]);

        format(line, sizeof(line), "%s(%d) handed the group to %s", pName[playerid], playerid, who);
        GroupSay(pGroupID[playerid], line, true);

        if(tid != -1) GameTextForPlayer(tid, "~g~THE GROUP IS YOURS", 5000, 3);
        GameTextForPlayer(playerid, "~y~GROUP HANDED OVER", 4000, 3);

        return ShowGPanel(playerid, pGPPage[playerid]);
    }

    if(dialogid == GP_ROLE)
    {
        if(!response) return ShowGPanel(playerid, pGPPage[playerid]);

        new level = 6 - listitem;
        if(level < 1 || level > 6) return 1;

        // An Owner who demotes themselves takes the group's only key with them.
        if(pGPTarget[playerid] == pRegID[playerid] && pGroupRank[playerid] >= GP_ROLE_OWNER)
            return GPErr(playerid, "Hand the group to somebody first, with Make Owner on their row.");

        new highest = (pGroupRank[playerid] >= GP_ROLE_OWNER) ? GP_ROLE_LEADER : (GP_ROLE_LEADER - 1);
        if(level > highest)
        {
            new lname[26], msg[120];
            format(lname, sizeof(lname), "%s", GetGroupRank(pGroupID[playerid], highest));
            ParseColorTags(lname, sizeof(lname));
            format(msg, sizeof(msg), "The highest role you can hand out is %s!", lname);
            return GPErr(playerid, msg);
        }

        // Reading the old role before the update is what lets the group see
        // what actually changed rather than just the new value.
        new was[26], oldlevel = 0;
        format(gq, sizeof(gq), "SELECT group_rank FROM players WHERE reg_id=%d", pGPTarget[playerid]);
        mysql_query(g_SQL_handle, gq, true);
        if(cache_num_rows() > 0) oldlevel = cache_get_field_content_int(0, "group_rank");

        if(oldlevel >= GP_ROLE_LEADER && pGroupRank[playerid] < GP_ROLE_OWNER)
            return GPErr(playerid, "Only the Owner can change the role of a Leader!");

        if(oldlevel >= 1 && oldlevel <= 6) format(was, sizeof(was), "%s", GetGroupRank(pGroupID[playerid], oldlevel));
        else format(was, sizeof(was), "none");
        ParseColorTags(was, sizeof(was));

        format(gq, sizeof(gq), "UPDATE players SET group_rank=%d WHERE reg_id=%d", level, pGPTarget[playerid]);
        MySQL_updateQuery(gq);

        new rname[26];
        format(rname, sizeof(rname), "%s", GetGroupRank(pGroupID[playerid], level));
        ParseColorTags(rname, sizeof(rname));

        foreach(new ii : Player)
        {
            if(pRegID[ii] == pGPTarget[playerid]) pGroupRank[ii] = level;
        }

        new tid = GPTargetId(playerid), who[48];
        if(tid != -1) format(who, sizeof(who), "%s(%d)", pGPTargetName[playerid], tid);
        else format(who, sizeof(who), "%s", pGPTargetName[playerid]);

        format(line, sizeof(line), "%s(%d) changed the role of %s from \"%s\" to \"%s\"",
            pName[playerid], playerid, who, was, rname);
        GroupSay(pGroupID[playerid], line, true);
        return ShowGPanel(playerid, pGPPage[playerid]);
    }

    if(dialogid == GP_RANK)
    {
        if(!response) return ShowGPanel(playerid, pGPPage[playerid]);

        new name[48], was[48];

        format(gq, sizeof(gq), "SELECT group_role FROM players WHERE reg_id=%d", pGPTarget[playerid]);
        mysql_query(g_SQL_handle, gq, true);
        if(cache_num_rows() > 0) cache_get_field_content(0, "group_role", was, g_SQL_handle, sizeof(was));
        if(isnull(was)) format(was, sizeof(was), "none");
        else ParseColorTags(was, sizeof(was));

        if(listitem >= pGPRankRows[playerid]) name[0] = EOS;
        else
        {
            format(gq, sizeof(gq), "SELECT name FROM group_ranks WHERE rank_id=%d", pGPRankId[playerid][listitem]);
            mysql_query(g_SQL_handle, gq, true);
            if(cache_num_rows() == 0) return GPErr(playerid, "That rank no longer exists!");
            cache_get_field_content(0, "name", name, g_SQL_handle, sizeof(name));
        }

        // The title the Owner wears is theirs alone to give away.
        if(!isnull(name) && pGroupRank[playerid] < GP_ROLE_OWNER && GPIsOwnerRank(pGroupID[playerid], name))
            return GPErr(playerid, "Only the Owner can hand out the Owner's rank!");

        mysql_format(g_SQL_handle, gq, sizeof(gq), "UPDATE players SET group_role='%e' WHERE reg_id=%d",
            name, pGPTarget[playerid]);
        MySQL_updateQuery(gq);

        new shown[48];
        format(shown, sizeof(shown), "%s", name);
        if(isnull(shown)) format(shown, sizeof(shown), "nothing");
        else ParseColorTags(shown, sizeof(shown));

        new tid = GPTargetId(playerid), who[48];
        if(tid != -1) format(who, sizeof(who), "%s(%d)", pGPTargetName[playerid], tid);
        else format(who, sizeof(who), "%s", pGPTargetName[playerid]);

        format(line, sizeof(line), "%s(%d) changed the rank of %s from \"%s\" to \"%s\"",
            pName[playerid], playerid, who, was, shown);
        GroupSay(pGroupID[playerid], line, true);
        return ShowGPanel(playerid, pGPPage[playerid]);
    }

    if(dialogid == GP_KICK)
    {
        if(!response) return ShowGPanel(playerid, pGPPage[playerid]);
        if(strlen(inputtext) < 2) return GPErr(playerid, "Give a reason for the kick!");

        new theirs = 0;
        format(gq, sizeof(gq), "SELECT group_rank FROM players WHERE reg_id=%d", pGPTarget[playerid]);
        mysql_query(g_SQL_handle, gq, true);
        if(cache_num_rows() > 0) theirs = cache_get_field_content_int(0, "group_rank");

        if(theirs >= pGroupRank[playerid])
            return GPErr(playerid, "You cannot kick somebody at or above your own role!");

        new reason[64];
        format(reason, sizeof(reason), "%s", inputtext);

        format(gq, sizeof(gq), "UPDATE players SET group_id=0,group_rank=0,group_role='' WHERE reg_id=%d", pGPTarget[playerid]);
        MySQL_updateQuery(gq);

        new kickedid = -1;
        foreach(new ii : Player)
        {
            if(pRegID[ii] == pGPTarget[playerid]) { kickedid = ii; break; }
        }

        // The message goes out before the target leaves the group, so they see
        // it happen rather than wondering why they fell out.
        if(kickedid != -1)
            format(line, sizeof(line), "%s(%d) kicked %s(%d) from the group (Reason: %s)",
                pName[playerid], playerid, pGPTargetName[playerid], kickedid, reason);
        else
            format(line, sizeof(line), "%s(%d) kicked %s from the group (Reason: %s)",
                pName[playerid], playerid, pGPTargetName[playerid], reason);

        GroupSay(pGroupID[playerid], line, true);

        if(kickedid != -1)
        {
            pGroupID[kickedid] = 0;
            pGroupRank[kickedid] = 0;
            pGTag[kickedid][0] = EOS;
        }

        return ShowGPanel(playerid, pGPPage[playerid]);
    }

    if(dialogid == GP_CROLE)
    {
        if(!response) return 1;

        pGPLevel[playerid] = 6 - listitem;
        if(pGPLevel[playerid] < 1 || pGPLevel[playerid] > 6) return 1;

        new s[300];
        format(s, sizeof(s), ""WHITE_E"Type the new name for role level %d.\n\n"GREY_E"Colours work here: "WHITE_E"<red>Owner "GREY_E"or "WHITE_E"<#00FF00>Boss",
            pGPLevel[playerid]);

        ShowPlayerDialog(playerid, GP_CROLE2, DIALOG_STYLE_INPUT, ""ORANGE_E"server: "WHITE_E"Create a group role",
            s, "Save", "Exit");
        return 1;
    }

    if(dialogid == GP_CROLE2)
    {
        if(!response) return 1;
        if(strlen(inputtext) < 2) return GPErr(playerid, "That name is too short!");
        if(strlen(inputtext) > 25) return GPErr(playerid, "That name is too long!");

        mysql_format(g_SQL_handle, gq, sizeof(gq), "UPDATE `groups` SET rank_%d='%e' WHERE gID=%d",
            pGPLevel[playerid], inputtext, pGroupID[playerid]);
        MySQL_updateQuery(gq);

        new shown[48];
        format(shown, sizeof(shown), "%s", inputtext);
        ParseColorTags(shown, sizeof(shown));

        format(line, sizeof(line), "%s(%d) renamed role level %d to %s", pName[playerid], playerid, pGPLevel[playerid], shown);
        GroupSay(pGroupID[playerid], line, true);
        return 1;
    }

    if(dialogid == GP_RANKEDIT)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= pGPRankN[playerid]) return 1;

        pGPRankAt[playerid] = pGPRankId[playerid][listitem];

        ShowPlayerDialog(playerid, GP_RANKWHAT, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Group Rank",
            ""WHITE_E"Rename it\n"RED_E"Delete it", "Select", "Back");
        return 1;
    }

    if(dialogid == GP_RANKWHAT)
    {
        if(!response) return cmd_granks(playerid);

        if(listitem == 0)
        {
            ShowPlayerDialog(playerid, GP_RANKNAME, DIALOG_STYLE_INPUT, ""ORANGE_E"server: "WHITE_E"Rename rank",
                ""WHITE_E"Type the new name.\n\n"GREY_E"Colours work here: "WHITE_E"<red>Enforcer "GREY_E"or "WHITE_E"<#00FF00>Veteran",
                "Save", "Back");
            return 1;
        }

        // Anybody wearing it loses it, or they would wear a rank that is not
        // in the list any more.
        mysql_format(g_SQL_handle, gq, sizeof(gq),
            "UPDATE players SET group_role='' WHERE group_id=%d AND group_role=(SELECT name FROM group_ranks WHERE rank_id=%d)",
            pGroupID[playerid], pGPRankAt[playerid]);
        MySQL_updateQuery(gq);

        format(gq, sizeof(gq), "DELETE FROM group_ranks WHERE rank_id=%d AND group_id=%d",
            pGPRankAt[playerid], pGroupID[playerid]);
        MySQL_updateQuery(gq);

        format(line, sizeof(line), "%s(%d) deleted a group rank", pName[playerid], playerid);
        GroupSay(pGroupID[playerid], line, true);

        return cmd_granks(playerid);
    }

    if(dialogid == GP_RANKNAME)
    {
        if(!response) return cmd_granks(playerid);
        if(strlen(inputtext) < 2) return GPErr(playerid, "That name is too short!");
        if(strlen(inputtext) > 40) return GPErr(playerid, "That name is too long!");

        // The people wearing it keep wearing it, under the new name.
        mysql_format(g_SQL_handle, gq, sizeof(gq),
            "UPDATE players SET group_role='%e' WHERE group_id=%d AND group_role=(SELECT name FROM group_ranks WHERE rank_id=%d)",
            inputtext, pGroupID[playerid], pGPRankAt[playerid]);
        MySQL_updateQuery(gq);

        mysql_format(g_SQL_handle, gq, sizeof(gq), "UPDATE group_ranks SET name='%e' WHERE rank_id=%d AND group_id=%d",
            inputtext, pGPRankAt[playerid], pGroupID[playerid]);
        MySQL_updateQuery(gq);

        new shown[48];
        format(shown, sizeof(shown), "%s", inputtext);
        ParseColorTags(shown, sizeof(shown));

        format(line, sizeof(line), "%s(%d) renamed a group rank to %s", pName[playerid], playerid, shown);
        GroupSay(pGroupID[playerid], line, true);

        return cmd_granks(playerid);
    }

    if(dialogid == GP_CRANK)
    {
        if(!response) return 1;
        if(strlen(inputtext) < 2) return GPErr(playerid, "That name is too short!");
        if(strlen(inputtext) > 40) return GPErr(playerid, "That name is too long!");

        new count = 0;
        format(gq, sizeof(gq), "SELECT COUNT(*) AS n FROM group_ranks WHERE group_id=%d", pGroupID[playerid]);
        mysql_query(g_SQL_handle, gq, true);
        if(cache_num_rows() > 0) count = cache_get_field_content_int(0, "n");

        if(count >= GP_MAX_RANKS)
        {
            format(line, sizeof(line), "Your group already has %d ranks!", GP_MAX_RANKS);
            return GPErr(playerid, line);
        }

        mysql_format(g_SQL_handle, gq, sizeof(gq), "INSERT INTO group_ranks (group_id,name) VALUES (%d,'%e')",
            pGroupID[playerid], inputtext);
        MySQL_updateQuery(gq);

        new shown[48];
        format(shown, sizeof(shown), "%s", inputtext);
        ParseColorTags(shown, sizeof(shown));

        GetGroupNameFor(pGroupID[playerid], gname, sizeof(gname));
        format(line, sizeof(line), "%s(%d) created the rank %s", pName[playerid], playerid, shown);
        GroupSay(pGroupID[playerid], line, true);
        return 1;
    }

    return 0;
}

CMD:granks(playerid)
{
    if(pGroupID[playerid] < 1) return GPErr(playerid, "You are not in a group!");

    new s[2000], row[90], gq[128], name[48];

    format(gq, sizeof(gq), "SELECT rank_id,name FROM group_ranks WHERE group_id=%d ORDER BY rank_id ASC LIMIT %d",
        pGroupID[playerid], GP_MAX_RANKS);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();
    pGPRankN[playerid] = rows;

    for(new i = 0; i < rows; i++)
    {
        cache_get_field_content(i, "name", name, g_SQL_handle, sizeof(name));
        pGPRankId[playerid][i] = cache_get_field_content_int(i, "rank_id");

        ParseColorTags(name, sizeof(name));
        format(row, sizeof(row), ""WHITE_E"%d.\t%s\n", i + 1, name);
        strcat(s, row);
    }

    if(rows == 0)
        return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"Group Ranks",
            ""GREY_E"No ranks yet. Make one with /gcrank.", "Close", "");

    // Only the people who may change them are offered the way in.
    if(!GPCanManage(playerid))
        return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST, ""ORANGE_E"server: "WHITE_E"Group Ranks",
            s, "Close", "");

    return ShowPlayerDialog(playerid, GP_RANKEDIT, DIALOG_STYLE_TABLIST, ""ORANGE_E"server: "WHITE_E"Group Ranks "GREY_E"(click one)",
        s, "Select", "Close");
}
