// -----------------------------------------------------------------------------
//                      objects and text stuck to a vehicle
// -----------------------------------------------------------------------------
// /vo hangs ready-made pieces on the car -- lights, signs, a few extras.
// /vt writes on it, and hangs any model the player names.
//
// Both only work on a vehicle the player owns and has out with /lcar, because
// an attachment has to belong to a row that survives the drive home.
//
// Editing is done off the car. SA-MP cannot drag an object that is attached to
// something, so the piece is set loose beside the vehicle, moved with the usual
// controls, and the offset worked back out from where it was dropped. That is
// what Attach_OffsetFrom does, and it is the only awkward part of the file.
//
// This file carries no macro that pastes a raw high byte into a literal --
// see the header of base_vehicle.pwn for why that matters here.

#define VO_LIST             31040   // the four categories
#define VO_ITEMS            31041   // what is in one of them
#define VT_MENU             31042   // text slots and object slots
#define VT_TEXT_PICK        31043   // which text slot
#define VT_TEXT_INPUT       31044   // what it says
#define VT_OBJ_PICK         31045   // which object slot
#define VT_OBJ_INPUT        31046   // which model
#define VA_MINE             31047   // everything on this car
#define VT_SLOT_WHAT        31048   // edit or delete a filled text slot
#define VO_SLOTS            31049   // the six object slots
#define VO_SLOT_WHAT        31050   // edit or delete a filled one

#define VA_MAX_TEXT         8
#define VA_MAX_OBJ          6
#define VA_MAX_VO           6
#define VA_TEXT_MODEL       19482   // a flat plane the text is painted onto

// kinds
#define VA_KIND_VO          0
#define VA_KIND_TEXT        1
#define VA_KIND_OBJ         2

enum e_vattach
{
    vaID,
    vaPV,
    vaKind,
    vaSlot,
    vaModel,
    Float:vaOX, Float:vaOY, Float:vaOZ,
    Float:vaRX, Float:vaRY, Float:vaRZ,
    vaText[64],
    vaFont[24],
    vaSize,
    vaObject            // the streamer object, while the car is out
};

#define VA_MAX_ROWS         (VA_MAX_TEXT + VA_MAX_OBJ + VA_MAX_VO)

new vaInfo[MAX_PLAYERS][VA_MAX_ROWS][e_vattach];
new vaCount[MAX_PLAYERS];

new pVAEditing[MAX_PLAYERS];

// Where the car stood when the placing began, and the timer holding it there.
new Float:pVAHoldX[MAX_PLAYERS], Float:pVAHoldY[MAX_PLAYERS], Float:pVAHoldZ[MAX_PLAYERS];
new Float:pVAHoldA[MAX_PLAYERS];
new pVAHoldTimer[MAX_PLAYERS];

forward VA_HoldCar(playerid);
public VA_HoldCar(playerid)
{
    new veh = pCarVeh[playerid];

    if(!pVAEditing[playerid] || veh == 0)
    {
        if(pVAHoldTimer[playerid])
        {
            KillTimer(pVAHoldTimer[playerid]);
            pVAHoldTimer[playerid] = 0;
        }
        return 1;
    }

    SetVehicleVelocity(veh, 0.0, 0.0, 0.0);
    SetVehiclePos(veh, pVAHoldX[playerid], pVAHoldY[playerid], pVAHoldZ[playerid]);
    SetVehicleZAngle(veh, pVAHoldA[playerid]);
    return 1;
}

stock VA_HoldStart(playerid, veh)
{
    GetVehiclePos(veh, pVAHoldX[playerid], pVAHoldY[playerid], pVAHoldZ[playerid]);
    GetVehicleZAngle(veh, pVAHoldA[playerid]);

    if(pVAHoldTimer[playerid]) KillTimer(pVAHoldTimer[playerid]);
    pVAHoldTimer[playerid] = SetTimerEx("VA_HoldCar", 150, true, "i", playerid);
    return 1;
}

stock VA_HoldStop(playerid)
{
    if(!pVAHoldTimer[playerid]) return 0;

    KillTimer(pVAHoldTimer[playerid]);
    pVAHoldTimer[playerid] = 0;

    new veh = pCarVeh[playerid];
    if(veh != 0) SetVehicleVelocity(veh, 0.0, 0.0, 0.0);
    return 1;
}        // index being dragged, plus one
new pVACat[MAX_PLAYERS];            // category being browsed
new pVASlot[MAX_PLAYERS];           // slot being filled
new pVAFont[MAX_PLAYERS][24];       // font being chosen, while it is chosen
new pVASize[MAX_PLAYERS];           // and its size

