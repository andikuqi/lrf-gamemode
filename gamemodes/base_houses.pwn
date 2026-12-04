//==============================================================================
//                         Server Houses
//==============================================================================
#define INFORMATION_HEADER "{DB881A}Server: {15D4ED}Houses"
#define LABELTEXT1 ""LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}No Owner\n"LB_E"House Value: {F6F6F6}$%s\n"LB_E"For Sale: {F6F6F6}Yes\n"LB_E"House ID: "ORANGE_E"%d"
#define LABELTEXT2 ""LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}%s\n"LB_E"House Value: {F6F6F6}$%s\n"LB_E"House Privacy: "GREEN_E"%s\n"LB_E"House ID: "ORANGE_E"%d"
#define LABELTEXT3 ""LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}%s\n"LB_E"House Value: {F6F6F6}$%s\n"LB_E"House Privacy: "GREEN_E"%s\n"LB_E"House ID: "ORANGE_E"%d\n"GREY_E"[House For Sale: "GREEN_E"$%s"GREY_E"]"

//==============================================================================
//                              Macros
//==============================================================================
new CMDSString[4000], IsInHouse[MAX_PLAYERS char];
//new bool: FALSE = false;

#define Answer(%0,%1,%2) (%0) == (1) ? (%1) : (%2)
#define IsPlayerInHouse(%0,%1) ((GetPVarInt(%0, "LastHouseCP") == (%1)) && (IsInHouse{%0} == (1))) ? (1) : (0)
#define ShowInfoBox(%0,%1,%2) do{CMDSString = ""; format(CMDSString, 1000, %1, %2); ShowPlayerDialog(%0, HOUSEMENU-1, DIALOG_STYLE_MSGBOX, INFORMATION_HEADER, CMDSString, "Close", "");}while(FALSE)
#define GameTextEx(%0,%1,%2,%3,%4) do{CMDSString = ""; format(CMDSString, 1000, %3, %4); GameTextForPlayer(%0, CMDSString, %1, %2);}while(FALSE)
#define Loop(%0,%1,%2) for(new %0 = %2; %0 < %1; %0++)
#define TYPE_OUT (0)
#define TYPE_INT (1)

//==============================================================================
//                              COLORS
//==============================================================================
#define COLOR_INFO			   			0x00CC33FF
#define COLOR_DIALOG                    0xF6F6F6AA
//==============================================================================
#define DC_SAMP         				"{F6F6F6}"
#define DC_DIALOG 						"{F6F6F6}"
#define DC_ERROR 						"{FF0000}"
#define DC_ADMIN 						"{CC00CC}"
#define DC_INFO 						""LB_E""


//==============================================================================
//                              Configuration
//==============================================================================
#define MAX_HOUSES 					3000 // Max houses created
#define HOUSE_VIP_URL				"www.lastridefreeroam.site/vip"
#define MAX_HOUSE_INTERIORS         300 // Max house interiors created
#define MAX_HOUSES_OWNED    		1 // Max houses owned per player
#define HOUSEMENU 					2170 // Dialog ID

//------------------------------------------------------------------------------
#define GH_USE_MAPICONS 			true  // true = use mapicons | false = do not use mapicons
#define GH_USE_CPS 					false  // true = use checkpoints | false = use pickups
#define GH_HINTERIOR_UPGRADE 		true  // true = allow players to upgrade their house interior | false = do not allow players to upgrade their house interior
#define GH_USE_HOUSESTORAGE 		true  // true = allow players to use the house storage | false = do not allow players to use the house storage
#define SPAWN_IN_HOUSE 				true  // true = players will spawn in their house on their first spawn | false = players will not spawn in their house on their first spawn
#define CASE_SENSETIVE              true  // true = ignore case sensetive in strcmp | false = do not ignore case sensetive in strcmp
#define GH_ALLOW_BREAKIN            true  // true = allow players to breakin to houses | false = do not allow players to breakin to houses
#define GH_GIVE_WANTEDLEVEL         true  // true = increase the players wanted level when they either attempt to breakin/rob a house or they succeed in doing so | false = do not increase the players wanted level when they either attempt to breakin/rob a house or they succeed in doing so
#define GH_ALLOW_HOUSEROBBERY       true // true = allow players to rob houses | false = do not allow players to rob houses
#define GH_SAVE_ADMINWEPS 			false // true = save admin weapons (f.ex: minigun, grenades, RPG) | false = do not save admin weapons (f.ex: minigun, grenades, RPG)
#define GH_USE_WEAPONSTORAGE 		true // true = allow players to store weapons in their house | false = do not allow players to store weapons in their house
#define GH_ALLOW_HOUSETELEPORT      true // true = allow players to teleport to their house using /myhouses | false = do not allow players to teleport to their house using /myhouses
//------------------------------------------------------------------------------
#define HOUSEFILE_LENGTH      		40
#define INTERIORFILE_LENGTH   		30
#define MIN_HOUSE_VALUE             1 // Min house value of a house (ofc prices will change when a house is bought/sold nearby)
#define MAX_HOUSE_VALUE             1000000000 // Max house value of a house (ofc prices will change when a house is bought/sold nearby)
#define E_MAX_HOUSES_OWNEDUSE_VALUE 25000000 // Max house value of a house (ofc prices will change when a house is bought/sold nearby)
#define MIN_HINT_VALUE      		10000 // Min house interior value
#define MAX_HINT_VALUE      		50000000 // Max house interior value
#define HOUSE_ROBBERY_PERCENT       25 // How many percent of the cash in the house storage will be robbed?
#define MAX_MONEY_ROBBED            500000 // Max money you can rob from a house.
#define HSPAWN_TIMER_RATE   		500 // After how long will the timer call the spawn in house function? (in ms)
#define MICON_VD 					160.0 // Map icon visible range (drawdistance).
#define TEXTLABEL_DISTANCE 			30.0 // 3D text visible range (drawdistance)
#define TEXTLABEL_TESTLOS 			1 // 1 makes the 3D text label visible trough walls.
#define PICKUP_MODEL_OUT 			1273 // Pickup model ID which shows up OUTSIDE the house.
#define PICKUP_MODEL_INT 			1318 // Pickup model ID which shows up INSIDE the house.
#define PICKUP_TYPE                 1 // The pickup type if you decide to not use checkpoints
#define MAX_VISIT_TIME              1 // The max time the player can be visiting in (In Minutes).
#define TIME_BETWEEN_VISITS         2 // The time the player have to wait before previewing a new house interior (In minutes).
#define TIME_BETWEEN_BREAKINS       5 // The time the player have to wait before attempting to breakin to a house again (In minutes).
#define TIME_BETWEEN_ROBBERIES      10 // The time the player have to wait before attempting to rob a house again (In minutes).
#define HOUSE_SELLING_PROCENT   	75 // The amount of the house value the player will get when the house is sold.

#define MAX_HOUSE_NAME              70 // Max length of a house name
#define MIN_HOUSE_NAME              1 // Min length of a house name
#define MAX_HINT_NAME              	35 // Max length of a house interior name
#define MIN_HINT_NAME              	4 // Min length of a house interior name
#define MAX_HOUSE_PASSWORD          35 // Max length of a house password
#define MIN_HOUSE_PASSWORD          4 // Min length of a house password
#define MAX_ZONE_NAME 				28 // Max length of a zone name

#define INVALID_HOWNER_NAME         "INVALID_PLAYER_ID"// The "name" of the house owner when there is no owner of the house
#define DEFAULT_HOUSE_NAME          ""GREY2_E"House For Sale!" // The default name when a house is created/sold


//------------------------------------------------------------------------------
new Iterator:Houses<MAX_HOUSES>;
new Text3D:HouseLabel[MAX_HOUSES];
new pRentRefund[MAX_PLAYERS], pRentEnded[MAX_PLAYERS];
new Text:blankRadarTD;
new HousePickupOut[MAX_HOUSES];
new HousePickupInt[MAX_HOUSES];
new HousePickupDoor[MAX_HOUSES];
new HouseMIcon[MAX_HOUSES];
new Float:Xp, Float:Yp, Float:Zp, Float:Angle;

#define MAX_HOUSES_OWNED_LIST   8       // how many of your own can be listed
#define HPICK_SELL              8880    // which house to sell
#define HPICK_TELE              8881    // which house to go to

new pHousePick[MAX_PLAYERS][MAX_HOUSES_OWNED_LIST];
new pHousePickN[MAX_PLAYERS];

enum Data
{
	HouseID,
	HousePassword[40],
	HouseOwner,
	HouseName[80],
	HouseLocation[MAX_ZONE_NAME],
	Float:SpawnOutAngle,
	Float:CPOutX,
	Float:CPOutY,
	Float:CPOutZ,
	Float:SpawnOutX,
	Float:SpawnOutY,
	Float:SpawnOutZ,
	HouseValue,
	HouseStorage,
	HouseInterior,
	HouseForSale,
	Weapon[14],
	Ammo[14],
	HousePrivacy,
	HouseVIP,
	HouseRenter,
	HouseRentExpire,
	HouseAlarm,
	HouseCamera,
	HouseDog,
	UpgradedLock
}
enum hIntData
{
	IntName[30],
	IntInPlace,             // the room is really there; do not change worlds
	Float:IntSpawnX,
	Float:IntSpawnY,
	Float:IntSpawnZ,
	Float:IntSpawnAngle,
	Float:IntCPX,
	Float:IntCPY,
	Float:IntCPZ,
	IntInterior,
	IntValue,
	IntVIP,
	IntBlankMap,
	IntHidden,
	IntDoorHouse,
	Float:IntDoorX,
	Float:IntDoorY,
	Float:IntDoorZ,
	Float:IntDestX,
	Float:IntDestY,
	Float:IntDestZ,
	IntDestInt
}
new hInfo[MAX_HOUSES][Data], hIntInfo[MAX_HOUSE_INTERIORS][hIntData];


//==============================================================================
//                   SendClientMessage Messages
//==============================================================================
#define E_NO_HOUSES_OWNED "{F6F6F6}You do not own any houses."
#define I_HMENU "{F6F6F6}Type /housemenu (/hm) to access the house menu."
#define E_H_ALREADY_OWNED "{F6F6F6}This house is already owned by someone else."
#define E_INVALID_HPASS_LENGTH "{F6F6F6}Invalid house password length"
#define E_INVALID_HPASS "{F6F6F6}Invalid house password. You may not use this house password."
#define E_INVALID_HPASS_CHARS "{F6F6F6}Your house password contains illegal characters ("LB_E"percentage sign {F6F6F6}or "LB_E"~{F6F6F6})."
#define E_INVALID_HNAME_LENGTH "{F6F6F6}Invalid house name length."
#define E_INVALID_HNAME_CHARS "{F6F6F6}Your house name contains illegal characters ("LB_E"percentage sign {F6F6F6}or "LB_E"~{F6F6F6})."
#define I_HPASS_NO_CHANGE "{F6F6F6}Your house password remains the same."
#define I_HPASS_REMOVED "{F6F6F6}The house password for this house has been removed."
#define E_NOT_ENOUGH_PMONEY "{F6F6F6}You do not have that much money."
#define E_INVALID_AMOUNT "{F6F6F6}Invalid amount."
#define E_HSTORAGE_L_REACHED "{F6F6F6}You can not deposit this much money into your house storage. It can only hold up to "LB_E"$500,000,000{F6F6F6}."
#define E_NOT_ENOUGH_HSMONEY "{F6F6F6}You do not have that much money in your house storage."
#define E_INVALID_HPASS_CHARS2 "{F6F6F6}The entered house password contains illegal characters ("LB_E"percentage sign {F6F6F6}or "LB_E"~{F6F6F6})."
#define E_C_ACCESS_SE_HM "{F6F6F6}You can not access someone elses house menu."
#define E_NOT_IN_HOUSE "{F6F6F6}You need to be in a house to use this command."
#define E_NOT_HOWNER "{F6F6F6}You need to be the owner of a house to use this command."
#define E_INVALID_HID "{F6F6F6}Invalid house ID. This house ID does not exist."
#define E_VIPHOUSE "{F6F6F6}This house is reserved for premium players, check /vip for more info."
#define E_H_A_F_SALE "{F6F6F6}This house is already for sale. You can not sell it."
#define E_ALREADY_HAVE_HINTERIOR "{F6F6F6}You already have this house interior."
#define E_HINT_WAIT_BEFORE_VISITING "{F6F6F6}Please wait before visiting a house interior again."
#define I_WRONG_HPASS1 "{F6F6F6}You have failed to enter "LB_E"%s's {F6F6F6}house using the password "LB_E"%s{F6F6F6}."
#define I_WRONG_HPASS2 ""LB_E"%s (%d) {F6F6F6}has attempted to enter your house using the password "LB_E"%s{F6F6F6}."
#define I_CORRECT_HPASS1 "{F6F6F6}You have successfully entered "LB_E"%s's {F6F6F6}house using the password "LB_E"%s{F6F6F6}."
#define I_CORRECT_HPASS2 ""LB_E"%s (%d) {F6F6F6}has successfully entered your house using the password "LB_E"%s{F6F6F6}!"
#define E_TOO_MANY_HOUSES "{F6F6F6}Sorry, but there are already "LB_E"%d {F6F6F6}houses created.\nDelete one of the current ones or increase the limit in the script."
#define I_H_CREATED "{F6F6F6}House ID "LB_E"%d {F6F6F6}created..."
#define I_ALLH_DESTROYED "{F6F6F6}All houses removed. ("LB_E"%d {F6F6F6}in total)"
#define I_HSPAWN_CHANGED "{F6F6F6}You have changed the spawnposition and angle for house ID "LB_E"%d{F6F6F6}."
#define I_TELEPORT_MSG "{F6F6F6}You have teleported to house ID "LB_E"%d{F6F6F6}."
#define I_H_SOLD "{F6F6F6}You have sold house ID "LB_E"%d{F6F6F6}..."
#define I_H_PRICE_CHANGED "{F6F6F6}The value for house ID "LB_E"%d has been changed to "LB_E"$%d{F6F6F6}."
#define I_H_MOVED "{F6F6F6}You have relocated house ID %d!"
#define I_H_RELOADED "{F6F6F6}You have re-loaded house ID %d!"
#define I_H_DESTROYED "{F6F6F6}House ID "LB_E"%d {F6F6F6}destroyed..."
#define I_HINT_VISIT_OVER "{F6F6F6}Your visiting time is over.\nDo you want to buy the house interior "LB_E"%s {F6F6F6}for {32CD32}$%s{F6F6F6}?"
#define HMENU_SELL_HOUSE2 "{F6F6F6}Type in how much you want to sell your house for below:"
#define HMENU_CANCEL_HOUSE_SALE "{F6F6F6}Your house is no longer for sale."
#define HMENU_HSALE_CANCEL "{F6F6F6}Click "LB_E"\"Remove\" {F6F6F6}to cancel the house sale for this house."
#define E_H_NOT_FOR_SALE "{F6F6F6}This house is not for sale."
#define E_INVALID_HSELL_AMOUNT "{F6F6F6}Invalid amount. The price you want to sell your house for can not be higher than "LB_E"$"#MAX_HOUSE_VALUE" {F6F6F6}or lower than "LB_E"$"#MIN_HOUSE_VALUE"{F6F6F6}."
#define I_H_SET_FOR_SALE "{F6F6F6}You have successfully set your house "LB_E"%s {F6F6F6}for sale for "LB_E"$%d{F6F6F6}."
#define HSELL_BUY_DIALOG ""LB_E"Current House Owner: {F6F6F6}%s\n"LB_E"Current House Name: {F6F6F6}%s\n\nAre You Sure You Want To Buy This House For "LB_E"$%d{F6F6F6}?"
#define HSELLER_CONNECTED_MSG1 "{F6F6F6}Your house "LB_E"%s {F6F6F6}has been sold to "LB_E"%s (%d){F6F6F6}.\n"
#define HSELLER_CONNECTED_MSG2 ""LB_E"You receive: {F6F6F6}$%d\n"LB_E"House Storage: {F6F6F6}$%d\n"LB_E"House Price: {F6F6F6}$%d"
#define HSELLER_OFFLINE_MSG1 "{F6F6F6}Your house "LB_E"%s {F6F6F6}has been sold to "LB_E"%s {F6F6F6}while you were offline.\n"
#define HSELLER_OFFLINE_MSG2 ""LB_E"You receive: {F6F6F6}$%d\n"LB_E"House Storage: {F6F6F6}$%d\n"LB_E"House Price: {F6F6F6}$%d"
#define I_TO_PLAYERS_HSOLD "{F6F6F6}This house has been sold.\nYou have been automaticly kicked out from the house."
#define E_INVALID_HINT "{F6F6F6}Invalid house interior. Accepted house interiors are between "LB_E"0 {F6F6F6}and "LB_E""#MAX_HOUSE_INTERIORS"{F6F6F6}."
#define E_CMD_USAGE_CHANGEHINTSPAWN "Usage:{F6F6F6} /changehintspawn (house interior)"
#define E_CMD_USAGE_REMOVEHOUSE "Usage:{F6F6F6} /removehouse (houseid)"
#define E_CMD_USAGE_CREATEHINT "Usage:{F6F6F6} /createhint (value) (name)"
#define E_CMD_USAGE_REMOVEHINT "Usage:{F6F6F6} /removehint (house interior)"
#define E_CMD_USAGE_CREATEHOUSE "Usage:{F6F6F6} /createhouse (house value) (optional: house interior)"
#define E_CMD_USAGE_CHANGESPAWN "Usage:{F6F6F6} /changespawn (houseid)"
#define E_CMD_USAGE_GOTOHOUSE "Usage:{F6F6F6} /gotohouse (houseid)"
#define E_CMD_USAGE_SELLHOUSE "Usage:{F6F6F6} /sellhouse (houseid)"
#define E_CMD_USAGE_CHANGEPRICE "Usage:{F6F6F6} /changeprice (houseid) (price)"
#define E_CMD_USAGE_MOVEHOUSE "Usage:{F6F6F6} /movehouse (houseid)"
#define E_CMD_USAGE_RELOADHOUSE "Usage:{F6F6F6} /reloadhouse (houseid)"
#define E_CMD_USAGE_CHANGEALLPRICE "Usage:{F6F6F6} /changeallprices (price)"
#define E_INVALID_HINT_ID "{F6F6F6}Invalid house interior ID."
#define I_HINT_SPAWN_CHANGED "{F6F6F6}You have changed the spawn position and angel for house interior ID %d."
#define I_HINT_CREATED "{F6F6F6}House interior ID "LB_E"%d {F6F6F6}created...\n"LB_E"House Interior Value: {F6F6F6}$%d\n"LB_E"House Interior Name: {F6F6F6}%s"
#define E_TOO_MANY_HINTS "{F6F6F6}Sorry, but there are already "LB_E"%d {F6F6F6}house interiors created.\nDelete one of the current ones or increase the limit in the script."
#define E_INVALID_HINT_VALUE "{F6F6F6}Invalid house interior value. The value must be between "LB_E"$"#MIN_HINT_VALUE" {F6F6F6}and "LB_E"$"#MAX_HINT_VALUE"{F6F6F6}."
#define E_INVALID_HINT_LENGTH "{F6F6F6}Invalid house interior name length. The length must be between "LB_E""#MIN_HINT_NAME" {F6F6F6}and "LB_E""#MAX_HINT_NAME"{F6F6F6}."
#define I_HOWNER_HINFO_1 ""LB_E"House Name: %s\n"LB_E"House Location: {F6F6F6}%s\n"LB_E"Distance to house from you: {F6F6F6}%0.2f feet\n"
#define I_HOWNER_HINFO_2 ""LB_E"House Value: {00FF00}$%s\n"LB_E"House Storage: {00FF00}$%s\n"LB_E"House Privacy: %s\n"LB_E"House ID: {F6F6F6}#%d"
#define HMENU_ENTER_PASS ""LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}%s\n"LB_E"House Value: {F6F6F6}$%d\n"LB_E"House ID: {F6F6F6}%d\n\nEnter The Password For The House Below If You Wish To Enter:"
#define I_HINT_DEPOSIT1 "{F6F6F6}You have "LB_E"$%d {F6F6F6}in your house storage.\n\nType in the amount you want to deposit below:"
#define I_HINT_WITHDRAW1 "{F6F6F6}You have "LB_E"$%d {F6F6F6}in your house storage.\n\nType in the amount you want to withdraw below:"
#define I_HINT_DEPOSIT2 "{F6F6F6}You have successfully deposited "LB_E"$%d {F6F6F6}Into your house storage.\n"LB_E"Current Balance: {F6F6F6}$%d"
#define I_HINT_WITHDRAW2 "{F6F6F6}You have successfully withdrawn "LB_E"$%d {F6F6F6}From your house storage.\n"LB_E"Current Balance: {F6F6F6}$%d"
#define I_HINT_CHECKBALANCE "{F6F6F6}You have "LB_E"$%d {F6F6F6}in your house storage."
#define E_HINT_DOESNT_EXIST "{F6F6F6}Invalid house interior. This house interior does not exist."
#define HMENU_BUY_HOUSE "{F6F6F6}Do you want to buy this house for "LB_E"$%s{F6F6F6}?"
#define HMENU_BUY_HINTERIOR "{F6F6F6}Do you want to buy the house interior "LB_E"%s {F6F6F6}for "LB_E"$%d{F6F6F6}?"
#define HMENU_BUY_HINTERIORFREE "{F6F6F6}As a VIP member you can recieve the house interior %s for free, do you want this interior?"
#define HMENU_SELL_HOUSE "{F6F6F6}Are you sure you want to sell your house %s {F6F6F6}for {32CD32}$%s{F6F6F6}?"
#define I_SELL_HOUSE1_1 "{F6F6F6}You have successfully sold your house for {32CD32}$%s{F6F6F6}\n"
#define I_SELL_HOUSE1_2 ""LB_E"Selling Fee: {32CD32}$%s\n{F6F6F6}The {32CD32}$%s {F6F6F6}in your house storage has been transfered to your pocket."
#define I_SELL_HOUSE1_3 "\nThe "LB_E"$%s {F6F6F6}in your house storage has been transfered to your pocket."
#define I_SELL_HOUSE2 "{F6F6F6}You have successfully sold your house "LB_E"%s {F6F6F6}for {32CD32}$%s{F6F6F6}.\n"LB_E"Selling Fee: {32CD32}$%s"
#define I_SELL_HOUSE2_2 "{F6F6F6}You have successfully sold your house "LB_E"%s {F6F6F6}for "LB_E"$%s."
#define I_BUY_HOUSE "{F6F6F6}You have successfully bought this house for "LB_E"$%d{F6F6F6}!"
#define I_HPASSWORD_CHANGED "{F6F6F6}You have successfully set the house password to "LB_E"%s{F6F6F6}!"
#define I_HNAME_CHANGED "{F6F6F6}You have successfully set the house name to "LB_E"%s{F6F6F6}!"
#define I_VISITING_HOUSEINT "{F6F6F6}You're now visiting the house interior "LB_E"%s{F6F6F6}.\nThis house interior costs "LB_E"$%d{F6F6F6}.\nYour visit time will end in "LB_E"%d {F6F6F6}minute%s."
#define E_CANT_AFFORD_HINT1 "{F6F6F6}You can not afford to buy the house interior "LB_E"%s{F6F6F6}.\n"LB_E"House Interior Price: {F6F6F6}$%d\n"
#define E_CANT_AFFORD_HINT2 ""LB_E"You have: {F6F6F6}$%d\n"LB_E"You Need: {F6F6F6}$%d"
#define I_HINT_BOUGHT "{F6F6F6}You have bought the house interior "LB_E"%s {F6F6F6}for "LB_E"$%d."
#define I_HINT_BOUGHTFREE "{F6F6F6}As a VIP member, you have recieved the house interior "LB_E"%s {F6F6F6}for free."
#define I_HS_WEAPONS1 "{F6F6F6}You have successfully stored "LB_E"%d {F6F6F6}weapon%s in your house storage."
#define I_HS_WEAPONS2 "{F6F6F6}You have successfully received "LB_E"%d {F6F6F6}weapon%s from your house storage."
#define E_INVALID_HVALUE "{F6F6F6}Invalid house value. The house value must be between "LB_E"$"#MIN_HOUSE_VALUE" {F6F6F6}and "LB_E"$"#MAX_HOUSE_VALUE"{F6F6F6}."
#define I_HOPEN_FOR_VISITORS "{F6F6F6}You have successfully opened your house for visitors."
#define I_CLOSED_FOR_VISITORS1 "{F6F6F6}You have successfully closed your house for visitors.\n"LB_E"Total visitors kicked out: {F6F6F6}%d"
#define I_CLOSED_FOR_VISITORS2 ""LB_E"%s (%d) {F6F6F6}has closed their house for visitors. Automaticly exiting house..."
#define E_MAX_HOUSES_OWNED "{F6F6F6}You already own "LB_E"%d {F6F6F6}house(s). Sell one of them before buying another."
#define E_CANT_AFFORD_HOUSE "{F6F6F6}You can not afford to buy this house.\n"LB_E"House Value: {F6F6F6}$%d\n"LB_E"You Have: {F6F6F6}$%d\n"LB_E"You Need: {F6F6F6}$%d"
#define I_SUCCESSFULL_BREAKIN1_1 ""LB_E"%s (%d) {F6F6F6}has successfully broken into your house "LB_E"%s {F6F6F6}in "LB_E"%s{F6F6F6}."
#define I_SUCCESSFULL_BREAKIN1_2 "{F6F6F6}Someone has successfully broken into your house "LB_E"%s {F6F6F6}in "LB_E"%s{F6F6F6}."
#define I_SUCCESSFULL_BREAKIN2 "{F6F6F6}You have successfully broken into this house.\n"LB_E"House Name: %s\n"LB_E"House Owner: {%06x}%s"
#define E_FAILED_BREAKIN1_1 ""LB_E"%s (%d) {F6F6F6}has failed to breakin to your house "LB_E"%s {F6F6F6}in "LB_E"%s{F6F6F6}."
#define E_FAILED_BREAKIN1_2 "{F6F6F6}Someone has failed to breakin to your house "LB_E"%s {F6F6F6}in "LB_E"%s{F6F6F6}."
#define E_FAILED_BREAKIN2 "{F6F6F6}You have failed to breakin to this house.\n"LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}%s"
#define E_KICKED_NOT_IN_HOUSE "{F6F6F6}This player is not in your house."
#define I_KICKED_FROM_HOUSE1 "{F6F6F6}You have kicked out "LB_E"%s (%d) {F6F6F6}from your house."
#define I_KICKED_FROM_HOUSE2 "{F6F6F6}You have been kicked out from the house by "LB_E"%s (%d){F6F6F6}."
#define E_ALREADY_HAVE_HOUSEKEYS "{F6F6F6}You have already given the house keys for this house to this player."
#define I_HOUSEKEYS_RECIEVED_1 "{F6F6F6}You have given "LB_E"%s (%d) {F6F6F6}house keys to this house."
#define I_HOUSEKEYS_RECIEVED_2 "{F6F6F6}You have been given house keys to "LB_E"%s {F6F6F6}in "LB_E"%s {F6F6F6}by "LB_E"%s (%d){F6F6F6}."
#define E_DOESNT_HAVE_HOUSEKEYS "{F6F6F6}This player does not have the house keys for this house."
#define I_HOUSEKEYS_TAKEN_1 "{F6F6F6}You have taken away "LB_E"%s's (%d) {F6F6F6}house keys to this house."
#define I_HOUSEKEYS_TAKEN_2 ""LB_E"%s (%d) {F6F6F6}has taken away the house keys to his house "LB_E"%s {F6F6F6}in "LB_E"%s{F6F6F6}."
#define E_NONE_IN_HOUSE "{F6F6F6}There isn't anyone in your house."


forward bool:IsReservedInterior(iid);

stock Float:DistanceToPoint(Float:X1, Float:Y1, Float:Z1, Float:X2, Float:Y2, Float:Z2) return Float:floatsqroot(((X2 - X1) * (X2 - X1)) + ((Y2 - Y1) * (Y2 - Y1)) + ((Z2 - Z1) * (Z2 - Z1)));

