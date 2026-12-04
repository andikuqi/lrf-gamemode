// =============================================================================
//                        VIP CREATIONS - labels, signs, actors
// =============================================================================
// Every VIP tier may place a number of each kind (see GetVipSlotMax). A slot is
// the player's own numbering, 1..max, so re-using a slot replaces what was
// there rather than piling up.

#define MAX_VIP_CREATIONS   4000

#define VC_LABEL            0
#define VC_SIGN             1
#define VC_ACTOR            2

// 19353 is a large flat face. /vsmodel tries another without a rebuild, since
// the only way to know how big one looks is to stand in front of it.
new gVipSignModel = 19479;

// 1 square, 4 widest. Letters come out narrower the wider the canvas is.
// 2 is what matches the 19479 face; the rest are here for trying another one.
new gVipSignRatio = 2;

// Percent of the fitted size. 100 is what the fitting worked out; higher fills
// the margin that the width estimate leaves behind, until the letters start to
// run off the edge.
new gVipSignScale = 100;

#define VIPLIST_DIALOG      8810
#define ANIMLIST_DIALOG     8812

enum e_vipcreation
{
	VC_ID,
	VC_Owner,
	VC_Type,
	VC_Slot,
	Float:VC_X,
	Float:VC_Y,
	Float:VC_Z,
	Float:VC_A,
	VC_World,
	VC_Interior,
	VC_Text[128],
	VC_Font[24],
	VC_Size,
	VC_Skin,
	VC_Anim,
	// Live handles.
	Text3D:VC_Label,
	VC_Object,
	VC_Actor
};

new vcInfo[MAX_VIP_CREATIONS][e_vipcreation];
new vcUsed[MAX_VIP_CREATIONS];
new vcListMap[MAX_PLAYERS][60];

stock VipTypeName(type)
{
	switch(type)
	{
		case VC_SIGN: return 1;
		case VC_ACTOR: return 2;
	}
	return 0;
}

// A free row in the table, or -1 when the server is full.
stock GetFreeVipCreation()
{
	for(new i = 0; i < MAX_VIP_CREATIONS; i++)
	{
		if(!vcUsed[i]) return i;
	}
	return -1;
}

// The row a player is using for this kind and slot, or -1.
stock FindVipCreation(regid, type, slot)
{
	for(new i = 0; i < MAX_VIP_CREATIONS; i++)
	{
		if(!vcUsed[i]) continue;
		if(vcInfo[i][VC_Owner] != regid) continue;
		if(vcInfo[i][VC_Type] != type) continue;
		if(vcInfo[i][VC_Slot] != slot) continue;
		return i;
	}
	return -1;
}

stock CountVipCreations(regid, type)
{
	new n = 0;
	for(new i = 0; i < MAX_VIP_CREATIONS; i++)
	{
		if(!vcUsed[i]) continue;
		if(vcInfo[i][VC_Owner] != regid) continue;
		if(vcInfo[i][VC_Type] != type) continue;
		n++;
	}
	return n;
}

stock DestroyVipCreationWorld(i)
{
	if(vcInfo[i][VC_Label] != Text3D:-1)
	{
		DestroyDynamic3DTextLabel(vcInfo[i][VC_Label]);
		vcInfo[i][VC_Label] = Text3D:-1;
	}
	if(vcInfo[i][VC_Object])
	{
		DestroyDynamicObject(vcInfo[i][VC_Object]);
		vcInfo[i][VC_Object] = 0;
	}
	if(vcInfo[i][VC_Actor] != INVALID_ACTOR_ID)
	{
		DestroyActor(vcInfo[i][VC_Actor]);
		vcInfo[i][VC_Actor] = INVALID_ACTOR_ID;
	}
	return 1;
}

// How big a letter ends up on the board is the font size measured against the
// canvas it is painted into, since that canvas is stretched over the whole
// face. A fixed large canvas is what made size 50 come out small: the letters
// were 50 pixels of a 128 pixel tall picture.
//
// The canvas follows the length of the text, always 2:1 so nothing is squashed.
// A short sign gets a small canvas and enormous letters -- which is exactly why
// a two letter sign reads huge on other servers -- and a long one gets room to
// fit without clipping.
// Players type a backslash and an n. The game wants one newline character, so
// the two get folded into one here rather than showing up as literal text.
stock VipTextNewlines(text[])
{
	new j = 0;

	for(new i = 0; text[i] != EOS; i++)
	{
		if(text[i] == '\\' && text[i + 1] == 'n')
		{
			text[j++] = '\n';
			i++;
			continue;
		}
		text[j++] = text[i];
	}
	text[j] = EOS;
	return j;
}

// The point size that makes this text fill the canvas, scaled by what the
// player asked for. 64 is a full face.
stock VipSignFontSize(const text[], fsize)
{
	new lines = 1, longest = 0, cur = 0;

	for(new i = 0; text[i] != EOS; i++)
	{
		if(text[i] == 10)
		{
			if(cur > longest) longest = cur;
			cur = 0;
			lines++;
			continue;
		}

		// {FF0000} and the like: eight characters that draw nothing. Counting
		// them is what made a coloured sign come out in smaller letters than
		// the same words in white.
		if(text[i] == '{')
		{
			new k = i + 1;

			while(text[k] != EOS && text[k] != '}' && k < i + 12) k++;

			if(text[k] == '}') { i = k; continue; }
		}

		// ~r~, ~n~ and the rest, for the same reason.
		if(text[i] == '~' && text[i + 1] && text[i + 2] == '~') { i += 2; continue; }

		cur++;
	}
	if(cur > longest) longest = cur;
	if(longest < 1) longest = 1;

	// As large as the width allows, and as large as the height allows.
	new byWidth = (VipSignW() * 10) / (longest * 6);
	new byHeight = (VipSignH() * 10) / (lines * 12);
	new most = (byWidth < byHeight) ? byWidth : byHeight;

	// What was asked for, as a share of that. 64 is the whole face.
	new out = (most * fsize) / 64;

	// Then whatever is being squeezed out of the margin on top.
	out = (out * gVipSignScale) / 100;

	if(out < 4) out = 4;
	if(out > VipSignH()) out = VipSignH();
	return out;
}

stock VipSignW()
{
	return 512;    // always the full width; only the height changes shape
}

stock VipSignH()
{
	switch(gVipSignRatio)
	{
		case 1: return 512;
		case 2: return 256;
		case 4: return 64;
	}
	return 128;
}