stock VAErr(playerid, const message[])
{
    new e[160];
    format(e, sizeof(e), ""RED_E"ERROR: "GREY3_E"%s", message);
    return SendClientMessage(playerid, COLOR_GREY3, e);
}

// -----------------------------------------------------------------------------
//                              the ready-made pieces
// -----------------------------------------------------------------------------
// Four short lists. Long ones turn into a catalogue nobody reads, and every
// extra model is another thing to load on every car that drives past.

enum e_vopiece { voModel, voName[24] }

// The four real taxi signs, which is all there are: each is the same board in
// a different pair of colours.
static const voTaxi[][e_vopiece] = {
    {19308, "Taxi White/Black"},  {19309, "Taxi Black/White"},
    {19310, "Taxi Yellow/Black"}, {19311, "Taxi Black/Yellow"}
};

static const voSiren[][e_vopiece] = {
    {19620, "Custom Sirene Light"}, {19419, "Light Siren"},
    {19420, "No Light Siren"},      {18646, "Police Light"},
    {18647, "Red Neon Tube"}
};

static const voFire[][e_vopiece] = {
    {18688, "Flame small"}, {18689, "Flame"},  {18690, "Flame big"}
};

static const voExtras[][e_vopiece] = {
    {1580, "Drug Package"}, {2040, "Ammo Box"}, {19080, "Laser"},
    {11245, "US Flag"},     {19306, "Race Flag"}
};

stock VO_CatCount(cat)
{
    switch(cat)
    {
        case 0: return sizeof(voTaxi);
        case 1: return sizeof(voSiren);
        case 2: return sizeof(voFire);
        case 3: return sizeof(voExtras);
    }
    return 0;
}

stock VO_CatModel(cat, i)
{
    switch(cat)
    {
        case 0: return voTaxi[i][voModel];
        case 1: return voSiren[i][voModel];
        case 2: return voFire[i][voModel];
        case 3: return voExtras[i][voModel];
    }
    return 0;
}

stock VO_CatName(cat, i, out[], size)
{
    switch(cat)
    {
        case 0: return format(out, size, "%s", voTaxi[i][voName]);
        case 1: return format(out, size, "%s", voSiren[i][voName]);
        case 2: return format(out, size, "%s", voFire[i][voName]);
        case 3: return format(out, size, "%s", voExtras[i][voName]);
    }
    return format(out, size, "?");
}

// -----------------------------------------------------------------------------
//                          which car is being worked on
// -----------------------------------------------------------------------------
// Driver of the car /lcar brought out, and it has to be one of theirs.
stock VA_CarOf(playerid)
{
    if(GetPlayerState(playerid) != PLAYER_STATE_DRIVER) return 0;
    if(pCarVeh[playerid] == 0) return 0;
    if(GetPlayerVehicleID(playerid) != pCarVeh[playerid]) return 0;
    return pCarLoaded[playerid];
}

stock VA_Ready(playerid)
{
    if(pPremium[playerid] < 1)
    {
        ShowPlayerDialog(playerid, NO_DIALOG, DIALOG_STYLE_MSGBOX,
            ""ORANGE_E"server: "WHITE_E"VIP Command",
            "{FFFFFF}This command is for {00FFFF}Royal VIP {FFFFFF}or above.\n\n"GREY_E"To get VIP check: "LB_E""HOUSE_VIP_URL"",
            "OK", "");
        return 0;
    }

    if(VA_CarOf(playerid) < 1)
    {
        GameTextForPlayer(playerid, "~y~DRIVE ONE OF YOUR OWN~n~~w~use /lcar first", 5000, 3);
        return 0;
    }
    return 1;
}

// -----------------------------------------------------------------------------
//                          building and taking down
// -----------------------------------------------------------------------------
stock VA_Destroy(playerid, i)
{
    if(vaInfo[playerid][i][vaObject] == 0) return 0;
    DestroyDynamicObject(vaInfo[playerid][i][vaObject]);
    vaInfo[playerid][i][vaObject] = 0;
    return 1;
}

