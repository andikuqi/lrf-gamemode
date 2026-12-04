#if defined MAIN_H
	#endinput
#else
	#define MAIN_H
#endif


//=== Other Includes ===
#include "base/server/AntiDialogSpoof.pwn"

#include "base_score.pwn"  // score, split by where it was earned
#include "base_wanted.pwn" // who may carry stars
#include "base_houses.pwn" 	 // House System
#include "base_vip.pwn" 		 // VIP labels, signs and actors
//#include "base_fireworks.pwn" // Fireworks (Bugged)
#include "base_textdraws.pwn" // Textdraws
#include "base_fallout.pwn" 	// Fallout
// Defined in base_cars.pwn, which is included further down. The derby and
// the other rounds put a private car away on the way in, and they are read
// before that file is.
forward Car_DespawnOwn(playerid);
forward Rob_Perform(playerid); // robbery is the H key now -- /rob is gone

#include "base_Derby.pwn" 	// Derby
#include "base_derby2.pwn" // what the derby says while it happens
#include "base_LMS.pwn" 		// LMS
#include "base_Group.pwn" 	// Group System
#include "base_snow.pwn" 	// base Snow FS
#include "mod_anticheat.pwn" 	//
#include "base_HG.pwn"

//DeathMatch arenas
#include "modules/deagledm"
#include "modules/sawndm"
#include "base/minigames/cbug.pwn"

//anticheat
#include "base/server/antiAdvertise.pwn"
#include "base/server/AntiAim.pwn"

// Duels
#include "base/minigames/duels.pwn"

//player country information
#include "base/server/playercountry.pwn"

// baseserver.com/map/
#include "base_LiveMap.pwn"

// base Anti cheat
#include "base_AC.pwn"
#include "base_grouppanel.pwn" // Group browser, stats and roles
#include "base_gscore.pwn" // taking score off a group, and giving it
#include "base_gzone.pwn" // Group zones and zone wars
#include "base_weapons.pwn" // /w weapons and weapon sets
#include "base_gpanel.pwn" // /gpanel group management
#include "base_cars.pwn" // /scar and /lcar saved vehicles
#include "base_vattach.pwn" // /vo and /vt, things stuck to a vehicle
#include "base_vpickup.pwn" // /cvp and /vpu, VIP pickups
#include "base_toys.pwn" // /toys sorted into categories
#include "base_vworld.pwn" // /vworld and /vwmenu, private VIP worlds
#include "base_mapsnow.pwn" // /snow, winter over the whole map
#include "base_spos.pwn" // /spos and /lpos, twenty named positions
#include "base_gowner.pwn" // /gsetowner, putting a group's Owner back
#include "base_cnrskin.pwn" // choosing a uniform when joining a CnR side
#include "base_vhp.pwn" // vehicle health above the roof, in CnR and derby
#include "base_staticv.pwn" // /addstaticv, named vehicles that stay on the map
#include "base_sfbank.pwn" // the way in and out of the San Fierro bank
#include "base_cnrcity.pwn" // Cops and Robbers moving between the three cities
#include "base_cnrpay.pwn" // what Cops and Robbers pays, in one table
#include "base_pd.pwn" // the police stations, three ways into each
#include "base_pdshop.pwn" // the counter inside each station
#include "base_pdcars.pwn" // the vehicle yard behind each station
#include "base_streetcars.pwn" // cars parked in the streets of every city
#include "base_exits.pwn" // arrows instead of rings in the stock interiors
#include "base_venue.pwn" // doors into the game's own rooms, in any city
#include "base_arrest.pwn" // walking up to a suspect and taking him
#include "base_deals.pwn" // the black market: boxes and what they cost
#include "base_jail.pwn" // the cells, and the way down to them
#include "base_lawyer.pwn" // the fourth side: selling a clean record
#include "base_walk.pwn" // pedestrian walking, in Cops and Robbers only
#include "base_password.pwn" // bcrypt passwords, and the accounts worth stealing
#include "base_anticheat.pwn" // telling the staff, and remembering what was seen
#include "base_surf.pwn" // riding on a roof puts you out of the round
#include "base_island.pwn" // flat green land in the sea, a plot each
#include "base_vipannounce.pwn" // who arrived in a VIP world or island
#include "base_cnrclean.pwn" // freeroam mapping out of the CnR round
#include "base_recover.pwn" // an email, and a way back in without the password
#include "base_carkeep.pwn" // a car stays where it is left; it returns when it burns
#include "base_spot.pwn" // named places anybody can type their way to
#include "base_mirror.pwn" // the freeroam cars, seen from inside CnR
#include "base_acfire.pwn" // firing faster than the gun can fire
#include "base_acmoney.pwn" // money the server did not give
#include "base_antiexploit.pwn" // refusing packets that speak for other people
#include "base_skinname.pwn" // who each skin is
#include "base_lastlee.pwn" // the bot, with a body
#include "base_find.pwn" // /find, and the way into /ostats
#include "base_alogs.pwn" // /alogs and /rlog, a player's staff record
#include "base_cooldown.pwn" // a pause on a person, not a ban
#include "base_apanel.pwn" // the admin panel, in game
#include "base_queue.pwn" // orders from the admin panel, through the database
#include "base_gunshop.pwn" // the counter inside Ammu-Nation
#include "base_service.pwn" // garages and pumps you drive onto
#include "base_mapclear.pwn" // taking Rockstar's own buildings away
#include "base_objwipe.pwn" // taking away objects the server itself made
#include "base_build.pwn" // /b build system
#include "base_vipcars.pwn" // cars parked in a claimed zone
#include "base_vehicle.pwn" // vehicle music and extras
#include "base_friends.pwn" // /f friend list
#include "base_house2.pwn" // house music and furnishing
#include "base_worldguard.pwn" // freeroam is world 0, and nothing else is
#include "base_discord.pwn" // what the server wants said in Discord
#include "base_info.pwn" // the yellow i and the four how-to panels
#include "base_peds.pwn" // people standing in the street, and mugging them
#include "base_acflood.pwn" // drowning the server from inside a player slot