stock VipSignCanvas()
{
	switch(gVipSignRatio)
	{
		case 1: return OBJECT_MATERIAL_SIZE_512x512;
		case 2: return OBJECT_MATERIAL_SIZE_512x256;
		case 4: return OBJECT_MATERIAL_SIZE_512x64;
	}
	return OBJECT_MATERIAL_SIZE_512x128;
}

// Builds whatever this row describes in the world.
stock SpawnVipCreation(i)
{
	DestroyVipCreationWorld(i);

	switch(vcInfo[i][VC_Type])
	{
		case VC_LABEL:
		{
			new ltext[128];
			format(ltext, sizeof(ltext), "%s", vcInfo[i][VC_Text]);
			VipTextNewlines(ltext);

			// The 1 is testlos: check the line of sight before drawing. With
			// 0 the label came through walls, which is what made a sign in a
			// back room readable from the street.
			vcInfo[i][VC_Label] = CreateDynamic3DTextLabel(ltext, 0xFFFFFFFF,
				vcInfo[i][VC_X], vcInfo[i][VC_Y], vcInfo[i][VC_Z], 40.0,
				INVALID_PLAYER_ID, INVALID_VEHICLE_ID, 1,
				vcInfo[i][VC_World], vcInfo[i][VC_Interior]);
		}
		case VC_SIGN:
		{
			// A flat face the text gets painted onto. The 19477 family carries
			// no collision, so a sign is never walked into or stood on.
			vcInfo[i][VC_Object] = CreateDynamicObject(gVipSignModel, vcInfo[i][VC_X], vcInfo[i][VC_Y], vcInfo[i][VC_Z],
				0.0, 0.0, vcInfo[i][VC_A], vcInfo[i][VC_World], vcInfo[i][VC_Interior]);

			// The camera goes through it too, so nobody is hidden behind a sign.
			SetDynamicObjectNoCameraCol(vcInfo[i][VC_Object]);

			new stext[128];
			format(stext, sizeof(stext), "%s", vcInfo[i][VC_Text]);
			VipTextNewlines(stext);

			SetDynamicObjectMaterialText(vcInfo[i][VC_Object], 0, stext,
				VipSignCanvas(), vcInfo[i][VC_Font],
				VipSignFontSize(stext, vcInfo[i][VC_Size]), 1,
				0xFFFFFFFF, 0x00000000, OBJECT_MATERIAL_TEXT_ALIGN_CENTER);
		}
		case VC_ACTOR:
		{
			vcInfo[i][VC_Actor] = CreateActor(vcInfo[i][VC_Skin], vcInfo[i][VC_X], vcInfo[i][VC_Y], vcInfo[i][VC_Z], vcInfo[i][VC_A]);
			if(vcInfo[i][VC_Actor] != INVALID_ACTOR_ID)
			{
				SetActorVirtualWorld(vcInfo[i][VC_Actor], vcInfo[i][VC_World]);
				SetActorInvulnerable(vcInfo[i][VC_Actor], true);
				ApplyVipActorAnim(i);
			}
			// The name is only a handle for /va -- nothing shows in world.
		}
	}
	return 1;
}

// Animation ids live in the database, so look the library and name up there.
stock ApplyVipActorAnim(i)
{
	if(vcInfo[i][VC_Anim] <= 0) return 0;
	if(vcInfo[i][VC_Actor] == INVALID_ACTOR_ID) return 0;

	new aq[128], lib[32], nm[48];
	format(aq, sizeof(aq), "SELECT lib,name FROM animations WHERE anim_id=%d", vcInfo[i][VC_Anim]);
	mysql_query(g_SQL_handle, aq, true);
	if(cache_num_rows() == 0) return 0;

	cache_get_field_content(0, "lib", lib, g_SQL_handle, sizeof(lib));
	cache_get_field_content(0, "name", nm, g_SQL_handle, sizeof(nm));

	ApplyActorAnimation(vcInfo[i][VC_Actor], lib, nm, 4.1, 1, 0, 0, 1, 0);
	return 1;
}

// Put the animations on again. An actor's animation is sent to the players
// streaming it when it is applied and to nobody afterwards, so anyone who
// connected since -- or quit and came back -- sees it standing still. Only the
// handful of creations that carry an animation are touched.
forward VipActorAnimTick();
public VipActorAnimTick()
{
	for(new i = 0; i < MAX_VIP_CREATIONS; i++)
	{
		if(!vcUsed[i]) continue;
		if(vcInfo[i][VC_Anim] <= 0) continue;
		if(vcInfo[i][VC_Actor] == INVALID_ACTOR_ID) continue;

		ApplyVipActorAnim(i);
	}
	return 1;
}

stock ClearVipCreation(i)
{
	DestroyVipCreationWorld(i);
	vcUsed[i] = 0;
	vcInfo[i][VC_Owner] = 0;
	return 1;
}

stock LoadVipCreations()
{
	for(new i = 0; i < MAX_VIP_CREATIONS; i++)
	{
		vcUsed[i] = 0;
		vcInfo[i][VC_Label] = Text3D:-1;
		vcInfo[i][VC_Object] = 0;
		vcInfo[i][VC_Actor] = INVALID_ACTOR_ID;
	}
	mysql_tquery(g_SQL_handle, "SELECT * FROM vip_creations ORDER BY vc_id", "OnVipCreationsLoaded");
	return 1;
}