stock VA_Spawn(playerid, i)
{
    new veh = pCarVeh[playerid];

    VA_Destroy(playerid, i);
    if(veh == 0) return 0;

    new Float:x, Float:y, Float:z;
    GetVehiclePos(veh, x, y, z);

    vaInfo[playerid][i][vaObject] = CreateDynamicObject(vaInfo[playerid][i][vaModel], x, y, z, 0.0, 0.0, 0.0,
        GetPlayerVirtualWorld(playerid), GetPlayerInterior(playerid));

    if(vaInfo[playerid][i][vaKind] == VA_KIND_TEXT && !isnull(vaInfo[playerid][i][vaText]))
    {
        SetDynamicObjectMaterialText(vaInfo[playerid][i][vaObject], 0, vaInfo[playerid][i][vaText],
            OBJECT_MATERIAL_SIZE_256x128, vaInfo[playerid][i][vaFont], vaInfo[playerid][i][vaSize], 1,
            0xFFFFFFFF, 0x00000000, OBJECT_MATERIAL_TEXT_ALIGN_CENTER);
    }

    AttachDynamicObjectToVehicle(vaInfo[playerid][i][vaObject], veh,
        vaInfo[playerid][i][vaOX], vaInfo[playerid][i][vaOY], vaInfo[playerid][i][vaOZ],
        vaInfo[playerid][i][vaRX], vaInfo[playerid][i][vaRY], vaInfo[playerid][i][vaRZ]);
    return 1;
}

stock VA_SpawnAll(playerid)
{
    for(new i = 0; i < vaCount[playerid]; i++) VA_Spawn(playerid, i);
    return 1;
}

stock VA_DestroyAll(playerid)
{
    for(new i = 0; i < vaCount[playerid]; i++) VA_Destroy(playerid, i);
    return 1;
}

stock VA_Load(playerid, pvid)
{
    new q[220];

    VA_DestroyAll(playerid);
    vaCount[playerid] = 0;

    if(pvid < 1) return 0;

    format(q, sizeof(q), "SELECT * FROM vehicle_attach WHERE pv_id=%d ORDER BY va_id ASC LIMIT %d",
        pvid, VA_MAX_ROWS);
    mysql_query(g_SQL_handle, q, true);

    new rows = cache_num_rows();

    for(new i = 0; i < rows; i++)
    {
        vaInfo[playerid][i][vaID]    = cache_get_field_content_int(i, "va_id");
        vaInfo[playerid][i][vaPV]    = cache_get_field_content_int(i, "pv_id");
        vaInfo[playerid][i][vaKind]  = cache_get_field_content_int(i, "kind");
        vaInfo[playerid][i][vaSlot]  = cache_get_field_content_int(i, "slot");
        vaInfo[playerid][i][vaModel] = cache_get_field_content_int(i, "model");
        vaInfo[playerid][i][vaOX]    = cache_get_field_content_float(i, "ox");
        vaInfo[playerid][i][vaOY]    = cache_get_field_content_float(i, "oy");
        vaInfo[playerid][i][vaOZ]    = cache_get_field_content_float(i, "oz");
        vaInfo[playerid][i][vaRX]    = cache_get_field_content_float(i, "rx");
        vaInfo[playerid][i][vaRY]    = cache_get_field_content_float(i, "ry");
        vaInfo[playerid][i][vaRZ]    = cache_get_field_content_float(i, "rz");
        vaInfo[playerid][i][vaSize]  = cache_get_field_content_int(i, "fsize");
        cache_get_field_content(i, "va_font", vaInfo[playerid][i][vaFont], g_SQL_handle, 24);
        vaInfo[playerid][i][vaObject] = 0;
        cache_get_field_content(i, "va_text", vaInfo[playerid][i][vaText], g_SQL_handle, 64);
    }

    vaCount[playerid] = rows;
    return VA_SpawnAll(playerid);
}

