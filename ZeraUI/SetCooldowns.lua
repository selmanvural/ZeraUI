-- Independent set-proc HUD. Only equipped sets register ability-filtered events.
local C={}
C.__index=C
ZeraUISetCooldowns=C
local PREFIX="ZeraUISetCooldown"
local catalog=ZeraUISetCatalog
local BODY={"HEAD","CHEST","SHOULDERS","HAND","WAIST","LEGS","FEET","NECK","RING1","RING2"}
local FRONT={"MAIN_HAND","OFF_HAND"}
local BACK={"BACKUP_MAIN","BACKUP_OFF"}
local function clock()
    return GetGameTimeMilliseconds and GetGameTimeMilliseconds() or GetFrameTimeMilliseconds()
end
local function normalized(name)
    return (name or ""):gsub("%^.*$",""):lower():gsub("^perfected%s+",""):gsub("^perfect%s+","")
end
local function rowFor(id,name)
    local key=normalized(name)
    local rule=catalog.byName[key]
    if rule then return rule end
    rule=catalog.byId[id]
    return type(rule)=="string" and catalog.byName[rule] or rule
end
local rawNames={
    [89]="Sentry",[231]="Lunar Bastion",[343]="Caluurion's Legacy",[347]="Plague Slinger",[354]="Mad Tinkerer",
    [471]="Hiti's Hearth",[488]="Venomous Smite",[603]="Scorion's Feast",[606]="Thunder Caller",[609]="Magma Incarnate",
    [614]="Hexos' Ward",[619]="Maligalig's Maelstrom",[660]="Deeproot Zeal",[661]="Stone's Accord",
    [662]="Rage of the Ursauk",[663]="Pangrit Denmother",[664]="Grave Inevitability",[665]="Phylactery's Grasp",
}
local function preferenceKey(id,name)
    local key=normalized(name)
    if catalog.byName[key] or catalog.pending[key] then return key end
    local row=catalog.byId[id]
    if type(row)=="string" then return row end
    local alias=rawNames[id] and normalized(rawNames[id])
    if alias and catalog.byName[alias] then return alias end
    return "id:"..tostring(id)