//##############################################################################
// 								      Callbacks
//##############################################################################
// Drops the preview and hands the house its own interior back, without
// touching where the player is standing.
//##############################################################################
// Where the player was standing when the look started. Any teleport -- /go,
// /htele, a minigame, a DM, a vip sign -- moves them out of this spot or into
// another interior or world, and that is what closes the view. Hooking every
// teleport in the script would have meant dozens of call sites, and one missed
// leaves the countdown running over somebody else's screen.
stock HouseLookAnchor(playerid, const tag[])
{
	new Float:x, Float:y, Float:z, key[24];

	GetPlayerPos(playerid, x, y, z);

	format(key, sizeof(key), "%sX", tag); SetPVarFloat(playerid, key, x);
	format(key, sizeof(key), "%sY", tag); SetPVarFloat(playerid, key, y);
	format(key, sizeof(key), "%sZ", tag); SetPVarFloat(playerid, key, z);
	format(key, sizeof(key), "%sI", tag); SetPVarInt(playerid, key, GetPlayerInterior(playerid));
	format(key, sizeof(key), "%sW", tag); SetPVarInt(playerid, key, GetPlayerVirtualWorld(playerid));
	return 1;
}

stock bool:HouseLookMoved(playerid, const tag[])
{
	new Float:x, Float:y, Float:z, key[24];

	format(key, sizeof(key), "%sI", tag);
	if(GetPlayerInterior(playerid) != GetPVarInt(playerid, key)) return true;

	format(key, sizeof(key), "%sW", tag);
	if(GetPlayerVirtualWorld(playerid) != GetPVarInt(playerid, key)) return true;

	GetPlayerPos(playerid, x, y, z);

	format(key, sizeof(key), "%sX", tag); x -= GetPVarFloat(playerid, key);
	format(key, sizeof(key), "%sY", tag); y -= GetPVarFloat(playerid, key);
	format(key, sizeof(key), "%sZ", tag); z -= GetPVarFloat(playerid, key);

	// Generous enough to walk the whole interior, tight enough that any
	// teleport lands outside it.
	if(((x * x) + (y * y) + (z * z)) > (150.0 * 150.0)) return true;
	return false;
}

stock ClearHousePreview(playerid)
{
	new h = GetPVarInt(playerid, "LastHouseCP");

	if(GetPVarInt(playerid, "HousePrevTimer")) KillTimer(GetPVarInt(playerid, "HousePrevTimer"));
	DeletePVar(playerid, "HousePrevTimer");
	DeletePVar(playerid, "PrevSecs");
	DeletePVar(playerid, "HousePreview");
	DeletePVar(playerid, "IsHouseVisiting");

	hInfo[h][HouseInterior] = GetPVarInt(playerid, "OldHouseInt");
	DestroyHouseEntrance(h, TYPE_INT);
	CreateCorrectHouseExitCP(h);
	return h;
}

stock EndHousePreview(playerid, bool:announce)
{
	new h = ClearHousePreview(playerid);

	// Still inside, so walk them back into the room that belongs here.
	SetPlayerHouseInterior(playerid, h);

	if(announce) GameTextForPlayer(playerid, "~w~PREVIEW: ~r~CLOSED", 3000, 3);
	return 1;
}

// A free look inside a house that is still on the market, for players who do
// not own one yet. Runs on its own clock so it cannot collide with the admin
// interior preview above.
stock EndHouseView(playerid, bool:announce)
{
	if(GetPVarInt(playerid, "HouseViewTimer")) KillTimer(GetPVarInt(playerid, "HouseViewTimer"));
	DeletePVar(playerid, "HouseViewTimer");
	DeletePVar(playerid, "ViewSecs");
	DeletePVar(playerid, "HouseViewing");

	if(announce) GameTextForPlayer(playerid, "~w~VIEW: ~r~CLOSED", 3000, 3);
	return 1;
}

function HouseViewTick(playerid)
{
	if(GetPVarInt(playerid, "HouseViewing") == 0 || IsInHouse{playerid} == 0)
		return EndHouseView(playerid, false);

	// The position worth comparing against is the one they settle on, not the
	// one they were teleported to a moment before they finished dropping. It
	// is taken on the first tick, and the walked-off check waits that one turn.
	new bool:landed = (GetPVarInt(playerid, "ViewSecs") >= 60);
	if(landed) HouseLookAnchor(playerid, "HView");

	// Teleported away mid-look, so shut it down where they now are.
	if(!landed && HouseLookMoved(playerid, "HView"))
	{
		IsInHouse{playerid} = 0;
		HouseMusic_OnLeave(playerid);
		return EndHouseView(playerid, true);
	}

	new left = GetPVarInt(playerid, "ViewSecs") - 1;

	if(left <= 0)
	{
		new h = GetPVarInt(playerid, "LastHouseCP");
		EndHouseView(playerid, false);
		ExitHouse(playerid, h);
		GameTextForPlayer(playerid, "~w~VIEW: ~r~CLOSED", 3000, 3);
		return 1;
	}

	SetPVarInt(playerid, "ViewSecs", left);

	new vwstr[48];
	format(vwstr, sizeof(vwstr), "~y~~h~VIEWING: %d", left);
	GameTextForPlayer(playerid, vwstr, 1100, 3);
	return 1;
}

// Ticks once a second so the player can see how much preview time is left.
function HousePreviewTick(playerid)
{
	// Same landing delay as the viewing timer above.
	if(GetPVarInt(playerid, "PrevSecs") >= 60)
	{
		HouseLookAnchor(playerid, "HPrev");
		SetPVarInt(playerid, "PrevSecs", 59);
		return 1;
	}

	new left = GetPVarInt(playerid, "PrevSecs") - 1;

	if(GetPVarInt(playerid, "HousePreview") == 0)
	{
		KillTimer(GetPVarInt(playerid, "HousePrevTimer"));
		DeletePVar(playerid, "HousePrevTimer");
		DeletePVar(playerid, "PrevSecs");
		return 1;
	}

	// Same rule as the house view: leaving the room ends the preview.
	if(HouseLookMoved(playerid, "HPrev"))
	{
		ClearHousePreview(playerid);
		GameTextForPlayer(playerid, "~w~PREVIEW: ~r~CLOSED", 3000, 3);
		return 1;
	}

	if(left <= 0)
	{
		KillTimer(GetPVarInt(playerid, "HousePrevTimer"));
		DeletePVar(playerid, "HousePrevTimer");
		DeletePVar(playerid, "PrevSecs");
		HouseVisiting(playerid);
		return 1;
	}

	SetPVarInt(playerid, "PrevSecs", left);

	new pvstr[48];
	format(pvstr, sizeof(pvstr), "~y~~h~Previewing: %d", left);
	GameTextForPlayer(playerid, pvstr, 1100, 3);
	return 1;
}

function HouseVisiting(playerid)
{
	new string[200], tmpstring[50];
	GetPVarString(playerid, "HousePrevName", tmpstring, 50);
	format(string, sizeof(string), I_HINT_VISIT_OVER, tmpstring, ToCurrency(GetPVarInt(playerid, "HousePrevValue")));
	ShowPlayerDialog(playerid, HOUSEMENU+17, DIALOG_STYLE_MSGBOX, INFORMATION_HEADER, string, "Buy", "Cancel");
	return 1;
}


function HouseSpawning(playerid)
{
	new houses, tmpName[24];
	GetPlayerName(playerid, tmpName, sizeof tmpName);
	foreach(new h : Houses)
	{
        
			if(hInfo[h][HouseOwner] == pRegID[playerid])
			{
				houses++;
				if(houseID[playerid] != -1)
				{
					SetPlayerHouseInterior(playerid, houseID[playerid]);
				}
				else SetPlayerHouseInterior(playerid, h);

				SetPVarInt(playerid, "LastHouseCP", h);
				if(GetPVarInt(playerid, "houseChecked") != h)
				{
					SetPVarInt(playerid, "houseChecked", h);
					format(query, sizeof(query), "UPDATE houses SET last_visited=UNIX_TIMESTAMP() WHERE house_id=%d", hInfo[h][HouseID]);
					MySQL_updateQuery(query);
				}
				break;
			}
		
	}
	if(houses == 0)
	{
		SendClientMessage(playerid, COLOR_YELLOW, " INFO: "RED_E"Your house has been sold due to inactivity.");
		SendClientMessage(playerid, COLOR_YELLOW, ""LB2_E" You have spawned at Abandoned Airport.");
		SetPlayerPosition(playerid, 396.9685,2552.2439,19.8588,181.5505);
		pSpawnPlace[playerid] = -1;
		houseID[playerid] = -1;
		format(query, sizeof(query), "UPDATE players SET spawnplace=-1,house_id=-1 WHERE reg_id=%d", pRegID[playerid]);
		MySQL_updateQuery(query);

	}
}
function LoadHouseData()
{
	new h,
	s[32],
	Cache:housecache;
	housecache = cache_save();
	for(new i = 0, r = cache_num_rows(); i < r; i++)	
	{
		cache_set_active(housecache);
		h = GetFreeHouseSlot();
		if(h == -1) break;
		hInfo[h][HouseID] = cache_get_field_content_int(i, "house_id");
		cache_get_field_content(i, "hname", hInfo[h][HouseName], g_SQL_handle, 80);
		cache_get_field_content(i, "hlocation", hInfo[h][HouseLocation], g_SQL_handle, MAX_ZONE_NAME);
		cache_get_field_content(i, "hpass", hInfo[h][HousePassword], g_SQL_handle, 40);
		hInfo[h][HouseOwner] = cache_get_field_content_int(i, "howner");
		hInfo[h][SpawnOutX] = cache_get_field_content_float(i, "x");
		hInfo[h][SpawnOutY] = cache_get_field_content_float(i, "y");
		hInfo[h][SpawnOutZ] = cache_get_field_content_float(i, "z");
		hInfo[h][SpawnOutAngle] = cache_get_field_content_float(i, "a");
		hInfo[h][CPOutX] = cache_get_field_content_float(i, "cpx");
		hInfo[h][CPOutY] = cache_get_field_content_float(i, "cpy");
		hInfo[h][CPOutZ] = cache_get_field_content_float(i, "cpz");
		hInfo[h][HouseValue] = cache_get_field_content_int(i, "hvalue");
		hInfo[h][HouseStorage] = cache_get_field_content_int(i, "hstorage");
		hInfo[h][HouseInterior] = cache_get_field_content_int(i, "hint");
		hInfo[h][HousePrivacy] = cache_get_field_content_int(i, "hprivacy");
		hInfo[h][HouseVIP] = cache_get_field_content_int(i, "hvip");
		hInfo[h][HouseRenter] = cache_get_field_content_int(i, "hrenter");
		hInfo[h][HouseRentExpire] = cache_get_field_content_int(i, "hrentexpire");
		hInfo[h][HouseForSale] = cache_get_field_content_int(i, "hforsale");
		cache_get_field_content(i, "name", s);
		CreateCorrectHouseExitCP(h);
		new labeltext[300];
		if(hInfo[h][HouseOwner] == 0)
		{
			BuildHouseLabel(h, labeltext, sizeof(labeltext));
			HouseMIcon[h] = 0;
			HousePickupOut[h] = CreateDynamicPickup(GetHousePickupModel(h), PICKUP_TYPE, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ], 0, 0, -1, 30.0);
		}
		else
		{
			if(hInfo[h][HouseForSale] != 0)
			{
				BuildHouseLabel(h, labeltext, sizeof(labeltext));
				HouseMIcon[h] = 0;
				HousePickupOut[h] = CreateDynamicPickup(GetHousePickupModel(h), PICKUP_TYPE, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ], 0, 0, -1, 30.0);
			}
			else
			{
				BuildHouseLabel(h, labeltext, sizeof(labeltext));
				HouseMIcon[h] = 0;
				HousePickupOut[h] = CreateDynamicPickup(GetHousePickupModel(h), PICKUP_TYPE, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ], 0, 0, -1, 30.0);
			}
		}
		HouseLabel[h] = CreateDynamic3DTextLabel(labeltext, COLOR_GREEN, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ]+0.7, TEXTLABEL_DISTANCE, .testlos = 1, .worldid = 0, .interiorid = 0);

		Iter_Add(Houses, h);
		h++;
	}
	cache_delete(housecache);
	// DEBUG
	
	return 1;
}

stock Float:GetPosInFrontOfPlayer(playerid, &Float:x, &Float:y, Float:distance)
{
	new Float:a;
	GetPlayerPos(playerid, x, y, a);
	switch(IsPlayerInAnyVehicle(playerid))
	{
		case 0: GetPlayerFacingAngle(playerid, a);
		case 1: GetVehicleZAngle(GetPlayerVehicleID(playerid), a);
	}
	x += (distance * floatsin(-a, degrees));
	y += (distance * floatcos(-a, degrees));
	return a;
}

stock CreateBlankRadarTD()
{
	blankRadarTD = TextDrawCreate(40.0, 304.0, "_");
	TextDrawUseBox(blankRadarTD, 1);
	TextDrawBoxColor(blankRadarTD, 0x000000FF);
	TextDrawBackgroundColor(blankRadarTD, 0x000000FF);
	TextDrawTextSize(blankRadarTD, 158.0, 0.0);
	TextDrawLetterSize(blankRadarTD, 0.0, 10.8);
	TextDrawFont(blankRadarTD, 1);
	TextDrawSetShadow(blankRadarTD, 0);
	TextDrawSetOutline(blankRadarTD, 0);
	TextDrawColor(blankRadarTD, 0x000000FF);
	return 1;
}

stock UpdateHouseRadar(playerid, houseid, bool:inside)
{
	if(inside && hIntInfo[hInfo[houseid][HouseInterior]][IntBlankMap])
	{
		TextDrawShowForPlayer(playerid, blankRadarTD);
		SetPVarInt(playerid, "RadarBlanked", 1);
	}
	else if(GetPVarInt(playerid, "RadarBlanked"))
	{
		TextDrawHideForPlayer(playerid, blankRadarTD);
		DeletePVar(playerid, "RadarBlanked");
	}
	return 1;
}

stock LoadHouses()
{
	mysql_tquery(g_SQL_handle, "SELECT int_id,int_name,intx,inty,intz,inta,cpx,cpy,cpz,interior,value,intvip,intblankmap,inthidden,intdoorhouse,doorx,doory,doorz,destx,desty,destz,destint,inplace FROM interiors ORDER BY int_id", "LoadHouseInteriorData");
	mysql_tquery(g_SQL_handle, "SELECT a.*, b.name FROM houses a LEFT JOIN players b ON a.howner = b.reg_id", "LoadHouseData");
	//mysql_tquery(g_SQL_handle, "SELECT * FROM houses ORDER BY house_id ASC", "LoadHouseData");
}

function LoadHouseInteriorData()
{
	// int_id is the slot.
	//
	// This used to fill hIntInfo[] by row position, so the array slot and the
	// interior's own id only agreed while the ids ran 0,1,2,... unbroken. One
	// missing row and every interior after it slid down a slot on the next
	// restart -- and since a house stores the SLOT, every house above the gap
	// opened a different room. Nobody changed those interiors; the floor moved
	// under them.
	//
	// Now the row with int_id 12 is always hIntInfo[12]. A gap is an empty
	// slot, which costs nothing, and a house's stored number keeps meaning the
	// same room for good.
	new row, hint;

	new prows = cache_get_row_count();

	printf("[HOUSES] %d of %d interiors in use.", prows, MAX_HOUSE_INTERIORS);

	while( row < prows )
	{
		hint = cache_get_field_content_int(row, "int_id");

		if(hint < 0 || hint >= MAX_HOUSE_INTERIORS)
		{
			printf("[HOUSES] interior int_id %d is outside the array and was not loaded.", hint);

			row++;
			continue;
		}

		cache_get_field_content(row, "int_name", hIntInfo[hint][IntName], 30);
		hIntInfo[hint][IntSpawnX] = cache_get_field_content_float(row, "intx");
		hIntInfo[hint][IntSpawnY] = cache_get_field_content_float(row, "inty");
		hIntInfo[hint][IntSpawnZ] = cache_get_field_content_float(row, "intz");
		hIntInfo[hint][IntSpawnAngle] = cache_get_field_content_float(row, "inta");
		hIntInfo[hint][IntVIP] = cache_get_field_content_int(row, "intvip");
		hIntInfo[hint][IntInPlace] = cache_get_field_content_int(row, "inplace");
		hIntInfo[hint][IntBlankMap] = cache_get_field_content_int(row, "intblankmap");
		hIntInfo[hint][IntHidden] = cache_get_field_content_int(row, "inthidden");
		hIntInfo[hint][IntDoorHouse] = cache_get_field_content_int(row, "intdoorhouse");
		hIntInfo[hint][IntDoorX] = cache_get_field_content_float(row, "doorx");
		hIntInfo[hint][IntDoorY] = cache_get_field_content_float(row, "doory");
		hIntInfo[hint][IntDoorZ] = cache_get_field_content_float(row, "doorz");
		hIntInfo[hint][IntDestX] = cache_get_field_content_float(row, "destx");
		hIntInfo[hint][IntDestY] = cache_get_field_content_float(row, "desty");
		hIntInfo[hint][IntDestZ] = cache_get_field_content_float(row, "destz");
		hIntInfo[hint][IntDestInt] = cache_get_field_content_int(row, "destint");
		hIntInfo[hint][IntCPX] = cache_get_field_content_float(row, "cpx");
		hIntInfo[hint][IntCPY] = cache_get_field_content_float(row, "cpy");
		hIntInfo[hint][IntCPZ] = cache_get_field_content_float(row, "cpz");
		hIntInfo[hint][IntInterior] = cache_get_field_content_int(row, "interior");
		hIntInfo[hint][IntValue] = cache_get_field_content_int(row, "value");


		// Asked for by name: it stands in Los Santos at ground level and the
		// map under it is the real one.
		if(!strcmp(hIntInfo[hint][IntName], "Custom Interior 6", true))
		{
			hIntInfo[hint][IntInterior] = 0;
			printf("[HOUSES] Custom Interior 6 kept on interior 0 -- it has a real map under it.");
		}
		else if(hIntInfo[hint][IntInterior] == 0
			&& (hIntInfo[hint][IntSpawnZ] < -10.0 || hIntInfo[hint][IntSpawnZ] > 500.0))
		{
			hIntInfo[hint][IntInterior] = 1;
			printf("[HOUSES] %s built by hand -- given a blank radar.", hIntInfo[hint][IntName]);
		}

		// The mansion was built off the east edge of the map, where the client
		// will not draw a pickup. Its objects moved; these move with them.
		if(!strcmp(hIntInfo[hint][IntName], "Mafia Mansion", true) && hIntInfo[hint][IntSpawnX] > 3000.0)
		{
			hIntInfo[hint][IntSpawnX] -= 3200.0; hIntInfo[hint][IntSpawnY] += 1930.0; hIntInfo[hint][IntSpawnZ] -= 1090.0;
			hIntInfo[hint][IntCPX] -= 3200.0; hIntInfo[hint][IntCPY] += 1930.0; hIntInfo[hint][IntCPZ] -= 1090.0;

			new q[220];
			mysql_format(g_SQL_handle, q, sizeof(q), "UPDATE interiors SET intx=%f,inty=%f,intz=%f,cpx=%f,cpy=%f,cpz=%f WHERE int_name='Mafia Mansion'",
				hIntInfo[hint][IntSpawnX], hIntInfo[hint][IntSpawnY], hIntInfo[hint][IntSpawnZ],
				hIntInfo[hint][IntCPX], hIntInfo[hint][IntCPY], hIntInfo[hint][IntCPZ]);

			mysql_query(g_SQL_handle, q, false);
			print("[HOUSES] Mafia Mansion moved back inside the map.");
		}
		row++;
	}
	return 1;
}
//==============================================================================
// GetOwnedHouses(playerid);
// This function is used to find out how many houses a player owns
//==============================================================================
stock GetOwnedHouses(playerid)
{
	new tmpcount;
	foreach(new h : Houses)
	{
		if(hInfo[h][HouseOwner] == pRegID[playerid])
		{
			tmpcount++;
		}
		
	}
	return tmpcount;
}

//==============================================================================
// ReturnPlayerHouseID(playerid, houseslot);
// This function is used to return the house id from a players house 'slot'
// Example: ReturnPlayerHouseID(playerid, 0);
// Would return for example house ID 500.
//==============================================================================
stock ReturnPlayerHouseID(playerid, houseslot)
{
	new tmpcount;
	if(houseslot < 1 && houseslot > MAX_HOUSES_OWNED) return -1;
	foreach(new h : Houses)
	{
        
			if(hInfo[h][HouseOwner] == pRegID[playerid])
			{
				tmpcount++;
				if(tmpcount == houseslot)
				{
					return h;
				}
			}
		
	}
	return -1;
}

stock UnloadHouses()
{
	foreach(new h : Houses)
	{
		DestroyHouseEntrance(h, TYPE_OUT);
		DestroyHouseEntrance(h, TYPE_INT);
		DestroyDynamicMapIcon(HouseMIcon[h]);
		DestroyDynamic3DTextLabel(HouseLabel[h]);
	}
	Iter_Clear(Houses);
	return 1;
}

// The world a house's inside lives in. An in-place house has no inside of its
// own -- it is a room in the open world, and everything about it stays there.
// Adds the in-place column the first time this build runs, and never again.
stock HouseInPlaceColumn()
{
	mysql_query(g_SQL_handle,
		"SELECT COUNT(*) AS n FROM information_schema.COLUMNS 		 WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'interiors' AND COLUMN_NAME = 'inplace'", true);

	if(cache_get_field_content_int(0, "n")) return 0;

	mysql_query(g_SQL_handle, "ALTER TABLE interiors ADD COLUMN inplace TINYINT NOT NULL DEFAULT 0", false);
	print("[HOUSES] interiors.inplace added.");
	return 1;
}

stock HouseInsideWorld(houseid)
{
	new _int = hInfo[houseid][HouseInterior];

	if(hIntInfo[_int][IntInPlace]) return 0;
	return (houseid + 1000);
}

stock CreateCorrectHouseExitCP(houseid)
{
	new _int = hInfo[houseid][HouseInterior];

	// An interior whose exit was never set would put an arrow at 0,0,0.
	if(hIntInfo[_int][IntCPX] == 0.0 && hIntInfo[_int][IntCPY] == 0.0)
	{
		HousePickupInt[houseid] = -1;
		HousePickupDoor[houseid] = 0;
		return 0;
	}

	HousePickupInt[houseid] = CreateDynamicPickup(PICKUP_MODEL_INT, PICKUP_TYPE, hIntInfo[_int][IntCPX], hIntInfo[_int][IntCPY], hIntInfo[_int][IntCPZ], HouseInsideWorld(houseid), hIntInfo[_int][IntInterior], -1, 90.0);

	// Optional inner door, only if this interior has one configured and this
	// is the house it was set up for.
	if((hIntInfo[_int][IntDoorX] != 0.0 || hIntInfo[_int][IntDoorY] != 0.0)
	   && (hIntInfo[_int][IntDoorHouse] == 0 || hIntInfo[_int][IntDoorHouse] == hInfo[houseid][HouseID]))
	{
		HousePickupDoor[houseid] = CreateDynamicPickup(PICKUP_MODEL_INT, PICKUP_TYPE, hIntInfo[_int][IntDoorX], hIntInfo[_int][IntDoorY], hIntInfo[_int][IntDoorZ], HouseInsideWorld(houseid), hIntInfo[_int][IntInterior], -1, 90.0);
	}
	else HousePickupDoor[houseid] = 0;
	return 1;
}

// True when a house points at an interior that has nothing in it.
//
// An interior row that never loaded leaves its spawn at 0,0,0, and the entry
// below teleports to whatever it finds. That is the fall through the world:
// the door works, the room does not exist, and the player drops out of the map
// with no way to tell what went wrong.
stock bool:HouseIntMissing(houseid)
{
	new i = hInfo[houseid][HouseInterior];

	if(i < 0 || i >= MAX_HOUSE_INTERIORS) return true;

	// Nothing at the origin is a real interior.
	if(hIntInfo[i][IntSpawnX] == 0.0 && hIntInfo[i][IntSpawnY] == 0.0) return true;

	return false;
}

stock SetPlayerHouseInterior(playerid, houseid)
{
	new _int = hInfo[houseid][HouseInterior];

	// Refused rather than dropped. Falling out of the world told nobody
	// anything; this names the house so the interior can be set.
	if(HouseIntMissing(houseid))
	{
		new m[144];

		format(m, sizeof(m), ""SERVER_INITIALS" "RED_E"House #%d has no interior set - tell an admin. You were not moved.",
			hInfo[houseid][HouseID]);

		SendClientMessage(playerid, COLOR_RED, m);

		printf("[HOUSES] house %d (id %d) points at interior %d, which is empty.",
			houseid, hInfo[houseid][HouseID], _int);
		return 0;
	}

	// Only capture on the way IN -- this also runs when switching interiors
	// while already inside, and the outside spot must not be overwritten then.
	if(IsInHouse{playerid} == 0)
	{
		new Float:pX, Float:pY, Float:pZ, Float:pA;
		GetPlayerPos(playerid, pX, pY, pZ);
		GetPlayerFacingAngle(playerid, pA);

		// Only a spot right by the door tells us anything about where outside
		// is. Arriving by /myh or /gohouse from across the map would otherwise
		// send the player back out at a height taken from wherever they stood.
		if(DistanceToPoint(pX, pY, pZ, hInfo[houseid][CPOutX], hInfo[houseid][CPOutY], hInfo[houseid][CPOutZ]) < 10.0)
		{
			SetPVarFloat(playerid, "hExitX", pX);
			SetPVarFloat(playerid, "hExitY", pY);
			SetPVarFloat(playerid, "hExitZ", pZ);
			SetPVarFloat(playerid, "hExitA", pA);
			SetPVarInt(playerid, "hExitSet", 1);
		}
		else DeletePVar(playerid, "hExitSet");
	}

	IsInHouse{playerid} = 1;
	HouseMusic_OnEnter(playerid, houseid);
	SetPlayerPos(playerid, hIntInfo[_int][IntSpawnX], hIntInfo[_int][IntSpawnY], hIntInfo[_int][IntSpawnZ]);

	// The floor of a room made of objects is not there yet on the first visit,
	// so they land knee-deep in it. Put back on it a moment later.
	SetTimerEx("settlePlayer", 900, false, "ifff", playerid,
		hIntInfo[_int][IntSpawnX], hIntInfo[_int][IntSpawnY], hIntInfo[_int][IntSpawnZ]);
	SetPlayerFacingAngle(playerid, hIntInfo[_int][IntSpawnAngle]);
	SetPlayerInterior(playerid, hIntInfo[_int][IntInterior]);
	SetPlayerVirtualWorld(playerid, HouseInsideWorld(houseid));
	SetCameraBehindPlayer(playerid);
	UpdateHouseRadar(playerid, houseid, true);
}

//==============================================================================
//                      CUSTOM HOUSE FUNCTIONS.
//==============================================================================
stock pNick(playerid)
{
	new GHNick[MAX_PLAYER_NAME];
	GetPlayerName(playerid, GHNick, MAX_PLAYER_NAME);
	return GHNick;
}

stock ReturnProcent(Float:amount, Float:procent) return floatround(((amount / 100) * procent));


stock GetTotalHouses() return Iter_Count(Houses);
stock UpdateHouseText(houseid)
{
	new labeltext[300];
	BuildHouseLabel(houseid, labeltext, sizeof(labeltext));
	UpdateDynamic3DTextLabelText(HouseLabel[houseid], COLOR_GREEN, labeltext);

	// The entrance icon has to follow the house's new state too.
	DestroyHouseEntrance(houseid, TYPE_OUT);
	HousePickupOut[houseid] = CreateDynamicPickup(GetHousePickupModel(houseid), PICKUP_TYPE, hInfo[houseid][CPOutX], hInfo[houseid][CPOutY], hInfo[houseid][CPOutZ], 0, 0, -1, 30.0);
	return 1;
}
stock AddS(amount)
{
	new returnstring[2];
	format(returnstring, 2, "");
	if(amount != 1 && amount != -1)
	{
		format(returnstring, 2, "s");
	}
	return returnstring;
}

stock GetSecondsBetweenAction(action) return floatround(floatdiv((GetTickCount() - action), 1000), floatround_tozero);

stock DestroyHouseEntrance(houseid, type)
{
	if(type == TYPE_OUT) { DestroyDynamicPickup(HousePickupOut[houseid]); }
	if(type == TYPE_INT)
	{
		DestroyDynamicPickup(HousePickupInt[houseid]);
		if(HousePickupDoor[houseid]) DestroyDynamicPickup(HousePickupDoor[houseid]);
		HousePickupDoor[houseid] = 0;
	}
	return 1;
}