function OnVipCreationsLoaded()
{
	new rows = cache_get_row_count(), i = 0;

	while(i < rows && i < MAX_VIP_CREATIONS)
	{
		vcInfo[i][VC_ID] = cache_get_field_content_int(i, "vc_id");
		vcInfo[i][VC_Owner] = cache_get_field_content_int(i, "owner_reg");
		vcInfo[i][VC_Type] = cache_get_field_content_int(i, "vc_type");
		vcInfo[i][VC_Slot] = cache_get_field_content_int(i, "slot");
		vcInfo[i][VC_X] = cache_get_field_content_float(i, "x");
		vcInfo[i][VC_Y] = cache_get_field_content_float(i, "y");
		vcInfo[i][VC_Z] = cache_get_field_content_float(i, "z");
		vcInfo[i][VC_A] = cache_get_field_content_float(i, "a");
		vcInfo[i][VC_World] = cache_get_field_content_int(i, "world");
		vcInfo[i][VC_Interior] = cache_get_field_content_int(i, "interior");
		cache_get_field_content(i, "vc_text", vcInfo[i][VC_Text], g_SQL_handle, 128);
		cache_get_field_content(i, "font", vcInfo[i][VC_Font], g_SQL_handle, 24);
		vcInfo[i][VC_Size] = cache_get_field_content_int(i, "fsize");
		vcInfo[i][VC_Skin] = cache_get_field_content_int(i, "skin");
		vcInfo[i][VC_Anim] = cache_get_field_content_int(i, "anim");

		vcUsed[i] = 1;
		i++;
	}

	// Building them is a separate pass, and it has to be.
	//
	// An actor asks the database for the name of its animation, and that query
	// replaces the cache this loop is reading from. Do it while still walking
	// the rows and every creation after the first actor reads back as zeros --
	// no id, no owner, no type -- so it is dropped from memory and from /vl,
	// and looks for all the world like somebody deleted it.
	//
	// Read everything first, then build. Nothing here touches the cache.
	for(new k = 0; k < i; k++) SpawnVipCreation(k);

	// One line per creation, because "9 loaded" says they exist and says
	// nothing about whether anybody can see them. World and interior are the
	// two numbers that decide that, and they are the two nobody has looked at.
	for(new k = 0; k < i; k++)
	{
		printf("[VIP] #%d id=%d owner=%d type=%d slot=%d world=%d int=%d at %.0f %.0f %.0f",
			k, vcInfo[k][VC_ID], vcInfo[k][VC_Owner], vcInfo[k][VC_Type], vcInfo[k][VC_Slot],
			vcInfo[k][VC_World], vcInfo[k][VC_Interior],
			vcInfo[k][VC_X], vcInfo[k][VC_Y], vcInfo[k][VC_Z]);
	}

	printf("[VIP] %d creations loaded.", i);
	return 1;
}

// -----------------------------------------------------------------------------
//                                  COMMANDS
// -----------------------------------------------------------------------------

new PlayerText:VipHintTD[MAX_PLAYERS] = {PlayerText:INVALID_TEXT_DRAW, ...};
new VipHintTimer[MAX_PLAYERS];

// Called as a player connects, because the id kept from the last person in
// this slot points at a textdraw the server has already thrown away.
stock ResetVipHintTD(playerid)
{
	VipHintTD[playerid] = PlayerText:INVALID_TEXT_DRAW;
	VipHintTimer[playerid] = 0;
	return 1;
}

stock CreateVipHintTD(playerid)
{
	if(VipHintTD[playerid] != PlayerText:INVALID_TEXT_DRAW) return 1;

	VipHintTD[playerid] = CreatePlayerTextDraw(playerid, 320.0, 300.0, "_");
	PlayerTextDrawAlignment(playerid, VipHintTD[playerid], 2);
	PlayerTextDrawLetterSize(playerid, VipHintTD[playerid], 0.42, 1.90);
	PlayerTextDrawFont(playerid, VipHintTD[playerid], 1);
	PlayerTextDrawColor(playerid, VipHintTD[playerid], 0xFFFF00FF);
	PlayerTextDrawSetOutline(playerid, VipHintTD[playerid], 1);
	PlayerTextDrawBackgroundColor(playerid, VipHintTD[playerid], 0x000000FF);
	PlayerTextDrawSetProportional(playerid, VipHintTD[playerid], 1);
	return 1;
}

forward HideVipHint(playerid);
public HideVipHint(playerid)
{
	VipHintTimer[playerid] = 0;
	if(VipHintTD[playerid] != PlayerText:INVALID_TEXT_DRAW) PlayerTextDrawHide(playerid, VipHintTD[playerid]);
	return 1;
}

// Seven seconds centre screen, brackets and all.
stock VipUsage(playerid, text[])
{
	CreateVipHintTD(playerid);

	if(VipHintTimer[playerid]) KillTimer(VipHintTimer[playerid]);

	PlayerTextDrawSetString(playerid, VipHintTD[playerid], text);
	PlayerTextDrawShow(playerid, VipHintTD[playerid]);
	VipHintTimer[playerid] = SetTimerEx("HideVipHint", 7000, false, "i", playerid);
	return 1;
}

// -----------------------------------------------------------------------------
//                                ANIMATIONS
// -----------------------------------------------------------------------------
// A short hand-picked menu; the full 1800+ list stays reachable by id.

enum e_basicanim { BA_ID, BA_NAME[28] };
static const gBasicAnims[][e_basicanim] =
{
	{  405, "Dance"          }, {  411, "Dance 2"       }, {  413, "Dance 3"        },
	{  415, "Dance 4"        }, { 1169, "Hands Up"      }, { 1068, "Cower"          },
	{ 1152, "Middle Finger"  }, {  872, "Facepalm"      }, {  609, "Smoke"          },
	{  580, "Drink"          }, { 1237, "Sit Down"      }, {   42, "Lie Down"       },
	{  945, "Wave"           }, {  937, "Point"         }, {  942, "Shout"          },
	{  981, "Tai Chi"        }, {  647, "Shadow Boxing" }, {  611, "Gang Sign"      },
	{ 1359, "Rap"            }, {  389, "Crackhead"     }, {  984, "Piss"           },
	{  536, "Eat Burger"     }, {  539, "Vomit"         }, {  320, "Chainsaw Idle"  },
	{  593, "Lean"           }, { 1184, "Chatting"      }, {  839, "CPR"            },
	{  163, "Plant Bomb"     }, {  742, "Kiss"          }, {  416, "Deal Drugs"     },
	{  308, "Slot Machine"   }, { 1812, "Fishing"       }, {  696, "Sleep"          },
	{ 1288, "Look Around"    }, {  471, "Tired"         },

	// Smoking, the whole set: standing, leaning on something, the drag, and
	// the one that lights it.
	{ 1461, "Smoke Standing" }, { 1460, "Smoke Leaning" }, { 1459, "Smoke Leaning F"},
	{ 1462, "Smoke Drag"     }, { 1463, "Light Up"      }, { 1464, "Smoke Loop"     },
	{ 1465, "Put It Out"     }, { 1466, "Tap Ash"       }, {  610, "Smoke Gang F"   },

	// The rest of the everyday ones.
	{  594, "Lean On Wall"   }, {  871, "Lean Player"   }, {  595, "Stand Up"       },
	{  945, "Wave 2"         }, {  926, "Laugh"         }, {  931, "Angry"          },
	{  928, "Bored"          }, {  935, "No"            }, {  939, "Yes"            },
	{  944, "Think"          }, { 1157, "Handsup 2"     }, { 1063, "Cross Arms"     },
	{  581, "Drink Beer"     }, {  582, "Drink Wine"    }, {  583, "Drink Shot"     },
	{  969, "Push Ups"       }, {  966, "Sit Ups"       }, {  975, "Stretch"        },
	{ 1275, "Camera"         }, {  552, "Hit Ground"    }, {  562, "Getting Up"     }
};

