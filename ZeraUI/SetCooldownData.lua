-- Set identifiers, effect IDs and timing facts derived from user-supplied
-- Cooldowns (g4rr3t, nogetrandom, B7TxSpeed) and ExoY's ProcSet Timer 2.14.0.
-- Only declarative facts; the tracker/UI below are independent Zera UI implementations.
-- Durations and cooldowns are milliseconds. Client-patch changes may require updates.
ZeraUISetCatalog={passive={
    [270]=true, -- Slimecraw
    [694]=true, -- Velothi Ur-Mage's Amulet
},pending={
    ["merciless charge"]={effect=true,duration=18000},
    ["corpseburster"]={cd=500,results={"ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE","ACTION_RESULT_BLOCKED_DAMAGE"}},
},byName={
    -- Resource trackers and additional reference mythics; not fake cooldowns.
    ["coral riptide"]={ids={172646},power="STAMINA",resourceSide=true,maxBonus=600,cap=.50,icon="/esoui/art/icons/u34_vtrial_meta.dds"},
    ["bahsei's mania"]={ids={154691},power="MAGICKA",resourceSide=true,maxBonus=15,cap=.50,percent=true,icon="/esoui/art/icons/achievement_u30_vtrial_b2_hardmode.dds"},
    ["automated defense"]={ids={93444},power="ULTIMATE",perUltimate=10,effect=true,icon="/esoui/art/icons/ability_buff_major_aegis.dds"},
    ["inventor's guard"]={ids={93125},power="ULTIMATE",perUltimate=10,effect=true,icon="/esoui/art/icons/ability_buff_major_aegis.dds"},
    ["master architect"]={ids={93120},power="ULTIMATE",perUltimate=10,effect=true,icon="/esoui/art/icons/ability_buff_major_slayer.dds"},
    ["war machine"]={ids={93442},power="ULTIMATE",perUltimate=10,effect=true,icon="/esoui/art/icons/ability_buff_major_slayer.dds"},
    ["saxhleel champion"]={ids={154830},power="ULTIMATE",perUltimate=15,effect=true,icon="/esoui/art/icons/ability_buff_major_force.dds"},
    ["jorvuld's guidance"]={ids={},modifier=true,icon="/esoui/art/icons/ability_buff_major_protection.dds"},
    ["belharza's band"]={ids={163376},effect=true,stacks=true,duration=10000,icon="/esoui/art/icons/mythic_ring_belharzas_band.dds"},
    ["death dealer's fete"]={ids={155176},effect=true,stacks=true,icon="/esoui/art/icons/antiquities_u30_mythic_ring02.dds"},
    ["harpooner's wading kilt"]={ids={155150},effect=true,stacks=true,duration=20000,icon="/esoui/art/icons/gear_kothringikilt_a.dds"},
    ["thrassian stranglers"]={ids={136123},effect=true,stacks=true,icon="/esoui/art/icons/achievement_su_karnwasten_groupevent.dds"},
    ["esoteric environment greaves"]={ids={193411},power="STAMINA",threshold=.50,above=true,countProcs=true,results={"ACTION_RESULT_POWER_DRAIN"},icon="/esoui/art/icons/gear_dwemerharshconditions_legs_a.dds"},
    ["pearls of ehlnofey"]={ids={147462},power="HIGHEST",threshold=.50,countProcs=true,results={"ACTION_RESULT_POWER_ENERGIZE"},icon="/esoui/art/icons/antiquities_ornate_necklace_3.dds"},
    ["spaulder of ruin"]={ids={163359},toggle="self",recipients={163401},icon="/esoui/art/icons/gear_razorhorndaedric_shoulder_a.dds"},
    ["bloodlord's embrace"]={ids={139903},toggle="target"},
    ["powerful assault"]={ids={61771},results={"ACTION_RESULT_EFFECT_GAINED"},duration=15000,icon="/esoui/art/icons/ability_healer_019.dds"},
    ["spectre's eye"]={ids={69685},effect=true},
    ["meritorious service"]={ids={65706},results={"ACTION_RESULT_EFFECT_GAINED"},duration=20000},
    ["dov-rha sabatons"]={ids={172732},effect=true,stacks=true,cd=10000,duration=4000,trigger=172739,icon="/esoui/art/icons/gear_dragonorigin_feet_a.dds"},
    -- 252048 is the enemy mark; 252050 is the related self buff, not a new mark.
    ["huntsman's warmask"]={ids={252048,252050},mark=true,cd=10000,duration=60000,icon="/esoui/art/icons/u48_mythic_collect_1.dds"},
    ["sea-serpent's coil"]={ids={172865},results={"ACTION_RESULT_EFFECT_GAINED"},duration=10000,icon="/esoui/art/icons/u34_mythic_sea-serpents_coil.dds"},
    ["hex siphon"]={ids={147675},effect=true,stacks=true,duration=8000},
    ["kinras's wrath"]={ids={150750},effect=true,stacks=true,duration=5000,icon="/esoui/art/icons/collectible_flame_skin003.dds"},
    ["mechanical acuity"]={ids={99204},effect=true,stacks=true,cd=25000,duration=4000,trigger=164087,icon="/esoui/art/icons/ability_debuff_levitate.dds"},
    ["spriggan's vigor"]={ids={167058},effect=true,stacks=true,duration=5000,icon="/esoui/art/icons/quest_spirit_001.dds"},
    ["tzogvin's warband"]={ids={116742},effect=true,stacks=true,duration=5000},
    ["armor master"]={ids={61870},results={"ACTION_RESULT_EFFECT_GAINED"},duration=10000,icon="/esoui/art/icons/ability_warrior_033.dds"},
    ["clever alchemist"]={ids={75746},results={"ACTION_RESULT_EFFECT_GAINED"},duration=20000,icon="/esoui/art/icons/ability_rogue_033.dds"},
    ["diamond's victory"]={ids={154571},results={"ACTION_RESULT_EFFECT_GAINED"},duration=5000,icon="/esoui/art/icons/ability_rogue_042.dds"},
    ["highland sentinel"]={ids={219681},effect=true,stacks=true,icon="/esoui/art/icons/ability_rogue_042.dds"},
    ["morkuldin"]={ids={71671},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=15000},
    ["tharriker's strike"]={ids={219674},results={"ACTION_RESULT_EFFECT_GAINED"},cd=1000,duration=4000,icon="/esoui/art/icons/ability_buff_major_berserk.dds"},
    ["ansuul's torment"]={ids={194105},results={"ACTION_RESULT_EFFECT_GAINED"},duration=30000,icon="/esoui/art/icons/ability_warrior_028.dds"},
    ["arms of relequen"]={ids={107203},effect=true,stacks=true,targetStacks=true,duration=5000},
    ["berserking warrior"]={ids={50978},effect=true,stacks=true,duration=5000},
    ["claw of yolnahkriin"]={ids={121878},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,icon="/esoui/art/icons/ability_buff_minor_courage.dds"},
    ["defending warrior"]={ids={50992},results={"ACTION_RESULT_DAMAGE"},cd=5000,icon="/esoui/art/icons/ability_sorcerer_boundless_storm.dds"},
    ["eternal warrior"]={ids={127236},results={"ACTION_RESULT_POWER_ENERGIZE"},cd=60000,icon="/esoui/art/icons/gear_yokudan_heavy_head_a.dds"},
    ["kazpian's cruel signet"]={ids={241097},effect=true,stacks=true,duration=6000,icon="/esoui/art/icons/ability_death_recap_ithelia_melee.dds"},
    ["kyne's wind"]={ids={137995,136098},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/ability_healer_015.dds"},
    ["mantle of siroria"]={ids={110118},effect=true,stacks=true,duration=5000,icon="/esoui/art/icons/ability_mage_010.dds"},
    ["pillager's profit"]={ids={172056},results={"ACTION_RESULT_EFFECT_GAINED"},cd=45000,icon="/esoui/art/icons/ability_healer_030.dds"},
    ["roar of alkosh"]={ids={78835,75753},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000},
    ["roaring opportunist"]={ids={137986,135923},results={"ACTION_RESULT_EFFECT_GAINED"},cd=22000,apiDuration=true,opportunist=true,icon="/esoui/art/icons/achievement_vvardenfel_061.dds"},
    ["rush of agony"]={ids={159279},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,icon="/esoui/art/icons/ability_dragonknight_005_b.dds"},
    ["slivers of the null arca"]={ids={220790},effect=true,stacks=true,duration=10000,icon="/esoui/art/icons/justice_stolen_unique_ideal_masters_shard.dds"},
    ["stone-talker's oath"]={ids={154783},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=10000,icon="/esoui/art/icons/u30_trial_soullink.dds"},
    ["sul-xan's torment"]={ids={154737},results={"ACTION_RESULT_EFFECT_GAINED"},duration=30000,ghost=157738,icon="/esoui/art/icons/u30_trial_soulrip.dds"},
    ["test of resolve"]={ids={194172,194173},results={"ACTION_RESULT_EFFECT_GAINED"},cd=45000,duration=10000,apiDuration=true,icon="/esoui/art/icons/ability_warrior_028.dds"},
    ["tooth of lokkestiiz"]={ids={93109},results={"ACTION_RESULT_EFFECT_GAINED"},cd=16000,duration=16000},
    ["vestment of olorime"]={ids={107141,109084},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=5000,icon="/esoui/art/icons/ability_buff_major_courage.dds"},
    ["voidcaller"]={ids={147141},effect=true,stacks=true,cd=10000,duration=5000,trigger=147140,icon="/esoui/art/icons/ability_mage_038.dds"},
    ["vrol's command"]={ids={93123,135926},results={"ACTION_RESULT_EFFECT_GAINED"},cd=21000,duration=12000,icon="/esoui/art/icons/ability_buff_major_aegis.dds"},
    ["whorl of the depths"]={ids={172671},results={"ACTION_RESULT_EFFECT_GAINED"},cd=18000,duration=8000,icon="/esoui/art/icons/death_recap_cold_aoe.dds"},
    ["yandir's might"]={ids={135950},effect=true,stacks=true,cd=15000,duration=15000,trigger=135951,icon="/esoui/art/icons/ability_warrior_028.dds"},
    ["aegis caller"]={ids={133493},results={"ACTION_RESULT_EFFECT_GAINED"},cd=12000,icon="/esoui/art/icons/achievement_u25_dun2_flavor_boss_3b.dds"},
    ["arkasis's genius"]={ids={142660},results={"ACTION_RESULT_EFFECT_GAINED"},cd=30000,icon="/esoui/art/icons/consumable_potion_012_type_002.dds"},
    ["arkay's charity"]={ids={234295},results={"ACTION_RESULT_EFFECT_GAINED"},cd=9000,targetTracking=true,icon="/esoui/art/icons/gear_breton_light_head_d.dds"},
    ["armor of truth"]={ids={86070},results={"ACTION_RESULT_EFFECT_GAINED"},duration=10000,icon="/esoui/art/icons/ability_debuff_offbalance.dds"},
    ["bani's torment"]={ids={133292},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,icon="/esoui/art/icons/gear_icereachhvy_head_a.dds"},
    ["burning spellweave"]={ids={61459},results={"ACTION_RESULT_EFFECT_GAINED"},cd=12000,duration=8000,icon="/esoui/art/icons/ability_destructionstaff_007.dds"},
    ["caluurion's legacy"]={ids={102060,102032},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/death_recap_fire_ranged.dds"},
    ["cinders of anthelmir"]={ids={214899},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,icon="/esoui/art/icons/death_recap_fire_aoe.dds"},
    ["crimson oath's rive"]={ids={159291},results={"ACTION_RESULT_EFFECT_GAINED"},cd=12000,icon="/esoui/art/icons/u29_dun1_ability_a.dds"},
    ["crimson twilight"]={ids={141638},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,duration=2000,icon="/esoui/art/icons/mh_jailer_blood_pools.dds"},
    ["crusader"]={ids={49220},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,icon="/esoui/art/icons/ability_warrior_017.dds"},
    ["defiler"]={ids={93308},results={"ACTION_RESULT_EFFECT_GAINED"},cd=5000,icon="/esoui/art/icons/death_recap_poison_melee.dds"},
    ["dragon's defilement"]={ids={126682},results={"ACTION_RESULT_EFFECT_GAINED"},cd=5000},
    ["drake's rush"]={ids={150974},results={"ACTION_RESULT_EFFECT_GAINED"},cd=18000,duration=12000,icon="/esoui/art/icons/ability_buff_major_heroism.dds"},
    ["essence thief"]={ids={67324},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=10000,icon="/esoui/art/icons/ability_warrior_012.dds"},
    ["flame blossom"]={ids={99144},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/ability_ava_siege_lancer_flame.dds"},
    ["fledgling's nest"]={ids={236355},results={"ACTION_RESULT_EFFECT_GAINED"},duration=10000,icon="/esoui/art/icons/scribing_gryphonquest.dds"},
    ["glacial guardian"]={ids={167114},results={"ACTION_RESULT_EFFECT_GAINED"},cd=12000,icon="/esoui/art/icons/ability_mage_041.dds"},
    ["gryphon's reprisal"]={ids={167043},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,icon="/esoui/art/icons/achievement_trial_cr_flavor_3.dds"},
    ["hand of mephala"]={ids={84357},results={"ACTION_RESULT_EFFECT_GAINED"},cd=5000,icon="/esoui/art/icons/ability_undaunted_003.dds"},
    ["heroic unity"]={ids={236882},results={"ACTION_RESULT_EFFECT_GAINED"},cd=1000,duration=6000,icon="/esoui/art/icons/ability_buff_major_heroism.dds"},
    ["hollowfang thirst"]={ids={126924},results={"ACTION_RESULT_EFFECT_GAINED"},cd=9000,icon="/esoui/art/icons/ability_restorationstaff_003_a.dds"},
    ["icy conjuror"]={ids={117666},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=10000},
    ["ironblood"]={ids={97627},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=10000,icon="/esoui/art/icons/u15dlc_bullet_5220.dds"},
    ["jerensi's bladestorm"]={ids={235746},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=5000,icon="/esoui/art/icons/u45_ability_dun1_ironteeth.dds"},
    ["lucilla's windshield"]={ids={235885},results={"ACTION_RESULT_EFFECT_GAINED"},duration=10000,icon="/esoui/art/icons/ability_warrior_017.dds"},
    ["magicka furnace"]={ids={34813},results={"ACTION_RESULT_POWER_ENERGIZE"},cd=30000,icon="/esoui/art/champion/champion_points_magicka_icon-hud.dds"},
    ["noble duelist's silks"]={ids={34373},results={"ACTION_RESULT_EFFECT_GAINED"},cd=12000,duration=15000,icon="/esoui/art/icons/ability_rogue_019.dds"},
    ["noxious boulder"]={ids={236745},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,icon="/esoui/art/icons/death_recap_poison_aoe.dds"},
    ["pillar of nirn"]={ids={97714},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000},
    ["scathing mage"]={ids={67288},results={"ACTION_RESULT_EFFECT_GAINED"},cd=5000,duration=5000},
    ["scavenging demise"]={ids={116954},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=2000,icon="/esoui/art/icons/achievement_vvardenfel_005.dds"},
    ["sergeant's mail"]={ids={176055},effect=true,stacks=true,duration=5000,icon="/esoui/art/icons/ability_warrior_012.dds"},
    ["shroud of the lich"]={ids={57164},results={"ACTION_RESULT_EFFECT_GAINED"},cd=60000,icon="/esoui/art/champion/champion_points_magicka_icon-hud.dds"},
    ["storm master"]={ids={70298},results={"ACTION_RESULT_EFFECT_GAINED"},cd=5000,duration=8000,icon="/esoui/art/icons/death_recap_shock_melee.dds"},
    ["tarnished nightmare"]={ids={214520},results={"ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE","ACTION_RESULT_BLOCKED_DAMAGE","ACTION_RESULT_DODGED"},cd=8000},
    ["trappings of invigoration"]={ids={101970},results={"ACTION_RESULT_POWER_ENERGIZE"},cd=45000,icon="/esoui/art/champion/champion_points_stamina_icon-hud.dds"},
    ["turning tide"]={ids={167350},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=10000,release=167062,releaseDuration=10000,icon="/esoui/art/icons/ability_mage_037.dds"},
    ["vandorallen's resonance"]={ids={235835},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,icon="/esoui/art/icons/death_recap_shock_dot_heavy.dds"},
    ["vestments of the warlock"]={ids={57163},results={"ACTION_RESULT_POWER_ENERGIZE"},cd=45000,icon="/esoui/art/champion/champion_points_magicka_icon-hud.dds"},
    ["z'en's redress"]={ids={126597},zen=true,icon="/esoui/art/icons/ability_healer_006.dds"},
    ["ayleid refuge"]={ids={219620},results={"ACTION_RESULT_EFFECT_GAINED"},duration=3000,icon="/esoui/art/icons/monster_storm_elemental_jolt_stone_001.dds"},
    ["dragonguard elite"]={ids={129407},effect=true,stacks=true,duration=5000,icon="/esoui/art/icons/achievement_u24_mainquest_5.dds"},
    ["briarheart"]={ids={71107},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=10000},
    ["grace of gloom"]={ids={106867},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,duration=10000,icon="/esoui/art/icons/ability_rogue_052.dds"},
    ["hide of the werewolf"]={ids={34508},results={"ACTION_RESULT_POWER_ENERGIZE"},cd=5000,icon="/esoui/art/icons/ability_werewolf_004_a.dds"},
    ["livewire"]={ids={79717},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,icon="/esoui/art/icons/death_recap_shock_aoe.dds"},
    ["macabre vintage"]={ids={219582},results={"ACTION_RESULT_EFFECT_GAINED"},cd=500,icon="/esoui/art/icons/ability_mage_065.dds"},
    ["seventh legion brute"]={ids={127271},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=15000,icon="/esoui/art/icons/ability_warrior_012.dds"},
    ["shadow of the red mountain"]={ids={97806},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,duration=1000,icon="/esoui/art/icons/death_recap_fire_ranged.dds"},
    ["unfathomable darkness"]={ids={99268},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=12000},
    ["way of martial knowledge"]={ids={127070},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,duration=5000,power="STAMINA",threshold=.50,martial=true,resourceSide=true,icon="/esoui/art/icons/ability_mage_044.dds"},
    ["way of fire"]={ids={52711},results={"ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE","ACTION_RESULT_BLOCKED_DAMAGE","ACTION_RESULT_DODGED"},cd=2000,icon="/esoui/art/icons/death_recap_fire_ranged.dds"},
    ["crest of cyrodiil"]={ids={111575},results={"ACTION_RESULT_HEAL"},cd=4000,icon="/esoui/art/icons/placeholder/icon_offensive_shieldsword_01.dds"},
    ["dark convergence"]={ids={159388},results={"ACTION_RESULT_EFFECT_GAINED"},cd=25000,icon="/esoui/art/icons/death_recap_magic_aoe.dds"},
    ["gorethief"]={ids={260047},effect=true,stacks=true,duration=30000,icon="/esoui/art/icons/achievement_u23_qualifiedblooddonor.dds"},
    ["hew and sunder"]={ids={166719},results={"ACTION_RESULT_EFFECT_GAINED"},cd=7000,icon="/esoui/art/icons/ability_warrior_014.dds"},
    ["hrothgar's chill"]={ids={159713},results={"ACTION_RESULT_EFFECT_GAINED"},cd=7000,icon="/esoui/art/icons/death_recap_cold_ranged.dds"},
    ["rallying cry"]={ids={166731},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,icon="/esoui/art/icons/ability_healer_005.dds"},
    ["snake in the stars"]={ids={188546},results={"ACTION_RESULT_EFFECT_GAINED"},cd=12000,duration=4000,icon="/esoui/art/icons/death_recap_poison_dot_base.dds"},
    ["steadfast hero"]={ids={113509},results={"ACTION_RESULT_EFFECT_GAINED"},cd=12000,duration=10000,icon="/esoui/art/icons/ability_buff_major_protection.dds"},
    ["the juggernaut"]={ids={142401},results={"ACTION_RESULT_EFFECT_GAINED"},cd=60000,duration=15000,icon="/esoui/art/icons/placeholder/icon_offensive_shieldsword_01.dds"},
    ["unleashed terror"]={ids={141204},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=10000,icon="/esoui/art/icons/death_recap_bleed.dds"},
    ["warrior's fury"]={ids={76950},effect=true,stacks=true,duration=5000},
    ["winter's respite"]={ids={135659},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/ability_mage_013.dds"},
    ["aetheric lancer"]={ids={224089},effect=true,stacks=true,duration=5000,icon="/esoui/art/icons/u42_dun1_death_challenge.dds"},
    ["archdruid devyric"]={ids={176813},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,icon="/esoui/art/icons/gear_terrorbear_head_a.dds"},
    ["balorgh"]={ids={111505},results={"ACTION_RESULT_EFFECT_GAINED"},duration=12000,icon="/esoui/art/icons/gear_undaunted_werewolfbehemoth_head_a.dds"},
    ["baron thirsk"]={ids={167739},results={"ACTION_RESULT_EFFECT_GAINED"},cd=25000,duration=6000,icon="/esoui/art/icons/gear_undgrievoustwilightv2_head_a.dds"},
    ["baron zaudrus"]={ids={152673},effect=true,stacks=true,consumeStacks=3,cd=1000,duration=10000,icon="/esoui/art/icons/gear_undredlord_head_a.dds"},
    ["bloodspawn"]={ids={59517},results={"ACTION_RESULT_EFFECT_GAINED"},cd=5000,icon="/esoui/art/icons/gear_undauntedgargoyle_head_a.dds"},
    ["chokethorn"]={ids={81069},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/gear_undaunted_strangler_heavy_head_a.dds"},
    ["domihaus"]={ids={97882},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=10000,icon="/esoui/art/icons/gear_undauntedminotaur_a.dds"},
    ["earthgore"]={ids={97855},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,duration=10000,icon="/esoui/art/icons/gear_undaunted_ironatronach_head_a.dds"},
    ["encratis's behemoth"]={ids={151033},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=12000,icon="/esoui/art/icons/gear_undfiregiant_head_a.dds"},
    ["engine guardian"]={ids={59522},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/gear_undaunteddwemer_head_a.dds"},
    ["euphotic gatekeeper"]={ids={176911},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,duration=2000,icon="/esoui/art/icons/gear_hadolid_head_a.dds"},
    ["grothdarr"]={ids={84504},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=5000,icon="/esoui/art/icons/gear_undauntedfleshatronach_head_a.dds"},
    ["grundwulf"]={ids={126529},results={"ACTION_RESULT_POWER_ENERGIZE"},cd=5000,icon="/esoui/art/icons/gear_undmfgrundwulf_helmet_a.dds"},
    ["iceheart"]={ids={80562},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,duration=6000,icon="/esoui/art/icons/gear_undauntedatronach_head_a.dds"},
    ["ilambris"]={ids={80527},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,duration=5000,icon="/esoui/art/icons/gear_undauntedxivilai_head_a.dds"},
    ["infernal guardian"]={ids={83405},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,duration=2000,icon="/esoui/art/icons/gear_undauntedlurcher_head_a.dds"},
    ["kargaeda"]={ids={167052},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,duration=8000,icon="/esoui/art/icons/gear_undgryphon_head_a.dds"},
    ["kjalnar's nightmare"]={ids={133505},effect=true,stacks=true,targetStacks=true,duration=5000,icon="/esoui/art/icons/gear_undbonecolossus_head_a.dds"},
    ["kra'gh"]={ids={80566},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,duration=2400,icon="/esoui/art/icons/gear_undaunteddreugh_head_a.dds"},
    ["lady thorn"]={ids={141905},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000},
    ["lord warden"]={ids={59587},results={"ACTION_RESULT_EFFECT_GAINED"},duration=10000,icon="/esoui/art/icons/gear_undauntedgrievoust_head_a.dds"},
    ["maarselok"]={ids={126941},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=4000,icon="/esoui/art/icons/death_recap_disease_melee.dds"},
    ["magma incarnate"]={ids={161527,159329},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=10000,icon="/esoui/art/icons/gear_undearthinvarnate_head_a.dds"},
    ["maw of the infernal"]={ids={59508},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=15000,icon="/esoui/art/icons/gear_undaunted_daedroth_head_a.dds"},
    ["molag kena"]={ids={66812},results={"ACTION_RESULT_EFFECT_GAINED"},duration=6000,icon="/esoui/art/icons/gear_undauntedclivia_head_a.dds"},
    ["mother ciannait"]={ids={133381},results={"ACTION_RESULT_EFFECT_GAINED"},cd=7000,duration=6000,icon="/esoui/art/icons/mask_icereach_a.dds"},
    ["nazaray"]={ids={167065},results={"ACTION_RESULT_EFFECT_GAINED"},cd=30000,icon="/esoui/art/icons/gear_undspriggan_head_a.dds"},
    ["nerien'eth"]={ids={59594},results={"ACTION_RESULT_EFFECT_GAINED"},cd=3000,icon="/esoui/art/icons/gear_undaunted_lich_head_a.dds"},
    ["nightflame"]={ids={59590},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=6000,icon="/esoui/art/icons/gear_undaunted_titan_head_a.dds"},
    ["nunatak"]={ids={167682},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=6000,icon="/esoui/art/icons/gear_undfrostatronachv2_head_a.dds"},
    ["orpheon the tactician"]={ids={236654},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,duration=2000,icon="/esoui/art/icons/death_recap_arcanist_tentacle.dds"},
    ["prior thierric"]={ids={159500},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=7000,icon="/esoui/art/icons/achievement_u30_oblivionportals30.dds"},
    ["scourge harvester"]={ids={59568},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,duration=6000,icon="/esoui/art/icons/gear_undauntedharvester_head_a.dds"},
    ["selene"]={ids={160839},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,duration=1300,icon="/esoui/art/icons/gear_undauntedspider_head_a.dds"},
    ["sellistrix"]={ids={80545},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,duration=1500,icon="/esoui/art/icons/gear_undauntedlamia_head_a.dds"},
    ["sentinel of rkugamz"]={ids={81036},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=9200,icon="/esoui/art/icons/gear_undauntedcenturion_head_a.dds"},
    ["shadowrend"]={ids={80954},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=15000,icon="/esoui/art/icons/gear_undauntedclannfear_head_a.dds"},
    ["spawn of mephala"]={ids={59497},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=10000,icon="/esoui/art/icons/gear_undauntedspiderdaedra_head_a.dds"},
    ["stone husk"]={ids={143032},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=5000,icon="/esoui/art/icons/gear_undstonehusk_head_a.dds"},
    ["stonekeeper"]={ids={116839},effect=true,stacks=true,consumeStacks=6,cd=14000,icon="/esoui/art/icons/gear_undauntedstonekeeper_head_a.dds"},
    ["stormfist"]={ids={80523},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,duration=3000,icon="/esoui/art/icons/gear_undauntedstormatronach_head_a.dds"},
    ["swarm mother"]={ids={84419},results={"ACTION_RESULT_EFFECT_GAINED"},cd=1000,icon="/esoui/art/icons/gear_undauntedgiantspider_head_a.dds"},
    ["the troll king"]={ids={80504},results={"ACTION_RESULT_EFFECT_GAINED"},duration=10000,icon="/esoui/art/icons/gear_undauntedtroll_head_a.dds"},
    ["thurvokun"]={ids={102093},results={"ACTION_RESULT_EFFECT_GAINED"},cd=16000,duration=8000,icon="/esoui/art/icons/gear_undaunted_fanglair_head_a.dds"},
    ["tremorscale"]={ids={80865},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,duration=15000,icon="/esoui/art/icons/gear_undauntedsuneripper_head_a.dds"},
    ["valkyn skoria"]={ids={59596},results={"ACTION_RESULT_EFFECT_GAINED"},cd=5000,icon="/esoui/art/icons/gear_undaunted_magma_head_a.dds"},
    ["velidreth"]={ids={80487},results={"ACTION_RESULT_EFFECT_GAINED"},cd=8000,icon="/esoui/art/icons/gear_undaunted_hoarvordaedra_head_a.dds"},
    ["pirate skeleton"]={ids={81675,83288,83287,98419,98420,98421},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,duration=15000,icon="/esoui/art/icons/event_witchfest_sacking_skelet.dds"},
    ["roksa the warped"]={ids={188146},effect=true,stacks=true,icon="/esoui/art/icons/achievement_u37_dun1_killmonstersa.dds"},
    ["soulcleaver"]={ids={211532},results={"ACTION_RESULT_EFFECT_GAINED"},duration=20000,icon="/esoui/art/icons/achievement_thievesguild_035.dds"},
    ["stonehulk domination"]={ids={248789},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=12000,icon="/esoui/art/icons/gear_voskronaguardianhvy_head_a.dds"},
    ["vykosa"]={ids={111354},results={"ACTION_RESULT_EFFECT_GAINED"},cd=15000,duration=8000,icon="/esoui/art/icons/gear_undvykosa_helmet_a.dds"},
    ["zaan"]={ids={110997},results={"ACTION_RESULT_EFFECT_GAINED"},cd=20000,duration=10000,icon="/esoui/art/icons/gear_undaunted_dragonpriest_head_a.dds"},
    ["chaotic whirlwind"]={ids={100474},effect=true,stacks=true,duration=5000},
    ["destructive impact"]={ids={140334},results={"ACTION_RESULT_EFFECT_GAINED"},duration=4000,icon="/esoui/art/icons/ability_mage_023.dds"},
    ["force overflow"]={ids={147872,147875},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/ability_healer_016.dds"},
    ["frenzied momentum"]={ids={147701},effect=true,stacks=true,duration=20000},
    ["spectral cloak"]={ids={113617},results={"ACTION_RESULT_EFFECT_GAINED"},duration=2000,icon="/esoui/art/icons/ability_rogue_053.dds"},
    ["void bash"]={ids={147744,147747},results={"ACTION_RESULT_EFFECT_GAINED"},cd=13000,duration=2000,icon="/esoui/art/icons/death_recap_void_aoe.dds"},
    ["winterborn"]={ids={71647},results={"ACTION_RESULT_EFFECT_GAINED"},cd=6000,duration=2000,icon="/esoui/art/icons/death_recap_cold_ranged.dds"},
    ["wrath of elements"]={ids={147843},results={"ACTION_RESULT_EFFECT_GAINED"},cd=10000,icon="/esoui/art/icons/ability_mage_041.dds"},
},byId={
    [74]="spectre's eye",
    [147]="way of martial knowledge",
    [180]="powerful assault",
    [181]="meritorious service",
    [225]="clever alchemist",
    [232]="roar of alkosh",
    [317]="destructive impact",
    [455]="z'en's redress",
    [496]="roaring opportunist",
    [497]="roaring opportunist",
    [521]="bloodlord's embrace",
    [532]="destructive impact",
    [535]="lady thorn",
    [586]="sul-xan's torment",
    [587]="bahsei's mania",
    [590]="sul-xan's torment",
    [591]="bahsei's mania",
    [627]="spaulder of ruin",
    [629]="rallying cry",
    [645]="coral riptide",
    [652]="coral riptide",
    [29]="sergeant's mail", -- sergeantMail
    [46]="noble duelist's silks", -- duelistSilks
    [49]="shadow of the red mountain", -- redMountain
    [89]={ids={117391},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=30000,}, -- sentry
    [137]="berserking warrior", -- berserkingWarrior
    [160]="burning spellweave", -- burningSpellweave
    [167]="nightflame", -- bogdan
    [190]="scathing mage", -- scathingMage
    [212]="briarheart", -- briarheart
    [217]="winterborn", -- winterborn
    [231]={ids={75814},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=20000,}, -- lunarBastion
    [268]="sentinel of rkugamz", -- sentinel
    [271]="sellistrix", -- sellistrix
    [272]="infernal guardian", -- infernalGuardian
    [274]="iceheart", -- iceheart
    [276]="tremorscale", -- tremorscale
    [280]="grothdarr", -- grothdarr
    [336]="pillar of nirn", -- pillarNirn
    [338]="flame blossom", -- flameBlossom
    [341]="earthgore", -- earthgore
    [343]={ids={102032},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=10000,}, -- caluurion
    [347]={ids={102106},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=8000,}, -- plagueSlinger
    [350]="zaan", -- zaan
    [353]="mechanical acuity", -- mechAcuity
    [354]={ids={92982},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=8000,}, -- madTinkerer
    [390]="mantle of siroria", -- siroria
    [391]="vestment of olorime", -- olo
    [394]="mantle of siroria", -- siroriaPerf
    [395]="vestment of olorime", -- oloPerf
    [398]="vykosa", -- vykosa
    [430]="tzogvin's warband", -- tzogvinWarband
    [431]="icy conjuror", -- icyConjuror
    [446]="claw of yolnahkriin", -- yolnah
    [451]="claw of yolnahkriin", -- yolnahPerf
    [452]="hollowfang thirst", -- hollowfang
    [459]="maarselok", -- maarselok
    [471]={ids={133210},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=12000,}, -- hitis
    [473]="bani's torment", -- banisTorment
    [475]="aegis caller", -- aegisCaller
    [487]="winter's respite", -- winter
    [488]={ids={135690},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=15000,}, -- venomousSmite
    [492]="kyne's wind", -- wind
    [493]="kyne's wind", -- windPerf
    [494]="vrol's command",
    [495]="vrol's command",
    [501]="thrassian stranglers",
    [515]="crimson twilight", -- crimsonTwilight
    [518]="arkasis's genius", -- arkasisGenius
    [558]="void bash",
    [561]="wrath of elements", -- elementWrath
    [562]="force overflow",
    [564]="void bash",
    [567]="wrath of elements", -- elementWrathPerfect
    [568]="force overflow",
    [570]="kinras's wrath", -- kinrasWrath
    [571]="drake's rush", -- drakesRush
    [577]="encratis's behemoth", -- encratisBehemoth
    [588]="stone-talker's oath", -- stoneTalkerOath
    [592]="stone-talker's oath", -- stoneTalkerOathPerfect
    [594]="harpooner's wading kilt",
    [596]="death dealer's fete",
    [602]="crimson oath's rive", -- crimsonOathRive
    [603]={ids={159237},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=20000,}, -- scorionsFeast
    [604]="rush of agony", -- rushOfAgony
    [606]={ids={159249},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=12000,}, -- thunderCaller
    [608]="prior thierric", -- priorThierric
    [609]={ids={159329},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=15000,}, -- magmaIncarnate
    [614]={ids={163033},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=7000,}, -- hexosWard
    [616]="dark convergence", -- darkConvergence
    [618]="hrothgar's chill", -- hrothgarsChill
    [619]={ids={167040},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=10000,}, -- maligaligsMaelstrom
    [620]="gryphon's reprisal", -- gryphonsReprisal
    [621]="glacial guardian", -- glacialGuardian
    [622]="turning tide", -- turningTide
    [624]="spriggan's vigor", -- spriggansVigor
    [632]="kargaeda", -- kargaeda
    [633]="nazaray", -- nazaray
    [634]="nunatak", -- nunatak
    [646]="whorl of the depths", -- whorl
    [649]="pillager's profit", -- Pillar
    [650]="pillager's profit", -- perfectPillar
    [653]="whorl of the depths", -- perfWhorl
    [657]="sea-serpent's coil", -- seaSerpent
    [660]={ids={178566},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=2000,}, -- deeprootZeal
    [661]={ids={174981},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=5000,}, -- stonesAccord
    [662]={ids={176572},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=8000,}, -- rageOfTheUrsauk
    [663]={ids={176883},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=5000,}, -- pangritDenmother
    [664]={ids={176850},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=500,}, -- graveInevitability
    [665]={ids={174996},results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"},timer=10000,}, -- phylacterysGrasp
    [666]="archdruid devyric", -- archdruidDevyric
    [667]="euphotic gatekeeper", -- euphoticGatekeeper
    [736]="tarnished nightmare", -- tarnishedNightmare
    [759]="ayleid refuge", -- ayleidRefuge
    [763]="tharriker's strike", -- tharrikerStriker
    [764]="highland sentinel", -- highlandSentinel
    [794]="vandorallen's resonance", -- vandorallensResonance
    [795]="jerensi's bladestorm", -- jerensisBladestorm
    [796]="lucilla's windshield", -- lucillasWindshield
    [799]="fledgling's nest", -- fledglingsNest
    [800]="noxious boulder", -- noxiousBolder
    [801]="orpheon the tactician", -- orpheonTheTactician
    [827]="stonehulk domination",
    [845]="huntsman's warmask", -- localized ID; actual activated buff 252050
    [855]="gorethief", -- gorethief
}}
-- EPT's timer-only rows declare internal cooldowns independently from
-- the ability duration, which is queried at proc time.
for _,rule in pairs(ZeraUISetCatalog.byId) do
    if type(rule)=="table" and rule.timer then
        rule.cd=rule.timer; rule.timer=nil; rule.apiDuration=true
    end
end
for _,name in ipairs({"drake's rush","vestment of olorime","steadfast hero","claw of yolnahkriin"}) do
    ZeraUISetCatalog.byName[name].jorvuld=true
end
-- Tooltip validation overrides (live U51): duration is the tracked proc's
-- lifetime, not necessarily the same as the internal cooldown.
local validated={
    ["aegis caller"]={duration=11000},
    ["archdruid devyric"]={duration=7000},
    ["bani's torment"]={duration=15000},
    ["belharza's band"]={consumeStacks=5,cd=10000},
    ["bloodspawn"]={duration=5000},
    ["caluurion's legacy"]={cd=5000},
    ["chokethorn"]={duration=6000},
    ["cinders of anthelmir"]={duration=8000},
    ["crusader"]={duration=10000},
    ["hex siphon"]={cd=8000,effectCooldownOnGain=true},
    ["lady thorn"]={duration=10000},
    ["lord warden"]={cd=10000},
    ["molag kena"]={cd=6000},
    ["pillar of nirn"]={duration=10000},
    ["rallying cry"]={duration=20000},
    ["shroud of the lich"]={duration=20000},
    ["spectre's eye"]={duration=30000,cd=30000,effectCooldownOnGain=true},
    ["winter's respite"]={duration=10000},
    ["dov-rha sabatons"]={duration=10000,triggerActive=true},
    ["voidcaller"]={triggerActive=true},
    ["yandir's might"]={triggerActive=true},
    ["claw of yolnahkriin"]={duration=15000},
    ["crimson oath's rive"]={duration=15000},
    ["dragon's defilement"]={duration=5000},
    ["engine guardian"]={duration=6000},
    ["fledgling's nest"]={cd=10000},
    ["force overflow"]={duration=10000},
    ["glacial guardian"]={duration=8000},
    ["hand of mephala"]={duration=5000},
    ["hew and sunder"]={duration=10000},
    ["ironblood"]={cd=10000},
    ["kyne's wind"]={duration=4000},
    ["lucilla's windshield"]={cd=7000},
    ["pillager's profit"]={duration=10000,perTarget=true},
    ["roar of alkosh"]={duration=10000},
    ["roaring opportunist"]={perTarget=true},
    ["nazaray"]={perTarget=true},
    ["unleashed terror"]={perTarget=true},
    ["slivers of the null arca"]={consumeStacks=3,cd=4000},
    ["thrassian stranglers"]={duration=3600000},
    ["whorl of the depths"]={duration=14000},
    ["wrath of elements"]={duration=10000},
    ["jerensi's bladestorm"]={duration=10000},
}
for name,fields in pairs(validated) do
    local row=ZeraUISetCatalog.byName[name]
    for key,value in pairs(fields) do row[key]=value end
end
-- EPT-only entries: retain API-based resolution where the source event
-- identifies a proc rather than its actual timed effect. Use known duration
-- as fallback if the client doesn't expose it.
local eptDurations={ [89]=10000,[231]=8000,[347]=5000,[471]=10000,
    [488]=10000,[603]=10000,[606]=7000,[609]=10000,[614]=6000,[619]=6000,
    [662]=12000,[663]=10000,[665]=10000 }
for id,duration in pairs(eptDurations) do
    ZeraUISetCatalog.byId[id].duration=duration
end
local caluurion=ZeraUISetCatalog.byName["caluurion's legacy"]
caluurion.results={"ACTION_RESULT_EFFECT_GAINED","ACTION_RESULT_EFFECT_GAINED_DURATION","ACTION_RESULT_DAMAGE","ACTION_RESULT_CRITICAL_DAMAGE"}
ZeraUISetCatalog.byId[343]="caluurion's legacy"
-- Grave Inevitability's Remorseless is a stack mechanic, not a half-second
-- global cooldown. Track its actual effect changes, rather than every hit.
local grave=ZeraUISetCatalog.byId[664]
grave.results=nil; grave.cd=nil; grave.apiDuration=nil
grave.effect=true; grave.stacks=true; grave.duration=5000
