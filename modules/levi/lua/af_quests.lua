-----------------------------------
-- levi: Rune Fencer and Geomancer artifact quests, the CatsEyeXI way
-- https://www.bg-wiki.com/ffxi/CatsEyeXI_Systems/Jobs
-----------------------------------
-- The NPCs and ??? are added by this file (the retail ones live in Adoulin, which stays off).
-- They talk in chat; there are no cutscenes. Progress is kept in char vars named [levi]...
--
-- Rune Fencer (main job RUN)
--   AF1  West Minstrel (Ru'Lude Gardens, by Maat) -> Varado (South Gustaberg, by the outpost)
--        -> Stranger Flower (Lufaise Meadows) -> Varado -> zone out and back -> Varado: Runeist Mitons
--   AF2-4 Caida (East Ronfaure, south signpost) -> zone out and back -> Caida explains three runes:
--        Power:   ??? by the Stone Monument in Rolanberry Fields: fight the NM, then touch it again
--        Wisdom:  ??? by the Luck Rune in Batallia Downs: read the cipher, trade what it asks for
--        Courage: ??? in Monastic Cavern
--        -> Caida: Runeist Bottes, Trousers and Coat
--   AF5  Babus (Eastern Altepa Desert, by the outpost): show him the four beastmen seals
--        (Byakko, Genbu, Seiryu, Suzaku; you keep them): Runeist Bandeau
-- Geomancer (main job GEO), all with the Drunk Taru (Bibiki Bay, by the docks)
--   AF1  Pearlscale (or a Bibiki Urchin, since Pearlscales came from Domain Invasion): Geomancy Sandals
--   AF2  Seal of Byakko: Geomancy Mitaines
--   AF3  Siren's Tear, from the ??? by the river in North Gustaberg (touch it with no weapon or
--        shield equipped): Geomancy Galero
--   AF4  Oil-Soaked Cloth (or a Square of Velvet Cloth, since the Oil-Soaked Cloth has no source here):
--        Geomancy Pants
--   AF5  Have the title Sandworm Wrangler (beat Sandworm): Geomancy Tunic, plus Indi-Haste,
--        Geo-Haste, Indi-Frailty and Geo-Frailty
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('levi_af_quests')

local AF_LEVEL  = 50 -- AF1 to AF4
local AF5_LEVEL = 60

local item =
{
    RUNEIST_BANDEAU  = 27787,
    RUNEIST_COAT     = 27927,
    RUNEIST_MITONS   = 28067,
    RUNEIST_TROUSERS = 28207,
    RUNEIST_BOTTES   = 28347,
    GEOMANCY_GALERO   = 27786,
    GEOMANCY_TUNIC    = 27926,
    GEOMANCY_MITAINES = 28066,
    GEOMANCY_PANTS    = 28206,
    GEOMANCY_SANDALS  = 28346,
    SIRENS_TEAR      = 576,
    SEAL_OF_GENBU    = 1404,
    SEAL_OF_SEIRYU   = 1405,
    SEAL_OF_BYAKKO   = 1406,
    SEAL_OF_SUZAKU   = 1407,
    OIL_SOAKED_CLOTH = 2704,
    VELVET_CLOTH     = 828,
    PEARLSCALE       = 5714,
    BIBIKI_URCHIN    = 4318,
    ROLANBERRY       = 4365,
}

local GEO_AF_SPELLS = { 771, 801, 788, 818 } -- Indi-Haste, Geo-Haste, Indi-Frailty, Geo-Frailty

-- Char vars
local RUN_AF1   = '[levi]RUN_AF1'   -- 1 West Minstrel, 2 Varado, 3 petal, 4 told Varado (zone), 5 zoned, 6 done
local RUN_AF234 = '[levi]RUN_AF234' -- 1 met Caida (zone), 2 zoned, 3 runes explained, 4 done
local RUN_RUNES = '[levi]RUN_RUNES' -- bits: 1 power, 2 wisdom, 4 courage
local RUN_NM    = '[levi]RUN_NM'    -- 1 = beat the Rolanberry NM
local RUN_AF5   = '[levi]RUN_AF5'   -- 1 done
local GEO_AF    = '[levi]GEO_AF'    -- number of pieces earned (0-5)

local RUNE_POWER, RUNE_WISDOM, RUNE_COURAGE = 1, 2, 4

-----------------------------------
-- Helpers
-----------------------------------
local function say(player, npc, text)
    player:printToPlayer(text, 0, npc:getPacketName())
end

local function note(player, text)
    player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
end