stock ShowInfoBoxEx(playerid, COLOR, message[])
{
	new HugeAssString[1000];
	format(HugeAssString, sizeof(HugeAssString), "{%06x}%s", (COLOR >>> 8), message);
	return ShowPlayerDialog(playerid, (HOUSEMENU-1), DIALOG_STYLE_MSGBOX, INFORMATION_HEADER, HugeAssString, "Close", "");
}

stock RandomEx(min, max) return (random((max - min)) + min);
stock ExitHouse(playerid, houseid)
{
	if(GetPVarInt(playerid, "HouseViewing")) EndHouseView(playerid, true);

	// A preview borrows the house's interior, so anyone visiting has to come
	// out with the owner rather than be left standing in a swapped room.
	if(GetPVarInt(playerid, "HousePreview"))
	{
		ClearHousePreview(playerid);
		GameTextForPlayer(playerid, "~w~PREVIEW: ~r~CLOSED", 3000, 3);

		foreach(new gi : Player)
		{
			if(gi == playerid) continue;
			if(IsInHouse{gi} != 1) continue;
			if(GetPVarInt(gi, "LastHouseCP") != houseid) continue;

			// Only somebody who is also looking at the swapped room. Anyone
			// else is simply at home and staying there.
			if(!GetPVarInt(gi, "HousePreview")) continue;

			ExitHouse(gi, houseid);
			GameTextForPlayer(gi, "~w~PREVIEW: ~r~CLOSED", 3000, 3);
		}
	}

	IsInHouse{playerid} = 0;
	HouseMusic_OnLeave(playerid);
	UpdateHouseRadar(playerid, houseid, false);

	// The virtual world and interior have to change BEFORE the position is
	// set. Done the other way around the player lands on the outside coords
	// while the house's own virtual world is still the streamed one, so no
	// outside collision exists yet and they drop straight through the map.
	if(InDM[playerid] == 13) SetPlayerVirtualWorld(playerid, 20);
	else SetPlayerVirtualWorld(playerid, 0);
	SetPlayerInterior(playerid, 0);

	new Float:eX, Float:eY, Float:eZ, Float:eA;
	new bool:placed = false;

	if(GetPVarInt(playerid, "hExitSet") == 1)
	{
		// The spot they walked in from is guaranteed to be outside the
		// building, so use the direction from the door towards it -- but only
		// step 1.5 units along it, otherwise they land back on the entrance
		// pickup and walk straight into the house again.
		new Float:dx = GetPVarFloat(playerid, "hExitX") - hInfo[houseid][CPOutX];
		new Float:dy = GetPVarFloat(playerid, "hExitY") - hInfo[houseid][CPOutY];
		new Float:dist = floatsqroot((dx * dx) + (dy * dy));

		if(dist > 0.3)
		{
			// Where he was standing when he walked in, half a metre further
			// from the door. Two and a half metres out along that line was
			// landing people inside the wall when the door sits in a corner
			// -- but the spot he came from is ground somebody has already
			// stood on, so it cannot be inside anything.
			eX = GetPVarFloat(playerid, "hExitX") + ((dx / dist) * 0.5);
			eY = GetPVarFloat(playerid, "hExitY") + ((dy / dist) * 0.5);
			eZ = GetPVarFloat(playerid, "hExitZ");
			eA = GetPVarFloat(playerid, "hExitA");
			placed = true;
		}
		DeletePVar(playerid, "hExitSet");
	}

	if(!placed)
	{
		// No usable record of the way in (server restart while inside, spawned
		// straight into the house, ...) -- step out along the stored angle.
		eA = hInfo[houseid][SpawnOutAngle];
		eX = hInfo[houseid][CPOutX] + (2.5 * floatsin(-eA, degrees));
		eY = hInfo[houseid][CPOutY] + (2.5 * floatcos(-eA, degrees));
		eZ = hInfo[houseid][CPOutZ];
	}

	new Float:groundZ = eZ;
	MapAndreas_FindZ_For2DCoord(eX, eY, groundZ);
	if(groundZ > eZ && (groundZ - eZ) < 3.0) eZ = groundZ;

	SetPlayerPos(playerid, eX, eY, eZ + 0.3);
	SetPlayerFacingAngle(playerid, eA);
	SetCameraBehindPlayer(playerid);
	return 1;
}

//==============================================================================
//                          COMMANDS
//==============================================================================

#define HLIST_REGIONS   700
#define HLIST_AREAS     701
#define HLIST_HOUSES    702

#define MAX_HLIST_REGIONS   10
#define MAX_HLIST_AREAS     40
#define MAX_HLIST_HOUSES    60

// The wide region boxes at the tail of gSAZones. Tierra Robada needs two,
// so every region carries a second optional box (all-zero = unused).
enum e_hregion { HR_NAME[24], Float:HR_BOX[8] };
static const gHouseRegions[][e_hregion] =
{
	{"Los Santos",     {   44.60, -2892.90,  2997.00,  -768.00,     0.0,     0.0,     0.0,     0.0}},
	{"San Fierro",     {-2997.40, -1115.50, -1213.90,  1659.60,     0.0,     0.0,     0.0,     0.0}},
	{"Las Venturas",   {  869.40,   596.30,  2997.00,  2993.80,     0.0,     0.0,     0.0,     0.0}},
	{"Red County",     {-1213.90,  -768.00,  2997.00,   596.30,     0.0,     0.0,     0.0,     0.0}},
	{"Flint County",   {-1213.90, -2892.90,    44.60,  -768.00,     0.0,     0.0,     0.0,     0.0}},
	{"Bone County",    { -480.50,   596.30,   869.40,  2993.80,     0.0,     0.0,     0.0,     0.0}},
	{"Tierra Robada",  {-2997.40,  1659.60,  -480.50,  2993.80, -1213.90,  596.30, -480.50, 1659.60}},
	{"Whetstone",      {-2997.40, -2892.90, -1213.90, -1115.50,     0.0,     0.0,     0.0,     0.0}}
};

// Closing the buy/rent panel keeps it closed until the player walks off the
// entrance and comes back -- the pickup re-fires every couple of seconds
// otherwise and the panel pops straight back open.
new HMDismissed[MAX_PLAYERS];
new Float:HMDismissX[MAX_PLAYERS], Float:HMDismissY[MAX_PLAYERS];

stock DismissHouseMenu(playerid, houseid)
{
	new Float:pX, Float:pY, Float:pZ;
	GetPlayerPos(playerid, pX, pY, pZ);
	HMDismissed[playerid] = houseid;
	HMDismissX[playerid] = pX;
	HMDismissY[playerid] = pY;
	return 1;
}

stock bool:IsHouseMenuDismissed(playerid, houseid)
{
	if(HMDismissed[playerid] != houseid) return false;

	new Float:pX, Float:pY, Float:pZ;
	GetPlayerPos(playerid, pX, pY, pZ);

	new Float:dx = pX - HMDismissX[playerid], Float:dy = pY - HMDismissY[playerid];
	if(((dx * dx) + (dy * dy)) > (3.0 * 3.0))
	{
		HMDismissed[playerid] = 0;
		return false;
	}
	return true;
}

new hIntMap[MAX_PLAYERS][MAX_HOUSE_INTERIORS];
new hIntPage[MAX_PLAYERS];              // which page of them is being shown
new hIntRows[MAX_PLAYERS];              // and how many rows it has

#define HINT_PER_PAGE       25

// One page of the interiors a player may choose from. The rows are numbered
// from the top of the page, so the map from row to interior is rebuilt here
// every time and read straight back in the answer.
stock ShowIntUpgradeList(playerid, page)
{
    new total = 0;

    for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
    {
        if(isnull(hIntInfo[i][IntName])) continue;
        if(hIntInfo[i][IntHidden]) continue;
        total++;
    }

    new pages = (total + HINT_PER_PAGE - 1) / HINT_PER_PAGE;
    if(pages < 1) pages = 1;

    if(page < 0) page = pages - 1;
    if(page >= pages) page = 0;

    hIntPage[playerid] = page;

    new from = page * HINT_PER_PAGE, seen = 0, rows = 0, intline[140];

    CMDSString = "";
    strcat(CMDSString, ""LIME_E"Interior\t"LIME_E"Price\n");

    for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
    {
        if(isnull(hIntInfo[i][IntName])) continue;
        if(hIntInfo[i][IntHidden]) continue;

        if(seen++ < from) continue;
        if(rows >= HINT_PER_PAGE) break;

        hIntMap[playerid][rows] = i;
        rows++;

        new reqtag[40];
        reqtag[0] = EOS;

        if(hIntInfo[i][IntVIP] > 0)
        {
            new tierlabel[32];
            GetVipTierLabel(hIntInfo[i][IntVIP], tierlabel, sizeof(tierlabel));

            if(hIntInfo[i][IntVIP] == 5) format(reqtag, sizeof(reqtag), " %s", tierlabel);
            else format(reqtag, sizeof(reqtag), " %s+", tierlabel);
        }

        format(intline, sizeof(intline), ""WHITE_E"%s%s\t"LG_E"$%s\n",
            hIntInfo[i][IntName], reqtag, ToCurrency(hIntInfo[i][IntValue]));
        strcat(CMDSString, intline);
    }

    hIntRows[playerid] = rows;

    // The page turn is a row, so the buttons stay free for choosing and leaving.
    if(pages > 1)
    {
        format(intline, sizeof(intline), ""LG_E">> Next page\t"GREY_E"%d/%d\n", page + 1, pages);
        strcat(CMDSString, intline);
    }

    // Mode 2 is the one that charges, so it says so on the button.
    ShowPlayerDialog(playerid, HOUSEMENU+15, DIALOG_STYLE_TABLIST_HEADERS, INFORMATION_HEADER, CMDSString,
        (GetPVarInt(playerid, "HouseIntUpgradeMod") == 2) ? ("Buy") : ("Preview"), "Cancel");
    return 1;
}
new hlRegion[MAX_PLAYERS];
new hlZoneHouse[MAX_PLAYERS];
new hlMapRegion[MAX_PLAYERS][MAX_HLIST_REGIONS];
new hlMapArea[MAX_PLAYERS][MAX_HLIST_AREAS];
new hlMapHouse[MAX_PLAYERS][MAX_HLIST_HOUSES];

stock IsHouseInRegion(houseid, regionid)
{
	new Float:x = hInfo[houseid][CPOutX], Float:y = hInfo[houseid][CPOutY];

	if(x >= gHouseRegions[regionid][HR_BOX][0] && x <= gHouseRegions[regionid][HR_BOX][2] &&
	   y >= gHouseRegions[regionid][HR_BOX][1] && y <= gHouseRegions[regionid][HR_BOX][3]) return 1;

	if(gHouseRegions[regionid][HR_BOX][4] != 0.0 || gHouseRegions[regionid][HR_BOX][6] != 0.0)
	{
		if(x >= gHouseRegions[regionid][HR_BOX][4] && x <= gHouseRegions[regionid][HR_BOX][6] &&
		   y >= gHouseRegions[regionid][HR_BOX][5] && y <= gHouseRegions[regionid][HR_BOX][7]) return 1;
	}
	return 0;
}

stock ShowHouseRegions(playerid)
{
	new list[1200], entry[128], shown = 0;

	for(new r = 0; r < sizeof(gHouseRegions) && shown < MAX_HLIST_REGIONS; r++)
	{
		new count = 0, forsale = 0;
		foreach(new i : Houses)
		{
			if(!IsHouseInRegion(i, r)) continue;
			count++;
			if(hInfo[i][HouseOwner] == 0) forsale++;
		}
		if(count == 0) continue;

		hlMapRegion[playerid][shown] = r;
		shown++;
		format(entry, sizeof(entry), "{FFFFFF}%s\t{FFFFFF}%d house%s\t{00FF00}%d for sale\n", gHouseRegions[r][HR_NAME], count, (count == 1) ? ("") : ("s"), forsale);
		strcat(list, entry);
	}

	if(shown == 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "There are no houses on the map yet.");

	ShowPlayerDialog(playerid, HLIST_REGIONS, DIALOG_STYLE_TABLIST, ""ORANGE_E"server: "WHITE_E"Houses - Cities", list, "Select", "Close");
	return 1;
}

stock ShowHouseAreas(playerid, regionid)
{
	new list[2400], entry[128], shown = 0, title[64];
	hlRegion[playerid] = regionid;

	foreach(new i : Houses)
	{
		if(!IsHouseInRegion(i, regionid)) continue;

		// Skip areas already listed -- one entry per distinct area name.
		new dupe = 0;
		for(new k = 0; k < shown; k++)
		{
			if(!strcmp(hInfo[hlMapArea[playerid][k]][HouseLocation], hInfo[i][HouseLocation], false))
			{
				dupe = 1;
				break;
			}
		}
		if(dupe) continue;
		if(shown >= MAX_HLIST_AREAS) break;

		new count = 0, forsale = 0;
		foreach(new j : Houses)
		{
			if(!IsHouseInRegion(j, regionid)) continue;
			if(strcmp(hInfo[j][HouseLocation], hInfo[i][HouseLocation], false)) continue;
			count++;
			if(hInfo[j][HouseOwner] == 0) forsale++;
		}

		hlMapArea[playerid][shown] = i;
		shown++;
		format(entry, sizeof(entry), "{FFFFFF}%s\t{FFFFFF}%d house%s\t{00FF00}%d for sale\n", hInfo[i][HouseLocation], count, (count == 1) ? ("") : ("s"), forsale);
		strcat(list, entry);
	}

	if(shown == 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "There are no houses in this city yet.");

	format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s - Areas", gHouseRegions[regionid][HR_NAME]);
	ShowPlayerDialog(playerid, HLIST_AREAS, DIALOG_STYLE_TABLIST, title, list, "Select", "Back");
	return 1;
}

stock ShowHouseArea(playerid, areahouse)
{
	new list[2400], entry[160], shown = 0, title[64], oname[32];
	hlZoneHouse[playerid] = areahouse;

	foreach(new i : Houses)
	{
		if(!IsHouseInRegion(i, hlRegion[playerid])) continue;
		if(strcmp(hInfo[i][HouseLocation], hInfo[areahouse][HouseLocation], false)) continue;
		if(shown >= MAX_HLIST_HOUSES) break;

		hlMapHouse[playerid][shown] = i;
		shown++;

		new holder = 0, ocolor = 0xF6F6F6;
		if(hInfo[i][HouseOwner] != 0) holder = hInfo[i][HouseOwner];
		else if(IsHouseRented(i)) holder = hInfo[i][HouseRenter];

		if(holder == 0)
		{
			format(entry, sizeof(entry), "{FFFFFF}#%d\t{00FF00}For Sale/Rent\n", hInfo[i][HouseID]);
		}
		else
		{
			mysql_format(g_SQL_handle, query, 256, "SELECT name,color FROM players WHERE reg_id = %d", holder);
			mysql_query(g_SQL_handle, query, true);
			oname[0] = EOS;
			if(cache_num_rows() > 0)
			{
				cache_get_field_content(0, "name", oname, g_SQL_handle, sizeof(oname));
				ocolor = cache_get_field_content_int(0, "color");
				if(ocolor < 0 || ocolor > 0xFFFFFF) ocolor = (ocolor >>> 8);
				ocolor &= 0xFFFFFF;
				if(ocolor == 0) ocolor = 0xF6F6F6;
			}

			if(hInfo[i][HouseOwner] != 0 && hInfo[i][HouseForSale] != 0)
				format(entry, sizeof(entry), "{%06x}%s\t{32CD32}On market: $%s\n", ocolor, oname, ToCurrency(hInfo[i][HouseForSale]));
			else if(hInfo[i][HouseOwner] != 0)
				format(entry, sizeof(entry), "{%06x}%s\t{0665C4}Bought permanently\n", ocolor, oname);
			else
				format(entry, sizeof(entry), "{%06x}%s\t"WHITE_E"%d days\n", ocolor, oname, (hInfo[i][HouseRentExpire] - gettime()) / 86400 + 1);
		}
		strcat(list, entry);
	}

	if(shown == 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "There are no houses in this area yet.");

	format(title, sizeof(title), ""ORANGE_E"server: "WHITE_E"%s", hInfo[areahouse][HouseLocation]);
	strins(list, ""LIME_E"House\t"LIME_E"Status\n", 0, sizeof(list));
	ShowPlayerDialog(playerid, HLIST_HOUSES, DIALOG_STYLE_TABLIST_HEADERS, title, list, "Teleport", "Back");
	return 1;
}

CMD:hlist(playerid) return cmd_h(playerid);
CMD:houselist(playerid) return cmd_h(playerid);
CMD:h(playerid)
{
	return ShowHouseRegions(playerid);
}

CMD:hm(playerid) return cmd_housemenu(playerid);
CMD:housemenu(playerid)
{
	
	new h = GetPVarInt(playerid, "LastHouseCP");
	if(IsInHouse{playerid} == 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_NOT_IN_HOUSE);
	if(InDM[playerid] != 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "You can't access your house menu while in a DM!");

	// Whoever is currently renting the place gets their own menu.
	if(hInfo[h][HouseOwner] == 0 && IsHouseRented(h) && hInfo[h][HouseRenter] == pRegID[playerid])
	{
		new rmenu[400], daysleft = (hInfo[h][HouseRentExpire] - gettime()) / 86400 + 1;
		format(rmenu, sizeof(rmenu), "{32CD32}Buy this house\nHouse Selling\nHouse Storage\nHouse Name\nHouse Password\nHouse Privacy\nHouse Interior "LG_E"(New Interiors!)\nManage Players in House\nSet as Spawn Place\n{32CD32}Extend Rent "GREY_E"(%d day(s) left)\n"RED_E"Stop Rent", daysleft);
		ShowPlayerDialog(playerid, HOUSEMENU+8, DIALOG_STYLE_LIST, INFORMATION_HEADER, rmenu, "Select", "Cancel");
		return 1;
	}

	if(hInfo[h][HouseOwner] != pRegID[playerid] && IsInHouse{playerid} == 1) 
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_C_ACCESS_SE_HM);
	if(GetOwnedHouses(playerid) == 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_NOT_HOWNER);
	if(IsInHouse{playerid} == 1 && hInfo[h][HouseOwner] == pRegID[playerid] && GetOwnedHouses(playerid) >= 1)
	{
		if(hInfo[h][HouseForSale] != 0)
		{
			ShowPlayerDialog(playerid, HOUSEMENU, DIALOG_STYLE_LIST, INFORMATION_HEADER, "House Selling\nHouse Storage\nHouse Name\nHouse Password\nHouse Privacy\nHouse Interior "LG_E"(New Interiors!)\nManage Players in House\nSet as Spawn Place\n"RED_E"Cancel House Selling", "Select", "Cancel");
		}
		else ShowPlayerDialog(playerid, HOUSEMENU, DIALOG_STYLE_LIST, INFORMATION_HEADER, "House Selling\nHouse Storage\nHouse Name\nHouse Password\nHouse Privacy\nHouse Interior "LG_E"(New Interiors!)\nManage Players in House\nSet as Spawn Place", "Select", "Cancel");
	}
	
	return 1;
}

CMD:breakin(playerid)
{
	if(doingStunt[playerid] != 0) return Error(playerid, "You cannot do this while in a challenge.");

	new houseid;
	foreach(new h : Houses)
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.0, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ]))
		{
			houseid = h;
			break;
		}
	}
	if(!houseid)
	{
		Error(playerid, "You must be on the house pickup of the house you wish to break in!");
		return true;
	}
	if(GetPVarInt(playerid, "breakIN") == 4)
	{
		SendClientMessage(playerid, COLOR_RED, "Server: "YELLOW_E"You can only attempt breakins 4 times per minute!");
		return true;
	}
	if(GetPVarInt(playerid, "breakIN") == 0) SetTimerEx("ResetBreakin", 60000, false, "i", playerid);
	new counts = GetPVarInt(playerid, "breakIN") + 1;
	SetPVarInt(playerid, "breakIN", counts);
	new h[32], hcol = 0xF6F6F6;
	if(hInfo[houseid][HouseOwner] != 0)
	{
		mysql_format(g_SQL_handle, query, 256, "SELECT name,color FROM players WHERE reg_id = %d", hInfo[houseid][HouseOwner]);
		mysql_query(g_SQL_handle, query, true);
		if(cache_num_rows() > 0)
		{
			cache_get_field_content(0, "name", h);
			hcol = cache_get_field_content_int(0, "color");
			if(hcol < 0 || hcol > 0xFFFFFF) hcol = (hcol >>> 8);
			hcol &= 0xFFFFFF;
			if(hcol == 0) hcol = 0xF6F6F6;
		}
	}
	else format(h, sizeof(h), "No Owner");

	switch(random(3))
	{
		case 0:
		{
			ShowInfoBox(playerid, I_SUCCESSFULL_BREAKIN2, hInfo[houseid][HouseName], hcol, h);
			SetPlayerHouseInterior(playerid, houseid);
		}
		case 1..2:
		{
			ShowInfoBox(playerid, E_FAILED_BREAKIN2, hInfo[houseid][HouseName], h);
		}
	}
	return true;
}
function ResetBreakin(playerid)
{
	if(IsPlayerConnected(playerid)) DeletePVar(playerid, "breakIN");
}
// Defined in base_house2.pwn, which is included after this file.
forward Terrace_OnEnter(playerid);

CMD:enter(playerid, params[])
{
	if(VP_OnEnter(playerid)) return 1;
	if(Terrace_OnEnter(playerid)) return 1;

	new houseid;
	foreach(new h : Houses)
	{
		if(IsPlayerInRangeOfPoint(playerid, 3.5, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ]))
		{
			houseid = h;
			break;
		}
	}
	if(!houseid)
	{
		Error(playerid, "You must be near the house you wish to enter!!");
		return true;
	}
	if(sscanf(params, "s[40]", tmp))
	{
		SendClientMessage(playerid, COLOR_RCONBLUE, "USAGE: /enter <house password>");
		return true;
	}
	if(strfind(tmp, "%", CASE_SENSETIVE) != -1 || strfind(tmp, "~", CASE_SENSETIVE) != -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HPASS_CHARS2);
	if(strlen(tmp) < MIN_HOUSE_PASSWORD || strlen(tmp) > MAX_HOUSE_PASSWORD) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HPASS_LENGTH);
	new h[32];
	mysql_format(g_SQL_handle, query, 256, "SELECT name FROM players WHERE reg_id = %d", hInfo[houseid][HouseOwner]);
	mysql_query(g_SQL_handle, query, true);
	cache_get_field_content(0, "name", h);	
	if(strcmp(hInfo[houseid][HousePassword], tmp, false) != 0)
	{
		ShowInfoBox(playerid, I_WRONG_HPASS1, h, tmp);
	}
	else
	{
		ShowInfoBox(playerid, I_CORRECT_HPASS1, h, tmp);
		SetPlayerHouseInterior(playerid, houseid);
	}
	return 1;
}

CMD:exitinterior(playerid, params[]) {
	if(!GetPVarInt(playerid, "HousePrevTimer"))
		return Error(playerid, "You need to preview an interior first to use this command.");
		
	KillTimer(GetPVarInt(playerid, "HousePrevTimer"));
	DeletePVar(playerid, "HousePrevTimer");
	DeletePVar(playerid, "HousePreview");
	
	new h = GetPVarInt(playerid, "LastHouseCP");
	hInfo[h][HouseInterior] = GetPVarInt(playerid, "OldHouseInt");
	SetPlayerHouseInterior(playerid, h);
	return 1;
}

/*CMD:robhouse(playerid)
{
	new h = GetPVarInt(playerid, "LastHouseCP"), houseowner = GetHouseOwnerEx(GetPVarInt(playerid, "LastHouseCP")), robtime = GetPVarInt(playerid, "TimeSinceHouseBreakin");
	if(IsInHouse{playerid} == 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_NOT_IN_HOUSE);
	if(!strcmp(hInfo[h][HouseOwner], pNick(playerid), CASE_SENSETIVE)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CANT_ROB_OWN_HOUSE);
	if(!IsPlayerConnected(houseowner)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_HROB_OWNER_NOT_CONNECTED);
	if(GetPVarInt(playerid, "IsRobbingHouse") == 1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_ALREADY_ROBBING_HOUSE);
	if(GetSecondsBetweenAction(robtime) < (TIME_BETWEEN_ROBBERIES * 60000) && robtime != 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_WAIT_BEFORE_ROBBING);
	switch(random(10000))
	{
		case 0..6999: // Failed robbery
		{
			switch(hInfo[h][HouseCamera])
			{
				case 0:
				{
					if(hInfo[h][HouseAlarm] == 1)
					{
						ShowInfoBox(houseowner, E_FAILED_HROB1_2, hInfo[h][HouseName], hInfo[h][HouseLocation]);
					}
				}
				case 1: ShowInfoBox(houseowner, E_FAILED_HROB1_1, pNick(playerid), playerid, hInfo[h][HouseName], hInfo[h][HouseLocation]);
			}
			SecurityDog_Bite(playerid, h, 1, 1);
			ShowInfoBox(playerid, E_FAILED_HROB2, hInfo[h][HouseName], hInfo[h][HouseOwner]);
		}
		case 7000..9999: // Successfull robbery
		{
			switch(hInfo[h][HouseCamera])
			{
				case 0:
				{
					if(hInfo[h][HouseAlarm] == 1)
					{
						ShowInfoBox(houseowner, I_HROB_STARTED1_1, hInfo[h][HouseName], hInfo[h][HouseLocation]);
					}
				}
				case 1: ShowInfoBox(houseowner, I_HROB_STARTED1_2, pNick(playerid), playerid, hInfo[h][HouseName], hInfo[h][HouseLocation]);
			}
			ShowInfoBox(playerid, I_HROB_STARTED2, hInfo[h][HouseOwner], hInfo[h][HouseName], hInfo[h][HouseLocation]);
			SetPVarInt(playerid, "IsRobbingHouse", 1), SetPVarInt(playerid, "HouseRobberyTime", RandomEx(MIN_ROB_TIME, MAX_ROB_TIME));
			SetPVarInt(playerid, "HouseRobberyTimer", SetTimerEx("HouseRobbery", 999, true, "ii", playerid, h));
		}
	}
	#if GH_GIVE_WANTEDLEVEL == true
	if((GetPlayerWantedLevel(playerid) + HROBBERY_WL) > GH_MAX_WANTED_LEVEL)
	{
		SetPlayerWantedLevel(playerid, GH_MAX_WANTED_LEVEL);
	}
	else SetPlayerWantedLevel(playerid, (GetPlayerWantedLevel(playerid) + HROBBERY_WL));
	#endif
	SetPVarInt(playerid, "TimeSinceHouseRobbery", GetTickCount());
	return 1;
}*/

CMD:house(playerid) return cmd_myhouses(playerid);
CMD:myh(playerid) return cmd_myhouses(playerid);
CMD:myhouse(playerid) return cmd_myhouses(playerid);
CMD:myhouses(playerid)
{
	if(InDM[playerid] != 0)
	{
		Error(playerid, "You can't use this command while in a DM!");
		return true;
	}
	if(doingStunt[playerid] != 0)
	{
		Error(playerid, "You can't use this command in this area!");
		return true;
	}
	if(GetPlayerState(playerid) == PLAYER_STATE_SPECTATING) 
    {
        Error(playerid, "You can't use this command while in spectating mode.");
        return true;
	}
 
	if(GetOwnedHouses(playerid) == 0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_NO_HOUSES_OWNED);
	new h, _tmpstring[128], count = GetOwnedHouses(playerid);
	CMDSString = "";
	Loop(itt, (count + 1), 1)
	{
		h = ReturnPlayerHouseID(playerid, itt);
		if(itt == count)
		{
			format(_tmpstring, sizeof(_tmpstring), ""WHITE_E"%d.\t%s "WHITE_E"in %s", itt, hInfo[h][HouseName], hInfo[h][HouseLocation]);
		}
		else format(_tmpstring, sizeof(_tmpstring), ""WHITE_E"%d.\t%s "WHITE_E"in %s\n", itt, hInfo[h][HouseName], hInfo[h][HouseLocation]);
		strcat(CMDSString, _tmpstring);
	}
	ShowPlayerDialog(playerid, HOUSEMENU+50, DIALOG_STYLE_LIST, INFORMATION_HEADER, CMDSString, "Select", "Cancel");
	return 1;
}

