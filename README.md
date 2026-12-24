# Whetstone

Whetstone gives tools, weapons, armour and other gear stat counters. The record is stored on the item stack, so a tool keeps its history when it is traded, dropped, stored in a chest or moved to another player.

Each record holds lifetime totals and shows the enabled ones in a short tooltip. An item that has never done tracked work has no record and looks exactly like a normal item.

Whetstone is a plugin for the Calcite Minecraft server. It is written in Calx against the documented plugin API and is released under the GNU General Public License v3.

## What it tracks

Each stat can be switched on or off in the config.

| Stat | Items | Grows when | In live play |
| --- | --- | --- | --- |
| Arrows shot | Bow, Crossbow | An arrow is fired | No event yet |
| Blocks mined | Axe, Hoe, Pickaxe, Shears, Shovel | The held tool breaks a block | Works |
| Critical strikes | Axe, Mace, Spear, Sword, Trident | A melee hit is critical | No event or critical flag yet |
| Crops harvested | Hoe | A mature crop is broken with the hoe | Works |
| Damage done | Axe, Bow, Crossbow, Mace, Spear, Sword, Trident | The weapon deals damage | No event yet |
| Damage taken | Armour and shield | The player takes damage | No event yet |
| Boss kills | Weapons | The player kills an Ender Dragon, Wither, Elder Guardian or Warden | Works |
| Fish caught | Fishing Rod | A fish is caught | No event yet |
| Flight time | Elytra | The player glides with the elytra | No event or glide data yet |
| Logs stripped | Axe | The axe strips a log, wood, stem, hyphae or bamboo block | Works |
| Mob kills | Weapons | A mob dies to the weapon | Works |
| Player kills | Weapons | A player dies to the weapon | No killer or weapon data yet |
| Sheep sheared | Shears | An adult, unsheared sheep is sheared | Works |
| Trident thrown | Trident | The trident is thrown | No event yet |

Weapons are axes, bows, crossbows, maces, spears, swords and tridents. Worn armour covers helmets, chestplates, leggings, boots and elytra. A hoe that breaks a mature crop counts Crops harvested instead of Blocks mined. A hoe that breaks an immature crop counts neither. Creative and spectator players are skipped.

All listed items and all four bosses exist in this Calcite version, including spears and copper tools and armour.

## Tooltip

The default `lines` style shows one gray line per enabled stat above zero. For example:

```text
Blocks mined: 12
Crops harvested: 4
Logs stripped: 2
```

The `compact` style puts the same stats on one gold line:

```text
Whetstone: blocks mined 12, crops harvested 4, logs stripped 2
```

Whetstone writes its lines into the item's `minecraft:lore` component. Other lore lines and other components stay as they are. When no enabled stat is above zero, Whetstone removes its own lore lines and leaves the item looking normal.

`/whetstone inspect` shows every enabled stat on the held item, including zeros. Flight time shows as days, hours, minutes and seconds, such as `Flight time: 1m 5s`. An item with no record yet shows zeros for the enabled stats.

## Install

Ready-to-install bundles are in `dist/`:

| File | Platform |
| --- | --- |
| `dist/whetstone.calcite` | Windows x64 |
| `dist/whetstone-linux-x64.calcite` | Linux x86-64 |
| `dist/whetstone-linux-arm64.calcite` | Linux ARM64 |

The Linux builds need glibc 2.34 or later.

1. Stop the server.
2. Copy the bundle for your platform into the server's `plugins` folder as `plugins/whetstone.calcite`. Do not unpack it.
3. If `require-trusted-plugins=true` is set in `calcite.properties`, add `whetstone` to `trusted-plugins`.
4. Start the server. Whetstone writes its config to `plugins/whetstone/config.toml`.
5. In game, hold a tool, weapon, piece of armour or other tracked item and run `/whetstone inspect`.

Remove older loose copies, source folders or bundles with the same plugin ID from `plugins` before starting.

## Commands

| Command | Who can run it | What it does |
| --- | --- | --- |
| `/whetstone inspect` | Everyone (`whetstone.inspect`) | Shows the held item's enabled stats, including zeros |
| `/whetstone reset` | Operators (`whetstone.reset`, op level 2) | Removes the held item's Whetstone record and tooltip lines |
| `/whetstone reload` | Operators (`whetstone.reload`, op level 2) | Shows the active settings and explains how to apply config edits |

`/whetstone` completes the three actions.

The command is region scoped, so a player runs it. The console cannot run it. To reload the plugin from the console or in game, run the host command `/calcite plugin reload whetstone`.

### Reloading the config

Calcite reads plugin config files when a plugin loads. The plugin API does not expose an in-place config reload call, so `/whetstone reload` checks the permission and prints the active settings. After editing `plugins/whetstone/config.toml`, run `/calcite plugin reload whetstone` or restart the server to apply the changes.

## Config

The config file is created on first load at `plugins/whetstone/config.toml`.

