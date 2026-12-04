
// -----------------------------------------------------------------------------
// Toy sets
// -----------------------------------------------------------------------------
// Three sets of five, of which one is worn. The worn set sits in attachment
// slots 5 to 9, above everything the rest of the gamemode puts on a player, so
// a minigame outfit and a toy set can be on at the same time.

#define TOY_SETS            3
#define TOY_SET_SLOTS       7
#define TOY_SLOT_TOP        9       // toys fill downward from the last slot
#define TOY_SLOT_BASE       (TOY_SLOT_TOP - TOY_SET_SLOTS + 1)

// Which attachment slot a toy sits in. Counted from the top so the low slots,
// which minigame outfits use, are the last ones a set reaches into.
#define ToyAttachSlot(%0)   (TOY_SLOT_TOP - (%0))

#define TOY_SET_MENU        31510
#define TOY_SLOT_MENU       31511
#define TOY_SLOT_ACTION     31512
#define TOY_SET_BONE        31513

enum e_toyslot
{
    ts_model,
    ts_bone,
    Float:ts_x, Float:ts_y, Float:ts_z,
    Float:ts_rx, Float:ts_ry, Float:ts_rz,
    Float:ts_sx, Float:ts_sy, Float:ts_sz
}

new pToySet[MAX_PLAYERS][TOY_SETS][TOY_SET_SLOTS][e_toyslot];
new pToyWorn[MAX_PLAYERS];              // 1 to 3, or 0 for none chosen yet
new pToyHidden[MAX_PLAYERS];            // the Show/Hide line
new pToyAtSet[MAX_PLAYERS];             // which set a dialog is working on
new pToyAtSlot[MAX_PLAYERS];

// -----------------------------------------------------------------------------

stock ToySetsClear(playerid)
{
	for(new s = 0; s < TOY_SETS; s++)
	{
		for(new i = 0; i < TOY_SET_SLOTS; i++)
		{
			pToySet[playerid][s][i][ts_model] = 0;
			pToySet[playerid][s][i][ts_bone] = 1;
			pToySet[playerid][s][i][ts_x] = 0.0;
			pToySet[playerid][s][i][ts_y] = 0.0;
			pToySet[playerid][s][i][ts_z] = 0.0;
			pToySet[playerid][s][i][ts_rx] = 0.0;
			pToySet[playerid][s][i][ts_ry] = 0.0;
			pToySet[playerid][s][i][ts_rz] = 0.0;
			pToySet[playerid][s][i][ts_sx] = 1.0;
			pToySet[playerid][s][i][ts_sy] = 1.0;
			pToySet[playerid][s][i][ts_sz] = 1.0;
		}
	}
	pToyWorn[playerid] = 1;
	pToyHidden[playerid] = 0;
	pToyAtSet[playerid] = 0;
	pToyAtSlot[playerid] = 0;
	return 1;
}

// Team Deathmatch, both of them. They hand out their own skins, so nothing is
// worn over the top.
#define ToyIsUniformed(%0)  (InDM[%0] == 10 || InDM[%0] == 19)

stock bool:Toys_AllowedHere(playerid)
{
    // Freeroam is not a round. /toys belongs to everybody there.
    if(InDM[playerid] == 0 && doingStunt[playerid] == 0) return true;

    if(ToyIsUniformed(playerid)) return false;

    // Royal and above. Every other round is played in your own skin, and a
    // VIP keeps his own things on with it.
    return (pPremium[playerid] >= 1);
}

// Takes off whatever set is on, without forgetting which one it was.
stock ToySetsUnwear(playerid)
{
	for(new i = 0; i < TOY_SET_SLOTS; i++)
	{
		if(!IsPlayerAttachedObjectSlotUsed(playerid, ToyAttachSlot(i))) continue;
		RemovePlayerAttachedObject(playerid, ToyAttachSlot(i));
	}
	return 1;
}