stock VA_Save(playerid, i)
{
    new q[420];

    if(vaInfo[playerid][i][vaID] > 0)
    {
        mysql_format(g_SQL_handle, q, sizeof(q),
            "UPDATE vehicle_attach SET model=%d,ox=%f,oy=%f,oz=%f,rx=%f,ry=%f,rz=%f,va_text='%e',fsize=%d,va_font='%e' WHERE va_id=%d",
            vaInfo[playerid][i][vaModel],
            vaInfo[playerid][i][vaOX], vaInfo[playerid][i][vaOY], vaInfo[playerid][i][vaOZ],
            vaInfo[playerid][i][vaRX], vaInfo[playerid][i][vaRY], vaInfo[playerid][i][vaRZ],
            vaInfo[playerid][i][vaText], vaInfo[playerid][i][vaSize], vaInfo[playerid][i][vaFont], vaInfo[playerid][i][vaID]);
        return MySQL_updateQuery(q);
    }

    mysql_format(g_SQL_handle, q, sizeof(q),
        "INSERT INTO vehicle_attach (pv_id,reg_id,kind,slot,model,ox,oy,oz,rx,ry,rz,va_text,fsize,va_font) \
         VALUES (%d,%d,%d,%d,%d,%f,%f,%f,%f,%f,%f,'%e',%d,'%e')",
        vaInfo[playerid][i][vaPV], pRegID[playerid],
        vaInfo[playerid][i][vaKind], vaInfo[playerid][i][vaSlot], vaInfo[playerid][i][vaModel],
        vaInfo[playerid][i][vaOX], vaInfo[playerid][i][vaOY], vaInfo[playerid][i][vaOZ],
        vaInfo[playerid][i][vaRX], vaInfo[playerid][i][vaRY], vaInfo[playerid][i][vaRZ],
        vaInfo[playerid][i][vaText], vaInfo[playerid][i][vaSize], vaInfo[playerid][i][vaFont]);

    // Blocking, because the id it gives back is needed here: sent to the
    // worker thread instead, cache_insert_id has nothing to read.
    mysql_query(g_SQL_handle, q, true);
    vaInfo[playerid][i][vaID] = cache_insert_id();

    if(!vaInfo[playerid][i][vaID])
        printf("[VATTACH] %s slot %d was not written!", pName[playerid], vaInfo[playerid][i][vaSlot]);

    return 1;
}

stock VA_Remove(playerid, i)
{
    new q[120];

    if(i < 0 || i >= vaCount[playerid]) return 0;

    VA_Destroy(playerid, i);

    if(vaInfo[playerid][i][vaID] > 0)
    {
        format(q, sizeof(q), "DELETE FROM vehicle_attach WHERE va_id=%d", vaInfo[playerid][i][vaID]);
        MySQL_updateQuery(q);
    }

    // Close the gap so the list stays a list.
    for(new k = i; k < vaCount[playerid] - 1; k++) vaInfo[playerid][k] = vaInfo[playerid][k + 1];
    vaCount[playerid]--;
    return 1;
}

// -----------------------------------------------------------------------------
//                          from world position to offset
// -----------------------------------------------------------------------------
// The car is turned by its own angle, so the difference between the two
// positions has to be turned back the other way before it means anything as an
// offset. Only the flat angle matters; a car standing on its roof is not worth
// the trigonometry.
stock Attach_OffsetFrom(veh, Float:wx, Float:wy, Float:wz, &Float:ox, &Float:oy, &Float:oz)
{
    new Float:vx, Float:vy, Float:vz, Float:va;

    GetVehiclePos(veh, vx, vy, vz);
    GetVehicleZAngle(veh, va);

    new Float:dx = wx - vx, Float:dy = wy - vy;
    new Float:rad = -va * 3.14159265 / 180.0;

    ox = (dx * floatcos(rad, radian)) - (dy * floatsin(rad, radian));
    oy = (dx * floatsin(rad, radian)) + (dy * floatcos(rad, radian));
    oz = wz - vz;
    return 1;
}