local function hasBit(value, bit)
    return math.floor(value / bit) % 2 == 1
end

local function isJob(player, job, level)
    return player:getMainJob() == job and player:getMainLvl() >= level
end

local function look(face, race)
    -- plain clothes: race and face only (raw look string, as in casino_dealer.lua)
    return string.format('0x0100%02X%02X', face, race) .. '0010002000300040005000600070' .. '0000'
end

local QM_LOOK = 52 -- the same model the server's ??? use

-----------------------------------
-- Rune Fencer AF1
-----------------------------------
local function westMinstrel(player, npc)
    if not isJob(player, xi.job.RUN, AF_LEVEL) then
        say(player, npc, 'The old songs speak of warriors who carved runes into their blades... but you would not care for such tales.')
        return
    end

    local step = player:getCharVar(RUN_AF1)
    if step == 0 then
        player:setCharVar(RUN_AF1, 1)
        say(player, npc, 'A Rune Fencer! Then you must meet Varado. He trains on the slopes of South Gustaberg, near the outpost. Tell him I sent you.')
    elseif step < 6 then
        say(player, npc, 'Varado waits in South Gustaberg, near the outpost.')
    else
        say(player, npc, 'Those mitons suit you. Your song is only beginning.')
    end
end

local function varado(player, npc)
    local step = player:getCharVar(RUN_AF1)

    if not isJob(player, xi.job.RUN, AF_LEVEL) or step == 0 then
        say(player, npc, 'Hm? I\'m busy training. Move along.')
    elseif step == 1 then
        player:setCharVar(RUN_AF1, 2)
        say(player, npc, 'The Minstrel sent you? Then prove you know what a rune is made of. In Lufaise Meadows grows a Stranger Flower. Bring me one of its petals.')
    elseif step == 2 then
        say(player, npc, 'The Stranger Flower grows in Lufaise Meadows. Bring me a petal.')
    elseif step == 3 then
        player:setCharVar(RUN_AF1, 4)
        say(player, npc, 'A Yahse wildflower petal... yes, this is it. Give me some time to work it into something worthy. Go, and come back to me.')
        note(player, 'Leave South Gustaberg and come back, then talk to Varado.')
    elseif step == 4 then
        say(player, npc, 'Not yet. Come back a little later.')
    elseif step == 5 then
        if npcUtil.giveItem(player, item.RUNEIST_MITONS) then
            player:setCharVar(RUN_AF1, 6)
            say(player, npc, 'Here. The petal\'s essence is woven into these mitons. Next, find Caida in East Ronfaure: he knows the old runes better than anyone.')
        end
    else
        say(player, npc, 'Caida waits in East Ronfaure. He\'ll teach you more than I can.')
    end
end

local function strangerFlower(player, npc)
    if player:getCharVar(RUN_AF1) == 2 then
        player:setCharVar(RUN_AF1, 3)
        note(player, 'You pluck a Yahse wildflower petal from the Stranger Flower.')
    else
        note(player, 'A strange flower sways in the breeze.')
    end
end

-----------------------------------
-- Rune Fencer AF2-4
-----------------------------------
local function caida(player, npc)
    local step  = player:getCharVar(RUN_AF234)
    local runes = player:getCharVar(RUN_RUNES)

    if not isJob(player, xi.job.RUN, AF_LEVEL) or player:getCharVar(RUN_AF1) < 6 then
        say(player, npc, 'The runes of old do not speak to just anyone.')
    elseif step == 0 then
        player:setCharVar(RUN_AF234, 1)
        say(player, npc, 'Varado\'s student? Let me think on what you are ready for. Come back to me in a while.')
        note(player, 'Leave East Ronfaure and come back, then talk to Caida.')
    elseif step == 1 then
        say(player, npc, 'Still thinking. Come back in a while.')
    elseif step == 2 then
        player:setCharVar(RUN_AF234, 3)
        say(player, npc, 'Three runes, three trials. Power: a beast guards a ??? near the stone monument in Rolanberry Fields. ' ..
            'Wisdom: a cipher waits at the old tree near the Luck Rune in Batallia Downs. ' ..
            'Courage: a ??? deep in Monastic Cavern. Bring me proof of all three.')
    elseif step == 3 then
        if runes == RUNE_POWER + RUNE_WISDOM + RUNE_COURAGE then
            if player:getFreeSlotsCount() < 3 then
                say(player, npc, 'Make room for three pieces of armor first.')
                return
            end

            npcUtil.giveItem(player, { item.RUNEIST_BOTTES, item.RUNEIST_TROUSERS, item.RUNEIST_COAT })
            player:setCharVar(RUN_AF234, 4)
            say(player, npc, 'Power, wisdom and courage. You have earned these. One trial remains: seek Babus in the Eastern Altepa Desert, near the outpost.')
        else
            local missing = {}
            if not hasBit(runes, RUNE_POWER) then table.insert(missing, 'Power (Rolanberry Fields)') end
            if not hasBit(runes, RUNE_WISDOM) then table.insert(missing, 'Wisdom (Batallia Downs)') end
            if not hasBit(runes, RUNE_COURAGE) then table.insert(missing, 'Courage (Monastic Cavern)') end
            say(player, npc, 'Still missing: ' .. table.concat(missing, ', ') .. '.')
        end
    else
        say(player, npc, 'Babus awaits you in the Eastern Altepa Desert.')
    end