CMD:createhouse(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");
	if(GetPlayerInterior(playerid) != 0)
		return Error(playerid, "You can't create houses on any interior other than 0.");
	new cost, hint;
	new Float:X, Float:Y, Float:Z;
	if(sscanf(params, "D(0)D(0)", cost, hint)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_CREATEHOUSE);
	// No price given -- take the going rate for where this plot sits. Richman
	// and Prickle Pine are VIP ground, so they price as such.
	if(cost == 0)
	{
		new Float:pX, Float:pY, Float:pZ, ptier = 0;
		GetPlayerPos(playerid, pX, pY, pZ);
		new zonename[MAX_ZONE_NAME];
		format(zonename, sizeof(zonename), "%s", GetPlayerLocation(playerid));
		if(!strcmp(zonename, "Richman", true) || !strcmp(zonename, "Prickle Pine", true)) ptier = 1;
		cost = GetHousePriceFor(pX, pY, ptier);
	}
	if(Iter_Count(Houses) > MAX_HOUSES) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, ""WHITE_E"Max limit of houses reached!");
	if(hint < 0 || hint > MAX_HOUSE_INTERIORS) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HINT);
	if(cost < MIN_HOUSE_VALUE || cost > MAX_HOUSE_VALUE) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HVALUE);
	else
	{
		// Set a random interior if not specified.
		if(hint == 0)
		{
			hint = GetRandomHouseInterior();
		}
		GetPlayerPos(playerid, Xp, Yp, Zp);
		GetPlayerFacingAngle(playerid, Angle);
		
		GetPlayerPos(playerid, X, Y, Z);
		GetPosInFrontOfPlayer(playerid, X, Y, -2.5);

		// hint is the interior template that was asked for. It used to be the
		// GTA interior id, which meant the choice was never saved.
		mysql_format(g_SQL_handle, query, sizeof(query), "INSERT INTO houses(hname,howner,hpass,x,y,z,a,cpx,cpy,cpz,hint,hvalue) VALUES('House For Sale!','0','INVALID_HOUSE_PASSWORD', %0.2f, %0.2f, %0.2f, %0.2f, %0.2f, %0.2f, %0.2f, %d, %d)", X, Y, Zp, (180.0 + Angle), Xp, Yp, Zp, hint, cost);
		MySQL_query(query, false, "OnHouseCreate", "ifffffffii", playerid, Xp, Yp, Zp, (180.0 + Angle), X, Y, Zp, hint, cost);
	}
	return 1;
}

forward OnHouseCreate(playerid, Float:inX, Float:inY, Float:inZ, Float:outA, Float:outX, Float:outY, Float:outZ, interiorID, cost);
public OnHouseCreate(playerid, Float:inX, Float:inY, Float:inZ, Float:outA, Float:outX, Float:outY, Float:outZ, interiorID, cost)
{
	new h = GetFreeHouseSlot();
	if(h == -1) return Error(playerid, "An error has occurred while trying to create the house.");

	new labeltext[300];

	hInfo[h][HouseID] = cache_insert_id();
	printf("A_I value of the newly entered house: %d", h);
	hInfo[h][CPOutX] = inX, hInfo[h][CPOutY] = inY, hInfo[h][CPOutZ] = inZ;
	hInfo[h][SpawnOutX] = outX, hInfo[h][SpawnOutY] = outY, hInfo[h][SpawnOutZ] = outZ, hInfo[h][SpawnOutAngle] = outA;
	hInfo[h][HouseInterior] = interiorID;
	hInfo[h][HouseOwner] = 0;
	format(hInfo[h][HousePassword], 28, "%s", "INVALID_HOUSE_PASSWORD");
	format(hInfo[h][HouseName], 28, "%s", DEFAULT_HOUSE_NAME);
	format(hInfo[h][HouseLocation], 30, "%s", GetHouseLocation(h));
	hInfo[h][HouseValue] = cost, hInfo[h][HouseStorage] = 0, hInfo[h][HouseForSale] = 0;
	hInfo[h][HouseVIP] = 0;
	hInfo[h][HouseRenter] = 0;
	hInfo[h][HouseRentExpire] = 0;
	hInfo[h][HousePrivacy] = 0;
	HousePickupDoor[h] = 0;

	BuildHouseLabel(h, labeltext, sizeof(labeltext));
	HouseMIcon[h] = 0;
	HouseLabel[h] = CreateDynamic3DTextLabel(labeltext, COLOR_GREEN, inX, inY, inZ+0.7, TEXTLABEL_DISTANCE, .testlos = 1, .worldid = 0, .interiorid = 0);
	HousePickupOut[h] = CreateDynamicPickup(GetHousePickupModel(h), PICKUP_TYPE, inX, inY, inZ, 0, 0, -1, 30.0);
	HousePickupInt[h] = CreateDynamicPickup(PICKUP_MODEL_INT, PICKUP_TYPE, hIntInfo[interiorID][IntCPX], hIntInfo[interiorID][IntCPY], hIntInfo[interiorID][IntCPZ], HouseInsideWorld(h), hIntInfo[interiorID][IntInterior], -1, 15.0);

	format(str, sizeof(str), ""GREEN_E">> House "WHITE_E"#%d "GREEN_E"created in %s for {32CD32}$%s"GREEN_E".", hInfo[h][HouseID], hInfo[h][HouseLocation], ToCurrency(cost));
	SendClientMessage(playerid, COLOR_GREEN, str);
	
	Iter_Add(Houses, h);
	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE houses SET hlocation='%e',hint=%d WHERE house_id=%d", hInfo[h][HouseLocation], interiorID, hInfo[h][HouseID]);
	MySQL_updateQuery(query);
	return 1;
}

CMD:createinterior(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new value, name[31];
	if(sscanf(params, "ds[30]", value, name))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /createinterior (price) (name)\n\n"GREY_E"Stand where players should appear, facing into the room.");

	if(value < 1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}The price must be at least "LB_E"$1{F6F6F6}.");

	// One past the HIGHEST id in use, not one past the last filled slot. With
	// gaps allowed, those are different numbers, and the second one hands out
	// an id that already belongs to somebody.
	new nextid = 0;
	for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
	{
		if(!isnull(hIntInfo[i][IntName])) nextid = i + 1;
	}
	if(nextid >= MAX_HOUSE_INTERIORS)
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}The interior list is full.");

	new Float:ciX, Float:ciY, Float:ciZ, Float:ciA, Float:ciEX, Float:ciEY;
	GetPlayerPos(playerid, ciX, ciY, ciZ);
	GetPlayerFacingAngle(playerid, ciA);

	// The exit marker goes behind the spawn point, where the door is.
	ciEX = ciX;
	ciEY = ciY;
	GetPosInFrontOfPlayer(playerid, ciEX, ciEY, -2.5);

	hIntInfo[nextid][IntSpawnX] = ciX;
	hIntInfo[nextid][IntSpawnY] = ciY;
	hIntInfo[nextid][IntSpawnZ] = ciZ;
	hIntInfo[nextid][IntSpawnAngle] = ciA;
	hIntInfo[nextid][IntCPX] = ciEX;
	hIntInfo[nextid][IntCPY] = ciEY;
	hIntInfo[nextid][IntCPZ] = ciZ;
	hIntInfo[nextid][IntInterior] = GetPlayerInterior(playerid);
	hIntInfo[nextid][IntValue] = value;
	hIntInfo[nextid][IntVIP] = 0;
	format(hIntInfo[nextid][IntName], 30, "%s", name);

	mysql_format(g_SQL_handle, query, sizeof(query),
		"INSERT INTO interiors(int_name,intx,inty,intz,inta,cpx,cpy,cpz,interior,value,intvip,int_id) VALUES('%e',%f,%f,%f,%f,%f,%f,%f,%d,%d,0,%d)",
		name, ciX, ciY, ciZ, ciA, ciEX, ciEY, ciZ, GetPlayerInterior(playerid), value, nextid);
	MySQL_updateQuery(query);

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Interior "WHITE_E"%s "LB_E"created as ID "WHITE_E"%d "LB_E"for "LG_E"$%s"LB_E".", name, nextid, ToCurrency(value));
	SendClientMessage(playerid, COLOR_LB, str);
	SendClientMessage(playerid, COLOR_GREY, ""GREY_E"Use /setexitmarker inside a house using it to place the exit arrow.");
	return 1;
}

// Lock or unlock your own house, or one you are renting, without the menu.
// Teleport to your own place, landing clear of the entrance pickup so it
// does not fire the moment you arrive.
CMD:htele(playerid, params[])
{
	if(!CanPlayerTeleport(playerid)) return true;
	if(InDM[playerid] != 0) return Error(playerid, "You can't teleport to your house while in a DM!");
	if(doingStunt[playerid] != 0) return Error(playerid, "You can't teleport to your house in this area!");
	if(InEvent[playerid] != 0) return Error(playerid, "You can't teleport to your house in an event!");

	new hid, target = -1, owned = 0, first = -1;

	foreach(new i : Houses)
	{
		new bool:mine = (hInfo[i][HouseOwner] != 0 && hInfo[i][HouseOwner] == pRegID[playerid]);
		if(!mine && hInfo[i][HouseOwner] == 0 && hInfo[i][HouseRenter] == pRegID[playerid] && hInfo[i][HouseRentExpire] > gettime()) mine = true;
		if(!mine) continue;

		owned++;
		if(first == -1) first = i;
	}

	if(owned == 0) return Error(playerid, "You do not own or rent any house!");

	if(!sscanf(params, "d", hid))
	{
		target = GetHouseIndexFromID(hid);
		if(target == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);

		new bool:mine = (hInfo[target][HouseOwner] != 0 && hInfo[target][HouseOwner] == pRegID[playerid]);
		if(!mine && hInfo[target][HouseOwner] == 0 && hInfo[target][HouseRenter] == pRegID[playerid] && hInfo[target][HouseRentExpire] > gettime()) mine = true;
		if(!mine) return Error(playerid, "That is not your house!");
	}
	else
	{
		// More than one, so the choice is offered instead of assumed.
		if(owned > 1 && ShowOwnHousePick(playerid, HPICK_TELE)) return 1;
		target = first;
	}

	// Step away from the door so the entrance pickup is not underfoot.
	new Float:tA = hInfo[target][SpawnOutAngle];
	new Float:tX = hInfo[target][CPOutX] + (4.0 * floatsin(-tA, degrees));
	new Float:tY = hInfo[target][CPOutY] + (4.0 * floatcos(-tA, degrees));

	SetPlayerPosition(playerid, tX, tY, hInfo[target][CPOutZ], tA);

	format(str, sizeof(str), ""SERVER_INITIALS" "LB2_E"Teleported to your house "WHITE_E"#%d "LB2_E"in %s.", hInfo[target][HouseID], hInfo[target][HouseLocation]);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

// Sixty seconds inside a house that is still for sale, so someone without a
// place of their own can see what they would be buying.
// Your own house, wherever you happen to be standing.
// Walks somebody to the house they picked. Split out because /htele has a
// good deal of checking in front of it that a dialog answer has already passed.
stock HouseTeleportTo(playerid, target)
{
	new Float:tA = hInfo[target][SpawnOutAngle];
	new Float:tX = hInfo[target][CPOutX] + (4.0 * floatsin(-tA, degrees));
	new Float:tY = hInfo[target][CPOutY] + (4.0 * floatcos(-tA, degrees));

	SetPlayerPosition(playerid, tX, tY, hInfo[target][CPOutZ], tA);

	format(str, sizeof(str), ""SERVER_INITIALS" "LB2_E"Teleported to your house "WHITE_E"#%d "LB2_E"in %s.", hInfo[target][HouseID], hInfo[target][HouseLocation]);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

// The answer to either picker: the row is a house this player owns.
stock HousePicked(playerid, dialogid, listitem)
{
	if(listitem < 0 || listitem >= pHousePickN[playerid]) return 1;

	new hh = pHousePick[playerid][listitem];

	if(dialogid == HPICK_TELE) return HouseTeleportTo(playerid, hh);
	return ShowHouseSell(playerid, hh);
}

// The houses this player owns, in list order. Returns how many.
stock OwnHouseList(playerid, out[], size)
{
	new n = 0;

	foreach(new i : Houses)
	{
		if(n >= size) break;
		if(hInfo[i][HouseOwner] != pRegID[playerid]) continue;
		out[n++] = i;
	}
	return n;
}

// Asks which one, when there is more than one to ask about.
stock ShowOwnHousePick(playerid, dialogid)
{
	new list[MAX_HOUSES_OWNED_LIST], n = OwnHouseList(playerid, list, sizeof(list));

	if(n < 2) return 0;

	new s[500], row[110];

	for(new i = 0; i < n; i++)
	{
		pHousePick[playerid][i] = list[i];

		format(row, sizeof(row), ""WHITE_E"%s "GREY_E"(#%d) - %s\n",
			hInfo[list[i]][HouseName], hInfo[list[i]][HouseID], hInfo[list[i]][HouseLocation]);
		strcat(s, row);
	}

	pHousePickN[playerid] = n;

	if(dialogid == HPICK_SELL)
		ShowPlayerDialog(playerid, HPICK_SELL, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Which house to sell", s, "Select", "Cancel");
	else
		ShowPlayerDialog(playerid, HPICK_TELE, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Which house to go to", s, "Select", "Cancel");
	return n;
}

stock ResolveOwnHouse(playerid)
{
	new hh = GetPVarInt(playerid, "LastHouseCP");
	if(IsInHouse{playerid} == 1 && hInfo[hh][HouseOwner] == pRegID[playerid]) return hh;

	foreach(new i : Houses)
	{
		if(hInfo[i][HouseOwner] == pRegID[playerid]) return i;
	}
	return -1;
}

CMD:hview(playerid)
{
	if(IsInHouse{playerid} == 1) return Error(playerid, "You are already inside a house!");
	if(GetPVarInt(playerid, "HouseViewing")) return Error(playerid, "You are already viewing a house!");
	if(InDM[playerid] != 0 || InEvent[playerid] != 0) return Error(playerid, "You can't view a house right now!");

	new Float:pX, Float:pY, Float:pZ, target = -1, Float:best = 6.0;
	GetPlayerPos(playerid, pX, pY, pZ);

	foreach(new i : Houses)
	{
		new Float:d = DistanceToPoint(pX, pY, pZ, hInfo[i][CPOutX], hInfo[i][CPOutY], hInfo[i][CPOutZ]);
		if(d < best) best = d, target = i;
	}

	// Said out loud, because "it doesn't work" has been three different
	// refusals so far and the log could not tell them apart.
	printf("[HVIEW] %s(%d) house %d indm %d stunt %d owner %d int %d",
		pName[playerid], playerid, target,
		InDM[playerid], doingStunt[playerid],
		(target == -1) ? (-1) : (hInfo[target][HouseOwner]),
		(target == -1) ? (-1) : (hInfo[target][HouseInterior]));

	if(target == -1) return Error(playerid, "Stand at the entrance of a house you want to view!");
	if(hInfo[target][HouseOwner] != 0) return Error(playerid, "That house already has an owner - only houses for sale can be viewed!");
	if(IsHouseRented(target)) return Error(playerid, "That house is currently rented!");

	SetPVarInt(playerid, "LastHouseCP", target);
	SetPVarInt(playerid, "HouseViewing", 1);
	SetPVarInt(playerid, "ViewSecs", 60);
	SetPlayerHouseInterior(playerid, target);
	HouseLookAnchor(playerid, "HView");

	SetPVarInt(playerid, "HouseViewTimer", SetTimerEx("HouseViewTick", 1000, true, "i", playerid));

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Viewing house "WHITE_E"#%d "LB_E"- {32CD32}$%s"LB_E". You have 60 seconds.", hInfo[target][HouseID], ToCurrency(hInfo[target][HouseValue]));
	SendClientMessage(playerid, COLOR_LB, str);
	GameTextForPlayer(playerid, "~y~~h~VIEWING: 60", 1500, 3);
	return 1;
}

// Every house on the market whose owner is online to sell it.
CMD:hlivemarket(playerid)
{
	new s[1800], row[200], shown = 0;

	strcat(s, ""GREY_E"Seller\tHouse\tPrice\n");

	foreach(new i : Houses)
	{
		if(hInfo[i][HouseForSale] == 0) continue;
		if(hInfo[i][HouseOwner] == 0) continue;
		if(shown >= 40) break;

		// The owner has to be here. An offer nobody can accept is not an offer.
		new seller = -1;

		foreach(new ii : Player)
		{
			if(pRegID[ii] != hInfo[i][HouseOwner]) continue;
			seller = ii;
			break;
		}

		if(seller == -1) continue;

		format(row, sizeof(row), "{%06x}%s(%d)\t"WHITE_E"#%d "YELLOW_E"%s\t"LG_E"$%s\n",
			pColor[seller], pName[seller], seller,
			hInfo[i][HouseID], hInfo[i][HouseLocation],
			ToCurrency(hInfo[i][HouseForSale]));

		strcat(s, row);
		shown++;
	}

	if(!shown)
		return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
			""ORANGE_E"server: "WHITE_E"House Market",
			""GREY_E"No house is on the market right now.", "Close", "");

	return ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_TABLIST_HEADERS,
		""ORANGE_E"server: "WHITE_E"House Market", s, "Close", "");
}

CMD:hmarket(playerid) return cmd_hlivemarket(playerid);

CMD:hlock(playerid)
{
	new hh = GetPVarInt(playerid, "LastHouseCP");
	new bool:owner = (hInfo[hh][HouseOwner] != 0 && hInfo[hh][HouseOwner] == pRegID[playerid]);
	new bool:renter = (hInfo[hh][HouseOwner] == 0 && IsHouseRented(hh) && hInfo[hh][HouseRenter] == pRegID[playerid]);

	if(!owner && !renter) return Error(playerid, "You must be near or inside your own house to use this!");

	if(hInfo[hh][HousePrivacy] == 1)
	{
		hInfo[hh][HousePrivacy] = 0;
		GameTextForPlayer(playerid, "~r~HOUSE LOCKED", 3000, 3);

		// Everyone but the owner goes out with the turn of the key.
		foreach(new ii : Player)
		{
			if(ii == playerid) continue;
			if(IsInHouse{ii} != 1) continue;
			if(GetPVarInt(ii, "LastHouseCP") != hh) continue;

			ExitHouse(ii, hh);
			GameTextForPlayer(ii, "~r~THE OWNER LOCKED THE HOUSE", 4000, 3);
		}
	}
	else
	{
		hInfo[hh][HousePrivacy] = 1;
		GameTextForPlayer(playerid, "~y~~h~HOUSE UNLOCKED", 3000, 3);
	}

	format(query, sizeof(query), "UPDATE houses SET hprivacy=%d WHERE house_id=%d", hInfo[hh][HousePrivacy], hInfo[hh][HouseID]);
	MySQL_updateQuery(query);
	DestroyHouseEntrance(hh, TYPE_OUT);
	HousePickupOut[hh] = CreateDynamicPickup(GetHousePickupModel(hh), PICKUP_TYPE, hInfo[hh][CPOutX], hInfo[hh][CPOutY], hInfo[hh][CPOutZ], 0, 0, -1, 30.0);
	UpdateHouseText(hh);
	return 1;
}

CMD:setintdoor(playerid)
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");
	if(IsInHouse{playerid} == 0)
		return Error(playerid, "You must be inside a house to place an inner door!");

	new hh = GetPVarInt(playerid, "LastHouseCP");
	new _int = hInfo[hh][HouseInterior];
	new Float:dX, Float:dY, Float:dZ;
	GetPlayerPos(playerid, dX, dY, dZ);

	hIntInfo[_int][IntDoorHouse] = hInfo[hh][HouseID];
	hIntInfo[_int][IntDoorX] = dX;
	hIntInfo[_int][IntDoorY] = dY;
	hIntInfo[_int][IntDoorZ] = dZ;

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET intdoorhouse=%d,doorx=%f,doory=%f,doorz=%f WHERE int_name='%e'", hIntInfo[_int][IntDoorHouse], dX, dY, dZ, hIntInfo[_int][IntName]);
	MySQL_updateQuery(query);

	foreach(new i : Houses)
	{
		if(hInfo[i][HouseInterior] == _int)
		{
			DestroyHouseEntrance(i, TYPE_INT);
			CreateCorrectHouseExitCP(i);
		}
	}

	SetPVarInt(playerid, "IntDoorTarget", _int + 1);
	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Inner door for "WHITE_E"%s "LB_E"placed. Now use "WHITE_E"/setintdest "LB_E"where it should lead.", hIntInfo[_int][IntName]);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

CMD:setintdest(playerid)
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	// The last house whose inner door was placed -- the destination itself can
	// be anywhere, including out on a terrace in the normal world.
	new _int = GetPVarInt(playerid, "IntDoorTarget") - 1;
	if(_int < 0 || _int >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[_int][IntName]))
		return Error(playerid, "Place the inner door first with /setintdoor.");

	new Float:dX, Float:dY, Float:dZ;
	GetPlayerPos(playerid, dX, dY, dZ);

	hIntInfo[_int][IntDestX] = dX;
	hIntInfo[_int][IntDestY] = dY;
	hIntInfo[_int][IntDestZ] = dZ;
	hIntInfo[_int][IntDestInt] = GetPlayerInterior(playerid);

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET destx=%f,desty=%f,destz=%f,destint=%d WHERE int_name='%e'", dX, dY, dZ, GetPlayerInterior(playerid), hIntInfo[_int][IntName]);
	MySQL_updateQuery(query);

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Inner door for "WHITE_E"%s "LB_E"now leads here.", hIntInfo[_int][IntName]);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

CMD:sethouseinterior(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new hid, iid;
	if(sscanf(params, "dd", hid, iid))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /sethouseinterior (houseid) (interior id)");

	new hh = GetHouseIndexFromID(hid);
	if(hh == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);
	if(iid < 0 || iid >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[iid][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}That interior does not exist.");

	hInfo[hh][HouseInterior] = iid;
	format(query, sizeof(query), "UPDATE houses SET hint=%d WHERE house_id=%d", iid, hInfo[hh][HouseID]);
	MySQL_updateQuery(query);

	DestroyHouseEntrance(hh, TYPE_INT);
	CreateCorrectHouseExitCP(hh);
	foreach(new ii : Player)
	{
		if(GetPVarInt(ii, "LastHouseCP") == hh && IsInHouse{ii} == 1) SetPlayerHouseInterior(ii, hh);
	}

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"House "WHITE_E"#%d "LB_E"now uses interior "WHITE_E"%s"LB_E".", hInfo[hh][HouseID], hIntInfo[iid][IntName]);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

CMD:setinteriorvip(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new iid, tier;
	if(sscanf(params, "dd", iid, tier))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /setinteriorvip (interior id) (0-5)");

	if(iid < 0 || iid >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[iid][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}That interior does not exist.");
	if(tier < 0 || tier > 5)
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}The VIP tier must be between "LB_E"0 {F6F6F6}and "LB_E"5{F6F6F6}.");

	hIntInfo[iid][IntVIP] = tier;
	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET intvip=%d WHERE int_id=%d", tier, iid);
	MySQL_updateQuery(query);

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Interior "WHITE_E"%s "LB_E"now requires VIP tier "WHITE_E"%d"LB_E".", hIntInfo[iid][IntName], tier);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

CMD:sethousevip(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new hid, tier;
	if(sscanf(params, "dd", hid, tier))
	{
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /sethousevip (houseid) (tier)\n\n"LB_E"0 {F6F6F6}- No VIP needed, anyone can buy it\n{FFFF00}1 {F6F6F6}- Any VIP (Royal and above)\n{3BBD44}2 {F6F6F6}- Prime VIP and above\n{DB881A}3 {F6F6F6}- Elite VIP and above\n{FFD700}4 {F6F6F6}- Legendary VIP and above\n"RED_E"5 {F6F6F6}- Emperor VIP only");
	}

	new h = GetHouseIndexFromID(hid);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);
	if(tier < 0 || tier > 5) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}The VIP tier must be between "LB_E"0 {F6F6F6}and "LB_E"5{F6F6F6}.");

	hInfo[h][HouseVIP] = tier;

	// A tier change moves the house into a different price band, so an unsold
	// house is re-valued with it. Anything already bought keeps its price.
	if(hInfo[h][HouseOwner] == 0)
	{
		hInfo[h][HouseValue] = GetHousePriceFor(hInfo[h][CPOutX], hInfo[h][CPOutY], tier);

		// Landmark interiors are hand-placed, so a tier change leaves them be.
		if(!IsReservedInterior(hInfo[h][HouseInterior]))
		{
			hInfo[h][HouseInterior] = GetRandomHouseInterior(tier);
			DestroyHouseEntrance(h, TYPE_INT);
			CreateCorrectHouseExitCP(h);
		}
	}

	format(query, sizeof(query), "UPDATE houses SET hvip=%d,hvalue=%d,hint=%d WHERE house_id=%d", tier, hInfo[h][HouseValue], hInfo[h][HouseInterior], hInfo[h][HouseID]);
	MySQL_updateQuery(query);

	new tierlabel[32];
	if(tier == 0) format(tierlabel, sizeof(tierlabel), "{F6F6F6}no VIP requirement");
	else GetVipTierLabel(tier, tierlabel, sizeof(tierlabel));

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"House "WHITE_E"#%d "LB_E"now requires %s"LB_E" - priced at {32CD32}$%s"LB_E".", hInfo[h][HouseID], tierlabel, ToCurrency(hInfo[h][HouseValue]));
	SendClientMessage(playerid, COLOR_LB, str);
	UpdateHouseText(h);
	return 1;
}

// Marks an interior as a room that is really there, rather than a copy to be
// teleported into.
// The same as /createinterior, except the room is taken to be really there.
// Two commands became one because nobody builds a floor and then decides.
CMD:createinplace(playerid, params[])
{
	new value, name[31];
	if(sscanf(params, "ds[30]", value, name))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /createinplace (price) (name)\n\n"GREY_E"Stand where players should appear, facing into the room.");

	// Everything /createinterior does, including its checks.
	new before = 0;
	for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
		if(!isnull(hIntInfo[i][IntName])) before = i + 1;

	if(cmd_createinterior(playerid, params)) { }

	// Whatever it just made is the one to mark.
	if(before < MAX_HOUSE_INTERIORS && !isnull(hIntInfo[before][IntName]))
	{
		new mark[16];
		format(mark, sizeof(mark), "%d 1", before);
		cmd_setintinplace(playerid, mark);
	}
	return 1;
}

CMD:setintinplace(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new _int, on;
	if(sscanf(params, "dD(1)", _int, on))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /setintinplace (interior id) (1 or 0)\n\n"GREY_E"1 means the room is built where it stands and going in does not change worlds.");

	if(_int < 0 || _int >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[_int][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}There is no interior with that id.");

	hIntInfo[_int][IntInPlace] = (on != 0);

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET inplace=%d WHERE int_name='%e'",
		hIntInfo[_int][IntInPlace], hIntInfo[_int][IntName]);
	MySQL_updateQuery(query);

	// Every house on this interior has its markers in the wrong world now.
	foreach(new i : Houses)
	{
		if(hInfo[i][HouseInterior] != _int) continue;
		DestroyHouseEntrance(i, TYPE_INT);
		CreateCorrectHouseExitCP(i);
	}

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Interior "WHITE_E"%s "LB_E"is now %s.",
		hIntInfo[_int][IntName], hIntInfo[_int][IntInPlace] ? ("a room in the open world") : ("a separate interior"));
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

