/*
    Arma 3 Classname Exporter
    -------------------------

    Exports all usable classnames from loaded mods including:

    - Weapons
    - Uniforms
    - Vests
    - Headgear
    - Backpacks
    - Attachments
    - NVGs
    - Binoculars
    - Misc items

    Output is copied to clipboard for easy paste into text editors.

    Usage (Debug Console):

    [] execVM "scripts/exportClassnames.sqf";

    Compatible with:
    - Vanilla
    - Modded servers
    - Exile / Epoch / custom missions
*/


private _nl = toString [13,10];

private _addUnique = {
  params ["_arr", "_cls"];
  if !(_cls in _arr) then { _arr pushBack _cls; };
};

private _isVisible = {
  params ["_cfgClass"];
  if (!isClass _cfgClass) exitWith { false };
  (getNumber (_cfgClass >> "scope") == 2) || (getNumber (_cfgClass >> "scopeArsenal") == 2)
};

// -----------------------------
// CATEGORY BUCKETS
// -----------------------------
private _outMap = createHashMap;

// helper: create/get bucket
private _bucket = {
  params ["_key"];
  if (isNil { _outMap get _key }) then { _outMap set [_key, []]; };
  _outMap get _key
};

// pretty add
private _put = {
  params ["_key", "_cls"];
  private _arr = [_key] call _bucket;
  [_arr, _cls] call _addUnique;
};

// Normalize a display key from BIS itemType
private _keyFromType = {
  params ["_cat", "_sub"];
  private _k = toUpper (_cat + " - " + _sub);

  // Make common buckets friendlier
  switch (_k) do {
    case "EQUIPMENT - HEADGEAR": { "CLOTHING - HEADGEAR" };
    case "EQUIPMENT - UNIFORM":  { "CLOTHING - UNIFORMS" };
    case "EQUIPMENT - VEST":     { "CLOTHING - VESTS" };
    case "ITEM - NVGOGGLES":     { "DEVICES - NVG" };
    case "ITEM - GPS":           { "NAVIGATION - GPS" };
    case "ITEM - MAP":           { "NAVIGATION - MAPS" };
    case "ITEM - COMPASS":       { "NAVIGATION - COMPASS" };
    case "ITEM - WATCH":         { "NAVIGATION - WATCHES" };
    case "ITEM - RADIO":         { "COMMS - RADIOS" };
    case "ITEM - MEDIKIT":       { "MEDICAL - MEDIKITS" };
    case "ITEM - FIRSTAIDKIT":   { "MEDICAL - FIRSTAID" };
    default { _k };
  };
};

// -----------------------------
// CfgWeapons: weapons + most gear items + attachments + navigation items etc
// -----------------------------
{
  private _c = _x;
  if ([_c] call _isVisible) then {
    private _cls = configName _c;

    // Attachments: detect reliably via ItemInfo>>type
    private _ii = _c >> "ItemInfo";
    private _iiType = if (isClass _ii) then { getNumber (_ii >> "type") } else { -1 };

    if (_iiType in [101,201,301,302]) then {
      // 101 muzzle, 201 optic, 301 pointer, 302 bipod
      ["ATTACHMENTS", _cls] call _put;
    } else {
      private _t = _cls call BIS_fnc_itemType;   // ["Weapon","AssaultRifle"] etc
      private _cat = _t select 0;
      private _sub = _t select 1;

      private _key = [_cat, _sub] call _keyFromType;
      [_key, _cls] call _put;

      // Also bucket binocs/laser designators cleanly
      if (_sub in ["Binocular","LaserDesignator"]) then {
        ["DEVICES - BINOCULARS/LASERDESIGNATORS", _cls] call _put;
      };
    };
  };
} forEach ("true" configClasses (configFile >> "CfgWeapons"));

// -----------------------------
// CfgGlasses: facewear
// -----------------------------
{
  private _c = _x;
  if ([_c] call _isVisible) then {
    ["FACEWEAR", configName _c] call _put;
  };
} forEach ("true" configClasses (configFile >> "CfgGlasses"));

// -----------------------------
// CfgMagazines: ammo + throwables + rockets etc
// -----------------------------
{
  private _c = _x;
  if ([_c] call _isVisible) then {
    private _cls = configName _c;

    // Use BIS classification if possible, otherwise keep under MAGAZINES
    private _t = _cls call BIS_fnc_itemType; // often ["Magazine","..."] or something item-ish
    private _cat = _t select 0;
    private _sub = _t select 1;

    private _key = if (_cat == "Magazine") then {
      "MAGAZINES - " + toUpper _sub
    } else {
      "MAGAZINES"
    };

    [_key, _cls] call _put;
  };
} forEach ("true" configClasses (configFile >> "CfgMagazines"));

// -----------------------------
// CfgVehicles: backpacks + vehicles
// -----------------------------
{
  private _c = _x;
  if (isClass _c) then {
    private _cls = configName _c;

    private _scope = getNumber (_c >> "scope");
    private _scopeA = getNumber (_c >> "scopeArsenal");
    private _visible = (_scope == 2) || (_scopeA == 2);

    if (_visible) then {
      if (getNumber (_c >> "isBackpack") == 1) then {
        ["BACKPACKS", _cls] call _put;
      } else {
        // Many “vehicles” include props/objects; still useful for admins
        ["VEHICLES/OBJECTS", _cls] call _put;
      };
    };
  };
} forEach ("true" configClasses (configFile >> "CfgVehicles"));

// -----------------------------
// CfgAmmo: projectiles/explosives definitions (useful for advanced modding)
// -----------------------------
{
  private _c = _x;
  if (isClass _c) then {
    // CfgAmmo doesn't commonly use scopeArsenal; still include scope==2
    if (getNumber (_c >> "scope") == 2) then {
      ["AMMO (CFGAMMO)", configName _c] call _put;
    };
  };
} forEach ("true" configClasses (configFile >> "CfgAmmo"));

// -----------------------------
// CfgNonAIVehicles: various device classes (optional but can contain useful stuff)
// -----------------------------
{
  private _c = _x;
  if (isClass _c) then {
    if ((getNumber (_c >> "scope") == 2) || (getNumber (_c >> "scopeArsenal") == 2)) then {
      ["NON-AI VEHICLES", configName _c] call _put;
    };
  };
} forEach ("true" configClasses (configFile >> "CfgNonAIVehicles"));

// -----------------------------
// BUILD OUTPUT (sorted sections)
// -----------------------------
private _keys = keys _outMap;
_keys sort true;

// sort each bucket
{
  private _arr = _outMap get _x;
  _arr sort true;
} forEach _keys;

private _out = "";
{
  private _k = _x;
  private _arr = _outMap get _k;

  _out = _out + "===== " + _k + " =====" + _nl;
  if ((count _arr) == 0) then {
    _out = _out + "(none)" + _nl;
  } else {
    { _out = _out + _x + _nl; } forEach _arr;
  };
  _out = _out + _nl;
} forEach _keys;

copyToClipboard _out;

hint format ["Export complete. Sections:%1  Total classes:%2", count _keys, count (_out splitString "")];