end

local runeNm = {} -- the Rolanberry NM, while it is up

local function runeOfPowerQm(player, npc)
    if player:getCharVar(RUN_AF234) ~= 3 or hasBit(player:getCharVar(RUN_RUNES), RUNE_POWER) then
        note(player, 'There is nothing out of the ordinary here.')
        return
    end

    if player:getCharVar(RUN_NM) == 1 then
        player:setCharVar(RUN_RUNES, player:getCharVar(RUN_RUNES) + RUNE_POWER)
        note(player, 'You fill a flask with fruiserum from the ???. (Rune of Power)')
        return
    end

    if runeNm.mob and runeNm.mob:isAlive() then
        note(player, 'The guardian is already here!')
        return
    end

    local zone = player:getZone()
    local mob  = zone:insertDynamicEntity({
        objtype              = xi.objType.MOB,
        name                 = 'levi_Rune_Guardian',
        packetName           = 'Fruiserum Warden',
        x                    = npc:getXPos() + 3,
        y                    = npc:getYPos(),
        z                    = npc:getZPos() + 3,
        rotation             = 0,
        groupId              = 1757, -- Goobbue_Farmer
        groupZoneId          = xi.zone.ROLANBERRY_FIELDS,
        minLevel             = 62,
        maxLevel             = 62,
        releaseIdOnDisappear = true,
    })

    if not mob then
        note(player, 'Nothing happens. (The guardian could not appear.)')
        return
    end

    mob:setSpawn(npc:getXPos() + 3, npc:getYPos(), npc:getZPos() + 3, 0)
    mob:setMobMod(xi.mobMod.NO_DROPS, 1)
    mob:setLocalVar('[levi]Owner', player:getID())
    mob:addListener('DEATH', 'LEVI_RUNE_GUARDIAN_DEATH', function(mb, killer)
        local owner = GetPlayerByID(mb:getLocalVar('[levi]Owner'))
        if owner then
            owner:setCharVar(RUN_NM, 1)
            owner:printToPlayer('The guardian falls. Touch the ??? again.', xi.msg.channel.SYSTEM_3)
        end
    end)
    mob:spawn()
    mob:updateClaim(player)
    runeNm.mob = mob
end

local function runeOfWisdomQm(player, npc)
    if player:getCharVar(RUN_AF234) ~= 3 or hasBit(player:getCharVar(RUN_RUNES), RUNE_WISDOM) then
        note(player, 'There is nothing out of the ordinary here.')
        return
    end

    -- A Caesar cipher (each letter moved 3 back): "TRADE ME A ROLANBERRY"
    note(player, 'Runes are carved into the bark: "WUDGH PH D URODQEHUUB". Below: "Each letter, three steps back."')
end

local function runeOfWisdomTrade(player, npc, trade)
    if
        player:getCharVar(RUN_AF234) == 3 and
        not hasBit(player:getCharVar(RUN_RUNES), RUNE_WISDOM) and
        npcUtil.tradeHasExactly(trade, item.ROLANBERRY)
    then
        player:confirmTrade()
        player:setCharVar(RUN_RUNES, player:getCharVar(RUN_RUNES) + RUNE_WISDOM)
        note(player, 'The runes glow and fade. The cipher is solved. (Rune of Wisdom)')
    end
end

local function runeOfCourageQm(player, npc)
    if player:getCharVar(RUN_AF234) ~= 3 or hasBit(player:getCharVar(RUN_RUNES), RUNE_COURAGE) then
        note(player, 'There is nothing out of the ordinary here.')
        return
    end

    player:setCharVar(RUN_RUNES, player:getCharVar(RUN_RUNES) + RUNE_COURAGE)
    note(player, 'You find a frost-encrusted flame gem. (Rune of Courage)')
