-- etech-runtime-test/control.lua
--
-- WHAT THIS IS. E-Tech has a data-stage safety net (verify.ps1 --dump-data and
-- verify-matrix.ps1 across six mod combinations) and nothing at all for the
-- control stage. Every runtime change to the factory hub - the thing that
-- actually moves items across a surface boundary - has been verified by a human
-- opening the game and looking at a chest. This mod is the missing half: it
-- builds a real Factorissimo factory, stocks it, places the hub devices around
-- it, lets the game run, and asserts that items ended up where the mod promises
-- they end up.
--
-- It is deliberately NOT shipped. Scenarios and test mods inside the released
-- zip would show up in players' menus; this lives in tools/ and is copied into
-- a throwaway mod directory by tools/verify-runtime.ps1.
--
-- HOW IT REPORTS. One `log()` line per assertion, prefixed [ETECH-TEST], so the
-- result lands in factorio-current.log and the runner can grep it. No
-- script-output, no save inspection, nothing that depends on the run mode.
--
-- WHAT IT DOES NOT COVER. Anything that can only be reached through the mod's
-- GUI: the filter slots, the loop-guard checkboxes, circuit-set filters and the
-- sensor's options all live in E-Tech's own `storage`, which another mod cannot
-- write to. Those are still eyeball-tested. What is covered is the default path
-- every one of those options modifies: pull, deliver, distribute, give back,
-- broadcast.

local FACTORY = "factory-1"
local IRON = "iron-plate"
local COPPER = "copper-plate"
local SPARE = "stone"

local ORIGIN = {0, 0}
local ROBOPORT = {14, 0}
local OUT_REQUESTER = {18, 0}
local OUTLET = {14, 5}
local INLET = {14, 8}
local SENSOR = {14, 11}
local FLUID_SENSOR = {14, 14}
local FLUID = "water"

local STOCK = 200      -- iron plates placed in the interior provider chest
local OUT_WANT = 60    -- what the outside requester asks for
local IN_WANT = 40     -- what the interior requester asks for
local SPARE_COUNT = 50 -- unwanted items pushed into the outlet, to be given back
local CONN_STOCK = 100 -- iron parked in the connection chest inside the factory
local KEPT = "copper-plate" -- listed in the export filter, so it must NOT leave
local KEPT_STOCK = 150

local EXTRA_FACTORIES = 3 -- beyond the main one, to outrun the per-pass fit budget
local INSIDE_HALF = 15    -- factory-1 interior half-width, floor ends at +-15
local STRIP = 6           -- fittings strip past the door wall: pole, overlay, filter
local COVERAGE_TICK = 900 -- 15 s: the fit is budgeted at 2 per pass, every 2 s

local SETTLE_TICK = 300  -- world is built and running by here
local ASSERT_TICK = 1500 -- 12.5 s: ~12 hub passes plus bot flight time

local passes, failures = 0, 0

local function check(name, ok, detail)
    if ok then
        passes = passes + 1
        log("[ETECH-TEST] PASS " .. name)
    else
        failures = failures + 1
        log("[ETECH-TEST] FAIL " .. name .. (detail and (" - " .. detail) or ""))
    end
end

local function count(entity, item)
    if not (entity and entity.valid) then return -1 end
    return entity.get_item_count(item)
end

-- Factorissimo builds the interior when the building is built, so the factory
-- table only exists after the raise_built event has been through its handler.
local function factory_of(building)
    local ok, factory = pcall(remote.call, "factorissimo", "get_factory_by_entity", building)
    if ok then return factory end
    return nil
end

local function request_for(chest, item, amount)
    local point = chest.get_requester_point()
    local section = point.add_section()
    section.set_slot(1, {
        value = { type = "item", name = item, quality = "normal", comparator = "=" },
        min = amount,
    })
end

-- Defined below the clock that calls it; declared here so it stays a local.
local assert_all