// gBasicAnims is file-static, so the dialog handler goes through these.
stock GetBasicAnimCount() return sizeof(gBasicAnims);
stock GetBasicAnimID(index)
{
	if(index < 0 || index >= sizeof(gBasicAnims)) return 0;
	return gBasicAnims[index][BA_ID];
}

// Looks the library and name up, then plays it for however long was asked.
stock PlayVipAnim(playerid, animid, seconds, loop = 0, freeze = 0)
{
	new aq[128], lib[32], nm[48];

	format(aq, sizeof(aq), "SELECT lib,name FROM animations WHERE anim_id=%d", animid);
	mysql_query(g_SQL_handle, aq, true);
	if(cache_num_rows() == 0)
	{
		Error(playerid, "No animation carries that ID! See /anims for the popular ones.");
		return 0;
	}

	cache_get_field_content(0, "lib", lib, g_SQL_handle, sizeof(lib));
	cache_get_field_content(0, "name", nm, g_SQL_handle, sizeof(nm));

	if(seconds < 1) seconds = 1;
	if(seconds > 300) seconds = 300;

	// The first call only preloads the library; the second one actually plays.
	PlayAnimFor(playerid, lib, nm, 4.1, loop, 0, 0, freeze, 0, 0, true);
	PlayAnimFor(playerid, lib, nm, 4.1, loop, 0, 0, freeze, (seconds * 1000));

	SetPVarInt(playerid, "AnimPlaying", 1);
	SetPVarInt(playerid, "UsingAnim", 1);
	SetPVarInt(playerid, "UsingAnim", 1);

	InfoTD_MSG(playerid, 4000, "~y~~h~~h~Press ~k~~VEHICLE_ENTER_EXIT~ to stop the animation.");
	return 1;
}

// Plays an animation and notes that one is playing, so F can stop it. The key
// handler in OnPlayerKeyStateChange is the other half of this.
stock PlayAnimFor(playerid, animlib[], animname[], Float:fDelta, loop,
    lockx, locky, freeze, time, forcesync = 0, bool:preload = false)
{
    // Whatever they were doing stops first, so two never run at once.
    if(GetPlayerSpecialAction(playerid) != SPECIAL_ACTION_NONE)
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);

    ClearAnimations(playerid, 1);

    // Only when it is his. The skin picker and the connect screen both play
    // animations at a player who has asked for nothing, and marking those is
    // what put the box on the login screen.
    if(pSpawned[playerid]) SetPVarInt(playerid, "AnimPlaying", 1);

    // A loop or a frozen pose runs until somebody stops it. Anything else ends
    // on its own, and the flag has to end with it, or F will spend itself
    // stopping an animation that finished ten minutes ago.
    // Not on the preload. That call exists to pull the library in and passes
    // no length, so the fallback below hung a three second timer on it and
    // AnimExpired stopped the animation three seconds into whatever the
    // player had actually asked for.
    if(!preload && !loop && !freeze)
    {
        new ms = (time > 1) ? (time) : (3000);
        SetTimerEx("AnimExpired", ms + 200, false, "i", playerid);
    }

    new r = ApplyAnimation(playerid, animlib, animname, fDelta, loop, lockx, locky, freeze, time, forcesync);

    // What he is actually playing, by the game's own reckoning, so that F can
    // tell a pose that is still on the screen from a flag left behind.
    //
    // A third of a second afterwards, not before. This used to be read on the
    // line above the call, so it held whatever he was doing BEFORE -- standing
    // still, nearly always -- and the comparison it exists for was against the
    // wrong number every time. Reading it straight after the call is no better:
    // the client has not begun the animation when ApplyAnimation returns.
    if(!preload)
    {
        DeletePVar(playerid, "AnimIndex");
        SetTimerEx("Anim_NoteIndex", 350, false, "i", playerid);
    }

    return r;
}

// The index of whatever he is really playing by now.
forward Anim_NoteIndex(playerid);
public Anim_NoteIndex(playerid)
{
    if(!IsPlayerConnected(playerid)) return;

    new idx = GetPlayerAnimationIndex(playerid);

    if(idx > 0) SetPVarInt(playerid, "AnimIndex", idx);
}

forward AnimExpired(playerid);
public AnimExpired(playerid)
{
    // Only if nothing newer has started since.
    if(GetPVarInt(playerid, "AnimHold")) return 0;
    if(!Anim_Running(playerid)) return 0;

    // Ending it, not just forgetting it. An animation that has run its length
    // still holds its last frame, so dropping the flag on its own left a man
    // posed with nothing able to get him out of it.
    StopAnimFor(playerid);
    Deal_PromptHide(playerid);

    return 1;
}

// Kept because two timers still name it, and because a caller that has been
// deleted is a compile error rather than a bug you find later. It does one
// thing now: makes sure the flag is down.
forward AnimClearAgain(playerid);
public AnimClearAgain(playerid)
{
    DeletePVar(playerid, "AnimIndex");
    DeletePVar(playerid, "AnimPlaying");
    DeletePVar(playerid, "UsingAnim");
    DeletePVar(playerid, "AnimTries");
    return 1;
}

// Anything held in the hand for the length of an animation lives in this slot,
// so stopping the animation can take it away again.
new pFoodSlot[MAX_PLAYERS] = {-1, ...};

stock FoodDrop(playerid)
{
    if(pFoodSlot[playerid] < 0) return 0;

    if(IsPlayerAttachedObjectSlotUsed(playerid, pFoodSlot[playerid]))
        RemovePlayerAttachedObject(playerid, pFoodSlot[playerid]);

    pFoodSlot[playerid] = -1;
    return 1;
}

