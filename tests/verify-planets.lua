-- Space Age only. Run on a new Space Age save with the mod enabled, BEFORE visiting the planets.
-- Gives every planet surface a 128-tall finite map (set before any chunk exists), generates it,
-- and counts forbidden things in the top/bottom zones. Expect all zeros per planet.
local fill = settings.startup["world-edge-dead-zone-tile"].value
local w = math.min(settings.startup["world-edge-dead-zone-width"].value, 48)
local H = 128
local report = {}
for name, planet in pairs(game.planets) do
  if prototypes.space_location[name] and planet.prototype.surface_properties then
    local s = planet.surface or planet.create_surface()
    if s and #{s.get_chunks()} == 0 or (s and s.map_gen_settings.height == H) then
      local mgs = s.map_gen_settings
      mgs.height = H
      s.map_gen_settings = mgs
      s.request_to_generate_chunks({0, 0}, 6)
      s.force_generate_chunk_requests()
      local bad = {}
      for _, band in pairs{{{-4096, -H / 2}, {4096, -H / 2 + w}}, {{-4096, H / 2 - w}, {4096, H / 2}}} do
        for k, n in pairs{
          resource = s.count_entities_filtered{area = band, type = "resource"},
          cliff = s.count_entities_filtered{area = band, type = "cliff"},
          tree = s.count_entities_filtered{area = band, type = {"tree", "plant"}},
          rock = s.count_entities_filtered{area = band, type = "simple-entity"},
          enemy = s.count_entities_filtered{area = band, type = {"unit-spawner", "turret"}, force = "enemy"},
          nonfill = s.count_tiles_filtered{area = band, name = fill, invert = true},
          deco = #s.find_decoratives_filtered{area = band},
        } do bad[k] = (bad[k] or 0) + n end
      end
      report[name] = bad
    else
      report[name] = "skipped: surface already has chunks"
    end
  end
end
game.print(serpent.line(report))
-- Platforms: list every surface and whether it is a space platform (the mod skips those).
for _, s in pairs(game.surfaces) do
  game.print(s.name .. " platform=" .. tostring(s.platform ~= nil) .. " size=" .. s.map_gen_settings.width .. "x" .. s.map_gen_settings.height)
end