// Makes a whole apartment: the room, the way out of it, and the door into it.
CMD:apartment(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new value, name[31];
	if(sscanf(params, "ds[30]", value, name))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /apartment (price) (name)\n\n"GREY_E"Stand inside, where players should appear, with your back to the door.");

	if(value < MIN_HOUSE_VALUE || value > MAX_HOUSE_VALUE)
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HVALUE);

	// Which interior the next one will be.
	new made = 0;
	for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
		if(!isnull(hIntInfo[i][IntName])) made = i + 1;

	if(made >= MAX_HOUSE_INTERIORS)
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}The interior list is full.");

	// The room is where you stand; the way out is behind you, at the door.
	new args[64];
	format(args, sizeof(args), "%d %s", value, name);
	cmd_createinterior(playerid, args);

	if(isnull(hIntInfo[made][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}The room could not be made.");

	format(args, sizeof(args), "%d 1", made);
	cmd_setintinplace(playerid, args);

	// Step back to the door, still facing into the room, and put the entrance
	// there. Everything /createhouse needs, it reads from where the player is.
	new Float:x, Float:y, Float:z, Float:a;
	GetPlayerPos(playerid, x, y, z);
	GetPlayerFacingAngle(playerid, a);

	new Float:dx = x, Float:dy = y;
	GetPosInFrontOfPlayer(playerid, dx, dy, -2.5);
	SetPlayerPos(playerid, dx, dy, z);

	format(args, sizeof(args), "%d %d", value, made);
	cmd_createhouse(playerid, args);

	// Back where they were standing, so the next thing they do is from the
	// spot they chose rather than from a doorway.
	SetPlayerPos(playerid, x, y, z);
	SetPlayerFacingAngle(playerid, a);
	SetCameraBehindPlayer(playerid);

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Apartment "WHITE_E"%s "LB_E"is done. Room "WHITE_E"%d"LB_E", door behind you.", name, made);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

// Keeps an interior out of the buy and preview lists without removing it. For
// rooms that belong to a particular building rather than to whoever pays.
CMD:setinthidden(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new _int, on;
	if(sscanf(params, "dD(1)", _int, on))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /setinthidden (interior id) (1 or 0)");

	if(_int < 0 || _int >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[_int][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}There is no interior with that id.");

	hIntInfo[_int][IntHidden] = (on != 0);

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET inthidden=%d WHERE int_name='%e'",
		hIntInfo[_int][IntHidden], hIntInfo[_int][IntName]);
	MySQL_updateQuery(query);

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Interior "WHITE_E"%s "LB_E"is %s.",
		hIntInfo[_int][IntName], hIntInfo[_int][IntHidden] ? ("out of the lists") : ("in the lists again"));
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

// Puts an interior's spawn point where you stand, facing where you face.
CMD:setintspawn(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new _int;
	if(sscanf(params, "d", _int))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /setintspawn (interior id)\n\n"GREY_E"Stand where players should appear, facing into the room.");

	if(_int < 0 || _int >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[_int][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}There is no interior with that id.");

	new Float:X, Float:Y, Float:Z, Float:A;
	GetPlayerPos(playerid, X, Y, Z);
	GetPlayerFacingAngle(playerid, A);

	hIntInfo[_int][IntSpawnX] = X;
	hIntInfo[_int][IntSpawnY] = Y;
	hIntInfo[_int][IntSpawnZ] = Z;
	hIntInfo[_int][IntSpawnAngle] = A;
	hIntInfo[_int][IntInterior] = GetPlayerInterior(playerid);

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET intx=%f,inty=%f,intz=%f,inta=%f,interior=%d WHERE int_name='%e'",
		X, Y, Z, A, GetPlayerInterior(playerid), hIntInfo[_int][IntName]);
	MySQL_updateQuery(query);

	// Anybody standing in a house on this interior is moved to the new spot,
	// rather than left where the old one used to be.
	foreach(new i : Houses)
	{
		if(hInfo[i][HouseInterior] != _int) continue;

		foreach(new p : Player)
		{
			if(GetPVarInt(p, "LastHouseCP") == i && IsInHouse{p} == 1) SetPlayerHouseInterior(p, i);
		}
	}

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Spawn point for "WHITE_E"%s "LB_E"moved to where you stand.", hIntInfo[_int][IntName]);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

// Puts an interior's exit marker where you stand, naming the interior rather
// than guessing it from where you last were.
// Every interior with its id, so nothing has to be remembered.
// Every interior whose name contains a word, set in place or back to a
// teleport in one go. /intlist with the same word shows what it will touch.
CMD:setintinplaceall(playerid, params[])
{
    if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");

    new find[48], on = 1;

    if(sscanf(params, "s[48]", find))
        return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /setintinplaceall (part of the name) (1 or 0)\n\n"GREY_E"Try "WHITE_E"/intlist (name)"GREY_E" first to see what it will change.");

    // The name may have spaces in it -- "Tower Office" does -- so the whole
    // line is the name unless the last word is the flag.
    new last = strlen(find) - 1;

    if(last > 1 && find[last - 1] == ' ' && (find[last] == '0' || find[last] == '1'))
    {
        on = (find[last] == '1');
        find[last - 1] = EOS;
    }

    if(strlen(find) < 3) return Error(playerid, "Give at least three letters, or it will match half the list.");

    new done = 0;

    for(new k = 0; k < MAX_HOUSE_INTERIORS; k++)
    {
        if(isnull(hIntInfo[k][IntName])) continue;
        if(strfind(hIntInfo[k][IntName], find, true) == -1) continue;

        hIntInfo[k][IntInPlace] = (on != 0);

        mysql_format(g_SQL_handle, query, sizeof(query),
            "UPDATE interiors SET inplace=%d WHERE int_name='%e'",
            hIntInfo[k][IntInPlace], hIntInfo[k][IntName]);

        MySQL_updateQuery(query);

        // Every house on it has its markers in the wrong world now.
        foreach(new i : Houses)
        {
            if(hInfo[i][HouseInterior] != k) continue;

            DestroyHouseEntrance(i, TYPE_INT);
            CreateCorrectHouseExitCP(i);
        }

        done++;
    }

    if(!done) return Error(playerid, "No interior has that in its name.");

    new t[200];

    format(t, sizeof(t), ""SERVER_INITIALS" "LB_E"%d interiors matching "WHITE_E"%s "LB_E"are now %s.",
        done, find, (on != 0) ? ("rooms in the open world") : ("separate interiors"));

    SendClientMessage(playerid, COLOR_LB, t);

    printf("[HOUSE] %s set %d interiors matching '%s' inplace=%d.", pName[playerid], done, find, (on != 0));

    return 1;
}

CMD:intlist(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new find[32];
	if(sscanf(params, "s[32]", find)) find[0] = EOS;

	new s[1400], row[110], shown = 0;

	for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
	{
		if(isnull(hIntInfo[i][IntName])) continue;
		if(find[0] != EOS && strfind(hIntInfo[i][IntName], find, true) == -1) continue;
		if(shown >= 40) break;

		format(row, sizeof(row), ""YELLOW_E"%d\t"WHITE_E"%s\t%s\n",
			i, hIntInfo[i][IntName],
			hIntInfo[i][IntInPlace] ? (""LG_E"in place") : (""GREY_E"teleport"));
		strcat(s, row);
		shown++;
	}

	if(!shown) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}Nothing by that name.");

	return ShowPlayerDialog(playerid, HOUSEMENU-1, DIALOG_STYLE_TABLIST,
		""ORANGE_E"server: "WHITE_E"Interiors", s, "Close", "");
}

CMD:setintexit(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new _int;
	if(sscanf(params, "d", _int))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /setintexit (interior id)\n\n"GREY_E"Stand where the way out should be.");

	if(_int < 0 || _int >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[_int][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}There is no interior with that id.");

	new Float:X, Float:Y, Float:Z;
	GetPlayerPos(playerid, X, Y, Z);

	hIntInfo[_int][IntCPX] = X;
	hIntInfo[_int][IntCPY] = Y;
	hIntInfo[_int][IntCPZ] = Z;

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET cpx=%f,cpy=%f,cpz=%f WHERE int_name='%e'",
		X, Y, Z, hIntInfo[_int][IntName]);
	MySQL_updateQuery(query);

	// Every house on this interior has its marker somewhere else now.
	new touched = 0;

	foreach(new i : Houses)
	{
		if(hInfo[i][HouseInterior] != _int) continue;
		DestroyHouseEntrance(i, TYPE_INT);
		CreateCorrectHouseExitCP(i);
		touched++;
	}

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Exit marker for "WHITE_E"%s "LB_E"moved to where you stand.", hIntInfo[_int][IntName]);
	SendClientMessage(playerid, COLOR_LB, str);

	// The marker only exists on houses. Without one there is nothing to see,
	// and that is worth saying rather than leaving it to look broken.
	if(!touched)
		SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY_E"No house uses this interior yet, so there is no arrow to show. It is saved, and appears on the first house that takes it. Use "WHITE_E"/intgo "GREY_E"to walk it now.");

	return 1;
}

CMD:setexitmarker(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");
	if(IsInHouse{playerid} == 0)
		return Error(playerid, "You must be inside a house to set its exit marker!");

	new h = GetPVarInt(playerid, "LastHouseCP");
	new _int = hInfo[h][HouseInterior];
	new Float:X, Float:Y, Float:Z;
	GetPlayerPos(playerid, X, Y, Z);

	hIntInfo[_int][IntCPX] = X;
	hIntInfo[_int][IntCPY] = Y;
	hIntInfo[_int][IntCPZ] = Z;

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE interiors SET cpx=%f,cpy=%f,cpz=%f WHERE int_name='%e'", X, Y, Z, hIntInfo[_int][IntName]);
	MySQL_updateQuery(query);

	// Every house sharing this interior template needs its marker rebuilt.
	foreach(new i : Houses)
	{
		if(hInfo[i][HouseInterior] == _int)
		{
			DestroyHouseEntrance(i, TYPE_INT);
			CreateCorrectHouseExitCP(i);
		}
	}

	format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"Exit marker for interior "WHITE_E"%s "LB_E"moved to your position.", hIntInfo[_int][IntName]);
	SendClientMessage(playerid, COLOR_LB, str);
	return 1;
}

#define HFLOOR_MAX          20      // apartments on one floor

// Repeats this floor's apartments, houses and all, upward.
CMD:hcopyfloor(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new Float:spacing, times, Float:radius;
	if(sscanf(params, "fdF(80.0)", spacing, times, radius))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /hcopyfloor (floor height) (how many floors) (radius)\n\n"GREY_E"Stand on the floor whose apartments should be repeated.");

	if(spacing < 1.0 || spacing > 100.0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}Floor height must be between 1 and 100.");
	if(times < 1 || times > 40) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}Between 1 and 40 floors.");

	new Float:px, Float:py, Float:pz;
	GetPlayerPos(playerid, px, py, pz);

	new Float:low = pz - 2.0, Float:high = pz + spacing - 2.0;

	// Everything on this floor, read out in one go. A query inside the loop
	// would throw away the rows still being read.
	new Float:hx[HFLOOR_MAX], Float:hy[HFLOOR_MAX], Float:hz[HFLOOR_MAX], Float:ha[HFLOOR_MAX];
	new Float:ox[HFLOOR_MAX], Float:oy[HFLOOR_MAX], Float:oz[HFLOOR_MAX];
	new hint[HFLOOR_MAX], hval[HFLOOR_MAX], found = 0;

	// The entrance marker is what says which floor a house is on.
	foreach(new i : Houses)
	{
		if(found >= HFLOOR_MAX) break;
		if(hInfo[i][CPOutZ] < low || hInfo[i][CPOutZ] >= high) continue;
		if(DistanceToPoint(px, py, pz, hInfo[i][CPOutX], hInfo[i][CPOutY], hInfo[i][CPOutZ]) > radius) continue;

		hx[found] = hInfo[i][CPOutX];
		hy[found] = hInfo[i][CPOutY];
		hz[found] = hInfo[i][CPOutZ];
		ha[found] = hInfo[i][SpawnOutAngle];
		ox[found] = hInfo[i][SpawnOutX];
		oy[found] = hInfo[i][SpawnOutY];
		oz[found] = hInfo[i][SpawnOutZ];
		hint[found] = hInfo[i][HouseInterior];
		hval[found] = hInfo[i][HouseValue];
		found++;
	}

	if(!found) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}No houses stand on this floor.");

	// Where the new interior ids start.
	new nextint = 0;
	for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
		if(!isnull(hIntInfo[i][IntName])) nextint = i + 1;

	if(nextint + (found * times) >= MAX_HOUSE_INTERIORS)
	{
		ShowInfoBox(playerid, "{F6F6F6}That needs "LB_E"%d {F6F6F6}interiors and only "LB_E"%d {F6F6F6}are left.", found * times, MAX_HOUSE_INTERIORS - nextint);
		return 1;
	}

	new made = 0;

	for(new k = 1; k <= times; k++)
	{
		new Float:off = spacing * float(k);

		for(new a = 0; a < found; a++)
		{
			new src = hint[a], newint = nextint++;
			new nm[40];

			format(nm, sizeof(nm), "%.24s F%d", hIntInfo[src][IntName], k + 1);

			mysql_format(g_SQL_handle, query, sizeof(query),
				"INSERT INTO interiors(int_name,intx,inty,intz,inta,cpx,cpy,cpz,interior,value,intvip,int_id,inplace) \
				 VALUES('%e',%f,%f,%f,%f,%f,%f,%f,%d,%d,%d,%d,1)",
				nm,
				hIntInfo[src][IntSpawnX], hIntInfo[src][IntSpawnY], hIntInfo[src][IntSpawnZ] + off,
				hIntInfo[src][IntSpawnAngle],
				hIntInfo[src][IntCPX], hIntInfo[src][IntCPY], hIntInfo[src][IntCPZ] + off,
				hIntInfo[src][IntInterior], hIntInfo[src][IntValue], hIntInfo[src][IntVIP], newint);
			mysql_query(g_SQL_handle, query, false);

			mysql_format(g_SQL_handle, query, sizeof(query),
				"INSERT INTO houses(hname,howner,hpass,x,y,z,a,cpx,cpy,cpz,hint,hvalue) \
				 VALUES('House For Sale!','0','INVALID_HOUSE_PASSWORD',%f,%f,%f,%f,%f,%f,%f,%d,%d)",
				ox[a], oy[a], oz[a] + off, ha[a],
				hx[a], hy[a], hz[a] + off, newint, hval[a]);
			mysql_query(g_SQL_handle, query, false);

			made++;
		}
	}

	ShowInfoBox(playerid, "{F6F6F6}Made "LB_E"%d {F6F6F6}apartments across "LB_E"%d {F6F6F6}floors. Restarting the mode to bring them in.", made, times);

	// The house lists are built once at startup, so they have to be rebuilt.
	SetTimer("HouseFloorRestart", 3000, false);
	return 1;
}

forward HouseFloorRestart();
public HouseFloorRestart()
{
	SendRconCommand("gmx");
	return 1;
}

#define HLINK_MAX           80      // doors, and rooms, considered at once

// Matches houses to the in-place interiors standing inside them.
CMD:hrelink(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new Float:radius, confirm[8];
	if(sscanf(params, "fs[8]", radius, confirm) || strcmp(confirm, "yes", true))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /hrelink (radius) yes\n\n"GREY_E"Stand in the middle of the building. Every house in range is matched to the in-place room inside it.");

	if(radius < 5.0 || radius > 500.0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}Radius must be between 5 and 500.");

	new Float:px, Float:py, Float:pz;
	GetPlayerPos(playerid, px, py, pz);

	// The doors in range.
	new house[HLINK_MAX], houses = 0;

	foreach(new i : Houses)
	{
		if(houses >= HLINK_MAX) break;
		if(DistanceToPoint(px, py, pz, hInfo[i][CPOutX], hInfo[i][CPOutY], hInfo[i][CPOutZ]) > radius) continue;
		house[houses++] = i;
	}

	if(!houses) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}No houses stand within that radius.");

	// The rooms in range, and whether each has been claimed yet.
	new room[HLINK_MAX], taken[HLINK_MAX], rooms = 0;

	for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
	{
		if(rooms >= HLINK_MAX) break;
		if(isnull(hIntInfo[i][IntName])) continue;
		if(!hIntInfo[i][IntInPlace]) continue;
		if(DistanceToPoint(px, py, pz, hIntInfo[i][IntSpawnX], hIntInfo[i][IntSpawnY], hIntInfo[i][IntSpawnZ]) > radius) continue;

		room[rooms] = i;
		taken[rooms] = 0;
		rooms++;
	}

	if(!rooms) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}No in-place interiors stand within that radius.");

	new linked = 0, missed = 0;

	for(new a = 0; a < houses; a++)
	{
		new hh = house[a], best = -1;
		new Float:bestd = 25.0;

		for(new b = 0; b < rooms; b++)
		{
			if(taken[b]) continue;

			new r = room[b];

			// Same floor first: a room one storey up is nearer in a straight
			// line than one across the landing, and would win on distance.
			new Float:dz = hIntInfo[r][IntSpawnZ] - hInfo[hh][CPOutZ];
			if(dz < -3.0 || dz > 3.0) continue;

			new Float:d = DistanceToPoint(hInfo[hh][CPOutX], hInfo[hh][CPOutY], hInfo[hh][CPOutZ],
				hIntInfo[r][IntSpawnX], hIntInfo[r][IntSpawnY], hIntInfo[r][IntSpawnZ]);

			if(d >= bestd) continue;
			bestd = d;
			best = b;
		}

		if(best == -1) { missed++; continue; }

		taken[best] = 1;
		hInfo[hh][HouseInterior] = room[best];

		format(query, sizeof(query), "UPDATE houses SET hint=%d WHERE house_id=%d", room[best], hInfo[hh][HouseID]);
		MySQL_updateQuery(query);

		DestroyHouseEntrance(hh, TYPE_INT);
		CreateCorrectHouseExitCP(hh);
		linked++;
	}

	ShowInfoBox(playerid, "{F6F6F6}Linked "LB_E"%d {F6F6F6}houses to their rooms. "RED_E"%d {F6F6F6}found no room within 25 metres.", linked, missed);
	return 1;
}

// Removes every interior whose name carries this text, and every house that
// uses one. The tower is left standing and empty, ready to be set up properly.
CMD:hwipe(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new find[40], confirm[8], cut = -1;

	// Walk to the last space; what follows it is the confirmation.
	for(new i = 0; params[i] != EOS; i++)
		if(params[i] == ' ') cut = i;

	if(cut > 0 && cut < 39)
	{
		strmid(find, params, 0, cut);
		strmid(confirm, params, cut + 1, strlen(params), sizeof(confirm));
	}

	if(cut < 1 || strcmp(confirm, "yes", true))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /hwipe (part of the interior name) yes\n\n"RED_E"Deletes those interiors and every house using them.{F6F6F6} Build objects are not touched.");

	if(strlen(find) < 4)
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}Give at least four characters, or this would take half the map with it.");

	new hit[MAX_HOUSE_INTERIORS], hits = 0;

	for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
	{
		if(isnull(hIntInfo[i][IntName])) continue;
		if(strfind(hIntInfo[i][IntName], find, true) == -1) continue;
		hit[i] = 1;
		hits++;
	}

	if(!hits) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}No interior carries that name.");

	// Houses first, so nobody is left standing in a room that no longer exists.
	new doomed[MAX_HOUSES], gone = 0;

	foreach(new i : Houses)
	{
		if(!hit[hInfo[i][HouseInterior]]) continue;
		if(gone >= MAX_HOUSES) break;
		doomed[gone++] = i;
	}

	for(new k = 0; k < gone; k++)
	{
		new i = doomed[k];

		foreach(new p : Player)
		{
			if(IsPlayerInHouse(p, i)) ExitHouse(p, i);
		}

		DestroyHouseEntrance(i, TYPE_OUT);
		DestroyHouseEntrance(i, TYPE_INT);
		DestroyDynamicMapIcon(HouseMIcon[i]);
		DestroyDynamic3DTextLabel(HouseLabel[i]);

		format(query, sizeof(query), "DELETE FROM houses WHERE house_id=%d", hInfo[i][HouseID]);
		MySQL_updateQuery(query);

		Iter_Remove(Houses, i);
	}

	mysql_format(g_SQL_handle, query, sizeof(query), "DELETE FROM interiors WHERE int_name LIKE '%%%e%%'", find);
	MySQL_updateQuery(query);

	ShowInfoBox(playerid, "{F6F6F6}Removed "LB_E"%d {F6F6F6}interiors and "LB_E"%d {F6F6F6}houses. Restarting so the numbering settles.", hits, gone);

	SetTimer("HouseFloorRestart", 3000, false);
	return 1;
}

// Removes every house made after the one named. Interiors are left alone.
// Sets the price of a run of houses, by id.
CMD:hpriceid(playerid, params[])
{
    if(pAdmin[playerid] < 8)
        return Error(playerid, "You are not authorized to use this command!");

    new from, to, value;
    if(sscanf(params, "ddd", from, to, value))
        return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /hpriceid (first id) (last id) (price)\n\n"GREY_E"Both ends are included.");

    if(to < from) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}The last id must not be lower than the first.");
    if(value < MIN_HOUSE_VALUE || value > MAX_HOUSE_VALUE) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HVALUE);

    new done = 0;

    foreach(new i : Houses)
    {
        if(hInfo[i][HouseID] < from || hInfo[i][HouseID] > to) continue;

        hInfo[i][HouseValue] = value;

        format(query, sizeof(query), "UPDATE houses SET hvalue=%d WHERE house_id=%d", value, hInfo[i][HouseID]);
        MySQL_updateQuery(query);

        UpdateHouseText(i);
        done++;
    }

    if(!done) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}No houses carry an id in that range.");

    ShowInfoBox(playerid, "{F6F6F6}Priced "LB_E"%d {F6F6F6}houses at "LG_E"$%s{F6F6F6}.", done, ToCurrency(value));
    return 1;
}

// Sets the price of every house standing near you.
CMD:hprices(playerid, params[])
{
    if(pAdmin[playerid] < 8)
        return Error(playerid, "You are not authorized to use this command!");

    new Float:radius, value;
    if(sscanf(params, "fd", radius, value))
        return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /hprices (radius) (price)\n\n"GREY_E"Stand in the middle of the building.");

    if(radius < 5.0 || radius > 500.0) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}Radius must be between 5 and 500.");
    if(value < MIN_HOUSE_VALUE || value > MAX_HOUSE_VALUE) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HVALUE);

    new Float:px, Float:py, Float:pz, done = 0;
    GetPlayerPos(playerid, px, py, pz);

    foreach(new i : Houses)
    {
        if(DistanceToPoint(px, py, pz, hInfo[i][CPOutX], hInfo[i][CPOutY], hInfo[i][CPOutZ]) > radius) continue;

        hInfo[i][HouseValue] = value;

        format(query, sizeof(query), "UPDATE houses SET hvalue=%d WHERE house_id=%d", value, hInfo[i][HouseID]);
        MySQL_updateQuery(query);

        UpdateHouseText(i);
        done++;
    }

    if(!done) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}No houses stand within that radius.");

    ShowInfoBox(playerid, "{F6F6F6}Priced "LB_E"%d {F6F6F6}houses at "LG_E"$%s{F6F6F6}.", done, ToCurrency(value));
    return 1;
}

CMD:hdelabove(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new after, confirm[8];
	if(sscanf(params, "dS()[8]", after, confirm) || strcmp(confirm, "yes", true))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /hdelabove (house id) yes\n\n"RED_E"Deletes every house with a higher id than that one.{F6F6F6} Interiors and build objects are not touched.");

	new doomed[MAX_HOUSES], gone = 0;

	// Walk first, and only note what has to go.
	foreach(new i : Houses)
	{
		if(hInfo[i][HouseID] <= after) continue;
		if(gone >= MAX_HOUSES) break;
		doomed[gone++] = i;
	}

	// Then take them out, with nothing left walking the list.
	for(new k = 0; k < gone; k++)
	{
		new i = doomed[k];

		foreach(new p : Player)
		{
			if(IsPlayerInHouse(p, i)) ExitHouse(p, i);
		}

		DestroyHouseEntrance(i, TYPE_OUT);
		DestroyHouseEntrance(i, TYPE_INT);
		DestroyDynamicMapIcon(HouseMIcon[i]);
		DestroyDynamic3DTextLabel(HouseLabel[i]);

		Iter_Remove(Houses, i);
	}

	if(!gone) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}There are no houses above that id.");

	format(query, sizeof(query), "DELETE FROM houses WHERE house_id > %d", after);
	MySQL_updateQuery(query);

	ShowInfoBox(playerid, "{F6F6F6}Removed "LB_E"%d {F6F6F6}houses above "LB_E"#%d{F6F6F6}. Interiors were left as they are.", gone, after);
	return 1;
}

CMD:removehouse(playerid, params[])
{
	new h;
	if(pAdmin[playerid] < 8) return Error(playerid, "You are not authorized to use this command!");
	if(sscanf(params, "d", h)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_REMOVEHOUSE);

	h = GetHouseIndexFromID(h);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);

	foreach(new i : Player)
	{
		if(IsPlayerInHouse(i, h))
		{
			ExitHouse(i, h);
		}
	}
	DestroyHouseEntrance(h, TYPE_OUT);
	DestroyHouseEntrance(h, TYPE_INT);
	DestroyDynamicMapIcon(HouseMIcon[h]);
	DestroyDynamic3DTextLabel(HouseLabel[h]);
	ShowInfoBox(playerid, I_H_DESTROYED, h);
	format(query, sizeof(query), "DELETE FROM `houses` WHERE house_id=%d", hInfo[h][HouseID]);
	MySQL_updateQuery(query);
	Iter_Remove(Houses, h);
	return 1;
}

/*CMD:createhint(playerid, params[])
{
	new filename[HOUSEFILE_LENGTH], h = GetFreeInteriorID(), value, name[31], interior = GetPlayerInterior(playerid);
	if(!IsPlayerAdmin(playerid)) return 0;
	if(sscanf(params, "ds[30]", value, name)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_CREATEHINT);
	if(h < 0)
	{
		ShowInfoBox(playerid, E_TOO_MANY_HINTS, MAX_HOUSE_INTERIORS);
		return 1;
	}
	if(value < MIN_HINT_VALUE || value > MAX_HINT_VALUE) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HINT_VALUE);
	if(name[30]) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HINT_LENGTH);
	else
	{
		format(filename, sizeof(filename), HINT_FILEPATH, h);
		fcreate(filename);
		GetPlayerPos(playerid, Xp, Yp, Zp);
		GetPlayerFacingAngle(playerid, Angle);
		hIntInfo[h][IntCPX] = Xp, hIntInfo[h][IntCPY] = Yp, hIntInfo[h][IntCPZ] = Zp;
		hIntInfo[h][IntInterior] = interior, hIntInfo[h][IntSpawnAngle] = (Angle + 180.0), format(hIntInfo[h][IntName], 30, "%s", name), hIntInfo[h][IntValue] = value;
		new INI:file = INI_Open(filename);
		INI_WriteFloat(file, "CPX", Xp);
		INI_WriteFloat(file, "CPY", Yp);
		INI_WriteFloat(file, "CPZ", Zp);
		INI_WriteString(file, "Name", name);
		INI_WriteInt(file, "Value", value);
		GetPosInFrontOfPlayer(playerid, Xp, Yp, -2.5);
		INI_WriteFloat(file, "SpawnX", Xp);
		INI_WriteFloat(file, "SpawnY", Yp);
		INI_WriteFloat(file, "SpawnZ", Zp);
		INI_WriteFloat(file, "Angle", hIntInfo[h][IntSpawnAngle]);
		INI_WriteInt(file, "Interior", interior);
		INI_Close(file);
		hIntInfo[h][IntSpawnX] = Xp, hIntInfo[h][IntSpawnY] = Yp, hIntInfo[h][IntSpawnZ] = Zp;
		ShowInfoBox(playerid, I_HINT_CREATED, h, value, name);
	}
	return 1;
}*/

CMD:gh(playerid, params[]) return cmd_gohouse(playerid, params);
CMD:gotohouse(playerid, params[]) return cmd_gohouse(playerid, params);
CMD:gohouse(playerid, params[])
{
	if(!CanPlayerTeleport(playerid)) return true;
	
	if(InDM[playerid] != 0)
	{
		Error(playerid, "You can't teleport to houses while in a DM!");
		return true;
	}
	if(doingStunt[playerid] != 0)
	{
		Error(playerid, "You can't teleport to houses in this area!");
		return true;
	}
	
	if(InEvent[playerid] != 0) return Error(playerid, "You can't teleport to houses in an event!");
	
	new h;
	
	if(sscanf(params, "d", h)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_GOTOHOUSE);

	h = GetHouseIndexFromID(h);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);


	SetPlayerPosition(playerid, hInfo[h][SpawnOutX], hInfo[h][SpawnOutY], hInfo[h][SpawnOutZ], hInfo[h][SpawnOutAngle]+180);
	ShowInfoBox(playerid, I_TELEPORT_MSG, h);
	return 1;
}

