# Whetstone

Whetstone gives every tool, weapon and piece of armour a service record. The record is stored on the item stack, so a tool keeps its history when it is traded, dropped, stored in a chest or moved to another player.

Each record counts a few lifetime totals, turns those totals into a rank, and shows the rank in a short tooltip. An item that has never done tracked work has no record and looks exactly like a normal item.

Whetstone is a plugin for the Calcite Minecraft server. It is written in Calx against the documented plugin API and is licensed under MIT.

## What it tracks

Each count can be switched on or off in the config.

| Counter | Grows when |
| --- | --- |
| Blocks broken | A tool in the held slot breaks a block |
| Mobs killed | A weapon in the held or off hand kills a mob |
| Damage dealt | A weapon in the held slot deals damage |
| Damage taken | Worn armour takes damage |
| Durability lost | A tracked item loses durability |
| Repairs | A tracked item gets durability back |

Creative and spectator players are skipped.

Tracked item kinds:

- Tools: pickaxes, shovels, hoes, axes, shears, flint and steel, fishing rods, shields and brushes.
- Weapons: swords, axes, bows, crossbows, tridents and maces.
- Armour: helmets, chestplates, leggings, boots and elytra.

An axe counts as a tool and a weapon. A pickaxe counts as a tool only.

## Ranks and tooltip

Points are the sum of all counters stored on the item. Turning a counter off stops new points from that counter, but points already earned stay on the item.

| Rank | Total points needed |
| --- | --- |
| Fresh | 0 |
| Whetted | 25 |
| Honed | 100 |
| Tempered | 400 |
| Keen | 1500 |
| Peerless | 5000 |

The thresholds are the defaults and can be changed in the config.

The default `lines` tooltip style shows a gold rank line and one gray line per enabled counter that has a value. For example:

```text
Whetstone: Fresh
Blocks broken: 12
Durability lost: 4
```

The `compact` style puts the same information on one gold line:

```text
Whetstone: Fresh | blocks 12, wear 4
```

Whetstone writes its lines into the item's `minecraft:lore` component. Other lore lines and other components stay as they are. When a record is empty, Whetstone removes its own lore lines and leaves the item looking normal.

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
5. In game, hold a tool, weapon or piece of armour and run `/whetstone inspect`.

Remove older loose copies, source folders or bundles with the same plugin ID from `plugins` before starting.

## Commands

| Command | Who can run it | What it does |
| --- | --- | --- |
| `/whetstone inspect` | Everyone (`whetstone.inspect`) | Shows the held item's rank, points and counters |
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
| `count_blocks` | `true` | Count blocks broken with tools |
| `count_kills` | `true` | Count mobs killed with weapons |
| `count_damage_dealt` | `true` | Count damage dealt with weapons |
| `count_damage_taken` | `true` | Count damage taken while wearing armour |
| `count_wear` | `true` | Count durability lost on tracked items |
| `count_repairs` | `true` | Count durability restored by repairs |
| `track_tools` | `true` | Track tools |
| `track_weapons` | `true` | Track weapons |
| `track_armour` | `true` | Track armour |
| `rank_thresholds` | `[25, 100, 400, 1500, 5000]` | Points needed for Whetted, Honed, Tempered, Keen and Peerless, in order |
| `tooltip_style` | `"lines"` | `"lines"` for a rank line and one line per stat, `"compact"` for one line |

Comments in the generated file describe each key.

## How the record is stored

The record lives in the item's `minecraft:custom_data` component under the key `whetstone`. It holds the version (`v: 1`) and only nonzero counters. Whetstone also stores the last seen `minecraft:damage` value so it can tell wear from repairs.

The item keeps all other custom data keys, components and lore lines. Resetting an item removes only the `whetstone` key and the Whetstone tooltip lines.

## Known limits

These come from capabilities the current plugin API does not offer:

- The server defines `entity_damage` but does not dispatch it yet. The handlers for damage dealt and damage taken are implemented and tested through `PluginHost`. Until the event is dispatched, those two counters do not grow during live play.
- There are no separate events for item wear, player attacks or player mining. Durability lost and repairs are found by comparing the item's `minecraft:damage` value with the last stored value when a count event runs, plus a one tick task that runs after each count event. A repair with no later count event is seen on the next break, kill or damage event that touches the item.
- There is no plugin API for adding a tooltip line directly, so Whetstone uses lore lines. This means tooltip lines are visible wherever lore is visible.
- There is no config reload call in the plugin API, so reloading is done with the host command as described above.

## Build and test

Build the plugin library and run the unit tests from the repository root:

```sh
calx build --plugin src/whetstone/main.calx -o build/whetstone.dll
calx test src/whetstone/core_test.calx
```

`src/whetstone/core_test.calx` holds the pure logic tests for records, counts, ranks, tooltips and reset.

The integration test loads the built plugin into Calcite's `PluginHost` in a scratch copy of the loader sources, as `docs/plugins/testing.md` describes, and drives real block break, kill, damage, command, config and reload flows:

```sh
bash tests/run_host_test.sh
```

The script uses `CALCITE_SRC`, `CALX` and `WHETSTONE_TEST_SCRATCH` if you need to point at another Calcite checkout, calx binary or scratch folder. It builds the plugin with `CALX`, then runs the host test with `CALX_HOST`. When the calx install keeps the previous nightly in `.update/old`, `CALX_HOST` defaults to that copy, because the Calcite checkout at the minimum supported commit does not build with newer nightly borrow rules in `storage/chunk.calx` and `server/chunk_jobs.calx`.

To make the installable bundle:

```sh
mkdir -p package/native package/assets
cp plugin.toml package/
cp build/whetstone.dll package/native/windows-x64.dll
cp assets/description.md package/assets/
calcite --pack-plugin package
```

`--pack-plugin` writes `package.calcite` beside the folder. Copy it to `dist/whetstone.calcite` for a release.

The Linux bundles use the flags Calcite's `publish-plugin.yml` uses: `--release --plugin --plugin-interrupt --safe-only`, plus `--cpu x86-64-v2` for Linux x86-64. Pack each library as `package/native/linux-x64.so` or `package/native/linux-arm64.so`.

## Files

- `plugin.toml`: plugin manifest and store listing data.
- `calx.toml`: Calx package manifest and SDK dependency.
- `src/whetstone/core.calx`: pure record, rank, tooltip and count logic.
- `src/whetstone/main.calx`: plugin declaration, config, events, task and commands.
- `src/whetstone/core_test.calx`: unit tests for the core logic.
- `tests/whetstone_host_test.calx`: PluginHost integration test.
- `tests/run_host_test.sh`: runs the integration test in a scratch copy.
- `assets/description.md`: store description used by the bundle.
- `dist/whetstone.calcite`: packaged Windows x64 bundle.
- `dist/whetstone-linux-x64.calcite`: packaged Linux x86-64 bundle.
- `dist/whetstone-linux-arm64.calcite`: packaged Linux ARM64 bundle.

## License

MIT. See `LICENSE`.