// Puts something in the right hand and remembers where it was put.
stock FoodHold(playerid, model)
{
    FoodDrop(playerid);

    new slot = -1;
    for(new i = 0; i < 10; i++)
    {
        if(IsPlayerAttachedObjectSlotUsed(playerid, i)) continue;
        slot = i;
        break;
    }

    // Every slot is a toy or a hat. The animation still plays, empty-handed.
    if(slot == -1) return 0;

    pFoodSlot[playerid] = slot;

    // Bone 6 is the right hand.
    SetPlayerAttachedObject(playerid, slot, model, 6,
        0.09, 0.03, 0.0, -10.0, 90.0, 0.0, 1.0, 1.0, 1.0);
    return 1;
}

// The other half of PlayAnimFor: everything it started, undone.
// Said while a pose is being held, in the same box everything else uses. It
// sits at the end of the chain in OnPlayerUpdate, so an arrest or a till takes
// the box first -- being stuck in a dance is the least urgent thing that can
// be happening to somebody.
// The one question. Two PVars record it because sixty-eight commands write
// one of them and two write the other; nothing reads them directly now.
// Called at every spawn. Whatever pose he was in is gone by then -- the game
// stands him up itself -- so a flag that outlives it can only be a lie.
stock Anim_Forget(playerid)
{
    DeletePVar(playerid, "AnimIndex");
    DeletePVar(playerid, "UsingAnim");
    DeletePVar(playerid, "AnimPlaying");
    DeletePVar(playerid, "AnimTries");

    // The login screen dance is a real looping animation on a real player.
    // Forgetting the flag is not enough; the loop has to be told to stop.
    ClearAnimations(playerid, 1);

    return 1;
}

// Is he posed in something F should be able to end?
//
// A special action is an animation as far as the player is concerned -- a
// dance, a cigarette, a beer, the phone, sitting down -- but nothing sets a
// flag when one starts, so F used to look for a running animation, find none,
// and pass the key on. That is why some of them could not be stopped.
//
// Listed rather than "everything except a few", because the exclusions are
// what matter: HANDSUP and CUFFED are the arrest and are not his to cancel,
// and DUCK and the jetpack are how he is standing rather than something he is
// doing.
stock bool:Anim_PoseAction(playerid)
{
    switch(GetPlayerSpecialAction(playerid))
    {
        case SPECIAL_ACTION_DANCE1,
             SPECIAL_ACTION_DANCE2,
             SPECIAL_ACTION_DANCE3,
             SPECIAL_ACTION_DANCE4,
             SPECIAL_ACTION_USECELLPHONE,
             SPECIAL_ACTION_SITTING,
             SPECIAL_ACTION_DRINK_BEER,
             SPECIAL_ACTION_SMOKE_CIGGY,
             SPECIAL_ACTION_DRINK_WINE,
             SPECIAL_ACTION_DRINK_SPRUNK: return true;
    }

    return false;
}

stock bool:Anim_Running(playerid)
{
    if(GetPVarInt(playerid, "UsingAnim")) return true;
    if(GetPVarInt(playerid, "AnimPlaying")) return true;

    // Still playing the very animation we started him on. The flags above are
    // ours and can be dropped early; this one is the game's and cannot. It is
    // what makes F work on a pose whose flag has already expired.
    new idx = GetPVarInt(playerid, "AnimIndex");

    if(idx > 0 && GetPlayerAnimationIndex(playerid) == idx) return true;

    // The arrest holds him with HANDSUP and CUFFED, and neither is ended by
    // him pressing a key.
    if(GetPVarInt(playerid, "Cuffed") || GetPVarInt(playerid, "cuffedTime")) return false;

    if(Anim_PoseAction(playerid)) return true;

    return false;
}

stock Anim_OnUpdate(playerid)
{
    // Not while he is still on the login box or picking a skin. The picker
    // dances at him and sets the flag, and the spawn that clears it has not
    // happened yet.
    if(!pSpawned[playerid] || pLogged[playerid] == false) return 0;

    if(GetPlayerState(playerid) != PLAYER_STATE_ONFOOT) return 0;

    // Nothing is shown for an animation any more. The key still stops one and
    // so does /stopanim; it is the panel that was the problem, appearing on
    // the login screen and the skin picker and naming a key that was not
    // always the player's.
    return 0;
}

CMD:stopanim(playerid)
{
    // Mid-arrest is the one time this is not his to decide -- clearing the
    // pose would walk him out of the cuffs.
    if(GetPVarInt(playerid, "cuffedTime") || GetPVarInt(playerid, "Cuffed"))
        return Error(playerid, "Not while you are cuffed.");

    if(!Anim_Running(playerid) && GetPlayerSpecialAction(playerid) == SPECIAL_ACTION_NONE)
        return Error(playerid, "You are not in an animation.");

    StopAnimFor(playerid);
    Deal_PromptHide(playerid);

    return SendClientMessage(playerid, COLOR_GREY, ""RED_E"Server: "GREY_E"Animation stopped.");
}

CMD:stopanims(playerid) return cmd_stopanim(playerid);

stock StopAnimFor(playerid)
{
    if(GetPlayerSpecialAction(playerid) != SPECIAL_ACTION_NONE)
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);

    // A held pose has to be displaced before it can be cleared -- but only a
    // held pose. Playing an animation at somebody who is not in one costs
    // them the keypress that was going to open a car door.
    if(Anim_Running(playerid))
    {
        // A frozen pose is held by the client, and the wiki says it outright:
        // ClearAnimations does nothing against an animation applied with
        // freeze set -- which is how every /sit is applied.
        //
        // So it is displaced first. CARRY/crry_prtial is the one the forums
        // have used for this since 2010 because it cancels whatever else is
        // playing; the neutral stance that used to be here was applied with
        // loop 0 and time 0, which may never play at all, and the clear then
        // met the same frozen pose it always had.
        ApplyAnimation(playerid, "CARRY", "crry_prtial", 4.1, 0, 0, 0, 0, 0, 1);
        ApplyAnimation(playerid, "PED", "IDLE_stance", 4.0, 0, 0, 0, 0, 0, 1);
        ClearAnimations(playerid, 1);

        // And out of the positional lock the named animations set.
        new Float:x, Float:y, Float:z;

        GetPlayerPos(playerid, x, y, z);
        SetPlayerPos(playerid, x, y, z);

        // Down now, not in a third of a second. The box goes with it, and a
        // press that somehow did not take is one more press away -- which
        // costs nothing, where a retry loop cost a second of being shaken.
        DeletePVar(playerid, "AnimPlaying");
        DeletePVar(playerid, "UsingAnim");
        DeletePVar(playerid, "AnimTries");

        FoodDrop(playerid);
        return 1;
    }

    FoodDrop(playerid);

    DeletePVar(playerid, "AnimPlaying");
    DeletePVar(playerid, "UsingAnim");
    return 1;
}

