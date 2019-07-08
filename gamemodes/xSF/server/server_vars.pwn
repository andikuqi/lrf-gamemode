
//=== Global Variables ===
new tmp[128],
	str[150],
	line[512];

new LastLoginRequest[MAX_PLAYERS];
// Player Information
enum Info
{
	pKills,
	pDeaths,
	pSeePMs,
	pEventsWon,
	pRacesWon,
	pParkoursWon,
	pMBFound,
	pSaveSkin,
	pRainbow,
}
new PMSound[MAX_PLAYERS];
new TogAnn[MAX_PLAYERS];
new warStats[10000];
new WarAway[MAX_PLAYERS];
new GangWarMinutes[10000];
new GangWarTimer[10000];
new ParticipatingWar[MAX_PLAYERS];
new OpponentGang[MAX_PLAYERS];
new GangWarRequester[10000];
new Float:GangWarLoc[10000][3];

new pInfo[MAX_PLAYERS][Info];
new pName[MAX_PLAYERS][24];
new pIP[MAX_PLAYERS][25];
new pCountry[MAX_PLAYERS][30];

new pWelcome[MAX_PLAYERS];
new pWelcomeR[MAX_PLAYERS];
new Garage[2];
new bool:GarageStatus[3];

new
	HayclimbChallenge[MAX_PLAYERS],
	ParkourChallenge[MAX_PLAYERS],
	MonsterChallenge[MAX_PLAYERS],
	QuadChallenge[MAX_PLAYERS],
	Bike1Challenge[MAX_PLAYERS],
	Skydive1Challenge[MAX_PLAYERS],
	Skydive2Challenge[MAX_PLAYERS],
	BMXChallenge[MAX_PLAYERS],
	Skydive3Challenge[MAX_PLAYERS],
	MultiPChallenge[MAX_PLAYERS],
	BP1Challenge[MAX_PLAYERS],
	BP2Challenge[MAX_PLAYERS],
	BP3Challenge[MAX_PLAYERS],
	BP4Challenge[MAX_PLAYERS],
	Parkour2Challenge[MAX_PLAYERS],
	BC2Challenge[MAX_PLAYERS],
	Parkour3Challenge[MAX_PLAYERS],
	Skydive4Challenge[MAX_PLAYERS],
	Hayclimb2Challenge[MAX_PLAYERS],
	Hayclimb3Challenge[MAX_PLAYERS],
	BP5Challenge[MAX_PLAYERS],
	BP6Challenge[MAX_PLAYERS],
	BP7Challenge[MAX_PLAYERS],
	Hayclimb4Challenge[MAX_PLAYERS],
	Quad2Challenge[MAX_PLAYERS],
	BP8Challenge[MAX_PLAYERS],
	Hayclimb5Challenge[MAX_PLAYERS],
	Hayclimb6Challenge[MAX_PLAYERS],
	Hayclimb7Challenge[MAX_PLAYERS],
	SanchezChallenge[MAX_PLAYERS],
	Sanchez2Challenge[MAX_PLAYERS],
	BC3Challenge[MAX_PLAYERS],
	Parkour4Challenge[MAX_PLAYERS],
	Skydive5Challenge[MAX_PLAYERS],
	Parkour5Challenge[MAX_PLAYERS],
	Skydive6Challenge[MAX_PLAYERS],
	Parkour6Challenge[MAX_PLAYERS],
	Parkour7Challenge[MAX_PLAYERS],
	BP9Challenge[MAX_PLAYERS],
	BC4Challenge[MAX_PLAYERS],
	Parkour8Challenge[MAX_PLAYERS],
	BP10Challenge[MAX_PLAYERS],
	Quad3Challenge[MAX_PLAYERS],
	Hayclimb8Challenge[MAX_PLAYERS],
	Sanchez3Challenge[MAX_PLAYERS],
	Skydive7Challenge[MAX_PLAYERS],
	MC2Challenge[MAX_PLAYERS],
	BC5Challenge[MAX_PLAYERS];

