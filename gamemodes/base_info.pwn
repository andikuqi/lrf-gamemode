// The yellow "i" that stands in the street and tells you how a side is played.
//
// Placed from anywhere with /setinfo, saved to a file, and created in world 20
// only -- the cops-and-robbers street. Freeroam is where it is comfortable to
// stand and place things; the round is where they belong. The den doors work
// the same way.

#define INFO_MAX            24
#define INFO_WORLD          20          // the CnR street
// The game's own yellow "i".
//
// A pickup again, because a pickup turns and glows and reads as something to
// walk up to, which an object does not.
//
// Type 1 is what the arms and drug den doors use and those hand out nothing,
// so the type was never what gave a parachute. That leaves the model, and 1239
// is the icon every server uses for this -- so it goes back in on a line of
// its own. If it does turn out to be the culprit, this one number is the fix:
// 1318 is a plain marker with nothing behind it.
#define INFO_MODEL          1239
#define INFO_FILE           "infopoints.txt"
#define INFO_ADMIN          8
#define INFO_NEAR           40.0        // how far the label and pickup stream

#define INFO_DRUGS          0
#define INFO_GUNS           1
#define INFO_COPS           2
#define INFO_LAWYERS        3
#define INFO_KINDS          4

new const gInfCmd[INFO_KINDS][] =
{
    "/dinfo", "/guninfo", "/copinfo", "/linfo"
};

new const gInfWhat[INFO_KINDS][] =
{
    "Drug Dealers Info", "Gun Dealers Info", "Police Info", "Lawyers Info"
};

new const gInfWord[INFO_KINDS][] =
{
    "drugs", "guns", "cops", "lawyers"
};

new Float:gInfAt[INFO_MAX][3];
new gInfKind[INFO_MAX];
new gInfN;

new gInfPick[INFO_MAX];
new Text3D:gInfLbl[INFO_MAX];

stock Inf_KindOf(const word[])
{
    for(new k = 0; k < INFO_KINDS; k++)
        if(!strcmp(word, gInfWord[k], true)) return k;

    return -1;
}

// Everything on the ground is destroyed and made again, so one function is the
// whole truth about what exists.
stock Inf_Rebuild()
{
    for(new i = 0; i < INFO_MAX; i++)
    {
        if(gInfPick[i])
        {
            DestroyDynamicPickup(gInfPick[i]);
            gInfPick[i] = 0;
        }

        if(IsValidDynamic3DTextLabel(gInfLbl[i]))
        {
            DestroyDynamic3DTextLabel(gInfLbl[i]);
            gInfLbl[i] = Text3D:-1;
        }

        if(i >= gInfN) continue;

        new k = gInfKind[i], t[128];

        gInfPick[i] = CreateDynamicPickup(INFO_MODEL, 1,
            gInfAt[i][0], gInfAt[i][1], gInfAt[i][2],
            INFO_WORLD, -1, -1, INFO_NEAR);

        // The command in white, so the thing you have to type stands out of
        // the sentence around it.
        format(t, sizeof(t), "Type {FFFFFF}%s{FFCC00} to see %s", gInfCmd[k], gInfWhat[k]);

        gInfLbl[i] = CreateDynamic3DTextLabel(t, 0xFFCC00FF,
            gInfAt[i][0], gInfAt[i][1], gInfAt[i][2] + 0.7,
            INFO_NEAR, INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 0, INFO_WORLD);
    }

    return 1;
}

stock Inf_Save()
{
    new File:f = fopen(INFO_FILE, io_write), line[96];

    if(!f) return 0;

    for(new i = 0; i < gInfN; i++)
    {
        format(line, sizeof(line), "point %d %f %f %f\r\n",
            gInfKind[i], gInfAt[i][0], gInfAt[i][1], gInfAt[i][2]);

        fwrite(f, line);
    }

    fclose(f);
    return 1;
}

stock Inf_Load()
{
    new File:f = fopen(INFO_FILE, io_read), line[96];

    gInfN = 0;

    if(!f) return 0;

    while(fread(f, line))
    {
        new tag[10], k, Float:d[3];

        if(sscanf(line, "s[10]dfff", tag, k, d[0], d[1], d[2])) continue;
        if(strcmp(tag, "point", true)) continue;
        if(k < 0 || k >= INFO_KINDS) continue;
        if(gInfN >= INFO_MAX) break;

        gInfKind[gInfN] = k;
        gInfAt[gInfN][0] = d[0];
        gInfAt[gInfN][1] = d[1];
        gInfAt[gInfN][2] = d[2];
        gInfN++;
    }

    fclose(f);

    printf("[INFO] %d information points loaded.", gInfN);
    return Inf_Rebuild();
}

// -----------------------------------------------------------------------------
//                              the four panels
// -----------------------------------------------------------------------------
// Written from what the code does, not from what a dealer is usually like.

