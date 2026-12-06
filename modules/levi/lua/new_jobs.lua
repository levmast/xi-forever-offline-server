-----------------------------------
-- levi: Geomancer and Rune Fencer unlocks, the CatsEyeXI way (without Adoulin)
-- https://www.bg-wiki.com/ffxi/CatsEyeXI_Systems/Jobs
-----------------------------------
-- * Geomancer: beat Maat (Shattering Stars) as MAAT_JOBS_NEEDED different jobs, then talk to
--   Maat in Ru'Lude Gardens. You get the job, a Plate of Indi-Poison and a Matre Bell.
-- * Rune Fencer: same requirement, then talk to Volgoi, who stands next to Maat. You get the
--   job and a Scroll of Foil. After that Volgoi sells Foil and Crusade.
-- * Sylvie, also next to Maat, sells the Indi- plates and the -ra elemental scrolls (two pages:
--   talk to her again for the other page). Geo- spells are learned at the Geomantic
--   Reservoirs in the old zones once you know the matching Indi- spell (modules/levi/data).
--
-- Maat's count is the 'maatsCap' char var Shattering Stars keeps: one bit per job that beat him.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('levi_new_jobs')

local MAAT_JOBS_NEEDED = 6

-- Shop prices (gil). CatsEye doesn't publish theirs: level x 200, at least 500.
local function price(level)
    return math.max(500, level * 200)
end

local function say(player, npc, text)
    player:printToPlayer(text, 0, npc:getPacketName())
end

local function maatJobs(player)
    local mask  = player:getCharVar('maatsCap')
    local count = 0

    while mask > 0 do
        count = count + mask % 2
        mask  = math.floor(mask / 2)
    end

    return count
end

-- A dynamic NPC's look from its real equipment ids (the raw look string, 16-bit little endian).
local function look(face, race, head, body, hands, legs, feet)
    local function le(v)
        return string.format('%02X%02X', v % 256, math.floor(v / 256))
    end

    return string.format('0x0100%02X%02X', face, race) ..
        le(head) .. le(body) .. le(hands) .. le(legs) .. le(feet) .. le(0x6000) .. le(0x7000) .. '0000'
end

local function notReady(player, npc, what)
    local have = maatJobs(player)
    say(player, npc, string.format(
        'The path of the %s is for those who have proven themselves against Maat. ' ..
        'Defeat him in Shattering Stars as %d different jobs (you have %d), then come back.',
        what, MAAT_JOBS_NEEDED, have))
end

-----------------------------------
-- Geomancer: Maat
-----------------------------------
m:addOverride('xi.zones.RuLude_Gardens.npcs.Maat.onTrigger', function(player, npc)
    if player:getCharVar('BeatAroundTheBushin') == 5 then
        return super(player, npc)
    end

    if player:hasJob(xi.job.GEO) then
        return super(player, npc)
    end

    if maatJobs(player) < MAAT_JOBS_NEEDED then
        if maatJobs(player) > 0 then
            say(player, npc, string.format('Heh. %d of %d. Beat me as %d different jobs and I\'ll show you something new.',
                maatJobs(player), MAAT_JOBS_NEEDED, MAAT_JOBS_NEEDED))
        end

        return super(player, npc)
    end

    if npcUtil.giveItem(player, { xi.item.PLATE_OF_INDI_POISON, xi.item.MATRE_BELL }) then
        player:unlockJob(xi.job.GEO)
        say(player, npc, 'You\'ve bested me enough times. The earth itself has a voice: learn to listen. ' ..
            'You may now become a Geomancer. Sylvie here sells the Indi- plates.')
    end
end)

-----------------------------------
-- Ru'Lude Gardens: Volgoi (Rune Fencer) and Sylvie (Geomancy shop), next to Maat
-----------------------------------
local VOLGOI_LOOK = look(13, 8, 4438, 8534, 12438, 16726, 20630) -- his Western Adoulin look
local SYLVIE_LOOK = look(15, 2, 4404, 8500, 12596, 16692, 20788) -- her Western Adoulin look