new bool:pLogged[MAX_PLAYERS],
	bool:togTag[MAX_PLAYERS],
	pGTag[MAX_PLAYERS][40],
	HideTD[MAX_PLAYERS],
	bool:LastTag[MAX_PLAYERS],
	pAdmin[MAX_PLAYERS],
	Helper[MAX_PLAYERS],
	pPremium[MAX_PLAYERS],
	pMapper[MAX_PLAYERS],
	pDeveloper[MAX_PLAYERS],
	pSpawned[MAX_PLAYERS],
	pAutoTune[MAX_PLAYERS],
	pMute[MAX_PLAYERS],
	pBlocked[MAX_PLAYERS],
	pJail[MAX_PLAYERS],
	pWarns[MAX_PLAYERS],
	pScore[MAX_PLAYERS],
	pTotalHours[MAX_PLAYERS],
	pTotalMinutes[MAX_PLAYERS],
	pTotalSeconds[MAX_PLAYERS],
	pCurrHours[MAX_PLAYERS],
	pCurrMinutes[MAX_PLAYERS],
	pCurrSeconds[MAX_PLAYERS],
	pCookies[MAX_PLAYERS],
	pDuelsWon[MAX_PLAYERS],
	pFallouts[MAX_PLAYERS],
	pDerbys[MAX_PLAYERS],
	pWeaponSet[MAX_PLAYERS],
	pCookieJars[MAX_PLAYERS],
	specOFF[MAX_PLAYERS],
	pSpawnPlace[MAX_PLAYERS],
	Float:pSpawnPos[MAX_PLAYERS][4];

new gEveryonesPlaylist;
new PUBG_Wins[MAX_PLAYERS];
new PUBG_KP[MAX_PLAYERS];
new PUBG_RP[MAX_PLAYERS];
new PUBG_Kills[MAX_PLAYERS];
new PUBG_Deaths[MAX_PLAYERS];
new Float:gSpawnPos[MAX_PLAYERS][3];
new enabledMusic[MAX_PLAYERS] = 1;
new lastDM[MAX_PLAYERS];
new dmMessages[MAX_PLAYERS] = 1;
new pRegDate[MAX_PLAYERS][50];
new pLastDate[MAX_PLAYERS][50];
new pTime[MAX_PLAYERS];
new houseID[MAX_PLAYERS];
new pWeather[MAX_PLAYERS];
new admOnTime[MAX_PLAYERS];
new SavedVehicle[MAX_PLAYERS];
new reactionsWon[MAX_PLAYERS];
new mathsWon[MAX_PLAYERS];
new RobberyCount[MAX_PLAYERS];
new pRegID[MAX_PLAYERS];
new pAutoFix[MAX_PLAYERS];
new pSpawnVehicle[MAX_PLAYERS];
new pPlate[MAX_PLAYERS][20];
new pGoTo[MAX_PLAYERS];
new pJoinTick[MAX_PLAYERS];
new pDescription[MAX_PLAYERS][60];
new GOD[MAX_PLAYERS];
new pHidden[MAX_PLAYERS];
new pmhidden[MAX_PLAYERS];
new doingStunt[MAX_PLAYERS];
new pLastVehicle[MAX_PLAYERS];
new LastSeat[MAX_PLAYERS];
new premiumExpired[MAX_PLAYERS];
new hideMSG[MAX_PLAYERS];
new autoLogin[MAX_PLAYERS];
new duelsOFF[MAX_PLAYERS];
new pReportPoints[MAX_PLAYERS];
new bool:PlayerHit[MAX_PLAYERS];
new bool:PurchasedToy[MAX_PLAYERS];
new bool:canUseKey[MAX_PLAYERS];
new bool:Freezed[MAX_PLAYERS];
//new bool:justSpawnedVehicle[MAX_PLAYERS];
new LastStatSave[MAX_PLAYERS];
new housestring[8196];
new afkstring[4096];
// Group System
new pGroupID[MAX_PLAYERS],
	pGroupRank[MAX_PLAYERS],
	pGroupName[MAX_PLAYERS][24],
	pGroupColor[MAX_PLAYERS];

// CnR Stats
new pArrests[MAX_PLAYERS],
	pTakedowns[MAX_PLAYERS],
	pRobberies[MAX_PLAYERS],
	pPlayerRobberies[MAX_PLAYERS],
	pCopKills[MAX_PLAYERS],
	pTimesArrested[MAX_PLAYERS];

new pJailTimer[MAX_PLAYERS];
// Anti-Spam (Chat)
new RepeatMsg[MAX_PLAYERS];
new LastText[MAX_PLAYERS][128];

new PMs[MAX_PLAYERS][MAX_PMS][150];
new Reports[MAX_REPORTS][150];
new Questions[MAX_QUESTIONS][150];//New
// DM Variables
new CnR,
	BattleField,
	WarDM,
	TDM,
	FieldDM,
	Mini,
	OneShotDM,
	Rocket,
	DssDM;

// Warp Hack
new vehxTime[MAX_PLAYERS];
new myzobject;

// Remote Jacking
//new LastState[MAX_PLAYERS];
//new Float:LastFootPos[3][MAX_PLAYERS];

// Objects
new Gate[11];
new Fast_Map[36];

