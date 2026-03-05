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

private _add = {
    params ["_arr", "_cls"];
    if !(_cls in _arr) then { _arr pushBack _cls; };
};

private _weapons = [];
private _uniforms = [];
private _vests = [];
private _headgear = [];
private _nvg = [];
private _binocs = [];
private _attachments = [];
private _misc = [];
private _backpacks = [];

{
    private _c = _x;

    if (isClass _c && getNumber (_c >> "scope") == 2) then {

        private _cls = configName _c;

        // --- Attachment detection (works for vanilla + most mods)
        private _ii = _c >> "ItemInfo";
        private _iiType = if (isClass _ii) then { getNumber (_ii >> "type") } else { -1 };

        if (_iiType in [101,201,301,302]) then {
            [_attachments, _cls] call _add;
        } else {

            // BIS classification for everything else
            private _t = _cls call BIS_fnc_itemType;
            private _cat = _t select 0;
            private _sub = _t select 1;

            switch (_cat) do {

                case "Weapon": {
                    [_weapons,_cls] call _add;
                };

                case "Equipment": {
                    switch (_sub) do {
                        case "Uniform": { [_uniforms,_cls] call _add; };
                        case "Vest": { [_vests,_cls] call _add; };
                        case "Headgear": { [_headgear,_cls] call _add; };
                        default { [_misc,_cls] call _add; };
                    };
                };

                case "Item": {
                    if (_sub == "NVGoggles") then {
                        [_nvg,_cls] call _add;
                    } else {
                        [_misc,_cls] call _add;
                    };
                };

                default {
                    [_misc,_cls] call _add;
                };
            };

            // Binocs / laser designators often show as Weapon
            if (_sub in ["Binocular","LaserDesignator"]) then {
                [_binocs,_cls] call _add;
            };
        };
    };

} forEach ("true" configClasses (configFile >> "CfgWeapons"));

{
    private _c = _x;
    if (isClass _c && getNumber (_c >> "scope") == 2 && getNumber (_c >> "isBackpack") == 1) then {
        [_backpacks, configName _c] call _add;
    };
} forEach ("true" configClasses (configFile >> "CfgVehicles"));

// Optional: sort for readability
{ _x sort true; } forEach [_weapons,_uniforms,_vests,_headgear,_backpacks,_nvg,_binocs,_attachments,_misc];

private _out = "";

_out = _out + "===== WEAPONS =====" + _nl;
{ _out = _out + _x + _nl } forEach _weapons;

_out = _out + _nl + "===== UNIFORMS =====" + _nl;
{ _out = _out + _x + _nl } forEach _uniforms;

_out = _out + _nl + "===== VESTS =====" + _nl;
{ _out = _out + _x + _nl } forEach _vests;

_out = _out + _nl + "===== HEADGEAR =====" + _nl;
{ _out = _out + _x + _nl } forEach _headgear;

_out = _out + _nl + "===== BACKPACKS =====" + _nl;
{ _out = _out + _x + _nl } forEach _backpacks;

_out = _out + _nl + "===== NVG =====" + _nl;
{ _out = _out + _x + _nl } forEach _nvg;

_out = _out + _nl + "===== BINOCULARS =====" + _nl;
{ _out = _out + _x + _nl } forEach _binocs;

_out = _out + _nl + "===== ATTACHMENTS =====" + _nl;
{ _out = _out + _x + _nl } forEach _attachments;

_out = _out + _nl + "===== MISC ITEMS =====" + _nl;
{ _out = _out + _x + _nl } forEach _misc;

copyToClipboard _out;

hint format ["Copied. Attachments:%1 (plus others)", count _attachments];