//can be deleted if the fix works
/*CMD:sellhouse(playerid, params[])
{
	if(pAdmin[playerid] < 7)
		return Error(playerid, "You are not authorized to use this command!");

	new h;
	if(sscanf(params, "d", h)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_SELLHOUSE);
	if(!strcmp(hInfo[h][HouseOwner], INVALID_HOWNER_NAME, CASE_SENSETIVE)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_H_A_F_SALE);
	else
	{
		//h = GetHouseIndexFromID(h);
		ShowInfoBox(playerid, I_H_SOLD, h+1);
		
		format(hInfo[h][HouseOwner], MAX_PLAYER_NAME, "%s", INVALID_HOWNER_NAME);
		format(hInfo[h][HousePassword], 30, "%s", "INVALID_HOUSE_PASSWORD");
		format(hInfo[h][HouseName], MAX_HOUSE_NAME, "%s", DEFAULT_HOUSE_NAME);
		hInfo[h][HouseStorage] = 0;
		hInfo[h][HousePrivacy] = 0;
		hInfo[h][HouseForSale] = 0;
		format(query, sizeof(query), "UPDATE houses SET hname='House For Sale!',howner='INVALID_PLAYER_ID',hpass='INVALID_HOUSE_PASSWORD',hstorage=0,hprivacy=0,last_visited=0,hforsale=0 WHERE house_id=%d", hInfo[h][HouseID]);
		MySQL_updateQuery(query);

		foreach(new i : Player)
		{
			if(IsPlayerInHouse(i, h))
			{
				ExitHouse(i, h);
				ShowInfoBoxEx(i, COLOR_INFO, I_TO_PLAYERS_HSOLD);
			}
		}
		DestroyDynamicMapIcon(HouseMIcon[h]);
		HouseMIcon[h] = 0;
		UpdateHouseText(h);
	}
	return 1;
}*/

//start of attempted bug fix, debug_mode ON
CMD:selloldhouses(playerid)
{
    if(pAdmin[playerid] != 8) return Error(playerid, "You are not authorized to use this command!");
 
    MySQL_query("SELECT last_visited FROM houses ORDER BY house_id", true, "SellOldHouses", "i", playerid);
    print("called /selloldhouses");
    return 1;
}
 
CMD:sellhouse(playerid, params[])
{
    return Error(playerid, "This command was removed. Use "WHITE_E"/hsell "GREY_E"instead.");
    #pragma unused params
}

 
function SellOldHouses(playerid)
{
	new housesSold, rows = MySQL_rowCount();

	print("Debug 1/5: Function called!");
	iTemp = gettime() - 86400 * 31;
	if(rows)
	{
		print("Debug 2/5: Rows found!");
		for(new h; h < rows; h++)
		{
			printf("Debug 3/5: Calling row ID %d...", h);
			new lastvisit_date = cache_get_row_int(h, 0);
			if(iTemp > lastvisit_date && lastvisit_date != 0)
			{
				printf("Debug 4/5: House %d being deleted", h);
				format(hInfo[h][HousePassword], 30, "%s", "INVALID_HOUSE_PASSWORD");
				format(hInfo[h][HouseName], MAX_HOUSE_NAME, "%s", DEFAULT_HOUSE_NAME);
				hInfo[h][HouseStorage] = 0;
				hInfo[h][HousePrivacy] = 0;
				hInfo[h][HouseForSale] = 0;
 				hInfo[h][HouseOwner] = 0;
 				print("Debug 4.33/5: Continued");
				format(query, sizeof(query), "UPDATE houses SET hname='House For Sale!',howner = 0 ,hpass='INVALID_HOUSE_PASSWORD',hstorage=0,hforsale=0,hprivacy=0,last_visited=0 WHERE house_id=%d", hInfo[h][HouseID]);
				MySQL_updateQuery(query);
 				
 				print("Debug 4.66/5: Continued");
				foreach(new i : Player)
				{
					if(IsPlayerInHouse(i, h))
					{
						ExitHouse(i, h);
						ShowInfoBoxEx(i, COLOR_INFO, I_TO_PLAYERS_HSOLD);
					}
				}
				DestroyDynamicMapIcon(HouseMIcon[h]);
				HouseMIcon[h] = 0;
				UpdateHouseText(h);
				housesSold++;
				print("Debug 4.99/5: Finished");
			}
		}
	}
	printf("Debug 5/5: Total houses %d", housesSold);
	if(pHidden[playerid] == 0)
		format(str, sizeof(str), ""YELLOW_E"- LRF - "WHITEP_E"Administrator %s(%i) has sold all houses not visited for 30 days.", pName[playerid], playerid);
	else
		format(str, sizeof(str), ""YELLOW_E"- LRF - "WHITEP_E"All houses not visited for 30 days have been sold by an Administrator.");
	SendClientMessageToAll(COLOR_WHITEP, str);
	format(str, sizeof(str), ""YELLOW_E"- LRF - "WHITEP_E"A total of %d houses have been sold!", housesSold);
	SendClientMessageToAll(COLOR_WHITEP, str);
 
	format(tmp, sizeof(tmp), "4Server: 2Administrator %s(%i) has sold all houses not visited for 30 days.", pName[playerid], playerid);
	IRC_GroupSay(ircGroup, IRC_CHANNEL, tmp), IRC_GroupSay(ircGroup, IRC_aCHANNEL, tmp);
	return 1;
}

function SellHouse(playerid, h)
{  
 
    format(hInfo[h][HousePassword], 30, "%s", "INVALID_HOUSE_PASSWORD");
    format(hInfo[h][HouseName], MAX_HOUSE_NAME, "%s", DEFAULT_HOUSE_NAME);
    hInfo[h][HouseStorage] = 0;
    hInfo[h][HousePrivacy] = 0;
    hInfo[h][HouseForSale] = 0;
    hInfo[h][HouseOwner] = 0;
    format(query, sizeof(query), "UPDATE houses SET hname='House For Sale!',howner=0,hpass='INVALID_HOUSE_PASSWORD',hstorage=0,hprivacy=0,last_visited=0,hforsale=0 WHERE house_id=%d", hInfo[h][HouseID]);
    MySQL_updateQuery(query);
   
    foreach(new i : Player)
    {
        if(IsPlayerInHouse(i, h))
        {
            ExitHouse(i, h);
            ShowInfoBoxEx(i, COLOR_INFO, I_TO_PLAYERS_HSOLD);
        }
    }
    DestroyDynamicMapIcon(HouseMIcon[h]);
    HouseMIcon[h] = 0;
    UpdateHouseText(h);

    //update player spawn
    format(query, sizeof(query), "UPDATE players SET spawnplace=-1 WHERE reg_id=%d", pRegID[playerid]);
    MySQL_updateQuery(query);
    return 1;
}
//end of attempted bug fix


//can be deleted if the fix works
/*CMD:selloldhouses(playerid, params[])
{
	if(pAdmin[playerid] != 8)
		return Error(playerid, "You are not authorized to use this command!");

	MySQL_query("SELECT last_visited FROM houses ORDER BY house_id", true, "SellOldHouses", "i", playerid);
	return 1;
 }

function SellOldHouses(playerid)
{
	new housesSold;
	iTemp = gettime() - 86400 * 31;
	new rows = MySQL_rowCount();
	if(rows)
	{
		for(new h; h < rows; h++)
		{
			new lastvisit_date = cache_get_row_int(h, 0);
			if(iTemp > lastvisit_date && lastvisit_date != 0)
			{
				format(hInfo[h][HouseOwner], MAX_PLAYER_NAME, "%s", INVALID_HOWNER_NAME);
				format(hInfo[h][HousePassword], 30, "%s", "INVALID_HOUSE_PASSWORD");
				format(hInfo[h][HouseName], MAX_HOUSE_NAME, "%s", DEFAULT_HOUSE_NAME);
				hInfo[h][HouseStorage] = 0;
				hInfo[h][HousePrivacy] = 0;
				hInfo[h][HouseForSale] = 0;

				format(query, sizeof(query), "UPDATE houses SET hname='House For Sale!',howner='INVALID_PLAYER_ID',hpass='INVALID_HOUSE_PASSWORD',hstorage=0,hforsale=0,hprivacy=0,last_visited=0 WHERE house_id=%d", hInfo[h][HouseID]);
				MySQL_updateQuery(query);

				foreach(new i : Player)
				{
					if(IsPlayerInHouse(i, h))
					{
						ExitHouse(i, h);
						ShowInfoBoxEx(i, COLOR_INFO, I_TO_PLAYERS_HSOLD);
					}
				}
				DestroyDynamicMapIcon(HouseMIcon[h]);
				HouseMIcon[h] = 0;
				UpdateHouseText(h);
				housesSold++;
			}
		}
	}
	if(pHidden[playerid] == 0)
		format(str, sizeof(str), ""YELLOW_E"- LRF - "WHITEP_E"Administrator %s(%i) has sold all houses not visited for 30 days.", pName[playerid], playerid);
	else
		format(str, sizeof(str), ""YELLOW_E"- LRF - "WHITEP_E"All houses not visited for 30 days have been sold by an Administrator.");
	SendClientMessageToAll(COLOR_WHITEP, str);
	format(str, sizeof(str), ""YELLOW_E"- LRF - "WHITEP_E"A total of %d houses have been sold!", housesSold);
	SendClientMessageToAll(COLOR_WHITEP, str);

	format(tmp, sizeof(tmp), "4Server: 2Administrator %s(%i) has sold all houses not visited for 30 days.", pName[playerid], playerid);
	IRC_GroupSay(ircGroup, IRC_CHANNEL, tmp), IRC_GroupSay(ircGroup, IRC_aCHANNEL, tmp);
	return 1;
}*/

CMD:changeprice(playerid, params[])
{
	if(pAdmin[playerid] < 7)
		return Error(playerid, "You are not authorized to use this command!");

	new h, price;
	if(sscanf(params, "dd", h, price)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_CHANGEPRICE);

	h = GetHouseIndexFromID(h);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);

	if(price < MIN_HOUSE_VALUE || price > MAX_HOUSE_VALUE) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HVALUE);
	//h = GetHouseIndexFromID(h);
	hInfo[h][HouseValue] = price;

	format(query, sizeof(query), "UPDATE houses SET hvalue=%d WHERE house_id=%d", price, hInfo[h][HouseID]);
	MySQL_updateQuery(query);
	
	ShowInfoBox(playerid, I_H_PRICE_CHANGED, h, price);
	UpdateHouseText(h);
	return 1;
}

CMD:changehname(playerid, params[])
{
	if(pAdmin[playerid] < 7)
		return Error(playerid, "You are not authorized to use this command!");
	new h;
	if(sscanf(params, "ds[30]", h, tmp)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /changehname (houseid) (new name)");

	h = GetHouseIndexFromID(h);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);

	//h = GetHouseIndexFromID(h);
	
	format(hInfo[h][HouseName], MAX_HOUSE_NAME, "%s", tmp);

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE houses SET hname='%e' WHERE house_id=%d", tmp, hInfo[h][HouseID]);
	MySQL_updateQuery(query);

	ShowInfoBox(playerid, "{F6F6F6}The name for house ID "LB_E"%d {F6F6F6}has been changed to "LB_E"%s{F6F6F6}.", h, tmp);
	UpdateHouseText(h);
	return 1;
}
CMD:changeowner(playerid, params[])
{
	if(pAdmin[playerid] < 7)
		return Error(playerid, "You are not authorized to use this command!");
	new h, pid;
	if(sscanf(params, "dd", h, pid)) 
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /changeowner (houseid) (new owner id).");

	h = GetHouseIndexFromID(h);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);

	//h = GetHouseIndexFromID(h);
	if(!IsPlayerConnected(pid))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Error:player not found.");

	hInfo[h][HouseOwner] = pRegID[pid];
	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE houses SET howner=%d WHERE house_id=%d", pRegID[pid], hInfo[h][HouseID]);
	MySQL_updateQuery(query);

	ShowInfoBox(playerid, "{F6F6F6}The owner for house ID "LB_E"#%d {F6F6F6}has been changed to "LB_E"%s{F6F6F6}.", hInfo[h][HouseID], pName[pid]);
	UpdateHouseText(h);
	return 1;
}

CMD:movehouse(playerid, params[])
{
	if(pAdmin[playerid] < 7)
		return Error(playerid, "You are not authorized to use this command!");

	new h;
	if(sscanf(params, "d", h)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_MOVEHOUSE);

	h = GetHouseIndexFromID(h);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);

	//h = GetHouseIndexFromID(h);
	
	new Float:cpX, Float:cpY, Float:cpZ;
	new Float:outX, Float:outY, Float:outZ, Float:outA;
	new labeltext[300];


	GetPlayerPos(playerid, cpX, cpY, cpZ);
	GetPlayerFacingAngle(playerid, Angle);

	GetPlayerPos(playerid, outX, outY, outZ);
	GetPosInFrontOfPlayer(playerid, outX, outY, -2.5);
	outA = (180.0 + Angle);

	DestroyHouseEntrance(h, TYPE_OUT);
	DestroyDynamicMapIcon(HouseMIcon[h]);
	DestroyDynamic3DTextLabel(HouseLabel[h]);
	format(hInfo[h][HouseLocation], 30, "%s", GetHouseLocation(h));
	hInfo[h][CPOutX] = cpX, hInfo[h][CPOutY] = cpY, hInfo[h][CPOutZ] = cpZ;
	hInfo[h][SpawnOutX] = outX, hInfo[h][SpawnOutY] = outY, hInfo[h][SpawnOutZ] = outZ, hInfo[h][SpawnOutAngle] = outA;
	new s[32];
	mysql_format(g_SQL_handle, query, 256, "SELECT name FROM players WHERE reg_id = %d", hInfo[h][HouseOwner]);
	mysql_query(g_SQL_handle, query, true);
	cache_get_field_content(0, "name", s);	
	if(hInfo[h][HouseOwner] == 0)
	{
		BuildHouseLabel(h, labeltext, sizeof(labeltext));
		HouseMIcon[h] = 0;
	}
	else
	{
		BuildHouseLabel(h, labeltext, sizeof(labeltext));
		HouseMIcon[h] = 0;
	}
	
	HouseLabel[h] = CreateDynamic3DTextLabel(labeltext, COLOR_GREEN, cpX, cpY, cpZ+0.7, TEXTLABEL_DISTANCE, .testlos = 1, .worldid = 0, .interiorid = 0);
	HousePickupOut[h] = CreateDynamicPickup(GetHousePickupModel(h), PICKUP_TYPE, cpX, cpY, cpZ, 0, 0, -1, 30.0);

	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE houses SET x=%f,y=%f,z=%f,a=%f,cpx=%f,cpy=%f,cpz=%f,hlocation='%e' WHERE house_id=%d", outX, outY, cpZ, outA, cpX, cpY, cpZ, hInfo[h][HouseLocation], hInfo[h][HouseID]);
	MySQL_updateQuery(query);
	
	ShowInfoBox(playerid, I_H_MOVED, h);
	return 1;
}
CMD:reloadhouse(playerid, params[])
{
	if(pAdmin[playerid] < 7)
		return Error(playerid, "You are not authorized to use this command!");

	new h;
	new labeltext[300];
	if(sscanf(params, "d", h)) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_CMD_USAGE_RELOADHOUSE);

	h = GetHouseIndexFromID(h);
	if(h == -1) return ShowInfoBoxEx(playerid, COLOR_SYSTEM, E_INVALID_HID);



	//h = GetHouseIndexFromID(h);
	DestroyHouseEntrance(h, TYPE_OUT);
	DestroyDynamicMapIcon(HouseMIcon[h]);
	DestroyDynamic3DTextLabel(HouseLabel[h]);
	new s[32];
	mysql_format(g_SQL_handle, query, 256, "SELECT name FROM players WHERE reg_id = %d", hInfo[h][HouseOwner]);
	mysql_query(g_SQL_handle, query, true);
	cache_get_field_content(0, "name", s);	
	if(hInfo[h][HouseOwner] == 0)
	{
		BuildHouseLabel(h, labeltext, sizeof(labeltext));
		HouseMIcon[h] = 0;
	}
	else
	{
		BuildHouseLabel(h, labeltext, sizeof(labeltext));
		HouseMIcon[h] = 0;
	}

	HouseLabel[h] = CreateDynamic3DTextLabel(labeltext, COLOR_GREEN, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ]+0.7, TEXTLABEL_DISTANCE, .testlos = 1, .worldid = 0, .interiorid = 0);
	HousePickupOut[h] = CreateDynamicPickup(GetHousePickupModel(h), PICKUP_TYPE, hInfo[h][CPOutX], hInfo[h][CPOutY], hInfo[h][CPOutZ], 0, 0, -1, 30.0);
	ShowInfoBox(playerid, I_H_RELOADED, h);
	return 1;
}