// Puts the chosen set on, unless the player has hidden their toys.
stock ToySetsWear(playerid)
{
	ToySetsUnwear(playerid);

	if(pToyHidden[playerid]) return 0;

	new s = pToyWorn[playerid] - 1;
	if(s < 0 || s >= TOY_SETS) return 0;

	for(new i = 0; i < TOY_SET_SLOTS; i++)
	{
		if(!pToySet[playerid][s][i][ts_model]) continue;

		SetPlayerAttachedObject(playerid, ToyAttachSlot(i),
			pToySet[playerid][s][i][ts_model], pToySet[playerid][s][i][ts_bone],
			pToySet[playerid][s][i][ts_x], pToySet[playerid][s][i][ts_y], pToySet[playerid][s][i][ts_z],
			pToySet[playerid][s][i][ts_rx], pToySet[playerid][s][i][ts_ry], pToySet[playerid][s][i][ts_rz],
			pToySet[playerid][s][i][ts_sx], pToySet[playerid][s][i][ts_sy], pToySet[playerid][s][i][ts_sz]);
	}
	return 1;
}

// -----------------------------------------------------------------------------
// Storage
// -----------------------------------------------------------------------------
// One row per slot, so a set can grow or shrink without touching the schema.
// The primary key is what makes the write an upsert -- no delete first, and so
// no chance of a delete arriving after the write that replaced it.

stock ToySetsCreateTables()
{
	mysql_query(g_SQL_handle,
		"CREATE TABLE IF NOT EXISTS player_toysets ( \
			reg_id INT NOT NULL, set_id TINYINT NOT NULL, slot TINYINT NOT NULL, \
			model INT NOT NULL DEFAULT 0, bone TINYINT NOT NULL DEFAULT 1, \
			x FLOAT NOT NULL DEFAULT 0, y FLOAT NOT NULL DEFAULT 0, z FLOAT NOT NULL DEFAULT 0, \
			rx FLOAT NOT NULL DEFAULT 0, ry FLOAT NOT NULL DEFAULT 0, rz FLOAT NOT NULL DEFAULT 0, \
			sx FLOAT NOT NULL DEFAULT 1, sy FLOAT NOT NULL DEFAULT 1, sz FLOAT NOT NULL DEFAULT 1, \
			PRIMARY KEY (reg_id, set_id, slot))", false);

	mysql_query(g_SQL_handle,
		"CREATE TABLE IF NOT EXISTS player_toymeta ( \
			reg_id INT NOT NULL PRIMARY KEY, worn TINYINT NOT NULL DEFAULT 1, \
			hidden TINYINT NOT NULL DEFAULT 0)", false);
	return 1;
}

// Writes one slot. Nothing else has to be saved, and nothing has to be asked
// for -- every change comes through here.
stock ToySetSave(playerid, s, i)
{
	if(!pRegID[playerid]) return 0;
	if(s < 0 || s >= TOY_SETS || i < 0 || i >= TOY_SET_SLOTS) return 0;

	new q[600];
	format(q, sizeof(q),
		"INSERT INTO player_toysets (reg_id,set_id,slot,model,bone,x,y,z,rx,ry,rz,sx,sy,sz) \
			VALUES (%d,%d,%d,%d,%d,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f,%.4f) \
			ON DUPLICATE KEY UPDATE model=VALUES(model),bone=VALUES(bone), \
			x=VALUES(x),y=VALUES(y),z=VALUES(z),rx=VALUES(rx),ry=VALUES(ry),rz=VALUES(rz), \
			sx=VALUES(sx),sy=VALUES(sy),sz=VALUES(sz)",
		pRegID[playerid], s, i,
		pToySet[playerid][s][i][ts_model], pToySet[playerid][s][i][ts_bone],
		pToySet[playerid][s][i][ts_x], pToySet[playerid][s][i][ts_y], pToySet[playerid][s][i][ts_z],
		pToySet[playerid][s][i][ts_rx], pToySet[playerid][s][i][ts_ry], pToySet[playerid][s][i][ts_rz],
		pToySet[playerid][s][i][ts_sx], pToySet[playerid][s][i][ts_sy], pToySet[playerid][s][i][ts_sz]);

	MySQL_updateQuery(q);
	return 1;
}

stock ToyMetaSave(playerid)
{
	if(!pRegID[playerid]) return 0;

	new q[220];
	format(q, sizeof(q),
		"INSERT INTO player_toymeta (reg_id,worn,hidden) VALUES (%d,%d,%d) \
			ON DUPLICATE KEY UPDATE worn=VALUES(worn),hidden=VALUES(hidden)",
		pRegID[playerid], pToyWorn[playerid], pToyHidden[playerid]);

	MySQL_updateQuery(q);
	return 1;
}