CMD:anim(playerid, params[])
{
	if(pLogged[playerid] == false) return Error(playerid, "You must be registered to use this command!");
	if(IsPlayerInAnyVehicle(playerid)) return Error(playerid, "You can't do this inside a vehicle!");

	new animid, loop, freeze, ms;

	// Loop on unless he says otherwise: the index is the only argument anybody
	// passes, and /anim 1 was striking the pose and dropping it straight away.
	if(sscanf(params, "dD(1)D(0)D(0)", animid, loop, freeze, ms))
		return Usage(playerid, "/anim <index> <loop> <freeze> <time>");

	if(animid < 1 || animid > 1812) return Error(playerid, "The index runs from 1 to 1812!");
	if(ms < 0) ms = 0;

	return PlayVipAnim(playerid, animid, (ms > 0) ? (ms / 1000) : (0), loop, freeze);
}

#define VIP_SIGN_FACES      12

// Flat faces worth trying, smallest first. /vsmodel steps through them.
new gVipSignFace[VIP_SIGN_FACES] =
{
    19477, 19478, 19479, 19480, 19481, 19482,
    19483, 19484, 19485, 19486, 19487, 19488
};


CMD:vsmodel(playerid, params[])
{
    if(pAdmin[playerid] < 8)
        return Error(playerid, "You are not authorized to use this command!");

    new model;
    if(sscanf(params, "d", model))
    {
        // No number given: step to the next face in the list.
        new at = -1;
        for(new i = 0; i < VIP_SIGN_FACES; i++)
        {
            if(gVipSignFace[i] != gVipSignModel) continue;
            at = i;
            break;
        }
        model = gVipSignFace[(at + 1) % VIP_SIGN_FACES];
    }
    else if(model < 300 || model > 19999) return Error(playerid, "That is not an object model!");

    gVipSignModel = model;

    // Everything already standing takes the new face straight away.
    for(new i = 0; i < MAX_VIP_CREATIONS; i++)
    {
        if(!vcUsed[i]) continue;
        if(vcInfo[i][VC_Type] != VC_SIGN) continue;
        SpawnVipCreation(i);
    }

    new t[80];
    format(t, sizeof(t), "~g~SIGN MODEL ~w~%d", model);
    return GameTextForPlayer(playerid, t, 4000, 3);
}

// How wide the canvas is against its height. Wider canvas, narrower letters.
CMD:vsratio(playerid, params[])
{
    if(pAdmin[playerid] < 8)
        return Error(playerid, "You are not authorized to use this command!");

    new n;
    if(sscanf(params, "d", n) || n < 1 || n > 4)
        return Usage(playerid, "/vsratio <1-4>");

    gVipSignRatio = n;

    for(new i = 0; i < MAX_VIP_CREATIONS; i++)
    {
        if(!vcUsed[i]) continue;
        if(vcInfo[i][VC_Type] != VC_SIGN) continue;
        SpawnVipCreation(i);
    }

    new t[90];
    format(t, sizeof(t), "~g~SIGN SHAPE ~w~%d~n~~y~512x%d", n, VipSignH());
    return GameTextForPlayer(playerid, t, 4000, 3);
}

// Pushes the letters past what the fitting is willing to promise. Too far and
// they start running off the edge of the board, which is the point of trying it.
CMD:vsscale(playerid, params[])
{
    if(pAdmin[playerid] < 8)
        return Error(playerid, "You are not authorized to use this command!");

    new n;
    if(sscanf(params, "d", n) || n < 50 || n > 300)
        return Usage(playerid, "/vsscale <50-300>");

    gVipSignScale = n;

    for(new i = 0; i < MAX_VIP_CREATIONS; i++)
    {
        if(!vcUsed[i]) continue;
        if(vcInfo[i][VC_Type] != VC_SIGN) continue;
        SpawnVipCreation(i);
    }

    new t[90];
    format(t, sizeof(t), "~g~LETTERS ~w~%d%%%%", n);
    return GameTextForPlayer(playerid, t, 4000, 3);
}

CMD:animmenu(playerid)
{
	if(pLogged[playerid] == false) return Error(playerid, "You must be registered to use this command!");

	new list[1400], entry[64];
	for(new i = 0; i < sizeof(gBasicAnims); i++)
	{
		format(entry, sizeof(entry), "{FFFFFF}%s\n", gBasicAnims[i][BA_NAME]);
		strcat(list, entry);
	}

	ShowPlayerDialog(playerid, ANIMLIST_DIALOG, DIALOG_STYLE_LIST, ""ORANGE_E"server: "WHITE_E"Animations", list, "Play", "Close");
	return 1;
}



// Nothing is built inside Cops and Robbers. A sign, a label, a car or a
// pickup dropped into the middle of a round is cover, a roadblock or a
// distraction that nobody playing agreed to -- and it belongs to one man's
// VIP slot, so the round cannot clear it either.
stock VipNotInRound(playerid)
{
	if(InDM[playerid] != 13) return 1;

	Error(playerid, "Not inside Cops and Robbers. Leave the round first.");
	return 0;
}

stock VipCreationCheck(playerid)
{
	if(!VipNotInRound(playerid)) return 0;

	if(pLogged[playerid] == false)
	{
		Error(playerid, "You must be registered to use this command!");
		return 0;
	}
	if(pPremium[playerid] < 1)
	{
		ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX, ""ORANGE_E"server: "WHITE_E"VIP Command",
			"{FFFFFF}This command is for {00FFFF}Royal VIP {FFFFFF}or above.\n\n"GREY_E"To get VIP check: "LB_E""HOUSE_VIP_URL"", "OK", "");
		return 0;
	}
	return 1;
}