// Player Info
new otherid;
new	PlayerIP[16];
new	PlayerName[24];
new	giveplayer[24];
new Float:POS[3], Float:A;
//new RedCount = 0;
//new BlueCount = 0;

// Limiting flip
new canFlip[MAX_PLAYERS];

// DM check
new InDM[MAX_PLAYERS];

// Time/Weather Update
new TW_Update;

// Custom Vehicle Objects
//new sObjects[25][MAX_PLAYERS];

// Neon
new NeonObject[2][MAX_PLAYERS];

// Bounty System
new bounty[MAX_PLAYERS];

// Random Messages
new msgTDswitch;
new bmsgTDswitch;

// Server Statistics
new serverStartTime;
new joinPlayerCount;
new totalPlayersJoined;
new pRegs;
new RegisteredPlayers;
new telesUsed;
new msgsSent;
new StatsObject;


// [3D Texts]
new Text3D:god3D[MAX_PLAYERS];
new Text3D:admin3D[MAX_PLAYERS];
new Text3D:clan3D[MAX_PLAYERS];
new Text3D:PV_3DLabel[MAX_PLAYERS][2];

// Message Box
new Text:TD_line[4],
	szString_0[60],
	szString_1[60],
	szString_2[60],
	szString_3[60];

// mSelection
new skinlist = mS_INVALID_LISTID,
	toyslist = mS_INVALID_LISTID;

new rampTimer[MAX_PLAYERS] = -1;


new lastEventTime;
// killCam
new killCam[MAX_PLAYERS];
new bool:killCamON[MAX_PLAYERS];
new killCamCounter[MAX_PLAYERS];
new killCamTimer[MAX_PLAYERS];

// Achivements
new pAch1[MAX_PLAYERS], // 150 kills. - Grim Reaper
	pAch2[MAX_PLAYERS], // 20 killstreak. - Mass Killer
	pAch3[MAX_PLAYERS], // Earned 5 million - You're Rich
	pAch4[MAX_PLAYERS], // Played for more than 24 hours. - Official Stunter
	pAch5[MAX_PLAYERS], // Played for more than 200 hours. - No Lifer
	pAch6[MAX_PLAYERS], // Win race more than 10 times - Elite Racer
	pAch7[MAX_PLAYERS], // Find 100 moneybags - Moneybag Hunter
	pAch8[MAX_PLAYERS], // Get 2000 score - Score Whore
	pAch9[MAX_PLAYERS], // Win 20 events. - Event Champion
	pAch10[MAX_PLAYERS], // Answer 50 reaction tests. - TooFast
	pAch11[MAX_PLAYERS], // Earned 20 million - Filthy Rich
	pAch12[MAX_PLAYERS], // Finish 3 skydives in a row. - SkyDiver
	pAch13[MAX_PLAYERS], // Get killed 50 times. - Rest In Peace
	pAch14[MAX_PLAYERS], // 50 cookies. - Cookie Monster
	pAch15[MAX_PLAYERS], // Kill a player with a knife. - Silent Killer
	pAch16[MAX_PLAYERS], // Complete a hit - Hitman
	pAch17[MAX_PLAYERS], // Beat a race record - Pro Racer
	pAch18[MAX_PLAYERS], // Make 50 arrests in CnR - Elite Cop.
	pAch19[MAX_PLAYERS], // Win 50+ duels - Duelist
	pAch20[MAX_PLAYERS], // Pro Biker, complete all 4 bike parkours.
	pAch21[MAX_PLAYERS], // Fallout King, win 50 fallout minigames.
	pAch22[MAX_PLAYERS], // Human Calculator - Answer 80 math questions
	pAch23[MAX_PLAYERS], // Derby Pro - Win 50 derbies.
	pAch24[MAX_PLAYERS], // Pro Cop - Make 50 takedowns in CnR.
	pAch25[MAX_PLAYERS], // Pro Thief - Rob 50 shops in /CnR
	pAch26[MAX_PLAYERS], // Pickpocketer - Rob 50 players in /CnR
	pAch27[MAX_PLAYERS], // Ruthless - Kill 100 cops in /CnR
	pAch28[MAX_PLAYERS]; // CookieJar Hunter - Find 150 cookie bags



// Countdown
new Count = -1;
new countTimer;
new showCD[MAX_PLAYERS];
new CountText[5][5] =
{
	"~r~1",
	"~g~2",
	"~y~3",
	"~g~4",
	"~b~5"
};

// Connection flood
new ipCheck[16], IPfound, IPtime;

// Vehicle Lock
new bool: CarLocked[MAX_VEHICLES] = false;