| Key | Default | Meaning |
| --- | --- | --- |
| `count_arrows_shot` | `true` | Count arrows shot with bows and crossbows |
| `count_blocks_mined` | `true` | Count blocks mined with axes, hoes, pickaxes, shears and shovels |
| `count_critical_strikes` | `true` | Count critical strikes with axes, maces, spears, swords and tridents |
| `count_crops_harvested` | `true` | Count mature crops harvested with hoes |
| `count_damage_done` | `true` | Count damage done with axes, bows, crossbows, maces, spears, swords and tridents |
| `count_damage_taken` | `true` | Count damage taken by armour and shields |
| `count_boss_kills` | `true` | Count Ender Dragon, Wither, Elder Guardian and Warden kills with weapons |
| `count_fish_caught` | `true` | Count fish caught with fishing rods |
| `count_flight_time` | `true` | Count elytra flight time |
| `count_logs_stripped` | `true` | Count logs stripped with axes |
| `count_mob_kills` | `true` | Count mobs killed with weapons |
| `count_player_kills` | `true` | Count players killed with weapons |
| `count_sheep_sheared` | `true` | Count adult sheep sheared with shears |
| `count_trident_thrown` | `true` | Count tridents thrown |
| `tooltip_style` | `"lines"` | `"lines"` for one line per stat, `"compact"` for one line |

Comments in the generated file describe each key.

## How the record is stored

The record lives in the item's `minecraft:custom_data` component under the key `whetstone`. It holds the version (`v: 2`) and only nonzero totals. The fields are `arrows`, `blocks`, `crits`, `crops`, `dealt`, `taken`, `bosses`, `fish`, `flight`, `logs`, `kills`, `players`, `sheep` and `tridents`. Flight time is stored in milliseconds. Older records keep their `blocks`, `kills`, `dealt` and `taken` values.

The item keeps all other custom data keys, components and lore lines. Resetting an item removes only the `whetstone` key and Whetstone lore lines, including lines written by older versions.

## Live limits

These come from capabilities the current plugin API does not offer:

- The server defines `entity_damage` but does not dispatch it yet. The handlers for Damage done and Damage taken are implemented and tested through `PluginHost`. Until the event is dispatched, those two stats do not grow during live play.
- The server does not dispatch events for firing arrows, throwing a trident, catching fish or elytra flight. The server also has no critical-hit flag on the damage event and no glide state in the player move event.
- `player_death` has no killer or weapon field, so Player kills cannot be credited to an item.
- There is no plugin API for adding a tooltip line directly, so Whetstone uses lore lines. This means tooltip lines are visible wherever lore is visible.
- There is no config reload call in the plugin API, so reloading is done with the host command as described above.

## Build and test

The repository vendors Calcite's plugin SDK under `sdk/` (MIT, see `sdk/LICENSE`), so the plugin builds without a Calcite checkout.

Build the plugin library and run the unit tests from the repository root:

```sh
calx build --plugin src/whetstone/main.calx -o build/whetstone.dll
calx test src/whetstone/core_test.calx
```

`src/whetstone/core_test.calx` holds the pure logic tests for records, stat counts, crop and log parsing, sheep data, tooltips and reset.

The integration test loads the built plugin into Calcite's `PluginHost` in a scratch copy of the loader sources and drives real block break, kill, damage, interact filter, command, config and reload flows:

```sh
bash tests/run_host_test.sh
```

The script needs a Calcite checkout for the `PluginHost` sources. It uses `CALCITE_SRC` (default `../calcite`), `CALX` (default `calx`) and `WHETSTONE_TEST_SCRATCH` (default a temporary folder that is removed on exit). It builds the plugin with `CALX`, then runs the host test with `CALX_HOST`. When the calx install keeps the previous nightly in `.update/old`, `CALX_HOST` defaults to that copy, because the Calcite checkout at the minimum supported commit does not build with newer nightly borrow rules in `storage/chunk.calx` and `server/chunk_jobs.calx`.

To make the installable bundle, build the release library and pack it:

```sh
calx build --release --plugin --plugin-interrupt --safe-only --cpu x86-64-v2 src/whetstone/main.calx -o build/windows-x64.dll
mkdir -p package/native package/assets
cp plugin.toml package/
cp build/windows-x64.dll package/native/windows-x64.dll
cp assets/description.md package/assets/
calcite --pack-plugin package
```

`--pack-plugin` writes `package.calcite` beside the folder. Copy it to `dist/whetstone.calcite` for a release.

The Linux bundles use the same release flags, with `--cpu x86-64-v2` only for Linux x86-64. Pack each library as `package/native/linux-x64.so` or `package/native/linux-arm64.so`.

## Files

- `plugin.toml`: plugin manifest and store listing data.
- `calx.toml`: Calx package manifest and SDK dependency.
- `sdk/`: vendored Calcite plugin SDK.
- `src/whetstone/core.calx`: pure record, stat, storage and tooltip logic.
- `src/whetstone/main.calx`: plugin declaration, config, events and commands.
- `src/whetstone/core_test.calx`: unit tests for the core logic.
- `tests/whetstone_host_test.calx`: PluginHost integration test.
- `tests/run_host_test.sh`: runs the integration test in a scratch copy.
- `assets/description.md`: store description used by the bundle.
- `dist/whetstone.calcite`: packaged Windows x64 bundle.
- `dist/whetstone-linux-x64.calcite`: packaged Linux x86-64 bundle.
- `dist/whetstone-linux-arm64.calcite`: packaged Linux ARM64 bundle.
- `LICENSE`: GNU General Public License v3 text.

## License

Whetstone is released under the GNU General Public License v3. See `LICENSE`.
