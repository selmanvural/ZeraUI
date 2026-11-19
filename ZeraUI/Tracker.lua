-- Lightweight custom-effect tracker. Saved rules are independent of bar position.
-- All durations shown by the HUD use the frame clock (milliseconds).
ZeraUITracker = {}
local T = ZeraUITracker
T.__index = T
local BUILTIN=ZeraUISkillRules
local NW_ID,NW_DURATION=263461,12000
local NW_SIPHONS={[116445]=true,[118009]=true,[118764]=true,[115924]=true,[118008]=true,[118763]=true}
local NW_COMBAT,NW_EFFECT="ZeraUINothingWastedCombat","ZeraUINothingWastedEffect"
-- Landslide and its mastery upgrade use the same observed stack effect.
local LANDSLIDE=29465
local WHIPS={[23806]=true,[20816]=true,[20805]=true,[256798]=true,[20824]=true,[262658]=true}
local BALANCE_WHIPS={[23806]=true,[256798]=true,[20816]=true,[20824]=true,[262658]=true}
local FLAME_WHIPS={[20816]=true,[20824]=true,[262658]=true}
local OFF_BALANCE={[39077]=true,[62988]=true}
local FLAME_BUFFS={[262658]=true,[160949]=true}
-- Slot identities are separate from the confirmed self-buff identities.
-- Never start these passive timers simply because a related skill was cast.
local FRENZY_SLOTS={[132141]=true,[134160]=true,[135841]=true}
local FATECARVER_SLOTS={[185805]=true,[193331]=true,[183122]=true,[193397]=true,[186366]=true,[193398]=true,[238174]=true}
local DREAD_SLOTS={[185823]=true}
local PASSIVE_VAMPIRE={[135189]=true,[135190]=true}
local PASSIVE_ARCANIST={[263369]=true,[268372]=true}
local EXTERNAL_COUNTS={[61503]=61504,[61505]=61506,[61504]=61504,[61506]=61506,[40076]=40076,[40079]=40079}
local AMBIGUOUS_EXTERNAL={ [38254]=true,[52790]=true,[217353]=true,[217358]=true }
for _,entries in pairs(BUILTIN.shared) do for _,rule in ipairs(entries) do AMBIGUOUS_EXTERNAL[rule.effect]=true end end
for _,entries in pairs(BUILTIN.duration) do for _,rule in ipairs(entries) do if rule.shared then AMBIGUOUS_EXTERNAL[rule.effect]=true end end end

T.presets = {
    martial = { effect=217353, duration=5, mode="auto" },
    status = { effect=217358, duration=10, mode="auto" },
}
-- Independent script rules. Never infer a Knife effect from the slot timer:
-- the engine may report its Affix buff instead of the Signature debuff.
local KNIFE_RULES={martial={T.presets.martial},status={T.presets.status}}
local function normalizedName(name)
    return type(name)=="string" and name:lower():gsub("’","'") or ""
end
local function siphonSlot(id,index,category)
    if NW_SIPHONS[id] then return true end
    local name=normalizedName(GetSlotName and GetSlotName(index,category))
    if name=="" and GetAbilityName then name=normalizedName(GetAbilityName(id)) end
    if name=="detonating siphon" or name=="shocking siphon" or name=="mystic siphon" then return true end
    if GetAbilityName and name~="" then
        for _,known in ipairs({116445,118009,118764}) do if name==normalizedName(GetAbilityName(known)) then return true end end
    end
    return false
end
local function selfName(name)
    return GetUnitName and name and name~="" and name==GetUnitName("player")
end
local function unknownSource(source)
    return source==nil or source==0 or source==COMBAT_UNIT_TYPE_NONE
end
local function automaticRules(key,ability)
    if not key then return end
    local crafted,_,signature=key:match("^c:(%d+):(%d+):(%d+):%d+$")
    if not crafted or not GetCraftedAbilityScriptDisplayName then return end
    local grimoire=GetCraftedAbilityDisplayName and normalizedName(GetCraftedAbilityDisplayName(tonumber(crafted))) or ""
    if not grimoire:find("knife",1,true) and ability and GetAbilityName then grimoire=normalizedName(GetAbilityName(ability)) end
    if not grimoire:find("knife",1,true) then return end
    local script=normalizedName(GetCraftedAbilityScriptDisplayName(tonumber(signature)))
    if script:find("warrior's opportunity",1,true) then return KNIFE_RULES.martial,key end
    if script:find("assassin's misery",1,true) then return KNIFE_RULES.status,key end
end

local function isCraftedTaunt(key,id)
    if BUILTIN.craftedTaunt[id] then return true end
    local focus=key and tonumber(key:match("^c:%d+:(%d+):%d+:%d+$"))
    if focus and GetCraftedAbilityScriptDisplayName then
        return normalizedName(GetCraftedAbilityScriptDisplayName(focus))=="taunt"
    end
    return false
end

-- Separate stack sources from duration sources. Keep these data-driven so
-- additional class exceptions can be added without changing the HUD loop.
local STACK_SOURCES={
    [117624]=117625,[123699]=117625,[123704]=117625, -- Venom Skull
    [117637]=117638,[123718]=117638,[123719]=117638, -- Ricochet Skull
    [20805]=122658, -- Molten Whip / Seething Fury
    [38745]=38747, -- Carve
    [185794]=184220,[188658]=184220,[185803]=184220,[188787]=184220,
    [182977]=184220,[188780]=184220,[185805]=184220,[193331]=184220,
    [183122]=184220,[193397]=184220,[186366]=184220,[193398]=184220,
}
for id,source in pairs(BUILTIN.stacks) do STACK_SOURCES[id]=source end
-- Selected ability/effect mappings checked against the supplied FAB+ config.
-- They are observation-only: native duration tracking remains unchanged.
local TARGET_IDS={
    [38788]=38791,[38745]=38747,[28379]=29293,[38839]=38841,[38845]=38848,
    [83600]=85156,[85187]=85192,[85179]=85182,
    [38701]=38703,[28869]=44540,[38645]=44545,[38660]=44549,
    [29073]=62648,[29089]=62722,[29078]=62692,[38944]=62682,[38978]=62745,[38970]=62712,
    [28306]=38254,[38250]=38254,[38256]=38254,[38989]=38254,
    [29173]=61743,[20668]=44369,[20917]=31102,
    [58855]=58856,[58879]=58880,[86023]=101703,[86027]=101904,[86031]=101944,
    [33326]=33333,[36943]=36947,[36957]=36960,[40382]=40385,
    [35750]=35756,[40372]=40375,[40465]=40468,
    [122174]=106754,[122388]=106754,[122391]=106754,
}
local PROC_IDS={[46324]=46327,[114716]=46327}
-- Friendly recipient counts are explicit opt-ins, not every player buff.
-- Resolving Vigor is self-only and deliberately excluded.
local ALLY_COUNT_EFFECTS=BUILTIN.allyCounts
local ALLY_COUNT_SKILLS={[61503]=true,[61505]=true,[61504]=true,[61506]=true,[40076]=true,[40079]=true}

-- Player buff IDs for toggles whose native slot flag can lag until a swap.
-- Banner variants share one activation; never treat an ally's banner as ours.
local BANNER_IDS={217699,227085,227600,230289,217704,217705,217706,227003,227004,227007,227008,227009,227029,227030,227066,227067,227069,227070,227071,227073,227082,227086,227087,227088,227089,227091,227092,227093,227094,227095,227096,227101,227102,227103,227104,227106,227107,227108,227109,227110,227111,227112,227113,227115,227116,227120,227123,230293,231753}
local TOGGLE_GROUPS={banner=BANNER_IDS,
    frenzy={132141,172418},simmering={134160,134166},sated={135841,172648},
    mend={103543},mendspirit={103747},symbiosis={103755},
    meditate={103492},deepthoughts={103652},introspection={103665},
    guard={61511,61536,61529,78338,81415,80923,80947,80983,81420},
    overload={24785,24806,24804},cloak={25375,25380},
}
local TOGGLE_KEYS={}
for group,ids in pairs(TOGGLE_GROUPS) do for _,id in ipairs(ids) do TOGGLE_KEYS[id]=group end end

-- Estimate key of a rule: fixed (cast) timers are keyed by position.
local function fallbackKey(rule,index) return rule.mode=="cast" and -index or rule.effect end
local function positive(value)
    local n=tonumber(value)
    return n and n>0 and n<math.huge and n or nil
end
local function integer(value)
    local n=positive(value)
    return n and n==math.floor(n) and n or nil
end