end
function C:CatalogChoices()
    local names={}
    for name in pairs(catalog.byName) do names[name]=name:gsub("^%l",string.upper):gsub(" %l",string.upper) end
    for name in pairs(catalog.pending) do names[name]=name:gsub("^%l",string.upper):gsub(" %l",string.upper) end
    for id,row in pairs(catalog.byId) do
        if type(row)=="table" then
            local key=preferenceKey(id,rawNames[id])
            if not names[key] then names[key]=rawNames[id] or ("Set ID "..id) end
        end
    end
    if C.ScanGear then
        local _,gear=C.ScanGear()
        for id,g in pairs(gear) do if rowFor(id,g.name) then names[preferenceKey(id,g.name)]=g.name:gsub("%^.*$","") end end
    end
    local choices,keys={},{}
    for key,name in pairs(names) do choices[#choices+1]=name; keys[name]=key end
    table.sort(choices)
    return choices,keys
end
function C:PreferenceKey(id,name) return preferenceKey(id,name) end
-- Format the actual remaining time, without capping it to the duration.
local function fmt(ms,decimal)
    if ms<=0 then return "" end
    if ms<(decimal or 3)*1000 then return string.format("%.1f",ms/1000) end
    -- Match the main HUD's ten-nanosecond display-boundary tolerance.
    local rounded=ms>0.00001 and ms-0.00001 or ms
    return tostring(math.ceil(rounded/1000))
end
local function scanGear()
    local gear={}
    if not (GetItemLink and GetItemLinkSetInfo and BAG_WORN) then return {},gear end
    local function count(slots,bar)
        for _,name in ipairs(slots) do
            local slot=_G["EQUIP_SLOT_"..name]
            local link=slot and GetItemLink(BAG_WORN,slot)
            if link and link~="" then
                local has,setName,_,_,required,id=GetItemLinkSetInfo(link,false)
                id=tonumber(id); required=tonumber(required)
                if has and id and id>0 and required and required>0 then
                    local g=gear[id]
                    if not g then
                        g={id=id,name=setName,required=required,body=0,front=0,back=0,link=link}
                        gear[id]=g
                    end
                    local equip=GetItemEquipType and GetItemEquipType(BAG_WORN,slot) or GetItemLinkEquipType and GetItemLinkEquipType(link)
                    g[bar]=g[bar]+((EQUIP_TYPE_TWO_HAND and equip==EQUIP_TYPE_TWO_HAND) and 2 or 1)
                end
            end
        end
    end
    count(BODY,"body"); count(FRONT,"front"); count(BACK,"back")
    -- Normal and perfected versions share their five-piece bonus. Only
    -- merge when both resolve to the very same catalog rule.
    local grouped={}
    for id,g in pairs(gear) do
        local rule=rowFor(id,g.name)
        if rule then
            local prior=grouped[rule]
            if prior and prior.required==g.required then
                prior.body=prior.body+g.body; prior.front=prior.front+g.front; prior.back=prior.back+g.back
                if id<prior.id then prior.id=id; prior.name=g.name; prior.link=g.link end
            else
                grouped[rule]={id=g.id,name=g.name,required=g.required,body=g.body,front=g.front,back=g.back,link=g.link,rule=rule}
            end
        end
    end
    for rule,g in pairs(grouped) do
        g.front=g.body+g.front>=g.required
        g.back=g.body+g.back>=g.required
        if not (g.front or g.back) then grouped[rule]=nil end
    end
    return grouped,gear
end
C.ScanGear=scanGear
local function reset(s)
    s.activeEnd=0; s.cdEnd=0; s.stacks=0; s.activeLength=0; s.cdLength=0
    s.unit=nil; s.effectStart=nil; s.lastProc=nil; s.realTimer=nil; s.markTarget=nil; s.markStart=nil; s.consumePending=nil; s.toggleTarget=nil; s.triggerEnd=nil; s.triggerLength=nil
    s.value=nil; s.resourcePercent=nil; s.progress=nil; s.valueReady=nil; s.toggle=nil; s.targets=nil; s.preview=nil; s.specialAt=nil
    s.zenApplied=nil; s.zenDots=nil; s.zenTag=nil; s.zenEnd=nil; s.zenCountVisible=nil
    s.ghostEnd=0; s.ghostLength=0; s.procCount=0; s.targetCDs=nil; s.phase=nil
end
local function powerKind(name)
    return _G["COMBAT_MECHANIC_FLAGS_"..name] or _G["POWERTYPE_"..name]
end
local function available(s,bar)
    return bar==HOTBAR_CATEGORY_BACKUP and s.back or bar~=HOTBAR_CATEGORY_BACKUP and s.front
end
-- Match EPT's target selection: a sole boss can be tracked independently of
-- the crosshair. With zero or several bosses, use the current reticle.
local function zenTarget(cfg)
    if cfg.setCooldownZenBoss and GetUnitName then
        local bosses,last=0,nil
        for i=1,(MAX_BOSSES or 6) do
            local tag="boss"..i
            local name=GetUnitName(tag)
            if name and name~="" then bosses=bosses+1; last=tag end
        end
        if bosses==1 then return last end
    end
    return "reticleover"
end
-- Cooldowns 2.5.2 counts every player-owned damage-type effect; EPT additionally
-- requires a duration >1s. Neither API classification proves a true DoT.
local function zenDot(start,finish,abilityType,mine,method)
    if not (mine and ABILITY_TYPE_DAMAGE and abilityType==ABILITY_TYPE_DAMAGE) then return false end
    if method~="ExoY" then return true end
    return type(start)=="number" and type(finish)=="number" and finish-start>1
end
-- Resource calculations are event-driven. Never read power from the HUD tick.
function C:ComputeValue(s)
    local r=s.rule
    if r.modifier then s.value="+40%"; s.progress=1; s.valueReady=true; return end
    if not r.power then return end
    local data=self.power or {}
    local p=data[r.power]
    if r.power=="HIGHEST" then
        local mag,stam=data.MAGICKA,data.STAMINA
        if mag and stam then p=stam.max>mag.max and stam or mag end
    end
    if not p then return end
    if r.perUltimate then
        local modifier=self.states[catalog.byName["jorvuld's guidance"]]
        local bar=GetActiveHotbarCategory and GetActiveHotbarCategory()
        local seconds=p.value/r.perUltimate*(modifier and available(modifier,bar) and 1.4 or 1)
        s.value=string.format("%.1fs",seconds); s.progress=math.min(1,math.max(0,p.value/500)); s.valueReady=p.value>=500
    elseif p.max>0 then
        local ratio=math.max(0,math.min(1,p.value/p.max))
        if r.resourceSide then s.resourcePercent=string.format("%d%%",math.floor(100*ratio+.5)) end
        if r.maxBonus then
            local f=math.min(1,(1-ratio)/(1-r.cap))
            s.progress=f; s.valueReady=f>=.9999
            s.pillFrac=f
            s.value=r.percent and string.format("%.1f%%",r.maxBonus*f) or tostring(math.floor(r.maxBonus*f+.5))
        elseif r.threshold then
            s.progress=ratio; s.value=string.format("%d%%",math.floor(100*ratio+.5))
            s.valueReady=r.above and ratio>=r.threshold or not r.above and ratio<r.threshold
            -- Label fill: how close the resource is to the side that procs.
            s.pillFrac=r.above and math.min(1,ratio/r.threshold) or math.min(1,(1-ratio)/(1-r.threshold))
        end
    end
end
function C:OnPower(kind,value,maxValue,effectiveMax)
    if not self.enabled or not self.hasPower or type(value)~="number" then return end
    self.power=self.power or {}
    for _,key in ipairs({"STAMINA","MAGICKA","ULTIMATE"}) do
        if kind==powerKind(key) and kind~=nil and self.wantedPower[key] then
            -- Same reachable maximum as the attribute bars (see AttributeBars.lua).
            local max=ZeraUIReachableMax and ZeraUIReachableMax(tonumber(maxValue),effectiveMax) or
                (type(effectiveMax)=="number" and effectiveMax>0 and effectiveMax or tonumber(maxValue)) or 0
            self.power[key]={value=value,max=max}
            for _,s in pairs(self.states) do if s.rule.power==key or s.rule.power=="HIGHEST" then self:ComputeValue(s) end end
            self:PaintNow(); return
        end
    end
end
function C:RefreshPower()
    self.hasPower=false
    local wanted={}
    for _,s in pairs(self.states) do
        local r=s.rule
        if r.modifier then self:ComputeValue(s) end
        if r.power then
            self.hasPower=true
            if r.power=="HIGHEST" then wanted.MAGICKA=true; wanted.STAMINA=true else wanted[r.power]=true end
        end
    end
    self.wantedPower=wanted
    if not self.hasPower or not GetUnitPower then return end
    for key in pairs(wanted) do
        local kind=powerKind(key)
        if kind then local v,m,e=GetUnitPower("player",kind); self:OnPower(kind,v,m,e) end
    end
end
local function iconFor(s)
    local icon=s.rule.icon or (s.rule.ids[1] and GetAbilityIcon and GetAbilityIcon(s.rule.ids[1]))
    if not icon or icon=="" then icon=GetItemLinkIcon and s.link and GetItemLinkIcon(s.link) or "/esoui/art/icons/icon_missing.dds" end
    return icon
end
function C.New(owner,ui)
    local learned=owner.settings.setCooldownLearned
    if type(learned)=="table" then
        for name,id in pairs(learned) do
            if catalog.pending[name] and type(id)=="number" and id>0 and id==math.floor(id) then
                local rule={ids={id}}
                for k,v in pairs(catalog.pending[name]) do rule[k]=v end
                catalog.byName[name]=rule
            end
        end
    end
    return setmetatable({owner=owner,ui=ui,states={},order={},pool={},visible=false,pills={},pillCount=0},C)
end
local PROBE=PREFIX.."Probe"
function C:StopProbe(cancel)
    local p=self.probe
    if not p then return end
    self.probe=nil
    EVENT_MANAGER:UnregisterForEvent(PROBE.."Effect",EVENT_EFFECT_CHANGED)
    EVENT_MANAGER:UnregisterForEvent(PROBE.."Damage",EVENT_COMBAT_EVENT)
    EVENT_MANAGER:UnregisterForUpdate(PROBE)
    if cancel then return end
    local learned=self.owner.settings.setCooldownLearned
    if type(learned)~="table" then learned={}; self.owner.settings.setCooldownLearned=learned end
    for name,id in pairs(p.found) do
        if not catalog.byName[name] then
            local rule={ids={id}}
            for k,v in pairs(catalog.pending[name]) do rule[k]=v end
            catalog.byName[name]=rule; learned[name]=id
            d(string.format("Zera UI set learned: %s [%d]",name,id))
        end
    end
    self:Refresh(true)
    local missing=false
    for name in pairs(p.wanted) do
        if not catalog.byName[name] then d("Zera UI set probe: not identified: "..name); missing=true end
    end
    if missing then
        for _,row in ipairs(p.rows) do
            d(string.format("Zera UI probe: %s [%d] %s",row.name,row.id,row.what))
        end
    end
    self:Report()
end
function C:StartProbe()
    self:StopProbe(true)
    if not self.enabled then d("Zera UI set probe: /zera sets on first"); return end
    local _,gear=scanGear()
    local wanted={}
    for _,g in pairs(gear) do
        local name=normalized(g.name)
        if catalog.pending[name] and not rowFor(g.id,g.name) and (g.body+g.front>=g.required or g.body+g.back>=g.required) then wanted[name]=true end
    end
    if not next(wanted) then d("Zera UI set probe: no equipped sets awaiting identification"); return end
    if not (EVENT_EFFECT_CHANGED and EVENT_COMBAT_EVENT and REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE and COMBAT_UNIT_TYPE_PLAYER) then return end
    local p={wanted=wanted,found={},rows={},seen={},deadline=clock()+30000}
    self.probe=p
    local function record(id,name,what,kind)
        if self.probe~=p or type(id)~="number" or id<=0 then return end
        if not name or name=="" then name=GetAbilityName and GetAbilityName(id) or "" end
        local key=normalized(name)
        local rule=catalog.pending[key]
        if wanted[key] and rule and (rule.effect and kind=="effect" or not rule.effect and kind=="damage") and not p.found[key] then
            p.found[key]=id
        end
        if not p.seen[id] and #p.rows<24 then
            p.seen[id]=true; p.rows[#p.rows+1]={name=name,id=id,what=what}
        end
    end
    EVENT_MANAGER:RegisterForEvent(PROBE.."Effect",EVENT_EFFECT_CHANGED,function(_,change,_,name,tag,start,finish,_,_,_,_,_,_,_,_,id,source)
        if source==COMBAT_UNIT_TYPE_PLAYER and tag=="player" and (change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED) and finish and start and finish>start then
            record(id,name,string.format("buff %.1fs",finish-start),"effect")
        end
    end)
    EVENT_MANAGER:AddFilterForEvent(PROBE.."Effect",EVENT_EFFECT_CHANGED,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER)
    EVENT_MANAGER:RegisterForEvent(PROBE.."Damage",EVENT_COMBAT_EVENT,function(_,result,_,name,_,_,_,source,_,_,_,_,_,_,_,_,id)
        if source==COMBAT_UNIT_TYPE_PLAYER and (result==ACTION_RESULT_DAMAGE or result==ACTION_RESULT_CRITICAL_DAMAGE or result==ACTION_RESULT_BLOCKED_DAMAGE) then record(id,name,"damage","damage") end
    end)
    EVENT_MANAGER:AddFilterForEvent(PROBE.."Damage",EVENT_COMBAT_EVENT,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER)
    EVENT_MANAGER:RegisterForUpdate(PROBE,250,function()
        local done=true
        for name in pairs(wanted) do if not p.found[name] then done=false; break end end
        if done or clock()>=p.deadline then self:StopProbe() end
    end)
    d("Zera UI set probe: 30 seconds. Proc your equipped unknown sets on a dummy. /zera sets probe stop to finish early.")
end
function C:Unwatch(s)
    for _,r in ipairs(s.events or {}) do EVENT_MANAGER:UnregisterForEvent(r[1],r[2]) end
    s.events={}
end
function C:Watch(s)
    local rule=s.rule
    s.events={}
    local function event(ability,kind,eventCode,fn,unitFilter)
        if not (eventCode and REGISTER_FILTER_ABILITY_ID and unitFilter and COMBAT_UNIT_TYPE_PLAYER) then return end
        local name=PREFIX..s.id.."_"..kind.."_"..ability
        EVENT_MANAGER:RegisterForEvent(name,eventCode,fn)
        EVENT_MANAGER:AddFilterForEvent(name,eventCode,REGISTER_FILTER_ABILITY_ID,ability,unitFilter,COMBAT_UNIT_TYPE_PLAYER)
        s.events[#s.events+1]={name,eventCode}
    end
    for _,ability in ipairs(rule.ids) do
        if rule.mark then
            -- Listen to the target debuff, not the related player buff (which can
            -- be reported separately). Both combat and reticle events can arrive.
            if ability==252048 then
                event(ability,"mark",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,source,_,target,_,_,_,_,_,targetId,id)
                    if id~=ability or source~=COMBAT_UNIT_TYPE_PLAYER or target==COMBAT_UNIT_TYPE_PLAYER then return end
                    if result==ACTION_RESULT_EFFECT_GAINED or result==ACTION_RESULT_EFFECT_GAINED_DURATION then
                        self:Mark(s,targetId)
                    elseif result==ACTION_RESULT_EFFECT_FADED and targetId and s.markTarget==targetId then
                        s.activeEnd=0; s.markTarget=nil; self:PaintNow()
                    end
                end,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
                event(ability,"markEffect",EVENT_EFFECT_CHANGED,function(_,change,_,_,tag,beginTime,endTime,_,_,_,_,_,_,_,unit,id,source)
                    if id~=ability or source~=COMBAT_UNIT_TYPE_PLAYER or tag=="player" then return end
                    if change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then self:Mark(s,unit,beginTime,endTime)
                    end -- Combat fade/death is authoritative; reticle fades can be visibility changes.
                end,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
            end
        elseif rule.toggle then
            event(ability,"toggle",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,source,_,target,_,_,_,_,_,targetId,id)
                if id~=ability then return end
                if rule.toggle=="self" and target~=COMBAT_UNIT_TYPE_PLAYER or rule.toggle=="target" and source~=COMBAT_UNIT_TYPE_PLAYER then return end
                if result==ACTION_RESULT_EFFECT_GAINED then s.toggle=true; s.toggleTarget=targetId
                elseif result==ACTION_RESULT_EFFECT_FADED and (rule.toggle=="self" or s.toggleTarget==targetId) then s.toggle=false; s.toggleTarget=nil; s.targets=nil; s.stacks=0
                else return end
                self:PaintNow()
            end,rule.toggle=="self" and REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE or REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
        elseif rule.effect then
            event(ability,"effect",EVENT_EFFECT_CHANGED,function(_,change,_,_,tag,beginTime,endTime,stacks,_,_,_,_,_,_,unit,id,source)
                if id==ability and source==COMBAT_UNIT_TYPE_PLAYER then
                    self:Effect(s,change,tag,beginTime,endTime,stacks,unit)
                end
            end,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
        elseif rule.results then
            event(ability,"proc",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,source,_,target,_,_,_,_,_,targetId,id)
                if id~=ability or (rule.targetTracking and target~=COMBAT_UNIT_TYPE_PLAYER) or (not rule.targetTracking and source~=COMBAT_UNIT_TYPE_PLAYER) then return end
                for _,resultName in ipairs(rule.results or {}) do
                    if _G[resultName] and result==_G[resultName] then self:Proc(s,ability,targetId); return end
                end
            end,rule.targetTracking and REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE or REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
        end
    end
    if rule.ghost then
        local ability=rule.ghost
        event(ability,"ghost",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,source,_,_,hit,_,_,_,_,_,id)
            if id==ability and source==COMBAT_UNIT_TYPE_PLAYER and result==ACTION_RESULT_EFFECT_GAINED_DURATION then
                s.ghostLength=type(hit)=="number" and hit>0 and hit or 6600
                s.ghostEnd=clock()+s.ghostLength; self:PaintNow()
            end
        end,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
    end
    for _,ability in ipairs(rule.recipients or {}) do
        event(ability,"aura",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,source,_,target,_,_,_,_,_,targetId,id)
            if id~=ability or source~=COMBAT_UNIT_TYPE_PLAYER or target==COMBAT_UNIT_TYPE_PLAYER or not targetId then return end
            if result~=ACTION_RESULT_EFFECT_GAINED and result~=ACTION_RESULT_EFFECT_FADED then return end
            s.targets=s.targets or {}; s.targets[targetId]=result==ACTION_RESULT_EFFECT_GAINED and clock()+2200 or nil
            if result==ACTION_RESULT_EFFECT_GAINED then s.toggle=true end
            local count=0; for _ in pairs(s.targets) do count=count+1 end; s.stacks=count; self:PaintNow()
        end,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
    end
    if rule.opportunist then
        for _,ability in ipairs({135924,137985}) do
            event(ability,"recipient",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,source,_,_,_,_,_,_,_,targetId,id)
                if id==ability and source==COMBAT_UNIT_TYPE_PLAYER and result==ACTION_RESULT_EFFECT_GAINED and targetId then
                    s.targets=s.targets or {}; s.targets[targetId]=clock()+22000; self:PaintNow()
                end
            end,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
        end
    end
    if rule.trigger then
        local ability=rule.trigger
        event(ability,"cooldown",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,_,_,target,hit,_,_,_,_,_,id)
            if id~=ability or target~=COMBAT_UNIT_TYPE_PLAYER then return end
            if result==ACTION_RESULT_EFFECT_GAINED_DURATION then
                local length=type(hit)=="number" and hit>0 and hit or rule.cd
                if length and length>0 then
                    s.cdLength=length; s.cdEnd=clock()+length
                    if rule.triggerActive then s.triggerEnd=s.cdEnd; s.triggerLength=length end
                    self:PaintNow()
                end
            elseif result==ACTION_RESULT_EFFECT_FADED then
                s.cdEnd=0; s.triggerEnd=nil; self:PaintNow()
            end
        end,REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE)
    end
    if rule.release then
        local ability=rule.release
        event(ability,"release",EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,source,_,_,_,_,_,_,_,_,id)
            if id==ability and source==COMBAT_UNIT_TYPE_PLAYER and result==ACTION_RESULT_DAMAGE then
                if rule.releaseDuration then
                    if s.phase~="armed" then return end
                    s.phase="released"; s.activeLength=rule.releaseDuration; s.activeEnd=clock()+rule.releaseDuration
                else s.activeEnd=0 end
                s.stacks=0; self:PaintNow()
            end
        end,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE)
    end
    if rule.mark and REGISTER_FILTER_COMBAT_RESULT and ACTION_RESULT_DIED then
        local name=PREFIX..s.id.."_markedDeath"
        EVENT_MANAGER:RegisterForEvent(name,EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,_,_,_,_,_,_,_,_,targetId)
            if result==ACTION_RESULT_DIED and targetId and s.markTarget==targetId then
                s.activeEnd=0; s.markTarget=nil; self:PaintNow()
            end
        end)
        EVENT_MANAGER:AddFilterForEvent(name,EVENT_COMBAT_EVENT,REGISTER_FILTER_COMBAT_RESULT,ACTION_RESULT_DIED)
        s.events[#s.events+1]={name,EVENT_COMBAT_EVENT}
    end
end
function C:Mark(s,unit,beginTime,endTime)
    local now=clock(); local r=s.rule
    local start=type(beginTime)=="number" and beginTime>0 and beginTime*1000 or now
    if s.markStart and start<s.markStart-150 then return end
    if s.markTarget==unit and (s.activeEnd or 0)>now and (s.cdEnd or 0)>now and not beginTime then return end
    local duplicate=s.markStart and math.abs(start-s.markStart)<150 and (s.markTarget==unit or not s.markTarget)
    if not duplicate then
        s.markStart=start; s.cdLength=r.cd; s.cdEnd=start+r.cd
    end
    s.markTarget=unit or s.markTarget
    s.activeLength=r.duration
    s.activeEnd=type(endTime)=="number" and endTime*1000>now and endTime*1000 or start+r.duration
    self:PaintNow()
end
function C:Proc(s,ability,targetId)
    local now=clock(); local r=s.rule
    if r.countProcs then
        s.procCount=(s.procCount or 0)+1; self:PaintNow(); return
    end
    -- Target-specific ICDs must not prevent a proc on a different recipient.
    if r.perTarget and targetId and targetId~=0 then
        s.targetCDs=s.targetCDs or {}
        if (s.targetCDs[targetId] or 0)>now then return end
        for id,expiry in pairs(s.targetCDs) do if expiry<=now then s.targetCDs[id]=nil end end
        s.targetCDs[targetId]=now+(r.cd or 0)
    elseif r.cd and (s.cdEnd or 0)>now then return end
    -- Coalesce duplicate events from one AoE proc without blocking later procs.
    if s.lastProc and now-s.lastProc<150 then return end
    if r.timer and s.activeEnd>now then return end
    s.lastProc=now
    if r.release then s.phase="armed" end
    local duration=r.duration
    if r.apiDuration and ability and GetAbilityDuration then
        local actual=GetAbilityDuration(ability)
        if type(actual)=="number" and actual>0 then duration=actual end
    end
    if r.jorvuld and duration then
        local modifier=self.states[catalog.byName["jorvuld's guidance"]]
        local bar=GetActiveHotbarCategory and GetActiveHotbarCategory()
        if modifier and available(modifier,bar) then duration=duration*1.4 end
    end
    if duration and duration>0 then
        s.activeLength=duration; s.activeEnd=now+duration
    end
    if r.ghost then s.ghostEnd=0 end
    if r.cd and not r.trigger then s.cdLength=r.cd; s.cdEnd=now+r.cd end
    self:PaintNow()
end
function C:ResetProcCounts()
    for _,s in pairs(self.states) do
        if s.rule and s.rule.countProcs then s.procCount=0 end
    end
    self:PaintNow()
end
function C:Effect(s,change,tag,beginTime,endTime,stacks,unit)
    if tag~="player" and tag~="reticleover" then return end
    if s.rule.targetStacks and tag~="reticleover" then return end
    local now=clock()
    if change==EFFECT_RESULT_FADED then
        if s.unit and unit and s.unit~=unit then return end
        if beginTime and s.effectStart and beginTime<s.effectStart-.05 then return end
        -- Same start but an earlier end: the fade of the application before
        -- an extension (e.g. Kilt stacks refreshed). Keep the current stacks.
        if type(endTime)=="number" and endTime>0 and (s.activeEnd or 0)>0 and endTime*1000<s.activeEnd-50 and
            (not beginTime or not s.effectStart or beginTime<=s.effectStart+.05) then return end
        if s.rule.consumeStacks and (s.consumePending or ((s.stacks or 0)>=s.rule.consumeStacks-1 and ((s.activeEnd or 0)==0 or s.activeEnd>now+150))) then
            s.cdLength=s.rule.cd; s.cdEnd=now+s.rule.cd
        end
        s.consumePending=nil; s.activeEnd=0; s.stacks=0; s.effectStart=nil
    elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
        -- A delayed update of an older application (earlier start, or the
        -- same start with an earlier end) must not roll stacks/time back.
        if beginTime and s.effectStart and (not s.unit or not unit or s.unit==unit) then
            if beginTime<s.effectStart-.05 then return end
            if math.abs(beginTime-s.effectStart)<=.05 and type(endTime)=="number" and (s.activeEnd or 0)>0 and endTime*1000<s.activeEnd-50 then return end
        end
        if s.rule.effectCooldownOnGain and (change==EFFECT_RESULT_GAINED or (beginTime and s.effectStart and beginTime>s.effectStart+.05)) and (s.cdEnd or 0)<=now then
            s.cdLength=s.rule.cd; s.cdEnd=now+s.rule.cd
        end
        s.unit=unit; s.effectStart=beginTime
        local previous=s.stacks or 0
        s.stacks=s.rule.stacks and math.max(0,tonumber(stacks) or 0) or 0
        if s.rule.consumeStacks then
            if s.stacks>=s.rule.consumeStacks then s.consumePending=true
            elseif s.stacks==0 and (s.consumePending or previous>=s.rule.consumeStacks-1) then
                s.cdLength=s.rule.cd; s.cdEnd=now+s.rule.cd; s.consumePending=nil
            elseif s.stacks>0 then s.consumePending=nil end
        end
        if type(endTime)=="number" and endTime*1000>now then
            s.activeEnd=endTime*1000
            s.activeLength=math.max(1,(endTime-(beginTime or now/1000))*1000)
        elseif s.rule.duration and s.rule.duration>0 then
            -- Some effects report stacks without a timed endpoint. Do not
            -- synthesize an endpoint on repeated or indefinite updates.
            s.activeEnd=0
        else s.activeEnd=0 end
    else return end
    self:PaintNow()
end
function C:ReticleChanged()
    if not self.enabled then return end
    local wanted={}
    for _,s in pairs(self.states) do
        if s.rule.targetStacks then
            s.activeEnd=0; s.stacks=0; s.unit=nil; s.effectStart=nil
            for _,id in ipairs(s.rule.ids) do wanted[id]=s end
        elseif s.rule.mark then wanted[252048]=s
        elseif s.rule.zen then
            -- Never carry the previous enemy's count through a target change,
            -- even if the regular 500 ms scan is not due yet.
            s.specialAt=nil; s.zenApplied=false; s.zenDots=0; s.zenEnd=nil; s.zenCountVisible=false; s.value=""; s.progress=0; s.valueReady=false
        end
    end
    if next(wanted) and GetNumBuffs and GetUnitBuffInfo then
        for i=1,GetNumBuffs("reticleover") or 0 do
            local _,start,finish,_,stacks,_,_,_,_,_,id,_,mine=GetUnitBuffInfo("reticleover",i)
            local s=wanted[id]
            if s and mine then
                if s.rule.mark then
                    if not s.markStart or (start or 0)*1000>s.markStart+150 then self:Mark(s,nil,start,finish) end
                else self:Effect(s,EFFECT_RESULT_UPDATED,"reticleover",start,finish,stacks) end
            end
        end
    end
    self:PaintNow()
end
function C:Recover()
    if not (GetNumBuffs and GetUnitBuffInfo) then return end
    local effects={}
    for _,s in pairs(self.states) do
        if not s.rule.mark and not s.rule.targetStacks and (s.rule.effect or s.rule.duration or s.rule.toggle=="self") then for _,id in ipairs(s.rule.ids) do effects[id]=s end end
    end
    if not next(effects) then self:ReticleChanged(); return end
    for i=1,GetNumBuffs("player") or 0 do
        local _,start,finish,_,stacks,_,_,_,_,_,id,_,mine=GetUnitBuffInfo("player",i)
        if effects[id] and mine==true then
            local s=effects[id]
            if s.rule.toggle=="self" then s.toggle=true else self:Effect(s,EFFECT_RESULT_UPDATED,"player",start,finish,stacks) end
            if not s.rule.effect and s.rule.cd and start and start*1000+s.rule.cd>clock() then
                s.cdLength=s.rule.cd; s.cdEnd=start*1000+s.rule.cd
            end
        end
    end
    self:ReticleChanged()
end
function C:Refresh(recover)
    if not self.enabled then return end
    local gear=scanGear()
    local changed=false
    for key,s in pairs(self.states) do
        if not gear[key] then self:Unwatch(s); self.states[key]=nil; changed=true end
    end
    local added=false
    for key,g in pairs(gear) do
        local s=self.states[key]
        if not s then
            s=g; s.icon=iconFor(s); reset(s); self.states[key]=s; self:Watch(s); added=true; changed=true
        else
            s.front=g.front; s.back=g.back
            if s.name~=g.name then s.name=g.name; s.link=g.link; s.icon=iconFor(s) end
        end
    end
    if changed then self:RebuildOrder(); self:Layout() end
    if recover or added then self:Recover() end
    if recover or changed then self:RefreshPower() end
    self:PaintNow()
end
function C:RebuildOrder()
    local cfg=self.owner.settings
    local filter=cfg.setCooldownFilter or {}
    self.order={}
    for _,s in pairs(self.states) do
        local selected=filter[preferenceKey(s.id,s.name)]==true
        if cfg.setCooldownFilterMode=="Only selected" and selected or cfg.setCooldownFilterMode=="Hide selected" and not selected or
            (cfg.setCooldownFilterMode~="Only selected" and cfg.setCooldownFilterMode~="Hide selected") then
            self.order[#self.order+1]=s
        else s.lastDisplayMode=nil
        end
    end
    table.sort(self.order,function(a,b) return a.id<b.id end)
end
function C:ApplyConfig()
    if self.enabled then
        for _,s in pairs(self.states) do if s.rule.zen then s.specialAt=nil end end
        self:RebuildOrder(); self:Layout(); self:Sync(self.hudShown)
    end
end
function C:Reset()
    for _,s in pairs(self.states) do
        reset(s)
        if s.rule.power or s.rule.modifier then self:ComputeValue(s) end
    end
end
function C:Sync(show)
    self.hudShown=show
    local cfg=self.owner.settings
    local enabled=cfg.enabled and cfg.setCooldownEnabled
    local inCombat=IsUnitInCombat and IsUnitInCombat("player")
    local menuDemo=self.menuOpen and self.demo
    local wasVisible=self.visible
    self.visible=enabled and ((show and (self.demo or self.owner.editing or cfg.setCooldownOutsideCombat~=false or inCombat)) or menuDemo) and true or false
    if wasVisible and not self.visible then
        for _,s in pairs(self.states) do s.lastDisplayMode=nil end
        self:StopEffects()
    end
    if enabled and not self.enabled then
        self.enabled=true; self:Refresh(true); self:Layout()
    elseif not enabled and self.enabled then
        self:StopProbe(true)
        for _,s in pairs(self.states) do self:Unwatch(s) end
        self.states={}; self.order={}; self.enabled=false; self.demo=false
        self:StopEffects()
        for _,t in ipairs(self.pool) do t.p:SetHidden(true) end
    end
    if self.visible and not wasVisible then
        for _,s in pairs(self.states) do if s.rule.zen then s.specialAt=nil end end
    end
    if self.enabled and self.layoutDemo~=(not not (self.demo or self.owner.editing)) then self:Layout() end
    if self.window then self.window:SetHidden(not self.visible) end
    local menuTick=self.visible and menuDemo and not show
    if menuTick and not self.menuTick then
        self.menuTick=true
        EVENT_MANAGER:RegisterForUpdate(PREFIX.."MenuPreview",100,function() self:PaintNow() end)
    elseif not menuTick and self.menuTick then
        self.menuTick=false; EVENT_MANAGER:UnregisterForUpdate(PREFIX.."MenuPreview")
    end
    if self.visible then self:PaintNow() end
    if self.owner.SyncWidgetDrag then self.owner:SyncWidgetDrag() end
end
function C:MenuOpened(open)
    self.menuOpen=open
    if not open and self.demo then self.demo=false; self:Layout() end
    self:Sync(self.hudShown)
end
function C:EnsureWindow()
    if self.window then return end
    self.window=WINDOW_MANAGER:CreateTopLevelWindow(PREFIX.."HUD")
    self.window:SetMouseEnabled(false)
    self.window:SetDrawTier(DT_HIGH)
    self.window:SetHidden(not self.visible)
    if self.owner.BindWidgetDrag then self.owner:BindWidgetDrag(self.window,"setCooldown",function() self:Position() end) end
end
local function createTile(self,index)
    self:EnsureWindow()
    local u=self.ui
    local p=u.panel(self.window,48,48,0,0)
    local tile={p=p}
    tile.base=u.texture(p,u.path.."square.dds",48,48,0,0,0)
    tile.icon=u.texture(p,nil,42,42,3,3,1)
    tile.fill=u.texture(p,u.path.."fill.dds",42,42,3,3,2)
    tile.fill:ClearAnchors(); tile.fill:SetAnchor(BOTTOMLEFT,p,BOTTOMLEFT,3,-3)
    tile.fill:SetHidden(true)
    tile.frame=u.texture(p,u.path.."frame.dds",48,48,0,0,3)
    tile.aura=u.texture(p,u.path.."procglow.dds",60,60,-6,-6,4)
    tile.aura:SetHidden(true)
    -- The action bar's own golden loop and fade-out. Same textures and the
    -- same renderer (A:SetGoldLoop / A:FlashWidget, drawn in A:Render), so
    -- a tile costs nothing per frame unless one of them is running.
    tile.widget=true
    tile.goldBase=u.texture(p,u.path.."glow.dds",72,72,-12,-12,4)
    tile.goldBase:SetColor(1,.76,.22,1); tile.goldBase:SetHidden(true)
    tile.goldBase2=u.texture(p,u.path.."glow.dds",70,70,-11,-11,4)
    tile.goldBase2:SetColor(1,.76,.22,1); tile.goldBase2:SetHidden(true)
    tile.goldLoop=u.texture(p,u.path.."goldloop.dds",64,64,-8,-8,5)
    tile.goldLoop:SetTextureCoords(0,1/8,0,1/4); tile.goldLoop:SetHidden(true)
    tile.glow=u.texture(p,u.path.."glow.dds",68,68,-10,-10,7)
    tile.wave=u.texture(p,u.path.."wave.dds",68,68,-10,-10,6)
    tile.burst=u.texture(p,u.path.."burst.dds",48,48,0,0,6)
    for _,c in ipairs({tile.glow,tile.wave,tile.burst}) do c:SetAlpha(0); c:SetHidden(true) end
    tile.time=u.text(p,24,48,48,0,0,9)
    tile.stack=u.text(p,15,19,18,28,0,10)
    tile.secondaryBg=u.texture(p,u.path.."square.dds",54,20,0,50,3)
    tile.secondaryBg:SetColor(.03,.035,.035,.9); tile.secondaryBg:SetHidden(true)
    tile.secondary=u.text(p,16,54,20,0,50,10)
    tile.resourceBg=u.texture(p,u.path.."square.dds",50,22,53,13,3)
    tile.resourceBg:SetColor(.03,.035,.035,.9); tile.resourceBg:SetHidden(true)
    tile.resource=u.text(p,16,50,22,53,13,10)
    tile.nameBg=u.texture(p,u.path.."square.dds",120,16,53,16,0)
    tile.name=u.text(p,12,120,16,53,16,9)
    tile.name:SetHorizontalAlignment(TEXT_ALIGN_LEFT)
    tile.name.vabHA=TEXT_ALIGN_LEFT
    self.pool[index]=tile
    return tile
end
-- Resource label threshold effect, built only for tiles that show a resource.
-- Reuses fill.dds (solid parts), ringburst.dds (moving light) and glow.dds (flash).
local function ensurePill(self,t)
    if t.pill then return t.pill end
    local u,p=self.ui,t.p
    local pill={}
    pill.halo=u.texture(p,u.path.."glow.dds",60,32,0,0,2)
    pill.fill=u.texture(p,u.path.."fill.dds",1,22,0,0,4)
    pill.edges={}
    for i=1,4 do pill.edges[i]=u.texture(p,u.path.."fill.dds",1,1,0,0,5) end
    pill.dot=u.texture(p,u.path.."ringburst.dds",16,16,0,0,6)
    for _,c in ipairs({pill.halo,pill.fill,pill.dot,unpack(pill.edges)}) do c:SetColor(1,.78,.25,1); c:SetHidden(true) end
    t.pill=pill
    return pill
end
local function place(c,p,w,h,x,y)
    c:SetDimensions(w,h); c:ClearAnchors(); c:SetAnchor(TOPLEFT,p,TOPLEFT,x,y)
end
function C:Position()
    if not self.window then return end
    local cfg=self.owner.settings
    self.window:ClearAnchors(); self.window:SetAnchor(CENTER,GuiRoot,CENTER,cfg.setCooldownX,cfg.setCooldownY)
end
function C:Layout()
    if not self.enabled then return end
    local cfg=self.owner.settings
    local demo=self.demo or self.owner.editing
    self.layoutDemo=not not demo
    local count=demo and 3 or #self.order
    if count==0 and not self.window then return end
    self:EnsureWindow()
    local gap=cfg.setCooldownGap
    local vertical=cfg.setCooldownDirection=="Vertical"
    self.window:SetScale(cfg.setCooldownScale)
    self:Position()
    local cursor,cross=0,0
    for i=1,count do
        local t=self.pool[i] or createTile(self,i)
        local s=not demo and self.order[i]
        local override=s and (cfg.setCooldownOverrides or {})[preferenceKey(s.id,s.name)] or {}
        t.override=override
        local size=math.max(24,math.min(128,override.size or cfg.setCooldownIconSize or 48))
        local inset=math.max(2,math.floor(size/16+.5)); local inner=size-2*inset
        local nameW=math.max(120,size); local nameH=math.max(16,(cfg.setCooldownNameSize or 12)+5)
        local secondSize=math.max(8,math.min(32,tonumber(cfg.setCooldownSecondarySize) or 16))
        local footerW=math.max(size,math.ceil(secondSize*3.5+8))
        local footerH=math.max(18,secondSize+4)
        local previewRule=demo and i==1 and catalog.byName["way of martial knowledge"] or nil
        local hasResource=(s and s.rule.resourceSide) or (previewRule and previewRule.resourceSide)
        local resourceW,resourceH=math.max(48,math.ceil(secondSize*2.8+8)),math.max(20,secondSize+4)
        local contentW=math.max(size,footerW)+(hasResource and resourceW+4 or 0)
        local pos=cfg.setCooldownNamePosition or "Right"
        local ix,iy,nx,ny=(math.max(size,footerW)-size)/2,0,0,0
        local w,h=contentW,size+footerH+2
        if cfg.setCooldownNames then
            if pos=="Right" then nx=contentW+5; ny=(size-nameH)/2; w=contentW+5+nameW
            elseif pos=="Left" then ix=ix+nameW+5; ny=(size-nameH)/2; w=contentW+nameW+5
            elseif pos=="Above" then
                iy=nameH+3; w=math.max(nameW,contentW); nx=(w-nameW)/2; ix=ix+(w-contentW)/2; h=iy+size+footerH+2
            else
                w=math.max(nameW,contentW); nx=(w-nameW)/2; ix=ix+(w-contentW)/2
                ny=size+footerH+5; h=ny+nameH
            end
        end
        place(t.p,self.window,w,h,vertical and 0 or cursor,vertical and cursor or 0)
        cursor=cursor+(vertical and h or w)+gap; cross=math.max(cross,vertical and w or h)
        place(t.base,t.p,size,size,ix,iy)
        place(t.icon,t.p,inner,inner,ix+inset,iy+inset)
        place(t.frame,t.p,size,size,ix,iy)
        local bloom=math.floor(size/8+.5)
        place(t.aura,t.p,size+2*bloom,size+2*bloom,ix-bloom,iy-bloom)
        -- Loop and fade-out keep the action bar's proportions (64 px slot:
        -- 82 px loop over a 98/94 px gold edge, 90 px flash), scaled to the tile.
        local function around(c,k)
            local d=math.floor(size*k+.5); place(c,t.p,d,d,ix+(size-d)/2,iy+(size-d)/2)
        end
        around(t.goldLoop,1.36); around(t.goldBase,1.53); around(t.goldBase2,1.47)
        local flashSize=math.floor(size*1.41+.5)
        t.glowSize=flashSize
        for _,c in ipairs({t.glow,t.wave,t.burst}) do c:ClearAnchors(); c:SetAnchor(CENTER,t.base,CENTER,0,0) end
        t.glow:SetDimensions(flashSize,flashSize); t.wave:SetDimensions(flashSize,flashSize); t.burst:SetDimensions(size,size)
        t.fill:ClearAnchors(); t.fill:SetAnchor(BOTTOMLEFT,t.base,BOTTOMLEFT,inset,-inset)
        t.fill:SetDimensions(inner,inner); t.inner=inner; t.height=nil
        place(t.time,t.p,size,size,ix+(cfg.setCooldownTimerX or 0)+(override.timerX or 0),iy+(cfg.setCooldownTimerY or 0)+(override.timerY or 0))
        local stackW,stackH=math.max(19,(cfg.setCooldownStackSize or 15)*1.4),math.max(18,(cfg.setCooldownStackSize or 15)+3)
        place(t.stack,t.p,stackW,stackH,ix+size-stackW-1,iy)
        place(t.secondaryBg,t.p,footerW,footerH,ix+(size-footerW)/2,iy+size+2)
        place(t.secondary,t.p,footerW,footerH,ix+(size-footerW)/2,iy+size+2)
        place(t.resourceBg,t.p,resourceW,resourceH,ix+size+4,iy+(size-resourceH)/2)
        place(t.resource,t.p,resourceW,resourceH,ix+size+4,iy+(size-resourceH)/2)
        if hasResource then
            local pill=ensurePill(self,t)
            local px,py,pw,ph=ix+size+4,iy+(size-resourceH)/2,resourceW,resourceH
            pill.x,pill.y,pill.w,pill.h=px,py,pw,ph; pill.fillW=nil; pill.dotStep=nil
            local e=2
            place(pill.edges[1],t.p,pw,e,px,py); place(pill.edges[2],t.p,pw,e,px,py+ph-e)
            place(pill.edges[3],t.p,e,ph,px,py); place(pill.edges[4],t.p,e,ph,px+pw-e,py)
            local d=math.floor(ph*.8+.5); place(pill.dot,t.p,d,d,px-d/2,py-d/2); pill.dotSize=d
            place(pill.halo,t.p,pw+16,ph+16,px-8,py-8)
            pill.fill:ClearAnchors(); pill.fill:SetAnchor(TOPLEFT,t.p,TOPLEFT,px,py); pill.fill:SetDimensions(1,ph)
        elseif t.pill then
            self:SetPill(t,nil)
        end
        place(t.nameBg,t.p,nameW,nameH,nx,ny)
        place(t.name,t.p,nameW,nameH,nx,ny)
        local align=(pos=="Right" or pos=="Left") and TEXT_ALIGN_LEFT or TEXT_ALIGN_CENTER
        t.name:SetHorizontalAlignment(align); t.name.vabHA=align
        local positions={
            [t.time]={ix+(cfg.setCooldownTimerX or 0)+(override.timerX or 0),iy+(cfg.setCooldownTimerY or 0)+(override.timerY or 0)},
            [t.stack]={ix+size-stackW-1,iy},[t.secondary]={ix+(size-footerW)/2,iy+size+2},
            [t.resource]={ix+size+4,iy+(size-resourceH)/2},[t.name]={nx,ny},
        }
        t.fonts={}; t.fitText={}
        for _,label in ipairs({t.time,t.stack,t.secondary,t.resource,t.name}) do
            local timerSize=math.max(8,math.min(tonumber(cfg.setCooldownFontSize) or 24,math.floor(size*.75)))
            local sizeLabel=label==t.time and timerSize or label==t.stack and (cfg.setCooldownStackSize or 15) or label==t.name and (cfg.setCooldownNameSize or 12) or secondSize
            -- Optional game font for the whole set widget: native outline,
            -- so its labels need no contour copies.
            local font=(self.owner.GameFont and self.owner:GameFont(cfg.setCooldownPerformanceFont)) or
                (cfg.setCooldownFont~="HUD font" and self.owner:ResolveFont(cfg.setCooldownFont)) or self.owner.effectiveFont
            local outline=cfg.setCooldownOutline~="HUD outline" and cfg.setCooldownOutline or cfg.fontStyle
            font=font or self.owner:ResolveFont(cfg.fontFace)
            -- ApplyNativeFont also applies the face's vertical correction.
            self.owner:ApplyNativeFont(label,font,sizeLabel,outline or cfg.fontStyle,"widget")
            t.fonts[label]={font=font,size=sizeLabel,style=outline or cfg.fontStyle,x=positions[label][1],y=positions[label][2]}
        end
        self.ui.hidden(t.name,not cfg.setCooldownNames)
        t.nameBg:SetHidden(not (cfg.setCooldownNames and cfg.setCooldownNameBg))
        self.ui.hidden(t.resource,not hasResource)
        t.resourceBg:SetHidden(not hasResource)
        t.mode=nil
    end
    local total=math.max(1,cursor-gap)
    self.window:SetDimensions(vertical and math.max(1,cross) or total,vertical and total or math.max(1,cross))
    for i=count+1,#self.pool do self.pool[i].p:SetHidden(true) end
end
local function fitText(self,t,label,value,room)
    local spec=t.fonts and t.fonts[label]
    if not spec or t.fitText[label]==value then return end
    t.fitText[label]=value
    self.owner:ApplyNativeFont(label,spec.font,spec.size,spec.style,"widget")
    if value~="" and label.GetStringWidth then
        local ok,width=pcall(label.GetStringWidth,label,value)
        if ok and type(width)=="number" and width>room and width>0 then
            self.owner:ApplyNativeFont(label,spec.font,math.max(8,math.floor(spec.size*room/width)),spec.style,"widget")
        end
    end
    -- The vertical correction for the fitted size comes with ApplyNativeFont.
    label:ClearAnchors(); label:SetAnchor(TOPLEFT,t.p,TOPLEFT,spec.x,spec.y)
end
function C:ToggleDemo()
    if not self.enabled then return end
    self.demo=not self.demo
    self:Layout()
    self:Sync(self.hudShown)
end
function C:PaintNow()
    if not self.visible then return end
    self:Update(clock())
end
function C:UpdateSpecial(s,now)
    local rule=s.rule
    if not (rule.zen or rule.opportunist or rule.recipients) or (s.specialAt and now-s.specialAt<500) then return end
    s.specialAt=now
    if rule.recipients then
        local count=0
        for id,expiry in pairs(s.targets or {}) do
            if expiry>now then count=count+1 else s.targets[id]=nil end
        end
        s.stacks=count
    end
    if rule.zen then
        local count,applied,markEnd=0,false,nil
        local tag=zenTarget(self.owner.settings)
        local method=self.owner.settings.setCooldownZenCountMode or "Cooldowns"
        if GetNumBuffs and GetUnitBuffInfo then
            for i=1,GetNumBuffs(tag) or 0 do
                local _,start,finish,_,_,_,_,_,abilityType,_,id,_,mine=GetUnitBuffInfo(tag,i)
                if id==rule.ids[1] then
                    applied=true
                    -- Prefer ESO's actual target-specific expiration to the
                    -- reference addon's fixed, target-independent 20s timer.
                    if type(finish)=="number" and finish*1000>now then
                        markEnd=math.max(markEnd or 0,finish*1000)
                    end
                end
                if zenDot(start,finish,abilityType,mine,method) then count=count+1 end
            end
        end
        -- Display the full count like both references. The actual bonus is
        -- capped at five; Cooldowns shows counts without a mark, EPT doesn't.
        s.zenTag=tag; s.zenApplied=applied; s.zenDots=count; s.zenEnd=markEnd
        s.zenCountVisible=method=="ExoY" and applied or method~="ExoY" and count>0
        s.value=s.zenCountVisible and tostring(count) or ""
        s.progress=applied and math.min(1,count/5) or 0; s.valueReady=applied and count>=5
    end
    if rule.opportunist then
        local duration=GetAbilityDuration and GetAbilityDuration(135923)
        s.preview=type(duration)=="number" and duration>0 and string.format("%.1fs",duration/1000) or nil
        local count=0
        for id,expiry in pairs(s.targets or {}) do
            if expiry>now then count=count+1 else s.targets[id]=nil end
        end
        s.stacks=count
    end
end
local stateColors={active="setCooldownActiveColor",cooldown="setCooldownCooldownColor",ready="setCooldownReadyColor",offbar="setCooldownOffBarColor",value="setCooldownValueColor",zenLow="lastColor",zenMedium="setCooldownReadyColor"}
local stateAlphas={active="setCooldownActiveAlpha",cooldown="setCooldownCooldownAlpha",ready="setCooldownReadyAlpha",offbar="setCooldownOffBarAlpha",value="setCooldownValueAlpha",zenLow="setCooldownActiveAlpha",zenMedium="setCooldownActiveAlpha"}
function C:PlayAlert(name)
    if name and name~="None" and PlaySound and SOUNDS and SOUNDS[name] then PlaySound(SOUNDS[name]) end
end
-- Which effect a set gets:
--   "loop"  real internal cooldown of 3 s or more: golden loop while it can
--           proc in combat (cooldown over, even if the effect still runs),
--           golden fade-out when a new cooldown starts.
--   "flash" no usable cooldown (duration only, per-target cooldown, stacking,
--           Z'en): fade-out when the effect starts, no loop.
--   "value" resource / ultimate thresholds: fade-out when the threshold is
--           reached; sets with a resource label get the label effect instead.
--   nil     toggles, modifiers and sub-3 s cooldowns stay quiet.
local MIN_LOOP_ICD=3000
local function effectKind(r)
    if r.toggle or r.modifier then return nil end
    if r.martial then return "loop" end
    if r.power then return "value" end
    if r.zen then return "flash" end
    if r.cd and r.cd<MIN_LOOP_ICD then return nil end
    if r.opportunist or r.perTarget or r.targetTracking then return "flash" end
    if r.cd or r.mark then return "loop" end
    return "flash"
end
C.EffectKind=effectKind
function C:SetLoop(t,on)
    if t.loopOn==on then return end
    t.loopOn=on
    if self.owner.SetGoldLoop then self.owner:SetGoldLoop(t,on) end
end
function C:Flash(t)
    if self.owner.FlashWidget then self.owner:FlashWidget(t) end
end
-- Resource label: fill towards the full bonus; at the threshold a gold edge,
-- a light running around it (A:Render -> RenderPills) and a one-shot flash.
function C:SetPill(t,state,frac,flash)
    local pill=t.pill
    if not pill then return end
    if state~=pill.state then
        pill.state=state
        local on=state=="max"
        for _,e in ipairs(pill.edges) do e:SetHidden(not on) end
        pill.dot:SetHidden(not on); pill.halo:SetHidden(not on)
        pill.fill:SetHidden(state==nil)
        pill.fill:SetColor(1,.78,.25,on and .38 or .20)
        self.pills=self.pills or {}
        if on then
            pill.dotStep=nil
            if not self.pills[t] then self.pills[t]=GetFrameTimeMilliseconds and GetFrameTimeMilliseconds() or 0; self.pillCount=(self.pillCount or 0)+1 end
        elseif self.pills[t] then
            self.pills[t]=nil; self.pillCount=math.max(0,(self.pillCount or 1)-1); pill.flashAt=nil
        end
    end
    if state then
        local w=math.max(1,math.floor(pill.w*math.max(0,math.min(1,frac or 0))+.5))
        if pill.fillW~=w then pill.fill:SetDimensions(w,pill.h); pill.fillW=w end
    end
    if flash and state=="max" then pill.flashAt=GetFrameTimeMilliseconds and GetFrameTimeMilliseconds() or 0 end
end
-- Per-frame part, called by A:Render only while a label is at its threshold.
function C:RenderPills(now)
    local period=math.max(250,self.owner.settings.loopPeriod or 1150)
    for t,start in pairs(self.pills or {}) do
        local pill=t.pill
        local per=2*(pill.w+pill.h)
        -- 48 steps per lap, like the 32-frame loop: no work on most frames.
        local step=math.floor(((now-start)%period)*48/period)
        if pill.dotStep~=step then
            pill.dotStep=step
            local d=step/48*per
            local x,y
            if d<pill.w then x,y=pill.x+d,pill.y
            elseif d<pill.w+pill.h then x,y=pill.x+pill.w,pill.y+d-pill.w
            elseif d<2*pill.w+pill.h then x,y=pill.x+pill.w-(d-pill.w-pill.h),pill.y+pill.h
            else x,y=pill.x,pill.y+pill.h-(d-2*pill.w-pill.h) end
            pill.dot:ClearAnchors(); pill.dot:SetAnchor(TOPLEFT,t.p,TOPLEFT,x-pill.dotSize/2,y-pill.dotSize/2)
            local breathe=.72+.28*math.cos((now-start)*2*math.pi/period)
            local f=pill.flashAt and (now-pill.flashAt)/700
            if f and f>=1 then pill.flashAt=nil; f=nil end
            local boost=f and (1-f)^1.3 or 0
            pill.halo:SetAlpha(math.min(1,.45*breathe+boost))
            local grow=f and 1+.35*(1-(1-f)^2) or 1
            pill.halo:SetDimensions((pill.w+16)*grow,(pill.h+16)*grow)
            pill.halo:ClearAnchors(); pill.halo:SetAnchor(CENTER,t.p,TOPLEFT,pill.x+pill.w/2,pill.y+pill.h/2)
            for _,e in ipairs(pill.edges) do e:SetAlpha(math.min(1,breathe+boost)) end
        end
    end
end
function C:StopEffects()
    for _,t in ipairs(self.pool) do
        self:SetLoop(t,false)
        if t.pill then self:SetPill(t,nil) end
    end
end
function C:ApplyEffects(t,s,now,mode,demo,hide,isAvailable,cd,active,stacks)
    local cfg=self.owner.settings
    local r=s.rule
    local kind=effectKind(r)
    local animations=cfg.animations~=false and cfg.setCooldownShowGlow~=false
    local inCombat=IsUnitInCombat and IsUnitInCombat("player") or false
    -- 1) Golden loop: the set can proc right now.
    local loop=false
    if animations and cfg.setCooldownBorderAnimation~=false and not hide then
        if demo then loop=mode=="ready"
        elseif kind=="loop" then loop=inCombat and isAvailable and cd<=0 and (not r.martial or s.valueReady==true) end
    end
    self:SetLoop(t,loop)
    -- The static ready aura would double the loop's edge.
    local auraHidden=cfg.setCooldownShowGlow==false or mode=="offbar" or mode=="value" or loop
    if t.auraHidden~=auraHidden then t.aura:SetHidden(auraHidden); t.auraHidden=auraHidden end
    -- 2) One-shot fade-out on a new proc. The first sight of a state only
    --    records it, so a reload or zoning never flashes.
    local fire=false
    if not demo then
        if kind=="loop" then
            local cdEnd=s.cdEnd or 0
            fire=s.fxCd~=nil and cdEnd>s.fxCd+50 and cdEnd>now
            s.fxCd=cdEnd
        elseif kind=="flash" then
            local on=(r.zen and s.valueReady==true) or (not r.zen and (active>0 or stacks>0))
            fire=s.fxOn==false and on
            s.fxOn=on
        end
    end
    -- 3) Resource / ultimate threshold.
    local reached=s.valueReady==true
    local crossed=not demo and s.fxReady==false and reached
    if not demo then s.fxReady=reached end
    if r.resourceSide and t.pill then
        local state=cfg.setCooldownResourceGlow~=false and cfg.animations~=false and not hide and (reached and "max" or "fill") or nil
        if demo then state=cfg.setCooldownResourceGlow~=false and "fill" or nil end
        self:SetPill(t,state,demo and .58 or s.pillFrac,crossed and cfg.setCooldownProcFlash~=false)
    elseif kind=="value" and crossed then
        fire=true
    end
    if fire and not hide and cfg.setCooldownProcFlash~=false and cfg.animations~=false then self:Flash(t) end
end
function C:Update(now)
    if not self.visible then return end
    local cfg=self.owner.settings
    local list=self.order
    local demo=self.demo or self.owner.editing
    if demo then
        local t=now%8000
        list={{name="Martial Knowledge",rule=catalog.byName["way of martial knowledge"],
                activeEnd=t<5000 and now+5000-t or 0,activeLength=5000,cdEnd=now+8000-t,cdLength=8000,
                resourcePercent="42%",stacks=0,front=true,back=true},
            {name="Set cooldown",rule={ids={97714}},activeEnd=0,cdEnd=now+8000-t,cdLength=8000,stacks=0,front=true,back=true},
            {name="Set ready",rule={ids={172671}},activeEnd=0,cdEnd=0,stacks=0,front=true,back=true}}
    end
    local activeBar=GetActiveHotbarCategory and GetActiveHotbarCategory()
    if self.lastValueBar~=activeBar then
        self.lastValueBar=activeBar
        for _,s in pairs(self.states) do if s.rule.perUltimate then self:ComputeValue(s) end end
    end
    for i,s in ipairs(list) do
        local t=self.pool[i]
        if t then
            self:UpdateSpecial(s,now)
            local phaseActive=(s.triggerEnd or 0)>now
            local active=math.max(0,math.max(s.activeEnd or 0,s.triggerEnd or 0)-now)
            local cd=math.max(0,(s.cdEnd or 0)-now)
            local stacks=s.stacks or 0
            local ghost=math.max(0,(s.ghostEnd or 0)-now)
            if (s.activeEnd or 0)>0 and s.activeEnd<=now then stacks=0; s.stacks=0 end
            local isAvailable=available(s,activeBar)
            local dynamic=s.rule.power or s.rule.modifier or s.rule.zen or s.rule.toggle
            local zenActive=s.rule.zen and s.zenApplied
            -- EPT's value thresholds are <30%, 30-70%, >70% of five.
            -- An already-applied target debuff survives an off-bar swap.
            local mode=zenActive and ((s.zenDots or 0)>=4 and "active" or (s.zenDots or 0)>=2 and "zenMedium" or "zenLow") or
                (active>0 or ghost>0 or (stacks>0 and not s.rule.opportunist) or s.toggle) and "active" or cd>0 and "cooldown" or not isAvailable and "offbar" or
                (s.valueReady and not s.rule.martial) and "active" or dynamic and "value" or "ready"
            local icon=s.icon or iconFor(s)
            if t.iconPath~=icon then t.icon:SetTexture(icon); t.iconPath=icon end
            local hide=not demo and ((mode=="ready" and not cfg.setCooldownReady) or (mode=="offbar" and cfg.setCooldownOffBar==false))
            local locallyHidden
            if t.p.IsControlHidden then locallyHidden=t.p:IsControlHidden() else locallyHidden=t.p:IsHidden() end
            if locallyHidden~=hide then t.p:SetHidden(hide) end
            if not demo then
                local old=s.lastDisplayMode
                s.lastDisplayMode=mode
                if not self.menuOpen and old and old~=mode and not dynamic then
                    local override=t.override or {}
                    local procSound=override.procSound or cfg.setCooldownProcSound
                    local readySound=override.readySound or cfg.setCooldownReadySound
                    if mode=="active" and old~="offbar" then self:PlayAlert(procSound)
                    elseif mode=="cooldown" and (old=="ready" or old=="offbar") then self:PlayAlert(procSound)
                    elseif mode=="ready" and (old=="active" or old=="cooldown") then self:PlayAlert(readySound) end
                end
            end
            if t.mode~=mode then
                t.mode=mode
                local c=(t.override and mode=="active" and t.override.activeColor) or
                    (t.override and mode=="cooldown" and t.override.cooldownColor) or cfg[stateColors[mode]] or {1,1,1,1}
                local r,g,b,a=c[1],c[2],c[3],c[4] or 1
                t.p:SetAlpha(cfg[stateAlphas[mode]] or 1)
                t.icon:SetDesaturation(cfg.setCooldownDesaturate~=false and (mode=="cooldown" and .65 or mode=="offbar" and .85 or 0) or 0)
                t.icon:SetAlpha(1)
                self.ui.color(t.aura,r,g,b,a*(mode=="ready" and .95 or .75))
                t.frame:SetHidden(cfg.setCooldownShowFrame==false)
                if cfg.setCooldownColorFrame then t.frame:SetColor(r,g,b,a) else t.frame:SetColor(1,1,1,1) end
                self.ui.color(t.time,unpack(cfg.setCooldownColorTimer~=false and c or cfg.setCooldownTimerColor or {1,1,1,1}))
                self.ui.color(t.stack,unpack(cfg.setCooldownStackColor or {.55,.87,1,1}))
                self.ui.color(t.secondary,unpack(cfg.setCooldownSecondaryColor or {.94,.45,1,1}))
                self.ui.color(t.resource,1,1,1,1)
                self.ui.color(t.name,unpack(cfg.setCooldownNameColor or {1,1,1,1}))
                t.fill:SetColor(r,g,b,.7*a)
            end
            local value=s.rule.toggle and (s.toggle and "ON" or "OFF") or s.value
            if s.rule.countProcs and cfg.setCooldownResourceValue==false then value=nil end
            local decimal=cfg.setCooldownDecimal
            local timerText
            if s.rule.zen then timerText=zenActive and s.zenEnd and fmt(math.max(0,s.zenEnd-now),decimal) or ""
            else timerText=active>0 and fmt(active,decimal) or ghost>0 and fmt(ghost,decimal) or cd>0 and not s.rule.martial and fmt(cd,decimal) or isAvailable and not s.rule.martial and value or "" end
            self.ui.setText(t.time,timerText)
            fitText(self,t,t.time,timerText,math.max(1,(t.base.GetWidth and t.base:GetWidth() or 48)-4))
            self.ui.setText(t.resource,s.rule.resourceSide and (s.resourcePercent or "—") or "")
            local stackText=""
            if cfg.setCooldownShowStacks~=false then
                if s.rule.zen then if s.zenCountVisible then stackText=tostring(s.zenDots or 0) end
                elseif s.rule.countProcs then if cfg.setCooldownProcCount~=false then stackText=tostring(s.procCount or 0) end
                elseif stacks>0 and (not s.rule.opportunist or cfg.setCooldownROCount~=false) then stackText=tostring(stacks) end
            end
            self.ui.setText(t.stack,stackText)
            local secondary=s.rule.martial and cd>0 and ("CD "..fmt(cd,decimal)) or
                active>0 and ghost>0 and ("Soul "..fmt(ghost,decimal)) or
                active>0 and cd>0 and cfg.setCooldownBoth and ("CD "..fmt(cd,decimal)) or
                (cfg.setCooldownRODuration~=false and s.preview) or
                ((active>0 or cd>0) and isAvailable and not s.rule.resourceSide and value) or ""
            self.ui.setText(t.secondary,secondary)
            fitText(self,t,t.secondary,secondary,math.max(1,(t.secondaryBg.GetWidth and t.secondaryBg:GetWidth() or 54)-4))
            local secondaryShown=secondary~=""
            if t.secondaryShown~=secondaryShown then t.secondaryBg:SetHidden(not secondaryShown); t.secondaryShown=secondaryShown end
            self:ApplyEffects(t,s,now,mode,demo,hide,isAvailable,cd,active,stacks)
            self.ui.setText(t.name,(s.name or ""):gsub("%^.*$",""))
            local remain=active>0 and active or ghost>0 and ghost or cd
            local total=active>0 and (phaseActive and s.triggerLength or s.activeLength) or ghost>0 and s.ghostLength or s.cdLength
            local fraction=remain>0 and total and total>0 and math.max(0,math.min(1,remain/total)) or (isAvailable or zenActive) and s.progress or 0
            local inner=t.inner or 42
            local height=cfg.setCooldownShowFill~=false and math.floor(inner*fraction+.5) or 0
            if t.height~=height then
                t.height=height; t.fill:SetHidden(height==0)
                if height>0 then t.fill:SetDimensions(inner,height); t.fill:SetTextureCoords(0,1,1-fraction,1) end
            end
        end
    end
end
function C:Report()
    if not self.enabled then d("Zera UI set cooldowns: disabled"); return end
    d("Zera UI set cooldowns: "..#self.order.." supported equipped sets")
    for _,s in ipairs(self.order) do d(string.format("%s [%d] | %s | %s",s.name,s.id,table.concat(s.rule.ids,", "),s.front and s.back and "both bars" or s.front and "front bar" or "back bar")) end
end
-- A one-shot diagnostic only. In particular, do not assume that Chilled or
-- Concussion are DoTs, or attribute another player's status effects to us.
function C:ReportZen()
    if not (GetNumBuffs and GetUnitBuffInfo) then d("Zera UI Z'en: effect API unavailable."); return end
    local tag=zenTarget(self.owner.settings)
    local s=self.states[catalog.byName["z'en's redress"]]
    local observed,marked=0,false
    local method=self.owner.settings.setCooldownZenCountMode or "Cooldowns"
    d(string.format("Zera UI Z'en: target=%s (%s), set=%s, method=%s. Effects: ID, duration, type, status, mine, Cooldowns/ExoY.",
        tag,tostring(GetUnitName and GetUnitName(tag) or "?"),s and "equipped" or "not equipped/enabled",method))
    local count=0
    for i=1,GetNumBuffs(tag) or 0 do
        local name,start,finish,_,_,_,_,_,abilityType,statusType,id,_,mine=GetUnitBuffInfo(tag,i)
        if id==126597 then marked=true end
        if type(start)=="number" and type(finish)=="number" and finish>start or zenDot(start,finish,abilityType,mine,"Cooldowns") then
            count=count+1
            local counted=zenDot(start,finish,abilityType,mine,method)
            if counted then observed=observed+1 end
            local duration=type(start)=="number" and type(finish)=="number" and string.format("%.1fs",finish-start) or "?"
            d(string.format("%s [%s] %s type=%s status=%s mine=%s %s/%s",tostring(name or "?"),tostring(id),duration,tostring(abilityType),tostring(statusType),tostring(mine),
                tostring(zenDot(start,finish,abilityType,mine,"Cooldowns")),tostring(zenDot(start,finish,abilityType,mine,"ExoY"))))
        end
    end
    if count==0 then d("Zera UI Z'en: no timed effects on the target."); end
    d(string.format("Zera UI Z'en: mark=%s, observed damage effects=%d (bonus capped at 5).",tostring(marked),observed))
end
function C:ReportGear()
    local supported,gear=scanGear()
    if not next(gear) then
        d("Zera UI gear: no item set data returned by ESO. Check equipped gear, then /zera sets refresh.")
        return
    end
    local ids={}
    for id in pairs(gear) do ids[#ids+1]=id end
    table.sort(ids)
    for _,id in ipairs(ids) do
        local g=gear[id]
        local rule=rowFor(id,g.name)
        local key=normalized(g.name)
        local status=rule and (supported[rule] and "TRACKABLE" or "NOT ENOUGH PIECES")
            or (catalog.passive[id] or key=="slimecraw" or key=="velothi ur-mage's amulet") and "NO TIMED PROC"
            or catalog.pending[key] and "NEEDS EFFECT ID (/zera sets probe)" or "NOT IN CATALOG"
        d(string.format("Zera UI gear: %s [%d] F:%d B:%d / %d | %s",g.name,id,g.body+g.front,g.body+g.back,g.required,status))
    end
end
