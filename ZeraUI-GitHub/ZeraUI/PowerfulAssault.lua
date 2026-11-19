-- Observe only confirmed personal Powerful Assault applications, not casts.
local P={}; P.__index=P
ZeraUIPowerfulAssault=P
local EVENT_NAME="ZeraUIPowerfulAssault"
local ID=61771
local SET_LINK="|H1:item:117098:364:50:26845:370:50:4:0:0:0:0:0:0:2049:25:0:1:0:130:0|h|h"
local SKILLS={[61503]=true,[61504]=true,[61505]=true,[61506]=true,[61507]=true,[61693]=true,
    [33376]=true,[40242]=true,[40255]=true,[61487]=true,[61491]=true,[61500]=true}
local BASE_SKILLS={61503,61505,61507,33376,40242,40255,61487,61491,61500}
for _,id in ipairs({63236,63238,63240,63243,63245,63247,63249,63252,63255,46440,46453,46466,
    63278,63281,63284,63287,63290,63293,63296,63299,63302}) do SKILLS[id]=true end
local NAMES={vigor="vigor",["echoing vigor"]="vigor",["resolving vigor"]="vigor",caltrops="caltrops",["razor caltrops"]="caltrops",
    ["anti-cavalry caltrops"]="caltrops",["magicka detonation"]="detonation",["inevitable detonation"]="detonation",["proximity detonation"]="detonation"}
-- Skill family per known ID; rank IDs fall back to the localized names.
local FAMILY={[61503]="vigor",[61504]="vigor",[61505]="vigor",[61506]="vigor",[61507]="vigor",[61693]="vigor",
    [33376]="caltrops",[40242]="caltrops",[40255]="caltrops",[61487]="detonation",[61491]="detonation",[61500]="detonation"}
local BASE_FAMILY={[61503]="vigor",[61505]="vigor",[61507]="vigor",[33376]="caltrops",[40242]="caltrops",[40255]="caltrops",
    [61487]="detonation",[61491]="detonation",[61500]="detonation"}
local function clean(s) return type(s)=="string" and s:gsub("%^.*$","") or "" end
local function lower(s) return clean(s):lower() end
-- Returns the Assault family ("vigor", "caltrops", "detonation", "trample")
-- or nil. Rank IDs of the known families count as their family.
function P.Family(slot,index,cat)
    local id=slot.abilityId
    if not id then return nil end
    if FAMILY[id] then return FAMILY[id] end
    local name=lower(GetSlotName and GetSlotName(index,cat))
    local abilityName=lower(GetAbilityName and GetAbilityName(id))
    if NAMES[name] or NAMES[abilityName] then return NAMES[name] or NAMES[abilityName] end
    if GetAbilityName and name~="" then
        for _,known in ipairs(BASE_SKILLS) do
            local localized=lower(GetAbilityName(known))
            if localized~="" and (name==localized or abilityName==localized) then return BASE_FAMILY[known] end
        end
    end
    local crafted=slot.abilityKey and tonumber(slot.abilityKey:match("^c:(%d+):"))
    if crafted then
        local grimoire=lower(GetCraftedAbilityDisplayName and GetCraftedAbilityDisplayName(crafted))
        if grimoire=="trample" or name:find("trample",1,true) or abilityName:find("trample",1,true) then return "trample" end
    end
    if SKILLS[id] then return "other" end
    return nil
end
function P.IsSkill(slot,index,cat) return P.Family(slot,index,cat)~=nil end

local BODY={"HEAD","CHEST","SHOULDERS","HAND","WAIST","LEGS","FEET","NECK","RING1","RING2"}
function P.HasSet()
    if not (GetItemLink and GetItemLinkSetInfo and BAG_WORN) then return false end
    local _,referenceName,_,_,_,referenceId=GetItemLinkSetInfo(SET_LINK,false)
    local function piece(slotName)
        local slot=_G["EQUIP_SLOT_"..slotName]; if not slot then return 0 end
        local link=GetItemLink(BAG_WORN,slot)
        if not link or link=="" then return 0 end
        local has,name,_,_,_,id=GetItemLinkSetInfo(link,false)
        if not has then return 0 end
        local matches=(referenceId and referenceId>0 and id==referenceId) or (referenceName and referenceName~="" and name==referenceName) or lower(name)=="powerful assault"
        if not matches then return 0 end
        local kind=GetItemEquipType and GetItemEquipType(BAG_WORN,slot) or GetItemLinkEquipType and GetItemLinkEquipType(link)
        return EQUIP_TYPE_TWO_HAND and kind==EQUIP_TYPE_TWO_HAND and 2 or 1
    end
    local body=0; for _,name in ipairs(BODY) do body=body+piece(name) end
    -- Never combine weapons from the two bars into a fictitious 5-piece set.
    return body>=5 or body+piece("MAIN_HAND")+piece("OFF_HAND")>=5 or body+piece("BACKUP_MAIN")+piece("BACKUP_OFF")>=5
