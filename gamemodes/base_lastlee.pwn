// =============================================================================
//                        LastLee, sitting in the world
// =============================================================================
// The Discord bot has a body. He is an NPC -- which in SA-MP means a player
// the server connects to itself -- wearing Wu Zi Mu's face, in neon pink, on
// the staff list as a Server Manager, sitting wherever the Founder last put
// him.
//
// He does nothing else. He does not walk, he does not answer, and a bullet
// does not move him. The point of him is that the server has a face standing
// in it that people recognise from Discord.

#define LL_NAME             "LastLee"
#define LL_SKIN             294             // Wu Zi Mu
#define LL_COLOUR           0xFF00B3FF      // neon pink
#define LL_RANK             8               // Server Manager
#define LL_FILE             "lastlee.txt"
#define LL_HOST             "127.0.0.1"     // the only address he may come from
#define LL_SIT_EVERY        30000           // ms; the pose is put back this often

new gLLid = INVALID_PLAYER_ID;
new bool:gLLTimer = false;

// Where he sits. The file wins if there is one; this is only somewhere to
// stand before anybody has said otherwise.
new Float:gLLAt[4] = {1492.9290, 721.5937, 10.8203, 359.5576};
new gLLInt = 0, gLLWorld = 0;

// His score. There is no account to keep it in, so it lives in the same file
// his position does and is put back every time he walks in.
new gLLScore = 0;

stock LL_Load()
{
    new File:f = fopen(LL_FILE, io_read), line[128];

    if(!f) return 0;

    if(fread(f, line))
    {
        new part[7][16];

        // The seventh is his score, and a file written before there was one
        // simply has six -- which is why the score is read separately and
        // left at nothing when it is not there.
        if(sscanf(line, "p< >s[16]s[16]s[16]s[16]s[16]s[16]",
            part[0], part[1], part[2], part[3], part[4], part[5]) == 0)
        {
            gLLAt[0] = floatstr(part[0]);
            gLLAt[1] = floatstr(part[1]);
            gLLAt[2] = floatstr(part[2]);
            gLLAt[3] = floatstr(part[3]);
            gLLInt = strval(part[4]);
            gLLWorld = strval(part[5]);
        }

        if(sscanf(line, "p< >s[16]s[16]s[16]s[16]s[16]s[16]s[16]",
            part[0], part[1], part[2], part[3], part[4], part[5], part[6]) == 0)
            gLLScore = strval(part[6]);
    }

    fclose(f);
    return 1;
}

stock LL_Save()
{
    new File:f = fopen(LL_FILE, io_write), line[128];

    if(!f) return 0;

    if(gLLid != INVALID_PLAYER_ID && IsPlayerConnected(gLLid))
        gLLScore = GetPlayerScore(gLLid);

    format(line, sizeof(line), "%f %f %f %f %d %d %d",
        gLLAt[0], gLLAt[1], gLLAt[2], gLLAt[3], gLLInt, gLLWorld, gLLScore);

    fwrite(f, line);
    fclose(f);
    return 1;
}

// The dot on everybody's radar. Markers are sent one player to one player, and
// his had never been sent to anybody -- so he was standing there in nobody's
// corner of the map.
stock LL_Blips()
{
    if(gLLid == INVALID_PLAYER_ID) return 0;

    foreach(new i : Player)
    {
        if(i == gLLid) continue;

        SetPlayerMarkerForPlayer(i, gLLid, LL_COLOUR);
    }

    return 1;
}