enum SAZONE_MAIN { SAZONE_NAME[28], Float:SAZONE_AREA[6] }; // By BetaMaster
static const gSAZones[][SAZONE_MAIN] =
{
	{"24/7",	                	{-34.23,-186.02,1003.54,-4.24,-169.91,1003.54}},
	{"The Big Ear",	                {-410.00,1403.30,-3.00,-137.90,1681.20,200.00}},
	{"Aldea Malvada",               {-1372.10,2498.50,0.00,-1277.50,2615.30,200.00}},
	{"Angel Pine",                  {-2324.90,-2584.20,-6.10,-1964.20,-2212.10,200.00}},
	{"Arco del Oeste",              {-901.10,2221.80,0.00,-592.00,2571.90,200.00}},
	{"Avispa Country Club",         {-2646.40,-355.40,0.00,-2270.00,-222.50,200.00}},
	{"Avispa Country Club",         {-2831.80,-430.20,-6.10,-2646.40,-222.50,200.00}},
	{"Avispa Country Club",         {-2361.50,-417.10,0.00,-2270.00,-355.40,200.00}},
	{"Avispa Country Club",         {-2667.80,-302.10,-28.80,-2646.40,-262.30,71.10}},
	{"Avispa Country Club",         {-2470.00,-355.40,0.00,-2270.00,-318.40,46.10}},
	{"Avispa Country Club",         {-2550.00,-355.40,0.00,-2470.00,-318.40,39.70}},
	{"Back o Beyond",               {-1166.90,-2641.10,0.00,-321.70,-1856.00,200.00}},
	{"Bar",               	        {487.65,-88.76,998.75,512.06,-67.74,999.25}},
	{"Battery Point",               {-2741.00,1268.40,-4.50,-2533.00,1490.40,200.00}},
	{"Bayside",                     {-2741.00,2175.10,0.00,-2353.10,2722.70,200.00}},
	{"Bayside Marina",              {-2353.10,2275.70,0.00,-2153.10,2475.70,200.00}},
	{"Beacon Hill",                 {-399.60,-1075.50,-1.40,-319.00,-977.50,198.50}},
	{"Blackfield",                  {964.30,1203.20,-89.00,1197.30,1403.20,110.90}},
	{"Blackfield",                  {964.30,1403.20,-89.00,1197.30,1726.20,110.90}},
	{"Blackfield Chapel",           {1375.60,596.30,-89.00,1558.00,823.20,110.90}},
	{"Blackfield Chapel",           {1325.60,596.30,-89.00,1375.60,795.00,110.90}},
	{"Blackfield Intersection",     {1197.30,1044.60,-89.00,1277.00,1163.30,110.90}},
	{"Blackfield Intersection",     {1166.50,795.00,-89.00,1375.60,1044.60,110.90}},
	{"Blackfield Intersection",     {1277.00,1044.60,-89.00,1315.30,1087.60,110.90}},
	{"Blackfield Intersection",     {1375.60,823.20,-89.00,1457.30,919.40,110.90}},
	{"Blueberry",                   {104.50,-220.10,2.30,349.60,152.20,200.00}},
	{"Blueberry",                   {19.60,-404.10,3.80,349.60,-220.10,200.00}},
	{"Blueberry Acres",             {-319.60,-220.10,0.00,104.50,293.30,200.00}},
	{"Caligulas Casino",           {2087.30,1543.20,-89.00,2437.30,1703.20,110.90}},
	{"Caligulas Casino",           {2137.40,1703.20,-89.00,2437.30,1783.20,110.90}},
	{"Calton Heights",              {-2274.10,744.10,-6.10,-1982.30,1358.90,200.00}},
	{"Chinatown",                   {-2274.10,578.30,-7.60,-2078.60,744.10,200.00}},
	{"City Hall",                   {-2867.80,277.40,-9.10,-2593.40,458.40,200.00}},
	{"Come-A-Lot",                  {2087.30,943.20,-89.00,2623.10,1203.20,110.90}},
	{"Commerce",                    {1323.90,-1842.20,-89.00,1701.90,-1722.20,110.90}},
	{"Commerce",                    {1323.90,-1722.20,-89.00,1440.90,-1577.50,110.90}},
	{"Commerce",                    {1370.80,-1577.50,-89.00,1463.90,-1384.90,110.90}},
	{"Commerce",                    {1463.90,-1577.50,-89.00,1667.90,-1430.80,110.90}},
	{"Commerce",                    {1583.50,-1722.20,-89.00,1758.90,-1577.50,110.90}},
	{"Commerce",                    {1667.90,-1577.50,-89.00,1812.60,-1430.80,110.90}},
	{"Conference Center",           {1046.10,-1804.20,-89.00,1323.90,-1722.20,110.90}},
	{"Conference Center",           {1073.20,-1842.20,-89.00,1323.90,-1804.20,110.90}},
	{"Cranberry Station",           {-2007.80,56.30,0.00,-1922.00,224.70,100.00}},
	{"Creek",                       {2749.90,1937.20,-89.00,2921.60,2669.70,110.90}},
	{"Dillimore",                   {580.70,-674.80,-9.50,861.00,-404.70,200.00}},
	{"Downtown San Fierro",         {-2270.00,-324.10,-0.00,-1794.90,-222.50,200.00}},
	{"Downtown San Fierro",         {-2173.00,-222.50,-0.00,-1794.90,265.20,200.00}},
	{"Downtown San Fierro",         {-1982.30,744.10,-6.10,-1871.70,1274.20,200.00}},
	{"Downtown San Fierro",         {-1871.70,1176.40,-4.50,-1620.30,1274.20,200.00}},
	{"Downtown San Fierro",         {-1700.00,744.20,-6.10,-1580.00,1176.50,200.00}},
	{"Downtown San Fierro",         {-1580.00,744.20,-6.10,-1499.80,1025.90,200.00}},
	{"Downtown San Fierro",         {-2078.60,578.30,-7.60,-1499.80,744.20,200.00}},
	{"Downtown San Fierro",         {-1993.20,265.20,-9.10,-1794.90,578.30,200.00}},
	{"Downtown Los Santos",         {1463.90,-1430.80,-89.00,1724.70,-1290.80,110.90}},
	{"Downtown Los Santos",         {1724.70,-1430.80,-89.00,1812.60,-1250.90,110.90}},
	{"Downtown Los Santos",         {1463.90,-1290.80,-89.00,1724.70,-1150.80,110.90}},
	{"Downtown Los Santos",         {1370.80,-1384.90,-89.00,1463.90,-1170.80,110.90}},
	{"Downtown Los Santos",         {1724.70,-1250.90,-89.00,1812.60,-1150.80,110.90}},
	{"Downtown Los Santos",         {1370.80,-1170.80,-89.00,1463.90,-1130.80,110.90}},
	{"Downtown Los Santos",         {1378.30,-1130.80,-89.00,1463.90,-1026.30,110.90}},
	{"Downtown Los Santos",         {1391.00,-1026.30,-89.00,1463.90,-926.90,110.90}},
	{"Downtown Los Santos",         {1507.50,-1385.20,110.90,1582.50,-1325.30,335.90}},
	{"East Beach",                  {2632.80,-1852.80,-89.00,2959.30,-1668.10,110.90}},
	{"East Beach",                  {2632.80,-1668.10,-89.00,2747.70,-1393.40,110.90}},
	{"East Beach",                  {2747.70,-1668.10,-89.00,2959.30,-1498.60,110.90}},
	{"East Beach",                  {2747.70,-1498.60,-89.00,2959.30,-1120.00,110.90}},
	{"East Los Santos",             {2421.00,-1628.50,-89.00,2632.80,-1454.30,110.90}},
	{"East Los Santos",             {2222.50,-1628.50,-89.00,2421.00,-1494.00,110.90}},
	{"East Los Santos",             {2266.20,-1494.00,-89.00,2381.60,-1372.00,110.90}},
	{"East Los Santos",             {2381.60,-1494.00,-89.00,2421.00,-1454.30,110.90}},
	{"East Los Santos",             {2281.40,-1372.00,-89.00,2381.60,-1135.00,110.90}},
	{"East Los Santos",             {2381.60,-1454.30,-89.00,2462.10,-1135.00,110.90}},
	{"East Los Santos",             {2462.10,-1454.30,-89.00,2581.70,-1135.00,110.90}},
	{"Easter Basin",                {-1794.90,249.90,-9.10,-1242.90,578.30,200.00}},
	{"Easter Basin",                {-1794.90,-50.00,-0.00,-1499.80,249.90,200.00}},
	{"Easter Bay Airport",          {-1499.80,-50.00,-0.00,-1242.90,249.90,200.00}},
	{"Easter Bay Airport",          {-1794.90,-730.10,-3.00,-1213.90,-50.00,200.00}},
	{"Easter Bay Airport",          {-1213.90,-730.10,0.00,-1132.80,-50.00,200.00}},
	{"Easter Bay Airport",          {-1242.90,-50.00,0.00,-1213.90,578.30,200.00}},
	{"Easter Bay Airport",          {-1213.90,-50.00,-4.50,-947.90,578.30,200.00}},
	{"Easter Bay Airport",          {-1315.40,-405.30,15.40,-1264.40,-209.50,25.40}},
	{"Easter Bay Airport",          {-1354.30,-287.30,15.40,-1315.40,-209.50,25.40}},
	{"Easter Bay Airport",          {-1490.30,-209.50,15.40,-1264.40,-148.30,25.40}},
	{"Easter Bay Chemicals",        {-1132.80,-768.00,0.00,-956.40,-578.10,200.00}},
	{"Easter Bay Chemicals",        {-1132.80,-787.30,0.00,-956.40,-768.00,200.00}},
	{"El Castillo del Diablo",      {-464.50,2217.60,0.00,-208.50,2580.30,200.00}},
	{"El Castillo del Diablo",      {-208.50,2123.00,-7.60,114.00,2337.10,200.00}},
	{"El Castillo del Diablo",      {-208.50,2337.10,0.00,8.40,2487.10,200.00}},
	{"El Corona",                   {1812.60,-2179.20,-89.00,1970.60,-1852.80,110.90}},
	{"El Corona",                   {1692.60,-2179.20,-89.00,1812.60,-1842.20,110.90}},
	{"El Quebrados",                {-1645.20,2498.50,0.00,-1372.10,2777.80,200.00}},
	{"Esplanade East",              {-1620.30,1176.50,-4.50,-1580.00,1274.20,200.00}},
	{"Esplanade East",              {-1580.00,1025.90,-6.10,-1499.80,1274.20,200.00}},
	{"Esplanade East",              {-1499.80,578.30,-79.60,-1339.80,1274.20,20.30}},
	{"Esplanade North",             {-2533.00,1358.90,-4.50,-1996.60,1501.20,200.00}},
	{"Esplanade North",             {-1996.60,1358.90,-4.50,-1524.20,1592.50,200.00}},
	{"Esplanade North",             {-1982.30,1274.20,-4.50,-1524.20,1358.90,200.00}},
	{"Fallen Tree",                 {-792.20,-698.50,-5.30,-452.40,-380.00,200.00}},
	{"Fallow Bridge",               {434.30,366.50,0.00,603.00,555.60,200.00}},
	{"Fern Ridge",                  {508.10,-139.20,0.00,1306.60,119.50,200.00}},
	{"Financial",                   {-1871.70,744.10,-6.10,-1701.30,1176.40,300.00}},
	{"Fishers Lagoon",             {1916.90,-233.30,-100.00,2131.70,13.80,200.00}},
	{"Flint Intersection",          {-187.70,-1596.70,-89.00,17.00,-1276.60,110.90}},
	{"Flint Range",                 {-594.10,-1648.50,0.00,-187.70,-1276.60,200.00}},
	{"Fort Carson",                 {-376.20,826.30,-3.00,123.70,1220.40,200.00}},
	{"Foster Valley",               {-2270.00,-430.20,-0.00,-2178.60,-324.10,200.00}},
	{"Foster Valley",               {-2178.60,-599.80,-0.00,-1794.90,-324.10,200.00}},
	{"Foster Valley",               {-2178.60,-1115.50,0.00,-1794.90,-599.80,200.00}},
	{"Foster Valley",               {-2178.60,-1250.90,0.00,-1794.90,-1115.50,200.00}},
	{"Frederick Bridge",            {2759.20,296.50,0.00,2774.20,594.70,200.00}},
	{"Gant Bridge",                 {-2741.40,1659.60,-6.10,-2616.40,2175.10,200.00}},
	{"Gant Bridge",                 {-2741.00,1490.40,-6.10,-2616.40,1659.60,200.00}},
	{"Ganton",                      {2222.50,-1852.80,-89.00,2632.80,-1722.30,110.90}},
	{"Ganton",                      {2222.50,-1722.30,-89.00,2632.80,-1628.50,110.90}},
	{"Garcia",                      {-2411.20,-222.50,-0.00,-2173.00,265.20,200.00}},
	{"Garcia",                      {-2395.10,-222.50,-5.30,-2354.00,-204.70,200.00}},
	{"Garver Bridge",               {-1339.80,828.10,-89.00,-1213.90,1057.00,110.90}},
	{"Garver Bridge",               {-1213.90,950.00,-89.00,-1087.90,1178.90,110.90}},
	{"Garver Bridge",               {-1499.80,696.40,-179.60,-1339.80,925.30,20.30}},
	{"Glen Park",                   {1812.60,-1449.60,-89.00,1996.90,-1350.70,110.90}},
	{"Glen Park",                   {1812.60,-1100.80,-89.00,1994.30,-973.30,110.90}},
	{"Glen Park",                   {1812.60,-1350.70,-89.00,2056.80,-1100.80,110.90}},
	{"Green Palms",                 {176.50,1305.40,-3.00,338.60,1520.70,200.00}},
	{"Greenglass College",          {964.30,1044.60,-89.00,1197.30,1203.20,110.90}},
	{"Greenglass College",          {964.30,930.80,-89.00,1166.50,1044.60,110.90}},
	{"Hampton Barns",               {603.00,264.30,0.00,761.90,366.50,200.00}},
	{"Hankypanky Point",            {2576.90,62.10,0.00,2759.20,385.50,200.00}},
	{"Harry Gold Parkway",          {1777.30,863.20,-89.00,1817.30,2342.80,110.90}},
	{"Hashbury",                    {-2593.40,-222.50,-0.00,-2411.20,54.70,200.00}},
	{"Hilltop Farm",                {967.30,-450.30,-3.00,1176.70,-217.90,200.00}},
	{"Hunter Quarry",               {337.20,710.80,-115.20,860.50,1031.70,203.70}},
	{"Idlewood",                    {1812.60,-1852.80,-89.00,1971.60,-1742.30,110.90}},
	{"Idlewood",                    {1812.60,-1742.30,-89.00,1951.60,-1602.30,110.90}},
	{"Idlewood",                    {1951.60,-1742.30,-89.00,2124.60,-1602.30,110.90}},
	{"Idlewood",                    {1812.60,-1602.30,-89.00,2124.60,-1449.60,110.90}},
	{"Idlewood",                    {2124.60,-1742.30,-89.00,2222.50,-1494.00,110.90}},
	{"Idlewood",                    {1971.60,-1852.80,-89.00,2222.50,-1742.30,110.90}},
	{"Jefferson",                   {1996.90,-1449.60,-89.00,2056.80,-1350.70,110.90}},
	{"Jefferson",                   {2124.60,-1494.00,-89.00,2266.20,-1449.60,110.90}},
	{"Jefferson",                   {2056.80,-1372.00,-89.00,2281.40,-1210.70,110.90}},
	{"Jefferson",                   {2056.80,-1210.70,-89.00,2185.30,-1126.30,110.90}},
	{"Jefferson",                   {2185.30,-1210.70,-89.00,2281.40,-1154.50,110.90}},
	{"Jefferson",                   {2056.80,-1449.60,-89.00,2266.20,-1372.00,110.90}},
	{"Julius Thruway East",         {2623.10,943.20,-89.00,2749.90,1055.90,110.90}},
	{"Julius Thruway East",         {2685.10,1055.90,-89.00,2749.90,2626.50,110.90}},
	{"Julius Thruway East",         {2536.40,2442.50,-89.00,2685.10,2542.50,110.90}},
	{"Julius Thruway East",         {2625.10,2202.70,-89.00,2685.10,2442.50,110.90}},
	{"Julius Thruway North",        {2498.20,2542.50,-89.00,2685.10,2626.50,110.90}},
	{"Julius Thruway North",        {2237.40,2542.50,-89.00,2498.20,2663.10,110.90}},
	{"Julius Thruway North",        {2121.40,2508.20,-89.00,2237.40,2663.10,110.90}},
	{"Julius Thruway North",        {1938.80,2508.20,-89.00,2121.40,2624.20,110.90}},
	{"Julius Thruway North",        {1534.50,2433.20,-89.00,1848.40,2583.20,110.90}},
	{"Julius Thruway North",        {1848.40,2478.40,-89.00,1938.80,2553.40,110.90}},
	{"Julius Thruway North",        {1704.50,2342.80,-89.00,1848.40,2433.20,110.90}},
	{"Julius Thruway North",        {1377.30,2433.20,-89.00,1534.50,2507.20,110.90}},
	{"Julius Thruway South",        {1457.30,823.20,-89.00,2377.30,863.20,110.90}},
	{"Julius Thruway South",        {2377.30,788.80,-89.00,2537.30,897.90,110.90}},
	{"Julius Thruway West",         {1197.30,1163.30,-89.00,1236.60,2243.20,110.90}},
	{"Julius Thruway West",         {1236.60,2142.80,-89.00,1297.40,2243.20,110.90}},
	{"Juniper Hill",                {-2533.00,578.30,-7.60,-2274.10,968.30,200.00}},
	{"Juniper Hollow",              {-2533.00,968.30,-6.10,-2274.10,1358.90,200.00}},
	{"K.A.C.C. Military Fuels",     {2498.20,2626.50,-89.00,2749.90,2861.50,110.90}},
	{"Kincaid Bridge",              {-1339.80,599.20,-89.00,-1213.90,828.10,110.90}},
	{"Kincaid Bridge",              {-1213.90,721.10,-89.00,-1087.90,950.00,110.90}},
	{"Kincaid Bridge",              {-1087.90,855.30,-89.00,-961.90,986.20,110.90}},
	{"Kings",                      {-2329.30,458.40,-7.60,-1993.20,578.30,200.00}},
	{"Kings",                      {-2411.20,265.20,-9.10,-1993.20,373.50,200.00}},
	{"Kings",                      {-2253.50,373.50,-9.10,-1993.20,458.40,200.00}},
	{"LVA Freight Depot",           {1457.30,863.20,-89.00,1777.40,1143.20,110.90}},
	{"LVA Freight Depot",           {1375.60,919.40,-89.00,1457.30,1203.20,110.90}},
	{"LVA Freight Depot",           {1277.00,1087.60,-89.00,1375.60,1203.20,110.90}},
	{"LVA Freight Depot",           {1315.30,1044.60,-89.00,1375.60,1087.60,110.90}},
	{"LVA Freight Depot",           {1236.60,1163.40,-89.00,1277.00,1203.20,110.90}},
	{"Las Barrancas",               {-926.10,1398.70,-3.00,-719.20,1634.60,200.00}},
	{"Las Brujas",                  {-365.10,2123.00,-3.00,-208.50,2217.60,200.00}},
	{"Las Colinas",                 {1994.30,-1100.80,-89.00,2056.80,-920.80,110.90}},
	{"Las Colinas",                 {2056.80,-1126.30,-89.00,2126.80,-920.80,110.90}},
	{"Las Colinas",                 {2185.30,-1154.50,-89.00,2281.40,-934.40,110.90}},
	{"Las Colinas",                 {2126.80,-1126.30,-89.00,2185.30,-934.40,110.90}},
	{"Las Colinas",                 {2747.70,-1120.00,-89.00,2959.30,-945.00,110.90}},
	{"Las Colinas",                 {2632.70,-1135.00,-89.00,2747.70,-945.00,110.90}},
	{"Las Colinas",                 {2281.40,-1135.00,-89.00,2632.70,-945.00,110.90}},
	{"Las Payasadas",               {-354.30,2580.30,2.00,-133.60,2816.80,200.00}},
	{"Las Venturas Airport",        {1236.60,1203.20,-89.00,1457.30,1883.10,110.90}},
	{"Las Venturas Airport",        {1457.30,1203.20,-89.00,1777.30,1883.10,110.90}},
	{"Las Venturas Airport",        {1457.30,1143.20,-89.00,1777.40,1203.20,110.90}},
	{"Las Venturas Airport",        {1515.80,1586.40,-12.50,1729.90,1714.50,87.50}},
	{"Last Dime Motel",             {1823.00,596.30,-89.00,1997.20,823.20,110.90}},
	{"Leafy Hollow",                {-1166.90,-1856.00,0.00,-815.60,-1602.00,200.00}},
	{"Liberty City",                {-1000.00,400.00,1300.00,-700.00,600.00,1400.00}},
	{"Lil Probe Inn",              {-90.20,1286.80,-3.00,153.80,1554.10,200.00}},
	{"Linden Side",                 {2749.90,943.20,-89.00,2923.30,1198.90,110.90}},
	{"Linden Station",              {2749.90,1198.90,-89.00,2923.30,1548.90,110.90}},
	{"Linden Station",              {2811.20,1229.50,-39.50,2861.20,1407.50,60.40}},
	{"Little Mexico",               {1701.90,-1842.20,-89.00,1812.60,-1722.20,110.90}},
	{"Little Mexico",               {1758.90,-1722.20,-89.00,1812.60,-1577.50,110.90}},
	{"Los Flores",                  {2581.70,-1454.30,-89.00,2632.80,-1393.40,110.90}},
	{"Los Flores",                  {2581.70,-1393.40,-89.00,2747.70,-1135.00,110.90}},
	{"Los Santos International",    {1249.60,-2394.30,-89.00,1852.00,-2179.20,110.90}},
	{"Los Santos International",    {1852.00,-2394.30,-89.00,2089.00,-2179.20,110.90}},
	{"Los Santos International",    {1382.70,-2730.80,-89.00,2201.80,-2394.30,110.90}},
	{"Los Santos International",    {1974.60,-2394.30,-39.00,2089.00,-2256.50,60.90}},
	{"Los Santos International",    {1400.90,-2669.20,-39.00,2189.80,-2597.20,60.90}},
	{"Los Santos International",    {2051.60,-2597.20,-39.00,2152.40,-2394.30,60.90}},
	{"Marina",                      {647.70,-1804.20,-89.00,851.40,-1577.50,110.90}},
	{"Marina",                      {647.70,-1577.50,-89.00,807.90,-1416.20,110.90}},
	{"Marina",                      {807.90,-1577.50,-89.00,926.90,-1416.20,110.90}},
	{"Market",                      {787.40,-1416.20,-89.00,1072.60,-1310.20,110.90}},
	{"Market",                      {952.60,-1310.20,-89.00,1072.60,-1130.80,110.90}},
	{"Market",                      {1072.60,-1416.20,-89.00,1370.80,-1130.80,110.90}},
	{"Market",                      {926.90,-1577.50,-89.00,1370.80,-1416.20,110.90}},
	{"Market Station",              {787.40,-1410.90,-34.10,866.00,-1310.20,65.80}},
	{"Martin Bridge",               {-222.10,293.30,0.00,-122.10,476.40,200.00}},
	{"Missionary Hill",             {-2994.40,-811.20,0.00,-2178.60,-430.20,200.00}},
	{"Montgomery",                  {1119.50,119.50,-3.00,1451.40,493.30,200.00}},
	{"Montgomery",                  {1451.40,347.40,-6.10,1582.40,420.80,200.00}},
	{"Montgomery Intersection",     {1546.60,208.10,0.00,1745.80,347.40,200.00}},
	{"Montgomery Intersection",     {1582.40,347.40,0.00,1664.60,401.70,200.00}},
	{"Mulholland",                  {1414.00,-768.00,-89.00,1667.60,-452.40,110.90}},
	{"Mulholland",                  {1281.10,-452.40,-89.00,1641.10,-290.90,110.90}},
	{"Mulholland",                  {1269.10,-768.00,-89.00,1414.00,-452.40,110.90}},
	{"Mulholland",                  {1357.00,-926.90,-89.00,1463.90,-768.00,110.90}},
	{"Mulholland",                  {1318.10,-910.10,-89.00,1357.00,-768.00,110.90}},
	{"Mulholland",                  {1169.10,-910.10,-89.00,1318.10,-768.00,110.90}},
	{"Mulholland",                  {768.60,-954.60,-89.00,952.60,-860.60,110.90}},
	{"Mulholland",                  {687.80,-860.60,-89.00,911.80,-768.00,110.90}},
	{"Mulholland",                  {737.50,-768.00,-89.00,1142.20,-674.80,110.90}},
	{"Mulholland",                  {1096.40,-910.10,-89.00,1169.10,-768.00,110.90}},
	{"Mulholland",                  {952.60,-937.10,-89.00,1096.40,-860.60,110.90}},
	{"Mulholland",                  {911.80,-860.60,-89.00,1096.40,-768.00,110.90}},
	{"Mulholland",                  {861.00,-674.80,-89.00,1156.50,-600.80,110.90}},
	{"Mulholland Intersection",     {1463.90,-1150.80,-89.00,1812.60,-768.00,110.90}},
	{"North Rock",                  {2285.30,-768.00,0.00,2770.50,-269.70,200.00}},
	{"Ocean Docks",                 {2373.70,-2697.00,-89.00,2809.20,-2330.40,110.90}},
	{"Ocean Docks",                 {2201.80,-2418.30,-89.00,2324.00,-2095.00,110.90}},
	{"Ocean Docks",                 {2324.00,-2302.30,-89.00,2703.50,-2145.10,110.90}},
	{"Ocean Docks",                 {2089.00,-2394.30,-89.00,2201.80,-2235.80,110.90}},
	{"Ocean Docks",                 {2201.80,-2730.80,-89.00,2324.00,-2418.30,110.90}},
	{"Ocean Docks",                 {2703.50,-2302.30,-89.00,2959.30,-2126.90,110.90}},
	{"Ocean Docks",                 {2324.00,-2145.10,-89.00,2703.50,-2059.20,110.90}},
	{"Ocean Flats",                 {-2994.40,277.40,-9.10,-2867.80,458.40,200.00}},
	{"Ocean Flats",                 {-2994.40,-222.50,-0.00,-2593.40,277.40,200.00}},
	{"Ocean Flats",                 {-2994.40,-430.20,-0.00,-2831.80,-222.50,200.00}},
	{"Octane Springs",              {338.60,1228.50,0.00,664.30,1655.00,200.00}},
	{"Old Venturas Strip",          {2162.30,2012.10,-89.00,2685.10,2202.70,110.90}},
	{"Palisades",                   {-2994.40,458.40,-6.10,-2741.00,1339.60,200.00}},
	{"Palomino Creek",              {2160.20,-149.00,0.00,2576.90,228.30,200.00}},
	{"Paradiso",                    {-2741.00,793.40,-6.10,-2533.00,1268.40,200.00}},
	{"Pershing Square",             {1440.90,-1722.20,-89.00,1583.50,-1577.50,110.90}},
	{"Pilgrim",                     {2437.30,1383.20,-89.00,2624.40,1783.20,110.90}},
	{"Pilgrim",                     {2624.40,1383.20,-89.00,2685.10,1783.20,110.90}},
	{"Pilson Intersection",         {1098.30,2243.20,-89.00,1377.30,2507.20,110.90}},
	{"Pirates in Mens Pants",      {1817.30,1469.20,-89.00,2027.40,1703.20,110.90}},
	{"Playa del Seville",           {2703.50,-2126.90,-89.00,2959.30,-1852.80,110.90}},
	{"Prickle Pine",                {1534.50,2583.20,-89.00,1848.40,2863.20,110.90}},
	{"Prickle Pine",                {1117.40,2507.20,-89.00,1534.50,2723.20,110.90}},
	{"Prickle Pine",                {1848.40,2553.40,-89.00,1938.80,2863.20,110.90}},
	{"Prickle Pine",                {1938.80,2624.20,-89.00,2121.40,2861.50,110.90}},
	{"Queens",                      {-2533.00,458.40,0.00,-2329.30,578.30,200.00}},
	{"Queens",                      {-2593.40,54.70,0.00,-2411.20,458.40,200.00}},
	{"Queens",                      {-2411.20,373.50,0.00,-2253.50,458.40,200.00}},
	{"Randolph Industrial Estate",  {1558.00,596.30,-89.00,1823.00,823.20,110.90}},
	{"Redsands East",               {1817.30,2011.80,-89.00,2106.70,2202.70,110.90}},
	{"Redsands East",               {1817.30,2202.70,-89.00,2011.90,2342.80,110.90}},
	{"Redsands East",               {1848.40,2342.80,-89.00,2011.90,2478.40,110.90}},
	{"Redsands West",               {1236.60,1883.10,-89.00,1777.30,2142.80,110.90}},
	{"Redsands West",               {1297.40,2142.80,-89.00,1777.30,2243.20,110.90}},
	{"Redsands West",               {1377.30,2243.20,-89.00,1704.50,2433.20,110.90}},
	{"Redsands West",               {1704.50,2243.20,-89.00,1777.30,2342.80,110.90}},
	{"Regular Tom",                 {-405.70,1712.80,-3.00,-276.70,1892.70,200.00}},
	{"Restraunt",	       			{-229.07,1393.80,28.35,-222.40,1412.19,27.77}},
	{"Restraunt",	       			{-221.54,1401.45,27.77,-217.49,1407.54,28.41}},
	{"Richman",                     {647.50,-1118.20,-89.00,787.40,-954.60,110.90}},
	{"Richman",                     {647.50,-954.60,-89.00,768.60,-860.60,110.90}},
	{"Richman",                     {225.10,-1369.60,-89.00,334.50,-1292.00,110.90}},
	{"Richman",                     {225.10,-1292.00,-89.00,466.20,-1235.00,110.90}},
	{"Richman",                     {72.60,-1404.90,-89.00,225.10,-1235.00,110.90}},
	{"Richman",                     {72.60,-1235.00,-89.00,321.30,-1008.10,110.90}},
	{"Richman",                     {321.30,-1235.00,-89.00,647.50,-1044.00,110.90}},
	{"Richman",                     {321.30,-1044.00,-89.00,647.50,-860.60,110.90}},
	{"Richman",                     {321.30,-860.60,-89.00,687.80,-768.00,110.90}},
	{"Richman",                     {321.30,-768.00,-89.00,700.70,-674.80,110.90}},
	{"Robada Intersection",         {-1119.00,1178.90,-89.00,-862.00,1351.40,110.90}},
	{"Roca Escalante",              {2237.40,2202.70,-89.00,2536.40,2542.50,110.90}},
	{"Roca Escalante",              {2536.40,2202.70,-89.00,2625.10,2442.50,110.90}},
	{"Rockshore East",              {2537.30,676.50,-89.00,2902.30,943.20,110.90}},
	{"Rockshore West",              {1997.20,596.30,-89.00,2377.30,823.20,110.90}},
	{"Rockshore West",              {2377.30,596.30,-89.00,2537.30,788.80,110.90}},
	{"Rodeo",                       {72.60,-1684.60,-89.00,225.10,-1544.10,110.90}},
	{"Rodeo",                       {72.60,-1544.10,-89.00,225.10,-1404.90,110.90}},
	{"Rodeo",                       {225.10,-1684.60,-89.00,312.80,-1501.90,110.90}},
	{"Rodeo",                       {225.10,-1501.90,-89.00,334.50,-1369.60,110.90}},
	{"Rodeo",                       {334.50,-1501.90,-89.00,422.60,-1406.00,110.90}},
	{"Rodeo",                       {312.80,-1684.60,-89.00,422.60,-1501.90,110.90}},
	{"Rodeo",                       {422.60,-1684.60,-89.00,558.00,-1570.20,110.90}},
	{"Rodeo",                       {558.00,-1684.60,-89.00,647.50,-1384.90,110.90}},
	{"Rodeo",                       {466.20,-1570.20,-89.00,558.00,-1385.00,110.90}},
	{"Rodeo",                       {422.60,-1570.20,-89.00,466.20,-1406.00,110.90}},
	{"Rodeo",                       {466.20,-1385.00,-89.00,647.50,-1235.00,110.90}},
	{"Rodeo",                       {334.50,-1406.00,-89.00,466.20,-1292.00,110.90}},
	{"Royal Casino",                {2087.30,1383.20,-89.00,2437.30,1543.20,110.90}},
	{"San Andreas Sound",           {2450.30,385.50,-100.00,2759.20,562.30,200.00}},
	{"Santa Flora",                 {-2741.00,458.40,-7.60,-2533.00,793.40,200.00}},
	{"Santa Maria Beach",           {342.60,-2173.20,-89.00,647.70,-1684.60,110.90}},
	{"Santa Maria Beach",           {72.60,-2173.20,-89.00,342.60,-1684.60,110.90}},
	{"Shady Cabin",                 {-1632.80,-2263.40,-3.00,-1601.30,-2231.70,200.00}},
	{"Shady Creeks",                {-1820.60,-2643.60,-8.00,-1226.70,-1771.60,200.00}},
	{"Shady Creeks",                {-2030.10,-2174.80,-6.10,-1820.60,-1771.60,200.00}},
	{"Sobell Rail Yards",           {2749.90,1548.90,-89.00,2923.30,1937.20,110.90}},
	{"Spinybed",                    {2121.40,2663.10,-89.00,2498.20,2861.50,110.90}},
	{"Starfish Casino",             {2437.30,1783.20,-89.00,2685.10,2012.10,110.90}},
	{"Starfish Casino",             {2437.30,1858.10,-39.00,2495.00,1970.80,60.90}},
	{"Starfish Casino",             {2162.30,1883.20,-89.00,2437.30,2012.10,110.90}},
	{"Temple",                      {1252.30,-1130.80,-89.00,1378.30,-1026.30,110.90}},
	{"Temple",                      {1252.30,-1026.30,-89.00,1391.00,-926.90,110.90}},
	{"Temple",                      {1252.30,-926.90,-89.00,1357.00,-910.10,110.90}},
	{"Temple",                      {952.60,-1130.80,-89.00,1096.40,-937.10,110.90}},
	{"Temple",                      {1096.40,-1130.80,-89.00,1252.30,-1026.30,110.90}},
	{"Temple",                      {1096.40,-1026.30,-89.00,1252.30,-910.10,110.90}},
	{"The Camels Toe",             {2087.30,1203.20,-89.00,2640.40,1383.20,110.90}},
	{"The Clowns Pocket",          {2162.30,1783.20,-89.00,2437.30,1883.20,110.90}},
	{"The Emerald Isle",            {2011.90,2202.70,-89.00,2237.40,2508.20,110.90}},
	{"The Farm",                    {-1209.60,-1317.10,114.90,-908.10,-787.30,251.90}},
	{"The Four Dragons Casino",     {1817.30,863.20,-89.00,2027.30,1083.20,110.90}},
	{"The High Roller",             {1817.30,1283.20,-89.00,2027.30,1469.20,110.90}},
	{"The Mako Span",               {1664.60,401.70,0.00,1785.10,567.20,200.00}},
	{"The Panopticon",              {-947.90,-304.30,-1.10,-319.60,327.00,200.00}},
	{"The Pink Swan",               {1817.30,1083.20,-89.00,2027.30,1283.20,110.90}},
	{"The Sherman Dam",             {-968.70,1929.40,-3.00,-481.10,2155.20,200.00}},
	{"The Strip",                   {2027.40,863.20,-89.00,2087.30,1703.20,110.90}},
	{"The Strip",                   {2106.70,1863.20,-89.00,2162.30,2202.70,110.90}},
	{"The Strip",                   {2027.40,1783.20,-89.00,2162.30,1863.20,110.90}},
	{"The Strip",                   {2027.40,1703.20,-89.00,2137.40,1783.20,110.90}},
	{"The Visage",                  {1817.30,1863.20,-89.00,2106.70,2011.80,110.90}},
	{"The Visage",                  {1817.30,1703.20,-89.00,2027.40,1863.20,110.90}},
	{"Unity Station",               {1692.60,-1971.80,-20.40,1812.60,-1932.80,79.50}},
	{"Valle Ocultado",              {-936.60,2611.40,2.00,-715.90,2847.90,200.00}},
	{"Verdant Bluffs",              {930.20,-2488.40,-89.00,1249.60,-2006.70,110.90}},
	{"Verdant Bluffs",              {1073.20,-2006.70,-89.00,1249.60,-1842.20,110.90}},
	{"Verdant Bluffs",              {1249.60,-2179.20,-89.00,1692.60,-1842.20,110.90}},
	{"Verdant Meadows",             {37.00,2337.10,-3.00,435.90,2677.90,200.00}},
	{"Verona Beach",                {647.70,-2173.20,-89.00,930.20,-1804.20,110.90}},
	{"Verona Beach",                {930.20,-2006.70,-89.00,1073.20,-1804.20,110.90}},
	{"Verona Beach",                {851.40,-1804.20,-89.00,1046.10,-1577.50,110.90}},
	{"Verona Beach",                {1161.50,-1722.20,-89.00,1323.90,-1577.50,110.90}},
	{"Verona Beach",                {1046.10,-1722.20,-89.00,1161.50,-1577.50,110.90}},
	{"Vinewood",                    {787.40,-1310.20,-89.00,952.60,-1130.80,110.90}},
	{"Vinewood",                    {787.40,-1130.80,-89.00,952.60,-954.60,110.90}},
	{"Vinewood",                    {647.50,-1227.20,-89.00,787.40,-1118.20,110.90}},
	{"Vinewood",                    {647.70,-1416.20,-89.00,787.40,-1227.20,110.90}},
	{"Whitewood Estates",           {883.30,1726.20,-89.00,1098.30,2507.20,110.90}},
	{"Whitewood Estates",           {1098.30,1726.20,-89.00,1197.30,2243.20,110.90}},
	{"Willowfield",                 {1970.60,-2179.20,-89.00,2089.00,-1852.80,110.90}},
	{"Willowfield",                 {2089.00,-2235.80,-89.00,2201.80,-1989.90,110.90}},
	{"Willowfield",                 {2089.00,-1989.90,-89.00,2324.00,-1852.80,110.90}},
	{"Willowfield",                 {2201.80,-2095.00,-89.00,2324.00,-1989.90,110.90}},
	{"Willowfield",                 {2541.70,-1941.40,-89.00,2703.50,-1852.80,110.90}},
	{"Willowfield",                 {2324.00,-2059.20,-89.00,2541.70,-1852.80,110.90}},
	{"Willowfield",                 {2541.70,-2059.20,-89.00,2703.50,-1941.40,110.90}},
	{"Yellow Bell Station",         {1377.40,2600.40,-21.90,1492.40,2687.30,78.00}},
	// Main Zones
	{"Los Santos",                  {44.60,-2892.90,-242.90,2997.00,-768.00,900.00}},
	{"Las Venturas",                {869.40,596.30,-242.90,2997.00,2993.80,900.00}},
	{"Bone County",                 {-480.50,596.30,-242.90,869.40,2993.80,900.00}},
	{"Tierra Robada",               {-2997.40,1659.60,-242.90,-480.50,2993.80,900.00}},
	{"Tierra Robada",               {-1213.90,596.30,-242.90,-480.50,1659.60,900.00}},
	{"San Fierro",                  {-2997.40,-1115.50,-242.90,-1213.90,1659.60,900.00}},
	{"Red County",                  {-1213.90,-768.00,-242.90,2997.00,596.30,900.00}},
	{"Flint County",                {-1213.90,-2892.90,-242.90,44.60,-768.00,900.00}},
	{"San Andreas",                	{4601.083, -2989.536, -242.90, 2989.536, -3666.853, 1500.00}},
	{"Mount Chilliad",              {-2997.40,-2892.90,-242.90,-1213.90,-1115.50,900.00}}
};

stock GetHouseLocation(houseid) 
{
	new zone[MAX_ZONE_NAME];
	format(zone, MAX_ZONE_NAME, "Unknown");
	new size = sizeof(gSAZones);
	Loop(i, size, 0)
	{
		if(hInfo[houseid][CPOutX] >= gSAZones[i][SAZONE_AREA][0] && hInfo[houseid][CPOutX] <= gSAZones[i][SAZONE_AREA][3] && hInfo[houseid][CPOutY] >= gSAZones[i][SAZONE_AREA][1] && hInfo[houseid][CPOutY] <= gSAZones[i][SAZONE_AREA][4])
		{
			format(zone, MAX_ZONE_NAME, "%s", gSAZones[i][SAZONE_NAME]);
			return zone;
		}
	}
	return zone;
}

stock GetFreeHouseSlot()
{
	for(new h = 1; h < MAX_HOUSES; h++)
	{
		if(!Iter_Contains(Houses, h)) return h;
	}
	return -1;
}

