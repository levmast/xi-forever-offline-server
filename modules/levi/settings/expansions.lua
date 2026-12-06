-----------------------------------
-- levi: expansion switches that outlive launcher and server updates
-----------------------------------
-- The launcher rebuilds settings/main.lua and settings/login.lua from the
-- defaults on every launch, and a player install forces ENABLE_WOTG back to 0.
-- The server loads every settings/*.lua in name order, so settings/zz_levi.lua
-- (which runs this file) loads after the launcher's files and its values win.
--
-- This folder is not listed in modules/init.txt on purpose: it is not a Lua
-- module, only settings. Nothing upstream ships a modules/levi folder, so
-- merges from upstream never touch it.
--
-- To turn Wings of the Goddess back off, set WOTG = false below and restart.
-- GEO_RUN (further down) only marks the account as owning SoA for the client.
-----------------------------------
local WOTG = true

xi                = xi or {}
xi.settings       = xi.settings or {}
xi.settings.main  = xi.settings.main or {}
xi.settings.login = xi.settings.login or {}

if WOTG then
    -- Unlocks WotG content: the Cavernous Maws and the past zones, WotG
    -- missions and quests (Scholar's "A Little Knowledge", Dancer's
    -- "Lakeside Minuet"), WotG mobs, spells, traits and recipes.
    xi.settings.main.ENABLE_WOTG = 1

    -- Explorer Moogles were added with WotG. The launcher sets this to 0;
    -- 10 is the server's default (the level needed to use them).
    xi.settings.main.EXPLORER_MOOGLE_LV = 10

    -- The character select screen shows WotG as owned.
    xi.settings.login.WINGS_OF_THE_GODDESS = true
end

-- Geomancer and Rune Fencer, the CatsEyeXI way: the jobs only, without Adoulin.
-- Their spells, abilities, traits and the old-world Geomantic Reservoirs are opened by
-- modules/levi (sql/levi_jobs.sql, data/), and the unlock is modules/levi/lua/new_jobs.lua.
-- ENABLE_SOA stays 0 on the server. The account is marked as owning Seekers of Adoulin
-- so the game client lists GEO and RUN like any other job.
local GEO_RUN = true

if GEO_RUN then
    xi.settings.login.SEEKERS_OF_ADOULIN = true
end