// Saves a row and remembers the id it was given.
stock SaveVipCreation(i)
{
	new vq[512];
	mysql_format(g_SQL_handle, vq, sizeof(vq),
		"INSERT INTO vip_creations (owner_reg,vc_type,slot,x,y,z,a,world,interior,vc_text,font,fsize,skin,anim,created) \
		VALUES (%d,%d,%d,%f,%f,%f,%f,%d,%d,'%e','%e',%d,%d,%d,UNIX_TIMESTAMP()) \
		ON DUPLICATE KEY UPDATE vc_id=vc_id",
		vcInfo[i][VC_Owner], vcInfo[i][VC_Type], vcInfo[i][VC_Slot],
		vcInfo[i][VC_X], vcInfo[i][VC_Y], vcInfo[i][VC_Z], vcInfo[i][VC_A],
		vcInfo[i][VC_World], vcInfo[i][VC_Interior],
		vcInfo[i][VC_Text], vcInfo[i][VC_Font], vcInfo[i][VC_Size],
		vcInfo[i][VC_Skin], vcInfo[i][VC_Anim]);

	// Blocking, because the id it hands back is needed right here: an insert
	// sent off to another thread leaves cache_insert_id reading an empty cache.
	mysql_query(g_SQL_handle, vq, true);
	vcInfo[i][VC_ID] = cache_insert_id();

	if(!vcInfo[i][VC_ID])
		printf("[VIP] creation %d (owner %d, type %d, slot %d) was not written!",
			i, vcInfo[i][VC_Owner], vcInfo[i][VC_Type], vcInfo[i][VC_Slot]);

	return vcInfo[i][VC_ID];
}

stock UpdateVipCreation(i)
{
	new vq[512];
	mysql_format(g_SQL_handle, vq, sizeof(vq),
		"UPDATE vip_creations SET x=%f,y=%f,z=%f,a=%f,world=%d,interior=%d,vc_text='%e',font='%e',fsize=%d,skin=%d,anim=%d WHERE vc_id=%d",
		vcInfo[i][VC_X], vcInfo[i][VC_Y], vcInfo[i][VC_Z], vcInfo[i][VC_A],
		vcInfo[i][VC_World], vcInfo[i][VC_Interior],
		vcInfo[i][VC_Text], vcInfo[i][VC_Font], vcInfo[i][VC_Size],
		vcInfo[i][VC_Skin], vcInfo[i][VC_Anim], vcInfo[i][VC_ID]);
	MySQL_updateQuery(vq);
	return 1;
}

// Common tail for all three: claim the row, build it, store it.
stock PlaceVipCreation(playerid, type, slot, text[], font[], fsize, skin, anim)
{
	new i = FindVipCreation(pRegID[playerid], type, slot), Float:pX, Float:pY, Float:pZ, Float:pA;
	new bool:isnew = false;

	GetPlayerPos(playerid, pX, pY, pZ);
	GetPlayerFacingAngle(playerid, pA);

	// Two metres ahead and at eye height, so it is seen rather than worn.
	if(type == VC_SIGN)
	{
		pX += 1.0 * floatsin(-pA, degrees);
		pY += 1.0 * floatcos(-pA, degrees);
		pZ += 0.5;
	}
	GetPlayerFacingAngle(playerid, pA);

	if(i == -1)
	{
		if(CountVipCreations(pRegID[playerid], type) >= GetVipSlotMax(pPremium[playerid]))
		{
			new lim[96];
			format(lim, sizeof(lim), "~r~You have used all %d slots~n~~w~free one with /avl", GetVipSlotMax(pPremium[playerid]));
			GameTextForPlayer(playerid, lim, 5000, 3);
			return 0;
		}

		i = GetFreeVipCreation();
		if(i == -1) return Error(playerid, "The server has no free creation slots left!");
		isnew = true;
	}

	vcInfo[i][VC_Owner] = pRegID[playerid];
	vcInfo[i][VC_Type] = type;
	vcInfo[i][VC_Slot] = slot;
	vcInfo[i][VC_X] = pX;
	vcInfo[i][VC_Y] = pY;
	vcInfo[i][VC_Z] = pZ;
	vcInfo[i][VC_A] = pA;
	vcInfo[i][VC_World] = GetPlayerVirtualWorld(playerid);
	vcInfo[i][VC_Interior] = GetPlayerInterior(playerid);
	format(vcInfo[i][VC_Text], 128, "%s", text);
	format(vcInfo[i][VC_Font], 24, "%s", font);
	vcInfo[i][VC_Size] = fsize;
	vcInfo[i][VC_Skin] = skin;
	vcInfo[i][VC_Anim] = anim;
	vcUsed[i] = 1;

	SpawnVipCreation(i);

	if(isnew)
	{
		new dq[180];
		format(dq, sizeof(dq), "DELETE FROM vip_creations WHERE owner_reg=%d AND vc_type=%d AND slot=%d",
			vcInfo[i][VC_Owner], type, slot);

		// Blocking, so it cannot arrive after the insert that follows it.
		mysql_query(g_SQL_handle, dq, false);

		// The id comes back from the insert itself now.
		SaveVipCreation(i);
	}
	else UpdateVipCreation(i);

	return 1;
}

// Which creation this object belongs to, or -1 when it is not one of ours.
stock VipCreationByObject(objectid)
{
	if(!objectid) return -1;

	for(new i = 0; i < MAX_VIP_CREATIONS; i++)
	{
		if(!vcUsed[i]) continue;
		if(vcInfo[i][VC_Type] != VC_SIGN) continue;
		if(vcInfo[i][VC_Object] == objectid) return i;
	}
	return -1;
}

// Returns 1 once it has handled the edit, so the generic handler stays out.
stock SaveEditedVipSign(playerid, v, objectid, response, Float:x, Float:y, Float:z, Float:rz)
{
	if(v < 0 || v >= MAX_VIP_CREATIONS) return 0;
	if(!vcUsed[v] || vcInfo[v][VC_Type] != VC_SIGN) return 0;
	if(vcInfo[v][VC_Object] != objectid) return 0;
	if(vcInfo[v][VC_Owner] != pRegID[playerid]) return 0;

	if(response == EDIT_RESPONSE_FINAL)
	{
		vcInfo[v][VC_X] = x;
		vcInfo[v][VC_Y] = y;
		vcInfo[v][VC_Z] = z;
		vcInfo[v][VC_A] = rz;

		SetDynamicObjectPos(objectid, x, y, z);
		SetDynamicObjectRot(objectid, 0.0, 0.0, rz);
		UpdateVipCreation(v);

		DeletePVar(playerid, "vcEditing");
		VipUsage(playerid, "Sign Saved");
	}
	else if(response == EDIT_RESPONSE_CANCEL)
	{
		SetDynamicObjectPos(objectid, vcInfo[v][VC_X], vcInfo[v][VC_Y], vcInfo[v][VC_Z]);
		SetDynamicObjectRot(objectid, 0.0, 0.0, vcInfo[v][VC_A]);
		DeletePVar(playerid, "vcEditing");
	}
	return 1;
}

