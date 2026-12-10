-- Space Age only. Run on a new Space Age save with the mod enabled (width 32 or more).
-- Gives every planet surface a 128-tall finite map (only if it has no chunks yet; in Factorio 2.1 the planet
-- surfaces already exist with their starting chunks on a new save, and take the height from the new-game
-- map-gen settings, e.g. tests/map-gen-settings.json), generates a bounded area, and counts forbidden things in
-- the top/bottom zones. Expect all zeros per planet.
local fill = settings.startup["world-edge-dead-zone-tile"].value
local w = math.min(settings.startup["world-edge-dead-zone-width"].value, 48)
local report = {}
for name, planet in pairs(game.planets) do
  if prototypes.space_location[name] and planet.prototype.surface_properties then
    local s = planet.surface or planet.create_surface()
    if s then
      local mgs = s.map_gen_settings
      local fresh = not s.is_chunk_generated({0, 0})
      if fresh and mgs.height ~= 128 then
        mgs.height = 128
        s.map_gen_settings = mgs
      end
      local H = s.map_gen_settings.height
      if H > 0 then
        s.request_to_generate_chunks({0, 0}, 6)
        s.force_generate_chunk_requests()
        local bad = {height = H, fresh = fresh}
        for _, band in pairs{{{-192, -H / 2}, {192, -H / 2 + w}}, {{-192, H / 2 - w}, {192, H / 2}}} do
          for k, n in pairs{
            resource = s.count_entities_filtered{area = band, type = "resource"},
            cliff = s.count_entities_filtered{area = band, type = "cliff"},
            tree = s.count_entities_filtered{area = band, type = {"tree", "plant"}},
            rock = s.count_entities_filtered{area = band, type = "simple-entity"},
            fish = s.count_entities_filtered{area = band, type = "fish"},
            enemy = s.count_entities_filtered{area = band, type = {"unit-spawner", "turret"}, force = "enemy"},
            nonfill = s.count_tiles_filtered{area = band, name = fill, invert = true},
            deco = #s.find_decoratives_filtered{area = band},
          } do bad[k] = (bad[k] or 0) + n end
        end
        report[name] = bad
      else
        report[name] = "skipped: height=" .. H
      end
    end
  end
end
game.print(serpent.block(report, {comment = false}))
-- Platforms: list every surface and whether it is a space platform (the mod skips those).
for _, s in pairs(game.surfaces) do
  game.print(s.name .. " platform=" .. tostring(s.platform ~= nil) .. " size=" .. s.map_gen_settings.width .. "x" .. s.map_gen_settings.height)
end