end

-----------------------------------
-- Rune Fencer AF5
-----------------------------------
local function babusTrigger(player, npc)
    if not isJob(player, xi.job.RUN, AF5_LEVEL) or player:getCharVar(RUN_AF234) < 4 then
        say(player, npc, 'The desert has no patience for the unproven.')
    elseif player:getCharVar(RUN_AF5) == 1 then
        say(player, npc, 'Wear the bandeau with pride, Rune Fencer.')
    else
        say(player, npc, 'Caida sent you for the final trial. Show me the seals of the four beasts: Byakko, Genbu, Seiryu and Suzaku. Trade them to me; I only need to see them.')
    end
end

local function babusTrade(player, npc, trade)
    if
        isJob(player, xi.job.RUN, AF5_LEVEL) and
        player:getCharVar(RUN_AF234) >= 4 and
        player:getCharVar(RUN_AF5) == 0 and
        trade:hasItemQty(item.SEAL_OF_BYAKKO, 1) and
        trade:hasItemQty(item.SEAL_OF_GENBU, 1) and
        trade:hasItemQty(item.SEAL_OF_SEIRYU, 1) and
        trade:hasItemQty(item.SEAL_OF_SUZAKU, 1)
    then
        -- The seals are not taken: the trade is not confirmed, so they stay with the player.
        if npcUtil.giveItem(player, item.RUNEIST_BANDEAU) then
            player:setCharVar(RUN_AF5, 1)
            say(player, npc, 'All four. Keep them; they are yours. And take this: the Runeist Bandeau. Your training is complete.')
        end
    end
end

-----------------------------------
-- Geomancer AF (Drunk Taru)
-----------------------------------
local geoSteps =
{
    { ask = 'Bring me a Pearlscale. ...Or a Bibiki Urchin, hic, those are just as good.',
      items = { item.PEARLSCALE, item.BIBIKI_URCHIN }, reward = item.GEOMANCY_SANDALS },
    { ask = 'Next, hic, a Seal of Byakko.',
      items = { item.SEAL_OF_BYAKKO }, reward = item.GEOMANCY_MITAINES },
    { ask = 'Now bring me a Siren\'s Tear. There\'s a ??? by the river in North Gustaberg. Touch it bare-handed: no weapon, no shield.',
      items = { item.SIRENS_TEAR }, reward = item.GEOMANCY_GALERO },
    { ask = 'Oil-Soaked Cloth, that\'s what I need. ...A Square of Velvet Cloth would do too, hic.',
      items = { item.OIL_SOAKED_CLOTH, item.VELVET_CLOTH }, reward = item.GEOMANCY_PANTS },
    { ask = 'Last one. Go beat the Sandworm and come back a Sandworm Wrangler. Then talk to me.',
      title = xi.title.SANDWORM_WRANGLER, reward = item.GEOMANCY_TUNIC },
}

local function geoLevel(step)
    return step == 5 and AF5_LEVEL or AF_LEVEL
end

local function drunkTaruTrigger(player, npc)
    local done = player:getCharVar(GEO_AF)
    local step = geoSteps[done + 1]

    if not step then
        say(player, npc, 'Hic. Look at you, all dressed up. The earth sings for you now.')
        return
    end

    if not isJob(player, xi.job.GEO, geoLevel(done + 1)) then
        say(player, npc, 'Hic... You don\'t have the look of a Geomancer. Or I\'m seeing double.')
        return
    end

    if step.title and player:hasTitle(step.title) then
        if npcUtil.giveItem(player, step.reward) then
            player:setCharVar(GEO_AF, done + 1)
            for _, spellId in ipairs(GEO_AF_SPELLS) do
                player:addSpell(spellId)
            end

            say(player, npc, 'A real Sandworm Wrangler! Take the tunic, and these: the songs of Haste and Frailty, for both Indi- and Geo-. Hic!')
            note(player, 'You learned Indi-Haste, Geo-Haste, Indi-Frailty and Geo-Frailty.')
        end
    else
        say(player, npc, step.ask)
    end
end

local function drunkTaruTrade(player, npc, trade)
    local done = player:getCharVar(GEO_AF)
    local step = geoSteps[done + 1]

    if not step or not step.items or not isJob(player, xi.job.GEO, geoLevel(done + 1)) then
        return
    end

    for _, itemId in ipairs(step.items) do
        if npcUtil.tradeHasExactly(trade, itemId) then
            if npcUtil.giveItem(player, step.reward) then
                player:confirmTrade()
                player:setCharVar(GEO_AF, done + 1)
                say(player, npc, 'That\'s the stuff! Here, take this. Talk to me again for the next one.')
            end

            return
        end
    end