// Reads everything back, and brings across whatever was in the old six-slot
// table for anyone who has not been seen since the sets went in.
stock ToySetsLoad(playerid)
{
	ToySetsClear(playerid);
	if(!pRegID[playerid]) return 0;

	new q[220], rows, s, i;

	format(q, sizeof(q), "SELECT * FROM player_toysets WHERE reg_id=%d", pRegID[playerid]);
	mysql_query(g_SQL_handle, q, true);
	rows = cache_num_rows();

	for(new r = 0; r < rows; r++)
	{
		s = cache_get_field_content_int(r, "set_id");
		i = cache_get_field_content_int(r, "slot");
		if(s < 0 || s >= TOY_SETS || i < 0 || i >= TOY_SET_SLOTS) continue;

		pToySet[playerid][s][i][ts_model] = cache_get_field_content_int(r, "model");
		pToySet[playerid][s][i][ts_bone] = cache_get_field_content_int(r, "bone");
		pToySet[playerid][s][i][ts_x] = cache_get_field_content_float(r, "x");
		pToySet[playerid][s][i][ts_y] = cache_get_field_content_float(r, "y");
		pToySet[playerid][s][i][ts_z] = cache_get_field_content_float(r, "z");
		pToySet[playerid][s][i][ts_rx] = cache_get_field_content_float(r, "rx");
		pToySet[playerid][s][i][ts_ry] = cache_get_field_content_float(r, "ry");
		pToySet[playerid][s][i][ts_rz] = cache_get_field_content_float(r, "rz");
		pToySet[playerid][s][i][ts_sx] = cache_get_field_content_float(r, "sx");
		pToySet[playerid][s][i][ts_sy] = cache_get_field_content_float(r, "sy");
		pToySet[playerid][s][i][ts_sz] = cache_get_field_content_float(r, "sz");
	}

	format(q, sizeof(q), "SELECT worn,hidden FROM player_toymeta WHERE reg_id=%d", pRegID[playerid]);
	mysql_query(g_SQL_handle, q, true);

	if(cache_num_rows())
	{
		pToyWorn[playerid] = cache_get_field_content_int(0, "worn");
		pToyHidden[playerid] = cache_get_field_content_int(0, "hidden");
		if(pToyWorn[playerid] < 1 || pToyWorn[playerid] > TOY_SETS) pToyWorn[playerid] = 1;
	}

	// Nothing saved yet: whatever they wore under the old system becomes set 1.
	if(!rows) ToySetsMigrate(playerid);

	ToySetsWear(playerid);
	return 1;
}

// The old table held six loose slots keyed by name. The first five become set 1
// so nobody logs in to an empty wardrobe.
stock ToySetsMigrate(playerid)
{
	new q[200], f[24];

	mysql_format(g_SQL_handle, q, sizeof(q), "SELECT * FROM toys WHERE Name='%e'", pName[playerid]);
	mysql_query(g_SQL_handle, q, true);
	if(!cache_num_rows()) return 0;

	new moved = 0;

	for(new i = 0; i < TOY_SET_SLOTS; i++)
	{
		format(f, sizeof(f), "Slot%d_Model", i);
		pToySet[playerid][0][i][ts_model] = cache_get_field_content_int(0, f);
		if(!pToySet[playerid][0][i][ts_model]) continue;

		format(f, sizeof(f), "Slot%d_Bone", i);
		pToySet[playerid][0][i][ts_bone] = cache_get_field_content_int(0, f);
		format(f, sizeof(f), "Slot%d_XPos", i);
		pToySet[playerid][0][i][ts_x] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_YPos", i);
		pToySet[playerid][0][i][ts_y] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_ZPos", i);
		pToySet[playerid][0][i][ts_z] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_XRot", i);
		pToySet[playerid][0][i][ts_rx] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_YRot", i);
		pToySet[playerid][0][i][ts_ry] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_ZRot", i);
		pToySet[playerid][0][i][ts_rz] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_XScale", i);
		pToySet[playerid][0][i][ts_sx] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_YScale", i);
		pToySet[playerid][0][i][ts_sy] = cache_get_field_content_float(0, f);
		format(f, sizeof(f), "Slot%d_ZScale", i);
		pToySet[playerid][0][i][ts_sz] = cache_get_field_content_float(0, f);

		ToySetSave(playerid, 0, i);
		moved++;
	}

	if(moved) printf("[TOYS] %s brought %d toys across into set 1.", pName[playerid], moved);
	return moved;
}

