# Arma 3 Classname Exporter

A simple SQF script that exports all usable item classnames from Arma 3 including loaded mods.

Useful for:

- Loot table creation
- Trader configs
- AI loadouts
- Exile / Epoch server setup
- Mission development

---

## Features

Exports:

- Weapons
- Uniforms
- Vests
- Headgear
- Backpacks
- Attachments
- NVGs
- Binoculars
- Misc items

Supports **all loaded mods automatically**.

---

## Usage

Open the **Arma 3 debug console** and run:

```sqf
[] execVM "scripts/exportClassnames.sqf";