CMD:cvl(playerid, params[])
{
	if(!VipCreationCheck(playerid)) return 1;

	new slot, text[128];
	if(sscanf(params, "ds[128]", slot, text))
		return VipUsage(playerid, "~y~~h~/cvl [SLOT] [TEXT]");

	if(slot < 1 || slot > GetVipSlotMax(pPremium[playerid]))
	{
		format(str, sizeof(str), "~r~Slot must be between 1 and %d", GetVipSlotMax(pPremium[playerid]));
		return VipUsage(playerid, str);
	}

	ParseColorTags(text, sizeof(text));
	if(!PlaceVipCreation(playerid, VC_LABEL, slot, text, "Arial", 24, 0, 0)) return 1;

	VipUsage(playerid, "Label Placed");
	return 1;
}

CMD:cvs(playerid, params[])
{
	if(!VipCreationCheck(playerid)) return 1;

	new slot, font[24], fsize, text[128];
	if(sscanf(params, "ds[24]ds[128]", slot, font, fsize, text))
		return VipUsage(playerid, "~y~~h~/cvs [SLOT] [FONT] [SIZE] [TEXT]");

	if(slot < 1 || slot > GetVipSlotMax(pPremium[playerid]))
	{
		format(str, sizeof(str), "~r~Slot must be between 1 and %d", GetVipSlotMax(pPremium[playerid]));
		return VipUsage(playerid, str);
	}
	if(fsize < 10 || fsize > 200) return Error(playerid, "Font size must be between 10 and 200!");

	ParseColorTags(text, sizeof(text));
	if(!PlaceVipCreation(playerid, VC_SIGN, slot, text, font, fsize, 0, 0)) return 1;

	new si = FindVipCreation(pRegID[playerid], VC_SIGN, slot);
	if(si != -1 && vcInfo[si][VC_Object])
	{
		// Kept one higher, so "no sign" and "the first sign" are not both zero.
		SetPVarInt(playerid, "vcEditing", si + 1);
		EditDynamicObject(playerid, vcInfo[si][VC_Object]);
	}

	VipUsage(playerid, "Sign Placed - move it, then save");
	return 1;
}

CMD:cva(playerid, params[])
{
	if(!VipCreationCheck(playerid)) return 1;

	new slot, name[128], skin, anim;
	if(sscanf(params, "ds[128]dd", slot, name, skin, anim))
		return VipUsage(playerid, "~y~~h~/cva [SLOT] [NAME] [SKIN ID] [ANIM ID]");

	if(slot < 1 || slot > GetVipSlotMax(pPremium[playerid]))
	{
		format(str, sizeof(str), "~r~Slot must be between 1 and %d", GetVipSlotMax(pPremium[playerid]));
		return VipUsage(playerid, str);
	}
	if(skin < 0 || skin > 311 || skin == 74) return Error(playerid, "Invalid skin ID! Use 0 - 311.");

	if(anim != 0)
	{
		new aq[96];
		format(aq, sizeof(aq), "SELECT anim_id FROM animations WHERE anim_id=%d", anim);
		mysql_query(g_SQL_handle, aq, true);
		if(cache_num_rows() == 0) return Error(playerid, "No animation carries that ID! Use 0 for none.");
	}

	ParseColorTags(name, sizeof(name));
	if(!PlaceVipCreation(playerid, VC_ACTOR, slot, name, "Arial", 24, skin, anim)) return 1;

	VipUsage(playerid, "Actor Placed");
	return 1;
}

CMD:vl(playerid) return ShowVipCreationList(playerid, VC_LABEL);
CMD:vs(playerid) return ShowVipCreationList(playerid, VC_SIGN);
CMD:va(playerid) return ShowVipCreationList(playerid, VC_ACTOR);
CMD:myvip(playerid) return ShowVipCreationList(playerid, -1);

// type of -1 lists everything, otherwise just that kind.
stock ShowVipCreationList(playerid, type)
{
	if(!VipCreationCheck(playerid)) return 1;

	new list[2400], entry[220], shown = 0, max = GetVipSlotMax(pPremium[playerid]);

	for(new i = 0; i < MAX_VIP_CREATIONS; i++)
	{
		if(!vcUsed[i]) continue;
		if(vcInfo[i][VC_Owner] != pRegID[playerid]) continue;
		if(type != -1 && vcInfo[i][VC_Type] != type) continue;
		if(shown >= 60) break;

		vcListMap[playerid][shown] = i;
		shown++;

		// The text keeps whatever colours the owner gave it.
		switch(vcInfo[i][VC_Type])
		{
			case VC_LABEL: format(entry, sizeof(entry), "{00FFFF}Label\t"WHITE_E"#%d\t%s\n", vcInfo[i][VC_Slot], vcInfo[i][VC_Text]);
			case VC_SIGN:  format(entry, sizeof(entry), "{FFD700}Sign\t"WHITE_E"#%d\t%s\n", vcInfo[i][VC_Slot], vcInfo[i][VC_Text]);
			case VC_ACTOR: format(entry, sizeof(entry), "{FF6A00}Actor\t"WHITE_E"#%d\t%s\n", vcInfo[i][VC_Slot], vcInfo[i][VC_Text]);
		}
		strcat(list, entry);
	}

	new kind[16];
	switch(type)
	{
		case VC_LABEL: kind = "Labels";
		case VC_SIGN: kind = "Signs";
		case VC_ACTOR: kind = "Actors";
		default: kind = "Creations";
	}

	if(shown == 0)
	{
		new empty[64];
		switch(type)
		{
			case VC_LABEL: empty = "Vip Labels Empty";
			case VC_SIGN: empty = "Vip Signs Empty";
			case VC_ACTOR: empty = "Vip Actors Empty";
			default: empty = "Nothing Placed Yet";
		}
		VipUsage(playerid, empty);
		return 1;
	}

	format(entry, sizeof(entry), ""ORANGE_E"server: "WHITE_E"Your VIP %s "GREY_E"(%d/%d)", kind, shown, max);
	ShowPlayerDialog(playerid, VIPLIST_DIALOG, DIALOG_STYLE_TABLIST, entry, list, "Select", "Close");
	return 1;
}