// -----------------------------------------------------------------------------
// The panel
// -----------------------------------------------------------------------------

stock ShowToySetMenu(playerid)
{
	new s[400], row[110], count;

	// Lime for what is on, grey for what is off, so one glance answers both
	// questions the panel exists for.
	format(row, sizeof(row), "%sShow/Hide Toys\n",
		pToyHidden[playerid] ? (""GREY_E"") : (""LG_E""));
	strcat(s, row);

	for(new k = 0; k < TOY_SETS; k++)
	{
		count = 0;
		for(new i = 0; i < TOY_SET_SLOTS; i++)
			if(pToySet[playerid][k][i][ts_model]) count++;

		format(row, sizeof(row), "%sToys Set %d  -  %d/%d\n",
			(pToyWorn[playerid] == k + 1 && !pToyHidden[playerid]) ? (""LG_E"") : (""WHITE_E""),
			k + 1, count, TOY_SET_SLOTS);
		strcat(s, row);
	}

	return ShowPlayerDialog(playerid, TOY_SET_MENU, DIALOG_STYLE_LIST,
		""RED_E"server: "WHITE_E"Player Toys", s, "Select", "Close");
}

// The name for a model out of the object table, or the number if it is not in
// there. One blocking read per filled slot, at most six, and only when a menu
// is opened by hand.
stock ToyModelName(model, out[], size)
{
    new q[120];

    format(q, sizeof(q), "SELECT name FROM build_objects WHERE model=%d LIMIT 1", model);
    mysql_query(g_SQL_handle, q, true);

    if(cache_num_rows() > 0)
    {
        cache_get_field_content(0, "name", out, g_SQL_handle, size);

        if(strlen(out) > 0) return 1;
    }

    format(out, size, "model %d", model);
    return 0;
}

stock ShowToySlotMenu(playerid, k)
{
	if(k < 0 || k >= TOY_SETS) return 0;

	pToyAtSet[playerid] = k;

	new s[400], row[80], title[64];

	for(new i = 0; i < TOY_SET_SLOTS; i++)
	{
		if(pToySet[playerid][k][i][ts_model])
		{
			new nm[48];

			ToyModelName(pToySet[playerid][k][i][ts_model], nm, sizeof(nm));

			format(row, sizeof(row), ""WHITE_E"Slot %d  -  "LG_E"%s\n", i + 1, nm);
		}
		else
			format(row, sizeof(row), ""WHITE_E"Slot %d  -  "GREY_E"empty\n", i + 1);
		strcat(s, row);
	}

	format(title, sizeof(title), ""RED_E"server: "WHITE_E"Toys Set %d", k + 1);
	return ShowPlayerDialog(playerid, TOY_SLOT_MENU, DIALOG_STYLE_LIST, title, s, "Select", "Back");
}

stock ShowToyBoneMenu(playerid)
{
	new bones[750];

	strcat(bones, ""dot"Spine\n"dot"Head\n"dot"Left upper arm\n"dot"Right upper arm\n"dot"Left hand\n"dot"Right hand\n"dot"Left thigh\n"dot"Right thigh\n"dot"Left foot\n"dot"Right foot");
	strcat(bones, "\n"dot"Right calf\n"dot"Left calf\n"dot"Left forearm\n"dot"Right forearm\n"dot"Left clavicle\n"dot"Right clavicle\n"dot"Neck\n"dot"Jaw");

	return ShowPlayerDialog(playerid, TOY_SET_BONE, DIALOG_STYLE_LIST, ""WHITE_E"Select Bone", bones, "Select", "Cancel");
}
// -----------------------------------------------------------------------------
// Toys, sorted into categories
// -----------------------------------------------------------------------------
// The picker used to open on all 181 models at once, which meant scrolling past
// thirty pairs of sunglasses to reach a hat. The models themselves carry no
// hint of what they are, so the sorting lives here: one table, read once when
// a category is opened.

#define TOY_CATS            25
#define TOY_MODELS          260
#define TOY_CAT_DIALOG      31500
#define TOY_MSEL_EXTRA      31501

