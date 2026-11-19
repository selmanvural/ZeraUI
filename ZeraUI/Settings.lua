-- Standard ESO Settings > Addons panel (LibAddonMenu is a required dependency).
-- Lua 5.1/ESO uppercase does not implement Turkish dotted and dotless I.
-- Convert the six Turkish lowercase letters explicitly, then uppercase ASCII.
local function turkishTitle(value)
    if type(value)~="string" then return value end
    value=value:gsub("i","İ"):gsub("ı","I"):gsub("ç","Ç"):gsub("ğ","Ğ"):gsub("ö","Ö"):gsub("ş","Ş"):gsub("ü","Ü")
    return (value:gsub("[a-z]",string.upper))
end

function ZeraUIRegisterSettings(A)
    local LAM=LibAddonMenu2
    if not LAM or not LAM.RegisterAddonPanel or not LAM.RegisterOptionControls then return false,"LibAddonMenu-2.0 r40+ is required." end
    if A.settingsRegistered then return true end
    local turkish=A.settings.menuLanguage=="tr"
    local function tr(v) return turkish and ZeraUITranslate(v) or v end
    local function translateChoices(option,values)
        if not turkish then option.choices=values; return end
        local labels,changed={},false
        for i,v in ipairs(values) do labels[i]=tr(v); changed=changed or labels[i]~=v end
        option.choices=changed and labels or values
        option.choicesValues=changed and values or nil
    end
    local PRIMARY,BACKUP=HOTBAR_CATEGORY_PRIMARY,HOTBAR_CATEGORY_BACKUP
    local T=ZeraUITracker
    local name="ZeraUISettingsPanel"
    local draft={slot="Front 1",category=PRIMARY,index=1,entry="1 - Main",effect="",duration="",mode="auto",message="",result=1}
    local function entryIndex() return tonumber(draft.entry:sub(1,1)) end
    local panel=A.settingsPanel or LAM:RegisterAddonPanel(name,{
        type="panel",name="Zera UI",displayName="|cE9C46AZera|r |cFFF4DCUI|r",
        author="|cE9C46AZerakthion|r",version="1.0.0",slashCommand="/zeraset",
        registerForRefresh=true,registerForDefaults=true,
    })
    A.settingsPanel=panel
    local function refresh()
        if CALLBACK_MANAGER then CALLBACK_MANAGER:FireCallbacks("LAM-RefreshPanel",panel) end
    end
    local function attributeLayoutChoices()
        return A.settings.attrCustomSkin and {"Pyramid","Stacked","Native"} or {"Pyramid","Native"}
    end
    local attributeLayoutOption={type="dropdown",name="Layout",reference="ZeraUIAttributeLayoutDropdown",
        choices=attributeLayoutChoices(),tooltip="Stacked is available only with Cast Classic. Switching layouts resets their position.",
        getFunc=function() return A.settings.attrLayout end,setFunc=function(v) A:SetAttributeLayout(v); refresh() end}
    local function updateAttributeLayoutChoices()
        translateChoices(attributeLayoutOption,attributeLayoutChoices())
        local dropdown=_G[attributeLayoutOption.reference]
        if dropdown and dropdown.UpdateChoices then
            dropdown:UpdateChoices(attributeLayoutOption.choices,attributeLayoutOption.choicesValues)
            if dropdown.UpdateValue then dropdown:UpdateValue() end
        end
        refresh()
    end
    local function loadSlot(value)
        draft.slot=value or draft.slot
        local bar,index=draft.slot:match("^(%a+) (%w+)$")
        draft.category=bar=="Back" and BACKUP or PRIMARY
        draft.index=index=="Ult" and 6 or tonumber(index) or 1
        local key,id=T.IdentifySlot(draft.index+2,draft.category)
        draft.key=key
        local rule=T and A.tracker:RuleFor(key,id,entryIndex())
        draft.effect=rule and tostring(rule.effect) or ""
        draft.duration=rule and tostring(rule.duration) or ""
        draft.mode=rule and rule.mode or "auto"
        local proc=key and A.tracker:GetProcRule(key,id)
        draft.proc=proc and tostring(proc) or ""
        draft.message=""
    end
    -- Settings changes are applied once per frame: dragging a slider or the
    -- panel's "Reset to defaults" (one setter per control) costs a single
    -- refresh instead of one per call. vabKey links a control to its saved
    -- key for defaults and dependencies.
    local queued={}
    local function soon(id,fn)
        if queued[id] then return end
        queued[id]=true
        local run=function() queued[id]=nil; fn() end
        if zo_callLater then zo_callLater(run,1) else run() end
    end
    local function applyHUD() soon("hud",function() A:ApplySettings() end) end
    local function toggle(label,key,tooltip)
        return {type="checkbox",name=label,tooltip=tooltip,vabKey=key,
            getFunc=function() return A.settings[key] end,
            setFunc=function(v) A.settings[key]=v; applyHUD() end}
    end
    local function slider(label,key,min,max,step,tooltip)
        return {type="slider",name=label,min=min,max=max,step=step,decimals=step<1 and 2 or 0,tooltip=tooltip,vabKey=key,
            getFunc=function() return A.settings[key] end,
            setFunc=function(v) A.settings[key]=v; applyHUD() end}
    end
    local function picker(label,key)
        return {type="colorpicker",name=label,vabKey=key,
            getFunc=function() local c=A.settings[key]; return c[1],c[2],c[3],c[4] or 1 end,
            setFunc=function(r,g,b,a) A.settings[key]={r,g,b,a or 1}; applyHUD() end}
    end
    local function cornerSlider(label,key,tip)
        local isSize=key=="extraLeftSize" or key=="extraRightSize"
        local option=slider(label,key,isSize and 10 or -32,isSize and 22 or 32,1,tip)
        option.reference="ZeraUICornerSlider"..key
        option.setFunc=function(value)
            A.settings[key]=value
            if isSize then applyHUD() else A:RefreshCornerTimerPositions() end
            local control=_G[option.reference]
            if control and not control:IsHidden() then A:PreviewCornerTimers(control) end
        end
        return option
    end
    local function setOption(key,v)
        A.settings[key]=v; soon("sets",function() A.setCooldowns:ApplyConfig() end)
    end
    local function setToggle(label,key,tooltip)
        return {type="checkbox",name=label,tooltip=tooltip,vabKey=key,getFunc=function() return A.settings[key] end,setFunc=function(v) setOption(key,v) end}
    end
    local function setSlider(label,key,min,max,step,tooltip)
        return {type="slider",name=label,min=min,max=max,step=step,decimals=step<1 and 2 or 0,tooltip=tooltip,vabKey=key,
            getFunc=function() return A.settings[key] end,setFunc=function(v) setOption(key,v) end}
    end
    local function setPicker(label,key)
        return {type="colorpicker",name=label,vabKey=key,getFunc=function() return unpack(A.settings[key]) end,
            setFunc=function(r,g,b,a) setOption(key,{r,g,b,a or 1}) end}
    end
    local function setDropdown(label,key,choices,tooltip)
        return {type="dropdown",name=label,choices=choices,tooltip=tooltip,vabKey=key,
            getFunc=function() return A.settings[key] end,setFunc=function(v) setOption(key,v); refresh() end}
    end
    -- Effect-only settings do not refresh action-slot bindings or gear scans.
    -- Switches linked to ESO's Settings > Combat are written there too (GameSettings.lua).
    local function effectOption(key,v)
        if not (A.SetLinkedOption and A:SetLinkedOption(key,v)) then A.settings[key]=v end
        soon("effects",function() A.effectHUD:ApplyConfig() end)
    end
    local function effectToggle(label,key,tooltip)
        return {type="checkbox",name=label,tooltip=tooltip,vabKey=key,getFunc=function() return A.settings[key] end,setFunc=function(v) effectOption(key,v) end}
    end
    local function effectSlider(label,key,min,max,step,tooltip)
        return {type="slider",name=label,min=min,max=max,step=step,tooltip=tooltip,vabKey=key,
            getFunc=function() return A.settings[key] end,setFunc=function(v) effectOption(key,v) end}
    end
    local function effectDropdown(label,key,choices)
        return {type="dropdown",name=label,choices=choices,vabKey=key,getFunc=function() return A.settings[key] end,setFunc=function(v) effectOption(key,v) end}
    end
    local function effectPicker(label,key)
        return {type="colorpicker",name=label,vabKey=key,getFunc=function() return unpack(A.settings[key]) end,setFunc=function(r,g,b,a) effectOption(key,{r,g,b,a or 1}) end}
    end
    local function effectGridOptions(prefix,label,debuff,target)
        local fonts=A:FontChoices(); table.insert(fonts,1,"HUD font")
        local opts={
            effectToggle("Enable "..label,prefix.."Enabled","Linked to the matching switch in ESO's Settings > Combat > Buffs & Debuffs. Target Buffs has no ESO switch and only follows Disable."),
            effectToggle("Lock "..label.." position",prefix.."Locked","Unlock to drag with the chat cursor. Edit Mode always permits moving this widget."),
            effectToggle(label.." permanent effects",prefix.."Permanent","Include effects without a countdown. This can add many icons. Linked to ESO's Permanent Effects switch, so it applies to all four grids."),
            effectSlider(label.." icons per row",prefix.."Columns",1,16,1,"1 = vertical, 6 = six per row, 8 = eight per row. With Single Row enabled, icons never wrap."),
            effectDropdown(label.." horizontal growth",prefix.."Grow",{"Right to left","Left to right","Center"}),
            effectToggle(label.." single row",prefix.."SingleRow","Never create a second row. All visible effects grow horizontally beyond the column setting if necessary."),
            effectDropdown(label.." sort order",prefix.."Sort",{"Shortest first","Game order"}),
            effectPicker(label..(debuff and " highlight and fill color" or " fill color"),prefix.."Color"),
            effectSlider(label.." icon size (pixels)",prefix.."Size",20,100,1),
            effectSlider(label.." icon gap",prefix.."Gap",0,20,1),
            effectDropdown(label.." font family",prefix.."Font",fonts),
            effectDropdown(label.." font outline",prefix.."Outline",{"HUD outline","thick-outline","outline","thin-outline","normal","shadow","soft-shadow-thin","soft-shadow-thick"}),
            effectSlider(label.." timer font scale",prefix.."FontSize",12,48,1,"Uses action-bar font and outline, scaled to the icon size."),
            effectSlider(label.." stack font scale",prefix.."StackSize",10,30,1),
            effectToggle(label.." show stacks",prefix.."Stacks"),
            effectToggle(label.." countdown fill",prefix.."Fill"),
            effectToggle(label.." expiry flash",prefix.."Flash"),
            effectSlider(label.." flash threshold (seconds)",prefix.."FlashSeconds",1,10,1),
        }
        if debuff then table.insert(opts,3,effectToggle("Highlight "..label,prefix.."HighlightDebuffs","Colored frame, timer and stronger countdown fill.")) end
        if target then table.insert(opts,3,effectToggle("Only my "..label:lower(),prefix.."Mine",prefix=="effectTargetDebuff" and
            "Exclude effects cast by other players. Off Balance still tracks all sources. Linked to ESO's Target Debuffs > From Others (reversed)." or
            "Exclude effects cast by other players. Off Balance still tracks all sources.")) end
        return opts
    end
    local setFonts=A:FontChoices(); table.insert(setFonts,1,"HUD font")
    local setChoices,setKeys=A.setCooldowns:CatalogChoices()
    local selectedSet=setChoices[1]
    local setChoiceOption={type="dropdown",name="Select set",reference="ZeraUISetFilterDropdown",choices=setChoices,scrollable=true,
        getFunc=function() return selectedSet end,setFunc=function(v) selectedSet=v; refresh() end}
    local function refreshSetChoices()
        local oldKey=setKeys[selectedSet]
        setChoices,setKeys=A.setCooldowns:CatalogChoices()
        if oldKey then for label,key in pairs(setKeys) do if key==oldKey then selectedSet=label; break end end end
        if not setKeys[selectedSet] then selectedSet=setChoices[1] end
        setChoiceOption.choices=setChoices
        local dropdown=_G[setChoiceOption.reference]
        if dropdown and dropdown.UpdateChoices then dropdown:UpdateChoices(setChoices); if dropdown.UpdateValue then dropdown:UpdateValue() end end
        refresh()
    end
    local function setOverride(label,field,min,max,tooltip)
        return {type="slider",name=label,min=min,max=max,step=1,tooltip=tooltip,
            getFunc=function() local key=setKeys[selectedSet]; local override=key and A.settings.setCooldownOverrides[key]; return override and override[field] or 0 end,
            setFunc=function(v)
                local key=setKeys[selectedSet]; if not key then return end
                local override=A.settings.setCooldownOverrides[key] or {}; override[field]=v~=0 and v or nil
                A.settings.setCooldownOverrides[key]=next(override) and override or nil
                A.setCooldowns:ApplyConfig()
            end}
    end
    local sounds={"None","ABILITY_SYNERGY_READY","ABILITY_ULTIMATE_READY","ABILITY_SLOTTED","ACHIEVEMENT_AWARDED","CHAMPION_POINT_GAINED","DUEL_START","DISPLAY_ANNOUNCEMENT"}
    local individualSounds={"Global"}; for _,sound in ipairs(sounds) do individualSounds[#individualSounds+1]=sound end
    local function selectedOverride()
        return A.settings.setCooldownOverrides[setKeys[selectedSet]] or {}
    end
    local function writeOverride(field,value)
        local key=setKeys[selectedSet]; if not key then return end
        local override=A.settings.setCooldownOverrides[key] or {}
        override[field]=value
        A.settings.setCooldownOverrides[key]=next(override) and override or nil
        A.setCooldowns:ApplyConfig()
    end
    local function overrideColor(label,field,globalKey)
        return {type="colorpicker",name=label,
            getFunc=function() return unpack(selectedOverride()[field] or A.settings[globalKey]) end,
            setFunc=function(r,g,b,a) writeOverride(field,{r,g,b,a or 1}) end}
    end
    local function overrideSound(label,field)
        return {type="dropdown",name=label,choices=individualSounds,
            getFunc=function() return selectedOverride()[field] or "Global" end,
            setFunc=function(v) if v=="Global" then writeOverride(field,nil) else writeOverride(field,v) end end}
    end
    local visual={slot="Front 1",category=PRIMARY,index=1,rule={},message=""}
    local function loadVisual(value)
        visual.slot=value or visual.slot
        local bar,index=visual.slot:match("^(%a+) (%d+)$")
        visual.category=bar=="Back" and BACKUP or PRIMARY
        visual.index=tonumber(index) or 1
        visual.key=T.IdentifyVisualSlot(visual.index+2,visual.category)
        visual.rule={}; visual.message=""
        local saved=visual.key and A.settings.skillVisualRules[visual.key]
        for k,v in pairs(saved or {}) do visual.rule[k]=v end
    end
    local function visualToggle(label,key)
        return {type="dropdown",name=label,choices={"Global","On","Off"},
            getFunc=function() local v=visual.rule[key]; return v==nil and "Global" or (v and "On" or "Off") end,
            setFunc=function(v) if v=="Global" then visual.rule[key]=nil else visual.rule[key]=v=="On" end end}
    end
    local function visualNumber(label,key,max,step,tooltip)
        return {type="slider",name=label,min=0,max=max,step=step,decimals=step<1 and 1 or 0,tooltip=tooltip,
            getFunc=function() return visual.rule[key] or 0 end,
            setFunc=function(v) visual.rule[key]=v>0 and v or nil end}
    end
    local function saveVisual(reset)
        local key=T.IdentifyVisualSlot(visual.index+2,visual.category)
        if not key or key~=visual.key then visual.message="Skill changed or empty; refresh selected skill first."; refresh(); return end
        local rule={}
        if not reset then for k,v in pairs(visual.rule) do rule[k]=v end end
        A.settings.skillVisualRules[key]=next(rule) and rule or nil
        A:ApplySettings(); loadVisual(); visual.message=reset and "Global defaults restored." or "Skill animation settings saved."; refresh()
    end
    local blacklistSlot="Front 1"
    local function blacklistKey()
        local bar,index=blacklistSlot:match("^(%a+) (%w+)$")
        return T.IdentifyVisualSlot(index=="Ult" and 8 or tonumber(index)+2,bar=="Back" and BACKUP or PRIMARY)
    end
    -- Blacklist / whitelist editor state (entries come from saved lists).
    local LIST_KEYS={["Hidden effects (blacklist)"]="effectBlacklist",["My whitelist"]="effectWhitelistSelf",["Target whitelist"]="effectWhitelistTarget"}
    local listUi={choice="Hidden effects (blacklist)",values={}}
    function listUi.key() return LIST_KEYS[listUi.choice] or "effectBlacklist" end
    function listUi.update()
        local list=A.settings[listUi.key()] or {}
        local labels,values={},{}
        for k in pairs(list) do
            local label=type(k)=="number" and string.format("%d  ·  %s",k,(GetAbilityName and GetAbilityName(k) or ""):gsub("%^.*$","")) or tostring(k)
            labels[#labels+1]=label; values[label]=k
        end
        table.sort(labels)
        listUi.values=values
        local control=_G.ZeraUIEffectListEntries
        if control and control.UpdateChoices then control:UpdateChoices(#labels>0 and labels or {"—"}) end
    end
    function listUi.summary()
        local n=0
        for _ in pairs(A.settings[listUi.key()] or {}) do n=n+1 end
        local tr=A.settings.menuLanguage=="tr"
        return tr and string.format("Bu listede %d kayıt var.",n) or string.format("%d entries in this list.",n)
    end
    local options={
        {type="description",text="|cEBC773ZERA UI|r  ·  v1.0.0\nCombat HUD  /  Appearance  /  Tracking"},
        {type="header",name="01  |  Quick setup"},
        {type="dropdown",name="Language / Dil",choices={"English","Türkçe"},
            tooltip="Applies after the UI is reloaded. / Arayüz yeniden yüklendikten sonra uygulanır.",
            getFunc=function() return A.settings.menuLanguage=="tr" and "Türkçe" or "English" end,
            setFunc=function(v) A.settings.menuLanguage=v=="Türkçe" and "tr" or "en" end,
            requiresReload=true},
        toggle("Enable Zera UI","enabled"),
        toggle("Hide ESO's original action bar","replaceNative","Native keybinds and casting remain available."),
        {type="description",text="While enabled, Zera UI turns ESO's Ability Bar Timers on and restores the previous value when disabled. If uninstalled while active, restore that ESO setting manually."},
        {type="button",name="Toggle HUD preview",tooltip="Inspect the HUD with sample values outside combat.",func=function() A:Command("preview") end,width="half"},
        {type="button",name="Unlock HUD / Edit Mode",tooltip="Move the HUD or individual widgets visually.",func=function() A:BeginEdit() end,width="half"},
        slider("HUD scale","scale",.5,1.6,.05),
        {type="header",name="02  |  Action bar"},
        {type="submenu",name="HUD positioning & edit mode",controls={
        {type="checkbox",name="Move HUD together (linked)",tooltip="On: drag any HUD element to move the entire addon. Off: drag each element independently.",
            getFunc=function() return A.settings.moveTogether end,setFunc=function(v) A.settings.moveTogether=v end},
        slider("Edit snap grid (pixels)","editSnap",0,20,1),
        {type="dropdown",name="Edit movement direction",choices={"Free","Horizontal","Vertical"},
            getFunc=function() return A.settings.editAxis end,setFunc=function(v) A.settings.editAxis=v end},
        }},
        {type="submenu",name="Skill layout & appearance",controls={
            {type="header",name="Spacing & size"},
            slider("Skill icon size","skillSize",36,96,1),
            slider("Horizontal skill spacing","gapX",0,20,1),
            slider("Vertical bar spacing","gapY",0,24,1),
            {type="header",name="Icon state & counters"},
            slider("Inactive icon desaturation","inactiveDesaturation",0,1,.05),
            slider("Inactive icon opacity","inactiveAlpha",.1,1,.05),
            toggle("Show active bar arrow","showArrow"),
            toggle("Show keybind labels","showHotkeys","Show Q, 1–5 and R labels without changing keybinds."),
            toggle("Show skill tooltips","showSkillTooltips","Show the native skill tooltip when hovering over either bar or ultimate in cursor mode."),
            toggle("Show stack counts","showStacks"),
            toggle("Show usage charges","showCharges","Separate counters for charges, placed traps, devices and multi-phase skills. They do not activate the stack threshold glow."),
            toggle("Stack count badge","stackBadge","Adds a beveled cyan badge; turns gold at the configured stack threshold."),
            toggle("Show green duration fill","showFill"),
            picker("Duration fill color / opacity","fillColor"),
            toggle("Glow for toggled skills","toggleGlow","Shows an active edge instead of the green fill. Also applies to Overload's ultimate ring."),
            slider("Toggle glow intensity","toggleGlowStrength",0,1,.05),
            {type="header",name="Availability"},
            toggle("Darken unusable skills","showUnavailable","Master switch for weapon compatibility, resource, corpse and valid-target checks."),
            toggle("Darken low-resource skills","darkenResource","Only confirmed magicka, stamina or health cost failures."),
            toggle("Darken corpse-required skills","darkenCorpse","Retain the last confirmed state of corpse skills on their own bar."),
            toggle("Darken skills without valid target","darkenTarget","Only strict unit-target abilities; self and ground skills ignore misleading target flags."),
            slider("Unusable skill brightness","unavailableTint",.1,.6,.05),
            slider("Unusable skill opacity","unavailableAlpha",.3,1,.05),
        }},
        {type="submenu",name="Necromancer: Nothing Wasted",controls={
            toggle("Show Nothing Wasted on Siphon","showNothingWasted","Separate passive stack and 12-second decay timer; supports both morphs and base skill."),
            toggle("Nothing Wasted decay warning","nwWarning","Gold loop before the passive decays, even on the inactive bar."),
            slider("Nothing Wasted warning seconds","nwWarnSeconds",.5,5,.5),
        }},
        {type="submenu",name="Font family & outline",controls={
        slider("Duration font size","timerSize",18,38,1),
        {type="dropdown",name="Font family",reference="ZeraUIFontDropdown",choices=A:FontChoices(),
            tooltip="ESO fonts work without setup. Rajdhani Bold and SemiBold require their respective .slug files; missing fonts fall back to Univers 67.",
            getFunc=function() return A.settings.fontFace end,
            setFunc=function(v) A.settings.fontFace=v; A.fontGeneration=(A.fontGeneration or 0)+1; A:ApplySettings(); refresh() end},
        {type="description",text=function() return A.fontStatus or "Default font: Univers 67 (built into ESO)." end},
        {type="dropdown",name="Duration outline",choices={"thick-outline","outline","thin-outline","normal","shadow","soft-shadow-thin","soft-shadow-thick"},
            tooltip="Thick-outline becomes a thinner outline on the small GCD title and countdown; all other styles apply unchanged.",
            getFunc=function() return A.settings.fontStyle end,
            setFunc=function(v) A.settings.fontStyle=v; A:ApplySettings() end},
        {type="button",name="Compare ESO native fonts",tooltip="Shows ESO and Rajdhani fonts at equal size. Missing Rajdhani falls back to Univers 67.",
            func=function() A:ToggleFontComparison() end},
        }},
        {type="submenu",name="Text sizes, colors & warning thresholds",controls={
            toggle("Color timers orange/red near expiration","warningColors","Orange at 3 seconds or less, red at 1 second or less by default."),
            slider("Stack font size","stackSize",10,28,1),
            slider("Secondary timer font size","extraSize",10,26,1),
            slider("Keybind font size","keySize",8,26,1),
            slider("Soon warning (seconds)","soonSeconds",1,10,.5),
            slider("Last warning (seconds)","lastSeconds",.1,3,.1),
            slider("Show decimals below (seconds)","decimalSeconds",0,15,.5),
            picker("Default timer color","normalColor"), picker("Soon warning color","soonColor"),
            picker("Final warning color","lastColor"), picker("Stack counter color","stackColor"),picker("Usage charge color","chargeColor"),
            picker("Second effect color","secondColor"),picker("Third effect color","thirdColor"),
        }},
        {type="submenu",name="Skill glow animations",controls={
            toggle("Gold cast / synergy animations","animations"),
            toggle("Skill cast flash","pressFlash","Show the gold flash when a skill is cast."),
            toggle("Pressed button effect","pressSink","The skill icon briefly sinks into its frame with a pale edge when you press it, so you can see which button you used."),
            toggle("Weapon bar transition animation","swapFade","Fade icon availability when changing weapon bars."),
            toggle("Gold flash when an effect expires","expiryGlow","Flash once when a tracked skill timer reaches zero or is removed."),
            {type="header",name="Continuous gold border"},
            toggle("Gold loop near expiration","expiryLoop","A bright gold light travels clockwise around the skill border while its main timer is about to expire."),
            slider("Gold loop warning (seconds)","loopSeconds",.2,5,.1),
            toggle("Gold loop at stack threshold","stackLoop","Keep the same gold border animation while the skill has at least the selected number of stacks."),
            slider("Gold loop stack threshold","loopStacks",2,10,1),
            slider("Gold loop revolution (ms)","loopPeriod",500,2500,50),
            toggle("Gold loop on inactive bar","loopInactive"),
            {type="header",name="Cast and expiration flash"},
            slider("Press flash duration (ms)","pressMs",100,1500,25),
            slider("Expiration flash duration (ms)","expiryMs",100,2000,25),
            slider("Glow intensity","glowStrength",0,1,.05),picker("Glow tint","glowColor"),
            slider("Interior flash intensity","burstStrength",0,1,.05),
            {type="button",name="Replay sample glow animations",func=function() A:ReplayVisualPreview() end},
        }},
        {type="submenu",name="Toggle Pulse Effect",controls={
            toggle("Repeat pulse while toggled on","togglePulse","A persistent glow with a gentle repeating pulse; does not replay the cast burst."),
            slider("Toggle pulse period (ms)","togglePulsePeriod",500,2500,50),picker("Toggle glow color","togglePulseColor"),
        }},
        {type="submenu",name="Per-skill animations & stack thresholds",controls={
            {type="description",text="Select a skill currently slotted on either bar. Overrides follow its ability ID and exact Scribing combination, not its slot. Global inherits the current defaults. The master animation switch still disables all gold effects. Banner uses toggle glow only; its transient aura stack count is not displayed."},
            {type="dropdown",name="Animation skill slot",choices={"Front 1","Front 2","Front 3","Front 4","Front 5","Back 1","Back 2","Back 3","Back 4","Back 5"},
                getFunc=function() return visual.slot end,setFunc=function(v) loadVisual(v); refresh() end},
            {type="description",text=function()
                local key,id=T.IdentifyVisualSlot(visual.index+2,visual.category)
                return key and (tostring(GetSlotName(visual.index+2,visual.category) or "Skill").." | Ability ID: "..id.."\n"..key..(key~=visual.key and "\nSkill changed: refresh before saving." or "")) or "No skill in this slot."
            end},
            visualToggle("Skill cast flash","pressFlash"),
            visualToggle("Skill expiration flash","expiryGlow"),
            visualToggle("Skill expiration gold loop","expiryLoop"),
            visualToggle("Skill stack gold loop","stackLoop"),
            visualToggle("Skill loop on inactive bar","loopInactive"),
            visualNumber("Skill stack threshold (0 = Global)","loopStacks",30,1,"The badge becomes gold and the stack loop triggers at this count. Set 0 to follow the global threshold."),
            visualNumber("Skill expiration warning (0 = Global)","loopSeconds",10,.1,"Seconds remaining before the gold border starts. Set 0 to follow the global duration warning."),
            {type="button",name="Save skill animations",func=function() saveVisual(false) end,width="half"},
            {type="button",name="Restore skill animation defaults",func=function() saveVisual(true) end,width="half"},
            {type="button",name="Refresh animation skill",func=function() loadVisual(); refresh() end},
            {type="description",text=function() return visual.message end},
        }},
        {type="submenu",name="Group buffs & target counts",controls={
            {type="description",text="|cEBC773Recipient count|r  ·  Allies your skill has affected, excluding yourself. Frost Cloak, Molten Weapons, group heals and other supported buffs use confirmed applications."},
            toggle("Show target count","showTargets","Counts distinct enemies or recipients of your supported heals, shields and group buffs."),
            toggle("Show count for one target","showSingleTarget","Show 1 as well as larger counts."),
            toggle("Show one group buff recipient","showSingleGroupBuff","Show 1 for supported group buffs even when the ordinary single-target counter is hidden. Yourself is not counted."),
            toggle("Group members only (friendly recipients)","groupRecipientsOnly","Exclude friendly recipients outside your group where the API identifies them. Enemy counts are unchanged."),
            {type="dropdown",name="Multi-target timer expiration",choices={"Last to expire","First to expire"},
                tooltip="Pick the first or last active recipient's expiration. Does not change the number of recipients or true stacks.",
                getFunc=function() return A.settings.targetExpireFirst and "First to expire" or "Last to expire" end,
                setFunc=function(v) A.settings.targetExpireFirst=v=="First to expire"; A:ApplySettings() end},
            {type="dropdown",name="Multi-target blacklist skill",choices={"Front 1","Front 2","Front 3","Front 4","Front 5","Front Ult","Back 1","Back 2","Back 3","Back 4","Back 5","Back Ult"},
                getFunc=function() return blacklistSlot end,setFunc=function(v) blacklistSlot=v; refresh() end},
            {type="checkbox",name="Hide target count for selected skill",tooltip="Saved by ability (including Scribing scripts), not by slot. Timers, stacks and charges are unaffected.",
                disabled=function() return blacklistKey()==nil end,
                getFunc=function() local key=blacklistKey(); return key and A.settings.multiTargetBlacklist[key]==true or false end,
                setFunc=function(v) local key=blacklistKey(); if key then A.settings.multiTargetBlacklist[key]=v and true or nil; A:ApplySettings() end end},
            slider("Target count font size","targetSize",10,22,1,"Long values automatically shrink to fit their half of the icon."),picker("Target count color","targetColor"),
        }},
        {type="submenu",name="Procs & class cooldowns",controls={
            toggle("Class ultimate-generation cooldowns","showUltimatePassives","Show estimated internal cooldowns above the action bar after supported class ultimate-generation passives trigger. Only matching combat events are registered."),
            toggle("Strike from the Shadows timer","showVampirePassive","Show the observed passive buff on Blood Frenzy and both morphs. The timer appears only while the buff is active."),
            {type="dropdown",name="Arcanist mastery timer location",choices={"Off","Fatecarver","Tentacular Dread","Both"},
                tooltip="Show observed Abyssal Emergence (A) and Fate Realigned (F) buff durations on the selected skill family. No timer is guessed when the buff is not observed.",
                getFunc=function() return A.settings.arcanistPassiveMode end,
                setFunc=function(v) A.settings.arcanistPassiveMode=v; A:ApplySettings() end},
            toggle("Enable proc highlight","procHighlight","Persistent glow while the selected player proc effect is active."),
            toggle("Pulse proc highlight","procPulse"),picker("Proc glow color","procColor"),
        }},
        {type="header",name="03  |  HUD widgets"},
        {type="submenu",name="Set cooldowns & procs",controls={
            {type="description",text="Automatically tracks complete gear sets on either weapon bar. Preview the widget while this menu is open."},
            toggle("Enable set cooldown tracker","setCooldownEnabled"),
            setToggle("Lock set widget position","setCooldownLocked","Unlock to drag the group with the chat cursor. Edit Mode always allows dragging."),
            setToggle("Show outside combat","setCooldownOutsideCombat"),
            setToggle("Show ready set icons","setCooldownReady"),
            setToggle("Show off-bar set icons","setCooldownOffBar"),
            setToggle("Show cooldown during active effects","setCooldownBoth"),
            setDropdown("Icon layout","setCooldownDirection",{"Vertical","Horizontal"}),
            setSlider("Set icon size (pixels)","setCooldownIconSize",24,128,1),
            setSlider("Set widget scale","setCooldownScale",.5,2,.05),
            setSlider("Set icon spacing","setCooldownGap",0,40,1),
            {type="button",name="Toggle sample icons",func=function()
                if not A.settings.setCooldownEnabled then A.settings.setCooldownEnabled=true; A:ApplySettings() end
                A.setCooldowns:ToggleDemo(); refresh()
            end},
            {type="button",name="Reset set widget position",func=function()
                A.settings.setCooldownX=A:DefaultSetting("setCooldownX"); A.settings.setCooldownY=A:DefaultSetting("setCooldownY"); A.setCooldowns:ApplyConfig(); refresh()
            end},
            {type="description",text="In gameplay: /zera sets preview for sample icons, /zera sets for supported equipped sets, /zera sets gear to diagnose piece counts and missing IDs. /zera sets probe learns Merciless Charge and Corpseburster IDs from real combat events during a 30-second test."},
        }},
        {type="submenu",name="Set appearance & text",controls={
            setDropdown("Game font for set cooldowns (performance)","setCooldownPerformanceFont",A:GameFontChoices(),"Off keeps the font below. An ESO font overrides it for the set widget. All fonts now use one label and native outlines, so this override no longer removes extra contour copies. Independent of buff/debuffs."),
            setDropdown("Set font family","setCooldownFont",setFonts),
            {type="button",name="Use Rajdhani set style",tooltip="Use the bundled Rajdhani Bold for set indicators and make secondary text easier to read. Your other HUD fonts stay unchanged.",
                func=function()
                    A.settings.setCooldownPerformanceFont="Off"; A.settings.setCooldownFont="Rajdhani Bold"
                    A.settings.setCooldownSecondarySize=math.max(16,tonumber(A.settings.setCooldownSecondarySize) or 16)
                    A.setCooldowns:ApplyConfig(); refresh()
                end},
            setDropdown("Set font outline","setCooldownOutline",{"HUD outline","thick-outline","outline","thin-outline","normal","shadow","soft-shadow-thin","soft-shadow-thick"}),
            setSlider("Set countdown font size","setCooldownFontSize",10,60,1),
            setSlider("Set countdown X offset","setCooldownTimerX",-40,40,1),
            setSlider("Set countdown Y offset","setCooldownTimerY",-40,40,1),
            setSlider("Set decimal countdown threshold","setCooldownDecimal",0,10,1,"0 = whole seconds; show tenths below this many seconds."),
            setToggle("Show set stacks & counts","setCooldownShowStacks"),
            setSlider("Set stack font size","setCooldownStackSize",8,40,1),
            setSlider("Set secondary timer font size","setCooldownSecondarySize",8,32,1),
            setToggle("Show set names","setCooldownNames"),
            setDropdown("Set name position","setCooldownNamePosition",{"Right","Left","Above","Below"}),
            setToggle("Set name background","setCooldownNameBg"),
            setSlider("Set name font size","setCooldownNameSize",8,28,1),
            setToggle("Set progress fill","setCooldownShowFill"),
            setToggle("Set glow effects","setCooldownShowGlow"),
            setToggle("Golden loop when a set can proc","setCooldownBorderAnimation","In combat, shows the skill-bar golden loop while a set's internal cooldown is over and it can proc again. Sets without a cooldown, or with one under 3 seconds, never loop."),
            setToggle("Golden fade-out on set proc","setCooldownProcFlash","Plays the skill-bar golden fade-out when a set procs, when a set without a cooldown starts, or when a resource or ultimate set reaches its threshold."),
            setToggle("Resource threshold glow","setCooldownResourceGlow","Fills the resource label of Coral Riptide, Bahsei's Mania and Martial Knowledge towards the full bonus. At the threshold it gets a gold edge with a light running around it."),
            setToggle("Set icon frame","setCooldownShowFrame"),
            setToggle("Desaturate cooldown / off-bar icons","setCooldownDesaturate"),
        }},
        {type="submenu",name="Set colors & transparency",controls={
            setToggle("Color set countdown by state","setCooldownColorTimer"),
            setToggle("Color set frame by state","setCooldownColorFrame"),
            setPicker("Set active color","setCooldownActiveColor"),setPicker("Set cooldown color","setCooldownCooldownColor"),
            setPicker("Set ready color","setCooldownReadyColor"),setPicker("Set resource value color","setCooldownValueColor"),
            setPicker("Set off-bar color","setCooldownOffBarColor"),setPicker("Set fixed countdown color","setCooldownTimerColor"),
            setPicker("Set stack color","setCooldownStackColor"),setPicker("Set secondary timer color","setCooldownSecondaryColor"),
            setPicker("Set name color","setCooldownNameColor"),
            setSlider("Set active opacity","setCooldownActiveAlpha",0,1,.05),
            setSlider("Set cooldown opacity","setCooldownCooldownAlpha",0,1,.05),
            setSlider("Set ready opacity","setCooldownReadyAlpha",0,1,.05),
            setSlider("Set resource value opacity","setCooldownValueAlpha",0,1,.05),
            setSlider("Set off-bar opacity","setCooldownOffBarAlpha",0,1,.05),
        }},
        {type="submenu",name="Individual set filters & sizes",controls={
            {type="description",text="Filters change which equipped set icons are displayed. Hidden sets retain their timers and can still provide bonuses such as Jorvuld. Normal and perfected variants share preferences."},
            setDropdown("Set filter mode","setCooldownFilterMode",{"All equipped","Hide selected","Only selected"}),
            setChoiceOption,
            {type="checkbox",name="Add selected set to filter list",getFunc=function() return A.settings.setCooldownFilter[setKeys[selectedSet]]==true end,
                setFunc=function(v) local key=setKeys[selectedSet]; if key then A.settings.setCooldownFilter[key]=v and true or nil; A.setCooldowns:ApplyConfig() end end},
            {type="description",text=function() local n=0; for _ in pairs(A.settings.setCooldownFilter) do n=n+1 end; return n.." selected set(s) in filter list." end},
            setOverride("Selected set icon size", "size",0,128,"0 = use global icon size. Values below 24 use 24 pixels."),
            setOverride("Selected set timer X offset","timerX",-40,40,"Added to the global timer offset."),
            setOverride("Selected set timer Y offset","timerY",-40,40,"Added to the global timer offset."),
            overrideColor("Selected set active color","activeColor","setCooldownActiveColor"),
            overrideColor("Selected set cooldown color","cooldownColor","setCooldownCooldownColor"),
            {type="button",name="Use global colors for selected set",func=function() writeOverride("activeColor",nil); writeOverride("cooldownColor",nil); refresh() end},
            overrideSound("Selected set proc sound","procSound"),
            overrideSound("Selected set ready sound","readySound"),
            {type="button",name="Refresh selectable sets",func=refreshSetChoices},
            {type="button",name="Clear set filter list",func=function() setOption("setCooldownFilter",{}); refresh() end},
            {type="button",name="Reset selected set overrides",func=function() local key=setKeys[selectedSet]; if key then A.settings.setCooldownOverrides[key]=nil; A.setCooldowns:ApplyConfig(); refresh() end end},
        }},
        {type="submenu",name="Set sounds & special mechanics",controls={
            setDropdown("Set proc sound","setCooldownProcSound",sounds),
            {type="button",name="Test set proc sound",func=function() A.setCooldowns:PlayAlert(A.settings.setCooldownProcSound) end},
            setDropdown("Set ready sound","setCooldownReadySound",sounds),
            {type="button",name="Test set ready sound",func=function() A.setCooldowns:PlayAlert(A.settings.setCooldownReadySound) end},
            setToggle("Z'en: focus single boss","setCooldownZenBoss"),
            setDropdown("Z'en: count method","setCooldownZenCountMode",{"Cooldowns","ExoY"},
                "Cooldowns counts every player-owned damage-type effect on the selected target, including short or untimed effects. ExoY requires a duration over one second and an active Z'en mark. Neither method guarantees every counted effect is a true DoT."),
            setToggle("Roaring Opportunist: predicted duration","setCooldownRODuration"),
            setToggle("Roaring Opportunist: affected recipients","setCooldownROCount"),
            setToggle("Pearls / Esoteric: resource percentage","setCooldownResourceValue"),
            setToggle("Pearls / Esoteric: proc count","setCooldownProcCount"),
        }},
        {type="submenu",name="Attribute bars (native ESO)",controls={
            {type="description",text="Uses the original ESO resource bars and shields. The glow setting below can hide resource effects; controls are released while ESO's HUD editor is open."},
            {type="dropdown",name="Attribute bars (ESO setting)",choices=ZeraUIGameSettings and ZeraUIGameSettings.Choices("attributes") or {"Don't show","Automatic","Always show"},
                tooltip="Same switch as ESO's Settings > Combat > Attribute Bars. Don't Show hides the bars everywhere; with Automatic Zera keeps them visible like Always Show.",
                disabled=function() return not (ZeraUIGameSettings and ZeraUIGameSettings.Available("attributes")) end,
                getFunc=function() return ZeraUIGameSettings and ZeraUIGameSettings.GetChoice("attributes") or "Automatic" end,
                setFunc=function(v) if ZeraUIGameSettings then ZeraUIGameSettings.SetChoice("attributes",v) end end},
            toggle("Attach native attribute bars","attrEnabled","Off: restore ESO's own layout, appearance and dynamic width."),
            {type="checkbox",name="Custom attribute bars (Cast Classic)",tooltip="Off: original ESO textures in Pyramid and Native. On: Cast Classic skin, including Stacked.",
                getFunc=function() return A.settings.attrCustomSkin end,setFunc=function(v) A.settings.attrCustomSkin=v; A:ApplySettings(); updateAttributeLayoutChoices() end},
            attributeLayoutOption,
            toggle("Move attributes individually","attrSplit","Off: the resource bars form one group. On: drag each bar separately in Zera UI Edit Mode."),
            slider("Bar scale","attrScale",.5,1.8,.05),slider("Bar width","attrWidth",100,300,1),slider("Gap between bars","attrGap",0,20,1),
            toggle("Hide native attribute glow","attrCleanGlow","Hide native stat-change, regeneration and resource warning visuals while keeping the low-health warning and shield information."),
            slider("Text size","attrTextSize",10,28,1,"Text is limited by the bar height and available width, including room for shield values. Bar scale enlarges the whole bar and its text."),
            slider("Text vertical offset","attrTextOffsetY",-10,10,1,"Moves the resource numbers up (negative) or down (positive) inside the bars. Rajdhani is centered automatically; use this only for fine adjustment."),
            {type="dropdown",name="Attribute font",choices=(function() local f={"HUD font"}; for _,v in ipairs(A:FontChoices()) do f[#f+1]=v end; return f end)(),getFunc=function() return A.settings.attrFont end,setFunc=function(v) A.settings.attrFont=v; A:ApplySettings() end},
            {type="dropdown",name="Attribute text outline",choices={"thick-outline","outline","thin-outline","normal","shadow","soft-shadow-thin","soft-shadow-thick"},getFunc=function() return A.settings.attrOutline end,setFunc=function(v) A.settings.attrOutline=v; A:ApplySettings() end},
            {type="dropdown",name="Value format",choices={"Short","Full","Full / Max"},choicesTooltips={"26.3k","26320","26320 / 30000"},getFunc=function() return A.settings.attrFormat end,setFunc=function(v) A.settings.attrFormat=v; A:ApplySettings() end},
            toggle("Show percentage next to value","attrPercent","Centers the value and percentage together, e.g. 19.7k 100%."),
            toggle("Show damage shield value","attrShieldValue","Shows the remaining shield in blue beside health, e.g. 19.7k (8.4k) 100%."),
            toggle("Red text at 25% or lower","attrLowWarning","With clean resource visuals enabled, only health turns red. Otherwise applies to all three resources."),
            {type="button",name="Use reference pyramid",tooltip="Equal 237-unit bars, centered health, 2-unit seams, centered short numbers and percentages. Restores the reference pyramid position and retains the selected font.",func=function()
                local s=A.settings
                s.attrLayout,s.attrSplit,s.attrWidth,s.attrScale,s.attrGap="Pyramid",false,237,1,2
                s.attrFormat,s.attrPercent,s.attrTextSize,s.attrCleanGlow="Short",true,16,true
                A:ResetAttributePositions()
                A:ApplySettings(); refresh()
            end},
            {type="button",name="Reset attribute positions",func=function() A:ResetAttributePositions(); A:ApplySettings(); refresh() end,width="half"},
        }},
        {type="submenu",name="Ultimate meters",controls={
            toggle("Pulse when ultimate is ready","ultimateReadyGlow","Continuous metallic gold pulse when you have enough ultimate. Active Overload takes priority with its own rotating lightning ring."),
            toggle("Metallic ring bloom","ringBloom","Extra soft glow when the ultimate or potion is ready, or while an ultimate effect is active. Charge and active effect remain independent."),
            toggle("Show ultimate active duration","showUltDuration","Shows actual active effect time, separate from your current ultimate points."),
            toggle("Show inactive ultimate","showBackUlt"),toggle("Show ultimate costs","showUltCost"),
            slider("Ultimate size","ultScale",.5,1.8,.05),
            slider("Ultimate points font","ultValueSize",12,36,1),slider("Ultimate cost font","ultCostSize",10,32,1),
            slider("Ultimate duration font","ultDurationSize",10,32,1),
            slider("Ultimate duration Y offset","ultDurationOffset",-35,20,1),
            picker("Ultimate ring color","ultimateColor"),picker("Active ultimate ring color","activeUltColor"),
            picker("Affordable ultimate cost color","readyColor"),picker("Unaffordable ultimate cost color","unreadyColor"),
        }},
        {type="submenu",name="Potion / quickslot",controls={
            toggle("Show potion / quickslot meter","showQuickslot"),
            slider("Quickslot size","quickScale",.5,1.8,.05),slider("Quickslot timer font","quickTimerSize",12,36,1),
            slider("Potion count font size","quickCountSize",8,24,1,"The count has a bounded size to keep it readable and prevent overlap."),
            {type="dropdown",name="Potion count position",vabKey="quickCountPosition",choices={"Bottom","Top","Left","Top left","Top right"},
                getFunc=function() return A.settings.quickCountPosition end,
                setFunc=function(v) A.settings.quickCountPosition=v; applyHUD() end},
            picker("Quickslot ring color","quickColor"),
        }},
        {type="submenu",name="Cast / channel / global cooldown bar",controls={
            toggle("Show global cooldown bar","showGCD","Master switch for the cast, channel and GCD widget."),
            toggle("Show instant skill global cooldown","castShowGCD"),
            toggle("Show channeled abilities","castShowChannels","Uses the current ability's channel time instead of the 1s global cooldown. Meditate shows elapsed time."),
            toggle("Show cast-time abilities","castShowHardcasts"),
            slider("GCD size","castScale",.5,1.8,.05),slider("GCD font size","castFontSize",10,28,1),
            slider("GCD countdown font size","castTimeSize",10,28,1),
            picker("GCD fill tint","castColor"),picker("Channel fill tint","channelColor"),
        }},
        {type="submenu",name="Synergy appearance & animations",controls={
            toggle("Show synergy alert","showSynergy"),
            {type="dropdown",name="Synergy disappearance",choices={"Instant","Fade","Flash + fade"},
                tooltip="Flash requires a confirmed supported synergy use. The master animation switch disables fade and flash.",
                getFunc=function() local s=A.settings; return s.synergyInstantHide and "Instant" or (s.synergyPressFlash and s.synergyAnimations and "Flash + fade" or "Fade") end,
                setFunc=function(v) local s=A.settings; s.synergyInstantHide=v=="Instant"; s.synergyAnimations=v~="Instant"; s.synergyPressFlash=v=="Flash + fade"; A:ApplySettings() end},
            toggle("Show synergy name","synergyName"),toggle("Show synergy key","synergyShowKey"),
            {type="editbox",name="Synergy key label",getFunc=function() return A.settings.synergyKey end,setFunc=function(v) A.settings.synergyKey=v; A:ApplySettings() end},
            slider("Synergy size","synergyScale",.5,1.8,.05),slider("Synergy name font","synergyTextSize",10,28,1),
            slider("Synergy key font","synergyKeySize",10,26,1),slider("Synergy opacity","synergyOpacity",.1,1,.05),
            slider("Fade in (ms)","synergyFadeIn",30,1000,10),slider("Fade out (ms)","synergyFadeOut",30,1000,10),
            {type="button",name="Preview synergy appearance",func=function()
                if not A.preview then A:Command("preview") else A:FadeSynergy(true,true); A:FlashSynergy() end
            end},
        }},
        {type="header",name="04  |  Advanced"},
        {type="submenu",name="PA Tracker",controls={
            {type="description",text="Powerful Assault tracks your own recipients across both bars. Each member expires independently; delayed second casts are supported."},
            toggle("Enable PA tracker","paEnabled"),
            toggle("PA on Vigor","paOn_vigor","Vigor, Echoing Vigor and Resolving Vigor. Skills with PA on can't get their own timers in the tracking window."),
            toggle("PA on Caltrops","paOn_caltrops","Caltrops, Razor Caltrops and Anti-Cavalry Caltrops."),
            toggle("PA on Magicka Detonation","paOn_detonation","Magicka, Inevitable and Proximity Detonation."),
            toggle("PA on Trample","paOn_trample","The Trample scribing skill."),
            {type="button",name="Open PA visual editor",func=function() A:OpenPAEditor() end},
            toggle("PA show timer","paShowTime"),toggle("PA show recipient count","paShowCount"),
            toggle("PA show group fraction","paFraction","Show 9/12 rather than 9."),toggle("PA metallic badges","paBadge"),
            {type="description",text="Use the PA visual editor to position the timer and recipient badges on the skill bar."},
        }},
        {type="submenu",name="PA fine tuning",controls={
            {type="header",name="Quick swaps"},
            {type="button",name="Swap PA timer and count",func=function() A:SwapPABadges(); refresh() end},
            {type="button",name="Swap skill timer and PA timer",func=function() A:SwapPABadges("Main","Time"); refresh() end},
            {type="button",name="Swap skill timer and PA count",func=function() A:SwapPABadges("Main","Count"); refresh() end},
            {type="description",text="Position settings apply only while PA is active. Font size 0 uses the normal large skill font in the center. The normal layout returns automatically when PA ends."},
            {type="header",name="Skill timer"},
            slider("PA skill timer X","paMainX",0,64,1),slider("PA skill timer Y","paMainY",0,64,1),slider("PA skill timer font size","paMainSize",0,40,1),
            {type="header",name="PA timer"},
            slider("PA timer X","paTimeX",0,64,1),slider("PA timer Y","paTimeY",0,64,1),slider("PA timer font size","paTimeSize",0,40,1),picker("PA timer color","paTimeColor"),
            {type="header",name="PA recipients"},
            slider("PA count X","paCountX",0,64,1),slider("PA count Y","paCountY",0,64,1),slider("PA count font size","paCountSize",0,40,1),picker("PA count color","paCountColor"),
            {type="button",name="Reset PA tracker settings",func=function() A:ResetPA(); refresh() end},
        }},
        {type="submenu",name="Advanced tracking engine",controls={
            toggle("Landslide / Inexorable Descent on Whip","showLandslide","L: shows the actual player buff stack independently of Seething Fury and Whip charges. Hidden when inactive."),
            toggle("External heal application count","showExternalCounts","E: counts distinct active effect slots from other players on yourself for supported Vigor and Regeneration morphs. It is not your recipient count or a guaranteed unique-caster count."),
        }},
        {type="submenu",name="Custom skill & proc tracking",controls={
            {type="description",text="Most skills need nothing here: Zera UI already reads the game's own timer, built-in effect IDs and phase timers (such as Ulfsild's Contingency and Resolving Vigor). Use the tracking window when a skill shows the wrong timer or none at all."},
            {type="description",text="How it works:  1) Open the window and click the skill on your bar.  2) Press Record and cast the skill 2-3 times on a target dummy.  3) The effects that came right after that skill are listed first; click Middle, Left or Right to use one.  4) Press Save timers."},
            {type="button",name="Open skill tracking window",func=function() A:OpenStudio() end},
            {type="description",text=function()
                local lines={}
                for key,list in pairs(A.settings.tracking or {}) do
                    if type(list)=="table" and list[1] then
                        local ids={}
                        for i,r in ipairs(list) do ids[i]=r.mode=="off" and "—" or tostring(r.effect) end
                        lines[#lines+1]=key.."  →  "..table.concat(ids,", ")
                    end
                end
                table.sort(lines)
                return #lines>0 and (A.settings.menuLanguage=="tr" and "Kendi takip kuralların:\n" or "Your own tracking rules:\n")..table.concat(lines,"\n")
                    or (A.settings.menuLanguage=="tr" and "Henüz kendi takip kuralın yok." or "You have no tracking rules of your own yet.")
            end},
            {type="button",name="Remove all my tracking rules",warning="Built-in tracking returns for every skill. This cannot be undone.",func=function()
                for key in pairs(A.settings.tracking) do A.tracker:ClearRule(key) end
                for key in pairs(A.settings.procRules) do A.settings.procRules[key]=nil end
                for key in pairs(A.settings.trackingPolicies) do A.settings.trackingPolicies[key]=nil end
                A:ApplySettings(); A:RefreshSlots(); refresh()
            end},
        }},
        {type="submenu",name="Reset appearance",controls={
            {type="description",text="Restores HUD colors, sizes, positioning and animations. Custom skill tracking rules remain intact."},
            {type="button",name="Reset appearance to defaults",func=function() A:ResetAppearance(); refresh() end,warning="Tracking rules are preserved."},
        }},
        {type="submenu",name="Buff and debuff appearance",controls={
            {type="description",text="Four independent buff/debuff groups. One effect snapshot per unit; each group has its own position, font, size, color and filter. Disabling a group hides it while leaving the other group available."},
            {type="dropdown",name="Buffs & debuffs (ESO setting)",choices=ZeraUIGameSettings and ZeraUIGameSettings.Choices("buffs") or {"Disable","Automatic","Always show"},
                tooltip="Same switch as ESO's Settings > Combat > Buffs & Debuffs. Disable hides every Zera effect grid, Off Balance included. Automatic and Always Show both keep them on.",
                disabled=function() return not (ZeraUIGameSettings and ZeraUIGameSettings.Available("buffs")) end,
                getFunc=function() return ZeraUIGameSettings and ZeraUIGameSettings.GetChoice("buffs") or "Automatic" end,
                setFunc=function(v) if ZeraUIGameSettings then ZeraUIGameSettings.SetChoice("buffs",v) end end},
            effectToggle("Long effects","effectLongEffects","Show effects that last longer than one minute. Same switch as ESO's Settings > Combat > Long Effects."),
            effectToggle("Show effects outside combat","effectOutsideCombat"),
            effectToggle("Hide matching native buff containers","effectHideNative","Only the corresponding enabled custom grid replaces its matching native container when available. If the native HUD still duplicates it, disable the native display in ESO Combat settings."),
            {type="dropdown",name="Game font for all buff/debuff grids (performance)",choices=A:GameFontChoices(),
                tooltip="Off keeps each grid's own font. An ESO font overrides all four grids and Off Balance. All fonts now use one label and native outlines, so this override no longer removes extra contour copies.",
                getFunc=function() return A.settings.effectPerformanceFont end,setFunc=function(v) effectOption("effectPerformanceFont",v); refresh() end},
            {type="button",name="Preview enabled effect grids",func=function() A.effectHUD:ToggleDemo() end},
        }},
        {type="submenu",name="Self Buffs",controls=effectGridOptions("effectSelf","Self buffs",false,false)},
        {type="submenu",name="Self Debuffs",controls=effectGridOptions("effectSelfDebuff","Self debuffs",true,false)},
        {type="submenu",name="Target Buffs",controls=effectGridOptions("effectTarget","Target buffs",false,true)},
        {type="submenu",name="Target Debuffs",controls=effectGridOptions("effectTargetDebuff","Target debuffs",true,true)},
        {type="submenu",name="Off Balance tracker",controls={
            {type="description",text="Separate icon for the current hostile target: bright green = active, red = immunity, gold = ready. Actual immunity effects take priority. Optional estimated immunity is marked with ~. Does not require OffBalanceTracker or the set module."},
            effectToggle("Enable Off Balance icon","offBalanceEnabled"),
            effectToggle("Lock Off Balance position","offBalanceLocked","Unlock to drag with chat cursor. Edit Mode always permits moving it."),
            effectToggle("Exclude Off Balance from target grid","offBalanceSeparate"),
            effectToggle("Show when Off Balance is ready","offBalanceReady"),
            effectToggle("Estimate missing Off Balance immunity","offBalanceEstimate","After an observed natural expiry on the same target, show a marked 15s fallback until the real immunity is available. Never transfers across targets."),
            effectSlider("Off Balance icon size (pixels)","offBalanceSize",20,100,1),
            effectSlider("Off Balance timer font scale","offBalanceFontSize",12,48,1),
            effectDropdown("Off Balance font family","offBalanceFont",setFonts),
            effectDropdown("Off Balance font outline","offBalanceOutline",{"HUD outline","thick-outline","outline","thin-outline","normal","shadow","soft-shadow-thin","soft-shadow-thick"}),
            effectToggle("Off Balance countdown fill","offBalanceFill"),
            effectPicker("Off Balance active color","offBalanceActiveColor"),
            effectPicker("Off Balance immunity color","offBalanceImmuneColor"),
            effectPicker("Off Balance ready color","offBalanceReadyColor"),
            effectToggle("Off Balance expiry flash","offBalanceFlash"),
            effectSlider("Off Balance flash threshold (seconds)","offBalanceFlashSeconds",1,10,1),
        }},
        {type="submenu",name="Hide & whitelist",controls={
            {type="description",text="Show the mouse cursor (default key: .) and hover over any buff or debuff icon to read its tooltip. Right-click the icon to hide it (blacklist) or add it to a whitelist. Grids set to whitelist only show nothing else."},
            effectToggle("Mouse tooltips & right-click menu","effectInteractive","Icons react to the mouse only while the cursor is shown and the grid is locked. Turn off if you never use the cursor over the HUD."),
            effectToggle("Self buffs: only whitelisted","effectSelfWhitelistOnly","Uses My whitelist."),
            effectToggle("Self debuffs: only whitelisted","effectSelfDebuffWhitelistOnly","Uses My whitelist."),
            effectToggle("Target buffs: only whitelisted","effectTargetWhitelistOnly","Uses Target whitelist."),
            effectToggle("Target debuffs: only whitelisted","effectTargetDebuffWhitelistOnly","Uses Target whitelist."),
            {type="dropdown",name="List to edit",choices={"Hidden effects (blacklist)","My whitelist","Target whitelist"},
                getFunc=function() return listUi.choice end,
                setFunc=function(v) listUi.choice=v; listUi.entry=nil; listUi.update(); refresh() end},
            {type="editbox",name="Add by ID or name",tooltip="An ability ID (e.g. 61665) or an exact effect name (e.g. Major Brutality). A name matches every effect with that name.",
                getFunc=function() return listUi.input or "" end,setFunc=function(v) listUi.input=v end},
            {type="button",name="Add to list",width="half",func=function()
                local text=tostring(listUi.input or ""):gsub("^%s+",""):gsub("%s+$","")
                if text=="" then return end
                local id=tonumber(text)
                A.effectHUD:SetListed(listUi.key(),id,not id and text or nil,true)
                listUi.input=""; listUi.update(); refresh()
            end},
            {type="dropdown",name="Entries",choices={"—"},reference="ZeraUIEffectListEntries",
                tooltip="Choose an entry, then press Remove selected.",
                getFunc=function() return listUi.entry or "—" end,setFunc=function(v) listUi.entry=v end},
            {type="button",name="Remove selected",width="half",func=function()
                local value=listUi.values[listUi.entry or ""]
                if value~=nil then A.settings[listUi.key()][value]=nil; A.effectHUD:ListsChanged() end
                listUi.entry=nil; listUi.update(); refresh()
            end},
            {type="description",text=function() return listUi.summary() end},
            {type="button",name="Clear this list",warning="Removes every entry from the selected list.",func=function()
                local list=A.settings[listUi.key()]
                for k in pairs(list) do list[k]=nil end
                A.effectHUD:ListsChanged(); listUi.entry=nil; listUi.update(); refresh()
            end},
        }},
    }
    -- Menu layout. Every control above keeps its saved key and callback;
    -- this block only arranges them into eight sections. Fine-tuning
    -- controls (milliseconds, intensities, opacities, X/Y offsets) are left
    -- out on purpose; ZeraUI.lua pins those values to their defaults.
    -- Positions are edited visually in Edit Mode and the PA editor.
    local byName,quick={},{}
    local inQuick=true
    for _,opt in ipairs(options) do
        if opt.type=="submenu" then byName[opt.name]=opt end
        if opt.name=="02  |  Action bar" then inQuick=false end
        if inQuick and opt.type~="header" then quick[#quick+1]=opt end
    end
    local used={}
    local function pick(section,label)
        for _,o in ipairs(assert(byName[section],section).controls) do
            if o.name==label then assert(not used[o],"Setting used twice: "..label); used[o]=true; return o end
        end
        error("Missing setting: "..section.." / "..label)
    end
    local function desc(section,n)
        local k=0
        for _,o in ipairs(assert(byName[section],section).controls) do
            if o.type=="description" then k=k+1; if k==n then used[o]=true; return o end end
        end
        error("Missing description: "..section.." #"..n)
    end
    local function all(section,skip)
        local list={}
        for _,o in ipairs(assert(byName[section],section).controls) do
            if not (skip and o.name and skip[o.name]) then assert(not used[o],"Setting used twice: "..tostring(o.name)); used[o]=true; list[#list+1]=o end
        end
        return list
    end
    local function header(label) return {type="header",name=label} end
    local function sub(title,controls) return {type="submenu",name=title,controls=controls} end
    local function concat(...)
        local list={}
        for _,part in ipairs({...}) do for _,o in ipairs(part) do list[#list+1]=o end end
        return list
    end
    -- One set of controls edits the selected effect area; each callback still
    -- goes through the original per-grid setter and its existing saved key.
    local areaNames={"Self Buffs","Self Debuffs","Target Buffs","Target Debuffs"}
    local areaSpecs={
        {"effectSelf","Self buffs",false,false},
        {"effectSelfDebuff","Self debuffs",true,false},
        {"effectTarget","Target buffs",false,true},
        {"effectTargetDebuff","Target debuffs",true,true},
    }
    local area=1
    local grids={}
    for i,spec in ipairs(areaSpecs) do grids[i]=effectGridOptions(spec[1],spec[2],false,false) end
    local areaControls={{type="dropdown",name="Edit effect area",choices=areaNames,
        tooltip="Select a group to edit. Each group retains its own independent settings.",
        getFunc=function() return areaNames[area] end,
        setFunc=function(v) for i,label in ipairs(areaNames) do if label==v then area=i; break end end; refresh() end}}
    for index,option in ipairs(grids[1]) do
        local item={}
        for key,value in pairs(option) do item[key]=value end
        item.name=item.name:gsub("Self buffs","Effect area")
        item.vabKey=nil
        item.getFunc=function(...) return grids[area][index].getFunc(...) end
        item.setFunc=function(...) return grids[area][index].setFunc(...) end
        areaControls[#areaControls+1]=item
    end
    areaControls[#areaControls+1]={type="checkbox",name="Highlight selected debuffs",
        tooltip="Available for debuff areas. Highlights debuffs with the selected color.",
        disabled=function() return not areaSpecs[area][3] end,
        getFunc=function() return A.settings[areaSpecs[area][1].."HighlightDebuffs"] end,
        setFunc=function(v) if areaSpecs[area][3] then effectOption(areaSpecs[area][1].."HighlightDebuffs",v) end end}
    areaControls[#areaControls+1]={type="checkbox",name="Only my selected target effects",
        tooltip="Available for target areas. Excludes effects cast by other players.",
        disabled=function() return not areaSpecs[area][4] end,
        getFunc=function() return A.settings[areaSpecs[area][1].."Mine"] end,
        setFunc=function(v) if areaSpecs[area][4] then effectOption(areaSpecs[area][1].."Mine",v) end end}

    local SK,TX,FN="Skill layout & appearance","Text sizes, colors & warning thresholds","Font family & outline"
    local GL,PA,PF="Skill glow animations","PA Tracker","PA fine tuning"
    local general=concat(quick,{
        pick("HUD positioning & edit mode","Move HUD together (linked)"),
        pick("HUD positioning & edit mode","Edit snap grid (pixels)"),
        pick(FN,"Font family"), desc(FN,1), pick(FN,"Compare ESO native fonts"),
        pick("Reset appearance","Reset appearance to defaults"),
    })
    local sections={
        {"02  |  Skill bar","Icons, timers, counters and availability",{
            sub("Layout",{
                pick(SK,"Skill icon size"),pick(SK,"Horizontal skill spacing"),pick(SK,"Vertical bar spacing"),
                pick(SK,"Show active bar arrow"),pick(SK,"Show keybind labels"),pick(TX,"Keybind font size"),
                pick(SK,"Show skill tooltips"),pick(SK,"Inactive icon desaturation"),pick(SK,"Inactive icon opacity"),
            }),
            sub("Timers & text",{
                pick(FN,"Duration font size"),pick(FN,"Duration outline"),
                pick(TX,"Color timers orange/red near expiration"),pick(TX,"Soon warning (seconds)"),
                pick(TX,"Last warning (seconds)"),pick(TX,"Show decimals below (seconds)"),
                pick(TX,"Default timer color"),pick(TX,"Soon warning color"),pick(TX,"Final warning color"),
                pick(TX,"Second effect color"),pick(TX,"Third effect color"),
                header("Corner timer"),
                cornerSlider("Lower-left timer font size","extraLeftSize","Long values automatically shrink to fit their half of the icon."),
                cornerSlider("Lower-left timer X","extraLeftX","Positive values move right; negative values move left."),
                cornerSlider("Lower-left timer Y","extraLeftY","Positive values move down. 0 restores the default vertical position."),
                cornerSlider("Lower-right timer font size","extraRightSize","Long values automatically shrink to fit their half of the icon."),
                cornerSlider("Lower-right timer X","extraRightX","Positive values move right; negative values move left."),
                cornerSlider("Lower-right timer Y","extraRightY","Positive values move down. 0 restores the default vertical position."),
                header("Several enemies"),
                toggle("Debuff timers follow your target","followTargetTimers","Your DoT/debuff timer shows the time left on the enemy you look at: another enemy shows its own time, an enemy without it shows nothing, and looking away keeps the last target's time. Per skill, the tracking window can switch to Soonest / Latest instead."),
                {type="checkbox",name="Keep the last target's timer when looking away",vabKey="followKeepLast",
                    tooltip="With no enemy under the crosshair (or with the cursor shown), keep counting down the last target's debuff timer.",
                    disabled=function() return A.settings.followTargetTimers==false end,
                    getFunc=function() return A.settings.followKeepLast~=false end,setFunc=function(v) A.settings.followKeepLast=v; applyHUD() end},
            }),
            sub("Counters & badges",{
                pick(SK,"Show stack counts"),pick(SK,"Show usage charges"),pick(SK,"Stack count badge"),
                pick(TX,"Stack font size"),pick(TX,"Stack counter color"),pick(TX,"Usage charge color"),
                slider("Target count font size","targetSize",10,22,1,"Long values automatically shrink to fit their half of the icon."),
                pick("Advanced tracking engine","External heal application count"),
                slider("Passive and auxiliary badge font size","cornerBadgeSize",10,24,1,
                    "Changes Vampire and Arcanist passive timers, Landslide and external-count text. Larger badges can overlap nearby UI."),
            }),
            sub("Fill & availability",{
                pick(SK,"Show green duration fill"),pick(SK,"Duration fill color / opacity"),pick(SK,"Glow for toggled skills"),
                pick(SK,"Darken unusable skills"),pick(SK,"Darken low-resource skills"),
                pick(SK,"Darken corpse-required skills"),pick(SK,"Darken skills without valid target"),
            }),
        }},
        {"03  |  Animations","Press feedback, gold effects and glows",{
            sub("Skill animations",{
                pick(GL,"Gold cast / synergy animations"),pick(GL,"Skill cast flash"),pick(GL,"Pressed button effect"),
                pick(GL,"Weapon bar transition animation"),
                pick(GL,"Gold flash when an effect expires"),pick(GL,"Glow tint"),pick(GL,"Replay sample glow animations"),
            }),
            sub("Gold border",{
                pick(GL,"Gold loop near expiration"),pick(GL,"Gold loop warning (seconds)"),
                pick(GL,"Gold loop at stack threshold"),pick(GL,"Gold loop stack threshold"),pick(GL,"Gold loop on inactive bar"),
            }),
            sub("Toggle & proc glow",{
                toggle("Glow for toggled skills","toggleGlow","Shows an active edge instead of the green fill. Also applies to Overload's ultimate ring."),
                pick("Toggle Pulse Effect","Repeat pulse while toggled on"),pick("Toggle Pulse Effect","Toggle glow color"),
                pick("Procs & class cooldowns","Enable proc highlight"),pick("Procs & class cooldowns","Pulse proc highlight"),
                pick("Procs & class cooldowns","Proc glow color"),
            }),
            sub("Other animations",{
                toggle("Pulse when ultimate is ready","ultimateReadyGlow","Continuous metallic gold pulse when you have enough ultimate. Active Overload takes priority with its own rotating lightning ring."),
                toggle("Metallic ring bloom","ringBloom","Extra soft glow when the ultimate or potion is ready, or while an ultimate effect is active. Charge and active effect remain independent."),
                setToggle("Golden loop when a set can proc","setCooldownBorderAnimation","In combat, shows the skill-bar golden loop while a set's internal cooldown is over and it can proc again. Sets without a cooldown, or with one under 3 seconds, never loop."),
                setToggle("Golden fade-out on set proc","setCooldownProcFlash","Plays the skill-bar golden fade-out when a set procs, when a set without a cooldown starts, or when a resource or ultimate set reaches its threshold."),
                toggle("Whip Off Balance warning animation","whipBalanceGlow","Show the animated gold warning while a supported Whip detects Off Balance."),
                toggle("Nothing Wasted decay warning","nwWarning","Gold loop before the passive decays, even on the inactive bar."),
                toggle("Enable synergy fade animation","synergyAnimations","Used when Synergy disappearance is set to Fade or Flash + fade, not Instant."),
                toggle("Synergy use flash","synergyPressFlash","Flash after a confirmed synergy use when instant hide is disabled."),
                effectToggle("Self buff expiry flash","effectSelfFlash"),
                effectToggle("Self debuff expiry flash","effectSelfDebuffFlash"),
                effectToggle("Target buff expiry flash","effectTargetFlash"),
                effectToggle("Target debuff expiry flash","effectTargetDebuffFlash"),
                effectToggle("Off Balance expiry flash","offBalanceFlash"),
            }),
        }},
        {"04  |  HUD widgets","Resource bars, ultimate, potion, cast bar and synergy",{
            sub("Resource bars",all("Attribute bars (native ESO)")),
            sub("Ultimate & potion",concat(all("Ultimate meters",{["Ultimate duration Y offset"]=true}),
                {header("Potion / quickslot")},all("Potion / quickslot"))),
            sub("Cast bar",all("Cast / channel / global cooldown bar")),
            sub("Synergy",all("Synergy appearance & animations",{["Synergy opacity"]=true,["Fade in (ms)"]=true,["Fade out (ms)"]=true})),
        }},
        {"05  |  Tracking","Group buffs, Powerful Assault and class mechanics",{
            sub("Group buffs & target counts",all("Group buffs & target counts")),
            sub("Powerful Assault",{
                desc(PA,1),pick(PA,"Enable PA tracker"),pick(PA,"PA on Vigor"),pick(PA,"PA on Caltrops"),
                pick(PA,"PA on Magicka Detonation"),pick(PA,"PA on Trample"),pick(PA,"Open PA visual editor"),
                pick(PA,"PA show timer"),pick(PA,"PA show recipient count"),pick(PA,"PA show group fraction"),
                pick(PA,"PA metallic badges"),pick(PF,"PA timer font size"),pick(PF,"PA count font size"),
                pick(PF,"PA timer color"),pick(PF,"PA count color"),desc(PA,2),pick(PF,"Reset PA tracker settings"),
            }),
            sub("Class mechanics",concat(
                {header("Vampire"),pick("Procs & class cooldowns","Strike from the Shadows timer"),
                 header("Arcanist"),pick("Procs & class cooldowns","Arcanist mastery timer location"),
                 header("Necromancer")},all("Necromancer: Nothing Wasted"),
                {header("Dragonknight"),pick("Advanced tracking engine","Landslide / Inexorable Descent on Whip"),
                 header("All classes"),pick("Procs & class cooldowns","Class ultimate-generation cooldowns")})),
        }},
        {"06  |  Sets","Set cooldowns, appearance, filters and sounds",{
            sub("Set tracking",concat(all("Set cooldowns & procs"),{header("Special mechanics")},
                all("Set sounds & special mechanics",{["Set proc sound"]=true,["Test set proc sound"]=true,["Set ready sound"]=true,["Test set ready sound"]=true}))),
            sub("Set appearance & colors",concat(
                all("Set appearance & text",{["Set countdown X offset"]=true,["Set countdown Y offset"]=true}),
                {header("Colors")},
                all("Set colors & transparency",{["Set active opacity"]=true,["Set cooldown opacity"]=true,["Set ready opacity"]=true,["Set resource value opacity"]=true,["Set off-bar opacity"]=true}))),
            sub("Set filters & sounds",concat(
                {header("Sounds"),pick("Set sounds & special mechanics","Set proc sound"),pick("Set sounds & special mechanics","Test set proc sound"),
                 pick("Set sounds & special mechanics","Set ready sound"),pick("Set sounds & special mechanics","Test set ready sound"),
                 header("Individual sets")},
                all("Individual set filters & sizes",{["Selected set timer X offset"]=true,["Selected set timer Y offset"]=true}))),
        }},
        {"07  |  Buffs & debuffs","Four effect areas and the Off Balance tracker",{
            sub("Buff & debuff general",all("Buff and debuff appearance")),
            sub("Effect areas",areaControls),
            sub("Hide & whitelist",all("Hide & whitelist")),
            sub("Off Balance tracker",all("Off Balance tracker")),
        }},
        {"08  |  Tools","Per-skill overrides, custom tracking and diagnostics",{
            sub("Per-skill animations & stack thresholds",all("Per-skill animations & stack thresholds")),
            sub("Skill tracking & effect IDs",all("Custom skill & proc tracking")),
        }},
    }
    -- Section icons come from ESO's own main-menu art.
    local SECTION_ICON={
        ["01"]="EsoUI/Art/MainMenu/menuBar_character_up.dds",
        ["02"]="EsoUI/Art/MainMenu/menuBar_skills_up.dds",
        ["03"]="EsoUI/Art/MainMenu/menuBar_collections_up.dds",
        ["04"]="EsoUI/Art/MainMenu/menuBar_champion_up.dds",
        ["05"]="EsoUI/Art/MainMenu/menuBar_group_up.dds",
        ["06"]="EsoUI/Art/MainMenu/menuBar_inventory_up.dds",
        ["07"]="EsoUI/Art/MainMenu/menuBar_journal_up.dds",
        ["08"]="EsoUI/Art/MainMenu/menuBar_help_up.dds",
    }
    local function sectionHeader(title)
        local h=header(title); h.vabRole="section"; h.vabIcon=SECTION_ICON[title:sub(1,2)]; return h
    end
    local ordered={sectionHeader("01  |  General")}
    for _,o in ipairs(general) do ordered[#ordered+1]=o end
    for _,section in ipairs(sections) do
        ordered[#ordered+1]=sectionHeader(section[1])
        ordered[#ordered+1]={type="description",text=section[2],vabSectionIntro=true}
        for _,item in ipairs(section[3]) do item.vabSection=section[1]:sub(1,2); ordered[#ordered+1]=item end
    end
    ordered[#ordered+1]={type="divider"}
    ordered[#ordered+1]={type="description",vabFooter=true,
        text="Zera UI 1.0.0  ·  /zera  ·  /zeraset  ·  Settings marked with a warning icon apply after a UI reload."}
    ordered[#ordered+1]={type="button",name="Reload UI",func=function() ReloadUI() end,width="half"}
    options=ordered

    ------------------------------------------------------------------------
    -- Menu conventions (applied to the arranged controls):
    -- a) every keyed control gets its default, so the panel reset works;
    -- b) a submenu's main switch comes first, followed by a divider, and its
    --    color pickers are gathered at the end under "Colors";
    -- c) settings that only matter when another one is on are greyed out
    --    (not hidden) and indented below it;
    -- d) everything except language and the main switch follows "Enable".
    ------------------------------------------------------------------------
    local function eachControl(list,fn,parent)
        for _,o in ipairs(list) do fn(o,parent); if o.controls then eachControl(o.controls,fn,o) end end
    end
    eachControl(options,function(o)
        if o.vabKey and o.default==nil and A.DefaultSetting then
            local v=A:DefaultSetting(o.vabKey)
            if o.type=="colorpicker" and type(v)=="table" then o.default={r=v[1],g=v[2],b=v[3],a=v[4] or 1}
            elseif v~=nil then o.default=v end
        end
    end)
    local MAIN_SWITCH={animations=true,attrEnabled=true,showGCD=true,showSynergy=true,showTargets=true,
        paEnabled=true,setCooldownEnabled=true,offBalanceEnabled=true}
    for _,top in ipairs(options) do
        if top.type=="submenu" and top.vabSection and top.vabSection~="08" then
            local list,hasHeader=top.controls,false
            for _,o in ipairs(list) do if o.type=="header" then hasHeader=true end end
            for i,o in ipairs(list) do
                if o.vabKey and MAIN_SWITCH[o.vabKey] then
                    table.remove(list,i); table.insert(list,1,o); o.vabMain=true
                    table.insert(list,2,{type="divider"})
                    break
                end
            end
            local pickers=0
            for _,o in ipairs(list) do if o.type=="colorpicker" then pickers=pickers+1 end end
            if not hasHeader and pickers>=2 then
                local colors={}
                for i=#list,1,-1 do if list[i].type=="colorpicker" then table.insert(colors,1,table.remove(list,i)) end end
                list[#list+1]=header("Colors")
                for _,c in ipairs(colors) do list[#list+1]=c end
            end
        end
    end
    local on=function(key) return A.settings[key] end
    -- child key -> keys that must all be on
    local NEEDS={
        expiryGlow={"animations"},glowColor={"animations"},expiryLoop={"animations"},stackLoop={"animations"},
        loopSeconds={"animations","expiryLoop"},loopStacks={"animations","stackLoop"},
        soonSeconds={"warningColors"},lastSeconds={"warningColors"},soonColor={"warningColors"},lastColor={"warningColors"},
        stackSize={"showStacks"},stackColor={"showStacks"},chargeColor={"showCharges"},keySize={"showHotkeys"},
        fillColor={"showFill"},darkenResource={"showUnavailable"},darkenCorpse={"showUnavailable"},darkenTarget={"showUnavailable"},
        togglePulseColor={"togglePulse"},procPulse={"procHighlight"},procColor={"procHighlight"},
        ultCostSize={"showUltCost"},readyColor={"showUltCost"},unreadyColor={"showUltCost"},ultDurationSize={"showUltDuration"},
        quickScale={"showQuickslot"},quickTimerSize={"showQuickslot"},quickColor={"showQuickslot"},
        synergyTextSize={"showSynergy","synergyName"},synergyKeySize={"showSynergy","synergyShowKey"},
        paTimeSize={"paEnabled","paShowTime"},paTimeColor={"paEnabled","paShowTime"},
        paCountSize={"paEnabled","paShowCount"},paCountColor={"paEnabled","paShowCount"},paFraction={"paEnabled","paShowCount"},
        nwWarning={"showNothingWasted"},nwWarnSeconds={"showNothingWasted","nwWarning"},
        setCooldownNamePosition={"setCooldownEnabled","setCooldownNames"},setCooldownNameBg={"setCooldownEnabled","setCooldownNames"},
        setCooldownNameSize={"setCooldownEnabled","setCooldownNames"},setCooldownNameColor={"setCooldownEnabled","setCooldownNames"},
        setCooldownStackSize={"setCooldownEnabled","setCooldownShowStacks"},setCooldownStackColor={"setCooldownEnabled","setCooldownShowStacks"},
        offBalanceFlashSeconds={"offBalanceEnabled","offBalanceFlash"},
    }
    local PREFIX_NEEDS={{"attr","attrEnabled"},{"cast","showGCD"},{"synergy","showSynergy"},{"pa","paEnabled"},
        {"setCooldown","setCooldownEnabled"},{"offBalance","offBalanceEnabled"}}
    local NAME_NEEDS={
        ["Custom attribute bars (Cast Classic)"]={"attrEnabled"},["Layout"]={"attrEnabled"},["Attribute font"]={"attrEnabled"},
        ["Attribute text outline"]={"attrEnabled"},["Value format"]={"attrEnabled"},["Use reference pyramid"]={"attrEnabled"},
        ["Reset attribute positions"]={"attrEnabled"},
        ["Synergy disappearance"]={"showSynergy"},["Synergy key label"]={"showSynergy","synergyShowKey"},
        ["Preview synergy appearance"]={"showSynergy"},
        ["Multi-target timer expiration"]={"showTargets"},["Multi-target blacklist skill"]={"showTargets"},
        ["Hide target count for selected skill"]={"showTargets"},
        ["Open PA visual editor"]={"paEnabled"},["Gold loop on inactive bar"]={"animations"},
        ["Replay sample glow animations"]={"animations"},
        ["Test set proc sound"]={"setCooldownEnabled"},["Test set ready sound"]={"setCooldownEnabled"},
        ["Reset set widget position"]={"setCooldownEnabled"},
    }
    for _,k in ipairs({"showSingleTarget","showSingleGroupBuff","groupRecipientsOnly","targetSize","targetColor"}) do NEEDS[k]={"showTargets"} end
    local function needsFor(o)
        if o.vabMain then return nil end
        if o.vabKey then
            if NEEDS[o.vabKey] then return NEEDS[o.vabKey] end
            for _,rule in ipairs(PREFIX_NEEDS) do
                local prefix,parent=rule[1],rule[2]
                if o.vabKey~=parent and o.vabKey:sub(1,#prefix)==prefix and o.vabKey:sub(#prefix+1,#prefix+1):match("%u") then return {parent} end
            end
        end
        return o.name and NAME_NEEDS[o.name]
    end
    local function addDisabled(o,fn)
        local prev=o.disabled
        if prev==nil then o.disabled=fn
        elseif type(prev)=="function" then o.disabled=function() return prev() or fn() end
        else o.disabled=function() return prev or fn() end end
    end
    local SWITCH_PARENTS={animations=true,attrEnabled=true,showGCD=true,showSynergy=true,showTargets=true,paEnabled=true,
        setCooldownEnabled=true,offBalanceEnabled=true}
    eachControl(options,function(o)
        if o.type=="header" or o.type=="submenu" or o.type=="description" or o.type=="divider" then return end
        local keys=needsFor(o)
        if keys then
            addDisabled(o,function() for _,k in ipairs(keys) do if not on(k) then return true end end return false end)
            -- Indent only when the direct parent is a regular option, not the
            -- submenu's own main switch (that one already heads the list).
            if not SWITCH_PARENTS[keys[#keys]] then o.vabChild=true end
        end
        if o.vabKey~="enabled" and o.name~="Language / Dil" and o.name~="Reload UI" then
            addDisabled(o,function() return not on("enabled") end)
        end
    end)
    -- Explanations are attached at panel creation, not in the combat loop.
    -- The original saved setting and setter for every control remain intact.
    local help={}
    for key,en,trText in ([=[
Enable Zera UI	Enables the custom HUD and trackers. Off restores the original ESO controls where Zera UI owns them.	Zera UI savaş arayüzünü ve takipçilerini açar. Kapatınca Zera UI'ın kullandığı orijinal ESO kontrolleri geri bırakılır.
HUD scale	Changes the size of the entire Zera UI HUD. Individual widget scales remain available.	Zera UI arayüzünün tamamını büyütür veya küçültür. Bileşenlerin ayrı ölçekleri de korunur.
Edit snap grid (pixels)	During Edit Mode, positions snap to this grid. Set 0 for unrestricted placement.	Düzenleme modunda konumları bu piksel aralığına hizalar. Serbest konumlandırma için 0 seç.
Edit movement direction	Restricts Edit Mode dragging to horizontal or vertical movement, or allows both with Free.	Düzenleme modunda sürüklemeyi yatay veya dikey eksenle sınırlar; Serbest iki yöne de izin verir.
Skill icon size	Changes the size of each skill icon on both weapon bars.	İki silah çubuğundaki yetenek ikonlarının boyutunu değiştirir.
Horizontal skill spacing	Changes the horizontal gap between neighboring skill icons.	Yan yana yetenek ikonları arasındaki yatay boşluğu değiştirir.
Vertical bar spacing	Changes the vertical gap between the two weapon bars.	İki silah çubuğu arasındaki dikey boşluğu değiştirir.
Inactive icon desaturation	Controls how gray icons on the inactive bar become. Higher values remove more color.	Pasif çubuktaki ikonların grileşmesini ayarlar. Yüksek değer daha fazla renk azaltır.
Inactive icon opacity	Controls the transparency of the inactive weapon-bar icons.	Pasif silah çubuğundaki ikonların görünürlüğünü ayarlar.
Show active bar arrow	Shows the arrow that identifies which weapon bar is currently active.	Hangi silah çubuğunun aktif olduğunu gösteren oku açar.
Show stack counts	Shows supported effect stack counts on skill icons. Charge counters have their own setting.	Desteklenen efektlerin stack sayılarını yetenek üzerinde gösterir. Kullanım hakları ayrı ayarlanır.
Show green duration fill	Shows a colored fill inside a skill icon while its tracked duration is active.	Takip edilen süre devam ederken yetenek ikonunda renkli dolgu gösterir.
Duration font size	Changes the large main skill countdown in the center of each icon.	İkonun ortasındaki büyük ana yetenek sayacının yazı boyutunu değiştirir.
Stack font size	Changes stack and charge counts in the skill's upper corner; separate from PA and passive timers.	Yetenek üst köşesindeki stack ve kullanım hakkı sayısını büyütür. PA ve pasif sayaçları ayrıdır.
Secondary timer font size	Changes extra skill-effect timers, normally shown in the lower corners. Does not change PA or passive badges.	Genelde alt köşelerdeki ek yetenek efekti sürelerini büyütür. PA ve pasif rozetlerini değiştirmez.
Target count font size	Changes the target / group-recipient count on supported skills, including its metallic badge.	Desteklenen yeteneklerde hedef / grup alıcısı sayısını ve metalik rozetini büyütür.
PA timer font size	Changes the Powerful Assault remaining-time badge. 0 uses the automatic corner or center size; the PA editor can move it.	Powerful Assault kalan süre rozetini büyütür. 0 köşe veya merkez için otomatik boyutu kullanır; PA düzenleyicisinde taşınabilir.
PA count font size	Changes the Powerful Assault recipient-count badge. 0 uses the automatic corner or center size.	Powerful Assault alıcı sayısı rozetini büyütür. 0 köşe veya merkez için otomatik boyutu kullanır.
Keybind font size	Changes the size of the Q, 1–5 and R key labels without changing the bindings.	Tuş atamalarını değiştirmeden Q, 1–5 ve R etiketlerinin boyutunu değiştirir.
Soon warning (seconds)	At or below this remaining time, skill timers use the soon-warning color when warning colors are enabled.	Uyarı renkleri açıksa süre bu değere indiğinde yaklaşan bitiş rengi kullanılır.
Last warning (seconds)	At or below this remaining time, skill timers use the final-warning color when warning colors are enabled.	Uyarı renkleri açıksa süre bu değere indiğinde son bitiş rengi kullanılır.
Show decimals below (seconds)	Show tenths on ordinary skill timers at or below this threshold. 0 disables ordinary timer decimals. PA and passive badges always use whole seconds.	Normal yetenek sürelerinde bu eşikte ondalık gösterir. 0 normal sayaçların ondalığını kapatır. PA ve pasif rozetleri her zaman tam saniyedir.
Gold cast / synergy animations	Master switch for the addon's gold cast, expiry and loop effects. Disabling it removes those visual alerts.	Eklentinin altın cast, bitiş ve döngü efektleri için ana anahtardır. Kapatınca bu görsel uyarılar kaybolur.
Gold loop warning (seconds)	Start the repeating gold border when a skill has at most this many seconds remaining.	Bir yeteneğin kalan süresi bu değere indiğinde tekrarlayan altın çerçeveyi başlatır.
Gold loop stack threshold	Start the gold stack warning at this stack count unless the skill has its own override.	Yetenek için ayrı eşik yoksa altın stack uyarısını bu sayıda başlatır.
Gold loop revolution (ms)	Controls how long the gold highlight takes to travel once around the icon, in milliseconds.	Altın ışığın ikon çevresinde bir tur atma süresini milisaniye olarak ayarlar.
Gold loop on inactive bar	Allow the repeating gold warning on the inactive weapon bar as well as the active one.	Tekrarlayan altın uyarıyı aktif çubukla birlikte pasif silah çubuğunda da gösterir.
Toggle pulse period (ms)	Controls the time for one glow pulse while a supported toggle is active.	Desteklenen toggle açıkken parlamanın bir nabız süresini ayarlar.
Overload	Allow the repeating toggle pulse for Overload while that skill is active.	Overload açıkken tekrarlayan toggle nabzına izin verir.
Shadow Cloak	Allow the repeating toggle pulse for Shadow Cloak while that skill is active.	Shadow Cloak açıkken tekrarlayan toggle nabzına izin verir.
Blood Frenzy	Allow the repeating toggle pulse for Blood Frenzy and its morphs while toggled on.	Blood Frenzy ve morph'ları açıkken tekrarlayan toggle nabzına izin verir.
Guard	Allow the repeating toggle pulse for Guard and its morphs while toggled on.	Guard ve morph'ları açıkken tekrarlayan toggle nabzına izin verir.
Banner Bearer	Allow the repeating toggle pulse for Banner Bearer while toggled on.	Banner Bearer açıkken tekrarlayan toggle nabzına izin verir.
Mend Wounds	Allow the repeating toggle pulse for Mend Wounds and its morphs while toggled on.	Mend Wounds ve morph'ları açıkken tekrarlayan toggle nabzına izin verir.
Meditate	Allow the repeating toggle pulse for Meditate and its morphs while toggled on.	Meditate ve morph'ları açıkken tekrarlayan toggle nabzına izin verir.
Show inactive ultimate	Shows the other weapon bar's ultimate meter beside the active one.	Aktif ultimate yanında diğer silah çubuğunun ultimate göstergesini de açar.
Show ultimate costs	Shows ultimate skill costs near their meters.	Ultimate göstergelerinin yanında yetenek maliyetlerini gösterir.
Show potion / quickslot meter	Shows the quickslot item, count and its cooldown meter.	Hızlı yuvadaki eşyayı, miktarını ve bekleme süresi göstergesini açar.
Show instant skill global cooldown	Show the short global cooldown for instant skills in the cast bar.	Anlık yeteneklerin kısa global bekleme süresini cast çubuğunda gösterir.
Show cast-time abilities	Show the cast bar for skills with a non-instant cast time.	Anında kullanılmayan yeteneklerin cast süresini çubukta gösterir.
Show synergy alert	Display the synergy prompt when ESO reports an available synergy.	ESO kullanılabilir bir sinerji bildirdiğinde sinerji göstergesini açar.
Enable synergy fade animation	Use fade transitions when the synergy prompt appears or disappears.	Sinerji göstergesi açılırken veya kapanırken yumuşak geçiş kullanır.
Multi-target blacklist skill	Select a front/back skill or ultimate to include in the target-count blacklist below.	Alttaki hedef sayısı hariç listesinde ayarlanacak ön/arka çubuk yeteneğini veya ultiyi seç.
Enable PA tracker	Track Powerful Assault on supported skills when the necessary set pieces are equipped.	Gerekli set parçaları kuşanıldığında Powerful Assault'ı desteklenen yeteneklerde takip eder.
Open PA visual editor	Open a draggable preview for the skill timer, PA timer and PA recipient badge.	Yetenek süresi, PA süresi ve alıcı rozetini taşıyabileceğin önizlemeyi açar.
PA show timer	Show the remaining Powerful Assault buff duration as whole seconds on eligible skills.	Uygun yeteneklerde Powerful Assault buff'ının kalan süresini tam saniye gösterir.
PA show recipient count	Show how many recipients currently have your observed Powerful Assault buff.	Gözlenen Powerful Assault buff'ının o anda kaç alıcıda olduğunu gösterir.
PA metallic badges	Draw the existing metallic background behind compact PA timer and recipient labels.	PA süresi ve alıcı sayısının arkasında mevcut metalik rozeti gösterir.
Pulse proc highlight	Animate the glow repeatedly while the tracked proc is active. This adds drawing work while visible.	Takip edilen proc aktifken parlamayı tekrarlar. Görünürken ek çizim işi oluşturur.
Nothing Wasted warning seconds	Start the Nothing Wasted decay warning this many seconds before its observed or inferred end.	Nothing Wasted bitiş uyarısını gözlenen veya hesaplanan bitişten bu kadar saniye önce başlatır.
PA skill timer font size	Changes the main skill timer only while PA is active. 0 uses the normal center size or automatic corner size.	Yalnız PA aktifken ana yetenek sayacını büyütür. 0 merkezde normal, köşede otomatik boyutu kullanır.
PA skill timer X	Move the normal skill timer horizontally while PA is active. Coordinates are relative to the skill icon.	PA aktifken normal yetenek sayacını yatay taşır. Koordinatlar yetenek ikonuna göredir.
PA skill timer Y	Move the normal skill timer vertically while PA is active. Larger values move it down.	PA aktifken normal yetenek sayacını dikey taşır. Büyük değer aşağıya taşır.
PA timer X	Move the PA duration badge horizontally within the skill icon; left is 0 and right is 64.	PA süre rozetini ikon üzerinde yatay taşır; sol 0, sağ 64'tür.
PA timer Y	Move the PA duration badge vertically within the skill icon; top is 0 and bottom is 64.	PA süre rozetini ikon üzerinde dikey taşır; üst 0, alt 64'tür.
PA count X	Move the PA recipient count horizontally within the skill icon; left is 0 and right is 64.	PA alıcı sayısını ikon üzerinde yatay taşır; sol 0, sağ 64'tür.
PA count Y	Move the PA recipient count vertically within the skill icon; top is 0 and bottom is 64.	PA alıcı sayısını ikon üzerinde dikey taşır; üst 0, alt 64'tür.
Swap PA timer and count	Exchange the PA timer and recipient badge positions and sizes.	PA süre ve alıcı rozetlerinin konumlarını ve boyutlarını değiştirir.
Swap skill timer and PA timer	Exchange the normal skill timer and PA timer positions and sizes while PA is active.	PA aktifken normal skill sayacı ile PA sayacının konum ve boyutlarını değiştirir.
Swap skill timer and PA count	Exchange the normal skill timer and PA recipient count positions and sizes while PA is active.	PA aktifken normal skill sayacı ile PA alıcı sayısının konum ve boyutlarını değiştirir.
Reset PA tracker settings	Restore PA visibility, badge appearance, positions and sizes to defaults. Other tracking rules are not removed.	PA görünürlüğünü, rozetlerini, konumlarını ve boyutlarını varsayılana döndürür. Diğer takip kuralları silinmez.
Advanced tracking skill	Choose the slotted skill whose first/last/current-target or external-buff policy you want to edit.	İlk/son/mevcut hedef veya dış buff takip kuralı düzenlenecek slottaki yeteneği seç.
Animation skill slot	Choose a currently slotted skill. Saved overrides follow its ability and Scribing combination, not the slot.	Slottaki yeteneği seç. Kaydedilen özel ayarlar slota değil yeteneğe ve Scribing kombinasyonuna bağlıdır.
Skill cast flash	Choose whether the selected skill uses the global cast-flash setting, forces it on, or turns it off.	Seçili yeteneğin kullanım parlamasında genel ayarı kullanmasını, açık veya kapalı olmasını seç.
Skill expiration flash	Choose whether the selected skill uses the global expiration flash, forces it on, or turns it off.	Seçili yeteneğin bitiş parlamasında genel ayarı kullanmasını, açık veya kapalı olmasını seç.
Skill expiration gold loop	Choose the selected skill's repeating gold expiration warning. Global follows the main animation settings.	Seçili yeteneğin tekrarlayan altın bitiş uyarısını seç. Genel ana animasyon ayarlarını izler.
Skill stack gold loop	Choose the selected skill's repeating gold stack warning. Global follows the main animation settings.	Seçili yeteneğin tekrarlayan altın stack uyarısını seç. Genel ana animasyon ayarlarını izler.
Skill loop on inactive bar	Choose whether the selected skill's gold loop can appear on the inactive weapon bar.	Seçili yeteneğin altın döngüsünün pasif silah çubuğunda görünüp görünmeyeceğini seç.
Skill slot	Choose the front/back skill or ultimate whose custom effect and proc rules are being edited.	Özel efekt ve proc kuralı düzenlenecek ön/arka çubuk yeteneğini veya ultiyi seç.
Save tracking rule	Save the selected effect ID, fallback duration and tracking mode for this exact skill and effect entry.	Seçilen efekt ID'sini, yedek süreyi ve takip modunu bu yeteneğin seçili efektine kaydeder.
Remove selected effect	Remove the selected custom effect entry. Remaining entries shift up; other skills are not changed.	Seçili özel efekt girişini kaldırır. Kalan girişler yukarı kayar; diğer yetenekler değişmez.
Proc effect ID	Enter the observed player buff ID that should activate the selected skill's proc highlight.	Seçili yeteneğin proc vurgusunu açacak gözlenen oyuncu buff ID'sini gir.
Reset appearance to defaults	Restore HUD colors, sizes, positioning and animations. Custom skill tracking rules remain intact.	HUD renklerini, boyutlarını, konumlarını ve animasyonlarını varsayılana döndürür. Özel takip kuralları korunur.
Enable set cooldown tracker	Enable the separate widget for supported equipped set effects and cooldowns.	Desteklenen kuşanılmış set efektleri ve bekleme süreleri için ayrı göstergeyi açar.
Show outside combat	Keep the set widget visible when you are not in combat.	Savaş dışında da set göstergesini görünür tutar.
Show ready set icons	Include supported equipped sets when they are ready and no timed effect is active.	Desteklenen kuşanılmış setlerin aktif süreleri yokken hazır ikonlarını da gösterir.
Show off-bar set icons	Include sets that are equipped only on the currently inactive weapon bar.	Yalnız pasif silah çubuğunda tamamlanan setlerin ikonlarını da gösterir.
Show cooldown during active effects	Show a set's cooldown alongside its active effect when both values are available.	İkisi de mevcutsa setin aktif etkisiyle birlikte cooldown süresini gösterir.
Set filter mode	Choose whether to show all equipped sets, hide selected sets or show only selected sets.	Tüm kuşanılmış setleri gösterme, seçilenleri gizleme veya yalnız seçilenleri gösterme arasında seçim yap.
Select set	Choose the set edited by the filter, color, size and sound controls below.	Aşağıdaki filtre, renk, boyut ve ses ayarlarında düzenlenecek seti seç.
Icon layout	Arrange the set icons in a horizontal row or vertical column.	Set ikonlarını yatay sıra veya dikey sütun şeklinde dizer.
Set font family	Choose a font for the set widget or inherit the HUD font. The optional performance font takes priority.	Set göstergesi yazı tipini seç veya HUD yazı tipini kullan. İsteğe bağlı performans yazı tipi önceliklidir.
Set font outline	Choose a text outline for the set widget or inherit the HUD outline.	Set göstergesi için yazı konturunu seç veya HUD konturunu kullan.
Show set stacks & counts	Display stacks or counts reported for supported set effects.	Desteklenen set efektlerinde bildirilen stack veya sayıları gösterir.
Show set names	Display a set's name beside or above/below its icon.	Set adını ikonun yanında, üstünde veya altında gösterir.
Set name position	Choose which side of the set icon displays the name.	Set adının ikonun hangi yanında gösterileceğini seç.
Set name background	Draw a background behind the displayed set name.	Gösterilen set adının arkasına zemin ekler.
Set progress fill	Show a progress fill for supported active set durations or cooldowns.	Desteklenen aktif set süreleri veya cooldown'ları için dolgu gösterir.
Set glow effects	Enable glow effects for the supported set widget states.	Desteklenen set gösterge durumlarının parlama efektlerini açar.
Set icon frame	Draw a frame around set icons.	Set ikonlarının çevresine çerçeve çizer.
Desaturate cooldown / off-bar icons	Reduce icon color while a set is on cooldown or only equipped on the inactive weapon bar.	Set cooldown'dayken veya yalnız pasif silah çubuğunda kuşanılıyken ikon rengini azaltır.
Color set countdown by state	Use the configured active, cooldown or ready state color for set countdown text.	Set sayaç yazısında ayarlanan aktif, cooldown veya hazır durum rengini kullanır.
Color set frame by state	Use the configured active, cooldown or ready state color for the set icon frame.	Set ikon çerçevesinde ayarlanan aktif, cooldown veya hazır durum rengini kullanır.
Add selected set to filter list	Add or remove the selected set from the list used by the chosen filter mode.	Seçili seti, seçilen filtre modunun kullandığı listeye ekler veya listeden çıkarır.
Clear set filter list	Remove all sets from the filter list. Individual set overrides are not removed.	Filtre listesindeki tüm setleri kaldırır. Setlere özel diğer ayarlar silinmez.
Reset selected set overrides	Remove size, offset, color and sound overrides for the selected set; global settings apply again.	Seçili setin boyut, konum, renk ve ses özel ayarlarını siler; genel ayarlar geri kullanılır.
Z'en: focus single boss	For Z'en, focus its damage-over-time tracking on a single identified boss when possible.	Z'en için mümkün olduğunda tek bir belirlenmiş boss üzerindeki hasar-zamanla etkilerine odaklanır.
Roaring Opportunist: predicted duration	Show the predicted Roaring Opportunist buff duration when supported information is available.	Desteklenen bilgiler mevcutsa tahmini Roaring Opportunist buff süresini gösterir.
Roaring Opportunist: affected recipients	Show observed affected-recipient counts for Roaring Opportunist when available.	Bilgi mevcutsa Roaring Opportunist'ten etkilenen gözlenen alıcı sayısını gösterir.
Pearls / Esoteric: resource percentage	Show the relevant resource percentage for supported Pearls / Esoteric indicators.	Desteklenen Pearls / Esoteric göstergelerinde ilgili kaynak yüzdesini gösterir.
Pearls / Esoteric: proc count	Show the observed proc count for supported Pearls / Esoteric indicators.	Desteklenen Pearls / Esoteric göstergelerinde gözlenen proc sayısını gösterir.
Martial Knowledge: stamina percentage	Show stamina percentage on the Martial Knowledge indicator.	Martial Knowledge göstergesinde stamina yüzdesini gösterir.
Show effects outside combat	Keep enabled custom buff and debuff grids visible outside combat.	Etkin özel buff ve debuff gruplarını savaş dışında da görünür tutar.
Enable Off Balance icon	Show the independent Off Balance widget for the current hostile target.	Mevcut düşman hedef için bağımsız Off Balance göstergesini açar.
Exclude Off Balance from target grid	Keep Off Balance in its separate widget instead of duplicating it in the target effects grid.	Off Balance'ı hedef efekt grubunda tekrarlamak yerine ayrı göstergede tutar.
Show when Off Balance is ready	Show the ready state even while no Off Balance or immunity timer is active.	Off Balance veya bağışıklık sayacı aktif değilken de hazır durumunu gösterir.
Off Balance expiry flash	Flash the Off Balance icon as its active timer approaches expiration.	Aktif Off Balance süresi bitmeye yaklaşınca ikonu parlatır.
Off Balance flash threshold (seconds)	Start the optional Off Balance expiration flash at this remaining time.	İsteğe bağlı Off Balance bitiş parlamasını bu kalan sürede başlatır.
]=]):gmatch("([^\n\t]+)\t([^\n\t]+)\t([^\n]+)") do help[key]={en,trText} end
    local gridNames={
        {"Self buffs","Kendi buff'ları"},{"Self debuffs","Kendi debuff'ları"},
        {"Target buffs","Hedef buff'ları"},{"Target debuffs","Hedef debuff'ları"},
    }
    local gridHelp={
        ["horizontal growth"]={"Choose whether icons grow left, right or around the center.","İkonların sola, sağa veya merkezin iki yanına büyümesini seçer."},
        ["sort order"]={"Choose shortest remaining duration first or ESO's reported order.","En kısa süreyi önce veya ESO'nun bildirdiği sırayı seçer."},
        ["fill color"]={"Set the countdown fill color for this grid.","Bu grubun süre dolgusu rengini ayarlar."},
        ["highlight and fill color"]={"Set the debuff highlight and countdown fill color for this grid.","Bu grubun debuff vurgusu ve süre dolgusu rengini ayarlar."},
        ["icon size (pixels)"]={"Set the size of the effect icons in this grid.","Bu gruptaki efekt ikonlarının boyutunu ayarlar."},
        ["icon gap"]={"Set the spacing between effect icons in this grid.","Bu gruptaki efekt ikonları arasındaki boşluğu ayarlar."},
        ["vertical position"]={"Move this effect grid vertically relative to the top-right of the screen.","Bu efekt grubunu ekranın sağ üstüne göre dikey taşır."},
        ["font family"]={"Choose the timer font for this grid, or inherit the HUD font.","Bu grubun sayaç yazı tipini seçer veya HUD yazı tipini kullanır."},
        ["font outline"]={"Choose the timer outline for this grid, or inherit the HUD outline.","Bu grubun sayaç konturunu seçer veya HUD konturunu kullanır."},
        ["stack font scale"]={"Change the size of effect stack numbers in this grid.","Bu gruptaki efekt stack sayılarının boyutunu değiştirir."},
        ["show stacks"]={"Show reported stack numbers on the group's effect icons.","Grubun efekt ikonlarında bildirilen stack sayılarını gösterir."},
        ["countdown fill"]={"Show a remaining-duration fill on timed effects in this grid.","Bu grupta süreli efektlerin kalan süre dolgusunu gösterir."},
        ["expiry flash"]={"Flash timed effects in this grid shortly before they expire.","Bu gruptaki süreli efektleri bitmeden kısa süre önce parlatır."},
        ["flash threshold (seconds)"]={"Start this grid's expiry flash at this many seconds remaining.","Bu grubun bitiş parlamasını belirtilen kalan saniyede başlatır."},
    }
    local function fillHelp(controls)
        for _,option in ipairs(controls) do
            if option.controls then fillHelp(option.controls) end
            local kind,label=option.type,option.name
            if type(label)=="string" and (kind=="checkbox" or kind=="slider" or kind=="dropdown" or kind=="colorpicker" or kind=="button" or kind=="editbox") then
                local item=help[label]
                if label=="Repeat pulse while toggled on" then
                    option.tooltip=turkish and "Desteklenen toggle açıkken sürekli nabız parlaması gösterir. Görünürken mevcut çizim döngüsünde ek iş oluşturur." or
                        "Repeat the glow while a supported toggle is active. This adds work to the existing render loop while visible."
                elseif label=="Gold loop near expiration" then
                    option.tooltip=turkish and "Ana süre bitmeye yaklaşınca ikon çevresinde sürekli altın ışık gösterir. Aktifken mevcut çizim döngüsünde ek iş oluşturur." or
                        "Show a repeating gold border near the main timer's expiry. This adds work to the existing render loop while active."
                elseif not option.tooltip then
                    if not item then
                        for _,group in ipairs(gridNames) do
                            if label=="Enable "..group[1] then
                                item={"Show or hide this independent effect group; other groups remain unchanged.","Bu bağımsız efekt grubunu gösterir veya gizler; diğer gruplar değişmez."}
                                break
                            end
                            local prefix=group[1].." "
                            if label:sub(1,#prefix)==prefix then item=gridHelp[label:sub(#prefix+1)]; break end
                        end
                    end
                    if item then option.tooltip=turkish and item[2] or item[1]
                    else
                        local display=tr(label)
                        if kind=="slider" and (label:find(" X ",1,true) or label:find(" X offset",1,true) or label=="Horizontal offset" or label:find("horizontal position",1,true)) then
                            option.tooltip=turkish and (display..": negatif değer sola, pozitif değer sağa taşır.") or (display..": negative values move left; positive values move right.")
                        elseif kind=="slider" and (label:find(" Y ",1,true) or label:find(" Y offset",1,true) or label=="Vertical offset" or label:find("vertical position",1,true)) then
                            option.tooltip=turkish and (display..": negatif değer yukarı, pozitif değer aşağı taşır.") or (display..": negative values move up; positive values move down.")
                        elseif kind=="slider" and label:lower():find("opacity",1,true) then
                            option.tooltip=turkish and (display..": düşük değer daha saydam, yüksek değer daha görünür yapar.") or (display..": lower values are more transparent; higher values are more visible.")
                        elseif kind=="slider" and (label:lower():find("font",1,true) or label:lower():find("text size",1,true)) then
                            option.tooltip=turkish and (display.." için yazı boyutunu değiştirir; gerçek süreleri değiştirmez.") or ("Changes the text size for "..display.."; actual effect durations are unchanged.")
                        elseif kind=="slider" and label:find("(ms)",1,true) then
                            option.tooltip=turkish and (display.." için süreyi milisaniye olarak ayarlar. 1000 ms = 1 saniye.") or ("Set "..display.." in milliseconds. 1000 ms = 1 second.")
                        elseif kind=="slider" then option.tooltip=turkish and (display.." değerini ayarlar. Değişiklik ilgili görünüme uygulanır.") or ("Adjusts "..display..". Changes apply to the corresponding display.")
                        elseif kind=="colorpicker" then option.tooltip=turkish and (display.." için renk ve varsa opaklığı seçer.") or ("Choose the color and, where supported, opacity for "..display..".")
                        elseif kind=="checkbox" then option.tooltip=turkish and (display.." seçeneğini açar veya kapatır.") or ("Turns "..display.." on or off.")
                        elseif kind=="dropdown" then option.tooltip=turkish and (display.." için bir seçenek belirler.") or ("Choose an option for "..display..".")
                        elseif kind=="editbox" then option.tooltip=turkish and (display.." için kullanılacak değeri gir.") or ("Enter the value used for "..display..".")
                        elseif kind=="button" then option.tooltip=turkish and (display.." işlemini uygular.") or ("Run the "..display.." action.") end
                    end
                end
            end
        end
    end
    fillHelp(options)
    local titleRefs={}
    if turkish then
        local function localize(controls)
            for _,option in ipairs(controls) do
                for _,field in ipairs({"name","tooltip","text","warning"}) do
                    local original=option[field]
                    if type(original)=="function" then option[field]=function(...) return tr(original(...)) end
                    elseif type(original)=="string" then option[field]=tr(original) end
                end
                if option.type=="header" or option.type=="submenu" then
                    local title=option.name
                    if type(title)=="string" then option.name=turkishTitle(title)
                    elseif type(title)=="function" then option.name=function(...) return turkishTitle(title(...)) end end
                    option.reference=option.reference or name.."TRTitle"..(#titleRefs+1)
                    titleRefs[#titleRefs+1]=option.reference
                end
                if option.type=="dropdown" and option~=setChoiceOption then
                    translateChoices(option,option.choices)
                end
                if option.controls then localize(option.controls) end
            end
        end
        localize(options)
    end
    for _,option in ipairs(options) do
        if option.vabSectionIntro then option.text="|cBFA980"..option.text.."|r" end
    end
    -- Zera palette, applied after translation so color codes are never
    -- translated or upper-cased: section = bronze number + bright gold title
    -- with an ESO icon, submenu = pale gold, inner header = sand, a submenu's
    -- main switch = soft green, dependent settings = indented with a marker.
    local function caps(v) return turkish and v or v:upper() end
    local function paint(o,parent)
        if type(o.name)~="string" then return end
        if o.vabRole=="section" then
            local num,title=o.name:match("^(%d%d)%s*|%s*(.+)$")
            if num then
                local icon=o.vabIcon and string.format("|t24:24:%s|t ",o.vabIcon) or ""
                o.name=string.format("%s|cB98A3C%s|r  |cF2CF7A%s|r",icon,num,caps(title))
            end
        elseif o.type=="submenu" then o.name="|cEBD6A0"..o.name.."|r"
        elseif o.type=="header" then o.name="|cCDB78A"..caps(o.name).."|r"
        elseif o.vabMain or o.vabKey=="enabled" then o.name="|c9EDDA6"..o.name.."|r"
        elseif o.vabChild then o.name="   |c8F7A4E\226\128\148|r  "..o.name end
    end
    eachControl(options,paint)
    for _,option in ipairs(options) do
        if option.vabFooter then option.text="|cA8987A"..option.text.."|r" end
    end
    -- Slot APIs may not be available before the first Player Activated event.
    -- Register the actual settings panel even if the first slot isn't ready.
    pcall(loadSlot); pcall(loadVisual)
    LAM:RegisterOptionControls(name,options)
    A.settingsRegistered=true
    if CALLBACK_MANAGER then
        if turkish then
            CALLBACK_MANAGER:RegisterCallback("LAM-PanelControlsCreated",function(created)
                if created~=panel or not MODIFY_TEXT_TYPE_NONE then return end
                for _,ref in ipairs(titleRefs) do
                    local control=_G[ref]
                    local label=control and (control.header or control.label)
                    if label and label.SetModifyTextType then
                        label:SetModifyTextType(MODIFY_TEXT_TYPE_NONE)
                        if control.UpdateValue then control:UpdateValue() end
                    end
                end
            end)
        end
        CALLBACK_MANAGER:RegisterCallback("LAM-PanelOpened",function(opened)
            if opened==panel then A.setCooldowns:MenuOpened(true); A.effectHUD:MenuOpened(true); loadSlot(); loadVisual(); refreshSetChoices(); listUi.update() end
        end)
        CALLBACK_MANAGER:RegisterCallback("LAM-PanelClosed",function(closed)
            if closed==panel then
                if A.cornerTimerPreview then A.cornerTimerPreview:SetHidden(true) end
                A.setCooldowns:MenuOpened(false); A.effectHUD:MenuOpened(false)
                if A.editing then A.editPreview=false
                elseif A.preview then A:Command("preview") end
            end
        end)
    end
    return true
end
