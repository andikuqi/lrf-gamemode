#define RESPAWN_TIME 60 // Vehicle respawn time

#undef MAX_PLAYERS
	#define MAX_PLAYERS 421

#undef MAX_VEHICLES
	#define MAX_VEHICLES 1600

//=== Bind Protection ===
#define BIND_LOCAL 	"127.0.0.1"
#define BIND_MAIN 	""

// === Anti Map Stealer ===
#define USE_ANTI_STEALER (true)
#if USE_ANTI_STEALER == true

#define DISALLOWED_ADDRESS "DA0E5085558CCACC88ECCA40C4CEC49A9408EEE8"
native gpci(playerid, const serial[], maxlen);

#endif

//=== Test server Config ===
//Values: 	0 = NORMAL
//			1 = TEST SERVER on host
// 			2 = TEST SERVER on local machine

#define TEST_SERVER 0

#if TEST_SERVER == 0
	#define IRC
	#define IRC_SERVER  	"irc.sa-irc.com"
	#define IRC_PORT    6667
	#define IRC_REALNAME    "CHANGEME"
	#define IRC_HOSTNAME    "CHANGEME"
	#define IRC_CHANNEL     "#CHANGEME.echo"
	#define IRC_aCHANNEL    "#CHANGEME.staff"
	#define IRC_BOT_1_NAME  "CHANGEME-1"
	#define IRC_BOT_2_NAME  "CHANGEME-2"
	#define IRC_BOT_3_NAME  "CHANGEME-3"
	#define IRC_BOT_4_NAME  "CHANGEME-4"
	#define IRC_BOT_5_NAME  "CHANGEME-5"
	#define IRC_NICKSERV            "Nickserv"
	#define IRC_NOTICE_REGISTER 	"This nickname is registered."
	#define IRC_NOTICE_NOREGISTER   "Your nick isn't registered"
	#define IRC_NOTICE_PASSWORD_OK  "Password accepted"
	#define IRC_NOTICE_PASSWORD_NO  "Password incorrect"
	#define IRC_IDENTIFY_RAW        ""
	#define IRC_REGISTER_RAW        ""
	#define IRC_NOTICE_REGISTERED   "registered under your account"
#else
	#define IRC
	#define IRC_SERVER  	""
	#define IRC_PORT    6667
	#define IRC_REALNAME    ""
	#define IRC_HOSTNAME    ""
	#define IRC_CHANNEL     ""
	#define IRC_aCHANNEL    ""
	#define IRC_BOT_1_NAME  ""
	#define IRC_BOT_2_NAME  ""
	#define IRC_BOT_3_NAME  ""
	#define IRC_BOT_4_NAME  ""
	#define IRC_BOT_5_NAME  ""
	#define IRC_NICKSERV            "Nickserv"
	#define IRC_NOTICE_REGISTER 	"This nickname is registered."
	#define IRC_NOTICE_NOREGISTER   "Your nick isn't registered"
	#define IRC_NOTICE_PASSWORD_OK  "Password accepted"
	#define IRC_NOTICE_PASSWORD_NO  "Password incorrect"
	#define IRC_IDENTIFY_RAW        ""
	#define IRC_REGISTER_RAW        ""
	#define IRC_NOTICE_REGISTERED   "registered under your account"
#endif


#define MYSQL_HOST ""
#define MYSQL_USER ""	
#define MYSQL_DB   ""	
#define MYSQL_PASS ""	
//=== [IRC Vars] ===
#define MAX_BOTS (6)
new ircName[MAX_BOTS][16];
new	ircBot[MAX_BOTS];
new ircGroup;
new bool:ircBotConnected[MAX_BOTS],
	bool:ircBotInChannel[MAX_BOTS],
	bool:ircIdentified[MAX_BOTS];