// Is this pickup one of ours?
//
// It has to be asked, because server_defines.pwn pins the three parachutes to
// pickup ids 1, 2 and 3 -- not to anything about those pickups, just to the
// numbers. Every time an info point is added the whole set is destroyed and
// rebuilt, the streamer hands back a recycled id, and whichever point lands on
// id 1 starts handing out parachutes.
//
// Asked before that switch is reached, this ends it.
stock Inf_IsOne(pickupid)
{
    if(pickupid <= 0) return 0;

    for(new i = 0; i < gInfN && i < INFO_MAX; i++)
        if(gInfPick[i] == pickupid) return 1;

    return 0;
}

stock Inf_Show(playerid, kind)
{
    new s[1400];

    switch(kind)
    {
        case INFO_DRUGS:
        {
            strcat(s, ""YELLOW_E"You sell to players. The street is your shop.\n\n");
            strcat(s, ""WHITE_E"1. "GREY_E"Walk into your den -- the drugs door on the map.\n");
            strcat(s, ""WHITE_E"2. "GREY_E"Take a box inside. You carry one kind at a time;\n   sell what you have before taking something else.\n");
            strcat(s, ""WHITE_E"3. "GREY_E"Walk the street. Anybody near you is offered the buy\n   and presses "YELLOW_E"LALT"GREY_E" to take it.\n\n");
            strcat(s, ""RED_E"What it costs you.\n");
            strcat(s, ""GREY_E"Selling to a clean buyer costs nothing. Selling to somebody\nalready wanted puts "WHITE_E"three stars"GREY_E" on "WHITE_E"you"GREY_E".\n\n");
            strcat(s, ""GREY_E"Up to two stars you keep your own colour -- a dealer at work\nis not a man on the run. From three you are a criminal like\nany other and the police will treat you as one.\n\n");
            strcat(s, ""LB_E"/i"GREY_E" shows what you are carrying.");
        }
        case INFO_GUNS:
        {
            strcat(s, ""YELLOW_E"You sell to players. The street is your shop.\n\n");
            strcat(s, ""WHITE_E"1. "GREY_E"Walk into your den -- the guns door on the map.\n");
            strcat(s, ""WHITE_E"2. "GREY_E"Take a crate inside. You carry one kind at a time;\n   sell what you have before taking something else.\n");
            strcat(s, ""WHITE_E"3. "GREY_E"Walk the street. Anybody near you is offered the buy\n   and presses "YELLOW_E"LALT"GREY_E" to take it.\n\n");
            strcat(s, ""RED_E"What it costs you.\n");
            strcat(s, ""GREY_E"Selling to a clean buyer costs nothing. Selling to somebody\nalready wanted puts "WHITE_E"three stars"GREY_E" on "WHITE_E"you"GREY_E".\n\n");
            strcat(s, ""GREY_E"Up to two stars you keep your own colour. From three you are\na criminal like any other.\n\n");
            strcat(s, ""LB_E"/i"GREY_E" shows what you are carrying.");
        }
        case INFO_COPS:
        {
            strcat(s, ""YELLOW_E"You take people off the street.\n\n");
            strcat(s, ""WHITE_E"Arresting. "GREY_E"Get close to a suspect and press "YELLOW_E"H"GREY_E".\nHe is held for a few seconds -- long enough for him to try\nand break out of it -- and then he goes to the cells.\n\n");
            strcat(s, ""WHITE_E"Asking first. "YELLOW_E"Y "GREY_E"asks a suspect to surrender, or asks for\na ticket from somebody on one or two stars. A ticket is a\nfine, not a cell.\n\n");
            strcat(s, ""WHITE_E"Bribes. "GREY_E"A criminal may offer you money with "YELLOW_E"Y"GREY_E". Your "YELLOW_E"H\n"GREY_E"takes it -- the money is yours and his record is cleared.\nNobody can make you take one.\n\n");
            strcat(s, ""WHITE_E"Reading the names. "GREY_E"White is nobody's target. Yellow is one\nor two stars, a fine. Orange is three to five. Red is six --\nhunted.\n");
        }
        case INFO_LAWYERS:
        {
            strcat(s, ""YELLOW_E"You get the arrested back on the street.\n\n");
            strcat(s, ""WHITE_E"The City Hall is your building."GREY_E" It is where your work\nstarts and where people come looking for you.\n\n");
            strcat(s, ""LB_E"/lawyer"GREY_E" shows what you charge.\n\n");
            strcat(s, ""GREY_E"You are not police and you are not a criminal. Up to two\nstars you keep your own colour; from three the police treat\nyou like anybody else on three stars.\n");
        }
    }

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        gInfWhat[kind], s, "Close", "");
}

