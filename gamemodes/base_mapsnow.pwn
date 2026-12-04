// -----------------------------------------------------------------------------
// Snow on the ground
// -----------------------------------------------------------------------------
// Nothing here changes the map. Each piece is a copy of terrain that is already
// there, sat five centimetres to the side and ten above it, with every one of
// its faces painted in a white texture that ships inside the game. So it needs
// no download and no mod: whoever has San Andreas already has the texture.
//
// The placements live in scriptfiles/snow.txt rather than in this file. Nine
// hundred and fifty of them written as source is seven thousand numbers, and
// the compiler runs out of room for that long before it runs out of patience.
//
// Adapted from the snow filterscript by Emilijo "Correlli" Lovrich, 2014-2015.

#define SNOW_MAX            1200
#define SNOW_FILE           "snow.txt"
#define SNOW_STATE_FILE     "mapsnow.txt"
new Float:gSnowDistance = 450.0;   // far enough to hold the slab you stand on

new gSnowObj[SNOW_MAX];
new gSnowCount;
new bool:gSnowOn = false;

#define SNOW_BATCH          12      // pieces laid per step
#define SNOW_STEP           300     // milliseconds between steps

// The placements, read once and kept, so a step does not reopen the file.
new gSnowModel[SNOW_MAX];
new Float:gSnowX[SNOW_MAX], Float:gSnowY[SNOW_MAX], Float:gSnowZ[SNOW_MAX];
new Float:gSnowRX[SNOW_MAX], Float:gSnowRY[SNOW_MAX], Float:gSnowRZ[SNOW_MAX];
new gSnowRows;
new gSnowPlaced;
new gSnowTimer;

stock SnowSaveState()
{
	new File:f = fopen(SNOW_STATE_FILE, io_write);
	if(!f) return 0;

	fwrite(f, gSnowOn ? ("1") : ("0"));
	fclose(f);
	return 1;
}

// True while the ground is white, so anyone connecting can be caught up.
stock MapSnowOn() return gSnowOn;

stock SnowClear()
{
	if(gSnowTimer)
	{
		KillTimer(gSnowTimer);
		gSnowTimer = 0;
	}

	for(new i = 0; i < gSnowCount; i++)
	{
		if(!IsValidDynamicObject(gSnowObj[i])) continue;
		DestroyDynamicObject(gSnowObj[i]);
	}

	gSnowCount = 0;
	gSnowPlaced = 0;
	gSnowOn = false;
	return 1;
}

// Reads scriptfiles/snow.txt into memory. Done once; the file does not change.
stock SnowReadFile()
{
	if(gSnowRows) return gSnowRows;

	new File:f = fopen(SNOW_FILE, io_read);
	if(!f)
	{
		print("[SNOW] scriptfiles/snow.txt is missing.");
		return 0;
	}

	new line[96];

	while(fread(f, line) && gSnowRows < SNOW_MAX)
	{
		if(sscanf(line, "dffffff", gSnowModel[gSnowRows],
			gSnowX[gSnowRows], gSnowY[gSnowRows], gSnowZ[gSnowRows],
			gSnowRX[gSnowRows], gSnowRY[gSnowRows], gSnowRZ[gSnowRows])) continue;

		gSnowRows++;
	}

	fclose(f);
	return gSnowRows;
}

// One step of the laying down. Called on a timer until there is nothing left.
forward SnowStep();
public SnowStep()
{
	new done = 0;

	while(gSnowPlaced < gSnowRows && done < SNOW_BATCH && gSnowCount < SNOW_MAX)
	{
		new i = gSnowPlaced++;

		new object = CreateDynamicObject(gSnowModel[i],
			gSnowX[i] + 0.05, gSnowY[i] + 0.075, gSnowZ[i] + 0.1,
			gSnowRX[i], gSnowRY[i], gSnowRZ[i],
			-1, -1, -1, gSnowDistance, 0.0);

		// Every face of the piece. One left bare shows the original through it.
		for(new a = 0; a < 16; a++)
			SetDynamicObjectMaterial(object, a, 17944, "lngblok_lae2", "white64bumpy", 0);

		gSnowObj[gSnowCount++] = object;
		done++;
	}

	if(gSnowPlaced < gSnowRows) return 1;

	KillTimer(gSnowTimer);
	gSnowTimer = 0;
	printf("[SNOW] %d pieces laid down.", gSnowCount);
	return 1;
}

stock SnowBuild()
{
	if(gSnowOn) return 0;
	if(!SnowReadFile()) return 0;

	gSnowCount = 0;
	gSnowPlaced = 0;
	gSnowOn = true;

	if(gSnowTimer) KillTimer(gSnowTimer);
	gSnowTimer = SetTimer("SnowStep", SNOW_STEP, true);

	return gSnowRows;
}

// Called once as the server comes up. Winter carries on where it left off.
stock SnowLoadState()
{
	new File:f = fopen(SNOW_STATE_FILE, io_read);
	if(!f) return 0;

	new line[8];
	fread(f, line);
	fclose(f);

	if(line[0] != '1') return 0;

	SnowBuild();
	SetWeather(19);
	return 1;
}

// How far a piece stays loaded. Bigger means fewer gaps and more objects held
// at once; the right number is the one where nothing empties as you walk.
CMD:mapsnowdist(playerid, params[])
{
	if(pAdmin[playerid] != 10)
		return Error(playerid, "You are not authorized to use this command!");

	new Float:d;
	if(sscanf(params, "f", d) || d < 100.0 || d > 3000.0)
		return Usage(playerid, "/mapsnowdist <100-3000>");

	gSnowDistance = d;

	// Laid down again, because the distance is fixed when a piece is made.
	if(gSnowOn)
	{
		SnowClear();
		SnowBuild();
	}

	new t[80];
	format(t, sizeof(t), "~w~SNOW RANGE ~g~%.0fm", d);
	return GameTextForPlayer(playerid, t, 4000, 3);
}

// The founder alone, since it lands on the whole map and everybody standing on it.
CMD:mapsnow(playerid, params[])
{
	if(pAdmin[playerid] != 10)
		return Error(playerid, "You are not authorized to use this command!");

	new what[8];
	if(sscanf(params, "s[8]", what))
		return Usage(playerid, "/mapsnow <on/off>");

	if(!strcmp(what, "on", true))
	{
		if(gSnowOn) return Error(playerid, "It is already snowing!");
		if(!SnowBuild()) return Error(playerid, "The snow could not be laid down!");

		SetWeather(19);

		// And the falling snow with it, for everybody at once.
		foreach(new i : Player) CreateSnow(i);

		SnowSaveState();

		SendClientMessageToAll(COLOR_WHITE, ""SERVER_INITIALS" "WHITE_E"Winter has come to San Andreas.");
		return GameTextForPlayer(playerid, "~w~SNOW ~g~ON", 4000, 3);
	}

	if(!strcmp(what, "off", true))
	{
		if(!gSnowOn) return Error(playerid, "It is not snowing!");

		SnowClear();
		SetWeather(10);

		foreach(new i : Player) DeleteSnow(i);

		SnowSaveState();

		SendClientMessageToAll(COLOR_WHITE, ""SERVER_INITIALS" "WHITE_E"The snow has melted.");
		return GameTextForPlayer(playerid, "~w~SNOW ~r~OFF", 4000, 3);
	}

	return Usage(playerid, "/mapsnow <on/off>");
}