local volgoiStock =
{
    { xi.item.SCROLL_OF_FOIL or 5102,    price(58) },
    { xi.item.SCROLL_OF_CRUSADE or 5103, price(74) },
}

local function volgoiTrigger(player, npc)
    if player:hasJob(xi.job.RUN) then
        say(player, npc, 'Runes answer to those who carve them with conviction. Need anything?')
        xi.shop.general(player, volgoiStock)
        return
    end

    if maatJobs(player) < MAAT_JOBS_NEEDED then
        notReady(player, npc, 'Rune Fencer')
        return
    end

    if npcUtil.giveItem(player, xi.item.SCROLL_OF_FOIL or 5102) then
        player:unlockJob(xi.job.RUN)
        say(player, npc, 'Maat vouches for you. Then take up the runes: you may now become a Rune Fencer. ' ..
            'Come back if you need more scrolls.')
    end
end

-- Indi- plates (item id, level) and -ra scrolls, CatsEye levels. A shop shows 16 items at most, so two pages.
local sylviePages =
{
    {
        { 6074,  1 }, { 6088,  4 }, { 6087, 10 }, { 6073, 15 }, { 6090, 16 }, { 6089, 22 }, { 6084, 28 },
        { 6075, 30 }, { 6082, 30 }, { 6081, 33 }, { 6083, 34 }, { 6080, 36 }, { 6079, 39 }, { 6086, 40 },
        { 6078, 42 }, { 6077, 45 },
    },
    {
        { 6085, 46 }, { 6076, 48 }, { 6099, 48 }, { 6096, 52 }, { 6095, 58 }, { 6098, 64 }, { 6100, 68 },
        { 6097, 70 },
        -- -ra scrolls: Stonera, Watera, Aera, Fira, Blizzara, Thundara, Stonera II, Watera II
        { 4922, 25 }, { 4926, 30 }, { 4920, 35 }, { 4916, 40 }, { 4918, 45 }, { 4924, 50 }, { 4923, 70 },
        { 4927, 75 },
    },
}

local function sylvieTrigger(player, npc)
    local page = player:getLocalVar('[levi]SylviePage') % #sylviePages + 1
    player:setLocalVar('[levi]SylviePage', page)

    local stock = {}
    for _, entry in ipairs(sylviePages[page]) do
        table.insert(stock, { entry[1], price(entry[2]) })
    end

    if page == 1 then
        say(player, npc, 'Geomancy plates, levels 1 to 45. Talk to me again for the rest and the -ra spells.')
    else
        say(player, npc, 'Plates for level 46 and up, and the -ra spells. Talk to me again for the first page.')
    end

    xi.shop.general(player, stock)
end

local npcs =
{
    { name = 'levi_Volgoi', packetName = 'Volgoi', look = VOLGOI_LOOK, x =  7.0, y = 3.1, z = 122.5, rot = 223, onTrigger = volgoiTrigger },
    { name = 'levi_Sylvie', packetName = 'Sylvie', look = SYLVIE_LOOK, x = 14.5, y = 3.1, z = 116.5, rot = 223, onTrigger = sylvieTrigger },
}

m:addOverride('xi.zones.RuLude_Gardens.Zone.onInitialize', function(zone)
    super(zone)

    for _, def in ipairs(npcs) do
        local ok, err = pcall(function()
            zone:insertDynamicEntity({
                objtype    = xi.objType.NPC,
                name       = def.name,
                packetName = def.packetName,
                look       = def.look,
                x          = def.x,
                y          = def.y,
                z          = def.z,
                rotation   = def.rot,
                widescan   = 1,
                onTrigger  = def.onTrigger,
            })
        end)

        if not ok then
            print('[levi_new_jobs] ' .. def.packetName .. ': ' .. tostring(err))
        end
    end
end)