// Reaction Test
new bool:reactionActive,
	xCharacters[][] =
	{
		"A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M",
		"N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",
		"a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "m",
		"n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
		"0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "$", "."
	},
	xChars[28] = "",
	reactionAward,
	reactionTimeStart,
	reactionWinnerID,
	mathTimeStart;


// Siren
new Siren[MAX_PLAYERS];
new SirenObject[MAX_PLAYERS];

new controlPlayer[MAX_PLAYERS];
new muteSec[MAX_PLAYERS];

new pLastCommandTick[MAX_PLAYERS],
	SpamCount[MAX_PLAYERS],
	SpawnHack[MAX_PLAYERS],
	pLastSpawnTick[MAX_PLAYERS];

new pChallengeCompleted[MAX_PLAYERS];
new pLastCapsed[MAX_PLAYERS];

new ignore[MAX_PLAYERS][MAX_PLAYERS];
new iTemp;

// Vehicle Control
new engine, lights, alarm, doors, bonnet, boot, objective;

new Float:speedBoost[MAX_PLAYERS];
new pSuperJump[MAX_PLAYERS];
new speedBreak[MAX_PLAYERS];
new pColor[MAX_PLAYERS];
new pChatColor[MAX_PLAYERS];
new pIDColor[MAX_PLAYERS];
new pBounce[MAX_PLAYERS];
new RainbowTimer[MAX_PLAYERS];
new RobberyTimer[MAX_PLAYERS];
new bool:pAirbreak[MAX_PLAYERS];
new bool:pInvincible[MAX_PLAYERS];

// Tops
enum e_top_score
{
	E_playerid,
	E_pscore
}
enum e_top_richlist
{
	E_playerid,
	E_money
}
enum e_top_kills
{
	E_playerid,
	E_kills
}
enum e_top_deaths
{
	E_playerid,
	E_deaths
}
enum e_top_time
{
	E_playerid,
	E_time,
	E_time2
}
enum e_top_eventwins
{
	E_playerid,
	E_eWins
}
enum e_top_pubgwins
{
	E_playerid,
	E_pWins
}
enum e_top_racewins
{
	E_playerid,
	E_races
}
enum e_top_mbsfound
{
	E_playerid,
	E_mbs
}
enum e_top_duels
{
	E_playerid,
	E_duels
}
enum e_top_cookies
{
	E_playerid,
	E_cookies
}
enum e_top_ks
{
	E_playerid,
	E_ks
}
enum e_top_rec
{
	E_playerid,
	E_rec
}
enum e_top_math
{
	E_playerid,
	E_math
}
enum e_top_ar
{
	E_playerid,
	E_ar
}

// Race Position Data
enum e_race_position
{
	RP_iPlayer,
	RP_iValue
}

// Save Position Feature
enum SpawnPosENUM { Float:sX, Float:sY, Float:sZ, Float:sA, SpawnSavedPos };
new SpawnPos[MAX_PLAYERS][SpawnPosENUM];

// AFK System
new AFK[MAX_PLAYERS];
new cAFK[MAX_PLAYERS];

// Maths
new mathsAnswered = -1,
	mathsCurrent[14],
	mathsAnswer,
	mathsAward;


// Fake-Kill AntiCheat
new LastKill[ MAX_PLAYERS ];
new DamageVar[ MAX_PLAYERS ];
new LastDeath[ MAX_PLAYERS ];
new DeathSpam[ MAX_PLAYERS char ];

// Kill-Streak
new killStreak[MAX_PLAYERS]; // Kill-Streak
new TotalKillStreak[MAX_PLAYERS]; // Total Kill-Streak

// Speedometer
new Speedo[MAX_PLAYERS];

// Gangzones
new Zone[9];

//new changeHostname;

//=== RoadBlock ===
new block[10][MAX_PLAYERS],
	pblock[MAX_PLAYERS];

new pWheels[MAX_PLAYERS];

//Event System
//=== Locations ===
new CageFight, CageFightOn;
new EventGoingOn;
new EventStarted;
new evcd, ecd, dcd;
new EStartTimer;
new DerbyStartTimer;
new EventDialogPlayer;
new EventDialogTimer;

//=== Counters ===
new NumEventPlayers;
new DerbyPlayers;
new PlayersJoined;

//=== Weapons ===
new EventWeap;

//=== Other ===
new InEvent[MAX_PLAYERS];
new InDerby[MAX_PLAYERS];
new DerbyEvent;

//=== Money System ===
new pCash[MAX_PLAYERS];
new BankMoney[MAX_PLAYERS];

new lsbank;
new bool:CJrunning;