CMD:dinfo(playerid) return Inf_Show(playerid, INFO_DRUGS);
// /ginfo belongs to the group system and always has.
CMD:guninfo(playerid) return Inf_Show(playerid, INFO_GUNS);
CMD:copinfo(playerid) return Inf_Show(playerid, INFO_COPS);
CMD:linfo(playerid) return Inf_Show(playerid, INFO_LAWYERS);

// -----------------------------------------------------------------------------
//                               placing them
// -----------------------------------------------------------------------------

CMD:setinfo(playerid, params[])
{
    if(pAdmin[playerid] < INFO_ADMIN)
        return Error(playerid, "You are not authorized to use this command!");

    new word[12];

    if(sscanf(params, "s[12]", word))
        return Usage(playerid, "/setinfo <drugs/guns/cops/lawyers>  -  puts a yellow i where you stand");

    new k = Inf_KindOf(word);

    if(k == -1)
        return Usage(playerid, "/setinfo <drugs/guns/cops/lawyers>");

    if(gInfN >= INFO_MAX)
        return Error(playerid, "There is no room for another information point.");

    new Float:x, Float:y, Float:z;

    GetPlayerPos(playerid, x, y, z);

    gInfKind[gInfN] = k;
    gInfAt[gInfN][0] = x;
    gInfAt[gInfN][1] = y;
    gInfAt[gInfN][2] = z;
    gInfN++;

    Inf_Save();
    Inf_Rebuild();

    new m[144];

    format(m, sizeof(m), ""RED_E"Server: "GREY_E"%s point placed. It exists in the round, not in freeroam.",
        gInfWhat[k]);

    return SendClientMessage(playerid, COLOR_GREY, m);
}

CMD:delinfo(playerid)
{
    if(pAdmin[playerid] < INFO_ADMIN)
        return Error(playerid, "You are not authorized to use this command!");

    new Float:x, Float:y, Float:z, best = -1, Float:bestd = 12.0;

    GetPlayerPos(playerid, x, y, z);

    for(new i = 0; i < gInfN; i++)
    {
        new Float:d = VectorSize(gInfAt[i][0] - x, gInfAt[i][1] - y, gInfAt[i][2] - z);

        if(d < bestd) bestd = d, best = i;
    }

    if(best == -1) return Error(playerid, "Stand next to the information point you want removed.");

    // The last one takes the gap, which keeps the list packed.
    gInfN--;

    if(best != gInfN)
    {
        gInfKind[best] = gInfKind[gInfN];
        gInfAt[best][0] = gInfAt[gInfN][0];
        gInfAt[best][1] = gInfAt[gInfN][1];
        gInfAt[best][2] = gInfAt[gInfN][2];
    }

    Inf_Save();
    Inf_Rebuild();

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Information point removed.");
}

CMD:infolist(playerid)
{
    if(pAdmin[playerid] < INFO_ADMIN)
        return Error(playerid, "You are not authorized to use this command!");

    if(!gInfN) return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"No information points placed yet.");

    new s[1600], row[160];

    // Which city each one stands in, and which kinds that city is still
    // short of. The round moves between four cities and these sit at fixed
    // coordinates, so every city needs its own set -- and counting them by
    // eye down a list of numbers is how one gets forgotten.
    new have[CNR_CITIES][INFO_KINDS];

    for(new i = 0; i < gInfN; i++)
    {
        new c = CnrCityAt(gInfAt[i][0], gInfAt[i][1]);

        format(row, sizeof(row), ""WHITE_E"%d. "YELLOW_E"%s  "LB_E"%s  "GREY_E"%0.1f %0.1f %0.1f\n",
            i + 1, gInfWhat[gInfKind[i]],
            (c == -1) ? ("outside") : (gCnrCityName[c]),
            gInfAt[i][0], gInfAt[i][1], gInfAt[i][2]);

        strcat(s, row);

        if(c != -1) have[c][gInfKind[i]]++;
    }

    strcat(s, "\n"YELLOW_E"Still missing\n");

    new short = 0;

    for(new c = 0; c < CNR_CITIES; c++)
    {
        new miss[100];

        miss[0] = EOS;

        for(new k = 0; k < INFO_KINDS; k++)
        {
            if(have[c][k]) continue;

            if(miss[0] != EOS) strcat(miss, ", ");

            strcat(miss, gInfWord[k]);
            short++;
        }

        if(miss[0] == EOS) format(row, sizeof(row), ""GREY_E"%s: "LG_E"all four\n", gCnrCityName[c]);
        else format(row, sizeof(row), ""GREY_E"%s: "RED_E"%s\n", gCnrCityName[c], miss);

        strcat(s, row);
    }

    if(!short) strcat(s, "\n"LG_E"Every city has all four.");

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        "Information points", s, "Close", "");
}