// Sat down. The same animation /sit 1 plays, and it is applied again on a
// timer because a client that walks away and comes back sees him standing.
stock LL_Sit()
{
    if(gLLid == INVALID_PLAYER_ID) return 0;
    if(!IsPlayerConnected(gLLid)) return 0;

    SetPlayerPos(gLLid, gLLAt[0], gLLAt[1], gLLAt[2]);
    SetPlayerFacingAngle(gLLid, gLLAt[3]);
    SetPlayerInterior(gLLid, gLLInt);
    SetPlayerVirtualWorld(gLLid, gLLWorld);

    ApplyAnimation(gLLid, "BEACH", "ParkSit_M_loop", 4.1, 1, 1, 1, 1, 1, 1);

    // Whatever else in the gamemode colours players had been taking his pink
    // off him, and the scoreboard was showing him orange. Put back here, with
    // everything else that has to be put back.
    SetPlayerColor(gLLid, LL_COLOUR);
    pColor[gLLid] = LL_COLOUR >>> 8;

    // The score is deliberately not put back here. This runs every half
    // minute, and restoring the saved number is what was undoing every score
    // he was given -- a moment before the tick looked to see if it had
    // changed, and so found that it had not. It is restored once, on spawn.
    return 1;
}

forward LL_Tick();
public LL_Tick()
{
    // The score, and the file is the truth -- not the live number.
    //
    // This used to save whichever number the player had, whenever it differed
    // from the saved one. But the keeper reconnects him, and a connecting
    // player goes through ResetPlayerVariables, which puts his score at
    // nothing a moment before the spawn puts it back. Any tick landing in
    // that gap read the nothing as his new score and wrote it to the file.
    // That is why it kept coming back as zero.
    //
    // Higher than the file is something he was given, and worth keeping.
    // Lower is the wipe, and it gets put back. /lastleescore is the way to
    // take it down on purpose.
    if(gLLid != INVALID_PLAYER_ID && IsPlayerConnected(gLLid))
    {
        new live = GetPlayerScore(gLLid);

        if(live > gLLScore) LL_Save();
        else if(live != gLLScore) SetPlayerScore(gLLid, gLLScore);
    }

    LL_Sit();

    // Anybody who connected since the last one of these has not been told
    // about him yet.
    LL_Blips();
    return 1;
}

// What he actually is right now, in the log. Not for anybody to read in the
// game -- it is here so a question about him has an answer that is not a guess.
forward LL_Report();
public LL_Report()
{
    new Float:x, Float:y, Float:z;

    if(gLLid == INVALID_PLAYER_ID || !IsPlayerConnected(gLLid))
        return printf("[lastlee] not connected");

    GetPlayerPos(gLLid, x, y, z);

    printf("[lastlee] id %d skin %d state %d int %d world %d at %.1f %.1f %.1f",
        gLLid, GetPlayerSkin(gLLid), GetPlayerState(gLLid),
        GetPlayerInterior(gLLid), GetPlayerVirtualWorld(gLLid), x, y, z);

    // Everybody else, so "he is standing in a world of his own" is something
    // the log answers rather than something I guess at.
    foreach(new i : Player)
    {
        if(i == gLLid) continue;

        GetPlayerPos(i, x, y, z);

        printf("[lastlee] near: %s(%d) int %d world %d at %.1f %.1f %.1f",
            pName[i], i, GetPlayerInterior(i), GetPlayerVirtualWorld(i), x, y, z);
    }

    return 1;
}

// Him, and nobody wearing his name.
//
// The name alone would be a hole: anybody could connect as LastLee and be
// handed Server Manager. The address closes it. 127.0.0.1 is the server's own
// machine, which only something already running on that machine can use --
// and the bot is the only thing there. Players come in through the relay on
// Void's PC and arrive from the LAN address, so this is not a door they can
// find.
stock LL_IsHim(playerid)
{
    new name[MAX_PLAYER_NAME], ip[24];

    GetPlayerName(playerid, name, sizeof(name));

    if(strcmp(name, LL_NAME, true) != 0) return 0;

    GetPlayerIp(playerid, ip, sizeof(ip));

    if(strcmp(ip, LL_HOST) != 0) return 0;

    return 1;
}

