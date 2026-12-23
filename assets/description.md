# Whetstone

Whetstone gives every tool, weapon and piece of armour a service record that stays on the item. Trade it, drop it or store it in a chest, and its history goes with it.

## Service records

Whetstone counts what an item has done over its lifetime:

- Blocks broken with tools
- Mobs killed with weapons
- Damage dealt with weapons
- Damage taken while wearing armour
- Durability lost
- Durability restored by repairs

Each count can be turned on or off in `plugins/whetstone/config.toml`. Creative and spectator players are skipped.

## Ranks and tooltips

Points are the sum of all counters on the item. Ranks grow from Fresh to Whetted, Honed, Tempered, Keen and Peerless. Default thresholds are 25, 100, 400, 1500 and 5000 points, and the list is editable in the config.

Tools, weapons and armour show a short tooltip while they have a record. Pick `lines` for a rank line plus one line per stat, or `compact` for a single line. Items with no record look exactly like normal items. Existing lore, components and custom data keys stay untouched.

## Commands

- `/whetstone inspect`: show the held item's record. Available to everyone.
- `/whetstone reset`: clear the held item's record and tooltip lines. Operator permission, level 2.
- `/whetstone reload`: show active settings and how to apply config edits. Operator permission, level 2.

After editing the config, apply it with `/calcite plugin reload whetstone` or restart the server.

## Requirements

Calcite server with plugin API 1.0. The bundle contains the Windows x64 native library.
