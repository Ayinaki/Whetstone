# Whetstone

Whetstone gives tools, weapons, armour and other gear stat counters that stay on the item. Trade it, drop it or store it in a chest, and its history goes with it.

## Stats

Whetstone counts what an item has done over its lifetime:

- Arrows shot with bows and crossbows
- Blocks mined with axes, hoes, pickaxes, shears and shovels
- Critical strikes with axes, maces, spears, swords and tridents
- Crops harvested with hoes
- Damage done with axes, bows, crossbows, maces, spears, swords and tridents
- Damage taken by armour and shields
- Boss kills with weapons: Ender Dragon, Wither, Elder Guardian and Warden
- Fish caught with fishing rods
- Flight time on elytra
- Logs stripped with axes
- Mob kills with weapons
- Player kills with weapons
- Sheep sheared with shears
- Tridents thrown

Each stat can be turned on or off in `plugins/whetstone/config.toml`. Creative and spectator players are skipped.

## Tooltips

Lore shows only enabled stats above zero. Pick `lines` for one gray line per stat, or `compact` for a single gold line. Items with no counted stats look exactly like normal items. Existing lore, components and custom data keys stay untouched.

`/whetstone inspect` shows every enabled stat on the held item, including zeros.

## Commands

- `/whetstone inspect`: show the held item's record. Available to everyone.
- `/whetstone reset`: clear the held item's record and tooltip lines. Operator permission, level 2.
- `/whetstone reload`: show active settings and how to apply config edits. Operator permission, level 2.

After editing the config, apply it with `/calcite plugin reload whetstone` or restart the server.

## Live server limits

The current Calcite server does not dispatch events for several stats. Blocks mined, crops harvested, logs stripped, sheep sheared, mob kills and boss kills can grow in live play. Damage done and damage taken wait for `entity_damage` to be dispatched. Critical strikes, arrows shot, fish caught, flight time, player kills and trident thrown also wait for server events or data that do not exist yet.

## Requirements

Calcite server with plugin API 1.0. The bundle contains the native library for its platform.