end

function P.New() return setmetatable({records={},members={},tags={},size=1,gearDirty=true},P) end
function P:Recipient(tag,name)
    name=clean(name)
    if name~="" then return self.members[name] and name or nil end
    return self.tags[tag]
end
function P:Observe(change,tag,name,beginTime,endTime,source)
    if not self.listening or source~=COMBAT_UNIT_TYPE_PLAYER then return end
    local key=self:Recipient(tag,name); if not key then return end
    local old=self.records[key]
    if change==EFFECT_RESULT_FADED then
        if old and (not endTime or endTime==0 or endTime>=old-.05) then self.records[key]=nil end
    elseif change==EFFECT_RESULT_GAINED or change==EFFECT_RESULT_UPDATED then
        if type(endTime)=="number" and endTime>GetGameTimeSeconds() then
            if not old or endTime>=old-.05 or (beginTime and beginTime>=old-0.05) then self.records[key]=endTime end
        end
    end
end
function P:Scan(tag,key)
    if not (GetNumBuffs and GetUnitBuffInfo) then return end
    for i=1,GetNumBuffs(tag) or 0 do
        local _,beginTime,endTime,_,_,_,_,_,_,_,id,_,mine=GetUnitBuffInfo(tag,i)
        if id==ID and mine==true then self:Observe(EFFECT_RESULT_UPDATED,tag,key,beginTime,endTime,COMBAT_UNIT_TYPE_PLAYER) end
    end
end
function P:RefreshRoster(recover)
    if not self.listening then return end
    local old=self.members
    local members,tags={},{}
    local function add(tag)
        local name=clean(GetUnitName and GetUnitName(tag))
        if name=="" then return end
        if not members[name] then members[name]=tag end
        tags[tag]=name
    end
    add("player")
    local groupSize=GetGroupSize and GetGroupSize() or 0
    if GetGroupUnitTagByIndex then for i=1,groupSize do
        local tag=GetGroupUnitTagByIndex(i); if tag and tag~="" then add(tag) end
    end end
    self.members,self.tags,self.size=members,tags,math.max(1,groupSize)
    for key in pairs(self.records) do if not members[key] then self.records[key]=nil end end
    for key,tag in pairs(members) do if recover or not old[key] then self:Scan(tag,key) end end
end
-- Whether the set is worn. Re-read when equipment changed (also while PA
-- tracking is off, so turning it back on never acts on old gear); fresh
-- forces a read before anything is removed because of the set.
function P:GearWorn(fresh)
    if fresh or self.gearDirty then self.hasGear=P.HasSet(); self.gearDirty=false end
    return self.hasGear
end
function P:Sync(wanted)
    if wanted and self.gearDirty then self:GearWorn() end
    local active=wanted and self.hasGear and EVENT_EFFECT_CHANGED and REGISTER_FILTER_ABILITY_ID and REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE
    if active and not self.listening then
        self.listening=true
        EVENT_MANAGER:RegisterForEvent(EVENT_NAME,EVENT_EFFECT_CHANGED,function(_,change,_,_,tag,beginTime,endTime,_,_,_,_,_,_,name,_,id,source)
            if id==ID then self:Observe(change,tag,name,beginTime,endTime,source) end
        end)
        EVENT_MANAGER:AddFilterForEvent(EVENT_NAME,EVENT_EFFECT_CHANGED,REGISTER_FILTER_ABILITY_ID,ID)
        EVENT_MANAGER:AddFilterForEvent(EVENT_NAME,EVENT_EFFECT_CHANGED,REGISTER_FILTER_SOURCE_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER)
        self:RefreshRoster(true)
    elseif not active and self.listening then
        EVENT_MANAGER:UnregisterForEvent(EVENT_NAME,EVENT_EFFECT_CHANGED)
        self.listening=false; self.records={}; self.members={}; self.tags={}
    end
end
function P:Reset()
    self.records={}; self.members={}; self.tags={}; self.gearDirty=true
end
function P:Get()
    if not self.listening then return 0,0,self.size end
    local now=GetGameTimeSeconds(); local count,first=0,nil
    for key,finish in pairs(self.records) do
        if finish<=now then self.records[key]=nil
        else count=count+1; if not first or finish<first then first=finish end end
    end
    return count,first and first-now or 0,self.size
end