-- Phase chains: one skill, several timed effects started together. The
-- soonest phase is shown in the centre, the next one in the lower-left
-- corner, and it moves to the centre when the first phase ends. Durations
-- are read once per binding from the game's own (localised) tooltip text.
local SECOND_UNITS={"second","sekunde","seconde","segundo","сек","秒"}
local function durationsIn(text,limit)
    if type(text)~="string" or text=="" then return nil end
    text=text:gsub("|c%x%x%x%x%x%x",""):gsub("|r",""):lower()
    local found,pos={},1
    while #found<(limit or 4) do
        local best,stop,value
        for _,unit in ipairs(SECOND_UNITS) do
            local s,e,num=text:find("(%d+[%.,]?%d*)[%s\194\160]*"..unit,pos)
            if s and (not best or s<best) then best,stop,value=s,e,num end
        end
        if not best then break end
        local n=tonumber((value:gsub(",",".")))
        -- "every 1 second" style tick rates are not effect durations.
        if n and n>=1.5 and n<=600 then found[#found+1]=math.floor(n*1000+.5) end
        pos=stop+1
    end
    return found
end
-- Entries are {ms,name}; returns parallel duration and name lists.
local function sortedPhases(list)
    table.sort(list,function(x,y) return x[1]<y[1] end)
    local ms,names={},{}
    for _,e in ipairs(list) do
        -- Effects ending within the same moment read as one timer.
        if not ms[#ms] or e[1]-ms[#ms]>600 then ms[#ms+1]=e[1]; names[#names+1]=e[2] or ""
        elseif e[2] and e[2]~="" then names[#names]=names[#names]~="" and names[#names].." + "..e[2] or e[2] end
    end
    if #ms==0 then return nil end
    return ms,names
end
local contingencyCraftedId
local function isContingency(key,id)
    if BUILTIN.contingency[id] then return true end
    local crafted=key and tonumber(key:match("^c:(%d+):"))
    if not crafted then return false end
    if contingencyCraftedId==nil then
        contingencyCraftedId=GetAbilityCraftedAbilityId and (integer(GetAbilityCraftedAbilityId(217528)) or integer(GetAbilityCraftedAbilityId(222678))) or false
    end
    return contingencyCraftedId~=false and crafted==contingencyCraftedId
end
local function scriptName(id)
    local n=GetCraftedAbilityScriptDisplayName and GetCraftedAbilityScriptDisplayName(id) or ""
    return type(n)=="string" and n:gsub("%^.*$","") or ""
end
local function contingencyPhases(key,id)
    local crafted,a,b,c=key:match("^c:(%d+):(%d+):(%d+):(%d+)$")
    local list={}
    if crafted and GetCraftedAbilityScriptDescription then
        for _,script in ipairs({tonumber(a),tonumber(b),tonumber(c)}) do
            if script and script>0 then
                local d=durationsIn(GetCraftedAbilityScriptDescription(tonumber(crafted),script),1)
                if d and d[1] then list[#list+1]={d[1],scriptName(script)} end
            end
        end
    end
    if #list==0 and id and GetAbilityDescription then
        -- The first duration of the full tooltip is the rune itself.
        local all=durationsIn(GetAbilityDescription(id),5) or {}
        for i=2,#all do list[#list+1]={all[i],""} end
    end
    return sortedPhases(list)
end
-- Resolving Vigor: heal over time, then Minor Resolve.
local CAST_CHAINS={[61507]={{5000,"Heal over time"},{20000,"Minor Resolve"}}}
local function castPhases(id)
    local fallback=CAST_CHAINS[id]
    local found=GetAbilityDescription and durationsIn(GetAbilityDescription(id),#fallback) or nil
    local list={}
    for i,e in ipairs(fallback) do list[i]={found and #found==#fallback and found[i] or e[1],e[2]} end
    return sortedPhases(list)
end

function T.New(rules,procRules)
    -- Preserve saved v0.3/v0.4 single-effect mappings on upgrade.
    for key,value in pairs(rules) do
        if type(value)=="table" and value.effect then rules[key]={value} end
    end
    local tracker=setmetatable({rules=rules,procRules=procRules or {},procState={},procWanted={},stackWanted={},stackSeen={},stackZeroUntil={},permanentStacks={},snapshotStacks={},toggleWanted={},toggleBuffs={},toggleObserved={},toggleState={},toggleRetry={},watched={}, requested={}, real={}, scan={}, fallback={}, bindings={}, effectSeen={}, phaseSeen={}, sharedRecords={},sharedCast={},chargeState={},targetBlacklist={},trackingPolicies={},chainState={},chainSpecs={},targetLearn={},lastTarget={},procGame={},toggleGame={},auxWanted={},auxWatched={},passiveWanted={},passiveEffects={},external={},reticle={},enabled=true,targetsEnabled=true,procEnabled=true},T)
    -- Reuse callbacks across ability namespaces; the engine still filters
    -- each registration independently, with no broad combat-event handler.
    tracker.effectCallback=function(...) tracker:OnEffect(...) end
    tracker.auxCallback=function(...) tracker:OnAuxEffect(...) end
    tracker.whipCallback=function(...) tracker:OnWhipEffect(...) end
    tracker.specialCallback=function(...) tracker:OnSpecialCombat(...) end
    return tracker
end

function T:Policy(slot)
    return self.trackingPolicies[slot.abilityKey] or self.trackingPolicies[slot.visualKey]
end
function T:TimerPolicy(slot,rule)
    local p=self:Policy(slot)
    return p and ((rule and p.effects and p.effects[rule.effect]) or p.timer)
end
function T:Soonest(slot,rule)
    local mode=self:TimerPolicy(slot,rule)
    if mode=="first" then return true end
    if mode=="last" then return false end
    return self.soonest
end
function T:ExternalEligible(slot,rule)
    return not slot.isKnife and not rule.shared and rule.mode~="cast" and not AMBIGUOUS_EXTERNAL[rule.effect]
end

function T.IdentifySlot(index,category)
    local raw=integer(GetSlotBoundId(index,category))
    if not raw then return nil,nil end
    local ability,crafted=raw,nil
    if ACTION_TYPE_CRAFTED_ABILITY and type(GetSlotType)=="function" and GetSlotType(index,category)==ACTION_TYPE_CRAFTED_ABILITY then
        crafted=raw
        if type(GetAbilityIdForCraftedAbilityId)=="function" then ability=integer(GetAbilityIdForCraftedAbilityId(raw)) or raw end
    elseif type(GetAbilityCraftedAbilityId)=="function" then
        crafted=integer(GetAbilityCraftedAbilityId(ability))
    end
    if crafted and type(GetCraftedAbilityActiveScriptIds)=="function" then
        local a,b,c=GetCraftedAbilityActiveScriptIds(crafted)
        return string.format("c:%d:%d:%d:%d",crafted,a or 0,b or 0,c or 0),ability
    end
    return "a:"..ability,ability
end

-- A crafted ability may have a new runtime ID after its scripts change.
-- Identify Banner by its grimoire as well as known buff/ability IDs.
local function toggleGroupFor(key,id,index,category)
    if TOGGLE_KEYS[id] then return TOGGLE_KEYS[id] end
    if not id then return end
    local raw=GetSlotBoundId(index,category)
    if TOGGLE_KEYS[raw]=="banner" then return "banner" end
    local crafted=key and tonumber(key:match("^c:(%d+):"))
    if crafted then
        local bannerCrafted=GetAbilityCraftedAbilityId and integer(GetAbilityCraftedAbilityId(217699))
        if bannerCrafted and bannerCrafted==crafted then return "banner" end
        local name=GetCraftedAbilityDisplayName and normalizedName(GetCraftedAbilityDisplayName(crafted)) or ""
        if name:find("banner bearer",1,true) then return "banner" end
    end
    local name=GetSlotName and normalizedName(GetSlotName(index,category)) or ""
    local abilityName=GetAbilityName and normalizedName(GetAbilityName(id)) or ""
    if name:find("banner bearer",1,true) or abilityName:find("banner bearer",1,true) then return "banner" end
    if crafted and (name:find("banner",1,true) or abilityName:find("banner",1,true)) then return "banner" end
    local icon=GetAbilityIcon and normalizedName(GetAbilityIcon(217699)) or ""
    if icon~="" and GetSlotTexture and normalizedName(GetSlotTexture(index,category))==icon then return "banner" end
end

local function isKnife(key,id,index,category)
    if not id then return false end
    local crafted=key and tonumber(key:match("^c:(%d+):"))
    local name=crafted and GetCraftedAbilityDisplayName and normalizedName(GetCraftedAbilityDisplayName(crafted)) or ""
    if name:find("knife",1,true) then return true end
    name=GetAbilityName and normalizedName(GetAbilityName(id)) or ""
    if name:find("traveling knife",1,true) or (crafted and name:find("knife",1,true)) then return true end
    name=GetSlotName and normalizedName(GetSlotName(index,category)) or ""
    return name:find("traveling knife",1,true)~=nil or (crafted and name:find("knife",1,true)~=nil)
end

-- Visual preferences follow explicitly known forms of the same skill. Do not
-- group all skills sharing a stack effect (e.g. Arcanist Crux) or all morphs.
local VISUAL_ALIASES={
    ["a:123699"]="a:117624",["a:123704"]="a:117624", -- Venom Skull
    ["a:123718"]="a:117637",["a:123719"]="a:117637", -- Ricochet Skull
    ["a:61907"]="a:61902",["a:61930"]="a:61919",["a:61932"]="a:61927", -- Focus proc forms
}
function T.VisualKey(key) return VISUAL_ALIASES[key] or key end
function T.IdentifyVisualSlot(index,category)
    local key,id=T.IdentifySlot(index,category)
    return T.VisualKey(key),id
end

function T:RulesFor(key,ability)
    if key and self.rules[key] then return self.rules[key],key end
    local base=ability and "a:"..ability
    if base and self.rules[base] then return self.rules[base],base end
    local auto,autoKey=automaticRules(key,ability)
    if auto then return auto,autoKey end
    local variants=BUILTIN.racialDuration[ability]
    if variants then
        local race=GetUnitRaceId and GetUnitRaceId("player")
        return variants[race==9 and 2 or race==6 and 3 or 1],base
    end
    -- Never attach a base-skill rule to an unrecognized crafted script set.
    if BUILTIN.duration[key] then return BUILTIN.duration[key],key end
    if isCraftedTaunt(key,ability) then return BUILTIN.tauntRule,key end
    if base==key and BUILTIN.shared[ability] then return BUILTIN.shared[ability],key end
end
function T:RuleFor(key,ability,index)
    local list,ruleKey=self:RulesFor(key,ability)
    return list and list[index or 1],ruleKey
end

function T.Validate(effect,duration,mode)
    effect=integer(effect); duration=positive(duration); mode=mode or "auto"
    if not effect then return nil,"Effect ID must be a positive integer." end
    if mode~="auto" and mode~="effect" and mode~="cast" then return nil,"Mode: auto, effect, or cast." end
    if mode~="effect" and (not duration or duration>3600) then return nil,"Enter a fallback duration greater than 0 and at most 3600 seconds." end
    return {effect=effect,duration=duration or 0,mode=mode}
end

function T:SetRule(key,effect,duration,mode,index)
    if not key then return false,"No skill in that slot." end
    local rule,problem=T.Validate(effect,duration,mode)
    if not rule then return false,problem end
    local ability=tonumber(key:match("^a:(%d+)$"))
    local crafted=tonumber(key:match("^c:(%d+):"))
    if crafted and GetAbilityIdForCraftedAbilityId then ability=GetAbilityIdForCraftedAbilityId(crafted) end
    local list=self:RulesFor(key,ability) or {}
    index=index or 1
    if index<1 or index>3 or index>#list+1 then return false,"Add effect entries in order (1-3)." end
    for i,r in ipairs(list) do
        if i~=index and r.effect==rule.effect then return false,"This effect ID is already tracked on the skill." end
    end
    -- Replace list identity so the HUD invalidates its cached fill.
    local copy={}
    for i,r in ipairs(list) do copy[i]=r end
    copy[index]=rule; self.rules[key]=copy; self.chainSpecs[key]=nil
    -- Running timers of this position stop: effect timers are stored under
    -- their ID, fixed timers under -position.
    local bucket=self.fallback[key]
    if bucket then
        local old=list[index]
        if old then bucket[fallbackKey(old,index)]=nil; bucket[old.effect]=nil end
        bucket[rule.effect]=nil; bucket[-index]=nil
    end
    self.targetLearn[key]=nil; self.lastTarget[key]=nil
    return true,rule
end

-- Replace every timer of a skill at once (the tracking window's Save).
function T:SetRules(key,list)
    if not key then return false,"No skill in that slot." end
    -- Positions are kept: an empty middle stays the game's own timer and a
    -- lower-left timer stays lower left ({mode="off"} fills the gap).
    local copy,seen,promoted,last={},{},false,0
    for i=1,3 do if list[i] then last=i end end
    for i=1,last do
        local r=list[i]
        if r then
            local rule,problem
            if r.keep then
                -- An unchanged row keeps every field of its rule (placement,
                -- follow-up, fallback mode/seconds of built-in rules). It was
                -- valid when saved, so it is copied, not validated again.
                rule={}
                for k,v in pairs(r.keep) do rule[k]=v end
                rule.promote=nil
            else
                rule,problem=T.Validate(r.effect,r.duration,r.mode)
                if not rule then return false,problem end
            end
            if rule.mode~="cast" then
                if seen[rule.effect] then return false,"This effect ID is already tracked on the skill." end
                seen[rule.effect]=true
            end
            copy[i]=rule
            -- One corner timer may move to the middle when the middle ends.
            if r.promote and i>=2 and not promoted then rule.promote=true; promoted=true end
        else copy[i]={effect=0,duration=0,mode="off"} end
    end
    self.rules[key]=last>0 and copy or nil
    self.fallback[key]=nil; self.chainSpecs[key]=nil; self.targetLearn[key]=nil; self.lastTarget[key]=nil
    return true,#copy
end
function T:ClearRule(key,index)
    if not key then return end
    self.chainSpecs[key]=nil; self.targetLearn[key]=nil
    local list=self.rules[key]
    if not index then self.rules[key]=nil; self.fallback[key]=nil
    elseif list and list[index] then
        local copy={}
        local bucket=self.fallback[key]
        local moved={}
        for i,r in ipairs(list) do
            if i~=index then
                copy[#copy+1]=r
                -- Fixed timers are keyed by position: follow the shift.
                if bucket and r.mode=="cast" then moved[#copy]=bucket[-i] or false end
            end
        end
        self.rules[key]=#copy>0 and copy or nil
        if bucket then
            if list[index].mode~="cast" then bucket[list[index].effect]=nil end
            for i=1,#list do bucket[-i]=nil end
            for i,v in pairs(moved) do if v then bucket[-i]=v end end
        end
        self.lastTarget[key]=nil
    end
end

function T:Bind(slot,index,category)
    local key,id=T.IdentifySlot(index,category)
    local rule,ruleKey=self:RulesFor(key,id)
    local changed=slot.abilityKey~=key or slot.abilityId~=id or slot.track~=rule
    if changed then
        slot.effectEnd=nil; slot.lastHeight=nil
        slot.expiryActive={}
    end
    slot.abilityKey,slot.abilityId=key,id
    slot.visualKey=T.VisualKey(key)
    slot.track,slot.trackKey=rule,ruleKey
    local primary=rule and rule[1]
    if primary and primary.mode=="off" then primary=nil end
    local targetEffect=primary and (primary.mode~="cast" and primary.effect or nil) or (not primary and id and (TARGET_IDS[id] or id) or nil)
    local procEffect=key and self:GetProcRule(key,id) or nil
    local toggleGroup=toggleGroupFor(key,id,index,category)
    if toggleGroup=="banner" then targetEffect=nil end
    if changed or slot.targetEffect~=targetEffect or slot.procEffect~=procEffect or slot.toggleGroup~=toggleGroup then self.syncDirty=true end
    slot.targetEffect=targetEffect
    slot.recipientEffect=BUILTIN.sharedRecipients[id]
    slot.recipientAliases=BUILTIN.groupRecipientAliases[id]
    slot.groupBuffCount=slot.recipientEffect~=nil or slot.recipientAliases~=nil or (not (primary and primary.shared) and BUILTIN.groupBuffEffects[targetEffect]==true)
    slot.sharedEffect=primary and primary.shared and primary.effect or nil
    slot.chargeId=BUILTIN.chargeAliases[id] or (BUILTIN.chargeSkills[id]~=nil and id or nil)
    slot.chain=self:ChainSpec(key,id)
    slot.matchName=id and GetAbilityName and normalizedName(GetAbilityName(id)):gsub("%^.*$","") or nil
    slot.readyEffects=self.procRules[key]==nil and (BUILTIN.contingency[id] and BUILTIN.contingencyProcs or BUILTIN.readyProcs[id] and {BUILTIN.readyProcs[id]}) or nil
    slot.procEffect=procEffect
    slot.toggleGroup=toggleGroup
    slot.isKnife=isKnife(key,id,index,category)
    slot.suppressStack=toggleGroup=="banner" or ALLY_COUNT_SKILLS[id] or slot.isKnife
    slot.stackEffect=not slot.suppressStack and STACK_SOURCES[id] or nil
    slot.targetStackEffect=BUILTIN.targetStacks[id] or (isCraftedTaunt(key,id) and 52790 or nil)
    slot.phaseStack=BUILTIN.phaseInfo[id] and id or nil
    slot.deviceParent=BUILTIN.devices[id] and id or nil
    slot.shieldCharges=BUILTIN.shieldCharges[id] and id or nil
    slot.combatTimer=BUILTIN.combatTimers[id] and id or nil
    slot.nwSlot=id and siphonSlot(id,index,category)
    slot.landslideSlot=WHIPS[id]
    slot.balanceSlot=BALANCE_WHIPS[id]
    slot.flameSlot=FLAME_WHIPS[id]
    slot.externalCountEffect=EXTERNAL_COUNTS[id]
    slot.vampirePassiveSlot=FRENZY_SLOTS[id] or false
    slot.arcanistPassiveSlot=FATECARVER_SLOTS[id] and "Fatecarver" or DREAD_SLOTS[id] and "Tentacular Dread" or nil
    return changed
end
function T:ChainSpec(key,id)
    if not key or not id then return nil end
    -- A user-defined effect list for the skill always wins.
    if self.rules[key] or self.rules["a:"..id] then return nil end
    local cached=self.chainSpecs[key]
    if cached~=nil then return cached or nil end
    local spec=false
    if isContingency(key,id) then
        -- No readable script durations: leave the skill to the game timer.
        local phases,names=contingencyPhases(key,id)
        local rune=GetAbilityDuration and positive(GetAbilityDuration(id,nil,"player"))
        if phases then spec={trigger="contingency",phases=phases,names=names,rune=rune and rune>=5000 and rune<=60000 and rune or 22000} end
    elseif CAST_CHAINS[id] then
        local phases,names=castPhases(id)
        spec={trigger="cast",phases=phases,names=names}
    end
    self.chainSpecs[key]=spec
    return spec or nil
end
function T:StartChain(key,spec,at)
    if not key or not spec or #spec.phases==0 then return end
    local state=self.chainState[key] or {}
    for i,ms in ipairs(spec.phases) do
        local r=state[i] or {}; r.finish=at+ms; r.duration=ms; state[i]=r
    end
    for i=#spec.phases+1,#state do state[i]=nil end
    self.chainState[key]=state
end
-- Ulfsild's rune triggers on the next ability cast with a cost. A fade of
-- the rune buff is the backup signal, held briefly so a recast of the rune
-- itself never counts as a trigger.
function T:TriggerPrimed(at)
    local p=self.primed
    self.primed=nil
    if p then self:StartChain(p.key,self.chainSpecs[p.key] or nil,at) end
end
function T:ObserveCast(key,now)
    local p=self.primed
    if not self.enabled or not p or key==p.key then return end
    if now>p.untilTime then self.primed=nil; return end
    if now-p.castAt>100 then self:TriggerPrimed(now) end
end
function T:ObservePrime(change,endTime)
    local now=GetFrameTimeMilliseconds()
    local p=self.primed
    if change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
        if not p and self.contingencyKey then
            p={key=self.contingencyKey,castAt=now,untilTime=now+22000}; self.primed=p
        end
        if p and type(endTime)=="number" and endTime>0 then
            local left=(endTime-GetGameTimeSeconds())*1000
            if left>0 then p.untilTime=now+left; p.gameEnd=endTime; p.fadeAt=nil end
        end
    elseif change==EFFECT_RESULT_FADED and p and p.replacedEnd and type(endTime)=="number" and math.abs(endTime-p.replacedEnd)<=.05 then
        p.replacedEnd=nil
    elseif change==EFFECT_RESULT_FADED and p and not p.fadeAt then
        local early=p.gameEnd and GetGameTimeSeconds()<p.gameEnd-.4 or (not p.gameEnd and now<p.untilTime-400)
        if not early then self.primed=nil
        elseif now-p.castAt>400 then p.fadeAt=now end
    end
end
function T:ChainGet(slot,now,index)
    local p=self.primed
    if p and p.fadeAt and now-p.fadeAt>=300 then self:TriggerPrimed(p.fadeAt)
    elseif p and now>p.untilTime+500 then self.primed=nil end
    local state=self.chainState[slot.abilityKey]
    local k=0
    if state then for i=1,#state do
        local r=state[i]
        if r.finish>now then k=k+1; if k==index then return r.finish-now,r.duration,0,false end end
    end end
    if index==1 then return 0,0,0,false end
    return nil
end
function T:ChainRemaining(slot,now)
    local state=self.chainState[slot.abilityKey]
    local last=state and state[#state]
    return last and last.finish>now and last.finish-now or 0
end
-- Debuff timers follow the enemy you look at (like a target frame): your
-- own debuffs on the reticle target are read once per change, and a skill
-- whose debuff was seen on an enemy shows that target's time, 0 if the
-- target lacks it, and keeps the last target's time while you look away.
local RETICLE_NS="ZeraUIFollowTarget"
function T:SyncFollowTarget(enabled)
    enabled=enabled and true or false
    if self.followTarget==enabled and self.followRegistered==enabled then return end
    self.followTarget=enabled
    if enabled and not self.followRegistered and EVENT_EFFECT_CHANGED then
        EVENT_MANAGER:RegisterForEvent(RETICLE_NS,EVENT_EFFECT_CHANGED,function() self.retDirty=true end)
        if REGISTER_FILTER_UNIT_TAG then EVENT_MANAGER:AddFilterForEvent(RETICLE_NS,EVENT_EFFECT_CHANGED,REGISTER_FILTER_UNIT_TAG,"reticleover") end
        if REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE and COMBAT_UNIT_TYPE_PLAYER then
            EVENT_MANAGER:AddFilterForEvent(RETICLE_NS,EVENT_EFFECT_CHANGED,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER)
        end
        self.followRegistered=true; self.retDirty=true
    elseif not enabled and self.followRegistered then
        EVENT_MANAGER:UnregisterForEvent(RETICLE_NS,EVENT_EFFECT_CHANGED)
        self.followRegistered=false; self.retMine=nil; self.retHostile=false
    end
end
function T:ReticleChanged() self.retDirty=true end
-- Lowercased, color-free names of reticle effects. Effect names repeat all
-- fight long, so each is converted once; the cache is wiped if it ever
-- grows large (strings are never collected from weak tables).
local reticleNames,reticleNameCount={},0
local function reticleName(name)
    if type(name)~="string" then return "" end
    local clean=reticleNames[name]
    if clean then return clean end
    if reticleNameCount>=256 then
        for k in pairs(reticleNames) do reticleNames[k]=nil end
        reticleNameCount=0
    end
    clean=normalizedName(name):gsub("%^.*$","")
    reticleNames[name]=clean; reticleNameCount=reticleNameCount+1
    return clean
end
function T:RefreshReticle()
    if not self.followTarget or not self.retDirty then return end
    self.retDirty=false
    local m=self.retMine or {byId={},byName={},pool={}}; self.retMine=m
    for k in pairs(m.byId) do m.byId[k]=nil end
    for k in pairs(m.byName) do m.byName[k]=nil end
    local tag="reticleover"
    local hostile=DoesUnitExist and DoesUnitExist(tag) and not (IsUnitDead and IsUnitDead(tag)) and (not IsUnitAttackable or IsUnitAttackable(tag))
    self.retHostile=hostile and true or false
    if not hostile or not GetNumBuffs or not GetUnitBuffInfo then return end
    local frame,game=GetFrameTimeMilliseconds(),GetGameTimeSeconds()
    -- One reused record per matching effect: nothing outside this cache
    -- keeps a record (TargetTimer copies the numbers it needs).
    local pool,used=m.pool,0
    for i=1,GetNumBuffs(tag) or 0 do
        local name,start,finish,_,_,_,_,_,_,_,id,_,mine=GetUnitBuffInfo(tag,i)
        if mine and type(finish)=="number" and finish>game and type(id)=="number" then
            used=used+1
            local r=pool[used]
            if not r then r={}; pool[used]=r end
            r.id=id; r.finish=frame+(finish-game)*1000; r.duration=(finish-(tonumber(start) or game))*1000
            local old=m.byId[id]
            if not old or r.finish>old.finish then m.byId[id]=r end
            local lname=reticleName(name)
            local byName=m.byName[lname]
            if lname~="" and (not byName or r.finish>byName.finish) then m.byName[lname]=r end
        end
    end
end
-- Plain lookups (a nil key reads as nil): no closure or helper call per
-- slot on the HUD tick.
function T:MatchReticle(slot)
    local m=self.retMine
    if not m then return nil end
    local byId=m.byId
    local best=byId[self.targetLearn[slot.abilityKey]]
    local r
    -- Only the middle timer follows the target; corner timers keep theirs.
    local primary=slot.track and slot.track[1]
    if primary and primary.mode~="cast" and primary.mode~="off" and not primary.shared then
        r=byId[primary.effect]; if r and (not best or r.finish>best.finish) then best=r end
        r=byId[primary.followup]; if r and (not best or r.finish>best.finish) then best=r end
    end
    r=byId[slot.targetEffect]; if r and (not best or r.finish>best.finish) then best=r end
    r=byId[slot.abilityId]; if r and (not best or r.finish>best.finish) then best=r end
    if not best and slot.matchName and slot.matchName~="" then best=m.byName[slot.matchName] end
    return best
end
function T:TargetTimer(slot,now)
    if not self.followTarget or not slot.abilityKey then return nil end
    if slot.chain or slot.toggleGroup or slot.deviceParent or slot.combatTimer or slot.chargeId or slot.groupBuffCount or slot.sharedEffect then return nil end
    local key=slot.abilityKey
    -- Looking away with no remembered time: the answer is nil whatever the
    -- policy, so skip the rule lookups below (most slots, most ticks).
    if not self.retHostile then
        local last=self.lastTarget[key]
        if not last or last.finish<=now then return nil end
    end
    local p=self:Policy(slot)
    if p and (p.timer=="first" or p.timer=="last") then return nil end
    local primary=slot.track and slot.track[1]
    if primary and primary.mode=="cast" then return nil end
    local learned=self.targetLearn[key]
    if self.retHostile then
        local r=self:MatchReticle(slot)
        if r then
            self.targetLearn[key]=r.id
            local last=self.lastTarget[key] or {}; self.lastTarget[key]=last
            last.finish,last.duration=r.finish,r.duration
            return math.max(0,r.finish-now),r.duration
        end
        if learned then
            -- Forget the time but keep the table: switching between
            -- enemies with and without the DoT then allocates nothing.
            local last=self.lastTarget[key]
            if last then last.finish=0; last.duration=0 end
            return 0,0
        end
        return nil
    end
    -- Remembered per skill, so a slot that changed skills never shows the
    -- other skill's last target.
    local last=self.lastTarget[key]
    if self.keepLastTarget~=false and learned and last and last.finish>now then
        return last.finish-now,last.duration
    end
    return nil
end
function T:RefreshToggleGroup(group)
    local active=false
    for _,id in ipairs(TOGGLE_GROUPS[group]) do if self.toggleBuffs[id] then active=true; break end end
    self.toggleState[group]=active
end
function T:ToggleActive(slot,index,category)
    local group=slot.toggleGroup
    if group and self.toggleObserved[group] then return self.toggleState[group]==true end
    return IsSlotToggled(index,category)==true
end

-- FAB+ resolves Banner on the active hotbar via IsSlotToggled, then shares
-- one state between every Banner variant. A short grace period preserves an
-- immediate buff event while the native toggle catches up, but old aura IDs
-- can never keep the glow on indefinitely after the native toggle turns off.
function T:SampleNativeBanner(row,category,now)
    if not row or not IsSlotToggled then return end
    for i=1,5 do
        local s=row[i]
        if s and s.toggleGroup=="banner" and T.IdentifySlot(i+2,category)==s.abilityKey then
            local native=IsSlotToggled(i+2,category)==true
            local previous=self.bannerNative
            local oldState=self.toggleState.banner
            self.bannerNative=native
            if (previous~=nil and previous~=native) or oldState==native or now>=(self.bannerGrace or 0) then
                self.toggleObserved.banner=true; self.toggleState.banner=native; self.bannerGrace=nil
                if native then self.bannerOffConfirmed=nil elseif previous==true then self.bannerOffConfirmed=true end
                if not native and (previous~=false or oldState~=false) then for _,id in ipairs(BANNER_IDS) do self.toggleBuffs[id]=nil end end
            end
            return
        end
    end
end
function T:GetProcRule(key,id)
    local value=self.procRules[key]
    if value==false then return nil end
    return value or PROC_IDS[id]
end
function T:SetProcRule(key,value)
    if not key then return false,"No skill in that slot." end
    local id=integer(value)
    if not id then return false,"Proc effect ID must be a positive integer." end
    self.procRules[key]=id
    return true,"Proc effect saved: "..id
end
function T:ClearProcRule(key,disableDefault)
    if key then
        if disableDefault then self.procRules[key]=false else self.procRules[key]=nil end
    end
end
function T:ProcActive(slot,now)
    if self.procEnabled and slot.readyEffects then
        for _,id in ipairs(slot.readyEffects) do
            local bucket=self.real[id]
            if bucket then for _,r in pairs(bucket) do if r.finish>now then return true end end end
            bucket=self.scan[id]
            if bucket then for _,r in pairs(bucket) do if r.finish>now then return true end end end
            local ready=self.readyPermanent and self.readyPermanent[id]
            if ready and next(ready) then return true end
        end
    end
    local p=self.primed
    if self.procEnabled and p and p.key==slot.abilityKey and now<p.untilTime and not p.fadeAt then return true end
    local state=self.procEnabled and slot.procEffect and self.procState[slot.procEffect]
    if state and state>now then return true end
    if state then self.procState[slot.procEffect]=nil end
    return false
end
function T:TargetCount(slot,now)
    if slot.toggleGroup=="banner" or not self.targetsEnabled or not slot.targetEffect then return 0 end
    if self.targetBlacklist[slot.abilityKey] or self.targetBlacklist[slot.visualKey] or self.targetBlacklist[slot.targetEffect] or (slot.recipientEffect and self.targetBlacklist[slot.recipientEffect]) then return 0 end
    if slot.recipientAliases then
        -- Union direct morph records and attributed stat-buff records.
        -- No temporary recipient table allocated on the HUD tick.
        local buckets=self.sharedRecords[slot.abilityKey]
        -- Freedom's shared Minor Protection is personal, so never count
        -- its timer as a group Minor Resolve recipient.
        local direct=not slot.sharedEffect and self.real[slot.targetEffect] or nil
        local n=0
        local groupOnly=self.groupOnly
        if direct then for _,r in pairs(direct) do
            if r.finish>now and r.isTarget and (not groupOnly or self:IsGroupRecipient(r)) then n=n+1 end
        end end
        if buckets then for i,id in ipairs(slot.recipientAliases) do
            local bucket=buckets[id]
            if bucket then for key,r in pairs(bucket) do
                if r.finish>now and r.isTarget and self:IsGroupRecipient(r) then
                    local previous=direct and direct[key]
                    local seen=previous and previous.finish>now and previous.isTarget
                    if not seen then for j=1,i-1 do
                        local earlier=buckets[slot.recipientAliases[j]]
                        local old=earlier and earlier[key]
                        if old and old.finish>now and old.isTarget then seen=true; break end
                    end end
                    if not seen then n=n+1 end
                end
            end end
        end end
        return n
    end
    local follow=BUILTIN.nextPhase[slot.targetEffect]
    local bucket
    if slot.recipientEffect or slot.sharedEffect then
        local records=self.sharedRecords[slot.abilityKey]
        bucket=records and records[slot.recipientEffect or slot.sharedEffect]
    else bucket=(follow and self.real[follow]) or self.real[slot.targetEffect] end
    if not bucket and not (slot.recipientEffect and not slot.sharedEffect) then return 0 end
    local n=0
    local groupOnly=self.groupOnly
    for k,r in pairs(bucket or {}) do
        if r.finish<=now then bucket[k]=nil
        elseif r.isTarget and (not groupOnly or r.isDebuff or self:IsGroupRecipient(r)) then n=n+1 end
    end
    -- A unique primary effect and a shared recipient effect may both
    -- report a member. Deduplicate the recipients of both.
    if slot.recipientEffect and not slot.sharedEffect and slot.targetEffect~=slot.recipientEffect then
        local direct=self.real[slot.targetEffect]
        if direct then for k,r in pairs(direct) do
            if r.finish<=now then direct[k]=nil
            elseif r.isTarget and (not groupOnly or r.isDebuff or self:IsGroupRecipient(r)) and not (bucket and bucket[k] and bucket[k].isTarget) then n=n+1 end
        end end
    end
    return n
end

function T:ClearEstimate(effectId)
    for key,entries in pairs(self.bindings) do
        for _,rule in ipairs(entries) do
            if rule.effect==effectId and rule.mode=="auto" and self.fallback[key] then
                self.fallback[key][effectId]=nil
            end
        end
    end
end

local function targetKey(unitId,unitTag,unitName,effectSlot)
    if unitId and unitId>0 then return "id:"..unitId end
    if unitTag and unitTag~="" then return "tag:"..unitTag..":"..tostring(unitName or "")..":"..tostring(effectSlot or 0) end
    return "unknown:"..tostring(unitName or "")..":"..tostring(effectSlot or 0)
end

local function record(beginTime,endTime,stackCount)
    local gameNow=GetGameTimeSeconds()
    if type(endTime)~="number" or endTime<=gameNow then return nil end
    local left=(endTime-gameNow)*1000
    local span=(endTime-(beginTime or gameNow))*1000
    -- The server's begin time can sit slightly ahead of the client clock.
    -- Keep the effect's own length for such a small offset, so the countdown
    -- opens on its nominal number; a genuinely longer remainder still wins.
    local duration=span
    if span<=0 or left-span>500 then duration=math.max(left,span) end
    return {finish=GetFrameTimeMilliseconds()+left,duration=duration,stacks=stackCount or 0,gameEnd=endTime,gameBegin=type(beginTime)=="number" and beginTime or nil}
end
-- True for a gain/update that belongs to an older application than the one
-- held (game times oldBegin/oldEnd): it ends earlier and did not start later.
-- Such a delayed event must not shorten a refreshed timer or lower stacks.
local function olderApplication(oldBegin,oldEnd,beginTime,endTime)
    return type(oldEnd)=="number" and type(endTime)=="number" and endTime>0 and endTime<oldEnd-.05 and
        (type(beginTime)~="number" or type(oldBegin)~="number" or beginTime<=oldBegin+.05)
end

-- Shared effects are attached only to the most recent matching successful
-- cast. Refreshes from unrelated skills must not extend that skill's timer.
local function unitNameKey(name)
    return type(name)=="string" and name:gsub("%^.*$","") or ""
end
function T:RefreshGroupNames()
    self.groupRosterKnown=false
    self.groupAliases=nil; self.playerDisplayName=nil
    if not self.enabled or (not self.groupOnly and not self.groupBuffWanted and (not self.sharedWanted or not next(self.sharedWanted))) then self.groupNames=nil; self.playerName=nil; return end
    self.groupNames={}
    if not GetUnitName then return end
    self.playerName=unitNameKey(GetUnitName("player"))
    self.playerDisplayName=GetUnitDisplayName and unitNameKey(GetUnitDisplayName("player")) or ""
    if not GetGroupSize or not GetGroupUnitTagByIndex then return end
    self.groupRosterKnown=true
    self.groupAliases={}
    for i=1,GetGroupSize() do
        local tag=GetGroupUnitTagByIndex(i)
        if tag and tag~="" then
            local name=unitNameKey(GetUnitName(tag))
            if name~="" and name~=self.playerName then
                self.groupNames[name]=true
                local display=GetUnitDisplayName and unitNameKey(GetUnitDisplayName(tag)) or ""
                if display~="" and display~=self.playerDisplayName then self.groupAliases[display]=name end
            end
        end
    end
end
function T:IsGroupRecipient(r)
    if self.groupRosterKnown and r.groupName and r.groupName~="" then return self.groupNames and self.groupNames[r.groupName] or false end
    return r.isGroup
end
local function groupBuffIdentity(self,id,unitTag,unitName)
    if not BUILTIN.groupBuffEffects[id] or unitTag=="player" then return nil end
    local name=unitNameKey(unitName)
    if name~="" and name==self.playerDisplayName then return nil end
    if self.groupAliases and self.groupAliases[name] then name=self.groupAliases[name] end
    local tagged=unitTag and unitTag:match("^group%d+$")~=nil
    if not tagged and not (self.groupNames and self.groupNames[name]) then return nil end
    if self.playerName and self.playerName~="" and name==self.playerName then return nil end
    if tagged and AreUnitsEqual and AreUnitsEqual("player",unitTag) then return nil end
    -- A verified roster name survives a group-tag change. Fall back to
    -- the group tag when the localized recipient name is unavailable.
    if self.groupNames and self.groupNames[name] then return "name:"..name,name end
    if tagged then
        local rosterName=GetUnitName and unitNameKey(GetUnitName(unitTag)) or ""
        if rosterName~="" and rosterName==self.playerName then return nil end
        if self.groupNames and self.groupNames[rosterName] then return "name:"..rosterName,rosterName end
        return "group:"..unitTag,name
    end
    return "name:"..name,name
end
function T:ObserveShared(change,id,key,r,unitTag,unitId,debuff,endTime,abilityType,unitName)
    if not self.sharedWanted or not self.sharedWanted[id] then return end
    if change==EFFECT_RESULT_FADED then
        for _,byEffect in pairs(self.sharedRecords) do
            local bucket=byEffect[id]; local old=bucket and bucket[key]
            if old and (not endTime or endTime==0 or endTime>=old.gameEnd-.05) then bucket[key]=nil end
        end
        return
    end
    local cast=self.sharedCast[id]
    if not r or not cast or GetFrameTimeMilliseconds()>cast.untilTime then return end
    local byEffect=self.sharedRecords[cast.key] or {}; self.sharedRecords[cast.key]=byEffect
    local bucket=byEffect[id] or {}; byEffect[id]=bucket
    local name=unitNameKey(unitName)
    local ally=cast.recipient and ((unitTag and unitTag:match("^group%d+$")~=nil) or (self.groupNames and self.groupNames[name]))
    if self.playerName and self.playerName~="" and name==self.playerName then ally=false end
    if ally and AreUnitsEqual and AreUnitsEqual("player",unitTag) then ally=false end
    local groupIdentity,groupName=groupBuffIdentity(self,id,unitTag,unitName)
    if cast.recipient and BUILTIN.groupBuffEffects[id] then ally=groupIdentity~=nil; name=groupName or name end
    if ABILITY_TYPE_AREAEFFECT and abilityType==ABILITY_TYPE_AREAEFFECT and not groupIdentity then ally=false end
    -- Keep timer observations for self or hostile targets, but only count
    -- group members for recipient rules. Never count the caster as an ally.
    if cast.recipient and unitTag~="player" and not ally then return end
    -- A delayed update of an older application keeps the newer timer.
    local old=bucket[key]
    if old and olderApplication(old.gameBegin,old.gameEnd,r.gameBegin,r.gameEnd) then return end
    bucket[key]={finish=r.finish,duration=r.duration,gameEnd=r.gameEnd,gameBegin=r.gameBegin,stacks=0,
        isGroup=ally,isDebuff=debuff,groupName=name,
        isTarget=((unitId and unitId>0) or groupIdentity~=nil) and unitTag~="player" and (ally or (not cast.recipient and debuff)) or false}
end

function T:OnDeviceEffect(parent,id,change,effectSlot,beginTime,endTime)
    self.deviceState=self.deviceState or {}
    local state=self.deviceState[parent]
    if id==parent and BUILTIN.devices[parent][1]~=parent and change~=EFFECT_RESULT_FADED then return end
    if not state then state={}; self.deviceState[parent]=state end
    -- Mines have unique child IDs. Frozen Gates use the same ability ID for
    -- each placed device, so the engine's instance slot distinguishes them.
    local key=id==parent and tostring(effectSlot or 0) or id
    local prior=state[key]
    if change==EFFECT_RESULT_FADED then
        if id==parent and BUILTIN.devices[parent][1]~=parent then
            -- A parent fade removes the complete mines placement, unless
            -- the new placement is more recent than this fade.
            for k,r in pairs(state) do if not endTime or endTime==0 or r.gameEnd<=endTime+.05 then state[k]=nil end end
        elseif prior and (not endTime or endTime==0 or endTime>=prior.gameEnd-.05) then state[key]=nil end
    elseif (change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED) and (id~=parent or BUILTIN.devices[parent][1]==parent) then
        local r=record(beginTime,endTime,0)
        if r then state[key]=r end
    end
end

function T:DeviceState(slot,now)
    local state=self.deviceState and self.deviceState[slot.deviceParent]
    if not state then return nil end
    local count,best=0,nil
    local soonest=self:Soonest(slot)
    for key,r in pairs(state) do
        if r.finish<=now then state[key]=nil
        else count=count+1; if not best or (soonest and r.finish<best.finish) or (not soonest and r.finish>best.finish) then best=r end end
    end
    return count,best and best.finish-now or 0,best and best.duration or 0
end

function T:OnEffect(_,change,effectSlot,_,unitTag,beginTime,endTime,stackCount,_,buffType,effectType,abilityType,_,unitName,unitId,effectId,sourceType)
    if not self.enabled or not self.watched[effectId] then return end
    if self.targetStackWanted and self.targetStackWanted[effectId] and (effectId==52790 or not sourceType or sourceType==COMBAT_UNIT_TYPE_PLAYER) then
        -- Do not publish a different enemy's stack count. The reticle
        -- snapshot is refreshed once for the exact tracked effect event.
        self.reticleStackRecovery=GetFrameTimeMilliseconds()+100
        if unitTag=="reticleover" then
            self.reticleStacks=self.reticleStacks or {}
            self.reticleStacks[effectId]=change==EFFECT_RESULT_FADED and 0 or tonumber(stackCount) or 0
        end
        if effectId==52790 then return end -- external taunt counter, not our duration
    end
    if sourceType and COMBAT_UNIT_TYPE_PLAYER and sourceType~=COMBAT_UNIT_TYPE_PLAYER then return end
    if self.primeWanted and self.primeWanted[effectId] and unitTag=="player" then self:ObservePrime(change,endTime) end
    if self.reticleWanted and self.reticleWanted[effectId] and unitTag~="reticleover" and unitTag~="player" and (not unitTag or unitTag=="") then
        -- Some enemy events omit a unit tag. Recover the selected reticle
        -- once, without scanning other enemies or adding an update loop.
        self.reticleStackRecovery=GetFrameTimeMilliseconds()+100
    end
    local chargeParent=self.chargeWanted and self.chargeWanted[effectId]
    if chargeParent==20824 or effectId==262658 then
        self:ObserveFlameCharges(effectId,change,unitTag,unitName,beginTime,endTime,stackCount)
        chargeParent=nil -- isolate 20s charges from the 45s damage buff
    end
    if chargeParent then
        local now=GetFrameTimeMilliseconds()
        local state=self.chargeState[chargeParent]
        if BUILTIN.chargeTrigger[effectId] then
            if change==EFFECT_RESULT_GAINED and state and state.count>0 and (not state.hit or now-state.hit>500) then
                state.count=state.count-1; state.hit=now
            end
            return
        elseif BUILTIN.trapEffects[chargeParent] then
            if effectId==BUILTIN.trapEffects[chargeParent] and change==EFFECT_RESULT_GAINED then self.chargeState[chargeParent]={count=0}
            elseif effectId==chargeParent and change==EFFECT_RESULT_GAINED then self.chargeState[chargeParent]={count=1}
            elseif effectId==chargeParent and change==EFFECT_RESULT_FADED then self.chargeState[chargeParent]={count=0} end
        elseif change==EFFECT_RESULT_FADED then self.chargeState[chargeParent]={count=0}
        elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
            local count=tonumber(stackCount) or 0
            local finish=type(endTime)=="number" and endTime>GetGameTimeSeconds() and now+(endTime-GetGameTimeSeconds())*1000 or nil
            if chargeParent==20824 and count==5 and (unitTag=="player" or selfName(unitName)) and (not state or state.count<5) then self:InferFlameActivation(now) end
            if count>0 then self.chargeState[chargeParent]={count=count,finish=finish}
            elseif chargeParent~=46331 and change==EFFECT_RESULT_GAINED and not state then self.chargeState[chargeParent]={count=BUILTIN.chargeSkills[chargeParent] or 0}
            elseif chargeParent==46331 and change==EFFECT_RESULT_UPDATED and state and tonumber(stackCount)==0 then state.count=0 end
        end
    end
    local deviceParent=self.deviceWanted and self.deviceWanted[effectId]
    if deviceParent then self:OnDeviceEffect(deviceParent,effectId,change,effectSlot,beginTime,endTime); return end
    local gained=change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED
    local group=self.toggleWanted[effectId]
    if group and unitTag=="player" then
        -- Toggles have no end time. An event of an earlier activation (older
        -- start) arrives late and must neither switch the current one off
        -- nor bring a switched-off one back.
        local known=self.toggleGame[effectId]
        local started=type(beginTime)=="number" and beginTime>0 and beginTime or nil
        if known and started and started<known-.05 then return end
        if started and (not known or started>known) then self.toggleGame[effectId]=started end
        if change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED or change==EFFECT_RESULT_FADED then
            self.toggleBuffs[effectId]=change~=EFFECT_RESULT_FADED or nil
            if group=="banner" then
                -- A fade is an off signal for the shared Banner activation,
                -- not just one member of an OR of potentially stale aura IDs.
                -- A stale UPDATED event must not resurrect an off Banner.
                if not (gained and self.bannerOffConfirmed) and (change~=EFFECT_RESULT_UPDATED or self.toggleState.banner or self.bannerNative==nil) then
                    self.toggleObserved.banner=true; self.toggleState.banner=gained
                    self.bannerGrace=GetFrameTimeMilliseconds()+300
                    if not gained then for _,id in ipairs(BANNER_IDS) do self.toggleBuffs[id]=nil end end
                end
            else
                self.toggleRetry[group]=nil
                self.toggleObserved[group]=true; self:RefreshToggleGroup(group)
            end
        end
    end
    if self.procWanted[effectId] and unitTag=="player" then
        local known=self.procGame[effectId]
        local older=known and type(endTime)=="number" and endTime>0 and endTime<known.finish-.05 and
            (type(beginTime)~="number" or not known.begin or beginTime<=known.begin+.05)
        if change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
            if not older then
                local left=type(endTime)=="number" and endTime-GetGameTimeSeconds() or 0
                self.procState[effectId]=left>0 and GetFrameTimeMilliseconds()+left*1000 or
                    ((not endTime or endTime==0) and math.huge or nil)
                self.procGame[effectId]=type(endTime)=="number" and endTime>0 and {finish=endTime,begin=type(beginTime)=="number" and beginTime or nil} or nil
            end
        elseif change==EFFECT_RESULT_FADED and not older then self.procState[effectId]=nil; self.procGame[effectId]=nil end
    end
    local groupIdentity,groupName=groupBuffIdentity(self,effectId,unitTag,unitName)
    -- A confirmed group member is not a ground-area object. Use a stable
    -- key even when the engine reports a missing/zero runtime unit ID.
    local key=groupIdentity or targetKey(unitId,unitTag,unitName,effectSlot)
    if self.readyWanted and self.readyWanted[effectId] then
        self.readyPermanent=self.readyPermanent or {}
        local bucket=self.readyPermanent[effectId] or {}; self.readyPermanent[effectId]=bucket
        if gained and (not endTime or endTime==0) then bucket[key]=true
        else bucket[key]=nil end
    end
    if self.sharedWanted and self.sharedWanted[effectId] then
        local debuff=BUFF_EFFECT_TYPE_DEBUFF and (effectType==BUFF_EFFECT_TYPE_DEBUFF or buffType==BUFF_EFFECT_TYPE_DEBUFF)
        self:ObserveShared(change,effectId,key,gained and record(beginTime,endTime,0) or nil,unitTag,unitId,debuff,endTime,abilityType,unitName)
    end
    local bucket=self.real[effectId] or {}; self.real[effectId]=bucket
    local prior=bucket[key]
    -- Ignore delayed fades for a refreshed effect before touching its stacks.
    if change==EFFECT_RESULT_FADED and prior and endTime and endTime~=0 and endTime<prior.gameEnd-.05 then return end
    -- A delayed gain/update of an older application must not shorten the
    -- current timer or lower its stacks.
    if gained and prior and olderApplication(prior.gameBegin,prior.gameEnd,beginTime,endTime) then return end
    if self.stackWanted[effectId] then
        local count=tonumber(stackCount) or 0
        if gained and count>0 then
            self.stackSeen[effectId]=true; self.stackZeroUntil[effectId]=nil
            if unitTag=="player" then
                self.permanentStacks[effectId]=(not endTime or endTime<=GetGameTimeSeconds()) and count or nil
                self.snapshotStacks[effectId]=nil
            end
        elseif change==EFFECT_RESULT_FADED or (change==EFFECT_RESULT_UPDATED and self.stackSeen[effectId] and count==0) then
            -- A real reset wins over a stale native count briefly, not for
            -- the rest of the session. Unrelated zero-stack gain events
            -- must never shut down native stack tracking permanently.
            self.stackZeroUntil[effectId]=GetFrameTimeMilliseconds()+350
            if unitTag=="player" then self.permanentStacks[effectId]=nil; self.snapshotStacks[effectId]=nil end
            if self.scan[effectId] then self.scan[effectId][unitTag]=nil end
        end
    end
    if gained then
        local phase=BUILTIN.phaseInfo[effectId]
        local r=record(beginTime,endTime,phase and phase.count or stackCount)
        if not r and phase and change==EFFECT_RESULT_GAINED then
            local clock=GetGameTimeSeconds()
            r=record(clock,clock+phase.duration,phase.count)
        end
        if r then
            -- Only trustworthy, unique runtime unit IDs contribute to counts.
            -- Selected AoE heals count other recipients (not the caster).
            -- All other buffs, reticle snapshots and estimates are excluded.
            local debuff=BUFF_EFFECT_TYPE_DEBUFF and (effectType==BUFF_EFFECT_TYPE_DEBUFF or buffType==BUFF_EFFECT_TYPE_DEBUFF)
            local ally=ALLY_COUNT_EFFECTS[effectId]
            -- For any other slotted effect, count a real, identified friendly
            -- player rather than requiring a hard-coded heal ID. Unknown
            -- unit tags are accepted only for the audited recipient IDs.
            if not ally and self.targetWanted and self.targetWanted[effectId] and unitTag and unitTag~="" and unitTag~="player" and not debuff then
                local friendlyPlayer=unitTag:match("^group%d+$")~=nil or
                    (IsUnitPlayer and DoesUnitExist and DoesUnitExist(unitTag) and IsUnitPlayer(unitTag) and (not IsUnitAttackable or not IsUnitAttackable(unitTag)))
                local description=GetAbilityTargetDescription and GetAbilityTargetDescription(effectId,nil,unitTag)
                ally=friendlyPlayer and description~="Self"
            end
            if groupIdentity and not debuff then ally=true end
            if ABILITY_TYPE_AREAEFFECT and abilityType==ABILITY_TYPE_AREAEFFECT and not groupIdentity then ally=false end
            if ally and not groupIdentity and unitTag and unitTag~="" and IsUnitPlayer and DoesUnitExist and DoesUnitExist(unitTag) and not IsUnitPlayer(unitTag) then ally=false end
            if ally and unitTag and unitTag~="" and AreUnitsEqual and AreUnitsEqual("player",unitTag) then ally=false end
            if ally and GetUnitName and unitName and unitName~="" and unitName==GetUnitName("player") then ally=false end
            r.isTarget=((unitId and unitId>0) or groupIdentity~=nil) and unitTag~="player" and
                (ally or debuff or (not BUFF_EFFECT_TYPE_DEBUFF and unitTag=="reticleover")) or false
            r.isDebuff=debuff or (not BUFF_EFFECT_TYPE_DEBUFF and unitTag=="reticleover")
            r.isGroup=(unitTag and unitTag:match("^group%d+$")~=nil) or (self.groupNames and self.groupNames[unitNameKey(unitName)])
            r.groupName=groupName or unitNameKey(unitName)
            if BUILTIN.singleTarget[effectId] and r.isTarget then
                -- A transfer replaces the earlier target; a delayed fade of
                -- that earlier target must not erase the new one.
                for old in pairs(bucket) do if old~=key then bucket[old]=nil end end
                self.scan[effectId]=nil
            end
            local other=BUILTIN.nextPhase[effectId] or BUILTIN.previousPhase[effectId]
            if other then self.real[other]=nil; self.scan[other]=nil; self.reticle[other]=nil end
            bucket[key]=r
            if unitTag=="reticleover" and self.reticleWanted and self.reticleWanted[effectId] then self.reticle[effectId]=r end
            self.effectSeen[effectId]=true
            if BUILTIN.previousPhase[effectId] then self.effectSeen[BUILTIN.previousPhase[effectId]]=true end
            self.phaseSeen[effectId]=true
            -- Real observations supersede any estimates for this effect.
            self:ClearEstimate(effectId)
        end
    elseif change==EFFECT_RESULT_FADED then
        if prior then bucket[key]=nil end
        self.effectSeen[effectId]=true
        local rr=self.reticle[effectId]
        if unitTag=="reticleover" and rr and (not endTime or endTime==0 or endTime>=rr.gameEnd-.05) then self.reticle[effectId]=nil end
        -- A reticle snapshot can otherwise outlive an observed early fade.
        if self.scan[effectId] then
            local snapshot=self.scan[effectId][unitTag]
            if snapshot and (not endTime or endTime==0 or endTime>=snapshot.gameEnd-.05) then self.scan[effectId][unitTag]=nil end
        end
        -- If no matching observed gain, still stop an estimate for a known fade.
        self:ClearEstimate(effectId)
    end
end

-- Nothing Wasted: prefer actual effect counts. Some clients expose a
-- small integer on the combat gain instead of an effect stack update.
local function nwStackCount(value)
    local n=integer(value)
    return n and n<=10 and n or nil
end
function T:ClearNothingWasted()
    self.nwFinish,self.nwCount,self.nwFadeAt,self.nwObserved,self.nwRecoverAt=nil,nil,nil,nil,nil
    self.nwCountSource,self.nwCountAt,self.nwGameEnd,self.nwGainAt,self.nwGameBegin=nil,nil,nil,nil,nil
end
function T:ObserveNothingWasted(beginTime,endTime,count,snapshot)
    local now,gameNow=GetFrameTimeMilliseconds(),GetGameTimeSeconds()
    local actual=nwStackCount(count)
    local changed=actual and self.nwCount and actual~=self.nwCount
    if actual then
        self.nwCount,self.nwCountSource,self.nwCountAt=actual,snapshot and "snapshot" or "effect",now
        if self.nwDebug then d("Zera UI NW "..self.nwCountSource.." count="..actual) end
    elseif snapshot then return end
    -- Zero on a hidden-effect gain/update is often absent stack metadata,
    -- not a fade. Only actual fade or expiry should remove a live count.
    self.nwFadeAt=nil
    local left=type(endTime)=="number" and (endTime-gameNow)*1000 or 0
    if not snapshot then self.nwGainAt=now end
    if left>0 and left<=NW_DURATION+500 then
        self.nwFinish=now+left; self.nwObserved=true; self.nwGameEnd=endTime
        self.nwGameBegin=type(beginTime)=="number" and beginTime or nil
    elseif not snapshot then
        self.nwFinish=now+NW_DURATION; self.nwObserved=true
    elseif not self.nwObserved and type(beginTime)=="number" and beginTime>0 then
        local age=(gameNow-beginTime)*1000
        if age>=0 and age<NW_DURATION then self.nwFinish=now+NW_DURATION-age; self.nwObserved=true end
    end
    if snapshot and actual and (not self.nwFinish or (changed and left<=0)) then self.nwFinish=now+NW_DURATION; self.nwObserved=true end
end
function T:OnNWCombat(_,result,isError,_,_,_,sourceName,sourceType,targetName,targetType,hitValue,_,_,_,_,_,ability)
    if not self.nwListening or isError or ability~=NW_ID then return end
    local selfTarget=targetType==COMBAT_UNIT_TYPE_PLAYER or selfName(targetName)
    local ownSource=sourceType==COMBAT_UNIT_TYPE_PLAYER or selfName(sourceName)
    if not ownSource and not (unknownSource(sourceType) and selfTarget) then return end
    if not selfTarget and not (ownSource and unknownSource(targetType)) then return end
    local now=GetFrameTimeMilliseconds()
    if self.nwDebug then d("Zera UI NW combat: "..tostring(result).." hitValue="..tostring(hitValue)) end
    if result==ACTION_RESULT_EFFECT_FADED then
        -- A fade right after a new gain belongs to the replaced application.
        if not (self.nwGainAt and now-self.nwGainAt<400) then self.nwFadeAt=now+200 end
    elseif result~=nil then
        -- The supplied DT5 trigger accepts any successful combat result for
        -- this exact hidden passive ID, including its refresh/decay events.
        self.nwFadeAt=nil; self.nwFinish=now+NW_DURATION; self.nwObserved=true; self.nwGainAt=now
        local candidate=nwStackCount(hitValue)
        if candidate and selfTarget and
            (result==ACTION_RESULT_EFFECT_GAINED or result==ACTION_RESULT_EFFECT_GAINED_DURATION) and
            (not self.nwCountAt or self.nwCountSource=="combat" or now-self.nwCountAt>200) then
            self.nwCount,self.nwCountSource,self.nwCountAt=candidate,"combat",now
            if self.nwDebug then d("Zera UI NW combat candidate="..candidate) end
        end
        -- If the hidden buff's stack update is missing, recover once after
        -- the matched event. No periodic player buff polling.
        self.nwRecoverAt=now+150
    end
end
function T:OnNWEffect(_,change,_,_,unitTag,beginTime,endTime,count,_,_,_,_,_,unitName,_,ability,sourceType)
    if not self.nwListening or ability~=NW_ID then return end
    local namedSelf=(unitTag==nil or unitTag=="") and (selfName(unitName) or ((not unitName or unitName=="") and sourceType==COMBAT_UNIT_TYPE_PLAYER))
    if unitTag~="player" and not namedSelf then return end
    if self.nwDebug then d("Zera UI NW effect: "..tostring(change).." stacks="..tostring(count)) end
    if change==EFFECT_RESULT_FADED then
        -- Ignore the delayed fade of an older application (earlier end).
        if type(endTime)=="number" and endTime>0 and self.nwGameEnd and endTime<self.nwGameEnd-.05 then return end
        self.nwFadeAt=GetFrameTimeMilliseconds()+200
    elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
        -- A delayed update of the previous application must not roll the
        -- live count and time back (e.g. 4 stacks / 11 s to 3 / 6 s).
        if olderApplication(self.nwGameBegin,self.nwGameEnd,beginTime,endTime) then return end
        if nwStackCount(count) then self.nwRecoverAt=nil end
        -- Only a changed count / new gain restarts an inferred clock.
        -- Duplicate same-count effect updates must not extend it forever,
        -- but a real, later end time from the game is always taken.
        local gameNow=GetGameTimeSeconds()
        local newEnd=type(endTime)=="number" and endTime>gameNow and (not self.nwGameEnd or endTime>self.nwGameEnd+.05)
        if change==EFFECT_RESULT_GAINED or newEnd or (nwStackCount(count) and (count~=self.nwCount or self.nwCountSource=="combat")) or self.nwFadeAt or not self.nwFinish then
            self:ObserveNothingWasted(beginTime,endTime,count,false)
        end
    end
end
function T:ReconcileNothingWasted()
    local wanted=self.enabled and self.nwWanted and EVENT_COMBAT_EVENT and EVENT_EFFECT_CHANGED and
        REGISTER_FILTER_ABILITY_ID and COMBAT_UNIT_TYPE_PLAYER
    if wanted and not self.nwListening then
        self.nwListening=true
        EVENT_MANAGER:RegisterForEvent(NW_COMBAT,EVENT_COMBAT_EVENT,function(...) self:OnNWCombat(...) end)
        EVENT_MANAGER:AddFilterForEvent(NW_COMBAT,EVENT_COMBAT_EVENT,REGISTER_FILTER_ABILITY_ID,NW_ID)
        -- Hidden buff combat events may have source NONE. Exact ability ID
        -- remains engine-filtered; verify the local source/recipient in Lua.
        EVENT_MANAGER:RegisterForEvent(NW_EFFECT,EVENT_EFFECT_CHANGED,function(...) self:OnNWEffect(...) end)
        EVENT_MANAGER:AddFilterForEvent(NW_EFFECT,EVENT_EFFECT_CHANGED,REGISTER_FILTER_ABILITY_ID,NW_ID)
        -- Exact ID filter stays in the engine. Hidden player effects may
        -- lack a unit tag; verify their player name and source in Lua.
        self:ScanUnit("player")
    elseif not wanted and self.nwListening then
        EVENT_MANAGER:UnregisterForEvent(NW_COMBAT,EVENT_COMBAT_EVENT)
        EVENT_MANAGER:UnregisterForEvent(NW_EFFECT,EVENT_EFFECT_CHANGED)
        self.nwListening=nil; self:ClearNothingWasted()
    end
end
function T:GetNothingWasted(slot,now)
    if not self.nwListening or not slot.nwSlot then return 0,nil end
    if self.nwFadeAt and now>=self.nwFadeAt then self:ClearNothingWasted() end
    local left=self.nwFinish and math.max(0,self.nwFinish-now) or 0
    -- Do not show an old count indefinitely if the game never supplied the
    -- next decay event. Allow a short grace for asynchronous event delivery.
    if self.nwFinish and now>self.nwFinish+250 then self:ClearNothingWasted() end
    return left,self.nwCount
end

function T:ObserveLandslide(change,beginTime,endTime,count)
    if change==EFFECT_RESULT_FADED then
        local old=self.landslide
        if not old or not endTime or endTime==0 or not old.gameEnd or endTime>=old.gameEnd-.05 then self.landslide=nil end
    elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
        local old=self.landslide
        if old and olderApplication(old.gameBegin,old.gameEnd,beginTime,endTime) then return end
        count=tonumber(count) or 0
        if count<=0 then self.landslide=nil; return end
        local r=record(beginTime,endTime,count)
        self.landslide=r or {stacks=count,finish=math.huge}
    end
end

function T:ObservePassiveEffect(id,change,beginTime,endTime)
    local old=self.passiveEffects[id]
    if change==EFFECT_RESULT_FADED then
        -- A delayed fade belonging to the previous application must not
        -- erase a newer refresh of the same passive.
        if old and (not endTime or endTime==0 or endTime>=old.gameEnd-.05) then self.passiveEffects[id]=nil end
    elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
        if old and olderApplication(old.gameBegin,old.gameEnd,beginTime,endTime) then return end
        local observed=record(beginTime,endTime,0)
        if observed then self.passiveEffects[id]=observed end
    end
end
function T:GetPassiveBadges(slot,now)
    if not self.enabled or not self.passiveEffects then return 0,0,0,0,nil end
    if self.vampirePassiveEnabled and slot.vampirePassiveSlot then
        local first,second=self.passiveEffects[135189],self.passiveEffects[135190]
        local best=first and second and (first.finish>=second.finish and first or second) or first or second
        return best and math.max(0,best.finish-now) or 0,best and best.duration or 0,0,0,"vampire"
    end
    local mode=self.arcanistPassiveMode
    local family=slot.arcanistPassiveSlot
    if family and (mode==family or mode=="Both") then
        local abyss,fate=self.passiveEffects[263369],self.passiveEffects[268372]
        return abyss and math.max(0,abyss.finish-now) or 0,abyss and abyss.duration or 0,
            fate and math.max(0,fate.finish-now) or 0,fate and fate.duration or 0,"arcanist"
    end
    return 0,0,0,0,nil
end
function T:OnAuxEffect(_,change,effectSlot,_,unitTag,beginTime,endTime,stacks,_,_,_,_,_,_,_,id,sourceType)
    if not self.enabled or unitTag~="player" or not self.auxWanted[id] then return end
    if self.passiveWanted[id] then self:ObservePassiveEffect(id,change,beginTime,endTime); return end
    if id==LANDSLIDE then
        -- This self-only passive cannot be applied by another player. Some
        -- passive effects report an unclassified source, so do not drop it.
        self:ObserveLandslide(change,beginTime,endTime,stacks)
        return
    end
    if sourceType==nil or sourceType==0 or sourceType==COMBAT_UNIT_TYPE_NONE or sourceType==COMBAT_UNIT_TYPE_PLAYER or sourceType==COMBAT_UNIT_TYPE_PLAYER_PET then return end
    local bucket=self.external[id] or {}; self.external[id]=bucket
    local old=bucket[effectSlot]
    if change==EFFECT_RESULT_FADED then
        if old and (not endTime or endTime==0 or endTime>=old.gameEnd-.05) then bucket[effectSlot]=nil end
    elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
        if old and olderApplication(old.gameBegin,old.gameEnd,beginTime,endTime) then return end
        if effectSlot and effectSlot>0 then bucket[effectSlot]=record(beginTime,endTime,0) end
    end
end

function T:ReconcileAux()
    local wanted=self.enabled and self.auxWanted or {}
    local changed=false
    for id,ns in pairs(self.auxWatched) do
        if not wanted[id] then
            EVENT_MANAGER:UnregisterForEvent(ns,EVENT_EFFECT_CHANGED)
            self.auxWatched[id]=nil; self.external[id]=nil; self.passiveEffects[id]=nil; changed=true
            if id==LANDSLIDE then self.landslide=nil end
        end
    end
    if not EVENT_EFFECT_CHANGED or not REGISTER_FILTER_ABILITY_ID or not REGISTER_FILTER_UNIT_TAG then return end
    for id in pairs(wanted) do
        if not self.auxWatched[id] then
            local ns="ZeraUIAuxEffect_"..id
            EVENT_MANAGER:RegisterForEvent(ns,EVENT_EFFECT_CHANGED,self.auxCallback)
            EVENT_MANAGER:AddFilterForEvent(ns,EVENT_EFFECT_CHANGED,REGISTER_FILTER_ABILITY_ID,id)
            EVENT_MANAGER:AddFilterForEvent(ns,EVENT_EFFECT_CHANGED,REGISTER_FILTER_UNIT_TAG,"player")
            self.auxWatched[id]=ns; changed=true
        end
    end
    if changed then self:ScanUnit("player") end
end

function T:AuxCount(slot,now)
    if slot.landslideSlot and self.landslideEnabled and self.landslide and self.landslide.finish>now then return "L:"..self.landslide.stacks end
    local id=slot.externalCountEffect
    if self.externalCountsEnabled and id then
        local count=0
        for _,r in pairs(self.external[id] or {}) do if r.finish>now then count=count+1 end end
        if count>0 then return "E:"..count end
    end
    return ""
end

-- Off Balance can be reported with different effect IDs. Resolve the
-- localized name from the canonical ability and match the current target's
-- buff snapshot, regardless of who applied it. No unfiltered event listener.
local function offBalanceKey(name) return normalizedName(name):gsub("%^.*$","") end
function T:IsOffBalance(id,name)
    if OFF_BALANCE[id] then return true end
    local cache=self.offBalanceIdCache
    local known=id and cache and cache[id]
    if known and known.name==name then return known.result end
    local n=offBalanceKey(name)
    local result=n~="" and (n==(self.offBalanceNameKey or offBalanceKey(self.offBalanceName)) or n==(self.offBalanceCleanKey or offBalanceKey(self.offBalanceCleanName)) or n=="off balance")
    -- Do not cache absent names or invalid IDs. Include the reported name so
    -- a transient or reused ID cannot poison a later valid name match.
    if type(id)=="number" and id>0 and n~="" then
        if not cache then cache={}; self.offBalanceIdCache=cache end
        cache[id]={name=name,result=result}
    end
    return result
end
function T:UpdateOffBalance(now)
    if not self.enabled or not self.balanceWanted then return end
    if self.nextBalanceScan and now<self.nextBalanceScan then return end
    self.nextBalanceScan=now+300
    if not DoesUnitExist("reticleover") or not IsUnitAttackable("reticleover") or (IsUnitDead and IsUnitDead("reticleover")) then
        self.offBalance=nil; return
    end
    if not GetNumBuffs or not GetUnitBuffInfo then return end
    local found
    for i=1,(GetNumBuffs("reticleover") or 0) do
        local name,started,ending,_,_,_,_,_,_,_,id=GetUnitBuffInfo("reticleover",i)
        if self:IsOffBalance(id,name) then
            local r=record(started,ending,0)
            if r and (not found or r.finish>found.finish) then found=r end
        end
    end
    self.offBalance=found
end
function T:OffBalanceActive(slot,now)
    local r=self.offBalance
    local event=self.offBalanceEvent
    if event and event.finish>now and (not r or r.finish<=now) then r=event end
    return slot.balanceSlot and r and r.finish>now and
        (not DoesUnitExist or DoesUnitExist("reticleover")) and
        (not IsUnitAttackable or IsUnitAttackable("reticleover")) and
        (not IsUnitDead or not IsUnitDead("reticleover")) and r or nil
end
function T:ObserveFlameCharges(id,change,tag,name,beginTime,endTime,stacks)
    if not self.flameWanted or (id~=20824 and id~=262658) or not (tag=="player" or selfName(name)) then return end
    local duration=type(beginTime)=="number" and type(endTime)=="number" and endTime-beginTime or 0
    if duration>22 then return end
    if id==262658 and (duration<18 or duration>22) then return end
    local state=self.chargeState[20824]
    if change==EFFECT_RESULT_FADED then
        if state and (not endTime or endTime==0 or not state.gameEnd or endTime>=state.gameEnd-.05) then state.count=0 end
        return
    end
    if change~=EFFECT_RESULT_GAINED and change~=EFFECT_RESULT_UPDATED then return end
    local count=tonumber(stacks) or 0
    if count>0 and count<=5 then
        local now=GetFrameTimeMilliseconds()
        local observed=record(beginTime,endTime,count)
        local finish=observed and duration>=18 and duration<=22 and observed.finish or (state and state.finish and state.finish>now and state.finish or now+20000)
        if count==5 and (not state or state.count<5) then self:InferFlameActivation(now) end
        self.chargeState[20824]={count=count,finish=finish,gameEnd=observed and observed.gameEnd}
    elseif id==20824 and change==EFFECT_RESULT_UPDATED and state and duration>=18 and duration<=22 then state.count=0 end
end
function T:InferFlameActivation(now)
    if self.flameBuff and self.flameBuff.finish>=now+44000 then return end
    self.flameEstimate=now+45000
end
function T:ObserveFlameBuff(id,change,beginTime,endTime)
    local old=self.flameBuff
    if change==EFFECT_RESULT_FADED then
        if old and old.id==id and (not endTime or endTime==0 or endTime>=old.gameEnd-.05) then self.flameBuff=nil; self.flameEstimate=nil end
        return
    end
    if change~=EFFECT_RESULT_GAINED and change~=EFFECT_RESULT_UPDATED then return end
    local duration=type(beginTime)=="number" and type(endTime)=="number" and endTime-beginTime or 0
    if duration<40 or duration>50 then return end -- never confuse the 20s charge effect with the damage buff
    local r=record(beginTime,endTime,0)
    if r then r.id=id; self.flameBuff=r; self.flameSeen=true; self.flameEstimate=nil end
end
function T:OnWhipEffect(_,change,_,_,tag,beginTime,endTime,stacks,_,_,_,_,_,name,unitId,id,sourceType)
    if not self.enabled then return end
    if OFF_BALANCE[id] and self.balanceWanted then
        if tag=="reticleover" then
            if change==EFFECT_RESULT_FADED then
                if self.offBalance and (not unitId or not self.offBalance.unitId or self.offBalance.unitId==unitId) and
                    (not endTime or endTime==0 or endTime>=self.offBalance.gameEnd-.05) then self.offBalance=nil end
                if self.offBalanceEvent and (not unitId or not self.offBalanceEvent.unitId or self.offBalanceEvent.unitId==unitId) and
                    (not endTime or endTime==0 or endTime>=self.offBalanceEvent.gameEnd-.05) then self.offBalanceEvent=nil end
            elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
                local r=record(beginTime,endTime,0)
                if r then r.unitId=unitId; self.offBalance=r; self.offBalanceEvent=r end
            end
        elseif tag~="player" then
            -- Unknown unit tag: coalesce a single reticle scan, never assume
            -- a different group target is the current enemy.
            self.reticleStackRecovery=self.reticleStackRecovery or GetFrameTimeMilliseconds()+100
        end
    elseif FLAME_BUFFS[id] and self.flameWanted and (tag=="player" or ((not tag or tag=="") and (selfName(name) or sourceType==COMBAT_UNIT_TYPE_PLAYER))) then
        self:ObserveFlameBuff(id,change,beginTime,endTime)
        if sourceType==COMBAT_UNIT_TYPE_PLAYER then self:ObserveFlameCharges(id,change,tag,name,beginTime,endTime,stacks) end
    end
end
function T:ReconcileWhip()
    self.whipListeners=self.whipListeners or {}
    if self.balanceWanted and self.enabled and not self.offBalanceName then
        local name=GetAbilityName and GetAbilityName(62988)
        self.offBalanceName=type(name)=="string" and name~="" and name or "Off Balance"
        self.offBalanceCleanName=zo_strformat and zo_strformat("<<1>>",self.offBalanceName) or self.offBalanceName
        self.offBalanceNameKey=offBalanceKey(self.offBalanceName)
        self.offBalanceCleanKey=offBalanceKey(self.offBalanceCleanName)
        self.offBalanceIdCache=nil
    end
    if not EVENT_EFFECT_CHANGED or not REGISTER_FILTER_ABILITY_ID then return end
    local changed=false
    for id,ns in pairs(self.whipListeners) do
        if not self.enabled or not ((OFF_BALANCE[id] and self.balanceWanted) or (FLAME_BUFFS[id] and self.flameWanted)) then
            EVENT_MANAGER:UnregisterForEvent(ns,EVENT_EFFECT_CHANGED); self.whipListeners[id]=nil; changed=true
        end
    end
    if self.enabled then
        for _,ids in ipairs({OFF_BALANCE,FLAME_BUFFS}) do for id in pairs(ids) do
            if ((ids==OFF_BALANCE and self.balanceWanted) or (ids==FLAME_BUFFS and self.flameWanted)) and not self.whipListeners[id] then
                local ns="ZeraUIWhipEffect_"..id
                EVENT_MANAGER:RegisterForEvent(ns,EVENT_EFFECT_CHANGED,self.whipCallback)
                EVENT_MANAGER:AddFilterForEvent(ns,EVENT_EFFECT_CHANGED,REGISTER_FILTER_ABILITY_ID,id)
                self.whipListeners[id]=ns; changed=true
            end
        end end
    end
    if not self.enabled or not self.balanceWanted then self.offBalance=nil; self.offBalanceEvent=nil; self.nextBalanceScan=nil; self.offBalanceIdCache=nil end
    if not self.enabled or not self.flameWanted then self.flameBuff=nil; self.flameEstimate=nil; self.flameSeen=nil end
    if changed and self.enabled then self:ScanUnit("player"); self:ScanUnit("reticleover") end
end
function T:WhipTimer(slot,now)
    if slot.flameSlot then
        local state=self.chargeState[20824]
        if state and state.count>0 and state.finish and state.finish>now then return state.finish-now,20000,false,"charges" end
    end
    local off=self:OffBalanceActive(slot,now)
    if off then return off.finish-now,off.duration,false,"balance" end
    if not slot.flameSlot then return nil end
    local buff=self.flameBuff
    if buff and buff.finish>now then return buff.finish-now,buff.duration,false,"flame" end
    if not buff and self.flameEstimate and self.flameEstimate>now then return self.flameEstimate-now,45000,true,"flame" end
    return 0,0,false,"flame"
end

function T:ScanUnit(unitTag)
    if unitTag=="reticleover" then self.reticle={}; self.offBalance=nil; self.nextBalanceScan=nil end
    if not self.enabled or (not next(self.watched) and not self.nwListening and not next(self.auxWatched) and not next(self.whipListeners or {})) or type(GetNumBuffs)~="function" or type(GetUnitBuffInfo)~="function" then return end
    for _,bucket in pairs(self.scan) do bucket[unitTag]=nil end
    local seenProcs=unitTag=="player" and {} or nil
    local seenToggles=unitTag=="player" and {} or nil
    local nwName=self.nwListening and unitTag=="player" and GetAbilityName and normalizedName(GetAbilityName(NW_ID)) or ""
    if unitTag=="player" then
        for id in pairs(self.snapshotStacks) do self.snapshotStacks[id]=nil end
        for id in pairs(self.external) do self.external[id]=nil end
    end
    if unitTag=="reticleover" then self.reticleStacks={} end
    for i=1,(GetNumBuffs(unitTag) or 0) do
        local name,beginTime,endTime,effectSlot,stacks,_,_,_,_,_,ability,_,castByPlayer=GetUnitBuffInfo(unitTag,i)
        if unitTag=="reticleover" and self.balanceWanted and self:IsOffBalance(ability,name) then
            local r=record(beginTime,endTime,0)
            if r and (not self.offBalance or r.finish>self.offBalance.finish) then self.offBalance=r end
        elseif unitTag=="player" and self.flameWanted and FLAME_BUFFS[ability] then
            self:ObserveFlameBuff(ability,EFFECT_RESULT_UPDATED,beginTime,endTime)
        end
        if unitTag=="player" and castByPlayer and self.flameWanted and (ability==20824 or ability==262658) and (stacks or 0)>0 then
            self:ObserveFlameCharges(ability,EFFECT_RESULT_UPDATED,unitTag,nil,beginTime,endTime,stacks)
        end
        if unitTag=="player" and self.auxWatched[ability] then
            if self.passiveWanted[ability] then self:ObservePassiveEffect(ability,EFFECT_RESULT_UPDATED,beginTime,endTime)
            elseif ability==LANDSLIDE then self:ObserveLandslide(EFFECT_RESULT_UPDATED,beginTime,endTime,stacks)
            elseif ability~=LANDSLIDE and castByPlayer==false then
                local bucket=self.external[ability] or {}; self.external[ability]=bucket
                bucket[effectSlot or i]=record(beginTime,endTime,0)
            end
        end
        if unitTag=="reticleover" and self.targetStackWanted and self.targetStackWanted[ability] and (castByPlayer or ability==52790) then
            self.reticleStacks[ability]=math.max(self.reticleStacks[ability] or 0,tonumber(stacks) or 0)
        end
        if self.nwListening and unitTag=="player" and not self.nwFadeAt then
            if ability==NW_ID or (nwName~="" and normalizedName(name)==nwName) then self:ObserveNothingWasted(beginTime,endTime,stacks,true) end
        end
        if self.watched[ability] and castByPlayer then
            if self.stackWanted[ability] and (stacks or 0)>0 then
                self.stackSeen[ability]=true
                if unitTag=="player" and (not endTime or endTime<=GetGameTimeSeconds()) then self.snapshotStacks[ability]=stacks end
            end
            if seenToggles and self.toggleWanted[ability] then seenToggles[ability]=true end
            if unitTag=="player" and self.procWanted[ability] then
                seenProcs[ability]=true
                local left=type(endTime)=="number" and endTime-GetGameTimeSeconds() or 0
                self.procState[ability]=left>0 and GetFrameTimeMilliseconds()+left*1000 or
                    ((not endTime or endTime==0) and math.huge or nil)
            end
            local r=record(beginTime,endTime,stacks)
            if r then
                self.effectSeen[ability]=true
                if BUILTIN.previousPhase[ability] then self.effectSeen[BUILTIN.previousPhase[ability]]=true end
                self.phaseSeen[ability]=true
                self.scan[ability]=self.scan[ability] or {}
                local old=self.scan[ability][unitTag]
                if not old or r.finish>old.finish then self.scan[ability][unitTag]=r end
                if unitTag=="reticleover" and self.reticleWanted and self.reticleWanted[ability] then self.reticle[ability]=self.scan[ability][unitTag] end
            end
        end
    end
    if seenProcs then for id in pairs(self.procState) do if not seenProcs[id] then self.procState[id]=nil end end end
    if seenToggles then
        for id,group in pairs(self.toggleWanted) do
            if seenToggles[id] then self.toggleBuffs[id]=true; self.toggleObserved[group]=true
            else self.toggleBuffs[id]=nil end
        end
        for group in pairs(self.toggleObserved) do
            -- Once sampled, native Banner state owns both bars. A stale
            -- player buff snapshot cannot override it after deactivation.
            if group~="banner" or self.bannerNative==nil then self:RefreshToggleGroup(group) end
        end
    end
end

function T:Reconcile()
    local wanted=self.enabled and self.requested or {}
    local changed=false
    for id,ns in pairs(self.watched) do
        if not wanted[id] then
            EVENT_MANAGER:UnregisterForEvent(ns,EVENT_EFFECT_CHANGED)
            self.watched[id]=nil; self.real[id]=nil; self.scan[id]=nil; self.procState[id]=nil
            self.effectSeen[id]=nil; self.phaseSeen[id]=nil; changed=true
        end
    end
    if not EVENT_EFFECT_CHANGED or not REGISTER_FILTER_ABILITY_ID or not REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE or not COMBAT_UNIT_TYPE_PLAYER then return end
    for id in pairs(wanted) do
        if not self.watched[id] then
            local ns="ZeraUIEffect_"..id
            EVENT_MANAGER:RegisterForEvent(ns,EVENT_EFFECT_CHANGED,self.effectCallback)
            EVENT_MANAGER:AddFilterForEvent(ns,EVENT_EFFECT_CHANGED,REGISTER_FILTER_ABILITY_ID,id)
            if id~=52790 then EVENT_MANAGER:AddFilterForEvent(ns,EVENT_EFFECT_CHANGED,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER) end
            self.watched[id]=ns; changed=true
        end
    end
    if changed then self:ScanUnit("player"); self:ScanUnit("reticleover") end
    self:ReconcileSpecialCombat()
end

-- Register combat events only for specific slotted mechanics. Everything
-- else remains on the engine-filtered effect callbacks used by the HUD.
function T:ReconcileSpecialCombat()
    if not EVENT_COMBAT_EVENT or not REGISTER_FILTER_ABILITY_ID then return end
    self.specialCombatListeners=self.specialCombatListeners or {}
    self.specialCombatState=self.specialCombatState or {}
    local wanted=self.enabled and self.specialCombatWanted or {}
    wanted=wanted or {}
    for id in pairs(self.specialCombatListeners) do
        if not wanted[id] then
            EVENT_MANAGER:UnregisterForEvent("ZeraUISpecialCombat_"..id,EVENT_COMBAT_EVENT)
            self.specialCombatListeners[id]=nil
        end
    end
    for id,spec in pairs(wanted) do
        if not self.specialCombatListeners[id] then
            local ns="ZeraUISpecialCombat_"..id
            EVENT_MANAGER:RegisterForEvent(ns,EVENT_COMBAT_EVENT,self.specialCallback)
            EVENT_MANAGER:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_ABILITY_ID,id)
            if spec.shield and REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE then
                EVENT_MANAGER:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER)
            elseif not spec.shield and REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE then
                local source=spec.pet and COMBAT_UNIT_TYPE_PLAYER_PET or not spec.pet and COMBAT_UNIT_TYPE_PLAYER
                if source then EVENT_MANAGER:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE,source) end
            end
            if spec.result and _G[spec.result] and REGISTER_FILTER_COMBAT_RESULT then
                EVENT_MANAGER:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_COMBAT_RESULT,_G[spec.result])
            end
            self.specialCombatListeners[id]=true
        end
    end
end

function T:OnSpecialCombat(_,result,isError,_,_,_,_,sourceType,_,targetType,_,_,_,_,_,_,id)
    local spec=self.enabled and self.specialCombatWanted and self.specialCombatWanted[id]
    if not spec or isError then return end
    local now=GetFrameTimeMilliseconds()
    if spec.passive then
        if sourceType==COMBAT_UNIT_TYPE_PLAYER and result==ACTION_RESULT_POWER_ENERGIZE then
            self.specialCombatState[spec.parent]={finish=now+spec.duration*1000,duration=spec.duration*1000}
        end
        return
    end
    local state=self.specialCombatState[spec.parent]
    if spec.shield then
        if targetType~=COMBAT_UNIT_TYPE_PLAYER then return end
        if result==ACTION_RESULT_EFFECT_FADED then self.specialCombatState[spec.parent]={count=0}; return end
        if result==ACTION_RESULT_EFFECT_GAINED or result==ACTION_RESULT_EFFECT_GAINED_DURATION or (ACTION_RESULT_BEGIN and result==ACTION_RESULT_BEGIN) then
            if state and state.gained and now-state.gained<300 then return end
            local duration=GetAbilityDuration and positive(GetAbilityDuration(spec.parent,nil,"player")) or nil
            self.specialCombatState[spec.parent]={count=spec.shield,gained=now,finish=now+(duration or 30000)}
        elseif ACTION_RESULT_DAMAGE_SHIELDED and result==ACTION_RESULT_DAMAGE_SHIELDED and state then
            state.count=math.max(0,(state.count or 0)-1)
        end
    else
        local source=spec.pet and COMBAT_UNIT_TYPE_PLAYER_PET or not spec.pet and COMBAT_UNIT_TYPE_PLAYER
        if not source or sourceType~=source then return end
        if result==ACTION_RESULT_EFFECT_FADED then self.specialCombatState[spec.parent]={finish=0,duration=0}; return end
        if not result then return end
        if spec.result and result~=_G[spec.result] then return end
        local duration=spec.duration and spec.duration*1000 or GetAbilityDuration and positive(GetAbilityDuration(spec.parent,nil,"player"))
        if duration then self.specialCombatState[spec.parent]={finish=now+duration,duration=duration} end
    end
end

function T:ActivePassiveLines()
    local lines={}
    local manager=SKILLS_DATA_MANAGER
    if self.passivesEnabled and manager and manager.GetActiveClassSkillLine then
        if not manager.IsDataReady or manager:IsDataReady() then
            for i=1,3 do
                local line=manager:GetActiveClassSkillLine(i)
                if line and BUILTIN.ultPassives[line.id] then lines[line.id]=true end
            end
        end
    end
    return lines
end

function T:PassiveText(now)
    if not self.enabled or not self.passivesEnabled then return "" end
    if not self.passiveLines or #self.passiveLines==0 then return "" end
    local labels={}
    for _,line in ipairs(self.passiveLines or {}) do
        local state=self.specialCombatState and self.specialCombatState["ult:"..line]
        if state and state.finish>now then labels[#labels+1]=BUILTIN.ultPassives[line].name.." "..math.ceil((state.finish-now)/1000).."s" end
    end
    return table.concat(labels,"  ·  ")
end

function T:Sync(slots,categories)
    if not self.syncDirty and self.syncedCat1==categories[1] and self.syncedCat2==categories[2]
        and self.syncedTargets==self.targetsEnabled and self.syncedProcs==self.procEnabled and self.syncedNW==self.nwEnabled and self.syncedPassives==self.passivesEnabled
        and self.syncedVampirePassive==self.vampirePassiveEnabled and self.syncedArcanistPassive==self.arcanistPassiveMode then return end
    self.syncDirty=false
    self.syncedCat1,self.syncedCat2=categories[1],categories[2]
    self.syncedTargets,self.syncedProcs=self.targetsEnabled,self.procEnabled
    self.syncedNW=self.nwEnabled
    self.syncedPassives=self.passivesEnabled
    self.syncedVampirePassive,self.syncedArcanistPassive=self.vampirePassiveEnabled,self.arcanistPassiveMode
    local nwWanted,balanceWanted,flameWanted=false,false,false
    local vampireWanted,arcanistWanted=false,false
    local aux,reticleWanted={},{}
    local bindings,wanted,procs,toggles,groups,stacks,targetStacks,devices,specialCombat,targetWanted={},{},{},{},{},{},{},{},{},{}
    local specialParents={}
    local sharedWanted,sharedKeys,chargeWanted,chargeParents,transformed,readyWanted={},{},{},{},{},{}
    local primeWanted,contingencyKey={},nil
    for r=1,2 do
        if categories[r] then for i=1,6 do
            local s=slots[r][i]
            if self.nwEnabled and s and s.nwSlot then nwWanted=true end
            if i<=5 and s and s.abilityKey then
                if self.vampirePassiveEnabled and s.vampirePassiveSlot then vampireWanted=true end
                if s.arcanistPassiveSlot and (self.arcanistPassiveMode==s.arcanistPassiveSlot or self.arcanistPassiveMode=="Both") then arcanistWanted=true end
            end
            if s and s.abilityKey then
                if s.balanceSlot then balanceWanted=true end
                if s.flameSlot then flameWanted=true end
                if self.landslideEnabled and s.landslideSlot then aux[LANDSLIDE]=true end
                if self.externalCountsEnabled and s.externalCountEffect then aux[s.externalCountEffect]=true end
                local p=self:Policy(s)
                if p and p.external then
                    for _,rule in ipairs(s.track or {}) do
                        if rule.mode~="off" and self:ExternalEligible(s,rule) then aux[rule.effect]=true end
                    end
                end
            end
            if s and s.track then
                bindings[s.trackKey]=s.track
                for _,rule in ipairs(s.track) do
                    if rule.mode~="cast" and rule.mode~="off" then wanted[rule.effect]=true end
                    if not rule.shared and rule.mode~="cast" and rule.mode~="off" and self:TimerPolicy(s,rule)=="target" then
                        reticleWanted[rule.effect]=true
                        if rule.followup then reticleWanted[rule.followup]=true end
                    end
                    if rule.shared then sharedWanted[rule.effect]=true; sharedKeys[s.abilityKey]=true end
                    if rule.placement then wanted[rule.placement]=true end
                    if rule.followup then wanted[rule.followup]=true end
                end
            end
            if s and self.targetsEnabled and s.targetEffect then wanted[s.targetEffect]=true; targetWanted[s.targetEffect]=true end
            if s and s.abilityKey then
                for _,effectId in ipairs({s.sharedEffect or false,s.recipientEffect or false}) do
                    if effectId then wanted[effectId]=true; sharedWanted[effectId]=true; sharedKeys[s.abilityKey]=true end
                end
                if self.targetsEnabled and s.recipientAliases then
                    sharedKeys[s.abilityKey]=true
                    for _,effectId in ipairs(s.recipientAliases) do wanted[effectId]=true; sharedWanted[effectId]=true end
                end
                if s.readyEffects and self.procEnabled then for _,id in ipairs(s.readyEffects) do wanted[id]=true; readyWanted[id]=true end end
                if s.chain and s.chain.trigger=="contingency" then
                    contingencyKey=contingencyKey or s.abilityKey
                    for _,id in ipairs(BUILTIN.contingencyProcs) do wanted[id]=true; primeWanted[id]=true end
                end
                local parent=s.chargeId
                if parent then
                    chargeParents[parent]=true; wanted[parent]=true; chargeWanted[parent]=parent
                    local trigger=BUILTIN.trapEffects[parent]
                    if trigger then wanted[trigger]=true; chargeWanted[trigger]=parent end
                    if parent==46331 then wanted[143808]=true; chargeWanted[143808]=parent end
                    if parent==20824 then wanted[262658]=true end
                    if s.abilityId==256798 or s.abilityId==20824 or s.abilityId==262658 then transformed[parent]=true end
                end
            end
            if s and s.stackEffect then wanted[s.stackEffect]=true; stacks[s.stackEffect]=true end
            if s and s.targetStackEffect then wanted[s.targetStackEffect]=true; targetStacks[s.targetStackEffect]=true end
            if s and s.deviceParent then
                wanted[s.deviceParent]=true; devices[s.deviceParent]=s.deviceParent
                for _,id in ipairs(BUILTIN.devices[s.deviceParent]) do wanted[id]=true; devices[id]=s.deviceParent end
            end
            if s and s.shieldCharges then
                local parent=s.shieldCharges; local spec=BUILTIN.shieldCharges[parent]
                specialParents[parent]=true
                for j=2,#spec do specialCombat[spec[j]]={parent=parent,shield=spec[1]} end
            end
            if s and s.combatTimer then
                local parent=s.combatTimer; local spec=BUILTIN.combatTimers[parent]
                specialParents[parent]=true
                specialCombat[spec.event]={parent=parent,result=spec.result,pet=spec.pet,duration=spec.duration}
            end
            if s and self.procEnabled and s.procEffect then wanted[s.procEffect]=true; procs[s.procEffect]=true end
            if s and s.toggleGroup then
                groups[s.toggleGroup]=true
                for _,id in ipairs(TOGGLE_GROUPS[s.toggleGroup]) do wanted[id]=true; toggles[id]=s.toggleGroup end
            end
        end end
    end
    self.passiveLines={}
    for line in pairs(self:ActivePassiveLines()) do
        self.passiveLines[#self.passiveLines+1]=line
        local spec=BUILTIN.ultPassives[line]; local parent="ult:"..line
        specialParents[parent]=true
        for _,id in ipairs(spec.ids) do specialCombat[id]={parent=parent,passive=true,duration=spec.duration,result="ACTION_RESULT_POWER_ENERGIZE"} end
    end
    table.sort(self.passiveLines)
    self.sharedWanted,self.chargeWanted=sharedWanted,chargeWanted
    self.groupBuffWanted=false
    for id in pairs(BUILTIN.groupBuffEffects) do if wanted[id] then self.groupBuffWanted=true; break end end
    if next(sharedWanted) or self.groupOnly or self.groupBuffWanted then
        if not self.groupNames then self:RefreshGroupNames() end
    else self.groupNames=nil; self.playerName=nil; self.groupAliases=nil; self.playerDisplayName=nil; self.groupRosterKnown=false end
    self.readyWanted=readyWanted
    self.primeWanted,self.contingencyKey=primeWanted,contingencyKey
    if self.primed and self.primed.key~=contingencyKey then self.primed=nil end
    for key in pairs(self.chainState) do
        local bound=false
        for r=1,2 do for i=1,6 do local s=slots[r] and slots[r][i]; if s and s.abilityKey==key and s.chain then bound=true end end end
        if not bound then self.chainState[key]=nil end
    end
    if self.readyPermanent then for id in pairs(self.readyPermanent) do if not readyWanted[id] then self.readyPermanent[id]=nil end end end
    for key in pairs(self.sharedRecords) do if not sharedKeys[key] then self.sharedRecords[key]=nil end end
    for id,cast in pairs(self.sharedCast) do if not sharedKeys[cast.key] then self.sharedCast[id]=nil end end
    for parent in pairs(self.chargeState) do if not chargeParents[parent] then self.chargeState[parent]=nil end end
    for _,parent in ipairs({256798,20824}) do
        if transformed[parent] and not (self.transformed and self.transformed[parent]) then
            local now=GetFrameTimeMilliseconds()
            if parent~=20824 or not self.chargeState[parent] or not self.chargeState[parent].finish or self.chargeState[parent].finish<=now then
                self.chargeState[parent]={count=5,finish=parent==20824 and now+20000 or nil}
            end
            if parent==20824 and self.flameWanted and self.transformed then self:InferFlameActivation(GetFrameTimeMilliseconds()) end
        elseif not transformed[parent] and self.transformed and self.transformed[parent] then self.chargeState[parent]={count=0} end
    end
    self.transformed=transformed
    self.bindings,self.requested,self.procWanted=bindings,wanted,procs
    local reticleChanged=false
    for id in pairs(self.reticleWanted or {}) do if not reticleWanted[id] then self.reticle[id]=nil; reticleChanged=true end end
    for id in pairs(reticleWanted) do if not (self.reticleWanted and self.reticleWanted[id]) then reticleChanged=true end end
    self.reticleWanted=reticleWanted
    for id in pairs(self.stackWanted) do if not stacks[id] then self.stackSeen[id]=nil; self.permanentStacks[id]=nil; self.snapshotStacks[id]=nil; self.stackZeroUntil[id]=nil end end
    self.stackWanted=stacks
    self.targetStackWanted=targetStacks
    self.targetWanted=targetWanted
    self.deviceWanted=devices
    self.specialCombatWanted=specialCombat
    if self.specialCombatState then for parent in pairs(self.specialCombatState) do if not specialParents[parent] then self.specialCombatState[parent]=nil end end end
    if self.deviceState then for parent in pairs(self.deviceState) do if not devices[parent] then self.deviceState[parent]=nil end end end
    self.toggleWanted=toggles
    for id in pairs(self.toggleBuffs) do if not toggles[id] then self.toggleBuffs[id]=nil end end
    for group in pairs(self.toggleObserved) do if not groups[group] then self.toggleObserved[group]=nil; self.toggleState[group]=nil end end
    for group in pairs(self.toggleRetry) do if not groups[group] then self.toggleRetry[group]=nil end end
    if not groups.banner then self.bannerNative=nil; self.bannerGrace=nil; self.bannerOffConfirmed=nil end
    for id in pairs(self.procState) do if not procs[id] then self.procState[id]=nil end end
    for key in pairs(self.fallback) do if not bindings[key] then self.fallback[key]=nil end end
    self:Reconcile()
    if reticleChanged then self:ScanUnit("reticleover") end
    local passiveWanted={}
    if vampireWanted then for id in pairs(PASSIVE_VAMPIRE) do passiveWanted[id]=true; aux[id]=true end end
    if arcanistWanted then for id in pairs(PASSIVE_ARCANIST) do passiveWanted[id]=true; aux[id]=true end end
    self.passiveWanted=passiveWanted
    self.auxWanted=aux; self:ReconcileAux()
    self.nwWanted=nwWanted; self:ReconcileNothingWasted()
    self.balanceWanted,self.flameWanted=balanceWanted,flameWanted; self:ReconcileWhip()
end

function T:SetEnabled(enabled)
    if self.enabled==enabled then return end
    self.enabled=enabled
    self.syncDirty=true
    if not enabled then self.sharedRecords={}; self.sharedCast={}; self.chargeState={}; self.transformed=nil; self.readyPermanent={}; self.chainState={}; self.primed=nil end
    if not enabled then self.fallback={}; self.toggleBuffs={}; self.toggleObserved={}; self.toggleState={}; self.toggleRetry={}; self.bannerNative=nil; self.bannerGrace=nil; self.bannerOffConfirmed=nil; self.stackSeen={}; self.permanentStacks={}; self.snapshotStacks={}; self.stackZeroUntil={}; self.deviceState={}; self.specialCombatState={}; self.reticleStacks={}; self.reticleStackRecovery=nil end
    self:Reconcile()
    self:ReconcileAux()
    self:ReconcileNothingWasted()
    self:ReconcileWhip()
end

function T:ResetRuntime()
    self.real={}; self.scan={}; self.fallback={}; self.procState={}
    self.toggleBuffs={}; self.toggleObserved={}; self.toggleState={}; self.toggleRetry={}; self.stackSeen={}; self.permanentStacks={}; self.snapshotStacks={}; self.stackZeroUntil={}
    self.effectSeen={}; self.phaseSeen={}; self.recoveryAt=nil
    self.bannerNative=nil; self.bannerGrace=nil; self.bannerOffConfirmed=nil
    self.reticleStacks={}; self.reticleStackRecovery=nil
    self.deviceState={}
    self.specialCombatState={}
    self.sharedRecords={}; self.sharedCast={}; self.chargeState={}; self.transformed=nil; self.readyPermanent={}; self.syncDirty=true
    self.chainState={}; self.primed=nil; self.retDirty=true
    -- Death, zoning or an armory swap: no enemy's timer survives it.
    self.lastTarget={}; self.retMine=nil; self.retHostile=false
    self.toggleGame={}; self.procGame={}
    self.groupNames=nil; self.playerName=nil; self.groupAliases=nil; self.playerDisplayName=nil
    self:ClearNothingWasted()
    self.external={}; self.landslide=nil; self.reticle={}
    self.passiveEffects={}
    self.offBalance=nil; self.offBalanceEvent=nil; self.nextBalanceScan=nil; self.offBalanceIdCache=nil; self.flameBuff=nil; self.flameEstimate=nil; self.flameSeen=nil
end

-- Bound retained target data even for effects observed but not currently
-- displayed. No full buff scan or per-tick allocation in the hot path.
function T:Prune(now)
    if self.nextPrune and now<self.nextPrune then return end
    self.nextPrune=now+1000
    for _,collection in ipairs({self.real,self.scan,self.fallback}) do
        for id,bucket in pairs(collection) do
            for key,r in pairs(bucket) do if r.finish<=now then bucket[key]=nil end end
            if not next(bucket) then collection[id]=nil end
        end
    end
    for _,byEffect in pairs(self.sharedRecords) do
        for id,bucket in pairs(byEffect) do
            for key,r in pairs(bucket) do if r.finish<=now then bucket[key]=nil end end
            -- Keep the empty container until unbinding: after an observed
            -- fade, a stale native timer must not resurrect the effect.
        end
    end
    for id,cast in pairs(self.sharedCast) do if now>cast.untilTime then self.sharedCast[id]=nil end end
    for _,bucket in pairs(self.external) do for k,r in pairs(bucket) do if r.finish<=now then bucket[k]=nil end end end
    if self.landslide and self.landslide.finish<=now then self.landslide=nil end
end

-- Recover once after a confirmed toggle cast if the buff event was missed.
-- No additional recurring scan or update registration.
function T:UpdateToggleRecovery(now)
    local scan=false
    for group,at in pairs(self.toggleRetry) do
        if now>=at then self.toggleRetry[group]=nil; scan=true end
    end
    local recover=self.recoveryAt and now>=self.recoveryAt
    if recover then self.recoveryAt=nil; self:ScanUnit("reticleover") end
    local nwRecover=self.nwRecoverAt and now>=self.nwRecoverAt
    if nwRecover then self.nwRecoverAt=nil end
    if scan or recover or nwRecover then self:ScanUnit("player") end
    if self.reticleStackRecovery and now>=self.reticleStackRecovery then self.reticleStackRecovery=nil; self:ScanUnit("reticleover") end
end

function T:OnCast(slot,now)
    if self.enabled and slot.toggleGroup then self.toggleRetry[slot.toggleGroup]=now+300 end
    if self.enabled and slot.toggleGroup=="banner" then self.bannerOffConfirmed=nil end
    if self.enabled then
        self.sharedCast={}
        for _,id in ipairs({slot.sharedEffect or false,slot.recipientEffect or false}) do
            if id then self.sharedCast[id]={key=slot.abilityKey,untilTime=now+1200,recipient=slot.recipientEffect==id} end
        end
        if self.targetsEnabled and slot.recipientAliases then
            for _,id in ipairs(slot.recipientAliases) do self.sharedCast[id]={key=slot.abilityKey,untilTime=now+1200,recipient=true} end
        end
        for _,rule in ipairs(slot.track or {}) do
            if rule.shared and not self.sharedCast[rule.effect] then self.sharedCast[rule.effect]={key=slot.abilityKey,untilTime=now+1200} end
        end
        local parent=slot.chargeId
        if parent then
            local state=self.chargeState[parent]
            if BUILTIN.trapEffects[parent] then self.chargeState[parent]={count=1,untilTime=now+30000}
            elseif parent==46331 then self.chargeState[parent]=nil -- actual API count, not a hard-coded three
            elseif state and (slot.abilityId==256798 or slot.abilityId==20824 or slot.abilityId==262658) then state.count=math.max(0,state.count-1) end
        end
    end
    local chain=self.enabled and slot.chain
    if chain and chain.trigger=="cast" then self:StartChain(slot.abilityKey,chain,now)
    elseif chain and chain.trigger=="contingency" then
        -- Ulfsild itself costs resources: recasting it while a rune is
        -- primed sets that rune off (its phases start) and places a new one.
        local old=self.primed
        local consumed=old and old.key==slot.abilityKey and now-old.castAt>100 and now<=old.untilTime
        if consumed then self:TriggerPrimed(now) end
        -- The replaced rune's fade arrives late; it must not end the new one.
        self.primed={key=slot.abilityKey,castAt=now,untilTime=now+(chain.rune or 22000),replacedEnd=consumed and old.gameEnd or nil}
    end
    local entries,key=slot.track,slot.trackKey
    if not self.enabled or not entries then return end
    local bucket
    local scan=false
    for index,rule in ipairs(entries) do
        local duration=rule.duration*1000
        if rule.castDurationAPI and GetAbilityDuration then duration=positive(GetAbilityDuration(slot.abilityId,nil,"player")) or 0 end
        if rule.mode~="effect" and rule.mode~="off" and duration>0 then
            if not bucket then bucket={}; self.fallback[key]=bucket end
            bucket[fallbackKey(rule,index)]={finish=now+duration,duration=duration,stacks=0}
        end
        if rule.placement then
            self.phaseSeen[rule.effect]=nil
            self.real[rule.placement]=nil; self.scan[rule.placement]=nil
        end
        if rule.mode~="cast" and rule.mode~="off" and (not rule.nativeFallback or not self.effectSeen[rule.effect]) then scan=true end
    end
    -- A brief reticle snapshot can recover real effects missed by the event API.
    -- No continuous combat-log scan is performed.
    if scan and not self.recoveryAt then self.recoveryAt=now+250 end
end

local function longest(bucket,now,best,soonest,targetsOnly)
    if bucket then
        for k,r in pairs(bucket) do
            if r.finish<=now then bucket[k]=nil
            elseif (not targetsOnly or r.isTarget) and (not best or (soonest and r.finish<best.finish) or (not soonest and r.finish>best.finish)) then best=r end
        end
    end
    return best
end
function T:Get(slot,now,index)
    if slot.chain then
        if (index or 1)<=2 then return self:ChainGet(slot,now,index or 1) end
        return nil
    end
    if slot.combatTimer and (not index or index==1) and not slot.track then
        local state=self.specialCombatState and self.specialCombatState[slot.combatTimer]
        if state and state.finish then return math.max(0,state.finish-now),state.duration,0,false end
    end
    if slot.deviceParent and (not index or index==1) then
        local count,left,duration=self:DeviceState(slot,now)
        if count~=nil then return left,duration,count,false end
    end
    local rule,key=slot.track and slot.track[index or 1],slot.trackKey
    if not rule or rule.mode=="off" then return nil end
    local policy=self:Policy(slot)
    local soonest=self:Soonest(slot,rule)
    local best
    if rule.shared then
        local byEffect=self.sharedRecords[slot.abilityKey]
        local bucket=byEffect and byEffect[rule.effect]
        if not bucket then return nil end
        best=longest(bucket,now,nil,soonest,true) or longest(bucket,now,nil,soonest)
        if best then return best.finish-now,best.duration,0,false end
        return 0,0,0,false
    end
    if rule.mode~="cast" then
        -- Explicit target mode never borrows another enemy's timer or uses
        -- a native/estimated countdown when the reticle has no matching effect.
        if self:TimerPolicy(slot,rule)=="target" then
            best=self.reticle[rule.effect]
            local follow=rule.followup and self.reticle[rule.followup]
            if follow and follow.finish>now and (not best or best.finish<follow.finish) then best=follow end
            if best and best.finish>now then return best.finish-now,best.duration,best.stacks,false end
            return 0,0,0,false
        end
        best=longest(self.real[rule.effect],now,nil,soonest,true)
        if not best then
            best=longest(self.real[rule.effect],now,best,soonest)
            -- A scan can be stale relative to the actual per-target records.
            if not best then best=longest(self.scan[rule.effect],now,best,soonest) end
        end
        if rule.followup then
            best=longest(self.real[rule.followup],now,best,soonest)
            best=longest(self.scan[rule.followup],now,best,soonest)
        end
        if not best and policy and policy.external and self:ExternalEligible(slot,rule) then
            best=longest(self.external[rule.effect],now,nil,soonest)
        end
    end
    local bucket=self.fallback[key]
    local fk=fallbackKey(rule,index or 1)
    if best then
        if rule.mode=="auto" and bucket then bucket[fk]=nil end
        return best.finish-now,best.duration,best.stacks,false
    end
    if rule.placement and not self.phaseSeen[rule.effect] then
        best=longest(self.real[rule.placement],now,nil)
        best=longest(self.scan[rule.placement],now,best)
        if best then return best.finish-now,best.duration,best.stacks,false end
        -- The engine can report the placed trap before the DOT is applied.
        if rule.nativeFallback then return nil end
    end
    local estimated=rule.mode~="effect" and bucket and bucket[fk]
    if estimated and estimated.finish>now then return estimated.finish-now,estimated.duration,0,rule.mode~="cast" end
    if bucket then bucket[fk]=nil end
    if rule.nativeFallback and not self.effectSeen[rule.effect] then return nil end
    return 0,0,0,false
end

local function positiveStackRecord(bucket,now)
    local best
    if bucket then for k,r in pairs(bucket) do
        if r.finish<=now then bucket[k]=nil
        elseif r.stacks>0 and (not best or r.finish>best.finish) then best=r end
    end end
    return best and best.stacks
end
function T:GetCharge(slot,now,native)
    if slot.chargeId then
        local id=slot.chargeId
        local state=self.chargeState[id]
        if state then
            if state.finish and now>=state.finish then state.count=0; state.native=false end
            if state.untilTime and now>=state.untilTime then state.count=0 end
            if id==46331 and state.native and native and native<state.count then
                state.count=native; state.hit=now
            end
            if BUILTIN.trapEffects[id] then
                local active=self.real[id]; local best=longest(active,now,nil)
                if state.count>0 and not state.untilTime and not best then state.count=0 end
            end
            return state.count
        end
        if id==46331 and native and native>0 then
            self.chargeState[id]={count=native,native=true,finish=slot.nativeTimer and slot.nativeTimer.finish>now and slot.nativeTimer.finish or nil}
            return native
        end
        return 0
    end
    if slot.shieldCharges then
        local state=self.specialCombatState and self.specialCombatState[slot.shieldCharges]
        if state then return state.finish and state.finish>now and state.count or 0 end
        return nil
    end
    if slot.deviceParent then return self:DeviceState(slot,now) or 0 end
    if slot.targetStackEffect then return self.reticleStacks and self.reticleStacks[slot.targetStackEffect] or 0 end
    if slot.phaseStack then
        local nextId=BUILTIN.nextPhase[slot.phaseStack]
        local best=positiveStackRecord(self.real[nextId],now) or positiveStackRecord(self.real[slot.phaseStack],now)
        return best or 0
    end
end
function T:GetStack(slot,now)
    local id=slot.stackEffect
    if not id then return nil end
    local observed=self.permanentStacks[id] or positiveStackRecord(self.real[id],now)
    if observed then return observed end
    if self.stackZeroUntil[id] and now<self.stackZeroUntil[id] then return 0 end
    return self.snapshotStacks[id] or positiveStackRecord(self.scan[id],now)
end
