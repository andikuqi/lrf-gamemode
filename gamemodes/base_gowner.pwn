// =============================================================================
//                  /gsetowner  -  putting a group's Owner back
// =============================================================================
// For the case a group cannot fix itself: whoever held it is gone, or gave the
// role away by accident. Server Manager and above only, and deliberately not
// in any command list -- a player who needs it is meant to come and explain
// what happened, with something to show for it.
//
// Nothing is typed blind. The groups are listed, the member is named, and the
// last screen says who is about to be handed what.

#define GO_LIST_DIALOG      31550
#define GO_WHO_DIALOG       31551
#define GO_SURE_DIALOG      31552

#define GO_MAX_GROUPS       200
#define GO_PER_PAGE         40

new pGoGroupId[MAX_PLAYERS][GO_PER_PAGE];   // group ids on the page shown
new pGoRows[MAX_PLAYERS];
new pGoPage[MAX_PLAYERS];
new pGoGroup[MAX_PLAYERS];                  // the group being worked on
new pGoGroupName[MAX_PLAYERS][40];
new pGoTarget[MAX_PLAYERS];                 // the account about to be made Owner
new pGoTargetName[MAX_PLAYERS][MAX_PLAYER_NAME];
new pGoTargetColour[MAX_PLAYERS];

// -----------------------------------------------------------------------------

stock ShowGoGroups(playerid, page)
{
    new gq[200], s[1600], row[80], gname[40];

    if(page < 0) page = 0;
    pGoPage[playerid] = page;

    format(gq, sizeof(gq), "SELECT gID,gName FROM groups ORDER BY gName ASC LIMIT %d OFFSET %d",
        GO_PER_PAGE, page * GO_PER_PAGE);
    mysql_query(g_SQL_handle, gq, true);

    new rows = cache_num_rows();

    if(!rows && page > 0) return ShowGoGroups(playerid, 0);
    if(!rows) return Error(playerid, "There are no groups on the server!");

    pGoRows[playerid] = rows;

    for(new i = 0; i < rows; i++)
    {
        pGoGroupId[playerid][i] = cache_get_field_content_int(i, "gID");
        cache_get_field_content(i, "gName", gname, g_SQL_handle, sizeof(gname));

        // Group names carry colour tags of their own.
        ParseColorTags(gname, sizeof(gname));

        format(row, sizeof(row), "%s "GREY_E"(%d)\n", gname, pGoGroupId[playerid][i]);
        strcat(s, row);
    }

    new title[80];
    format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"Groups "GREY_E"(page %d)", page + 1);

    // The right button turns the page only while there might be another one.
    return ShowPlayerDialog(playerid, GO_LIST_DIALOG, DIALOG_STYLE_LIST, title, s,
        "Select", (rows == GO_PER_PAGE) ? (">>") : ("Close"));
}

// Finds an account by its number or by name, online or not.
stock GoFindAccount(playerid, const what[])
{
    new gq[200];

    if(IsNumeric(what))
        format(gq, sizeof(gq), "SELECT reg_id,name,color,group_id FROM players WHERE reg_id=%d LIMIT 1", strval(what));
    else
        mysql_format(g_SQL_handle, gq, sizeof(gq), "SELECT reg_id,name,color,group_id FROM players WHERE name='%e' LIMIT 1", what);

    mysql_query(g_SQL_handle, gq, true);
    if(!cache_num_rows()) return 0;

    pGoTarget[playerid] = cache_get_field_content_int(0, "reg_id");
    cache_get_field_content(0, "name", pGoTargetName[playerid], g_SQL_handle, MAX_PLAYER_NAME);
    pGoTargetColour[playerid] = cache_get_field_content_int(0, "color");

    return cache_get_field_content_int(0, "group_id");
}

CMD:gsetowner(playerid)
{
    if(pAdmin[playerid] < 8)
        return Error(playerid, "You are not authorized to use this command!");

    return ShowGoGroups(playerid, 0);
}
