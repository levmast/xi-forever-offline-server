# levi's server customizations

Changes kept out of the way of launcher updates, server updates and upstream merges.
Nothing upstream ships `modules/levi`, so a merge never touches these files.
Reference: https://www.bg-wiki.com/ffxi/CatsEyeXI_Systems/Jobs

## What is here

| File | What it does |
|---|---|
| `settings/expansions.lua` | Turns on Wings of the Goddess (`main.ENABLE_WOTG = 1`), Explorer Moogles (`EXPLORER_MOOGLE_LV = 10`), and marks the account as owning WotG and SoA for the client (`login.WINGS_OF_THE_GODDESS`, `login.SEEKERS_OF_ADOULIN`). Adoulin itself stays off. |
| `../../settings/zz_levi.lua` | One line that runs the file above. The server loads every `settings/*.lua` in name order, so it runs after the launcher's generated `main.lua` / `login.lua` and wins. |
| `sql/levi_jobs.sql` | SCH Stratagems: 5 charges at 75 (CatsEye table). GEO/RUN job abilities and spells lose the SOA content tag. CatsEye spell levels: Crusade, Indi/Geo-Haste and Indi/Geo-Frailty at 74. |
| `data/skills.yaml` | DNC gets Club skill at rank E. |
| `data/traits.yaml` | GEO/RUN traits lose the SOA content tag. |
| `data/zones/*/npcs.yaml` | The Geomantic Reservoirs in the old zones (22 zones, 24 reservoirs) work without SoA. |
| `lua/new_jobs.lua` | GEO and RUN unlocks, plus Volgoi and Sylvie in Ru'Lude Gardens next to Maat. |
| `lua/af_quests.lua` | GEO and RUN artifact quests (CatsEye steps, chat dialogue, NPCs and ??? added by the module). The route is at the top of the file. |
| `sql/levi_af_armor.sql` | The base Runeist and Geomancy pieces become level 75 gear with CatsEye's stats. |
| `lua/festival_moogles.lua` | Sunbreeze Festival (August) and Celestial Nights (July 1-14) moogles in the six town areas the Doll Festival uses, selling swimsuits, yukata, happi, Agent/Starlet outfits and fans. They follow the launcher's Seasonal events setting and its Sunbreeze Festival / Celestial Nights switches (events_config.lua keys `sunbreeze`, `celestial`). Talk again for the next page. |

`modules/init.txt` lists `levi/lua` and `levi/sql`; either line also turns on `levi/data`.

## How to unlock the jobs

- **Scholar**: retail quest "A Little Knowledge", Erlene in The Eldieme Necropolis (S). Needs a level 30+ job and the past (Cavernous Maws).
- **Dancer**: retail quest "Lakeside Minuet", Laila in Upper Jeuno. Needs a level 30+ job; part of it is in Jugner Forest (S).
- **Geomancer**: beat Maat (Shattering Stars) as 6 different jobs, then talk to Maat. Gives the job, Plate of Indi-Poison and Matre Bell.
- **Rune Fencer**: same 6-job requirement, then talk to Volgoi next to Maat. Gives the job and Scroll of Foil; Volgoi then sells Foil and Crusade.
- **Sylvie** (next to Maat) sells Indi- plates and -ra scrolls in two pages (talk again to switch). Geo- spells come from Geomantic Reservoirs once you know the Indi- spell.
- The 6-job count is `MAAT_JOBS_NEEDED` at the top of `lua/new_jobs.lua`. Shop prices are `price()` there.

## After changing anything

- Lua, settings or data: restart the server.
- SQL: run `sql/levi_jobs.sql` into the database once (dbtool also re-applies it after a full database update).

## Committing

`settings/*.lua` is git-ignored, so add the stub with `git add -f settings/zz_levi.lua`.
If it is ever lost, recreate it with the line `dofile('modules/levi/settings/expansions.lua')`.

## Not done yet (CatsEye has these)

- GEO Cardinal Chant rework (direction-based affinity).
- The custom LB5 quest for COR/PUP/DNC/SCH/GEO/RUN (the server's Shattering Stars only takes the original 15 jobs; the level cap is per character, so do it on one of those).
- Runeist Bottes' "Pflug +10": the server's Pflug ability doesn't read that gear stat yet.
- Pearlscale and Oil-Soaked Cloth have no source here, so the Drunk Taru also takes a Bibiki Urchin and a Square of Velvet Cloth.