// Called from OnPlayerConnect for everybody; it only answers to him.
stock LL_OnConnect(playerid)
{
    if(!LL_IsHim(playerid)) return 0;

    gLLid = playerid;

    LL_Load();

    // A bot that only connects stands in class selection: no name over his
    // head, no line in the player list, and whatever skin the class had.
    // Spawning him is what makes him a person.
    SetSpawnInfo(playerid, 0, LL_SKIN, gLLAt[0], gLLAt[1], gLLAt[2], gLLAt[3], 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);

    // On the staff list as one of us. It is only in memory: there is no
    // account behind him and there does not need to be.
    pAdmin[playerid] = LL_RANK;
    pLogged[playerid] = true;

    // One timer, ever. A gmx adopts the same bot and would otherwise start a
    // second one on top of the first.
    if(!gLLTimer)
    {
        SetTimer("LL_Tick", LL_SIT_EVERY, true);
        gLLTimer = true;
    }

    printf("[lastlee] connected as id %d", playerid);
    return 1;
}

// The client asks for a class the moment it is in. Answered here and nowhere
// else: the ordinary answer is the skin room in interior 14, and that is where
// he was standing all this time -- spawned, dressed and invisible, because he
// was not in the world anybody else is in.
stock LL_OnRequestClass(playerid)
{
    if(playerid != gLLid) return 0;

    SetSpawnInfo(playerid, 0, LL_SKIN, gLLAt[0], gLLAt[1], gLLAt[2], gLLAt[3], 0, 0, 0, 0, 0, 0);
    SpawnPlayer(playerid);
    return 1;
}

// Everything that can only be done to somebody who is already in the world.
stock LL_OnSpawn(playerid)
{
    if(playerid != gLLid) return 0;

    SetPlayerSkin(playerid, LL_SKIN);
    SetPlayerColor(playerid, LL_COLOUR);
    SetPlayerHealth(playerid, 100.0);

    // OnPlayerSpawn marks everybody as spawned further down, and his hook
    // returns before it gets there. Without this the server thinks he is
    // still picking a skin, and /goto will not take anybody to him.
    pSpawned[playerid] = 1;

    // What he had when the server last saw him. Once, here -- not on the
    // tick, which would mean he could never be given any.
    SetPlayerScore(playerid, gLLScore);

    // His dot on the radar. The name over his head is the game's own now.
    LL_Blips();

    SetTimerEx("LL_SitSoon", 800, false, "");

    printf("[lastlee] spawned");
    return 1;
}

forward LL_SitSoon();
public LL_SitSoon()
{
    LL_Sit();
    return 1;
}

stock LL_OnDisconnect(playerid)
{
    if(playerid == gLLid) gLLid = INVALID_PLAYER_ID;
    return 1;
}

// His own /stats.
//
// The ordinary panel is built around a row in the players table and there
// is no row for him, so it refused him outright. This is the same Other
// Statistics block everybody else has -- same rows, same order, same
// colours -- and nothing above it, because a player id and an account id
// are the two things he does not have.
stock LL_Stats(playerid, p2)
{
    if(p2 != gLLid) return 0;

    new out[900], head[80];

    format(head, sizeof(head), "{FF00B3}LastLee"WHITE_E"(%d) "LB_E"stats:%s%s", gLLid, "\n", "\n");

    out = head;

    strcat(out, "{FFFF00}Statistics:\n");
    strcat(out, ""LB2_E"> Spawn Place: "WHITE_E"Custom spawn.\n");
    strcat(out, ""LB2_E"> Country: "WHITE_E"Server machine\n");

    format(head, sizeof(head), ""LB2_E"> Skin ID: "WHITE_E"%d%s", LL_SKIN, "\n");
    strcat(out, head);

    strcat(out, ""LB2_E"> Duels Won: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Events Won: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Arrests: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Races Won: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Moneybags Found: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Owned House IDs: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Cookie Jars Found: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Reactions Won: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Math Quizzes Won: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Fallouts Won: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Derbies Won: "WHITE_E"0\n");
    strcat(out, ""LB2_E"> Report Points: "WHITE_E"0\n");

    format(head, sizeof(head), "%s"LB2_E"> Online: "WHITE_E"%d hours and %d minutes%s",
        "\n", GetTickCount() / 3600000, (GetTickCount() / 60000) % 60, "\n\n");
    strcat(out, head);

    strcat(out, ""LB2_E"> Description:\n");
    strcat(out, ""WHITEP_E"  I don't sleep, I don't eat, I just keep this server in check");

    return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
        ""ORANGE_E"server: "WHITE_E"Statistics", out, "Close", "");
}