new gToyCatName[TOY_CATS][14] = {
	"Animals",
	"Bandanas",
	"Berets",
	"Boxing",
	"Caps",
	"Clothes",
	"Fishing",
	"Glasses",
	"Guitars",
	"Hair",
	"Halloween",
	"Hats",
	"Helmets",
	"Masks",
	"Mobile Phones",
	"Money",
	"Moustaches",
	"Police",
	"Smoking",
	"Watches",
	"Weapons",
	"Woozie",
	"X-Mas",
	"Misc",
	"Headphones"
};

// model, then which category it belongs to.
new gToyModel[TOY_MODELS][2] = {
	{1609, 0}, {19078, 0}, {19079, 0}, {19314, 0}, {19315, 0}, {19630, 0},
	{19833, 0}, {18891, 1}, {18892, 1}, {18893, 1}, {18894, 1}, {18895, 1},
	{18896, 1}, {18897, 1}, {18898, 1}, {18899, 1}, {18900, 1}, {18901, 1},
	{18902, 1}, {18903, 1}, {18904, 1}, {18905, 1}, {18906, 1}, {18907, 1},
	{18908, 1}, {18909, 1}, {18910, 1}, {18921, 2}, {18922, 2}, {18923, 2},
	{18924, 2}, {18925, 2}, {18952, 3}, {19555, 3}, {19556, 3}, {18636, 4},
	{18939, 4}, {18940, 4}, {18941, 4}, {18942, 4}, {18943, 4}, {18953, 4},
	{18954, 4}, {18955, 4}, {18956, 4}, {18957, 4}, {18958, 4}, {18959, 4},
	{18960, 4}, {18961, 4}, {18964, 4}, {18965, 4}, {18966, 4}, {19094, 4},
	{19137, 4}, {19554, 4}, {19067, 5}, {19069, 5}, {19142, 5}, {19469, 5},
	{19515, 5}, {19559, 5}, {19904, 5}, {18632, 6}, {19006, 7}, {19007, 7},
	{19008, 7}, {19009, 7}, {19010, 7}, {19011, 7}, {19012, 7}, {19016, 7},
	{19017, 7}, {19018, 7}, {19019, 7}, {19020, 7}, {19021, 7}, {19022, 7},
	{19023, 7}, {19024, 7}, {19025, 7}, {19026, 7}, {19027, 7}, {19028, 7},
	{19029, 7}, {19030, 7}, {19031, 7}, {19032, 7}, {19033, 7}, {19034, 7},
	{19035, 7}, {19317, 8}, {18640, 9}, {18975, 9}, {19077, 9}, {19136, 9},
	{19274, 9}, {19518, 9}, {19320, 10}, {19528, 10}, {18639, 11}, {18926, 11},
	{18927, 11}, {18928, 11}, {18929, 11}, {18930, 11}, {18931, 11}, {18932, 11},
	{18933, 11}, {18934, 11}, {18935, 11}, {18962, 11}, {18963, 11}, {18969, 11},
	{18970, 11}, {18971, 11}, {18972, 11}, {18973, 11}, {19095, 11}, {19096, 11},
	{19097, 11}, {19098, 11}, {19352, 11}, {19468, 11}, {19487, 11}, {19488, 11},
	{19520, 11}, {19553, 11}, {19558, 11}, {18638, 12}, {18645, 12}, {18936, 12},
	{18937, 12}, {18938, 12}, {18976, 12}, {18977, 12}, {18978, 12}, {18979, 12},
	{19101, 12}, {19102, 12}, {19103, 12}, {19104, 12}, {19105, 12}, {19106, 12},
	{19107, 12}, {19108, 12}, {19109, 12}, {19110, 12}, {19111, 12}, {19112, 12},
	{19141, 12}, {19160, 12}, {19330, 12}, {19331, 12}, {11704, 13}, {18911, 13},
	{18915, 13}, {18916, 13}, {18917, 13}, {18919, 13}, {18920, 13}, {18974, 13},
	{19036, 13}, {19037, 13}, {19038, 13}, {19163, 13}, {19472, 13}, {19557, 13},
	{19801, 13}, {18865, 14}, {18866, 14}, {18867, 14}, {18868, 14}, {18869, 14},
	{18870, 14}, {18871, 14}, {18872, 14}, {18873, 14}, {18874, 14}, {18875, 14},
	{1210, 15}, {1212, 15}, {1550, 15}, {19350, 16}, {19351, 16}, {18637, 17},
	{18646, 17}, {19099, 17}, {19138, 17}, {19139, 17}, {19140, 17}, {19161, 17},
	{19162, 17}, {19779, 17}, {1485, 18}, {19896, 18}, {19897, 18}, {19039, 19},
	{19040, 19}, {19041, 19}, {19042, 19}, {19043, 19}, {19044, 19}, {19045, 19},
	{19046, 19}, {19047, 19}, {19048, 19}, {19049, 19}, {19050, 19}, {19051, 19},
	{19052, 19}, {19053, 19}, {335, 20}, {347, 20}, {348, 20}, {349, 20},
	{350, 20}, {351, 20}, {355, 20}, {356, 20}, {357, 20}, {358, 20},
	{359, 20}, {362, 20}, {367, 20}, {369, 20}, {1252, 20}, {2045, 20},
	{19583, 20}, {19631, 20}, {19590, 21}, {19066, 22}, {954, 23}, {1241, 23},
	{1242, 23}, {1247, 23}, {1248, 23}, {1253, 23}, {1254, 23}, {1310, 23},
	{1371, 23}, {1484, 23}, {1544, 23}, {2404, 23}, {2690, 23}, {18641, 23},
	{18643, 23}, {18876, 23}, {18890, 23}, {19086, 23}, {19308, 23}, {19471, 23},
	{19473, 23}, {19610, 23}, {19623, 23}, {19878, 23}, {19421, 24}, {19422, 24},
	{19423, 24}, {19424, 24}
};

