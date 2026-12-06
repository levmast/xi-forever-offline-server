-----------------------------------
-- levi: Sunbreeze Festival and Celestial Nights moogles (gear vendors)
-----------------------------------
-- A Sunbreeze moogle and a Celestial Nights moogle in each of the six town areas that have festival moogles
-- (Southern/Northern San d'Oria, Bastok Mines/Markets, Windurst Waters/Woods). They sell the events' swimsuits,
-- yukata and costumes for gil, the way the retail moogles sold earlier years' gear.
--
-- Talk to a moogle again for its next page (a shop shows 16 items at most).
--   Sunbreeze:        swimsuits (3 pages), Sunbreeze extras (Agent/Starlet, happi, fans), yukata
--   Celestial Nights: yukata, Celestial extras (Summer Uchiwa, fans), swimsuits (3 pages)
--
-- When they are out:
--   * The launcher's Seasonal events setting (CONFIG > Rates / RULES), via modules/custom/lua/events_mode.lua:
--       By date   = each moogle only on its own dates (below, the PC's local date)
--       Always on = both all year
--       Off       = neither
--   * Each has its own launcher switch (Sunbreeze Festival / Celestial Nights) -> events_config.lua keys
--     'sunbreeze' and 'celestial'. A missing key counts as on, so an older launcher leaves them on by date.
--
-- Left out on purpose: Hebenus swimwear, Rustic/Shoal Trunks and the Hanmomohiki. This server's item_equipment
-- has no model for them (model 0), so they would be drawn as bare skin.
-- NOT FROM RETAIL CAPTURES: the moogles' spots (2.5 yalms either side of the town event moogle spot that the
-- Doll Festival and Starlight moogles use) and their text. Move them with SPOTS / OFFSET below.
-----------------------------------
require('modules/module_utils')
require('scripts/globals/npc_util')
-----------------------------------
local m = Module:new('levi_festival_moogles')

xi = xi or {}
xi.leviFestival = xi.leviFestival or {}
local F = xi.leviFestival

local ZONE = xi.zone

-- month * 100 + day, inclusive (retail: Celestial Nights early July, Sunbreeze Festival in August)
local EVENTS =
{
    sunbreeze = { name = 'Sunbreeze Festival', start = 801, finish = 831, offset =  2.5 },
    celestial = { name = 'Celestial Nights',   start = 701, finish = 714, offset = -2.5 },
}

-- Prices (gil). Retail moogle prices where there were any; our own for the event-only rewards.
local SWIMSUIT   = 5000
local COSTUME    = 20000 -- Agent / Starlet (Stage Show rewards)
local HAPPI      = 15000
local UCHIWA     = 10000
local FAN        = 100

-----------------------------------
-- stock
-----------------------------------
local function swim(ids)
    local page = {}
    for _, id in ipairs(ids) do
        table.insert(page, { id, SWIMSUIT })
    end

    return page
end

local SWIM_CLASSIC = swim({
    14450, 14451, 14452, 14453, 14454, 14471, 14455, 14456, -- Hume/Elvaan Gilet+Top, Taru Maillot+Top, Mithra Top, Galka Gilet
    15408, 15409, 15410, 15411, 15412, 15423, 15413, 15414, -- the matching Trunks / Shorts
})

local SWIM_CUSTOM = swim({
    11265, 11266, 11267, 11268, 11269, 11270, 11271, 11272, -- Custom/Magna Gilet+Top, Wonder Maillot+Top, Savage Top, Elder Gilet
    16321, 16322, 16323, 16324, 16325, 16326, 16327, 16328, -- the matching Trunks / Shorts
})

local SWIM_MARINE = swim({
    10256, 10257, 10258, 10259, 10260, 10261, 10262, 10263, -- Marine/Woodsy Gilet+Top, Creek Maillot+Top, River Top, Dune Gilet
    10330, 10331, 10332, 10333, 10334, 10335, 10336, 10337, -- the matching Boxers / Shorts
})

local YUKATA =
{
    { 13819,  2500 }, { 13820,  2500 }, -- Onoko / Omina
    { 13821,  3750 }, { 13822,  3750 }, -- Lord's / Lady's
    { 14532,  5000 }, { 14533,  5000 }, -- Otoko / Onago
    { 14534,  7500 }, { 14535,  7500 }, -- Otokogimi / Onnagimi
    { 11316, 10000 }, { 11317, 10000 }, -- Otokogusa / Onnagusa
    { 11318, 12500 }, { 11319, 12500 }, -- Otokoeshi / Ominaeshi
    { 11861, 15000 }, { 11862, 15000 }, -- Hikogami / Himegami
    { 27859, 15000 }, { 27860, 15000 }, -- Kengyu / Shokujo Happi
}

local SUNBREEZE_EXTRAS =
{
    { 27803, SWIMSUIT }, { 27804, SWIMSUIT },   -- Rustic / Shoal Maillot
    { 25777, HAPPI },    { 25778, HAPPI },      -- Iratsugo / Iratsume Happi (goldfish scooping)
    { 25606, COSTUME },  { 26974, COSTUME },  { 27111, COSTUME },  { 27296, COSTUME },  { 27467, COSTUME },  -- Agent set
    { 25607, COSTUME },  { 26975, COSTUME },  { 27112, COSTUME },  { 27297, COSTUME },  { 27468, COSTUME },  -- Starlet set
    { 4252, FAN },       { 4251, FAN },         -- Summer Fan / Festive Fan
}

local CELESTIAL_EXTRAS =
{
    { 22052, UCHIWA },                          -- Summer Uchiwa
    { 27803, SWIMSUIT }, { 27804, SWIMSUIT },   -- Rustic / Shoal Maillot
    { 4252, FAN },       { 4251, FAN },         -- Summer Fan / Festive Fan
}

local PAGES =
{
    sunbreeze =
    {
        { stock = SWIM_CLASSIC,     text = 'Swimsuits, kupo! Hume, Elvaan, Tarutaru, Mithra and Galka cuts.' },
        { stock = SWIM_CUSTOM,      text = 'Custom, Magna, Wonder, Savage and Elder swimsuits, kupo!' },
        { stock = SWIM_MARINE,      text = 'Marine, Woodsy, Creek, River and Dune swimsuits, kupo!' },
        { stock = SUNBREEZE_EXTRAS, text = 'Festival specials: Agent and Starlet stage outfits, happi coats and fans, kupo!' },
        { stock = YUKATA,           text = 'Yukata for a summer evening, kupo!' },
    },
    celestial =
    {
        { stock = YUKATA,           text = 'Yukata and happi for the star festival, kupo!' },
        { stock = CELESTIAL_EXTRAS, text = 'Uchiwa, fans and a few more swimsuits, kupo!' },
        { stock = SWIM_CLASSIC,     text = 'Swimsuits, kupo! Hume, Elvaan, Tarutaru, Mithra and Galka cuts.' },
        { stock = SWIM_CUSTOM,      text = 'Custom, Magna, Wonder, Savage and Elder swimsuits, kupo!' },
        { stock = SWIM_MARINE,      text = 'Marine, Woodsy, Creek, River and Dune swimsuits, kupo!' },
    },
}

-----------------------------------
-- where
-----------------------------------
local ZONE_SCRIPT =
{
    [ZONE.SOUTHERN_SAN_DORIA] = 'Southern_San_dOria',
    [ZONE.NORTHERN_SAN_DORIA] = 'Northern_San_dOria',
    [ZONE.BASTOK_MINES]       = 'Bastok_Mines',
    [ZONE.BASTOK_MARKETS]     = 'Bastok_Markets',
    [ZONE.WINDURST_WATERS]    = 'Windurst_Waters',
    [ZONE.WINDURST_WOODS]     = 'Windurst_Woods',
}

-- the towns' event moogle spots (the same as modules/custom/lua/doll_festival.lua); each moogle stands EVENTS[].offset
-- yalms to the side of it (along x), so they don't stand inside the Doll Festival / Starlight moogles
local SPOTS =
{
    [ZONE.SOUTHERN_SAN_DORIA] = {   59.002,   1.999,  -25.885, 198 },
    [ZONE.NORTHERN_SAN_DORIA] = {    0.000,   0.499,   49.910, 192 },
    [ZONE.BASTOK_MINES]       = {   21.893,   0.000,  -88.895, 144 },
    [ZONE.BASTOK_MARKETS]     = { -259.330, -12.021,  -78.102,  17 },
    [ZONE.WINDURST_WATERS]    = {  -53.708,  -5.368,  214.584, 209 },
    [ZONE.WINDURST_WOODS]     = {  105.558,  -4.999,  -54.148, 140 },
}

local MOOGLE_LOOK = '0x0000520000000000000000000000000000000000' -- model 82, the moogle

-- npc ids of the spawned moogles: spawned[key][zoneId]
local spawned = { sunbreeze = {}, celestial = {} }
local active  = {}

-----------------------------------
-- on or off
-----------------------------------
local function inDates(ev)
    local d  = os.date('*t')
    local md = d.month * 100 + d.day
    return md >= ev.start and md <= ev.finish
end

F.isActive = function(key)
    local ev = EVENTS[key]
    if not ev then
        return false
    end

    local mode = 'date'
    if xi.eventsMode and xi.eventsMode.get then
        mode = xi.eventsMode.get()
    end

    if mode == 'off' or (xi.eventsMode and xi.eventsMode.allowed and not xi.eventsMode.allowed(key)) then
        return false
    elseif mode == 'on' then
        return true
    end

    return inDates(ev)
end

-----------------------------------
-- the moogles
-----------------------------------
local function moogleTrigger(key, player, npc)
    local pages = PAGES[key]
    local var   = '[levi]Festival_' .. key
    local page  = player:getLocalVar(var) % #pages + 1
    player:setLocalVar(var, page)

    player:printToPlayer(string.format('%s (%d/%d) Talk to me again for the next page, kupo.',
        pages[page].text, page, #pages), 0, npc:getPacketName())
    xi.shop.general(player, pages[page].stock)
end

local function spawnMoogle(zone, key)
    local zoneId = zone:getID()
    if spawned[key][zoneId] then
        return GetNPCByID(spawned[key][zoneId])
    end

    local pos = SPOTS[zoneId]
    local ev  = EVENTS[key]
    local npc = zone:insertDynamicEntity({
        objtype    = xi.objType.NPC,
        name       = 'levi_' .. key .. '_moogle',
        packetName = 'Moogle',
        look       = MOOGLE_LOOK,
        x          = pos[1] + ev.offset,
        y          = pos[2],
        z          = pos[3],
        rotation   = pos[4],
        widescan   = 1,
        onTrigger  = function(player, npcArg)
            moogleTrigger(key, player, npcArg)
        end,
    })

    if npc then
        spawned[key][zoneId] = npc:getID()
    end

    return npc
end

local function applyZone(zoneId, key, on)
    local zone = GetZone(zoneId)
    if not zone then
        return
    end

    if on then
        local ok, npc = pcall(spawnMoogle, zone, key)
        if ok and npc then
            npc:setStatus(xi.status.NORMAL)
        elseif not ok then
            print('[levi_festival_moogles] ' .. key .. ': ' .. tostring(npc))
        end
    elseif spawned[key][zoneId] then
        local npc = GetNPCByID(spawned[key][zoneId])
        if npc then
            npc:setStatus(xi.status.DISAPPEAR)
        end
    end
end

local function refresh(force)
    for key, ev in pairs(EVENTS) do
        local on = F.isActive(key)
        if force or on ~= active[key] then
            active[key] = on
            print('[levi_festival_moogles] ' .. ev.name .. ' moogles: ' .. (on and 'out' or 'away'))
            for zoneId in pairs(ZONE_SCRIPT) do
                applyZone(zoneId, key, on)
            end
        end
    end
end

F.refresh = refresh

-----------------------------------
-- hooks
-----------------------------------
for zoneId, zoneName in pairs(ZONE_SCRIPT) do
    m:addOverride('xi.zones.' .. zoneName .. '.Zone.onInitialize', function(zone)
        super(zone)

        for key in pairs(EVENTS) do
            if active[key] == nil then
                active[key] = F.isActive(key)
            end

            if active[key] then
                applyZone(zoneId, key, true)
            end
        end
    end)
end

m:addOverride('xi.server.onServerStart', function()
    super()
    refresh(true)
end)

m:addOverride('xi.server.onJSTMidnight', function()
    super()
    refresh(false)
end)

return m