// Sets a piece loose beside the car and hands it to the player to drag.
stock VA_Edit(playerid, i)
{
    new veh = pCarVeh[playerid];

    if(veh == 0 || vaInfo[playerid][i][vaObject] == 0) return 0;

    new Float:vx, Float:vy, Float:vz;
    GetVehiclePos(veh, vx, vy, vz);

    // Loose, and roughly where it already sits, so the drag starts from there.
    AttachDynamicObjectToVehicle(vaInfo[playerid][i][vaObject], INVALID_VEHICLE_ID, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
    SetDynamicObjectPos(vaInfo[playerid][i][vaObject],
        vx + vaInfo[playerid][i][vaOX], vy + vaInfo[playerid][i][vaOY], vz + vaInfo[playerid][i][vaOZ]);

    pVAEditing[playerid] = i + 1;

    // Held still until the piece is placed. The editor moves the camera on its
    // own, so nothing is lost by locking the wheels.
    TogglePlayerControllable(playerid, false);
    SetVehicleVelocity(veh, 0.0, 0.0, 0.0);
    VA_HoldStart(playerid, veh);

    EditDynamicObject(playerid, vaInfo[playerid][i][vaObject]);

    GameTextForPlayer(playerid, "~w~MOVE IT~n~~g~then save", 4000, 3);
    return 1;
}

// Called from OnPlayerEditDynamicObject. Returns 1 when it was one of ours.
stock VA_OnEdit(playerid, objectid, response, Float:x, Float:y, Float:z, Float:rx, Float:ry, Float:rz)
{
    new i = pVAEditing[playerid] - 1;

    if(i < 0 || i >= vaCount[playerid]) return 0;
    if(vaInfo[playerid][i][vaObject] != objectid) return 0;

    if(response == EDIT_RESPONSE_CANCEL)
    {
        pVAEditing[playerid] = 0;
        VA_HoldStop(playerid);
        VA_HoldStop(playerid);
    TogglePlayerControllable(playerid, true);
        VA_Spawn(playerid, i);
        return 1;
    }

    if(response != EDIT_RESPONSE_FINAL) return 1;

    new veh = pCarVeh[playerid];
    if(veh == 0)
    {
        pVAEditing[playerid] = 0;
        return 1;
    }

    new Float:ox, Float:oy, Float:oz, Float:va;
    Attach_OffsetFrom(veh, x, y, z, ox, oy, oz);
    GetVehicleZAngle(veh, va);

    vaInfo[playerid][i][vaOX] = ox;
    vaInfo[playerid][i][vaOY] = oy;
    vaInfo[playerid][i][vaOZ] = oz;
    vaInfo[playerid][i][vaRX] = rx;
    vaInfo[playerid][i][vaRY] = ry;
    vaInfo[playerid][i][vaRZ] = rz - va;

    pVAEditing[playerid] = 0;
    TogglePlayerControllable(playerid, true);

    VA_Spawn(playerid, i);
    VA_Save(playerid, i);

    GameTextForPlayer(playerid, "~g~SAVED TO THE CAR", 3000, 3);
    return 1;
}

// -----------------------------------------------------------------------------
//                          adding a new piece
// -----------------------------------------------------------------------------
// Which row sits in a given slot of a given kind, or -1.
stock VA_FindSlot(playerid, kind, slot)
{
    for(new i = 0; i < vaCount[playerid]; i++)
    {
        if(vaInfo[playerid][i][vaKind] != kind) continue;
        if(vaInfo[playerid][i][vaSlot] != slot) continue;
        return i;
    }
    return -1;
}

stock VA_CountOfKind(playerid, kind)
{
    new n = 0;
    for(new i = 0; i < vaCount[playerid]; i++) if(vaInfo[playerid][i][vaKind] == kind) n++;
    return n;
}

stock VA_Add(playerid, kind, model, const text[], fsize)
    return VA_AddAt(playerid, kind, model, text, fsize, "Arial", -1);

stock VA_AddAt(playerid, kind, model, const text[], fsize, const font[], slot)
{
    new pvid = VA_CarOf(playerid), i = vaCount[playerid];

    if(pvid < 1) return -1;
    if(i >= VA_MAX_ROWS) return -1;

    vaInfo[playerid][i][vaID]    = 0;
    vaInfo[playerid][i][vaPV]    = pvid;
    vaInfo[playerid][i][vaKind]  = kind;
    vaInfo[playerid][i][vaSlot]  = (slot == -1) ? VA_CountOfKind(playerid, kind) : slot;
    format(vaInfo[playerid][i][vaFont], 24, "%s", font);
    vaInfo[playerid][i][vaModel] = model;
    vaInfo[playerid][i][vaSize]  = fsize;
    vaInfo[playerid][i][vaObject] = 0;

    // Above the roof to begin with, where it can be seen and grabbed.
    vaInfo[playerid][i][vaOX] = 0.0;
    vaInfo[playerid][i][vaOY] = 0.0;
    vaInfo[playerid][i][vaOZ] = 1.2;
    vaInfo[playerid][i][vaRX] = 0.0;
    vaInfo[playerid][i][vaRY] = 0.0;
    vaInfo[playerid][i][vaRZ] = 0.0;

    format(vaInfo[playerid][i][vaText], 64, "%s", text);

    vaCount[playerid] = i + 1;

    VA_Spawn(playerid, i);
    VA_Save(playerid, i);
    return i;
}

// -----------------------------------------------------------------------------
//                                  commands
// -----------------------------------------------------------------------------
CMD:vo(playerid)
{
    if(!VA_Ready(playerid)) return 1;

    new s[600], row[90], nm[24];

    for(new n = 0; n < VA_MAX_VO; n++)
    {
        new i = VA_FindSlot(playerid, VA_KIND_VO, n);

        if(i == -1) format(row, sizeof(row), ""LG_E"Slot %d\t"GREY_E"empty\n", n + 1);
        else
        {
            VO_NameOfModel(vaInfo[playerid][i][vaModel], nm, sizeof(nm));
            format(row, sizeof(row), ""LG_E"Slot %d\t"WHITE_E"%s\n", n + 1, nm);
        }
        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, VO_SLOTS, DIALOG_STYLE_TABLIST,
        ""ORANGE_E"server: "WHITE_E"Vehicle Objects", s, "Select", "Cancel");
}

// The name a model was listed under, so a filled slot says what is in it.
stock VO_NameOfModel(model, out[], size)
{
    for(new c = 0; c < 4; c++)
    {
        for(new i = 0; i < VO_CatCount(c); i++)
        {
            if(VO_CatModel(c, i) != model) continue;
            return VO_CatName(c, i, out, size);
        }
    }
    return format(out, size, "Object %d", model);
}

// Eight numbered slots. A slot already written in shows what it says, so the
// list doubles as the list of what is on the car.
CMD:vtext(playerid)
{
    if(!VA_Ready(playerid)) return 1;

    new s[700], row[90];

    for(new n = 0; n < VA_MAX_TEXT; n++)
    {
        new found = -1;
        for(new i = 0; i < vaCount[playerid]; i++)
        {
            if(vaInfo[playerid][i][vaKind] != VA_KIND_TEXT) continue;
            if(vaInfo[playerid][i][vaSlot] != n) continue;
            found = i;
            break;
        }

        if(found == -1) format(row, sizeof(row), ""LG_E"Slot %d\t"GREY_E"empty\n", n + 1);
        else format(row, sizeof(row), ""LG_E"Slot %d\t"WHITE_E"%s\n", n + 1, vaInfo[playerid][found][vaText]);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, VT_TEXT_PICK, DIALOG_STYLE_TABLIST,
        ""ORANGE_E"server: "WHITE_E"Vehicle Text", s, "Select", "Cancel");
}

// Strips a vehicle back to bare metal: objects, writing, and the rows behind
// them. For clearing out what earlier versions left stuck to it.
CMD:voclear(playerid, params[])
{
    new confirm[8];
    if(sscanf(params, "s[8]", confirm) || strcmp(confirm, "yes", true))
        return Usage(playerid, "/voclear yes  -  takes everything off this vehicle");

    new pvid = VA_CarOf(playerid);
    if(pvid < 1) return Error(playerid, "Get into one of your own vehicles first!");

    // Off the car now...
    for(new i = vaCount[playerid] - 1; i >= 0; i--)
    {
        if(vaInfo[playerid][i][vaPV] != pvid) continue;
        VA_Destroy(playerid, i);
    }
    vaCount[playerid] = 0;

    // ...and out of the table, by the vehicle rather than by row id, so rows
    // that never got an id of their own go too.
    new q[140];
    format(q, sizeof(q), "DELETE FROM vehicle_attach WHERE pv_id=%d", pvid);
    MySQL_updateQuery(q);

    return GameTextForPlayer(playerid, "~g~VEHICLE STRIPPED", 4000, 3);
}

CMD:vobj(playerid)
{
    if(!VA_Ready(playerid)) return 1;

    if(VA_CountOfKind(playerid, VA_KIND_OBJ) >= VA_MAX_OBJ)
        return GameTextForPlayer(playerid, "~y~ALL SIX OBJECT SLOTS ARE FULL", 4000, 3);

    return ShowPlayerDialog(playerid, VT_OBJ_INPUT, DIALOG_STYLE_INPUT,
        ""ORANGE_E"server: "WHITE_E"Vehicle Object",
        ""WHITE_E"Which object model?\n\n"GREY_E"A number between 300 and 19999.", "Add", "Cancel");
}

CMD:vlist(playerid) return VA_ShowMine(playerid);

stock VA_ShowMine(playerid)
{
    if(!VA_Ready(playerid)) return 1;

    if(vaCount[playerid] == 0)
        return GameTextForPlayer(playerid, "~y~NOTHING ON THIS CAR YET", 4000, 3);

    new s[900], row[120];

    for(new i = 0; i < vaCount[playerid]; i++)
    {
        if(vaInfo[playerid][i][vaKind] == VA_KIND_TEXT)
            format(row, sizeof(row), ""WHITE_E"%d. "GREY_E"text  "WHITE_E"%s\n", i + 1, vaInfo[playerid][i][vaText]);
        else
            format(row, sizeof(row), ""WHITE_E"%d. "GREY_E"object  "WHITE_E"%d\n", i + 1, vaInfo[playerid][i][vaModel]);

        strcat(s, row);
    }

    return ShowPlayerDialog(playerid, VA_MINE, DIALOG_STYLE_LIST,
        ""ORANGE_E"server: "WHITE_E"On This Car", s, "Move", "Close");
}

// -----------------------------------------------------------------------------
//                                  dialogs
// -----------------------------------------------------------------------------
stock VA_OnDialog(playerid, dialogid, response, listitem, inputtext[])
{
    if(dialogid == VO_SLOTS)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= VA_MAX_VO) return 1;

        pVASlot[playerid] = listitem;

        if(VA_FindSlot(playerid, VA_KIND_VO, listitem) != -1)
            return ShowPlayerDialog(playerid, VO_SLOT_WHAT, DIALOG_STYLE_LIST,
                ""ORANGE_E"server: "WHITE_E"Vehicle Objects",
                ""WHITE_E"Edit\n"RED_E"Delete", "Select", "Back");

        new s[200];
        strcat(s, ""WHITE_E"Taxi sign\n");
        strcat(s, ""WHITE_E"Siren\n");
        strcat(s, ""WHITE_E"Fire\n");
        strcat(s, ""WHITE_E"Extras");

        return ShowPlayerDialog(playerid, VO_LIST, DIALOG_STYLE_LIST,
            ""ORANGE_E"server: "WHITE_E"Vehicle Objects", s, "Select", "Back");
    }

    if(dialogid == VO_SLOT_WHAT)
    {
        if(!response) return cmd_vo(playerid);

        new i = VA_FindSlot(playerid, VA_KIND_VO, pVASlot[playerid]);
        if(i == -1) return cmd_vo(playerid);

        if(listitem == 0) return VA_Edit(playerid, i);

        VA_Remove(playerid, i);
        GameTextForPlayer(playerid, "~r~SLOT CLEARED", 3000, 3);
        return 1;
    }

    if(dialogid == VO_LIST)
    {
        if(!response) return cmd_vo(playerid);
        if(listitem < 0 || listitem > 3) return 1;

        pVACat[playerid] = listitem;

        new s[400], row[64], nm[24];
        for(new i = 0; i < VO_CatCount(listitem); i++)
        {
            VO_CatName(listitem, i, nm, sizeof(nm));
            format(row, sizeof(row), ""WHITE_E"%s\n", nm);
            strcat(s, row);
        }

        return ShowPlayerDialog(playerid, VO_ITEMS, DIALOG_STYLE_LIST,
            ""ORANGE_E"server: "WHITE_E"Vehicle Objects", s, "Add", "Back");
    }

    if(dialogid == VO_ITEMS)
    {
        if(!response) return cmd_vo(playerid);
        if(listitem < 0 || listitem >= VO_CatCount(pVACat[playerid])) return 1;

        new i = VA_AddAt(playerid, VA_KIND_VO, VO_CatModel(pVACat[playerid], listitem), "", 40,
            "Arial", pVASlot[playerid]);

        if(i == -1) return GameTextForPlayer(playerid, "~y~NO ROOM LEFT FOR MORE PIECES", 4000, 3);

        return VA_Edit(playerid, i);
    }

    if(dialogid == VT_TEXT_PICK)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= VA_MAX_TEXT) return 1;

        pVASlot[playerid] = listitem;

        // Something already written there is moved or thrown away, not written
        // over by accident.
        if(VA_FindSlot(playerid, VA_KIND_TEXT, listitem) != -1)
            return ShowPlayerDialog(playerid, VT_SLOT_WHAT, DIALOG_STYLE_LIST,
                ""ORANGE_E"server: "WHITE_E"Vehicle Text",
                ""WHITE_E"Edit\n"RED_E"Delete", "Select", "Back");

        return ShowPlayerDialog(playerid, VT_MENU, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Vehicle Text",
            ""WHITE_E"Choose a font style"GREY_E" (For example: Arial)", "OK", "Cancel");
    }

    if(dialogid == VT_SLOT_WHAT)
    {
        if(!response) return cmd_vtext(playerid);

        new i = VA_FindSlot(playerid, VA_KIND_TEXT, pVASlot[playerid]);
        if(i == -1) return cmd_vtext(playerid);

        // Edit picks the piece up and lets it be put somewhere else. Changing
        // the words is a matter of clearing the slot and writing it again.
        if(listitem == 0) return VA_Edit(playerid, i);

        VA_Remove(playerid, i);
        GameTextForPlayer(playerid, "~r~SLOT CLEARED", 3000, 3);
        return 1;
    }

    if(dialogid == VT_MENU)
    {
        if(!response) return cmd_vtext(playerid);
        if(strlen(inputtext) < 2 || strlen(inputtext) > 20)
            return VAErr(playerid, "That is not a font name!");

        format(pVAFont[playerid], 24, "%s", inputtext);

        return ShowPlayerDialog(playerid, VT_OBJ_PICK, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Vehicle Text",
            ""WHITE_E"Choose a size between 12 and 64"GREY_E" (For example: 42)", "OK", "Cancel");
    }

    if(dialogid == VT_OBJ_PICK)
    {
        if(!response) return cmd_vtext(playerid);

        new size = strval(inputtext);
        if(size < 12 || size > 64) return VAErr(playerid, "Between twelve and sixty-four!");

        pVASize[playerid] = size;

        return ShowPlayerDialog(playerid, VT_TEXT_INPUT, DIALOG_STYLE_INPUT,
            ""ORANGE_E"server: "WHITE_E"Vehicle Text",
            ""WHITE_E"What should it say?\n\n"GREY_E"Colours work here: "WHITE_E"<red>Fast "GREY_E"or "WHITE_E"<#0000ff>Blue",
            "Add", "Cancel");
    }

    if(dialogid == VT_TEXT_INPUT)
    {
        if(!response) return cmd_vtext(playerid);
        if(strlen(inputtext) < 1 || strlen(inputtext) > 40)
            return VAErr(playerid, "Between one and forty letters!");

        new words[64];
        format(words, sizeof(words), "%s", inputtext);
        ParseColorTags(words, sizeof(words));

        // Writing over a slot replaces what was there.
        for(new k = 0; k < vaCount[playerid]; k++)
        {
            if(vaInfo[playerid][k][vaKind] != VA_KIND_TEXT) continue;
            if(vaInfo[playerid][k][vaSlot] != pVASlot[playerid]) continue;
            VA_Remove(playerid, k);
            break;
        }

        new i = VA_AddAt(playerid, VA_KIND_TEXT, VA_TEXT_MODEL, words,
            pVASize[playerid], pVAFont[playerid], pVASlot[playerid]);

        if(i == -1) return GameTextForPlayer(playerid, "~y~NO ROOM LEFT", 4000, 3);

        return VA_Edit(playerid, i);
    }

    if(dialogid == VT_OBJ_INPUT)
    {
        if(!response) return 1;

        new model = strval(inputtext);
        if(model < 300 || model > 19999) return VAErr(playerid, "That is not an object model!");

        new i = VA_Add(playerid, VA_KIND_OBJ, model, "", 40);
        if(i == -1) return GameTextForPlayer(playerid, "~y~NO ROOM LEFT", 4000, 3);

        return VA_Edit(playerid, i);
    }

    if(dialogid == VA_MINE)
    {
        if(!response) return 1;
        if(listitem < 0 || listitem >= vaCount[playerid]) return 1;

        pVASlot[playerid] = listitem;

        return ShowPlayerDialog(playerid, VA_MINE + 1, DIALOG_STYLE_LIST,
            ""ORANGE_E"server: "WHITE_E"On This Car",
            ""WHITE_E"Move it\n"RED_E"Take it off", "Select", "Back");
    }

    if(dialogid == VA_MINE + 1)
    {
        if(!response) return VA_ShowMine(playerid);

        new i = pVASlot[playerid];
        if(i < 0 || i >= vaCount[playerid]) return 1;

        if(listitem == 0) return VA_Edit(playerid, i);

        VA_Remove(playerid, i);
        GameTextForPlayer(playerid, "~r~TAKEN OFF", 3000, 3);
        return 1;
    }

    return 0;
}

stock VA_OnConnect(playerid)
{
    vaCount[playerid] = 0;
    pVAEditing[playerid] = 0;
    return 1;
}