-- Deliberately NOT on_init. Every device here is registered by E-Tech from a
-- build event, and raise_built during on_init is not a build event any player
-- can produce: mods' on_init run in dependency order in the same tick, before
-- the game is really running. Building from the clock instead is both closer to
-- what a player does and free of that ordering question.
-- EVERY factory gets an export filter, not just the first few. The fit is
-- budgeted per maintenance pass, so this is the assertion that a factory
-- beyond that budget is ever reached at all. 0.32.0 stalled at exactly two
-- per outlet, forever, while every other check still passed - because the two
-- it did fit were correct. Existence and correctness of one is not coverage.
local function assert_coverage(t)
    local want = 1 + #(t.extra or {})
    local fitted, unfitted = 0, {}
    local buildings = {t.building}
    for _, extra in pairs(t.extra or {}) do buildings[#buildings + 1] = extra end
    for _, building in pairs(buildings) do
        if building and building.valid then
            local factory = factory_of(building)
            if factory and factory.inside_surface and factory.inside_surface.valid then
                -- half + STRIP, not half: since 0.32.4 the filter lives out
                -- past the door wall beside the pole and overlay controller,
                -- so a box of exactly the interior misses it and every
                -- factory reads as unfitted.
                local half = (factory.layout and factory.layout.inside_size or 30) / 2 + STRIP
                local here = factory.inside_surface.find_entities_filtered {
                    name = "etech-factory-export-filter",
                    area = {{factory.inside_x - half, factory.inside_y - half},
                            {factory.inside_x + half, factory.inside_y + half}},
                }
                if #here > 0 then
                    fitted = fitted + 1
                else
                    unfitted[#unfitted + 1] = string.format("%.0f,%.0f",
                        building.position.x, building.position.y)
                end
            end
        end
    end
    check("every factory got an export filter, not just the first pass's worth",
        fitted == want,
        fitted .. " of " .. want .. " fitted" ..
            (#unfitted > 0 and (" - missing at " .. table.concat(unfitted, " ")) or ""))
end

-- The export filter fitted into a factory, or nil. Same strip box
-- assert_coverage uses: the filter lives out past the door wall.
local function filter_in(factory)
    if not (factory and factory.inside_surface and factory.inside_surface.valid) then
        return nil
    end
    local half = (factory.layout and factory.layout.inside_size or 30) / 2 + STRIP
    return factory.inside_surface.find_entities_filtered {
        name = "etech-factory-export-filter",
        area = {{factory.inside_x - half, factory.inside_y - half},
                {factory.inside_x + half, factory.inside_y + half}},
    }[1]
end

local DISPLACE_BY = 3     -- tiles off the anchor; the sweep's tolerance is 0.01
local DISPLACE_WAIT = 110 -- see the clock: makes the window exactly ONE pass

-- Knock the sweep's two jobs out of alignment on purpose: shove two filters off
-- their anchor and delete a third outright, all in the same tick. The next
-- maintenance pass then has to relocate two AND create one.
--
-- 0.32.6 could not. Relocation decremented the CREATE budget (2/pass) instead of
-- its own, so two displaced filters spent it and the missing filter was not
-- built until the pass after - while the declared move budget of 20 sat unused.
-- Only the interaction shows it: relocation alone still worked, creation alone
-- still worked, and coverage from a clean start (what the existing assertions
-- do) never puts the two in the same pass.
-- WHICH factory loses its filter matters, and this is the part that took a
-- second run to get right. The sweep walks the outlet's factory list in order
-- and the leaked budget is spent as it goes, so a missing filter sitting EARLY
-- in that list is created before the teleports have taken the budget away and
-- the bug hides completely - which is exactly what the first version of this
-- test did: it deleted the last extra's filter and passed against the bug.
--
-- So delete from the FIRST extra factory and displace the rest. The list order
-- is Factorissimo's and E-Tech's business, not something this test should
-- encode, so the assertion below is written to fail loudly if the arrangement
-- ever stops reproducing rather than to quietly assume it still does.
local function displace_filters(t)
    local moved, deleted_at, deleted_from = {}, nil, nil
    for _, building in pairs(t.extra or {}) do
        if building and building.valid then
            local factory = factory_of(building)
            local filter = factory and filter_in(factory)
            if filter then
                local at = filter.position
                if not deleted_at then
                    -- the exact tile a replacement has to appear on. Checked by
                    -- position rather than by the strip box, because a displaced
                    -- neighbour could otherwise drift into that box and read as
                    -- this factory's filter.
                    deleted_at = {x = at.x, y = at.y}
                    deleted_from = building
                    filter.destroy()
                else
                    moved[#moved + 1] = {
                        entity = filter,
                        anchor = {x = at.x, y = at.y},
                    }
                    filter.teleport({at.x + DISPLACE_BY, at.y})
                end
            end
        end
    end
    t.displaced = moved
    t.deleted_at = deleted_at
    t.deleted_from = deleted_from
end

local function assert_relocation(t)
    local moved = t.displaced or {}
    -- Setup has to be reported, not skipped: two of the three extra factories
    -- displaced and one deleted, or this proves nothing.
    if #moved ~= 2 or not t.deleted_at then
        check("relocation test set up (2 filters displaced, 1 deleted)", false,
            #moved .. " displaced, deleted=" .. tostring(t.deleted_at ~= nil))
        return
    end

    local back = 0
    for _, m in pairs(moved) do
        if m.entity.valid
            and math.abs(m.entity.position.x - m.anchor.x) < 0.01
            and math.abs(m.entity.position.y - m.anchor.y) < 0.01 then
            back = back + 1
        end
    end
    check("displaced export filters are teleported back onto their anchor",
        back == #moved, back .. " of " .. #moved .. " back in place")

    local refitted = false
    if t.deleted_from and t.deleted_from.valid then
        local factory = factory_of(t.deleted_from)
        local surface = factory and factory.inside_surface
        if surface and surface.valid then
            local a = t.deleted_at
            refitted = surface.find_entities_filtered {
                name = "etech-factory-export-filter",
                area = {{a.x - 0.4, a.y - 0.4}, {a.x + 0.4, a.y + 0.4}},
            }[1] ~= nil
        end
    end
    check("a deleted filter is rebuilt in the same pass that relocates others",
        refitted,
        "no filter at " .. string.format("%.1f,%.1f", t.deleted_at.x, t.deleted_at.y) ..
        " one maintenance pass after 2 others were displaced" ..
        " (relocation is spending the creation budget)")
end

local function build_world()
    storage.t = {}
    local t = storage.t
    local surface = game.surfaces[1]
    local force = game.forces.player

    -- Anything the map generator left here would fight the placements below.
    for _, entity in pairs(surface.find_entities_filtered {
        area = {{-60, -20}, {40, 40}},
        type = {"tree", "simple-entity", "cliff"},
    }) do
        entity.destroy()
    end

    -- raise_built on every placement: E-Tech registers its devices from build
    -- events and invalidates its interior-chest cache the same way, and a plain
    -- create_entity raises nothing. Testing with the events suppressed would be
    -- testing a code path players never take.
    t.building = surface.create_entity {
        name = FACTORY, position = ORIGIN, force = force, raise_built = true,
    }
    if not t.building then
        check("factory building placed", false, "create_entity returned nil")
        return
    end

    local factory = factory_of(t.building)
    if not (factory and factory.inside_surface) then
        check("factorissimo built an interior", false, "no factory table")
        return
    end
    check("factorissimo built an interior", true)

    local inside = factory.inside_surface
    local ix, iy = factory.inside_x, factory.inside_y

    t.provider = inside.create_entity {
        name = "passive-provider-chest", position = {ix, iy},
        force = force, raise_built = true,
    }
    t.provider.insert {name = IRON, count = STOCK}

    t.in_requester = inside.create_entity {
        name = "requester-chest", position = {ix + 2, iy},
        force = force, raise_built = true,
    }
    request_for(t.in_requester, COPPER, IN_WANT)

    -- Give-back target. The outlet never PULLS from storage unless told to, so
    -- this chest only ever receives; it cannot feed the pull assertions.
    t.in_storage = inside.create_entity {
        name = "storage-chest", position = {ix - 2, iy},
        force = force, raise_built = true,
    }

    -- Outside: a powered roboport with bots, something that wants iron, and the
    -- three item devices.
    t.roboport = surface.create_entity {
        name = "roboport", position = ROBOPORT, force = force, raise_built = true,
    }
    t.roboport.insert {name = "logistic-robot", count = 20}

    t.out_requester = surface.create_entity {
        name = "requester-chest", position = OUT_REQUESTER,
        force = force, raise_built = true,
    }
    request_for(t.out_requester, IRON, OUT_WANT)


    t.outlet = surface.create_entity {
        name = "etech-factory-provider-hub", position = OUTLET,
        force = force, raise_built = true,
    }
    t.inlet = surface.create_entity {
        name = "etech-factory-inlet", position = INLET,
        force = force, raise_built = true,
    }
    t.inlet.insert {name = COPPER, count = IN_WANT * 2}
    t.sensor = surface.create_entity {
        name = "etech-factory-sensor", position = SENSOR,
        force = force, raise_built = true,
    }

    -- The export filter is NOT placed here: E-Tech fits one into every factory
    -- itself, the same way Factorissimo fits the interior pole and roboport.
    -- The clock below waits for it to appear and then writes its signal list,
    -- which is the whole reason this feature is testable - the list lives on a
    -- combinator rather than in E-Tech's private storage.
    t.mixed = inside.create_entity {
        name = "passive-provider-chest", position = {ix, iy - 3},
        force = force, raise_built = true,
    }
    if t.mixed then t.mixed.insert {name = KEPT, count = KEPT_STOCK} end
    t.inside_surface = inside
    -- Our factory's own interior cell, plus the fittings strip past the door
    -- wall where the filter now lives. Interior surfaces are shared grids, so
    -- once EXTRA_FACTORIES exist below, "find an export filter on this
    -- surface" would happily return someone else's - and a box of exactly the
    -- interior would return nobody's at all.
    local half = INSIDE_HALF + STRIP
    t.inside_area = {{ix - half, iy - half}, {ix + half, iy + half}}

    -- More factories than the sweep fits in one pass. E-Tech fits a bounded
    -- number of export filters per maintenance pass, so a single factory only
    -- ever proves the FIRST one works. 0.32.0 shipped a bug where exactly two
    -- were fitted and every factory after that was skipped forever - the
    -- position it compared against was not snapped to the tile centre, so the
    -- check never matched, the same two were teleported onto themselves every
    -- pass, and the budget was gone before reaching an unfitted factory. One
    -- factory could not see it; three can.
    t.extra = {}
    for i = 1, EXTRA_FACTORIES do
        local building = surface.create_entity {
            name = FACTORY, position = {-14 - (i - 1) * 12, 0},
            force = force, raise_built = true,
        }
        if building then t.extra[#t.extra + 1] = building end
    end

    -- Fluid half: a plain storage tank inside with something in it, and a fluid
    -- sensor outside that should end up broadcasting it. A plain storage tank is
    -- safe to put inside even though factory BUILDINGS are storage tanks too -
    -- the hub tells them apart with Factorissimo's has_layout, and this is
    -- exactly the distinction worth having a test hold down.
    t.tank = inside.create_entity {
        name = "storage-tank", position = {ix, iy + 4},
        force = force, raise_built = true,
    }
    if t.tank then t.tank.insert_fluid {name = FLUID, amount = 5000} end
    t.fluid_sensor = surface.create_entity {
        name = "etech-factory-fluid-sensor", position = FLUID_SENSOR,
        force = force, raise_built = true,
    }

    -- A real Factorissimo chest connection, in the pairing that actually bites:
    -- a REQUESTER outside feeding a PASSIVE PROVIDER inside, which is how ore
    -- gets from your miners into a factory. Factorissimo runs that connection
    -- inwards; the outlet, reading logistic modes alone, used to see a provider
    -- full of ore and pull it straight back out for the requester to ask for
    -- again. The chest has to be exempt without exempting the whole factory,
    -- since everything else inside still needs to export.
    force.technologies["factory-connection-type-chest"].researched = true
    -- The export rule rides on Factorissimo's overlay controller, which only
    -- exists once this upgrade is researched.
    force.technologies["factory-interior-upgrade-display"].researched = true -- overlay icons
    local port
    for _, connection in pairs(factory.layout.connections or {}) do
        -- plain connections only; the quality-gated ports need the quality
        if not connection.quality then port = connection break end
    end
    if port then
        t.conn_inside = inside.create_entity {
            name = "passive-provider-chest",
            position = {ix + port.inside_x, iy + port.inside_y},
            force = force, raise_built = true,
        }
        local outside_position = {
            t.building.position.x + port.outside_x,
            t.building.position.y + port.outside_y,
        }
        t.conn_outside = surface.create_entity {
            name = "requester-chest", position = outside_position,
            force = force, raise_built = true,
        }

    if t.conn_inside then t.conn_inside.insert {name = IRON, count = CONN_STOCK} end
        if t.conn_outside then request_for(t.conn_outside, IRON, OUT_WANT) end
    end

    check("hub devices placed",
        t.outlet ~= nil and t.inlet ~= nil and t.sensor ~= nil)
end

-- One clock, explicit tick arithmetic, deliberately NOT three on_nth_tick
-- handlers. tick 0 satisfies `tick % N == 0` for every N, so on_nth_tick(30),
-- on_nth_tick(300) and on_nth_tick(1500) all fire together on the first tick of
-- a fresh map: the first version of this file built the world, dropped the
-- spare items in and asserted, in that order, before E-Tech had run a single
-- pass. Every assertion failed and the mod was innocent.
script.on_nth_tick(60, function()
    local t = storage.t
    if not t then
        build_world()
        t = storage.t
        if t then t.built = game.tick end
        return
    end
    if not t.built then return end

    if t.roboport and t.roboport.valid then t.roboport.energy = 1e9 end

    -- Runs on its OWN deadline, ahead of and independent of the rule-writing
    -- gate below. Everything after that gate waits for a filter to appear in
    -- OUR factory, so a sweep that stalls before reaching it makes the whole
    -- assertion pass silently unreachable - which is exactly what the 0.32.0
    -- bug did: the run reported INCONCLUSIVE rather than FAIL. A stalled sweep
    -- has to be a failure, not a missing result.
    if not t.coverage_done and game.tick - t.built >= COVERAGE_TICK then
        t.coverage_done = true
        assert_coverage(t)
    end

    -- Relocation vs creation, in ONE maintenance pass.
    --
    -- The window has to contain exactly one pass or the test proves nothing: a
    -- second pass cleans up whatever the first one starved, and the bug reads as
    -- a pass. E-Tech's maintenance is phase 2 of a 4-slot, 30-tick cycle, so it
    -- runs on ticks where tick % 120 == 60. Starting only on a 120-ALIGNED tick
    -- puts the next pass at +60 and the one after at +180; checking at +120
    -- (this clock is 60-tick, so DISPLACE_WAIT of 110 lands there) sees the
    -- first and not the second. That check tick is itself phase 0, so E-Tech
    -- does no maintenance on it and handler order between the two mods cannot
    -- matter either.
    if t.coverage_done and not t.displace_started and game.tick % 120 == 0 then
        t.displace_started = game.tick
        displace_filters(t)
    end
    if t.displace_started and not t.relocation_done
        and game.tick - t.displace_started >= DISPLACE_WAIT then
        t.relocation_done = true
        assert_relocation(t)
    end

    -- Wait for E-Tech to fit the factory's export filter, write the rule into
    -- it, and only THEN put demand for that item outside. Demanding it earlier
    -- would let the outlet legitimately ship some before any rule existed, and
    -- the assertion could not tell that from the rule being ignored.
    if not t.rule_set then
        local found = t.inside_surface and t.inside_surface.valid
            and t.inside_surface.find_entities_filtered {
                name = "etech-factory-export-filter",
                area = t.inside_area, limit = 1 }[1]
        if found then
            local behavior = found.get_or_create_control_behavior()
            -- The device is E-Tech's own now, so its sections are ours alone -
            -- no group name to agree on and nothing else reading them.
            local section = behavior.get_section(1) or behavior.add_section()
            section.set_slot(1, {
                value = { type = "item", name = KEPT, quality = "normal", comparator = "=" },
                min = 1,
            })
            t.export_filter = found
            t.rule_set = game.tick
            t.kept_requester = game.surfaces[1].create_entity {
                name = "requester-chest",
                position = {OUT_REQUESTER[1], OUT_REQUESTER[2] + 3},
                force = game.forces.player, raise_built = true,
            }
            if t.kept_requester then request_for(t.kept_requester, KEPT, 50) end
        end
        return
    end

    local age = game.tick - t.rule_set
    if age >= SETTLE_TICK and not t.spared and t.outlet and t.outlet.valid then
        t.spared = true
        -- Nothing in the network wants stone, so the next pull pass has to hand
        -- it back rather than sit on it.
        t.outlet.insert {name = SPARE, count = SPARE_COUNT}
    end
    if age >= ASSERT_TICK and not t.asserted then
        t.asserted = true
        assert_all(t)
    end
end)

-- Dumped before the assertions so a failure comes with the state that produced
-- it. Cheaper than another run with print statements bolted on, which is what
-- the alternative always turns into.
local function diagnostics(t)
    local function state(label, entity)
        if not (entity and entity.valid) then
            log("[ETECH-TEST] DIAG " .. label .. ": missing/invalid")
            return
        end
        log("[ETECH-TEST] DIAG " .. label .. ": " .. entity.name ..
            " at " .. math.floor(entity.position.x) .. "," .. math.floor(entity.position.y) ..
            " surface=" .. entity.surface.name)
    end
    state("building", t.building)
    state("provider", t.provider)
    state("in_requester", t.in_requester)
    state("in_storage", t.in_storage)
    state("roboport", t.roboport)
    state("out_requester", t.out_requester)
    state("outlet", t.outlet)
    state("inlet", t.inlet)
    state("sensor", t.sensor)

    log("[ETECH-TEST] DIAG provider iron=" .. count(t.provider, IRON) ..
        " outlet iron=" .. count(t.outlet, IRON) ..
        " outlet spare=" .. count(t.outlet, SPARE) ..
        " inlet copper=" .. count(t.inlet, COPPER))

    if t.roboport and t.roboport.valid then
        log("[ETECH-TEST] DIAG roboport energy=" .. math.floor(t.roboport.energy) ..
            " robots=" .. t.roboport.get_item_count("logistic-robot"))
    end
    local net = t.outlet and t.outlet.valid and t.outlet.logistic_network
    log("[ETECH-TEST] DIAG outlet network=" .. tostring(net ~= nil) ..
        (net and (" robots=" .. #net.robots ..
                  " iron=" .. net.get_item_count(IRON)) or ""))
    if t.export_filter and t.export_filter.valid then
        local behavior = t.export_filter.get_or_create_control_behavior()
        local sections = behavior and behavior.sections or {}
        local n, first = 0, "none"
        for _, section in pairs(sections) do
            for _, filter in pairs(section.filters) do
                n = n + 1
                if filter.value and first == "none" then
                    first = tostring(filter.value.name) .. "/" .. tostring(filter.value.type)
                        .. " active=" .. tostring(section.active)
                end
            end
        end
        log("[ETECH-TEST] DIAG export filter sections=" .. #sections ..
            " filters=" .. n .. " first=" .. first)
    end
    if t.sensor and t.sensor.valid then
        local behavior = t.sensor.get_control_behavior()
        local section = behavior and behavior.get_section(1)
        log("[ETECH-TEST] DIAG sensor behavior=" .. tostring(behavior ~= nil) ..
            " section=" .. tostring(section ~= nil) ..
            " filters=" .. tostring(section and #section.filters or -1))
    end
end

assert_all = function(t)
    diagnostics(t)

    local left = count(t.provider, IRON)
    check("outlet pulled from the interior provider chest",
        left >= 0 and left < STOCK,
        "provider still holds " .. left .. " of " .. STOCK)

    local delivered = count(t.out_requester, IRON)
    check("bots delivered the pulled items to the outside requester",
        delivered > 0, "outside requester holds " .. delivered)

    local inside_got = count(t.in_requester, COPPER)
    check("inlet distributed into the interior requester chest",
        inside_got > 0, "interior requester holds " .. inside_got)

    local returned = count(t.in_storage, SPARE)
    check("outlet gave unwanted items back to interior storage",
        returned > 0,
        "interior storage holds " .. returned .. ", outlet still holds " ..
        count(t.outlet, SPARE))

    local broadcasting = false
    if t.sensor and t.sensor.valid then
        local behavior = t.sensor.get_control_behavior()
        local section = behavior and behavior.get_section(1)
        for _, filter in pairs(section and section.filters or {}) do
            if filter.value and filter.value.name == IRON then broadcasting = true end
        end
    end
    check("sensor broadcasts the interior stock as signals", broadcasting)

    local fluid_signal = 0
    if t.fluid_sensor and t.fluid_sensor.valid then
        local behavior = t.fluid_sensor.get_control_behavior()
        local section = behavior and behavior.get_section(1)
        for _, filter in pairs(section and section.filters or {}) do
            if filter.value and filter.value.name == FLUID then
                fluid_signal = filter.min or 0
            end
        end
    end
    check("fluid sensor broadcasts the interior tanks", fluid_signal > 0,
        FLUID .. " signal reads " .. fluid_signal)

    -- Where the filter physically IS, not just that it exists. Searching the
    -- whole surface hid a real bug for two versions: it was being built off the
    -- floor, out in the door band past the wall, because Factorissimo puts the
    -- power pole it was anchored on OUTSIDE the room (factory-1: floor ends at
    -- 15, pole sits at 17). Invisible in game, findable by this test.
    -- Where the filter physically IS, against Factorissimo's OWN fittings
    -- rather than against E-Tech's constants - otherwise this just restates
    -- the formula it is meant to police. As of 0.32.4 it sits beside the
    -- interior overlay controller, one tile to its left, deliberately out in
    -- the strip past the door wall. Two things have to hold: it is next to
    -- that controller, and it is NOT under the power pole, whose 2x2
    -- substation sprite would hide it completely (that was the whole reason
    -- inset -2 was rejected).
    if t.export_filter and t.export_filter.valid then
        local factory = factory_of(t.building)
        local layout = factory and factory.layout
        local at = t.export_filter.position
        if layout and layout.overlays and layout.inside_energy_y then
            local ox = factory.inside_x + layout.overlays.inside_x
            local oy = factory.inside_y + layout.overlays.inside_y
            local px = factory.inside_x + layout.inside_energy_x
            local py = factory.inside_y + layout.inside_energy_y
            local beside = math.abs(at.y - oy) < 0.01
                and math.abs(at.x - ox) > 0.6 and math.abs(at.x - ox) < 1.6
            local under_pole = math.abs(at.x - px) < 1 and math.abs(at.y - py) < 1
            check("the export filter sits beside the overlay controller, not under the pole",
                beside and not under_pole,
                string.format("filter %.1f,%.1f overlay %.1f,%.1f pole %.1f,%.1f%s",
                    at.x, at.y, ox, oy, px, py,
                    under_pole and " - UNDER THE POLE" or ""))
        else
            -- Older Factorissimo, or a layout that does not publish those
            -- offsets: fall back to the weaker claim rather than silently
            -- skipping, so a missing field cannot read as a pass.
            local half = (layout and layout.inside_size or 30) / 2
            local dy = math.abs(at.y - (factory and factory.inside_y or 0))
            check("the export filter is within the factory's own strip",
                dy < half + 5,
                string.format("at %.1f,%.1f against half-extent %.1f", at.x, at.y, half))
        end
    end

    -- The export rule is INERT until a mode is picked, and the mode lives in
    -- E-Tech's storage behind the panel, which a test mod cannot write. So what
    -- is asserted is the DEFAULT: an item listed in the etech-export section,
    -- with no mode chosen, must still leave normally.
    --
    -- A real assertion, not a consolation prize - 0.27.0 to 0.30.1 defaulted to
    -- blacklist, so merely listing an item started holding it back, and this
    -- would have caught it. What is no longer covered is the blocking path
    -- itself: that is GUI-gated and eyeball-only.
    if t.export_filter and t.mixed then
        local held = count(t.mixed, KEPT)
        local delivered = count(t.kept_requester, KEPT)
        check("a listed item still leaves until a mode is chosen",
            delivered > 0 and held < KEPT_STOCK,
            held .. " of " .. KEPT_STOCK .. " left inside, " .. delivered ..
            " reached the outside requester")
    else
        check("export rule section written", false)
    end

    if t.conn_inside then
        local left = count(t.conn_inside, IRON)
        check("outlet left the factory connection chest alone",
            left >= CONN_STOCK,
            "connection chest holds " .. left .. " of " .. CONN_STOCK ..
            " (the plain provider chest was drained to " .. count(t.provider, IRON) .. ")")
    else
        check("connection port found to test against", false)
    end

    log("[ETECH-TEST] DONE " .. passes .. " passed, " .. failures .. " failed")
end
