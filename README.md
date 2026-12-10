# World Edge Dead Zone

A Factorio 2.1 mod that keeps a band of plain, buildable land along the edges of finite-size maps, such as
ribbon worlds. Inside the band there are no resources, no water or other liquids, no cliffs, no trees or rocks
and no enemy bases. Only the tile you choose. Space Age is supported but not required.

## Why

On a ribbon world the map edge is a hard wall. Resources, lakes, cliffs and nests that touch it make the
border awkward to build along. This mod gives you a clean strip next to the edge, which is handy for rails,
solar fields, defences or just a tidy border.

## Installation

Install from the in-game mod portal, or unzip `world-edge-dead-zone_0.1.0.zip` into your Factorio `mods`
folder. The mod must be enabled **when the map is created**. Settings are startup settings, so changing them
requires a restart.

## Settings

All settings are startup settings.

| Setting | Default | Description |
|---|---|---|
| Dead zone width (`world-edge-dead-zone-width`) | 32 (0-512) | Width of the zone in tiles, measured inward from each finite map edge. `0` disables the mod. |
| Dead zone fill tile (`world-edge-dead-zone-tile`) | `grass-1` | Tile used to fill the zone: `grass-1`, `dirt-1`, `sand-1` or `concrete`. |
| Also apply to left/right edges (`world-edge-dead-zone-apply-to-width`) | on | Also create zones at the left and right edges when the map width is finite. Top and bottom are always used when the height is finite. |
| Apply to all surfaces (`world-edge-dead-zone-all-surfaces`) | on | Apply to every planet/surface. If off, only Nauvis is affected. Space platforms are always skipped. |

## How it behaves

- **Finite axes only.** The map is centred on 0,0, so the edges are at ±height/2 and ±width/2. An axis whose
  size is 0 (infinite) gets no zone. On a fully infinite map the mod does nothing. This works for both
  horizontal ribbons (finite height) and vertical ribbons (finite width, with the left/right setting on).
- **Everything in the zone is replaced.** Water, deep water, lava, ammonia and every other tile become the
  fill tile.
- **Removed from the zone:** resources, cliffs, trees (and Space Age plants), rocks, fish, enemy spawners
  and enemy worms, and decoratives. Entities are matched by type, so modded content of those types is covered.
- **Player things are safe.** Player-force entities are never removed, and player-placed tiles are kept when
  existing chunks are processed.
- **Enemy expansion.** Bases that enemies try to found inside the zone are destroyed.
- **Small maps.** If the map is smaller than `2 × width + 32`, the zone is shrunk so at least 32 tiles of
  playable middle remain. If even that is impossible, that axis gets no zone. A warning is printed to chat
  on first load.
- **Void is never touched.** Only tiles inside the map are changed. For odd map sizes, edges are rounded
  inward.
- **Deterministic.** There is no randomness, so it is multiplayer-safe.

## How it works

Everything runs at runtime:

- `on_chunk_generated`: each new chunk that overlaps a zone has its zone tiles set to the fill tile, then the
  entity types above are destroyed with area filters, and decoratives are cleared.
- `on_init` / `on_configuration_changed`: chunks that already exist are processed once per mod version or
  settings change, so adding the mod to a fresh map covers the starting area.
- `on_surface_created`: new surfaces are handled.
- `on_biter_base_built`: enemy bases built inside a zone are removed.

### Why no data-stage approach?

Map width and height are only known at runtime through `map_gen_settings`. They can't be read in the data
stage, so the edge position can't be baked into autoplace noise expressions. The engine therefore still
generates the content, and the mod removes it as the chunk is created.

## Limitations

- Enemy units already standing in the zone are not removed, only bases and worms.
- Content from other mods that doesn't use the entity types above isn't removed.
- Adding the mod to an existing save processes chunks that already exist, replacing natural tiles in the zone
  and deleting the listed entity types there. Chunks already explored outside the zone are not touched.
- Changing a surface's size with a script mid-game is not tracked.
- A width that is too large for the map is clamped (see above), for example width 64 on a 128-tall map
  becomes 48.

## Testing

Verified in Factorio 2.1.25 with Space Age (headless server driven over RCON, in an isolated mod directory).

- `tests/run.py` and `tests/harness.lua` run `control.lua` against a mock of the Factorio API
  (`pip install lupa`, then `cd tests && python3 -I run.py`). Cases include height 128 with widths 32, 0 and 64,
  odd sizes, finite width, and width-only maps.
- `tests/map-gen-settings.json` is a height-128 map with high resource, water, tree and enemy frequency. Create a
  test map with `factorio --create test --map-gen-settings tests/map-gen-settings.json`.
- `tests/verify-in-game.lua` (one-line console version: `verify-in-game-oneline.txt`) force-generates the map and
  counts forbidden tiles and entities in the zone. Every count should be 0. With the width setting at 0 the mod does
  nothing, so the same counts are large.
- `tests/map-gen-vertical.json` is the same map as a vertical ribbon (width 128, height 0), checked with
  `tests/verify-vertical.lua` (`verify-vertical-oneline.txt`).
- `tests/verify-planets.lua` (`verify-planets-oneline.txt`) is the Space Age check: it generates a bounded area on every
  planet and counts the same things per planet. It also lists the surfaces and whether each is a space platform.
- The scripts only count a bounded area around the origin, because the engine reports ungenerated tiles as deep
  water.

## Changelog

See [`world-edge-dead-zone/changelog.txt`](world-edge-dead-zone/changelog.txt).
