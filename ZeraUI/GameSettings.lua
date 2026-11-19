-- Two-way link between ESO's own interface settings (Settings > Combat) and
-- the matching Zera UI switches. ESO is the single source of truth: Zera
-- reads it on load and whenever it changes, and a Zera menu change writes it
-- back, so both menus always show the same value.
--   Buffs & Debuffs   Disable hides every Zera effect grid (Off Balance too);
--                     Automatic and Always Show both mean "on".
--   Attribute Bars    handled by ESO itself: Don't Show hides the native bars
--                     Zera styles, Automatic is kept visible by Zera.
ZeraUIGameSettings={}
local G=ZeraUIGameSettings

-- Built on first use: the constants only exist inside the game client.
local links
function G.Links()
    if links then return links end
    if not (SETTING_TYPE_BUFFS and BUFFS_SETTING_BUFFS_ENABLED_FOR_SELF) then return nil end
    links={
        {id=BUFFS_SETTING_BUFFS_ENABLED_FOR_SELF,keys={"effectSelfEnabled"}},
        {id=BUFFS_SETTING_DEBUFFS_ENABLED_FOR_SELF,keys={"effectSelfDebuffEnabled"}},
        {id=BUFFS_SETTING_DEBUFFS_ENABLED_FOR_TARGET,keys={"effectTargetDebuffEnabled"}},
        -- ESO: "show debuffs from others"; Zera: "only my target debuffs".
        {id=BUFFS_SETTING_DEBUFFS_ENABLED_FOR_TARGET_FROM_OTHERS,keys={"effectTargetDebuffMine"},invert=true},
        {id=BUFFS_SETTING_LONG_EFFECTS,keys={"effectLongEffects"}},
        -- One ESO switch for all four grids.
        {id=BUFFS_SETTING_PERMANENT_EFFECTS,keys={"effectSelfPermanent","effectSelfDebuffPermanent","effectTargetPermanent","effectTargetDebuffPermanent"}},
    }
    G.byKey={}
    for _,link in ipairs(links) do for _,key in ipairs(link.keys) do G.byKey[key]=link end end
    return links
end

local function readBool(id)
    if GetSetting_Bool then return GetSetting_Bool(SETTING_TYPE_BUFFS,id) end
    return tonumber(GetSetting(SETTING_TYPE_BUFFS,id))==1
end

-- Choice settings, shown as dropdowns in the Zera menu (no saved Zera key).
local function choices(kind)
    if kind=="buffs" then
        return {"Disable","Automatic","Always show"},
            {BUFF_DEBUFF_ENABLED_CHOICE_DONT_SHOW,BUFF_DEBUFF_ENABLED_CHOICE_AUTOMATIC,BUFF_DEBUFF_ENABLED_CHOICE_ALWAYS_SHOW},
            SETTING_TYPE_BUFFS,BUFFS_SETTING_ALL_ENABLED
    end
    return {"Don't show","Automatic","Always show"},
        {RESOURCE_BARS_SETTING_CHOICE_DONT_SHOW,RESOURCE_BARS_SETTING_CHOICE_AUTOMATIC,RESOURCE_BARS_SETTING_CHOICE_ALWAYS_SHOW},
        SETTING_TYPE_UI,UI_SETTING_SHOW_RESOURCE_BARS
end
function G.Available(kind)
    local _,values,settingType,id=choices(kind)
    return GetSetting and SetSetting and settingType~=nil and id~=nil and values[1]~=nil and values[3]~=nil
end
function G.Choices(kind) return (choices(kind)) end
function G.GetChoice(kind)
    local labels,values,settingType,id=choices(kind)
    if not G.Available(kind) then return labels[2] end
    local current=tonumber(GetSetting(settingType,id))
    for i,v in ipairs(values) do if v==current then return labels[i] end end
    return labels[2]
end
function G.SetChoice(kind,label)
    local labels,values,settingType,id=choices(kind)
    if not G.Available(kind) then return end
    for i,l in ipairs(labels) do
        if l==label then SetSetting(settingType,id,tostring(values[i])); return end
    end
end

function G.Attach(A)
    -- ESO -> Zera. Returns true when anything changed.
    function A:PullGameSettings()
        local list=G.Links()
        if not list or not GetSetting then return false end
        local s=self.settings
        local changed=false
        for _,link in ipairs(list) do
            local on=readBool(link.id)
            if link.invert then on=not on end
            for _,key in ipairs(link.keys) do
                if s[key]~=on then s[key]=on; changed=true end
            end
        end
        local disabled=BUFF_DEBUFF_ENABLED_CHOICE_DONT_SHOW~=nil and
            tonumber(GetSetting(SETTING_TYPE_BUFFS,BUFFS_SETTING_ALL_ENABLED))==BUFF_DEBUFF_ENABLED_CHOICE_DONT_SHOW or false
        if self.gameBuffsDisabled~=disabled then self.gameBuffsDisabled=disabled; changed=true end
        return changed
    end
    -- Zera -> ESO. Returns true if the key is linked (and was handled).
    function A:SetLinkedOption(key,value)
        local list=G.Links()
        local link=list and G.byKey[key]
        if not link then return false end
        local on=value and true or false
        for _,k in ipairs(link.keys) do self.settings[k]=on end
        if link.invert then on=not on end
        if SetSetting then
            SetSetting(SETTING_TYPE_BUFFS,link.id,on and "1" or "0")
            -- Turning a grid on while ESO has buffs disabled would show nothing.
            if value and key:match("Enabled$") and self.gameBuffsDisabled and BUFF_DEBUFF_ENABLED_CHOICE_AUTOMATIC then
                SetSetting(SETTING_TYPE_BUFFS,BUFFS_SETTING_ALL_ENABLED,tostring(BUFF_DEBUFF_ENABLED_CHOICE_AUTOMATIC))
                self.gameBuffsDisabled=false
            end
        end
        return true
    end
    function A:OnGameSettingChanged(settingType)
        if settingType~=SETTING_TYPE_BUFFS then return end
        if self:PullGameSettings() and self.effectHUD then
            self.effectHUD:ApplyConfig()
            if self.RefreshSettingsPanel then self:RefreshSettingsPanel() end
        end
    end
end