// green = for sale / no owner, blue = owned and open, red = owned and closed.
stock GetHousePickupModel(houseid)
{
	if(hInfo[houseid][HouseOwner] == 0)
	{
		if(hInfo[houseid][HouseRenter] != 0 && hInfo[houseid][HouseRentExpire] > gettime())
		{
			if(hInfo[houseid][HousePrivacy] == 1) return 19524; // yellow, open
			return 19522;                                      // red, closed
		}
		return 1273;                                           // green, free
	}
	if(hInfo[houseid][HousePrivacy] == 1) return 1272; // blue
	return 19522;                                      // red
}

stock BuildHouseLabel(houseid, labeltext[], size)
{
	// The name only. It used to be written in whatever colour the owner
	// happened to be wearing, so the board over his house changed with him.
	new oname[32], hsale[20], privacy[24];

	if(hInfo[houseid][HouseOwner] != 0)
	{
		mysql_format(g_SQL_handle, query, 256, "SELECT name FROM players WHERE reg_id = %d", hInfo[houseid][HouseOwner]);
		mysql_query(g_SQL_handle, query, true);
		if(cache_num_rows() > 0)
		{
			cache_get_field_content(0, "name", oname, g_SQL_handle, sizeof(oname));
		}
	}

	format(hsale, sizeof(hsale), "%s", ToCurrency(hInfo[houseid][HouseForSale]));

	if(hInfo[houseid][HousePrivacy] == 1) privacy = "{32CD32}Open";
	else privacy = ""RED_E"Closed";

	new viptag[48], vipneed = GetHouseVipRequirement(houseid);
	viptag[0] = EOS;
	if(vipneed > 0)
	{
		new tierlabel[32];
		GetVipTierLabel(vipneed, tierlabel, sizeof(tierlabel));
		// Emperor is the top tier, so it reads as exclusive rather than "and above".
		if(vipneed == 1) format(viptag, sizeof(viptag), "\n"LB_E"Requires: {FFFF00}Any VIP");
		else if(vipneed == 5) format(viptag, sizeof(viptag), "\n"LB_E"Requires: %s", tierlabel);
		else format(viptag, sizeof(viptag), "\n"LB_E"Requires: %s+", tierlabel);
	}

	if(hInfo[houseid][HouseOwner] == 0 && IsHouseRented(houseid))
	{
		new rname[32], daysleft = (hInfo[houseid][HouseRentExpire] - gettime()) / 86400 + 1;
		mysql_format(g_SQL_handle, query, 256, "SELECT name FROM players WHERE reg_id = %d", hInfo[houseid][HouseRenter]);
		mysql_query(g_SQL_handle, query, true);
		if(cache_num_rows() > 0)
		{
			cache_get_field_content(0, "name", rname, g_SQL_handle, sizeof(rname));
		}

		format(labeltext, size, ""LB_E"House Name: {F6F6F6}%s\n"LB_E"Rented by: {F6F6F6}%s\n"LB_E"Rent left: "YELLOW_E"%d day(s)\n"LB_E"House ID: {F6F6F6}#%d",
			hInfo[houseid][HouseName], rname, daysleft, hInfo[houseid][HouseID]);
	}
	else if(hInfo[houseid][HouseOwner] == 0)
	{
		format(labeltext, size, ""LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}No Owner\n"LB_E"View: {FFFFFF}/hview\n"LB_E"House ID: {F6F6F6}#%d%s",
			hInfo[houseid][HouseName], hInfo[houseid][HouseID], viptag);
	}
	else if(hInfo[houseid][HouseForSale] != 0)
	{
		format(labeltext, size, ""LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}%s\n"LB_E"House Privacy: %s\n"LB_E"House ID: {F6F6F6}#%d\n"GREY_E"[House For Sale: {32CD32}$%s"GREY_E"]",
			hInfo[houseid][HouseName], oname, privacy, hInfo[houseid][HouseID], hsale);
	}
	else
	{
		format(labeltext, size, ""LB_E"House Name: {F6F6F6}%s\n"LB_E"House Owner: {F6F6F6}%s\n"LB_E"House Privacy: %s\n"LB_E"House ID: {F6F6F6}#%d",
			hInfo[houseid][HouseName], oname, privacy, hInfo[houseid][HouseID]);
	}
	return 1;
}

// Shown centre screen, in the same style as the preview countdown.
stock ShowRentEndedNotice(playerid, refund)
{
	new notice[144];
	if(refund > 0)
	{
		GivePlayerCash(playerid, refund);
		format(query, sizeof(query), "UPDATE players SET money=%d WHERE reg_id=%d", pCash[playerid], pRegID[playerid]);
		MySQL_updateQuery(query);
		format(notice, sizeof(notice), "~y~~h~Your rent ended~n~~w~Your deposited money turned back");
	}
	else format(notice, sizeof(notice), "~y~~h~Your rent ended");

	GameTextForPlayer(playerid, notice, 6000, 3);

	if(refund > 0)
	{
		format(notice, sizeof(notice), ""SERVER_INITIALS" "LB2_E"Your rent ended. "LG_E"$%s "LB2_E"from the house safe was returned to you.", ToCurrency(refund));
		SendClientMessage(playerid, COLOR_LB, notice);
	}
	else SendClientMessage(playerid, COLOR_LB, ""SERVER_INITIALS" "LB2_E"Your rent ended.");
	return 1;
}

// A rent that has run out is cleared the moment anything looks at it, so the
// rest of the script never has to worry about stale rentals.
stock IsHouseRented(houseid)
{
	if(hInfo[houseid][HouseRenter] == 0) return 0;
	if(hInfo[houseid][HouseRentExpire] > gettime()) return 1;

	// Hand back anything left in the house safe and flag the notice.
	new refund = hInfo[houseid][HouseStorage];
	format(query, sizeof(query), "UPDATE players SET rent_refund=rent_refund+%d,rent_ended=1 WHERE reg_id=%d", refund, hInfo[houseid][HouseRenter]);
	MySQL_updateQuery(query);

	foreach(new ii : Player)
	{
		if(pRegID[ii] != hInfo[houseid][HouseRenter]) continue;
		if(IsInHouse{ii} == 1 && GetPVarInt(ii, "LastHouseCP") == houseid) ExitHouse(ii, houseid);
		ShowRentEndedNotice(ii, refund);
		format(query, sizeof(query), "UPDATE players SET rent_refund=0,rent_ended=0 WHERE reg_id=%d", pRegID[ii]);
		MySQL_updateQuery(query);
		break;
	}

	hInfo[houseid][HouseRenter] = 0;
	hInfo[houseid][HouseRentExpire] = 0;
	hInfo[houseid][HouseStorage] = 0;
	format(hInfo[houseid][HouseName], MAX_HOUSE_NAME, "%s", DEFAULT_HOUSE_NAME);
	mysql_format(g_SQL_handle, query, sizeof(query), "UPDATE houses SET hrenter=0,hrentexpire=0,hstorage=0,hname='%e' WHERE house_id=%d", hInfo[houseid][HouseName], hInfo[houseid][HouseID]);
	MySQL_updateQuery(query);
	UpdateHouseText(houseid);
	return 0;
}

// Sale price is fixed per area: every house in the same neighbourhood costs the
// same, somewhere between $10,000,000 and $30,000,000, in $500,000 steps.
// Landmarks and story interiors are hand-assigned to the houses that own
// them, so they never come up on a fresh /createhouse.
// Every interior whose name begins with a word -- "Normal", "Luxury".
stock Hi_PoolNamed(const word[], pool[], size)
{
	new n = 0;

	for(new i = 0; i < MAX_HOUSE_INTERIORS && n < size; i++)
	{
		if(isnull(hIntInfo[i][IntName])) continue;

		// Beginning, not anywhere: "Luxury 2" counts, "Old Luxury" does not.
		if(strfind(hIntInfo[i][IntName], word, true) != 0) continue;

		pool[n++] = i;
	}

	return n;
}

// The plain houses onto Normal, the VIP ones onto Luxury.
//
// Shown first and written only when asked. This touches every house on the
// server, and a house pointing at the wrong room is the thing that drops
// people through the floor -- so it is worth reading the plan before running
// it.
CMD:houseints(playerid, params[])
{
	if(pAdmin[playerid] < 10) return Error(playerid, "Only the Founder can use this command.");

	new normal[MAX_HOUSE_INTERIORS], luxury[MAX_HOUSE_INTERIORS];
	new nn = Hi_PoolNamed("Normal", normal, sizeof(normal));
	new nl = Hi_PoolNamed("Luxury", luxury, sizeof(luxury));
	new m[160];

	format(m, sizeof(m), ""SERVER_INITIALS" "GREY_E"Found "WHITE_E"%d "GREY_E"Normal and "WHITE_E"%d "GREY_E"Luxury interiors.", nn, nl);
	SendClientMessage(playerid, COLOR_GREY, m);

	if(nn == 0 || nl == 0)
		return Error(playerid, "There must be at least one of each, named Normal ... and Luxury ... - nothing was changed.");

	new bool:apply = (!strcmp(params, "apply", true));
	new plain = 0, vip = 0, kept = 0, already = 0;

	foreach(new h : Houses)
	{
		// The landmarks keep what they were given by hand.
		if(IsReservedInterior(hInfo[h][HouseInterior]))
		{
			kept++;
			continue;
		}

		new want;

		if(hInfo[h][HouseVIP] > 0)
		{
			want = luxury[vip % nl];
			vip++;
		}
		else
		{
			want = normal[plain % nn];
			plain++;
		}

		if(hInfo[h][HouseInterior] == want)
		{
			already++;
			continue;
		}

		if(!apply) continue;

		hInfo[h][HouseInterior] = want;

		new q[140];

		format(q, sizeof(q), "UPDATE houses SET hint=%d WHERE house_id=%d", want, hInfo[h][HouseID]);
		MySQL_updateQuery(q);

		// The way out has to move with the room.
		DestroyHouseEntrance(h, TYPE_INT);
		CreateCorrectHouseExitCP(h);
	}

	format(m, sizeof(m), ""SERVER_INITIALS" "GREY_E"%d plain -> Normal, "WHITE_E"%d "GREY_E"VIP -> Luxury, "WHITE_E"%d "GREY_E"landmarks kept, "WHITE_E"%d "GREY_E"already right.",
		plain, vip, kept, already);
	SendClientMessage(playerid, COLOR_GREY, m);

	if(apply)
	{
		SendClientMessage(playerid, COLOR_GREEN, ""SERVER_INITIALS" "LG_E"Written. Every house now has a room behind its door.");
		printf("[HOUSES] %s reassigned interiors: %d plain, %d vip, %d kept.", pName[playerid], plain, vip, kept);
	}
	else SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY_E"Nothing written. "WHITE_E"/houseints apply "GREY_E"to do it.");

	return 1;
}

stock bool:IsReservedInterior(iid)
{
	static const reserved[][] =
	{
		"CJs House", "Ryders House", "Sweets House", "Wu Zi Mus",
		"Jefferson Motel", "Atrium", "Abandoned AC Tower",
		"Madd Doggs Mansion", "Crack House", "Strip Club",
		"Trash Thugs Interior"
	};

	for(new i = 0; i < sizeof(reserved); i++)
	{
		if(!strcmp(hIntInfo[iid][IntName], reserved[i], true)) return true;
	}
	return false;
}

// Picks by price band rather than by a fixed list, so adding an interior or
// re-valuing one keeps working without touching this.
stock bool:InteriorFitsTier(iid, tier)
{
	new vip = hIntInfo[iid][IntVIP], Float:val = float(hIntInfo[iid][IntValue]);

	switch(tier)
	{
		case 0: return (vip == 0 && val <  6000000.0);
		case 1: return (vip == 0 && val >= 6000000.0);
		case 2: return (vip == 3 && val < 11000000.0);
		case 3: return (vip == 3 && val >= 11000000.0 && val < 13000000.0);
		case 4, 5: return (vip >= 3 && val >= 13000000.0);
	}
	return false;
}

stock GetRandomHouseInterior(tier = 0)
{
	if(tier < 0) tier = 0;
	if(tier > 5) tier = 5;

	// Walk down a tier at a time if a band happens to be empty.
	for(new t = tier; t >= 0; t--)
	{
		new pool[MAX_HOUSE_INTERIORS], n = 0;

		for(new i = 0; i < MAX_HOUSE_INTERIORS; i++)
		{
			if(isnull(hIntInfo[i][IntName])) continue;
			if(hIntInfo[i][IntHidden]) continue;
			if(IsReservedInterior(i)) continue;
			if(!InteriorFitsTier(i, t)) continue;
			pool[n++] = i;
		}

		if(n > 0) return pool[random(n)];
	}

	return 4; // Club House, the safest fallback.
}

// One house each. Emperor VIP and the top two staff ranks may hold two.
stock GetHouseWhere(houseid, out[], size)
{
	for(new r = 0; r < sizeof(gHouseRegions); r++)
	{
		if(!IsHouseInRegion(houseid, r)) continue;
		format(out, size, "%s: %s", gHouseRegions[r][HR_NAME], hInfo[houseid][HouseLocation]);
		return 1;
	}

	format(out, size, "%s", hInfo[houseid][HouseLocation]);
	return 1;
}

stock GetHouseLimit(playerid)
{
	if(pAdmin[playerid] >= 9) return 2;   // Server Director and Founder
	if(pPremium[playerid] == 5) return 2; // Emperor VIP
	return 1;
}

stock bool:IsCityPos(Float:x, Float:y)
{
	if(x >= 44.60 && x <= 2997.00 && y >= -2892.90 && y <= -768.00) return true;   // Los Santos
	if(x >= -2997.40 && x <= -1213.90 && y >= -1115.50 && y <= 1659.60) return true; // San Fierro
	if(x >= 869.40 && x <= 2997.00 && y >= 596.30 && y <= 2993.80) return true;    // Las Venturas
	return false;
}

// tier: 0 = anyone, 1 = any VIP, 2..5 = that VIP tier and above.
stock GetHousePriceFor(Float:x, Float:y, tier)
{
	new lo, hi;
	if(IsCityPos(x, y))
	{
		switch(tier)
		{
			case 5: lo = 400000000, hi = 650000000;
			case 4: lo = 200000000, hi = 300000000;
			case 3: lo = 100000000, hi = 180000000;
			case 2: lo =  50000000, hi =  80000000;
			case 1: lo =  25000000, hi =  45000000;
			default: lo = 10000000, hi = 15000000;
		}
		return ((lo + random(hi - lo)) / 10000) * 10000;
	}

	switch(tier)
	{
		case 5: lo = 80000000, hi = 120000000;
		case 4: lo = 40000000, hi =  80000000;
		case 3: lo = 20000000, hi =  30000000;
		case 2: lo = 14000000, hi =  18000000;
		case 1: lo = 10000000, hi =  12000000;
		default: lo = 4000000, hi = 8000000;
	}
	return ((lo + random(hi - lo)) / 10000) * 10000;
}

// $15,000 for a single day up to $200,000 for the full 30.
stock GetHouseRentPrice(days)
{
	if(days < 1) days = 1;
	if(days > 30) days = 30;
	return (days * 1000000) / 30;
}

stock ShowHouseBuyRentMenu(playerid, houseid)
{
	new list[400];

	strcat(list, "{32CD32}Buy this house\t"GREY_E"permanently\n");
	strcat(list, ""YELLOW_E"Rent this house\t"GREY_E"1 to 30 days");

	SetPVarInt(playerid, "HouseMenuOpen", 1);
	ShowPlayerDialog(playerid, HOUSEMENU+5, DIALOG_STYLE_TABLIST, ""ORANGE_E"server: "WHITE_E"House For Sale", list, "Select", "Exit");
	return 1;
}

stock GetHouseVipRequirement(houseid)
{
	// An explicit value set with /sethousevip always wins.
	if(hInfo[houseid][HouseVIP] > 0) return hInfo[houseid][HouseVIP];

	// An interior that is VIP only makes every house built on it VIP only.
	// Without this the tier on the interior was decoration.
	new hi = hInfo[houseid][HouseInterior];
	if(hi >= 0 && hi < MAX_HOUSE_INTERIORS && hIntInfo[hi][IntVIP] > 0)
		return hIntInfo[hi][IntVIP];

	// Whole neighbourhoods that are VIP territory regardless of house ID.
	if(!strcmp(hInfo[houseid][HouseLocation], "Richman", true)) return 1;
	if(!strcmp(hInfo[houseid][HouseLocation], "Prickle Pine", true)) return 1;
	return 0;
}

stock GetVipTierLabel(tier, label[], size)
{
	switch(tier)
	{
		case 1: format(label, size, "{00FFFF}Royal VIP");
		case 2: format(label, size, "{3BBD44}Prime VIP");
		case 3: format(label, size, "{DB881A}Elite VIP");
		case 4: format(label, size, "{FFD700}Legendary VIP");
		case 5: format(label, size, ""RED_E"Emperor VIP");
		default: format(label, size, "{F6F6F6}VIP");
	}
	return 1;
}

// Returns 1 when the player may buy or rent this house; otherwise it explains
// which tier is needed and returns 0.
stock CheckHouseVipAccess(playerid, houseid)
{
	new need = GetHouseVipRequirement(houseid);
	if(need == 0) return 1;
	if(pPremium[playerid] >= need) return 1;

	new line6[400], tierlabel[32];
	if(need == 1)
	{
		format(line6, sizeof(line6), "{F6F6F6}This house can be purchased by {FFFF00}all VIP categories{F6F6F6}.\n\n"GREY_E"To get VIP check: "LB_E""HOUSE_VIP_URL"");
	}
	else
	{
		GetVipTierLabel(need, tierlabel, sizeof(tierlabel));
		format(line6, sizeof(line6), "{F6F6F6}This house can be purchased by %s {F6F6F6}or above.\n\n"GREY_E"To get VIP check: "LB_E""HOUSE_VIP_URL"", tierlabel);
	}
	SetPVarInt(playerid, "HouseMenuOpen", 1);
	ShowPlayerDialog(playerid, (HOUSEMENU-1), DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"VIP House", line6, "OK", "");
	return 0;
}

stock GetHouseIndexFromID(houseid)
{
	if(houseid < 1) return -1;
	for(new h = 1; h < MAX_HOUSES; h++)
	{
		if(Iter_Contains(Houses, h) && hInfo[h][HouseID] == houseid) return h;
	}
	return -1;
}
stock GetPlayerLocation(playerid)
{
	new zone[MAX_ZONE_NAME];
	format(zone, MAX_ZONE_NAME, "Unknown");
	new size = sizeof(gSAZones);

	GetPlayerPos(playerid, POS[0], POS[1], POS[2]);

	// Indoors, the position is the interior's, and every interior in San
	// Andreas sits in a corner of the map that has nothing to do with the
	// building it belongs to. The casino in Las Venturas was reported as Los
	// Santos because that is what its interior floats over.
	//
	// The last place he stood outdoors is where his blip is, and the zone
	// under the blip is the honest answer to "where is he". Written down once
	// a second by onlineTimer; if he has never been outdoors there is nothing
	// better than where he actually is.
	if(GetPlayerInterior(playerid) != 0 && GetPVarType(playerid, "StreetX"))
	{
		POS[0] = GetPVarFloat(playerid, "StreetX");
		POS[1] = GetPVarFloat(playerid, "StreetY");
		POS[2] = GetPVarFloat(playerid, "StreetZ");
	}

	Loop(i, size, 0)
	{
		if(POS[0] >= gSAZones[i][SAZONE_AREA][0] && POS[0] <= gSAZones[i][SAZONE_AREA][3] && POS[1] >= gSAZones[i][SAZONE_AREA][1] && POS[1] <= gSAZones[i][SAZONE_AREA][4])
		{
			format(zone, MAX_ZONE_NAME, "%s", gSAZones[i][SAZONE_NAME]);
			return zone;
		}
	}
	return zone;
}

GetPositionLocation(Float:x, Float:y) {
	new zone[MAX_ZONE_NAME];
	format(zone, MAX_ZONE_NAME, "Unknown");
	new size = sizeof(gSAZones);
	Loop(i, size, 0)
	{
		if(x >= gSAZones[i][SAZONE_AREA][0] && x <= gSAZones[i][SAZONE_AREA][3] && y >= gSAZones[i][SAZONE_AREA][1] && y <= gSAZones[i][SAZONE_AREA][4])
		{
			format(zone, MAX_ZONE_NAME, "%s", gSAZones[i][SAZONE_NAME]);
			return zone;
		}
	}
	return zone;
}
// -----------------------------------------------------------------------------
//                        walking an interior on its own
// -----------------------------------------------------------------------------
// A house interior is normally only reachable through a house. That is fine
// once it is finished and somebody has bought it, and useless while it is
// being built. This is a private copy of the room, in a world of your own,
// with its exit arrow where the interior says it is -- so the spawn and the
// exit can be placed and tried without a house existing at all.

#define INTGO_WORLD_BASE    9000

new gIntGoPU[MAX_PLAYERS] = {-1, ...};

stock IntGo_Clear(playerid)
{
	if(gIntGoPU[playerid] == -1) return 0;

	DestroyDynamicPickup(gIntGoPU[playerid]);
	gIntGoPU[playerid] = -1;
	return 1;
}

stock IntGo_OnPickup(playerid, pickupid)
{
	if(gIntGoPU[playerid] == -1 || pickupid != gIntGoPU[playerid]) return 0;

	IntGo_Clear(playerid);

	SetPlayerVirtualWorld(playerid, GetPVarInt(playerid, "IntGoWorld"));
	SetPlayerInterior(playerid, GetPVarInt(playerid, "IntGoInt"));

	SetPlayerPos(playerid,
		GetPVarFloat(playerid, "IntGoX"),
		GetPVarFloat(playerid, "IntGoY"),
		GetPVarFloat(playerid, "IntGoZ"));

	DeletePVar(playerid, "IntGoAt");
	SetCameraBehindPlayer(playerid);

	SendClientMessage(playerid, COLOR_LB, ""SERVER_INITIALS" "LB_E"Back where you were.");
	return 1;
}

CMD:intgo(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new _int;
	if(sscanf(params, "d", _int))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /intgo (interior id)\n\n"GREY_E"A private look at an interior, with its exit arrow. Ids from /intlist.");

	if(_int < 0 || _int >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[_int][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}There is no interior with that id.");

	if(IsInHouse{playerid} == 1)
		return Error(playerid, "Leave the house you are in first.");

	// Where to put them back afterwards, remembered before anything moves.
	if(!GetPVarInt(playerid, "IntGoAt"))
	{
		new Float:x, Float:y, Float:z;
		GetPlayerPos(playerid, x, y, z);

		SetPVarFloat(playerid, "IntGoX", x);
		SetPVarFloat(playerid, "IntGoY", y);
		SetPVarFloat(playerid, "IntGoZ", z);
		SetPVarInt(playerid, "IntGoWorld", GetPlayerVirtualWorld(playerid));
		SetPVarInt(playerid, "IntGoInt", GetPlayerInterior(playerid));
	}

	SetPVarInt(playerid, "IntGoAt", _int + 1);

	new world = INTGO_WORLD_BASE + playerid;

	IntGo_Clear(playerid);

	SetPlayerVirtualWorld(playerid, world);
	SetPlayerInterior(playerid, hIntInfo[_int][IntInterior]);

	SetPlayerPos(playerid, hIntInfo[_int][IntSpawnX], hIntInfo[_int][IntSpawnY], hIntInfo[_int][IntSpawnZ]);

	// The floor of a room made of objects is not there yet on the first visit,
	// so they land knee-deep in it. Put back on it a moment later.
	SetTimerEx("settlePlayer", 900, false, "ifff", playerid,
		hIntInfo[_int][IntSpawnX], hIntInfo[_int][IntSpawnY], hIntInfo[_int][IntSpawnZ]);
	SetPlayerFacingAngle(playerid, hIntInfo[_int][IntSpawnAngle]);
	SetCameraBehindPlayer(playerid);

	if(hIntInfo[_int][IntCPX] != 0.0 || hIntInfo[_int][IntCPY] != 0.0)
	{
		gIntGoPU[playerid] = CreateDynamicPickup(PICKUP_MODEL_INT, PICKUP_TYPE,
			hIntInfo[_int][IntCPX], hIntInfo[_int][IntCPY], hIntInfo[_int][IntCPZ],
			world, hIntInfo[_int][IntInterior], playerid, 90.0);

		new Float:d = DistanceToPoint(hIntInfo[_int][IntSpawnX], hIntInfo[_int][IntSpawnY], hIntInfo[_int][IntSpawnZ],
			hIntInfo[_int][IntCPX], hIntInfo[_int][IntCPY], hIntInfo[_int][IntCPZ]);

		format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"%s"WHITE_E". The way out is "YELLOW_E"%.1fm "WHITE_E"away. "GREY_E"/setintspawn and /setintexit work in here.",
			hIntInfo[_int][IntName], d);

		SendClientMessage(playerid, COLOR_LB, str);

		if(d < 4.0)
			SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY_E"That is close enough to walk into on arrival. Move one of them.");
	}
	else
	{
		format(str, sizeof(str), ""SERVER_INITIALS" "LB_E"%s"WHITE_E". "GREY_E"It has no way out yet -- stand at the door and use "WHITE_E"/setintexit %d"GREY_E".",
			hIntInfo[_int][IntName], _int);

		SendClientMessage(playerid, COLOR_LB, str);
		SendClientMessage(playerid, COLOR_GREY, ""SERVER_INITIALS" "GREY_E"Use "WHITE_E"/intout "GREY_E"to come back.");
	}
	return 1;
}

CMD:intout(playerid)
{
	if(!GetPVarInt(playerid, "IntGoAt")) return Error(playerid, "You are not looking at an interior.");

	IntGo_Clear(playerid);

	SetPlayerVirtualWorld(playerid, GetPVarInt(playerid, "IntGoWorld"));
	SetPlayerInterior(playerid, GetPVarInt(playerid, "IntGoInt"));

	SetPlayerPos(playerid,
		GetPVarFloat(playerid, "IntGoX"),
		GetPVarFloat(playerid, "IntGoY"),
		GetPVarFloat(playerid, "IntGoZ"));

	DeletePVar(playerid, "IntGoAt");
	SetCameraBehindPlayer(playerid);

	return SendClientMessage(playerid, COLOR_LB, ""SERVER_INITIALS" "LB_E"Back where you were.");
}

// What an interior actually has stored, since none of it is visible from
// inside the room.
CMD:intwhere(playerid, params[])
{
	if(pAdmin[playerid] < 8)
		return Error(playerid, "You are not authorized to use this command!");

	new _int;
	if(sscanf(params, "d", _int))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "Usage:{F6F6F6} /intwhere (interior id)");

	if(_int < 0 || _int >= MAX_HOUSE_INTERIORS || isnull(hIntInfo[_int][IntName]))
		return ShowInfoBoxEx(playerid, COLOR_SYSTEM, "{F6F6F6}There is no interior with that id.");

	new houses = 0;
	foreach(new i : Houses) if(hInfo[i][HouseInterior] == _int) houses++;

	new Float:d = DistanceToPoint(hIntInfo[_int][IntSpawnX], hIntInfo[_int][IntSpawnY], hIntInfo[_int][IntSpawnZ],
		hIntInfo[_int][IntCPX], hIntInfo[_int][IntCPY], hIntInfo[_int][IntCPZ]);

	new s[900];

	format(s, sizeof(s), "{F6F6F6}%s   "GREY_E"(id %d, interior %d)\n\n"WHITE_E"Arrive at\t"GREY_E"%.2f, %.2f, %.2f\n"WHITE_E"Way out at\t"GREY_E"%s\n"WHITE_E"Between them\t%s%.1fm\n"WHITE_E"Houses on it\t"GREY_E"%d\n",
		hIntInfo[_int][IntName], _int, hIntInfo[_int][IntInterior],
		hIntInfo[_int][IntSpawnX], hIntInfo[_int][IntSpawnY], hIntInfo[_int][IntSpawnZ],
		(hIntInfo[_int][IntCPX] == 0.0 && hIntInfo[_int][IntCPY] == 0.0) ? ("{FF6347}never set") : ("set"),
		(d < 4.0) ? ("{FF6347}") : (""GREY_E""), d, houses);

	if(!houses)
		strcat(s, "\n"GREY_E"No house uses this interior, so its arrow is not built anywhere.\nUse "WHITE_E"/intgo "GREY_E"to see it on its own.");

	return ShowPlayerDialog(playerid, HOUSEMENU-1, DIALOG_STYLE_MSGBOX,
		""ORANGE_E"server: "WHITE_E"Interior", s, "Close", "");
}