end

local function sirensTearQm(player, npc)
    if player:getCharVar(GEO_AF) ~= 2 or player:getMainJob() ~= xi.job.GEO then
        note(player, 'The river murmurs softly.')
        return
    end

    if player:getEquipID(xi.slot.MAIN) ~= 0 or player:getEquipID(xi.slot.SUB) ~= 0 then
        note(player, 'Something glints in the water, but it slips away from your armed hands.')
        return
    end

    if player:hasItem(item.SIRENS_TEAR) then
        note(player, 'You already have a Siren\'s Tear.')
        return
    end

    npcUtil.giveItem(player, item.SIRENS_TEAR)
end

-----------------------------------
-- Where everything stands
-----------------------------------
local spawns =
{
    RuLude_Gardens        = { { name = 'levi_West_Minstrel', packetName = 'West Minstrel', look = look(5, 3), x = 6.5, y = 3.1, z = 115.5, rot = 223, onTrigger = westMinstrel } },
    South_Gustaberg       = { { name = 'levi_Varado', packetName = 'Varado', look = look(3, 1), x = 575.0, y = 1.0, z = -315.0, rot = 64, onTrigger = varado } },
    Lufaise_Meadows       = { { name = 'levi_Stranger_Flower', packetName = 'Stranger Flower', look = QM_LOOK, x = 213.0, y = -21.9, z = 339.0, rot = 0, onTrigger = strangerFlower } },
    East_Ronfaure         = { { name = 'levi_Caida', packetName = 'Caida', look = look(7, 3), x = 298.5, y = 4.0, z = -455.0, rot = 64, onTrigger = caida } },
    Rolanberry_Fields     = { { name = 'levi_Rune_of_Power', packetName = '???', look = QM_LOOK, x = 358.0, y = -34.9, z = -395.0, rot = 0, onTrigger = runeOfPowerQm } },
    Batallia_Downs        = { { name = 'levi_Aged_Arbor', packetName = '???', look = QM_LOOK, x = -358.0, y = -12.2, z = 160.0, rot = 0, onTrigger = runeOfWisdomQm, onTrade = runeOfWisdomTrade } },
    Monastic_Cavern       = { { name = 'levi_Rune_of_Courage', packetName = '???', look = QM_LOOK, x = 165.8, y = -2.1, z = -19.3, rot = 0, onTrigger = runeOfCourageQm } },
    Eastern_Altepa_Desert = { { name = 'levi_Babus', packetName = 'Babus', look = look(2, 8), x = -255.0, y = 8.5, z = -250.0, rot = 64, onTrigger = babusTrigger, onTrade = babusTrade } },
    Bibiki_Bay            = { { name = 'levi_Drunk_Taru', packetName = 'Drunk Taru', look = look(4, 5), x = -390.0, y = -2.8, z = -382.0, rot = 64, onTrigger = drunkTaruTrigger, onTrade = drunkTaruTrade } },
    North_Gustaberg       = { { name = 'levi_River_QM', packetName = '???', look = QM_LOOK, x = 312.0, y = 1.5, z = 212.0, rot = 0, onTrigger = sirensTearQm } },
}

for zoneName, list in pairs(spawns) do
    local entries = list

    m:addOverride('xi.zones.' .. zoneName .. '.Zone.onInitialize', function(zone)
        super(zone)

        for _, def in ipairs(entries) do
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
                    onTrade    = def.onTrade,
                })
            end)

            if not ok then
                print('[levi_af_quests] ' .. zoneName .. ' ' .. def.packetName .. ': ' .. tostring(err))
            end
        end
    end)
end

-- "Zone out and back": entering the zone again moves the waiting step on.
m:addOverride('xi.zones.South_Gustaberg.Zone.onZoneIn', function(player, prevZone)
    if player:getCharVar(RUN_AF1) == 4 and prevZone ~= xi.zone.SOUTH_GUSTABERG then
        player:setCharVar(RUN_AF1, 5)
    end

    return super(player, prevZone)
end)

m:addOverride('xi.zones.East_Ronfaure.Zone.onZoneIn', function(player, prevZone)
    if player:getCharVar(RUN_AF234) == 1 and prevZone ~= xi.zone.EAST_RONFAURE then
        player:setCharVar(RUN_AF234, 2)
    end

    return super(player, prevZone)
end)
