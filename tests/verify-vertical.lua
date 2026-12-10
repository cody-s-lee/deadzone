-- Vertical ribbon: create the map with tests/map-gen-vertical.json (width 128, height 0) and the left/right
-- setting on (default). Force-generates a bounded area, then counts anything forbidden in the left/right zones.
-- Every count should be 0. (An infinite height reads back as 2000000.)
local s = game.surfaces.nauvis
local W = s.map_gen_settings.width
local w = settings.startup["world-edge-dead-zone-width"].value
w = math.min(w, math.floor((W - 32) / 2))
s.request_to_generate_chunks({0, 0}, math.ceil(W / 64) + 4)
s.force_generate_chunk_requests()
local bad = {}
local function count(label, n) bad[label] = (bad[label] or 0) + n end
for _, band in pairs{{{-W / 2, -192}, {-W / 2 + w, 192}}, {{W / 2 - w, -192}, {W / 2, 192}}} do
  count("resource", s.count_entities_filtered{area = band, type = "resource"})
  count("cliff", s.count_entities_filtered{area = band, type = "cliff"})
  count("tree", s.count_entities_filtered{area = band, type = {"tree", "plant"}})
  count("rock", s.count_entities_filtered{area = band, type = "simple-entity"})
  count("enemy", s.count_entities_filtered{area = band, type = {"unit-spawner", "turret"}, force = "enemy"})
  count("non-fill tiles", s.count_tiles_filtered{area = band, name = settings.startup["world-edge-dead-zone-tile"].value, invert = true})
  count("water tiles", s.count_tiles_filtered{area = band, collision_mask = "water_tile"})
  count("decoratives", #s.find_decoratives_filtered{area = band})
end
game.print(serpent.line(bad))
