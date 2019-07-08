//Event system readme

/*
Event system is going to contain multiple files. Each file will be made for each and every event made.
So folder structure should look like this:
|─── CHANGEME-script
|	|─── gamemodes
|	|	|─── events
|	|	|	|─── EVENT_NAME1
|	|	|	|	|─── File1.pwn
|	|	|	|	|─── File2.pwn
|	|	|	|─── EVENT_NAME2
|	|	|	|	|─── File1.pwn
|	|	|	|	|─── File2.pwn
| //and so on
|
Instead of creating database entries individually for each event, we will use the raw coordinates directly into the scripts.
Same goes to stock samp functions. 
Public functions such as onplayerdeath, onplayerspawn, will be made as local functions, and used under the stock ones.


Example:
################################─── START ───###################################
## main script CHANGEME.pwn:
public OnPlayerDeath(...)
{
	....
	....
	KillPresidentDeath(playerid, killerid, reason); //put something like this
}

## under /gamemodes/events/killthepresident/main.pwn (purely an example)
stock KillPresidentDeath(playerid, killerid, reason);
{
	If(killerid != INVALID_PLAYER_ID)
	{
		....
	}
	return 1;
}
##############################─── END ───#########################################
and so on.



Furthermore - all variables related to each event, should be added to the event file if possible.
More details regarding the setup of events will arrive as there's some progress.

denNorske/Denny
05.sep.17


//Events that has been suggested
	- Hide and seek
	- Kill the president (Kill The President will have a president and 3 guards with him protecting him from getting killed. Others that join the event will try to kill the president and once the president gets killed, the murderer will receive his/her prize.)
	- Car chase ( Crash into the one chosen as the player to be chased till he explodes. There will be a timer so if the guy that is being chased doesn't explode by the time that the timer has finished he wins. The chasers with the player being chased starting a bit in front of them.)
	- Protect the president (in a car with 2 bodyguards, and attackers. PM sent to blaze about this.)
	- Hunger games in big open area, with weapon pickup randomly spawning each round.
	- Attack and defense. Defend the base, or attack the base, depends on team
	- Dodge the dumper/tank/etc
	- defend and protect the truck
	