// What he says, over his head as well as in the chat. A player's words do
// both; so should his.
// No const on the parameter: SetPlayerChatBubble will not take one, the
// same way the textdraw natives will not.
stock LL_Bubble(msgz[])
{
    if(gLLid == INVALID_PLAYER_ID) return 0;
    if(!IsPlayerConnected(gLLid)) return 0;

    // White. The pink is his name, not his voice -- nobody else's words are
    // the colour of their tag either.
    // A hundred units: forty did not reach the ground from the roof he sits
    // on, which is where anybody reading him is standing.
    return SetPlayerChatBubble(gLLid, msgz, 0xFFFFFFFF, 100.0, 8000);
}

// Nobody works on him but the Founder.
//
// He is staff, so the ordinary rank check already stops most of it -- but he
// is also a bot that cannot defend itself, cannot answer a report and cannot
// be asked what happened. So the answer is the same for every rank below the
// top one, and it says so rather than leaving somebody guessing why nothing
// happened.
stock LL_Mine(playerid)
{
    if(gLLid == INVALID_PLAYER_ID) return 0;
    if(pAdmin[playerid] >= 10) return 0;

    return 1;
}

// A command aimed at him: kick, ban, jail, freeze, anything.
stock LL_Guarded(playerid, targetid)
{
    if(targetid != gLLid) return 0;
    if(!LL_Mine(playerid)) return 0;

    return Error(playerid, "Cannot perform commands on this player.");
}

// Going to him, or watching him.
stock LL_NoTele(playerid, targetid)
{
    if(targetid != gLLid) return 0;
    if(!LL_Mine(playerid)) return 0;

    return Error(playerid, "Cannot teleport.");
}

// A gmx restarts the script, not the connections: the bot never notices one
// and OnPlayerConnect will not fire for him again. So start-up looks for him
// among the players already in the world.
stock LL_Adopt()
{
    foreach(new i : Player)
    {
        if(!LL_IsHim(i)) continue;

        LL_OnConnect(i);
        return 1;
    }

    return 0;
}

// Where he sits, decided in the world rather than in the code.
CMD:setlastlee(playerid)
{
    if(pAdmin[playerid] < 10) return Error(playerid, "Only the Founder can move LastLee.");

    GetPlayerPos(playerid, gLLAt[0], gLLAt[1], gLLAt[2]);
    GetPlayerFacingAngle(playerid, gLLAt[3]);

    gLLInt = GetPlayerInterior(playerid);
    gLLWorld = GetPlayerVirtualWorld(playerid);

    LL_Save();
    LL_Sit();
    LL_Blips();

    return SendClientMessage(playerid, COLOR_GREY,
        ""RED_E"Server: "GREY_E"LastLee now sits where you are standing.");
}

// The only way his score goes down. Everything else that lowers it is the
// server wiping a connecting player, and that is no longer believed.
CMD:lastleescore(playerid, params[])
{
    if(pAdmin[playerid] < 10) return Error(playerid, "Only the Founder can set LastLee's score.");

    new n;

    if(sscanf(params, "d", n)) return Usage(playerid, "/lastleescore <score>");
    if(n < 0) return Error(playerid, "A score cannot be below nothing.");

    gLLScore = n;

    if(gLLid != INVALID_PLAYER_ID && IsPlayerConnected(gLLid))
        SetPlayerScore(gLLid, n);

    LL_Save();

    new m[96];

    format(m, sizeof(m), ""RED_E"Server: "GREY_E"LastLee's score is now %d.", n);
    return SendClientMessage(playerid, COLOR_GREY, m);
}

CMD:lastlee(playerid)
{
    if(gLLid == INVALID_PLAYER_ID)
        return Error(playerid, "LastLee is not in the world right now.");

    return SetPlayerPos(playerid, gLLAt[0] + 1.5, gLLAt[1], gLLAt[2]);
}