// Which toy slot the player is filling, kept while the picker is open.
new gToyPickCat[MAX_PLAYERS];

// The category list, with how many models each one holds.
stock ShowToyCategories(playerid)
{
	new s[900], row[48], count;

	for(new c = 0; c < TOY_CATS; c++)
	{
		count = 0;
		for(new i = 0; i < TOY_MODELS; i++)
			if(gToyModel[i][1] == c) count++;

		format(row, sizeof(row), "%s  -  %d\n", gToyCatName[c], count);
		strcat(s, row);
	}

	return ShowPlayerDialog(playerid, TOY_CAT_DIALOG, DIALOG_STYLE_LIST,
		""RED_E"server: "WHITE_E"Toys", s, "Select", "Cancel");
}

// Opens the 3D picker on one category only.
stock ShowToyCategory(playerid, c)
{
	if(c < 0 || c >= TOY_CATS) return 0;

	new models[TOY_MODELS], n;

	for(new i = 0; i < TOY_MODELS; i++)
	{
		if(gToyModel[i][1] != c) continue;
		models[n++] = gToyModel[i][0];
	}

	if(!n) return 0;

	gToyPickCat[playerid] = c;
	ShowModelSelectionMenuEx(playerid, models, n, "Select Toy", TOY_MSEL_EXTRA,
		0.0, 0.0, 0.0, 1.0, 0x4A5A6BBB, 0x282828FF, 0x4A5A6BBB);
	return 1;
}

// A toy has been picked out of a category. Toys cost nothing.
stock ToyChosen(playerid, modelid)
{
	new k = pToyAtSet[playerid], i = pToyAtSlot[playerid];
	if(k < 0 || k >= TOY_SETS || i < 0 || i >= TOY_SET_SLOTS) return 0;

	pToySet[playerid][k][i][ts_model] = modelid;

	HideModelSelectionMenu(playerid);
	ToySetSave(playerid, k, i);

	// On the body now, not after the bone question. Closing that list used to
	// mean nothing had visibly happened.
	ToySetsWear(playerid);

	// Then where it sits, which is the next thing anybody wants after picking
	// a hat -- but the hat is already on while he decides.
	return ShowToyBoneMenu(playerid);
}

// -----------------------------------------------------------------------------
//                        a skin change keeps the toys
// -----------------------------------------------------------------------------
// SetPlayerSkin removes every attached object, and a toy is an attached object.
// Every place that changes a skin therefore undressed the player: /skin, a CnR
// uniform, a spawn that restores the saved skin. This wrapper puts them back,
// and the macro below sends all 27 call sites through it.

stock SetSkinKeepToys(playerid, skin)
{
    SetPlayerSkin(playerid, skin);

    if(Toys_AllowedHere(playerid)) ToySetsWear(playerid);
    return 1;
}

#define SetPlayerSkin(%0,%1) SetSkinKeepToys(%0,%1)
