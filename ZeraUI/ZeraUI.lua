-- Zera UI: PC keyboard HUD, LibAddonMenu settings integration.
local ADDON = "ZeraUI"
local Tracker = ZeraUITracker
local A = { slots = {}, nativeAlpha = {}, animated = {}, procSlots={}, loopSlots={}, pressAnims={}, togglePulses={}, iconTransitions={}, fillSlots={}, lastSynergy = nil, labels = {}, hotkeys = {} }
local WM, EM = WINDOW_MANAGER, EVENT_MANAGER
local PATH = ADDON .. "/textures/"
local SIZE, PITCH, GAP = 64, 66, 2
local INSET, INNER = 4, 56
local CAST_WIDTH, CAST_HEIGHT, CAST_LEFT = 328, 31, 30
local CAST_TRACK = CAST_WIDTH-CAST_LEFT-2
-- Exhausting Fatecarver's channel is extended by consumed Crux. The
-- tooltip cast API may expose only the base duration; the active native
-- slot effect exposes the actual channel. Both morph aliases are known.
local EXHAUSTING_FATECARVER={[183122]=true,[193397]=true}
local CRUX_CHANNEL_EXTENSION_MS=338
local PRIMARY, BACKUP = HOTBAR_CATEGORY_PRIMARY, HOTBAR_CATEGORY_BACKUP
local REFERENCE_FONT="Rajdhani Bold"
local REFERENCE_FONT_PATH=ADDON.."/fonts/Rajdhani-Bold-OL.slug"
local SEMIBOLD_FONT="Rajdhani SemiBold"
local SEMIBOLD_FONT_PATH=ADDON.."/fonts/Rajdhani-SemiBold-OL.slug"
-- Rajdhani is converted with slugfont -outline and declared in Fonts.xml.
-- ESO draws its native outline/thick-outline for a custom .slug only when
-- both are true; otherwise the outline style renders as plain text.
local DEFAULT_FONT="Univers 67"
local APPEARANCE={
    effectSelfEnabled=true,effectTargetEnabled=true,effectOutsideCombat=true,effectHideNative=true,
    -- "Off" keeps each widget's own font. A game font here overrides it for
    -- every buff/debuff grid (and Off Balance) or for the set widget.
    effectPerformanceFont="Off",setCooldownPerformanceFont="Off",
    effectSuspendNative=true,suspendNativeTimers=false,
    effectSelfLocked=true,effectTargetLocked=true,offBalanceLocked=false,setCooldownLocked=false,
    effectSelfFont="HUD font",effectTargetFont="HUD font",offBalanceFont="HUD font",
    effectSelfOutline="HUD outline",effectTargetOutline="HUD outline",offBalanceOutline="HUD outline",
    effectTargetMine=false,effectInteractive=true,
    effectSelfWhitelistOnly=false,effectTargetWhitelistOnly=false,
    effectSelfPermanent=false,effectTargetPermanent=false,
    effectSelfColumns=8,effectTargetColumns=8,effectSelfSize=36,effectTargetSize=36,
    effectSelfGap=3,effectTargetGap=3,effectSelfX=-296,effectSelfY=12,effectTargetX=-1316,effectTargetY=12,
    effectSelfGrow="Center",effectTargetGrow="Right to left",effectSelfSingleRow=false,effectTargetSingleRow=false,
    effectSelfSort="Shortest first",effectTargetSort="Shortest first",
    effectSelfHighlightDebuffs=true,effectTargetHighlightDebuffs=true,
    effectSelfFontSize=30,effectTargetFontSize=30,effectSelfStackSize=19,effectTargetStackSize=19,
    effectSelfStacks=true,effectTargetStacks=true,effectSelfFill=true,effectTargetFill=true,
    effectSelfFlash=true,effectTargetFlash=true,effectSelfFlashSeconds=3,effectTargetFlashSeconds=3,
    effectSelfColor={.15,1,.12,1},effectTargetColor={.15,1,.12,1},
    effectSelfDebuffColor={1,.25,.22,1},effectTargetDebuffColor={.15,1,.12,1},
    offBalanceEnabled=true,offBalanceSeparate=true,offBalanceEstimate=true,offBalanceReady=true,
    offBalanceActiveColor={.12,1,.05,1},offBalanceImmuneColor={1,.08,.08,1},offBalanceReadyColor={1,.82,.10,1},
    offBalanceSize=48,offBalanceX=-1125,offBalanceY=690,offBalanceFontSize=30,offBalanceStackSize=19,
    offBalanceFill=true,offBalanceFlash=true,offBalanceFlashSeconds=3,
    setCooldownEnabled=true,setCooldownReady=true,setCooldownBoth=true,setCooldownNames=false,
    setCooldownDirection="Vertical",setCooldownX=-275,setCooldownY=143,setCooldownScale=1,setCooldownGap=5,setCooldownFontSize=24,
    setCooldownIconSize=77,setCooldownStackSize=15,setCooldownSecondarySize=16,setCooldownNameSize=12,
    setCooldownFont="Rajdhani Bold",setCooldownOutline="HUD outline",setCooldownDecimal=3,setCooldownTimerX=0,setCooldownTimerY=0,
    setCooldownOutsideCombat=true,setCooldownOffBar=true,setCooldownShowStacks=true,setCooldownShowFill=true,
    effectLongEffects=false,setCooldownShowGlow=true,setCooldownBorderAnimation=true,setCooldownProcFlash=true,setCooldownResourceGlow=true,setCooldownShowFrame=true,setCooldownColorTimer=true,setCooldownColorFrame=false,
    setCooldownNamePosition="Right",setCooldownNameBg=false,setCooldownNameColor={1,1,1,1},
    setCooldownActiveColor={.36,1,.32,1},setCooldownCooldownColor={.90,.35,1,1},setCooldownReadyColor={1,.77,.22,1},
    setCooldownValueColor={.52,.85,1,1},setCooldownOffBarColor={.55,.55,.55,1},
    setCooldownStackColor={.55,.87,1,1},setCooldownSecondaryColor={1,.90,.72,1},setCooldownTimerColor={1,1,1,1},
    setCooldownActiveAlpha=1,setCooldownCooldownAlpha=1,setCooldownReadyAlpha=1,setCooldownOffBarAlpha=.55,
    setCooldownValueAlpha=1,setCooldownDesaturate=true,setCooldownFilterMode="All equipped",setCooldownFilter={},setCooldownOverrides={},
    setCooldownProcSound="None",setCooldownReadySound="None",setCooldownZenBoss=false,setCooldownZenCountMode="Cooldowns",setCooldownRODuration=true,setCooldownROCount=true,
    setCooldownResourceValue=true,setCooldownProcCount=true,setCooldownMartialStamina=true,
    scale=1,x=0,y=-70,skillSize=64,gapX=4,gapY=7,gridX=0,gridY=-17,
    inactiveDesaturation=.9,inactiveAlpha=1,showArrow=true,showFill=true,swapFade=true,
    showUnavailable=true,darkenResource=true,darkenCorpse=true,darkenTarget=true,unavailableTint=.28,unavailableAlpha=.75,
    timerSize=30,stackSize=19,stackBadge=true,extraSize=16,extraLeftSize=15,extraRightSize=15,cornerBadgeSize=16,keySize=14,fontStyle="thick-outline",fontFace=REFERENCE_FONT,
    extraLeftX=-5,extraLeftY=0,extraRightX=4,extraRightY=0,
    warningColors=true,soonSeconds=3,lastSeconds=1,decimalSeconds=3,
    normalColor={1,1,1,1},soonColor={1,.68,.12,1},lastColor={1,.16,.12,1},
    fillColor={.15,1,.12,.92},stackColor={.44,.82,1,1},
    secondColor={.4,.9,1,1},thirdColor={1,.82,.3,1},
    glowColor={1,1,1,1},glowStrength=1,pressMs=650,expiryMs=800,burstStrength=.70,ringBloom=true,
    ultScale=1,ultX=0,ultY=17,ultValueSize=21,ultCostSize=20,ultDurationSize=19,
    showUltDuration=true,showBackUlt=true,showUltCost=true,ultDurationOffset=-9,
    ultimateReadyGlow=true,
    ultimateColor={1,.78,.25,1},activeUltColor={.24,1,.20,1},readyColor={.26,1,.24,1},unreadyColor={1,.2,.17,1},
    quickScale=1,quickX=0,quickY=17,quickColor={.63,.38,1,1},quickTimerSize=21,quickCountSize=12,quickCountPosition="Bottom",
    castScale=1,castX=0,castY=17,castFontSize=19,castTimeSize=15,castColor={1,1,1,1},
    castShowGCD=true,castShowChannels=true,castShowHardcasts=true,channelColor={.30,.80,1,1},
    synergyScale=1,synergyX=0,synergyY=60,synergyTextSize=15,synergyKeySize=14,
    synergyFadeIn=140,synergyFadeOut=180,synergyInstantHide=true,synergyOpacity=1,synergyKey="X",synergyName=true,synergyShowKey=true,
    synergyAnimations=true,synergyPressFlash=true,showQuickslot=true,showSynergy=true,showGCD=true,showHotkeys=true,showStacks=true,
    animations=true,pressFlash=true,pressSink=true,expiryGlow=true,showSkillTooltips=true,
    showTargets=true,showSingleTarget=false,showSingleGroupBuff=true,targetSize=16,targetColor={1,.8,0,1},
    targetExpireFirst=false,followTargetTimers=true,followKeepLast=true,showUltimatePassives=true,showCharges=true,chargeColor={.80,.68,1,1},
    procHighlight=true,procColor={.35,.85,1,1},procPulse=true,
    toggleGlow=true,toggleGlowStrength=1,
    togglePulse=true,togglePulsePeriod=1000,togglePulseColor={.30,.78,1,1},
    togglePulseOverload=true,togglePulseCloak=true,togglePulseFrenzy=true,togglePulseGuard=true,
    togglePulseBanner=true,togglePulseMend=true,togglePulseMeditate=true,
    expiryLoop=true,stackLoop=true,loopSeconds=1,loopStacks=3,loopPeriod=1150,loopInactive=false,
    showNothingWasted=true,nwWarning=true,nwWarnSeconds=2,whipBalanceGlow=true,
    showVampirePassive=true,arcanistPassiveMode="Fatecarver",
    paEnabled=true,paOn_vigor=true,paOn_caltrops=true,paOn_detonation=true,paOn_trample=true,paShowTime=true,paShowCount=true,paFraction=false,paBadge=true,
    paMainX=32,paMainY=33,paMainSize=0,
    paTimeX=15,paTimeY=54,paCountX=49,paCountY=54,paTimeSize=16,paCountSize=16,
    paTimeColor={1,.84,.37,1},paCountColor={1,.94,.67,1},
    attrEnabled=true,attrLayout="Pyramid",attrCustomSkin=true,attrSplit=false,attrWidth=237,attrScale=1,attrGap=2,attrCleanGlow=true,
    attrTextSize=20,attrTextOffsetY=0,attrFont="HUD font",attrOutline="thick-outline",attrFormat="Short",attrPercent=true,attrLowWarning=true,attrShieldValue=true,
    attrX=0,attrY=264,attrHealthX=0,attrHealthY=0,attrMagickaX=0,attrMagickaY=0,attrStaminaX=0,attrStaminaY=0,
    moveTogether=false,editSnap=5,editAxis="Free",
}
-- Each unit uses one scan, but has two independently configured widgets.
local EFFECT_GRID_KEYS={"Enabled","Locked","Font","Outline","Permanent","Columns","Size","Gap","Grow","SingleRow","Sort","HighlightDebuffs","FontSize","StackSize","Stacks","Fill","Flash","FlashSeconds","Mine","WhitelistOnly"}
for _,p in ipairs({"effectSelf","effectTarget"}) do
    for _,key in ipairs(EFFECT_GRID_KEYS) do APPEARANCE[p.."Debuff"..key]=APPEARANCE[p..key] end
end
APPEARANCE.effectSelfDebuffX,APPEARANCE.effectSelfDebuffY=-805,705
APPEARANCE.effectTargetDebuffX,APPEARANCE.effectTargetDebuffY=-806,145
APPEARANCE.effectSelfDebuffSingleRow=true
APPEARANCE.effectTargetDebuffMine=true
-- Target debuffs are useful offensive timers, not personal warnings.
-- Keep the normal buff visual style, with optional per-group highlights.
APPEARANCE.effectTargetDebuffHighlightDebuffs=false
-- Only these faces are offered: Rajdhani Bold/SemiBold (bundled .slug, see
-- Fonts.xml) and ESO's own Univers 67 / Univers 57. Saved choices of any
-- other face are reset by NormalizeFonts.
local GAME_FONTS={
    {"Univers 67","$(BOLD_FONT)"},
    {"Univers 57","$(MEDIUM_FONT)"},
}
local FONTS={}
for _,row in ipairs(GAME_FONTS) do FONTS[row[1]]=row[2] end
FONTS[REFERENCE_FONT]=REFERENCE_FONT_PATH
FONTS[SEMIBOLD_FONT]=SEMIBOLD_FONT_PATH
function A:FontChoices()
    local choices={REFERENCE_FONT,SEMIBOLD_FONT}
    for _,row in ipairs(GAME_FONTS) do choices[#choices+1]=row[1] end
    return choices
end
-- Vertical correction for text centered in a fixed box, in em (font size)
-- units; positive moves the text down. Measured in game: ESO centers the
-- outlined Rajdhani .slug about 0.22 em above the box center. Fonts not
-- listed here use 0. Values are multiplied by the label's font size.
local FONT_VERTICAL_NUDGE={
    [REFERENCE_FONT_PATH]=.22,
    [SEMIBOLD_FONT_PATH]=.22,
}
function A:FontVerticalNudge(path,size)
    local em=path and FONT_VERTICAL_NUDGE[path] or 0
    return math.floor(em*(size or 0)+.5)
end
function A:ResolveFont(face)
    return FONTS[face]
end
-- ESO's own faces only. These render the selected outline natively, so a
-- label needs no contour copies (fewer controls, one SetText per change).
local GAME_FONT_PATHS={}
for _,row in ipairs(GAME_FONTS) do GAME_FONT_PATHS[row[1]]=row[2] end
function A:GameFontChoices()
    local choices={"Off"}
    for _,row in ipairs(GAME_FONTS) do choices[#choices+1]=row[1] end
    return choices
end
function A:GameFont(name)
    return name and name~="Off" and GAME_FONT_PATHS[name] or nil
end
function A:NormalizeFonts()
    if not FONTS[self.settings.fontFace] then self.settings.fontFace=DEFAULT_FONT end
    if self.settings.attrFont~="HUD font" and not FONTS[self.settings.attrFont] then self.settings.attrFont="HUD font" end
    if self.settings.setCooldownFont~="HUD font" and not FONTS[self.settings.setCooldownFont] then self.settings.setCooldownFont="HUD font" end
    for _,key in ipairs({"effectSelfFont","effectSelfDebuffFont","effectTargetFont","effectTargetDebuffFont","offBalanceFont"}) do
        local face=self.settings[key]
        if face~=nil and face~="HUD font" and not FONTS[face] then self.settings[key]="HUD font" end
    end
    for _,key in ipairs({"effectPerformanceFont","setCooldownPerformanceFont"}) do
        if not self:GameFont(self.settings[key]) then self.settings[key]="Off" end
    end
end
-- Slot-duration data may depend on ESO's timer setting even while its bar is
-- hidden. While enabled, keep it on; restore the previous value on disable.
function A:SyncNativeTimers()
    if not (GetSetting and SetSetting and SETTING_TYPE_UI and UI_SETTING_SHOW_ACTION_BAR_TIMERS) then return end
    local s=self.settings
    if self.syncingNativeTimers then return end
    self.syncingNativeTimers=true
    if s.nativeTimersRestore then
        -- If the player already turned timers back on, their newer choice wins.
        local current=GetSetting(SETTING_TYPE_UI,UI_SETTING_SHOW_ACTION_BAR_TIMERS)
        if tonumber(current)==0 and tonumber(s.nativeTimersRestore)~=0 then
            SetSetting(SETTING_TYPE_UI,UI_SETTING_SHOW_ACTION_BAR_TIMERS,s.nativeTimersRestore)
        end
        s.nativeTimersRestore=nil
    end
    local current=GetSetting(SETTING_TYPE_UI,UI_SETTING_SHOW_ACTION_BAR_TIMERS)
    if s.enabled then
        if tonumber(current)==0 then
            if s.forceTimersRestore==nil then s.forceTimersRestore=tostring(current) end
            SetSetting(SETTING_TYPE_UI,UI_SETTING_SHOW_ACTION_BAR_TIMERS,"1")
        end
    elseif s.forceTimersRestore~=nil then
        if tonumber(current)==1 then SetSetting(SETTING_TYPE_UI,UI_SETTING_SHOW_ACTION_BAR_TIMERS,s.forceTimersRestore) end
        s.forceTimersRestore=nil
    end
    self.syncingNativeTimers=nil
end
-- IsHidden can include a parent's visibility during a scene transition.
-- Own the label's local hidden flag instead: sibling contours must follow
-- the label even while their common parent is hidden by the game menu.
local function locallyHidden(control)
    if control.IsControlHidden then return control:IsControlHidden() end
    return control:IsHidden()
end
-- Kept as a no-op for existing widget callbacks; each label now draws once.
local function syncOutline() end
local function labelHidden(label,hidden,refresh)
    if locallyHidden(label)~=hidden then label:SetHidden(hidden); syncOutline(label)
    elseif refresh then syncOutline(label) end
end
-- Vertical correction for faces ESO does not center (outlined Rajdhani .slug,
-- see FONT_VERTICAL_NUDGE), applied to every label in one place: the label's
-- SetAnchor adds its current correction, so any module positioning it keeps
-- the correction, and a font change moves the label once by the difference.
local function setLabelNudge(label,nudge)
    if not label.vabNudgeHook then
        if nudge==0 or not label.SetAnchor then return end
        local setAnchor=label.SetAnchor
        label.SetAnchor=function(self,point,relativeTo,relativePoint,x,y,...)
            return setAnchor(self,point,relativeTo,relativePoint,x or 0,(y or 0)+(self.vabNudge or 0),...)
        end
        label.vabNudgeHook=true
    end
    local old=label.vabNudge or 0
    if old==nudge then return end
    label.vabNudge=nudge
    if not label.GetAnchor then return end
    local anchors={}
    for i=0,1 do
        local valid,point,relativeTo,relativePoint,x,y,constrains=label:GetAnchor(i)
        if valid then anchors[#anchors+1]={point,relativeTo,relativePoint,x or 0,(y or 0)-old,constrains} end
    end
    if #anchors==0 then return end
    label:ClearAnchors()
    for _,a in ipairs(anchors) do
        if a[6]~=nil then label:SetAnchor(a[1],a[2],a[3],a[4],a[5],a[6]) else label:SetAnchor(a[1],a[2],a[3],a[4],a[5]) end
    end
end
A.SetLabelNudge=setLabelNudge
-- Opened windows go in front of the HUD, which shares their draw tier;
-- otherwise the newest window only comes forward after a click.
function A.RaiseWindow(w)
    if w and w.BringWindowToTop then pcall(w.BringWindowToTop,w) end
end
-- The HUD can be shown after a window opened (ESO enters UI mode a moment
-- later); keep any open Zera UI window in front of it.
function A:RaiseOpenWindows()
    local windows={rawget(_G,"ZeraUISkillTracking"),self.paEditor,self.fontComparison}
    for i=1,3 do
        local w=windows[i]
        if w and w.IsHidden and not w:IsHidden() then A.RaiseWindow(w) end
    end
end
function A:ApplyNativeFont(label,resolved,size,style,compactOutline)
    local fallback=FONTS[DEFAULT_FONT]
    local strong=compactOutline=="strong"
    local generation=self.fontGeneration or 0
    if label.vabFontGeneration==generation and label.vabFontPath==resolved and label.vabFontSize==size and label.vabFontStyle==style and label.vabFontOutline==compactOutline then return true end
    label.vabFontGeneration=nil
    local spec=function(path) return string.format("%s|%d|%s",path,math.floor(size+.5),style) end
    -- Keep native labels, opacity, draw level and text intact. Never replace
    -- the label with texture glyphs. Native font failure returns to Univers.
    label:SetFont(spec(fallback))
    local fallbackFace=label.GetFont and label:GetFont()
    label.vabOutlineCount=0
    label.vabWeightCount=0
    -- Native label outline only: no additional contour or weight controls.
    local useOutline=false
    if strong then resolved=resolved or fallback end
    if resolved and (resolved~=fallback or strong) then
        local chosen=useOutline and string.format("%s|%d|normal",resolved,math.floor(size+.5)) or spec(resolved)
        local face=strong and string.format("%s|%d|thick-outline",resolved,math.floor(size+.5)) or chosen
        local ok,result=pcall(label.SetFont,label,face)
        local custom=resolved:lower():sub(-5)==".slug" and not resolved:lower():find("^esoui/")
        -- SetFont may silently retain the previous face, or yield zero glyph
        -- metrics. Test the resolved face without changing the visible text.
        local silentFailure=false
        if ok and result~=false and custom then
            if label.GetFont and fallbackFace and label:GetFont()==fallbackFace then silentFailure=true end
            if label.GetStringWidth then
                local measured,width=pcall(label.GetStringWidth,label,"0123456789")
                if not measured or type(width)~="number" or width<=0 then silentFailure=true end
            end
        end
        if not ok or result==false or silentFailure then
            if not strong then label:SetFont(spec(fallback)); syncOutline(label); setLabelNudge(label,0); return false end
            chosen=string.format("%s|%d|normal",fallback,math.floor(size+.5)); label:SetFont(string.format("%s|%d|thick-outline",fallback,math.floor(size+.5)))
            resolved=nil
        end
    end
    syncOutline(label)
    if resolved then
        label.vabFontGeneration=generation; label.vabFontPath=resolved; label.vabFontSize=size; label.vabFontStyle=style; label.vabFontOutline=compactOutline
    end
    setLabelNudge(label,resolved and self:FontVerticalNudge(resolved,size) or 0)
    return resolved~=nil
end
local function copyValue(v)
    if type(v)~="table" then return v end
    local copy={}; for i,x in ipairs(v) do copy[i]=x end; return copy
end
if ZO_CreateStringId then ZO_CreateStringId("SI_BINDING_NAME_VURAL_ACTION_BAR_SETTINGS","Open Zera UI settings") end
local function clamp(x) return math.max(0, math.min(1, x or 0)) end
local function boundedSize(value,default,minSize,maxSize)
    local n=tonumber(value)
    if not n or n~=n or n==math.huge or n==-math.huge then n=tonumber(default) or minSize end
    if n~=n or n==math.huge or n==-math.huge then n=minSize end
    return math.max(minSize,math.min(maxSize,math.floor(n+.5)))
end
local function seconds(ms) return math.max(0, (ms or 0) / 1000) end
-- Native action-slot totals can exceed the skill's whole-second tooltip
-- duration by a few hundred milliseconds. Limit only the opening integer
-- display when both durations are known and differ by at most 500 ms.
-- Keep the actual expiry, decimals, fractional skill durations and custom
-- effect timers untouched. Ignore ten nanoseconds of float boundary noise.
local function wholeSeconds(t,durationMs,skillDurationMs)
    local n=math.ceil(t>0.00000001 and t-0.00000001 or t)
    if type(durationMs)=="number" and durationMs>0 then
        local remainingMs=t*1000
        if type(skillDurationMs)=="number" and skillDurationMs>0 and skillDurationMs%1000==0
            and durationMs>skillDurationMs and durationMs<=skillDurationMs+500
            and remainingMs>skillDurationMs and remainingMs<=durationMs+0.00001 then
            local nominal=skillDurationMs/1000
            if n>nominal then n=nominal end
        elseif remainingMs>durationMs and remainingMs<=durationMs+500 then
            local rounded=durationMs>0.00001 and durationMs-0.00001 or durationMs
            local ceiling=math.ceil(rounded/1000)
            if n>ceiling then n=ceiling end
        end
    end
    return n
end
local function timeText(t,durationMs,skillDurationMs)
    if t <= 0 then return "" end
    if t <= A.settings.decimalSeconds then return string.format("%.1f", t) end
    return tostring(wholeSeconds(t,durationMs,skillDurationMs))
end
local function place(c, w, h, x, y, parent)
    c:SetDimensions(w, h)
    c:SetAnchor(TOPLEFT, parent, TOPLEFT, x, y)
    return c
end
local function texture(parent, file, w, h, x, y, level)
    local c = WM:CreateControl(nil, parent, CT_TEXTURE)
    place(c,w,h,x,y,parent)
    if file then c:SetTexture(file) end
    c:SetDrawLayer(DL_CONTROLS)
    c:SetDrawLevel(level or 0)
    return c
end
local function text(parent, size, w, h, x, y, level)
    local c = WM:CreateControl(nil,parent,CT_LABEL)
    place(c,w,h,x,y,parent)
    c:SetFont(string.format("$(BOLD_FONT)|%d|thick-outline",size))
    c:SetHorizontalAlignment(TEXT_ALIGN_CENTER)
    c:SetVerticalAlignment(TEXT_ALIGN_CENTER)
    c:SetDrawLayer(DL_CONTROLS)
    c:SetDrawLevel(level or 8)
    c.vabOwner=parent; c.vabLevel=level or 8; c.vabHA=TEXT_ALIGN_CENTER; c.vabW=w; c.vabH=h
    c:SetColor(1,1,1,1)
    return c
end
local function panel(parent,w,h,x,y)
    local c = WM:CreateControl(nil,parent,CT_CONTROL)
    return place(c,w,h,x,y,parent)
end
-- Single screenshot of all native candidates; no separate per-element fonts,
-- no DDS glyphs, no changes to the live HUD or saved settings.
function A:ToggleFontComparison()
    if self.fontComparison and not self.fontComparison:IsHidden() then
        self.fontComparison:SetHidden(true); return
    end
    if not self.fontComparison then
        local win=WM:CreateTopLevelWindow(ADDON.."FontComparison")
        win:SetDimensions(850,785)
        win:SetAnchor(CENTER,GuiRoot,CENTER,0,0)
        win:SetDrawTier(DT_HIGH)
        win:SetMouseEnabled(true)
        texture(win,PATH.."castbase.dds",850,785,0,0,0)
        local title=text(win,22,780,35,12,8,15)
        title:SetText("ESO & Rajdhani | 30px sample | red line = box center")
        self.fontCompareNote=text(win,14,826,25,12,44,15)
        self.fontCompareRows={}
        local rows={{REFERENCE_FONT,REFERENCE_FONT_PATH},{SEMIBOLD_FONT,SEMIBOLD_FONT_PATH}}
        for _,row in ipairs(GAME_FONTS) do rows[#rows+1]=row end
        for i,row in ipairs(rows) do
            local col=(i-1)%2
            local y=75+math.floor((i-1)/2)*58
            local x=12+col*420
            local bg=texture(win,PATH.."casttrack.dds",405,54,x,y,1)
            local name=text(win,14,395,19,x+5,y,15)
            name:SetHorizontalAlignment(TEXT_ALIGN_LEFT); name.vabHA=TEXT_ALIGN_LEFT
            -- Alignment guide: a dark box the size of the sample label and a
            -- one-pixel red line at its vertical center. Text that is centered
            -- correctly has the line through the middle of its digits.
            local box=texture(win,PATH.."square.dds",395,34,x+5,y+19,2)
            box:SetColor(.08,.08,.08,.85)
            local mid=texture(win,PATH.."square.dds",395,1,x+5,y+36,16)
            mid:SetColor(1,.15,.15,.9)
            local sample=text(win,30,395,34,x+5,y+19,15)
            sample:SetHorizontalAlignment(TEXT_ALIGN_LEFT); sample.vabHA=TEXT_ALIGN_LEFT
            sample:SetText("24.6k 100%  15 8 9 0.5")
            self.fontCompareRows[i]={name=name,sample=sample,font=row[1],x=x+5,y=y+19}
        end
        local close=WM:CreateControl(nil,win,CT_BUTTON)
        place(close,82,30,758,10,win)
        close:SetFont("$(BOLD_FONT)|16|thick-outline")
        close:SetNormalTexture(PATH.."square.dds")
        close:SetMouseOverTexture(PATH.."frame.dds")
        close:SetPressedTexture(PATH.."square.dds")
        close:SetDrawLayer(DL_CONTROLS); close:SetDrawLevel(20)
        close:SetText("Close"); close:SetMouseEnabled(true)
        close:SetHandler("OnClicked",function() win:SetHidden(true) end)
        self.fontComparison=win
    end
    self.fontCompareNote:SetText("Style: "..self.settings.fontStyle.." | Optional .slug fonts require installation; detected failures use Univers 67.")
    for i,row in ipairs(self.fontCompareRows) do
        row.sample.vabFontGeneration=nil -- explicit comparison rechecks installed fonts
        local ok=self:ApplyNativeFont(row.sample,FONTS[row.font],30,self.settings.fontStyle)
        local nudge=ok and self:FontVerticalNudge(FONTS[row.font],30) or 0
        row.sample:ClearAnchors(); row.sample:SetAnchor(TOPLEFT,self.fontComparison,TOPLEFT,row.x,row.y)
        row.name:SetText(string.format("%02d  %s%s%s",i,row.font,ok and "" or " (fallback)",nudge~=0 and string.format("  [%+d px]",nudge) or ""))
    end
    self.fontComparison:SetHidden(false)
    A.RaiseWindow(self.fontComparison)
end
-- Use native ESO text controls for every number. In 0.9.0 the glyph
-- textures parented under labels did not render in the live game.
local function color(t,r,g,b,a)
    a=a or 1
    local previous=t.vabColor
    if t.vabOwner and previous and previous[1]==r and previous[2]==g and previous[3]==b and previous[4]==a then return end
    t:SetColor(r,g,b,a)
    if t.vabOwner then
        t.vabColor={r,g,b,a}
        for i=1,t.vabWeightCount or 0 do t.vabWeight[i]:SetColor(r,g,b,a) end
    end
end
local function paint(t,c) color(t,c[1],c[2],c[3],c[4]) end
local function reposition(c,parent,x,y)
    c:ClearAnchors(); c:SetAnchor(TOPLEFT,parent,TOPLEFT,x,y)
end
-- Center-anchored two-pass effect: fixed hot edge plus expanding outline.
-- Render uses the current frame time, independent of the API polling rate.
local function glowControls(s,p,x,y,base,isRound)
    local name = isRound and "ringglow.dds" or "glow.dds"
    local outer = isRound and "ringwave.dds" or "wave.dds"
    s.glowSize=base
    s.glow=texture(p,PATH..name,base,base,0,0,5)
    s.wave=texture(p,PATH..outer,base,base,0,0,4)
    local burstSize=isRound and base-20 or base-26
    s.burst=texture(p,PATH..(isRound and "ringburst.dds" or "burst.dds"),burstSize,burstSize,0,0,4)
    for _,t in ipairs({s.glow,s.wave,s.burst}) do
        t:ClearAnchors(); t:SetAnchor(CENTER,p,TOPLEFT,x,y)
        t:SetAlpha(0); t:SetHidden(true)
    end
end
-- Exact ability key (including all three Scribing scripts), never bar position.
-- Sparse rules inherit live global defaults; no extra timers or allocations.
function A:SkillOption(slot,key)
    local rule=not self.preview and slot.visualKey and self.settings.skillVisualRules and self.settings.skillVisualRules[slot.visualKey]
    if rule and rule[key]~=nil then return rule[key] end
    if key=="loopStacks" and not self.preview and slot.nwSlot and self.settings.showNothingWasted then return 10 end
    return self.settings[key]
end
local function flash(slot,expiry,soft)
    if not A.settings.animations then return end
    -- Set widget tiles have their own switch (setCooldownProcFlash).
    if expiry and not slot.widget and not A:SkillOption(slot,"expiryGlow") then return end
    if not expiry and slot.abilityKey and not A:SkillOption(slot,"pressFlash") then return end
    if soft then
        color(slot.glow,1,.78,.24); color(slot.wave,1,.78,.24); color(slot.burst,1,.78,.24)
    elseif slot.whipFlash then
        paint(slot.glow,A.settings.glowColor); paint(slot.wave,A.settings.glowColor); paint(slot.burst,A.settings.glowColor)
    end
    slot.whipFlash=soft or nil
    local strength=A.settings.glowStrength*(soft and .80 or 1)
    slot.flashAt=GetFrameTimeMilliseconds()
    slot.flashExpiry=expiry or false
    A.animated[slot]=true
    slot.glow:SetHidden(false); slot.wave:SetHidden(false)
    slot.burst:SetHidden(false); slot.burst:SetAlpha(.3*A.settings.burstStrength*strength)
    slot.glow:SetAlpha(.95*strength); slot.wave:SetAlpha(0)
    slot.wave:SetDimensions(slot.glowSize,slot.glowSize)
end
local function clearFlash(slot)
    slot.glow:SetAlpha(0); slot.wave:SetAlpha(0)
    slot.burst:SetAlpha(0); slot.burst:SetHidden(true)
    slot.glow:SetHidden(true); slot.wave:SetHidden(true)
    if slot.whipFlash then
        paint(slot.glow,A.settings.glowColor); paint(slot.wave,A.settings.glowColor); paint(slot.burst,A.settings.glowColor); slot.whipFlash=nil
    end
    A.animated[slot]=nil
end
-- Pressed-button feedback: the icon and its duration fill sink a few pixels
-- into the frame and a pale bevel fades out (about 200 ms). Geometry is only
-- touched while the animation runs; the timer text and frame stay put.
local PRESS_MS,PRESS_DEPTH=200,3
local function startPress(slot)
    if not A.settings.pressSink or not slot.pressRing then return end
    local now=GetFrameTimeMilliseconds()
    local running=A.pressAnims[slot]
    if running and now-running<PRESS_MS*.6 then return end
    A.pressAnims[slot]=now
    slot.pressRing:SetHidden(false)
end
local function setPressDepth(slot,d)
    if slot.pressDepth==d then return end
    slot.pressDepth=d
    local inner=INNER-2*d
    slot.icon:SetDimensions(inner,inner)
    slot.icon:ClearAnchors(); slot.icon:SetAnchor(TOPLEFT,slot.container,TOPLEFT,INSET+d,INSET+d)
    slot.fill:SetWidth(inner)
    slot.fill:ClearAnchors(); slot.fill:SetAnchor(BOTTOMLEFT,slot.container,BOTTOMLEFT,INSET+d,-(INSET+d))
    slot.pressInner=d>0 and inner or nil
    if slot.lastHeight then
        local h=math.min(slot.lastHeight,inner); slot.fill:SetHeight(math.max(.1,h))
    end
end
local function renderPress(slot,start,now)
    local elapsed=now-start
    if elapsed>=PRESS_MS then
        setPressDepth(slot,0); slot.pressRing:SetAlpha(0); slot.pressRing:SetHidden(true)
        A.pressAnims[slot]=nil; return
    end
    local k=elapsed<60 and elapsed/60 or elapsed<110 and 1 or 1-(elapsed-110)/(PRESS_MS-110)
    k=k*k*(3-2*k)
    setPressDepth(slot,math.floor(PRESS_DEPTH*k*2+.5)/2)
    slot.pressRing:SetAlpha(.7*(1-elapsed/PRESS_MS)^1.4)
end
local function renderFlash(slot,now)
    local elapsed=math.max(0,now-slot.flashAt)
    local life=slot.flashExpiry and A.settings.expiryMs or A.settings.pressMs
    local strength=A.settings.glowStrength*(slot.whipFlash and .80 or 1)
    local hold=life*(slot.flashExpiry and .33 or .42)
    if elapsed>=life then clearFlash(slot); return end
    local edge=elapsed<hold and 1 or 1-clamp((elapsed-hold)/(life-hold))
    local p=clamp((elapsed-life*.20)/(life*.80))
    local ease=1-(1-p)^2
    local size=slot.glowSize*(1+(slot.flashExpiry and .55 or .66)*ease)
    slot.glow:SetAlpha(edge^1.22*strength)
    slot.wave:SetDimensions(size,size)
    slot.wave:SetAlpha((p>0 and .76*(1-p)^1.3 or 0)*strength)
    local t=elapsed/math.max(1,life)
    local burst=t<.14 and (.28+.72*t/.14) or math.max(0,1-(t-.14)/.31)^2
    slot.burst:SetAlpha(burst*A.settings.burstStrength*strength)
end
local function makeSlot(parent,x,y,staticSample)
    local s = {}
    s.container = panel(parent,SIZE,SIZE,x,y)
    local p = s.container
    s.background = texture(p,PATH .. "square.dds",SIZE,SIZE,0,0,0)
    s.icon = texture(p,nil,INNER,INNER,INSET,INSET,1)
    s.fill = texture(p,PATH .. "fill.dds",INNER,INNER,INSET,INSET,2)
    s.fill:ClearAnchors()
    s.fill:SetAnchor(BOTTOMLEFT,p,BOTTOMLEFT,INSET,-INSET)
    s.frame = texture(p,PATH .. "frame.dds",SIZE,SIZE,0,0,3)
    if not staticSample then
    glowControls(s,p,SIZE/2,SIZE/2,SIZE+26,false)
    s.proc=texture(p,PATH.."procglow.dds",SIZE+20,SIZE+20,-10,-10,6)
    s.proc:SetHidden(true)
    s.toggleGlow=texture(p,PATH.."toggleglow.dds",SIZE,SIZE,0,0,6)
    s.toggleGlow:SetHidden(true)
    -- Solid gold edge under the travelling loop light: makes the warning
    -- readable at a glance instead of a thin moving highlight only.
    -- Two stacked glow lines give a thick border that glows outward and
    -- leaves the icon itself untinted.
    s.goldBase=texture(p,PATH.."glow.dds",SIZE+34,SIZE+34,-17,-17,6)
    s.goldBase:SetColor(1,.76,.22,1); s.goldBase:SetHidden(true)
    s.goldBase2=texture(p,PATH.."glow.dds",SIZE+30,SIZE+30,-15,-15,6)
    s.goldBase2:SetColor(1,.76,.22,1); s.goldBase2:SetHidden(true)
    s.goldLoop=texture(p,PATH.."goldloop.dds",82,82,-9,-9,7)
    s.goldLoop:SetTextureCoords(0,1/8,0,1/4); s.goldLoop:SetHidden(true)
    -- Pale bevel shown while the button is pressed in.
    s.pressRing=texture(p,PATH.."procglow.dds",SIZE+10,SIZE+10,-5,-5,8)
    s.pressRing:SetColor(.95,.90,.76,1); s.pressRing:SetAlpha(0); s.pressRing:SetHidden(true)
    end
    s.timer = text(p,A.settings.timerSize,SIZE,SIZE,0,1,15)
    s.stackBadge=texture(p,PATH.."stackbadge.dds",26,24,SIZE-28,2,17)
    s.stackBadge:SetHidden(true)
    s.stack = text(p,A.settings.stackSize,26,24,SIZE-28,1,19)
    color(s.stack,.44,.82,1)
    s.target=text(p,16,20,20,1,1,9)
    if not staticSample then
        s.estimate = text(p,16,20,20,22,1)
        color(s.estimate,1,.82,.28); s.estimate:SetText("~"); s.estimate:SetHidden(true)
    end
    s.extraTimers={}
    s.expiryActive={}
    for i=2,3 do
        local label=text(p,16,30,20,i==2 and 1 or SIZE-31,SIZE-20,10)
        if i==2 then color(label,.40,.90,1) else color(label,1,.82,.30) end
        label:SetHidden(true); s.extraTimers[i]=label
    end
    s.lastText, s.lastStack, s.lastRemaining = "", "", 0
    return s
end
local function makeMeter(parent,x,y,size,key,isUltimate)
    local m = { size = size }
    m.container = panel(parent,size,size,x,y)
    local p = m.container
    m.base = texture(p,PATH .. "circle.dds",size,size,0,0,0)
    -- Crop arbitrary game textures to a disc using matching UV strips.
    -- No square corners, no opaque mask covering the background, no frame work.
    local iconSize = math.floor(size*.84)
    local origin=(size-iconSize)/2
    m.icon=panel(p,iconSize,iconSize,origin,origin)
    m.iconSlices={}
    local strips=math.min(32,math.ceil(iconSize/2))
    local j=0
    local function edge(i)
        local dy=math.abs((i+.5)/strips-.5)*2
        return math.floor((.5-math.sqrt(math.max(0,1-dy*dy))/2)*iconSize+.5)
    end
    while j<strips do
        local inset=edge(j); local last=j+1
        -- Adjacent strips with the same pixel-aligned edge are one draw
        -- control, with at most half a native pixel of contour deviation.
        while last<strips and edge(last)==inset do last=last+1 end
        local top,bottom=j/strips,last/strips
        local left,right=inset/iconSize,1-inset/iconSize
        if right>left then
            local piece=texture(m.icon,nil,iconSize*(right-left),iconSize*(bottom-top),iconSize*left,iconSize*top,1)
            piece:SetTextureCoords(left,right,top,bottom)
            piece.vabUV={left,right,top,bottom}
            m.iconSlices[#m.iconSlices+1]=piece
        end
        j=last
    end
    m.aura=texture(p,PATH.."readyaura.dds",size*1.28,size*1.28,-size*.14,-size*.14,0)
    m.aura:SetHidden(true)
    m.arc = texture(p,PATH .. (isUltimate and "ultarc.dds" or "arc.dds"),size,size,0,0,isUltimate and 3 or 2)
    if isUltimate then
        m.activeRing=texture(p,PATH.."ultactive.dds",size*1.18,size*1.18,-size*.09,-size*.09,2)
        m.activeRing:SetHidden(true)
    end
    glowControls(m,p,size/2,size/2,size+20,true)
    m.value = text(p,math.floor(size*.26),size,size,0,0,15)
    m.sub = text(p,12,size,16,0,size*.73,15)
    m.key = text(p,13,size,18,0,size+2)
    m.key:SetText(key or "")
    A.hotkeys[#A.hotkeys+1]=m.key
    return m
end
local function meterAura(m,on,r,g,b,strength)
    on=on and A.settings.ringBloom
    if m.auraOn~=on then m.aura:SetHidden(not on); m.auraOn=on end
    if on and (m.auraR~=r or m.auraG~=g or m.auraB~=b or m.auraStrength~=strength) then
        color(m.aura,r,g,b,strength or .8); m.auraR,m.auraG,m.auraB,m.auraStrength=r,g,b,strength
    end
end
local function arc(m,f,r,g,b,a)
    local i = math.floor(clamp(f)*255+.5)
    local col,row = i%16,math.floor(i/16)
    if m.lastArc ~= i then
        m.arc:SetTextureCoords(col/16,(col+1)/16,row/16,(row+1)/16)
        m.lastArc = i
    end
    a=a or 1
    if m.arcR~=r or m.arcG~=g or m.arcB~=b or m.arcA~=a then
        color(m.arc,r,g,b,a); m.arcR,m.arcG,m.arcB,m.arcA=r,g,b,a
    end
end
local TOGGLE_PULSE_OPTIONS={overload="togglePulseOverload",cloak="togglePulseCloak",frenzy="togglePulseFrenzy",simmering="togglePulseFrenzy",sated="togglePulseFrenzy",guard="togglePulseGuard",banner="togglePulseBanner",mend="togglePulseMend",mendspirit="togglePulseMend",symbiosis="togglePulseMend",meditate="togglePulseMeditate",deepthoughts="togglePulseMeditate",introspection="togglePulseMeditate"}
function A:TogglePulseEnabled(group)
    local option=TOGGLE_PULSE_OPTIONS[group]
    return option and self.settings.toggleGlow and self.settings.togglePulse
end
function A:SetTogglePulse(control,active,strength)
    if active then
        self.togglePulses[control]=strength
    else
        self.togglePulses[control]=nil
        if control.vabToggleAlpha~=strength then control:SetAlpha(strength); control.vabToggleAlpha=strength end
    end
end
local function ultimateRing(m,active,charge,ready,toggleGroup)
    local normal=A.settings.ultimateColor
    local toggle=toggleGroup and A.settings.toggleGlow
    local overload=toggleGroup=="overload"
    local lightning=overload and toggle
    local running=toggle and A.settings.togglePulseColor or A.settings.activeUltColor
    active=active or not not toggle
    local gold=ready and not overload and A.settings.ultimateReadyGlow and A.settings.animations and not m.container:IsHidden()
    local showRing=active or gold
    if m.isActiveRing~=showRing then
        m.activeRing:SetHidden(not showRing)
        m.isActiveRing=showRing
    end
    A:SetTogglePulse(m.activeRing,not m.container:IsHidden() and ((toggle and A:TogglePulseEnabled(toggleGroup)) or (gold and not active)),toggle and A.settings.toggleGlowStrength or 1)
    -- Swap the existing active-ring texture, never create another control
    -- during combat. Overload is a distinct state even if its cost is met.
    local ringTexture=lightning and "ultlightning.dds" or "ultactive.dds"
    if m.activeTexture~=ringTexture then
        m.activeRing:SetTexture(PATH..ringTexture)
        m.activeTexture=ringTexture
    end
    local rotate=lightning and A.settings.animations and A:TogglePulseEnabled(toggleGroup) and not m.container:IsHidden()
    if m.lightningRotating and not rotate then
        if m.activeRing.SetTextureRotation then m.activeRing:SetTextureRotation(0) end
        m.lightningStep=nil
    end
    m.lightningRotating=rotate
    if showRing then
        -- An active-effect glow is independent of the gold charge arc.
        local ringColor=active and running or normal
        if m.activeRingColor~=ringColor then
            paint(m.activeRing,ringColor)
            m.activeRingColor=ringColor
        end
    end
    arc(m,charge,normal[1],normal[2],normal[3],normal[4])
    local c=gold and normal or (active and running or normal)
    -- While Overload is active the blue ring owns the entire glow layer.
    -- Keep the metallic charge arc and numerical resource value unchanged.
    meterAura(m,active or (ready and not overload),c[1],c[2],c[3],gold and .95 or (active and .45 or .68))
    A:SetTogglePulse(m.aura,gold and A.settings.ringBloom,1)
end
-- The engine may return the current weapon's elemental icon for an inactive
-- destruction-staff bar. Preserve the actual icon observed on that bar while
-- it was active, including any equipped skill style. Never reuse it after a
-- different wall morph or weapon type is equipped.
local WALL_ICON_FAMILY={
    [28858]=1,[28807]=1,[28854]=1,[28849]=1,
    [39052]=2,[39053]=2,[39073]=2,[39067]=2,
    [39011]=3,[39012]=3,[39018]=3,[39028]=3,
}
local function wallWeapon(category)
    if not GetItemWeaponType or BAG_WORN==nil then return end
    local equip=category==PRIMARY and EQUIP_SLOT_MAIN_HAND or category==BACKUP and EQUIP_SLOT_BACKUP_MAIN
    if equip==nil then return end
    local weapon=GetItemWeaponType(BAG_WORN,equip)
    if (WEAPONTYPE_FIRE_STAFF and weapon==WEAPONTYPE_FIRE_STAFF) or
       (WEAPONTYPE_FROST_STAFF and weapon==WEAPONTYPE_FROST_STAFF) or
       (WEAPONTYPE_LIGHTNING_STAFF and weapon==WEAPONTYPE_LIGHTNING_STAFF) then return weapon end
end
local function setIcon(s,slot,category)
    local icon = GetSlotTexture(slot,category)
    local id=(category==PRIMARY or category==BACKUP) and slot>=3 and slot<=7 and GetSlotBoundId and GetSlotBoundId(slot,category)
    local family=id and WALL_ICON_FAMILY[id]
    local weapon=family and wallWeapon(category)
    local cached=s.wallIcon
    if cached and (cached.family~=family or cached.weapon~=weapon or cached.category~=category) then
        s.wallIcon=nil; cached=nil
    end
    if family and weapon then
        if category==A.active and not A.swapPending and icon and icon~="" then
            s.wallIcon={family=family,weapon=weapon,category=category,icon=icon}
        elseif cached then
            icon=cached.icon
        end
    end
    if icon and icon ~= "" then
        if s.iconPath~=icon then
            if s.iconSlices then for _,piece in ipairs(s.iconSlices) do local uv=piece.vabUV; piece:SetTexture(icon); piece:SetTextureCoords(uv[1],uv[2],uv[3],uv[4]) end
            else s.icon:SetTexture(icon) end
            s.iconPath=icon
        end
        if s.icon:IsHidden() then s.icon:SetHidden(false) end
    elseif not s.icon:IsHidden() then s.icon:SetHidden(true) end
end
local function meterDesaturation(m,value)
    if m.desaturation==value then return end
    m.desaturation=value
    for _,piece in ipairs(m.iconSlices) do piece:SetDesaturation(value) end
end
local function ultimateIcon(m,ready)
    meterDesaturation(m,ready and 0 or .65)
    local alpha=ready and 1 or .45
    if m.ultIconAlpha~=alpha then m.icon:SetAlpha(alpha); m.ultIconAlpha=alpha end
end
local function setText(label, value)
    if label.vabText ~= value then label:SetText(value); label.vabText = value; syncOutline(label,true,value) end
end
-- Metallic badges (stackbadge*.dds): the bevel takes about 12 % per side, so
-- text must fit the inner area. Real glyph widths from the game font
-- (GetStringWidth) make this work for every face and size: the font shrinks
-- first (not below 10 px, or the chosen size if smaller), then the badge
-- widens up to maxW. Measured only when the text, size or font changes.
local BADGE_BEVEL,BADGE_MIN_FONT=.12,10
local function badgeInner(w) return w-2*math.ceil(w*BADGE_BEVEL) end
A.BadgeInner=badgeInner
function A:FitBadgeText(label,font,style,outline,value,size,w,maxW)
    size=math.floor(size+.5)
    maxW=maxW or w
    -- Reuse the last fit while every input is unchanged. Compared field by
    -- field: building a key here made most of the addon's garbage.
    local generation=self.fontGeneration or 0
    if label.badgeFitValid and label.badgeFitValue==value and label.badgeFitInSize==size and label.badgeFitInW==w
        and label.badgeFitMaxW==maxW and label.badgeFitFont==font and label.badgeFitStyle==style and label.badgeFitGeneration==generation then
        self:ApplyNativeFont(label,font,label.badgeFitSize,style,outline)
        return label.badgeFitSize,label.badgeFitW,label.badgeFitOk
    end
    -- Native outlines are drawn outside the measured advance width.
    local pad=(style or ""):find("thick%-outline") and 4 or (style or ""):find("outline") and 2 or 0
    local function measure()
        if value=="" or not label.GetStringWidth then return 0 end
        local ok,width=pcall(label.GetStringWidth,label,value)
        return (ok and type(width)=="number" and width or 0)+pad
    end
    local floor=math.min(size,BADGE_MIN_FONT)
    local current=size
    self:ApplyNativeFont(label,font,current,style,outline)
    local width=measure()
    local room=badgeInner(w)
    local tries=0
    while width>room and current>floor and tries<8 do
        current=math.max(floor,math.min(current-1,math.floor(current*room/width)))
        self:ApplyNativeFont(label,font,current,style,outline)
        width=measure(); tries=tries+1
    end
    local fits=width<=room
    local inW=w
    if not fits and maxW>w then
        w=math.min(maxW,math.max(w,math.ceil(width/(1-2*BADGE_BEVEL))))
        while badgeInner(w)<width and w<maxW do w=w+1 end
        fits=width<=badgeInner(w)
    end
    label.badgeFitValid=true
    label.badgeFitValue,label.badgeFitInSize,label.badgeFitInW,label.badgeFitMaxW=value,size,inW,maxW
    label.badgeFitFont,label.badgeFitStyle,label.badgeFitGeneration=font,style,generation
    label.badgeFitSize,label.badgeFitW,label.badgeFitOk=current,w,fits
    return current,w,fits
end
-- Badge geometry, shared by the HUD and /zera fonttest.
local function stackCounterSize(stackSize,value)
    return math.max(24,math.min(60,math.ceil(stackSize*.76*math.max(1,#value)+10))),math.max(22,math.min(34,stackSize+6))
end
local function passiveBadgeSize(cornerSize,kind)
    local size=boundedSize(cornerSize,16,10,24)
    -- Two mastery timers must fit next to one another below Crux.
    if kind=="arcanist" then size=math.min(size,14) end
    return size,kind=="arcanist" and 30 or math.max(32,math.ceil(size*.67*3+6)),math.max(17,size+4)
end
local function recipientBadgeSize(targetSize,group)
    if group then return math.min(30,math.max(26,math.ceil(targetSize*.67*2+8))),math.max(18,targetSize+4) end
    return math.min(30,math.max(20,math.ceil(targetSize*.67*2+6))),math.max(20,targetSize+4)
end
local function stackBadgeSize(size,value)
    return math.max(15,math.min(36,math.ceil(size*.76*math.max(1,#value)+5))),math.max(14,size+3)
end
local function setStack(s,count)
    local cfg=A.settings
    if not A.preview and s.suppressStack then count=0 end
    s.displayedStack=count
    local value=(s.isCharge and cfg.showCharges or not s.isCharge and cfg.showStacks) and count>0 and tostring(count) or ""
    local visible=cfg.stackBadge and value~=""
    local ready=visible and not s.isCharge and count>=A:SkillOption(s,"loopStacks")
    if s.stackBadgeReady~=ready then
        s.stackBadge:SetTexture(PATH..(ready and "stackbadge-ready.dds" or "stackbadge.dds")); s.stackBadgeReady=ready
    end
    local badgeVisible=visible and not s.paActive
    if s.stackBadge:IsHidden()==badgeVisible then s.stackBadge:SetHidden(not badgeVisible) end
    if value=="" then setText(s.stack,""); return end
    local width,height=stackCounterSize(cfg.stackSize,value)
    local _
    _,width=A:FitBadgeText(s.stack,A.effectiveFont or A:ResolveFont(cfg.fontFace),cfg.fontStyle,true,value,cfg.stackSize,width,60)
    if s.stackBadgeWidth~=width or s.stackBadgeHeight~=height then
        s.stackBadgeWidth,s.stackBadgeHeight=width,height
        -- Grow around the original counter center, not the outer corner.
        -- Otherwise increasing the font moves the number toward the icon.
        local x,y=49-width/2,13-height/2
        s.stackBadge:SetDimensions(width,height); reposition(s.stackBadge,s.container,x,y+1)
        s.stack:SetDimensions(width,height); reposition(s.stack,s.container,x,y)
    end
    if s.stackReady~=ready or s.stackCharge~=s.isCharge then
        s.stackReady=ready
        s.stackCharge=s.isCharge
        if ready then color(s.stack,1,.89,.55) elseif s.isCharge then paint(s.stack,cfg.chargeColor) else paint(s.stack,cfg.stackColor) end
    end
    setText(s.stack,value)
end
local function setTint(label,t,r,g,b)
    local state=0
    if A.settings.warningColors and t>0 then
        if t<=A.settings.lastSeconds then state=1 elseif t<=A.settings.soonSeconds then state=2 end
    end
    if label.timerTint==state then return end
    label.timerTint=state
    if state==1 then paint(label,A.settings.lastColor)
    elseif state==2 then paint(label,A.settings.soonColor)
    elseif r then color(label,r,g,b) else paint(label,A.settings.normalColor) end
end
local function setCost(label,cost,ultimate,blocked)
    setText(label,cost and cost>0 and tostring(cost) or "")
    local ready=cost and cost>0 and ultimate>=cost and not blocked or false
    if label.ready~=ready then
        paint(label,ready and A.settings.readyColor or A.settings.unreadyColor)
        label.ready=ready
    end
end
local function changeNative(control, hide)
    if not control or not control.GetAlpha then return end
    if hide then
        if A.nativeAlpha[control] == nil then A.nativeAlpha[control] = control:GetAlpha() end
        control:SetAlpha(0)
    elseif A.nativeAlpha[control] ~= nil then
        control:SetAlpha(A.nativeAlpha[control]); A.nativeAlpha[control] = nil
    end
end
local function restoreNative()
    for c,v in pairs(A.nativeAlpha) do c:SetAlpha(v) end
    A.nativeAlpha = {}
end
function A:HideNative()
    -- The game fades ACTION_BAR_FRAGMENT back in on combat/HUD changes.
    -- Keep native controls functional; suppress their visual alpha only.
    changeNative(ZO_ActionBar1,true)
    if ZO_ActionBar1 and ZO_ActionBar1.GetNamedChild then
        for _,name in ipairs({"KeybindBG","WeaponSwap","Quickslot"}) do
            changeNative(ZO_ActionBar1:GetNamedChild(name),true)
        end
    end
    for i=3,8 do changeNative(_G["ActionButton"..i],true) end
    changeNative(_G.QuickslotButton,true)
    changeNative(_G.CompanionUltimateButton,true)
    if self.settings.showSynergy and (type(GetCurrentSynergyInfo)=="function" or type(GetSynergyInfo)=="function") then
        changeNative(ZO_SynergyTopLevel or (SYNERGY and SYNERGY.control),true)
    end
end
-- Use ESO's slot-aware tooltip, including the inactive hotbar and scribed skills.
-- Mouse handlers are only active in cursor mode; no per-frame tooltip polling.
function A:ClearSkillTooltip(control)
    local owner=self.skillTooltipOwner
    if not owner or (control and owner~=control) then return end
    self.skillTooltipOwner=nil
    if AbilityTooltip and ClearTooltip and AbilityTooltip:GetOwner()==owner then ClearTooltip(AbilityTooltip) end
end
function A:ShowSkillTooltip(control)
    if not self.skillTooltipMouse or control:IsHidden() or not AbilityTooltip or not InitializeTooltip then return end
    local category=control.vabTooltipCategory()
    local slot=control.vabTooltipSlot
    self:ClearSkillTooltip()
    if not category or (GetSlotBoundId(slot,category) or 0)<=0 then return end
    InitializeTooltip(AbilityTooltip,control,BOTTOM,0,-6,TOP)
    -- Scribed skills have no action tooltip; show their ability instead.
    local crafted=ACTION_TYPE_CRAFTED_ABILITY and GetSlotType and GetSlotType(slot,category)==ACTION_TYPE_CRAFTED_ABILITY
    local abilityId=crafted and GetAbilityIdForCraftedAbilityId and GetAbilityIdForCraftedAbilityId(GetSlotBoundId(slot,category))
    if abilityId and abilityId>0 and AbilityTooltip.SetAbilityId then AbilityTooltip:SetAbilityId(abilityId)
    else AbilityTooltip:SetAction(slot,category) end
    self.skillTooltipOwner=control
end
function A:BindSkillTooltip(control,slot,category)
    self.skillTooltipControls=self.skillTooltipControls or {}
    self.skillTooltipControls[#self.skillTooltipControls+1]=control
    control.vabTooltipSlot=slot
    control.vabTooltipCategory=category
    control:SetMouseEnabled(false)
    control:SetHandler("OnMouseEnter",function(c) self:ShowSkillTooltip(c) end)
    control:SetHandler("OnMouseExit",function(c) self:ClearSkillTooltip(c) end)
    control:SetHandler("OnHide",function(c) self:ClearSkillTooltip(c) end)
end
function A:SyncSkillTooltips()
    if not self.skillTooltipControls then return end
    local hud=SCENE_MANAGER:IsShowing("hud") or SCENE_MANAGER:IsShowing("hudui")
    local cursor=SCENE_MANAGER:IsShowing("hudui") or (IsGameCameraUIModeActive and IsGameCameraUIModeActive())
    local allow=not not (self.settings.showSkillTooltips and self.settings.enabled and hud and cursor and not self.preview and not self.editing and not self.root:IsHidden() and not (IsInGamepadPreferredMode and IsInGamepadPreferredMode()))
    if allow==self.skillTooltipMouse then return end
    self.skillTooltipMouse=allow
    if not allow then self:ClearSkillTooltip() end
    for _,c in ipairs(self.skillTooltipControls) do c:SetMouseEnabled(allow) end
end
-- Enter (chat) or '.' switches hud -> hudui. During that switch neither
-- scene counts as showing for a moment; it is not a reason to hide the HUD
-- (hiding would also drop the target's buff and debuff grids).
local function hudScene()
    if SCENE_MANAGER:IsShowing("hud") or SCENE_MANAGER:IsShowing("hudui") then return true end
    local nextScene=SCENE_MANAGER.GetNextScene and SCENE_MANAGER:GetNextScene()
    local name=nextScene and nextScene.GetName and nextScene:GetName()
    return name=="hud" or name=="hudui"
end
function A:ApplyVisibility()
    self.tracker:SetEnabled(self.settings.enabled)
    self:SyncPA()
    if not self.settings.enabled and self.finder then self.finder:Stop("HUD disabled"); self:CloseTrackMenu(); self:ClosePAEditor() end
    local hud = hudScene()
    local show = self.settings.enabled and (hud or self.preview) and not (self.IsNativeHudEditorOpen and self:IsNativeHudEditorOpen())
    self.root:SetHidden(not show)
    self:SyncSkillTooltips()
    if self.setCooldowns then self.setCooldowns:Sync(show) end
    if self.effectHUD then self.effectHUD:Sync(show) end
    if self.SyncWidgetDrag then self:SyncWidgetDrag() end
    if show and (not self.preview or self.editing) and self.settings.replaceNative then self:HideNative()
    else restoreNative() end
    if self.SyncAttributes then self:SyncAttributes() end
    if show then self:RaiseOpenWindows() end
    if show and not self.updating then
        -- Slot changes coalesced while the HUD was hidden (skills window).
        if self.slotRefreshPending and not self.preview then self:RefreshSlots(true) end
        self:ResetExpiryState()
        if self.preview then self:UpdatePreview() end
        self.updating = true
        EM:RegisterForUpdate(ADDON .. "Tick",100,function() self:Tick() end)
        self.root:SetHandler("OnUpdate",function() self:Render(GetFrameTimeMilliseconds()) end)
    elseif not show and self.updating then
        self.updating = false
        self:ClearCast()
        EM:UnregisterForUpdate(ADDON .. "Tick")
        self.root:SetHandler("OnUpdate",nil)
        for s in pairs(self.animated) do clearFlash(s) end
        self.synergy.offer=nil; self:WatchSynergy(nil); self.synergy.hold=nil
        self:ResetExpiryState()
    end
end
function A:ResetExpiryState()
    for _,row in ipairs(self.slots) do for _,slot in ipairs(row) do
        slot.expiryActive={}
        slot.nextWhipPulse=nil; slot.whipTimerKind=nil; slot.balanceGlow=nil
        if slot.whipFlash then clearFlash(slot) end
        if slot.goldLoop then slot.goldLoop:SetAlpha(1) end
        if slot.goldLoop then self:SetGoldLoop(slot,false) end
    end end
end
function A:ResetCorpseState()
    for _,row in ipairs(self.slots) do for _,slot in ipairs(row) do slot.corpseBlocked=nil; slot.targetBlocked=nil; slot.targetBlockReason=nil; slot.resourceBlocked=nil; slot.appearanceDirty=true end end
    self.resourcePools=nil
end
function A:StyleIcon(slot,desaturation,alpha,instant)
    if slot.desatTarget==desaturation and slot.alphaTarget==alpha and not (instant and self.iconTransitions[slot]) and (self.settings.swapFade and self.settings.animations or not self.iconTransitions[slot]) then return end
    slot.desatTarget,slot.alphaTarget=desaturation,alpha
    if instant or not self.settings.swapFade or not self.settings.animations or slot.desatNow==nil then
        slot.desatNow,slot.alphaNow=desaturation,alpha
        slot.icon:SetDesaturation(desaturation); slot.icon:SetAlpha(alpha); self.iconTransitions[slot]=nil
    else
        self.iconTransitions[slot]={at=GetFrameTimeMilliseconds(),d=slot.desatNow,a=slot.alphaNow}
    end
end
-- Only skills that truly require a corpse may use target/requirement flags.
-- Native no-target/requirement bits also cover ordinary offensive skills and
-- can briefly describe the outgoing weapon when indexed by action slot.
local CORPSE_REQUIRED={[116445]=true,[118009]=true,[118764]=true,[116450]=true,[118123]=true,[118071]=true}
local CORPSE_NAMES={["shocking siphon"]=true,["mystic siphon"]=true,["detonating siphon"]=true,
    ["restoring tether"]=true,["mortal coil"]=true,["braided tether"]=true,
    ["bitter harvest"]=true,["deaden pain"]=true,["necrotic potency"]=true,["repentance"]=true}
-- Use the game's target metadata, not a list of all hostile abilities.
-- Compare localized descriptions against a known enemy-target skill as well
-- as the English tooltip. Area, ground, self and cone are not strict targets.
local function targetDescription(id)
    if not id or type(GetAbilityTargetDescription)~="function" then return nil end
    local value=GetAbilityTargetDescription(id,nil,"player")
    return type(value)=="string" and string.lower(value:match("^%s*(.-)%s*$")) or nil
end
local enemyDescription
local function targetKind(id,category)
    if not id then return nil end
    local effective=GetEffectiveAbilityIdForAbilityOnHotbar and GetEffectiveAbilityIdForAbilityOnHotbar(id,category)
    local description=targetDescription(effective and effective>0 and effective or id)
    if (not description or description=="") and effective and effective~=id then description=targetDescription(id) end
    if not description or description=="" then return nil end
    if not enemyDescription then enemyDescription=targetDescription(117624) end
    if description=="enemy" or description==enemyDescription then return "enemy" end
    if description=="ally" or description=="target" or description=="friendly target" then return "unit" end
    return nil
end
local function nativeUsable(slot,category)
    local button=type(ZO_ActionBar_GetButton)=="function" and ZO_ActionBar_GetButton(slot)
    if button and button.slot and button.slot.hotbarCategory==category then return button.usable end
    return nil
end
local function slotMatches(s,slot,category)
    return GetActiveHotbarCategory()==category and s.boundCategory==category and GetSlotBoundId(slot,category)==s.boundRaw
end
local function corpseUnavailable(s,slot,category)
    -- Only called for corpse-consuming skills after the swap guard. Read the
    -- native button as in 0.9.15, but never modify or refresh its state.
    if (ActionSlotHasRequirementFailure and ActionSlotHasRequirementFailure(slot,category)) or
       (ActionSlotHasTargetFailure and ActionSlotHasTargetFailure(slot,category)) then return true end
    local usable=nativeUsable(slot,category)
    if usable~=nil then return usable==false end
    -- Generic usability is a last resort for these skills only, and must not
    -- interpret the global cooldown itself as a missing corpse.
    if type(IsSlotUsable)=="function" then
        local remain,_,global=GetSlotCooldownInfo(slot,category)
        if global and (remain or 0)>0 then return nil end
        return IsSlotUsable(slot,category)==false
    end
    return nil
end
function A:RememberPower(kind,value,now)
    self.resourcePools=self.resourcePools or {}
    local entry=self.resourcePools[kind] or {}; self.resourcePools[kind]=entry
    entry.value,entry.at=value,now
end
function A:ReadPowerPool(kind,now)
    local entry=self.resourcePools and self.resourcePools[kind]
    if not entry or now-entry.at>=1000 then
        local value=GetUnitPower("player",kind)
        if value==nil then return nil end
        self:RememberPower(kind,value,now); return value
    end
    return entry.value
end
local function confirmedCostFailure(self,slot,category,now)
    if not ActionSlotHasCostFailure or not ActionSlotHasCostFailure(slot,category) then return false end
    -- Only on a reported cost failure: independently compare the bound
    -- skill's actual cost against the player's pools. A stale failure bit
    -- with enough resources must not darken a skill on the new bar.
    local mag,stam,hp=COMBAT_MECHANIC_FLAGS_MAGICKA,COMBAT_MECHANIC_FLAGS_STAMINA,COMBAT_MECHANIC_FLAGS_HEALTH
    if not (mag and stam and hp and GetSlotAbilityCost and GetUnitPower) then return true end
    local function insufficient(kind)
        local cost=GetSlotAbilityCost(slot,kind,category) or 0
        local power=cost>0 and self:ReadPowerPool(kind,now)
        return type(power)=="number" and cost>power
    end
    return insufficient(mag) or insufficient(stam) or insufficient(hp)
end
-- Weapon requirements are properties of a skill line and the equipment set
-- assigned to its hotbar, not of the physical action button's failure bits.
-- Resolve weapon line indices from canonical skills at refresh time; no
-- localized names or hardcoded line ordering. Elemental runtime variants
-- sometimes have no progression metadata, so map those aliases explicitly.
local WEAPON_LINE_ANCHORS={twohand={38814,28297},shield={28306,28304},dual={28607,28379},bow={28869,28879},destro={46340,29173},resto={37243,31531}}
local WEAPON_VARIANT={}
for family,ids in pairs(WEAPON_LINE_ANCHORS) do for _,id in ipairs(ids) do WEAPON_VARIANT[id]=family end end
for _,id in ipairs({28858,28807,28854,28849,39052,39053,39073,39067,39011,39012,39018,39028,
    29091,29073,29089,29078,38984,38985,38993,38989,38990,38937,38944,38978,38970,
    28800,28794,28799,28798,39143,39145,39147,39146,39161,39162,39167,39163,
    83619,83625,83628,83630,85130}) do WEAPON_VARIANT[id]="destro" end
local function abilityLine(id)
    if type(id)~="number" or id<=0 then return end
    if GetSpecificSkillAbilityKeysByAbilityId then
        local kind,line=GetSpecificSkillAbilityKeysByAbilityId(id)
        if kind and kind~=SKILL_TYPE_NONE and kind~=0 and line and line>0 then return kind,line end
    end
    if GetAbilityProgressionXPInfoFromAbilityId and GetSkillAbilityIndicesFromProgressionIndex then
        local has,index=GetAbilityProgressionXPInfoFromAbilityId(id)
        if has and index and index>0 then return GetSkillAbilityIndicesFromProgressionIndex(index) end
    end
end
local function matchesWeapon(kind,...)
    if kind==nil then return false end
    for i=1,select("#",...) do if kind==select(i,...) then return true end end
    return false
end
local function oneHand(kind)
    return matchesWeapon(kind,WEAPONTYPE_AXE,WEAPONTYPE_HAMMER,WEAPONTYPE_SWORD,WEAPONTYPE_DAGGER)
end
local function equippedFamily(main,off)
    if main==nil then return nil end
    if matchesWeapon(main,WEAPONTYPE_TWO_HANDED_AXE,WEAPONTYPE_TWO_HANDED_HAMMER,WEAPONTYPE_TWO_HANDED_SWORD) then return "twohand" end
    if matchesWeapon(main,WEAPONTYPE_FIRE_STAFF,WEAPONTYPE_FROST_STAFF,WEAPONTYPE_LIGHTNING_STAFF) then return "destro" end
    if matchesWeapon(main,WEAPONTYPE_HEALING_STAFF) then return "resto" end
    if matchesWeapon(main,WEAPONTYPE_BOW) then return "bow" end
    if oneHand(main) and off==nil then return nil end
    if oneHand(main) and matchesWeapon(off,WEAPONTYPE_SHIELD) then return "shield" end
    if oneHand(main) and oneHand(off) then return "dual" end
    return "none"
end
function A:RefreshWeaponLoadouts()
    self.weaponLoadouts=self.weaponLoadouts or {}
    local gear=self.weaponLoadouts
    if GetItemWeaponType and BAG_WORN~=nil and EQUIP_SLOT_MAIN_HAND~=nil and EQUIP_SLOT_OFF_HAND~=nil and EQUIP_SLOT_BACKUP_MAIN~=nil and EQUIP_SLOT_BACKUP_OFF~=nil then
        gear[PRIMARY]=equippedFamily(GetItemWeaponType(BAG_WORN,EQUIP_SLOT_MAIN_HAND),GetItemWeaponType(BAG_WORN,EQUIP_SLOT_OFF_HAND))
        gear[BACKUP]=equippedFamily(GetItemWeaponType(BAG_WORN,EQUIP_SLOT_BACKUP_MAIN),GetItemWeaponType(BAG_WORN,EQUIP_SLOT_BACKUP_OFF))
    else gear[PRIMARY]=nil; gear[BACKUP]=nil end
    for _,row in ipairs(self.slots) do for _,s in ipairs(row) do s.appearanceDirty=true end end
end
function A:RefreshWeaponLines()
    self.weaponLines={}
    if not SKILL_TYPE_WEAPON then return end
    for family,ids in pairs(WEAPON_LINE_ANCHORS) do
        for _,id in ipairs(ids) do
            local kind,line=abilityLine(id)
            if kind==SKILL_TYPE_WEAPON and line and line>0 then self.weaponLines[line]=family; break end
        end
    end
end
function A:SkillWeaponFamily(s,slot,category)
    if not s.abilityId or (category~=PRIMARY and category~=BACKUP) then return nil end
    local raw=GetSlotBoundId(slot,category)
    local crafted=s.abilityKey and tonumber(s.abilityKey:match("^c:(%d+):"))
    if not crafted and ACTION_TYPE_CRAFTED_ABILITY and GetSlotType and GetSlotType(slot,category)==ACTION_TYPE_CRAFTED_ABILITY then crafted=raw end
    if not crafted and GetAbilityCraftedAbilityId then local id=GetAbilityCraftedAbilityId(s.abilityId); if id and id>0 then crafted=id end end
    local kind,line
    if crafted and crafted>0 and GetSkillAbilityIndicesFromCraftedAbilityId then kind,line=GetSkillAbilityIndicesFromCraftedAbilityId(crafted) end
    if not kind or kind==SKILL_TYPE_NONE or kind==0 or not line or line<=0 then kind,line=abilityLine(s.abilityId) end
    if (not kind or kind==SKILL_TYPE_NONE or kind==0 or not line or line<=0) and not crafted and raw~=s.abilityId then kind,line=abilityLine(raw) end
    if kind==SKILL_TYPE_WEAPON and line and self.weaponLines[line] then return self.weaponLines[line] end
    if not crafted then return WEAPON_VARIANT[s.abilityId] or WEAPON_VARIANT[raw] end
end
function A:WrongWeapon(s,category)
    local equipped=self.weaponLoadouts and self.weaponLoadouts[category]
    return self.settings.showUnavailable and s and s.weaponFamily~=nil and equipped~=nil and s.weaponFamily~=equipped or false
end
-- Only use explicit target/range flags for an actual unit-target ability.
-- A weapon-slot failure makes the slot snapshot ambiguous after a swap.
-- A generic unusable or GCD flag alone is never enough to darken a skill.
local function targetUnavailable(s,slot,category)
    if ActionSlotHasWeaponSlotFailure and ActionSlotHasWeaponSlotFailure(slot,category) then return nil end
    local target=ActionSlotHasTargetFailure and ActionSlotHasTargetFailure(slot,category)
    local range=ActionSlotHasRangeFailure and ActionSlotHasRangeFailure(slot,category)
    local usable=nativeUsable(slot,category)
    local validEnemy
    if s.targetKind=="enemy" and DoesUnitExist and IsUnitAttackable then
        validEnemy=DoesUnitExist("reticleover") and IsUnitAttackable("reticleover") and
            not (IsUnitDead and IsUnitDead("reticleover"))
        -- A dedicated target failure corroborated by the real reticle is
        -- stronger evidence than a native icon that has not repainted yet.
        if target and validEnemy==false then return true,"target" end
    end
    -- Otherwise a native 'usable' result trumps a migrated failure bit.
    if usable==true then return false end
    if range and validEnemy~=false then return true,"range" end
    if target and validEnemy~=true then return true,"target" end
    -- Some native buttons report no-target via usability without a dedicated
    -- flag. Restrict that fallback to known enemy skills with no attackable
    -- reticle target, never a GCD or generic requirement alone.
    if usable==false and validEnemy==false then
        local remain,_,global=GetSlotCooldownInfo(slot,category)
        if not (global and (remain or 0)>0) then return true,"target" end
        if s.targetBlocked and s.targetBlockReason=="target" then return true,"target" end
    end
    return false
end
function A:SlotUnavailable(slot,category,knownSlot,now)
    if not self.settings.showUnavailable then return false end
    local s=knownSlot
    if not s then
        local row=self.categories[1]==category and 1 or self.categories[2]==category and 2
        s=row and self.slots[row][slot-2]
    end
    if not s or not s.abilityId then return false end
    if self:WrongWeapon(s,category) then return true,"WEAPON" end
    now=now or GetFrameTimeMilliseconds()
    -- Keep the last trustworthy corpse state attached to the skill's own
    -- hotbar, not the physical active button. Inactive native usability
    -- can refer to the active weapon, so don't sample it across a swap.
    local stable=category==self.active and not (self.swapPending and now<self.swapPending.untilTime) and slotMatches(s,slot,category)
    s.resourceBlocked=false
    if self.settings.darkenCorpse and s.corpseRequired then
        if stable then
            local blocked=corpseUnavailable(s,slot,category)
            if blocked~=nil then s.corpseBlocked=blocked end
        end
    else s.corpseBlocked=nil end
    if self.settings.darkenTarget and s.targetKind and not s.corpseRequired then
        if stable then
            local blocked,reason=targetUnavailable(s,slot,category)
            -- Do not carry a previous target-state blackout into an ambiguous
            -- active slot; unlike a corpse state, reticle validity can change.
            s.targetBlocked=blocked==true; s.targetBlockReason=reason
        elseif s.targetBlockReason=="range" then
            -- A range measurement can age as the player moves on the other
            -- weapon. Do not keep the inactive slot falsely out of range.
            s.targetBlocked=nil; s.targetBlockReason=nil
        end
    else s.targetBlocked=nil; s.targetBlockReason=nil end
    if stable and self.settings.darkenResource then
        s.resourceBlocked=confirmedCostFailure(self,slot,category,now)
    end
    if s.resourceBlocked then return true,"RESOURCE" end
    if s.corpseBlocked then return true,"CORPSE" end
    if s.targetBlocked then return true,"TARGET" end
    return false,nil
end
function A:ReportSwapDebug()
    local function flag(fn,i,cat) return fn and fn(i,cat) and "1" or "0" end
    local cat=self.active
    local values={cat==PRIMARY and "FRONT" or cat==BACKUP and "BACK" or tostring(cat),self.swapPending and "SWAP" or "STABLE"}
    for i=3,7 do
        local s=self.slots[self.activeRow][i-2]
        local bits=flag(ActionSlotHasCostFailure,i,cat)..flag(ActionSlotHasRequirementFailure,i,cat)..flag(ActionSlotHasWeaponSlotFailure,i,cat)..flag(ActionSlotHasTargetFailure,i,cat)
        local u=nativeUsable(i,cat)
        values[#values+1]=string.format("%d:%s=%s%s/%s/%s",i-2,tostring(s.abilityId or 0),bits,s.unavailable and "D" or "-",u==nil and "?" or u and "U" or "X",s.unavailableReason or "-")
    end
    local line=table.concat(values," ")
    if self.swapDebugLast~=line then d("Zera UI "..line); self.swapDebugLast=line end
end
function A:ReportUsableDebug()
    local function bit(fn,slot,cat) return fn and fn(slot,cat) and "1" or "0" end
    local values={}
    for row=1,2 do
        if self.categories[row] then
            values[#values+1]=row==1 and "FRONT" or "BACK"
            for i=1,5 do
                local s=self.slots[row][i]
                if s.abilityId then
                    local value=string.format("%d:%d[%s,%s]",i,s.abilityId,s.corpseRequired and "corpse" or s.targetKind or "other",s.unavailableReason or "ready")
                    if s.weaponFamily then value=value.."("..s.weaponFamily.."/"..tostring(self.weaponLoadouts[self.categories[row]] or "unknown")..")" end
                    if self.categories[row]==self.active and not self.swapPending then
                        local slot,cat=i+2,self.active
                        local u=nativeUsable(slot,cat)
                        value=value.."/"..bit(ActionSlotHasCostFailure,slot,cat)..bit(ActionSlotHasRequirementFailure,slot,cat)..bit(ActionSlotHasWeaponSlotFailure,slot,cat)..bit(ActionSlotHasTargetFailure,slot,cat)..bit(ActionSlotHasRangeFailure,slot,cat)..(u==nil and "?" or u and "U" or "X")
                    end
                    values[#values+1]=value
                end
            end
        end
    end
    local line=table.concat(values," ")
    if self.usableDebugLast~=line then self.usableDebugLast=line; d("Zera UI availability "..line) end
end
function A:UpdateSlotAppearance(s,slot,category,now)
    s.appearanceDirty=nil
    local active=category==self.active
    local disabled,reason=self:SlotUnavailable(slot,category,s,now)
    s.unavailableReason=reason
    local changed=s.unavailable~=disabled
    s.unavailable=disabled
    local tint=disabled and self.settings.unavailableTint or 1
    if s.iconTint~=tint then s.icon:SetColor(tint,tint,tint,1); s.iconTint=tint end
    self:StyleIcon(s,disabled and 1 or (active and 0 or self.settings.inactiveDesaturation),
        disabled and self.settings.unavailableAlpha or (active and 1 or self.settings.inactiveAlpha),changed or self.swapPending~=nil)
    if disabled and changed then
        -- A real cast may consume the last corpse. Allow that confirmed cast
        -- to finish its flash, but do not flash a blocked press or expiry.
        if not s.lastCastEvent or GetFrameTimeMilliseconds()-s.lastCastEvent>self.settings.pressMs then clearFlash(s) end
        self:SetProc(s,false); self:SetGoldLoop(s,false); s.fill:SetHidden(true); self.fillSlots[s]=nil
    end
end
-- Skill tooltip durations are read only when a binding changes or a cast is
-- confirmed, never in the timer/render update. Player modifiers can change
-- between casts, so refresh even when the bound skill itself is unchanged.
function A:CacheSkillDuration(s)
    local duration=s.abilityId and GetAbilityDuration and GetAbilityDuration(s.abilityId,nil,"player") or nil
    s.skillDuration=type(duration)=="number" and duration>0 and duration or nil
end
function A:RefreshSlots(deferBindings)
    if not self.root or self.preview then return end
    local active = GetActiveHotbarCategory()
    if self.active and active~=self.active then
        local now=GetFrameTimeMilliseconds()
        self.swapPending={category=active,untilTime=now+300}
        self.swapTimerUntil=now+300
        if self.swapDebug then self.swapDebugUntil=now+2000; self.swapDebugLast=nil end
    end
    self.active = active
    self.costDirty=true; self.slotRefreshPending=nil
    local normal = active == PRIMARY or active == BACKUP
    local holdBindings=deferBindings and normal and self.swapPending and self.categories and self.categories[1]==PRIMARY and self.categories[2]==BACKUP
    self:RefreshWeaponLoadouts()
    if not holdBindings then self:RefreshWeaponLines() end
    local other = active == PRIMARY and BACKUP or PRIMARY
    if not normal then other = nil end
    self.categories = normal and {PRIMARY,BACKUP} or {active,nil}
    self.activeRow = active==BACKUP and 2 or 1
    self.otherCategory = other
    self:PositionArrow()
    for row=1,2 do
        local category = self.categories[row]
        for i=1,5 do
            local s = self.slots[row][i]
            if category then
                if not holdBindings then
                    local oldKey,oldCategory=s.abilityKey,s.boundCategory
                    setIcon(s,i+2,category)
                    if self.tracker:Bind(s,i+2,category) then
                        self:CacheSkillDuration(s)
                        if oldKey~=s.abilityKey or oldCategory~=category then
                            -- A newly bound skill can inherit the outgoing
                            -- slot's native counter until the engine updates it.
                            local oldNative=s.nativeStack or 0
                            local oldDisplay=s.displayedStack or 0
                            if oldNative>0 or oldDisplay>0 then s.replacedStack=true end
                            setStack(s,0)
                        end
                        s.nativeTimer=nil; s.nativeStack=nil; clearFlash(s); s.lastPress=nil; s.lastCastEvent=nil
                        s.nextWhipPulse=nil; s.whipTimerKind=nil
                    elseif oldCategory~=category then self:CacheSkillDuration(s) end
                    if oldKey~=s.abilityKey or oldCategory~=category then s.corpseBlocked=nil; s.targetBlocked=nil; s.targetBlockReason=nil; s.resourceBlocked=nil end
                    s.boundCategory=category
                    s.boundRaw=GetSlotBoundId(i+2,category)
                    s.weaponFamily=self:SkillWeaponFamily(s,i+2,category)
                    if oldKey~=s.abilityKey or oldCategory~=category or s.paFamily==nil then
                        s.paFamily=ZeraUIPowerfulAssault.Family(s,i+2,category) or false
                    end
                    -- PA can be limited to chosen Assault skills (Vigor, Caltrops, ...).
                    s.paEligible=s.paFamily and self.settings["paOn_"..s.paFamily]~=false or false
                    if (not s.paEligible or not self.settings.paEnabled or oldKey~=s.abilityKey or oldCategory~=category)
                        and (s.paActive or s.paTime or s.paCount) then
                        self:ShowPA(s,0,0,0)
                    end
                    local name=s.abilityId and GetSlotName(i+2,category) or ""
                    if s.corpseName~=name or s.corpseAbility~=s.abilityId then
                        s.corpseName,s.corpseAbility=name,s.abilityId
                        s.corpseRequired=s.abilityId and (CORPSE_REQUIRED[s.abilityId] or CORPSE_NAMES[string.lower(name or "")]) or false
                        local detonating=GetAbilityName and GetAbilityName(118764)
                        s.suppressFill=s.abilityId==118764 or name=="Detonating Siphon" or (detonating and detonating~="" and name==detonating)
                    end
                    s.targetKind=not s.corpseRequired and targetKind(s.abilityId,category) or nil
                end
                self:PrepareSlotControls(s)
                s.container:SetHidden(false)
                self:UpdateSlotAppearance(s,i+2,category)
                if category~=active and not self:SkillOption(s,"loopInactive") then self:SetGoldLoop(s,false) end
            else s.container:SetHidden(true); self.fillSlots[s]=nil; self.iconTransitions[s]=nil; s.desatTarget=nil; s.track=nil; s.trackKey=nil; s.skillDuration=nil; s.corpseBlocked=nil; s.targetBlocked=nil; s.targetBlockReason=nil; s.resourceBlocked=nil; s.boundCategory=nil; s.boundRaw=nil; s.targetKind=nil; s.expiryActive={}; self:SetProc(s,false); self:SetGoldLoop(s,false); self:SetToggle(s,false) end
        end
        local state=self.slots[row][6]
        if category then
            if not holdBindings then
                if self.tracker:Bind(state,8,category) or state.durationCategory~=category then self:CacheSkillDuration(state) end
                state.durationCategory=category; state.weaponFamily=self:SkillWeaponFamily(state,8,category)
            end
        else state.track=nil; state.trackKey=nil; state.skillDuration=nil; state.durationCategory=nil; state.expiryActive={}; state.weaponFamily=nil end
    end
    self.tracker.targetsEnabled=self.settings.showTargets
    self.tracker.targetBlacklist=self.settings.multiTargetBlacklist or {}
    self.tracker.soonest=self.settings.targetExpireFirst
    self.tracker:SyncFollowTarget(self.settings.followTargetTimers~=false and self.settings.enabled)
    self.tracker.keepLastTarget=self.settings.followKeepLast~=false
    self.tracker.passivesEnabled=self.settings.showUltimatePassives
    self.tracker.procEnabled=self.settings.procHighlight
    self.tracker.nwEnabled=self.settings.showNothingWasted
    self.tracker.vampirePassiveEnabled=self.settings.showVampirePassive~=false
    self.tracker.arcanistPassiveMode=self.settings.arcanistPassiveMode or "Fatecarver"
    self.tracker.trackingPolicies=self.settings.trackingPolicies
    self.tracker.landslideEnabled=self.settings.showLandslide
    self.tracker.externalCountsEnabled=self.settings.showExternalCounts
    self.tracker.groupOnly=self.settings.groupRecipientsOnly
    self:EnforceTrackingLocks()
    self.tracker:Sync(self.slots,self.categories)
    self:SyncPA()
    if self.StudioVisible and self:StudioVisible() then self:StudioRefresh() end
    setIcon(self.ultimate,8,active)
    self.secondary.container:SetHidden(not other or not self.settings.showBackUlt)
    labelHidden(self.secondaryCost,not other or not self.settings.showBackUlt or not self.settings.showUltCost)
    if other then setIcon(self.secondary,8,other) end
    local q=GetCurrentQuickslot()
    if q then
        if self.quickSlot~=q then self.quickEnd=nil; self.quickDuration=nil; self.quickCooling=false; self.quickSlot=q; self.quickDirty=true end
        setIcon(self.quick,q,HOTBAR_CATEGORY_QUICKSLOT_WHEEL)
    end
    -- A weapon swap or changed skill must not leave the previous slot's description.
    local hovered=self.skillTooltipOwner
    if hovered then
        if hovered:IsHidden() or not AbilityTooltip or AbilityTooltip:GetOwner()~=hovered then self:ClearSkillTooltip()
        else self:ShowSkillTooltip(hovered) end
    end
end

-- Several hotbar events arrive in the same frame during a weapon swap or a
-- loadout change. The first one refreshes synchronously; later ones in that
-- frame only request one more refresh, which the next Render call performs
-- (normally still in that frame; a cast or key press flushes it at once).
-- A later per-slot change is therefore never lost.
function A:SlotRefreshEvent(individual)
    local now=GetFrameTimeMilliseconds()
    if self.active==GetActiveHotbarCategory() and self.lastSlotRefreshEvent==now then
        -- A redundant aggregate event inside the swap guard needs no extra
        -- refresh: the guard's own expiry already refreshes every slot.
        if individual or not self.swapPending then self.slotRefreshPending=true end
        return
    end
    self.lastSlotRefreshEvent=now
    self:RefreshSlots(true)
end

-- Native slot readings can briefly refer to the outgoing hotbar during a
-- weapon swap. Continue an already known countdown from the frame clock.
function A:ReadNativeTimer(s,slot,category,now)
    local cached=s.nativeTimer
    if self.swapTimerUntil and now<self.swapTimerUntil then
        if cached then return math.max(0,cached.finish-now),cached.duration end
        return 0,0
    end
    local remain=GetActionSlotEffectTimeRemaining(slot,category) or 0
    local duration=GetActionSlotEffectDuration(slot,category) or 0
    cached=cached or {}; s.nativeTimer=cached
    cached.finish,cached.duration=now+remain,duration
    return remain,duration
end

function A:ReadNativeStack(s,slot,category,now)
    if self.swapTimerUntil and now<self.swapTimerUntil then return s.nativeStack or 0 end
    local value=GetActionSlotEffectStackCount(slot,category) or 0
    if s.replacedStack then
        -- Even a changing positive number may be the old skill decaying.
        -- Wait for the native counter to reset; identity-specific effect
        -- counts are resolved separately and are never blocked by this.
        if value>0 then return 0 end
        s.replacedStack=nil
    end
    s.nativeStack=value
    return s.nativeStack
end

-- Slow recovery polls cover login, UI loading and missed events. Event-driven
-- clients otherwise avoid polling power/cost/inventory at the timer rate.
function A:ReadResources(now)
    if not self.powerEvents or not self.powerAt or now-self.powerAt>=1000 then
        self.ultPower=GetUnitPower("player",COMBAT_MECHANIC_FLAGS_ULTIMATE) or 0; self.powerAt=now
    end
    if not self.costEvents or self.costDirty or not self.costAt or now-self.costAt>=1000 then
        self.mainCost=GetSlotAbilityCost(8,COMBAT_MECHANIC_FLAGS_ULTIMATE,self.active) or 0
        self.backCost=self.otherCategory and (GetSlotAbilityCost(8,COMBAT_MECHANIC_FLAGS_ULTIMATE,self.otherCategory) or 0) or nil
        self.costAt=now; self.costDirty=false
    end
end
-- Ulfsild's Contingency fires on the next ability "with a cost".
local COST_MECHANICS={"COMBAT_MECHANIC_FLAGS_MAGICKA","COMBAT_MECHANIC_FLAGS_STAMINA","COMBAT_MECHANIC_FLAGS_HEALTH","COMBAT_MECHANIC_FLAGS_ULTIMATE"}
function A:SlotHasCost(slot,category)
    if not GetSlotAbilityCost then return true end
    local known=false
    for _,name in ipairs(COST_MECHANICS) do
        local mechanic=_G[name]
        if mechanic then
            known=true
            local cost=GetSlotAbilityCost(slot,mechanic,category)
            if (tonumber(cost) or 0)>0 then return true end
        end
    end
    return not known
end
function A:PressedSlot(slot)
    if not self.settings.enabled or self.preview or not self.updating then return end
    if slot<3 or slot>8 then return end
    local actual=GetActiveHotbarCategory()
    if actual~=self.active or self.slotRefreshPending then self:RefreshSlots(true) end
    local target=slot==8 and self.ultimate or self.slots[self.activeRow or 1][slot-2]
    if slot<8 and self:SlotUnavailable(slot,self.active) then return end
    if slot==8 and self:WrongWeapon(self.slots[self.activeRow][6],self.active) then return end
    local now=GetFrameTimeMilliseconds()
    -- Ignore initial duplicate Down events while still allowing normal skill spam.
    if target.lastPress and now-target.lastPress<90 then return end
    if slot<8 and EXHAUSTING_FATECARVER[target.abilityId] then
        local count=self.tracker:GetStack(target,now)
        if count==nil then count=GetActionSlotEffectStackCount(slot,actual) or 0 end
        target.cruxPressCount=math.max(0,math.min(3,count))
        target.cruxPressAt=now; target.cruxPressKey=target.abilityKey
    end
    target.lastPress=now
    if slot<8 then startPress(target) end
    if target.lastCastEvent and now-target.lastCastEvent<90 then return end
    flash(target)
end
function A:OnCast(slot)
    if not self.settings.enabled or self.preview then return end
    if slot<3 or slot>8 then return end
    local actual=GetActiveHotbarCategory()
    if actual~=self.active or self.slotRefreshPending then self:RefreshSlots(true) end
    local target=slot==8 and self.ultimate or self.slots[self.activeRow or 1][slot-2]
    local now=GetFrameTimeMilliseconds()
    if slot<8 then target.nativeTimer=nil end
    local trackingSlot=slot<8 and target or self.slots[self.activeRow][6]
    -- A transient outgoing binding must not assign a cast to the wrong
    -- morph, Scribing combination or shared buff recipient bucket.
    local abilityKey,abilityId=Tracker.IdentifySlot(slot,actual)
    local exhausting=slot<8 and EXHAUSTING_FATECARVER[abilityId] and trackingSlot.abilityKey==abilityKey
    local crux=0
    if exhausting then
        crux=self.tracker:GetStack(trackingSlot,now) or GetActionSlotEffectStackCount(slot,actual) or 0
        if target.cruxPressKey==abilityKey and target.cruxPressAt and now-target.cruxPressAt<=1000 then
            crux=math.max(crux,target.cruxPressCount or 0)
        end
        crux=math.max(0,math.min(3,crux))
        target.cruxPressAt=nil; target.cruxPressCount=nil; target.cruxPressKey=nil
    end
    -- Any other cast consumes a primed Ulfsild's Contingency rune.
    local primed=self.tracker.primed and now<=self.tracker.primed.untilTime and self.tracker.primed.key or nil
    if self:SlotHasCost(slot,actual) then self.tracker:ObserveCast(abilityKey,now) else primed=nil end
    if self.finder.active then self.finder:NoteCast(abilityKey,abilityId,GetSlotName(slot,actual),GetSlotTexture and GetSlotTexture(slot,actual),primed) end
    if trackingSlot.abilityKey==abilityKey then
        self:CacheSkillDuration(trackingSlot)
        self.tracker:OnCast(trackingSlot,now)
    end
    -- A successful cast must not restart the animation already started on key down.
    if not target.lastPress or now-target.lastPress>500 then
        flash(target)
        if slot<8 then startPress(target) end
    end
    target.lastCastEvent=now
    self:ClearCast()
    self.lastCastSlot=slot
    self.lastCastCategory=self.active
    self.lastCastTime=now
    local channel,duration
    -- U46+ tooltip API returns (isChanneled, durationMS), not the old
    -- three-value signature. Query only the confirmed cast, never per frame.
    if abilityId and GetAbilityCastInfo then channel,duration=GetAbilityCastInfo(abilityId,nil,"player") end
    local group=trackingSlot.toggleGroup
    local indefinite=group=="meditate" or group=="deepthoughts" or group=="introspection"
    if indefinite then
        self.castMode="indefinite"; self.castToggleSlot=trackingSlot
    elseif (channel==true or exhausting) and type(duration)=="number" and duration>0 then
        self.castMode="channel"; self.castBase=duration
    elseif channel==false and type(duration)=="number" and duration>0 then
        self.castMode="hardcast"; self.castBase=duration
    else self.castMode="gcd" end
    if self.castBase then
        self.castDuration=self.castBase; self.castEnd=now+self.castBase
    end
    if exhausting and self.castMode=="channel" then
        self.castExhaustingSlot=trackingSlot; self.castExhaustingKey=abilityKey
        trackingSlot.exhaustingSuppressedKey=nil
        self.castDuration=self.castBase+CRUX_CHANNEL_EXTENSION_MS*crux
        self.castEnd=now+self.castDuration
    end
    self.castBlocked=IsBlockActive and IsBlockActive() or false
    setText(self.castName,GetSlotName(slot,self.active) or "")
    local icon=GetSlotTexture(slot,self.active)
    if icon and icon~="" then self.castIcon:SetTexture(icon) end
    self:SampleCast(now)
end
local function currentSynergy()
    local name,icon
    if type(GetCurrentSynergyInfo)=="function" then
        local available,n,i=GetCurrentSynergyInfo()
        if available then name,icon=n,i end
    elseif type(GetSynergyInfo)=="function" then name,icon=GetSynergyInfo() end
    if name and name~="" and icon and icon~="" then return name,icon end
end
-- Only a personal synergy cooldown gain confirms use; a visibility query
-- or a disappearing prompt is not proof. These are cooldown effect IDs,
-- not the ability that offers the synergy. Unsupported prompts still fade.
local ORB_SYNERGY={85434,63512,48052,95926}
local SYNERGY_COOLDOWNS={
    ["Combustion"]=ORB_SYNERGY,["Healing Combustion"]=ORB_SYNERGY,["Blessed Shards"]=ORB_SYNERGY,["Holy Shards"]=ORB_SYNERGY,
    ["Conduit"]={43769},["Purify"]={22270},["Harvest"]={85576},["Grave Robber"]={115567},["Pure Agony"]={118610},
    ["Bone Wall"]={39424},["Spinal Surge"]={42196},["Blood Funnel"]={39519},["Blood Feast"]={41965},
    ["Spawn Broodlings"]={39451},["Black Widows"]={41997},["Arachnophobia"]={42019},
    ["Ignite"]={48040},["Shackle"]={67717},["Charged Lightning"]={48085},["Hidden Refresh"]={37733},["Icy Escape"]={88892},
}
function A:WatchSynergy(ids)
    local sy=self.synergy
    if sy.watch==ids then return end
    for _,id in ipairs(sy.watch or {}) do EM:UnregisterForEvent(ADDON.."Synergy_"..id,EVENT_COMBAT_EVENT) end
    sy.watch=nil
    if not ids or not EVENT_COMBAT_EVENT or not REGISTER_FILTER_ABILITY_ID or not REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE or not COMBAT_UNIT_TYPE_PLAYER then return end
    sy.watch=ids
    for _,id in ipairs(ids) do
        local ns=ADDON.."Synergy_"..id
        EM:RegisterForEvent(ns,EVENT_COMBAT_EVENT,function(_,result,isError,_,_,_,_,_,_,targetType,_,_,_,_,_,_,abilityId)
            if isError or targetType~=COMBAT_UNIT_TYPE_PLAYER or (result~=ACTION_RESULT_EFFECT_GAINED and result~=ACTION_RESULT_EFFECT_GAINED_DURATION) then return end
            if abilityId~=id or not sy.offer or sy.offer.used or not self.settings.enabled or not self.settings.showSynergy or not (self.settings.synergyInstantHide or self.settings.animations and self.settings.synergyPressFlash) or self.preview or not self.updating then return end
            if sy.offer.gone and GetFrameTimeMilliseconds()-sy.offer.gone>800 then return end
            local name,icon=currentSynergy()
            if name and (name~=sy.offer.name or icon~=sy.offer.icon) then return end
            sy.offer.used=true
            if self.settings.synergyInstantHide then self:HideSynergyImmediate() else self:FlashSynergy() end
        end)
        EM:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_ABILITY_ID,id)
        EM:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER)
    end
end
function A:HideSynergyImmediate()
    local sy=self.synergy
    if self.animated[sy] then clearFlash(sy) end
    sy.hold=nil; sy.transition=nil; sy.targetAlpha=0; self.lastSynergy=nil
    if not sy.container:IsHidden() then sy.container:SetHidden(true) end
    if sy.container:GetAlpha()~=0 then sy.container:SetAlpha(0) end
end
function A:FlashSynergy()
    local sy=self.synergy
    if not self.settings.showSynergy or not self.settings.animations or not self.settings.synergyPressFlash then return end
    sy.container:SetHidden(false); sy.container:SetAlpha(self.settings.synergyOpacity)
    sy.transition=nil; sy.visual:SetScale(1); sy.visualScale=1
    flash(sy)
    sy.hold=true
end
function A:RefreshSynergy()
    if self.preview then return end
    local sy=self.synergy
    if not self.settings.showSynergy then
        clearFlash(sy); sy.offer=nil; self:WatchSynergy(nil); sy.hold=nil
        sy.container:SetHidden(true); sy.container:SetAlpha(0); sy.targetAlpha=0; sy.transition=nil; self.lastSynergy=nil; return
    end
    local name,icon=currentSynergy()
    if self.settings.enabled and self.updating and (self.settings.synergyInstantHide or self.settings.animations and self.settings.synergyPressFlash) then
        if name then
            if not sy.offer or sy.offer.name~=name or sy.offer.icon~=icon or sy.offer.gone then
                sy.offer={name=name,icon=icon}
                self:WatchSynergy(SYNERGY_COOLDOWNS[name])
            end
        elseif sy.offer then
            local now=GetFrameTimeMilliseconds()
            sy.offer.gone=sy.offer.gone or now
            if now-sy.offer.gone>800 then sy.offer=nil; self:WatchSynergy(nil) end
        end
    else sy.offer=nil; self:WatchSynergy(nil) end
    if name then
        if self.settings.synergyInstantHide and sy.offer and sy.offer.used then self:HideSynergyImmediate(); return end
        if self.lastSynergy~=name or sy.iconPath~=icon then
            setText(sy.name,name)
            sy.icon:SetTexture(icon); sy.iconPath=icon
            if not self.animated[sy] then self:FadeSynergy(true,true) end
        end
        self.lastSynergy=name
        sy.hold=nil
    else
        if self.settings.synergyInstantHide then self:HideSynergyImmediate(); return end
        if self.animated[sy] then sy.hold=true; self.lastSynergy=nil; return end
        if self.lastSynergy or sy.hold then sy.hold=nil; self:FadeSynergy(false)
        elseif not sy.transition then sy.container:SetHidden(true); sy.container:SetAlpha(0) end
        self.lastSynergy=nil
    end
end
function A:FadeSynergy(visible,changed)
    local sy=self.synergy
    local target=visible and self.settings.synergyOpacity or 0
    local start=sy.container:GetAlpha()
    if visible and sy.container:IsHidden() then start=0 end
    if visible and changed and start>=target then start=target*.25 end
    sy.targetAlpha=target
    if not self.settings.animations or not self.settings.synergyAnimations then
        sy.container:SetAlpha(target); sy.visual:SetScale(1); sy.container:SetHidden(not visible); sy.transition=nil; return
    end
    if visible then sy.container:SetHidden(false) end
    sy.container:SetAlpha(start)
    local initialScale=visible and (changed and .88 or sy.visualScale or 1) or (sy.visualScale or 1)
    sy.visualScale=initialScale; sy.visual:SetScale(initialScale)
    sy.transition={start=start,finish=target,scaleStart=initialScale,scaleEnd=visible and 1 or .92,at=GetFrameTimeMilliseconds(),
        duration=visible and self.settings.synergyFadeIn or self.settings.synergyFadeOut}
end
function A:RenderSynergy(now)
    local sy=self.synergy
    if sy.hold and not self.animated[sy] then
        sy.hold=nil
        if not self.lastSynergy and not self.preview then self:FadeSynergy(false) end
    end
    local t=sy.transition
    if not t then return end
    local p=clamp((now-t.at)/math.max(1,t.duration))
    local eased=p*p*(3-2*p)
    sy.container:SetAlpha(t.start+(t.finish-t.start)*eased)
    sy.visualScale=t.scaleStart+(t.scaleEnd-t.scaleStart)*eased
    sy.visual:SetScale(sy.visualScale)
    if p>=1 then
        sy.transition=nil
        if t.finish<=0 then sy.container:SetHidden(true) end
    end
end
function A:UltDuration(category,row,now)
    local state=self.slots[row] and self.slots[row][6]
    if not category or not state then
        return 0,false
    end
    local remain,duration,_,estimated=self.tracker:Get(state,now)
    local native=remain==nil
    if remain==nil then
        remain=GetActionSlotEffectTimeRemaining(8,category) or 0
        duration=remain>0 and GetActionSlotEffectDuration and GetActionSlotEffectDuration(8,category) or nil
    end
    local secondary,secondaryDuration=self.tracker:Get(state,now,2)
    return remain,estimated,secondary,self.tracker:TargetCount(state,now),duration,secondaryDuration,native and state.skillDuration or nil
end
function A:ShowUltDuration(m,remain,estimated,secondary,targets,duration,secondaryDuration,skillDuration)
    secondary=secondary or 0; targets=targets or 0
    labelHidden(m.duration,(remain<=0 and secondary<=0) or not self.settings.showUltDuration)
    if remain>0 or secondary>0 then
        local main=remain>0 and (estimated and "~" or "")..timeText(seconds(remain),duration,skillDuration) or ""
        setText(m.duration,secondary>0 and (main~="" and main.."/" or "")..timeText(seconds(secondary),secondaryDuration) or main)
        setTint(m.duration,seconds(remain>0 and remain or secondary))
    else setText(m.duration,"") end
    setText(m.target,(targets>1 or (targets==1 and self.settings.showSingleTarget)) and tostring(targets) or "")
end
function A:SetProc(slot,active)
    if active then
        if not self.procSlots[slot] then
            self.procSlots[slot]=true; slot.proc:SetHidden(self.loopSlots[slot]~=nil); slot.proc:SetAlpha(1); slot.procAlpha=1
        end
    elseif self.procSlots[slot] then self.procSlots[slot]=nil; slot.proc:SetHidden(true) end
end
-- Golden fade-out for widget tiles (set HUD): the action bar's expiry flash.
function A:FlashWidget(w) flash(w,true) end
-- Also drives set widget tiles, which have no proc highlight (slot.proc).
function A:SetGoldLoop(slot,active)
    if active then
        if not self.loopSlots[slot] then
            self.loopSlots[slot]=GetFrameTimeMilliseconds(); slot.loopFrame=nil
            slot.goldLoop:SetTextureCoords(0,1/8,0,1/4)
            slot.goldLoop:SetHidden(false); if slot.proc then slot.proc:SetHidden(true) end
            if slot.goldBase then slot.goldBase:SetHidden(false); slot.goldBase2:SetHidden(false); slot.goldBaseAlpha=nil end
        end
    elseif self.loopSlots[slot] then
        self.loopSlots[slot]=nil; slot.goldLoop:SetHidden(true)
        if slot.goldBase then slot.goldBase:SetHidden(true); slot.goldBase2:SetHidden(true) end
        if slot.proc then slot.proc:SetHidden(not self.procSlots[slot]) end; slot.loopFrame=nil
    end
end
function A:SetToggle(slot,active)
    slot.toggled=not not active
    local visible=slot.toggled and self.settings.toggleGlow
    if slot.toggleGlowShown~=visible then
        slot.toggleGlowShown=visible; slot.toggleGlow:SetHidden(not visible)
    end
    self:SetTogglePulse(slot.toggleGlow,visible and self:TogglePulseEnabled(slot.toggleGroup),self.settings.toggleGlowStrength)
end
local PASSIVE_CORNERS=8
local function passiveSlotKind(cfg,slot)
    if slot.vampirePassiveSlot and cfg.showVampirePassive~=false then return "vampire" end
    local mode=cfg.arcanistPassiveMode or "Fatecarver"
    if slot.arcanistPassiveSlot and (mode==slot.arcanistPassiveSlot or mode=="Both") then return "arcanist" end
end
-- Features that draw their own timers or badges on a skill. While one is
-- on, the skill's own timers can't be edited and are cleared: the feature
-- always wins, also when it is switched back on after an edit.
-- A passive feature locks a skill only when this character can get that
-- passive. Subclassing removes Class Mastery (Nothing Wasted), and a whip
-- from a subclassed Ardent Flame has no Landslide without Earthen Heart.
-- Buff ids of each feature; the passive is found by id or, failing that, by
-- the buff's name (both names come from the same client language).
local LOCK_PASSIVES={landslide={29465},nw={263461},vampire={135189,135190},arcanist={263369,268372}}
A.LockPassives=LOCK_PASSIVES
local function plainName(name)
    name=tostring(name or ""):gsub("%^.*$",""):gsub("’","'"):lower()
    return (name:gsub("^%s+",""):gsub("%s+$",""))
end
local function passiveOwned(skillData)
    if not skillData or (skillData.IsPassive and not skillData:IsPassive()) then return nil end
    local line=skillData.GetSkillLineData and skillData:GetSkillLineData()
    return skillData.IsPurchased and skillData:IsPurchased() and (not line or not line.IsActive or line:IsActive()) or false
end
-- true / false, or nil while ESO's skill data is not ready (then the lock
-- stays, as before). Cached until skills, points or lines change.
function A:CharacterHasPassive(kind)
    local ids=LOCK_PASSIVES[kind]
    if not ids then return true end
    self.passiveKnown=self.passiveKnown or {}
    if self.passiveKnown[kind]~=nil then return self.passiveKnown[kind] end
    local m=SKILLS_DATA_MANAGER
    if not (m and m.GetSkillTypeData) or (m.IsDataReady and not m:IsDataReady()) then return nil end
    local result,names=false,{}
    for _,id in ipairs(ids) do
        local progression=m.GetProgressionDataByAbilityId and m:GetProgressionDataByAbilityId(id)
        local owned=passiveOwned(progression and progression.GetSkillData and progression:GetSkillData())
        if owned then result=true end
        local name=GetAbilityName and plainName(GetAbilityName(id)) or ""
        if name~="" then names[name]=true end
    end
    if not result and next(names) then
        for _,skillType in ipairs({SKILL_TYPE_CLASS,SKILL_TYPE_WORLD}) do
            local typeData=skillType and m:GetSkillTypeData(skillType)
            if typeData and typeData.SkillLineIterator then
                for _,line in typeData:SkillLineIterator() do
                    if line.IsActive and line:IsActive() and line.SkillIterator then
                        for _,skillData in line:SkillIterator() do
                            local progression=skillData.GetCurrentProgressionData and skillData:GetCurrentProgressionData()
                            local name=progression and progression.GetName and plainName(progression:GetName())
                            if name and names[name] and passiveOwned(skillData) then result=true; break end
                        end
                    end
                    if result then break end
                end
            end
            if result then break end
        end
    end
    self.passiveKnown[kind]=result
    return result
end
function A:ForgetPassives() self.passiveKnown=nil end
function A:TrackingLock(slot)
    local cfg=self.settings
    if not slot or not slot.abilityKey then return nil end
    -- PA draws on the skill only with the set worn; without it no lock.
    if cfg.paEnabled and slot.paEligible and self.pa and self.pa:GearWorn() then return "pa" end
    local function passive(kind) return self:CharacterHasPassive(kind)~=false and kind or nil end
    if cfg.showNothingWasted and slot.nwSlot and passive("nw") then return "nw" end
    local kind=passiveSlotKind(cfg,slot)
    if kind and passive(kind) then return kind end
    if cfg.showLandslide and slot.landslideSlot and passive("landslide") then return "landslide" end
    return nil
end
-- The middle timer of these skills is always drawn by their own mechanic:
-- Flame Lash charges / Off Balance (whips) and Exhausting Fatecarver's channel.
local MIDDLE_BLOCKED={[183122]=true,[193397]=true}
function A:MiddleBlocked(slot)
    if not slot or not slot.abilityKey then return nil end
    if slot.flameSlot or slot.balanceSlot then return "whip" end
    if MIDDLE_BLOCKED[slot.abilityId] then return "exhausting" end
end
function A:ArmorySettled()
    EVENT_MANAGER:UnregisterForUpdate(ADDON.."ArmorySettle")
    self.armorySettleUntil=nil
    if self.pa then self.pa.gearDirty=true end
    self:SyncPA(); self:RefreshSlots()
end
function A:EnforceTrackingLocks()
    if not self.categories then return end
    local rules=self.tracker.rules
    -- Rules are only removed for the set on a fresh reading of the worn
    -- gear, and never while an armory build is still swapping equipment.
    if self.settings.paEnabled and self.pa then self.pa:GearWorn(true) end
    local settling=self.armorySettleUntil and GetFrameTimeMilliseconds()<self.armorySettleUntil
    for r=1,2 do
        local category=self.categories[r]
        if category then for i=1,6 do
            local s=self.slots[r][i]
            local lock=i<6 and self:TrackingLock(s)
            if lock=="pa" and settling then lock=nil end
            -- Never delete own timers while ESO's skill data is still loading.
            if lock and lock~="pa" and self:CharacterHasPassive(lock)==nil then lock=nil end
            -- Ultimates keep their built-in tracking: no own timers there.
            if i==6 or lock then
                local base=s.abilityId and "a:"..s.abilityId
                if rules[s.abilityKey] or (base and rules[base]) then
                    self.tracker:ClearRule(s.abilityKey)
                    if base and rules[base] then self.tracker:ClearRule(base) end
                    self.tracker:Bind(s,i<=5 and i+2 or 8,category)
                end
            elseif self:MiddleBlocked(s) then
                local list=rules[s.abilityKey]
                if list and list[1] and list[1].mode~="off" then
                    local copy={}
                    for k,rule in ipairs(list) do copy[k]=rule end
                    copy[1]={effect=0,duration=0,mode="off"}
                    local any=false
                    for k=2,#copy do if copy[k].mode~="off" then any=true end end
                    rules[s.abilityKey]=any and copy or nil
                    self.tracker:Bind(s,i+2,category)
                end
            end
        end end
    end
end
local function passivePosition(corner,w,h)
    local x=corner%2==1 and 0 or SIZE-w
    local y=corner<=2 and SIZE-h or corner<=4 and 0 or corner<=6 and -h-2 or SIZE+2
    return x,y
end
local function passiveIntersects(x,y,w,h,corner,badgeW,badgeH)
    local px,py=passivePosition(corner,badgeW,badgeH)
    return x and y and w and h and x<px+badgeW and x+w>px and y<py+badgeH and y+h>py or false
end
local function passiveCorner(blockedLeft,blockedRight,blockedTopLeft,blockedTopRight,used,w,h)
    for corner=1,PASSIVE_CORNERS do
        local blocked=(corner==1 and blockedLeft) or (corner==2 and blockedRight) or
            (corner==3 and blockedTopLeft) or (corner==4 and blockedTopRight)
        local ux,uy
        if used then ux,uy=passivePosition(used,w,h) end
        if not blocked and (not used or not passiveIntersects(ux,uy,w,h,corner,w,h)) then return corner end
    end
    return 8
end
local function passivePAOccupied(slot,corner,w,h)
    if not slot.paActive then return false end
    local time,count=slot.paTime,slot.paCount
    if time and time.x and time.y and time.w and time.h and time.label.vabText and time.label.vabText~="" and passiveIntersects(time.x-time.w/2,time.y-time.h/2,time.w,time.h,corner,w,h) then return true end
    if count and count.x and count.y and count.w and count.h and count.label.vabText and count.label.vabText~="" and passiveIntersects(count.x-count.w/2,count.y-count.h/2,count.w,count.h,corner,w,h) then return true end
    return slot.paMainW and slot.paMainW<SIZE and passiveIntersects(slot.paMainX,slot.paMainY,slot.paMainW,slot.paMainH,corner,w,h) or false
end
local function passiveOccupied(slot,corner,w,h)
    local target=not slot.paActive and slot.target.vabText and slot.target.vabText~=""
    if target then
        local tw,th=slot.recipientW or 20,slot.recipientH or 20
        local cx=slot.groupBuffCount and 16 or 15
        local cy=slot.groupBuffCount and 55 or 11
        if passiveIntersects(cx-tw/2,cy-th/2,tw,th,corner,w,h) then return true end
    end
    if not slot.paActive and slot.stack.vabText and slot.stack.vabText~="" then
        local sw,sh=slot.stackBadgeWidth or 26,slot.stackBadgeHeight or 24
        if passiveIntersects(49-sw/2,13-sh/2,sw,sh,corner,w,h) then return true end
    end
    for index=2,3 do
        if slot.extraTimers[index].vabVisible then
            local ew=slot.extraTimerWidths and slot.extraTimerWidths[index] or 30
            local eh=slot.extraTimerHeights and slot.extraTimerHeights[index] or 20
            local top=slot.paActive or (index==2 and slot.recipientCountVisible)
            local cx=index==2 and 16 or 48
            local cy=top and 11 or 54
            if passiveIntersects(cx-ew/2,cy-eh/2,ew,eh,corner,w,h) then return true end
        end
    end
    if slot.landslideLabel and slot.landslideLabel.vabText and slot.landslideLabel.vabText~="" then
        local lw,lh=slot.landslideWidth or 18,slot.landslideHeight or 17
        if passiveIntersects(1,SIZE-lh+1,lw,lh,corner,w,h) then return true end
    end
    if not slot.paActive and slot.auxCount and slot.auxCount.vabText and slot.auxCount.vabText~="" then
        local size=A.settings.cornerBadgeSize or 16
        local aw,ah=math.max(28,math.ceil(size*.67*4+4)),math.max(18,size+4)
        if passiveIntersects((SIZE-aw)/2,10-ah/2,aw,ah,corner,w,h) then return true end
    end
    if slot.estimatedShown and passiveIntersects(22,1,20,20,corner,w,h) then return true end
    return passivePAOccupied(slot,corner,w,h)
end
function A:EnsurePassiveBadge(slot,index)
    slot.passiveBadges=slot.passiveBadges or {}
    local badge=slot.passiveBadges[index]
    if not badge then
        badge={back=texture(slot.container,PATH.."stackbadge-ready.dds",32,17,0,47,17),
            label=text(slot.container,12,32,17,0,46,20)}
        slot.passiveBadges[index]=badge
        self:ApplyNativeFont(badge.label,self.effectiveFont or self:ResolveFont(self.settings.fontFace),self.settings.cornerBadgeSize or 16,self.settings.fontStyle,true)
        badge.back:SetHidden(true); labelHidden(badge.label,true)
    end
    return badge
end
function A:ShowPassiveBadges(slot,left,duration,second,secondDuration,kind)
    local badges=slot.passiveBadges
    local firstShown=left and left>0
    local secondShown=second and second>0
    if not firstShown and not secondShown then
        if badges then for i=1,2 do
            local badge=badges[i]
            if badge and badge.visible then badge.visible=false; badge.back:SetHidden(true); labelHidden(badge.label,true) end
        end end
        return
    end
    if not badges then self:EnsurePassiveBadge(slot,firstShown and 1 or 2); badges=slot.passiveBadges end
    -- Mastery boxes stay within half the skill; the font fits (FitBadgeText).
    local size,badgeW,badgeH=passiveBadgeSize(self.settings.cornerBadgeSize,kind)
    local lowerLeft=passiveOccupied(slot,1,badgeW,badgeH)
    local lowerRight=passiveOccupied(slot,2,badgeW,badgeH)
    local topLeft=passiveOccupied(slot,3,badgeW,badgeH)
    local topRight=passiveOccupied(slot,4,badgeW,badgeH)
    local used
    for index=1,2 do
        local remain=index==1 and left or second
        local span=index==1 and duration or secondDuration
        local shown=remain and remain>0
        local badge=badges[index]
        if shown and not badge then badge=self:EnsurePassiveBadge(slot,index) end
        if badge then
            if shown then
                local prefix=kind=="arcanist" and (index==1 and "A" or "F") or ""
                local value=prefix..tostring(wholeSeconds(seconds(remain),span))
                -- Two mastery badges share the bottom row: at most half the icon each.
                local _,w=self:FitBadgeText(badge.label,self.effectiveFont or self:ResolveFont(self.settings.fontFace),
                    self.settings.fontStyle,true,value,size,badgeW,kind=="arcanist" and SIZE/2 or 40)
                local corner=passiveCorner(lowerLeft,lowerRight,topLeft,topRight,used,badgeW,badgeH)
                used=corner
                if badge.corner~=corner or badge.w~=w or badge.h~=badgeH then
                    local x,y=passivePosition(corner,w,badgeH)
                    badge.back:SetDimensions(w,badgeH); badge.label:SetDimensions(w,badgeH)
                    reposition(badge.back,slot.container,x,y)
                    reposition(badge.label,slot.container,x,y-1)
                    badge.corner,badge.w,badge.h=corner,w,badgeH
                end
                local tint=kind=="arcanist" and (index==1 and "abyss" or "fate") or "vampire"
                if badge.tint~=tint then
                    if tint=="abyss" then color(badge.label,.66,1,.81)
                    elseif tint=="fate" then color(badge.label,.71,.88,1)
                    else color(badge.label,1,.90,.70) end
                    badge.tint=tint
                end
                setText(badge.label,value)
            end
            if badge.visible~=not not shown then
                badge.visible=not not shown
                badge.back:SetHidden(not shown); labelHidden(badge.label,not shown)
            end
        end
    end
end
function A:EnsureLandslide(slot)
    if not slot.landslideLabel then
        -- Reuse the existing beveled metallic badge, with an emerald tint.
        slot.landslideBadge=texture(slot.container,PATH.."stackbadge-ready.dds",18,17,1,SIZE-18,17)
        color(slot.landslideBadge,.48,1,.67)
        slot.landslideLabel=text(slot.container,self.settings.cornerBadgeSize or 16,18,17,1,SIZE-19,19)
        slot.landslideLabel.vabLandslide=true
        self:ApplyNativeFont(slot.landslideLabel,self.effectiveFont or self:ResolveFont(self.settings.fontFace),self.settings.cornerBadgeSize or 16,self.settings.fontStyle,true)
        color(slot.landslideLabel,.63,1,.80)
        slot.landslideBadge:SetHidden(true); labelHidden(slot.landslideLabel,true)
    end
end
local function sizeAuxCount(slot,size)
    local width=math.max(28,math.ceil(size*.67*4+4))
    local height=math.max(18,size+4)
    slot.auxCount:SetDimensions(width,height)
    reposition(slot.auxCount,slot.container,(SIZE-width)/2,10-height/2)
end
function A:EnsureAuxCount(slot)
    if not slot.auxCount then
        local label=text(slot.container,14,28,18,18,0,18)
        label.vabAuxCount=true
        slot.auxCount=label
        self:ApplyNativeFont(label,self.effectiveFont or self:ResolveFont(self.settings.fontFace),self.settings.cornerBadgeSize or 16,self.settings.fontStyle,true)
        sizeAuxCount(slot,self.settings.cornerBadgeSize or 16)
        color(label,1,.82,.35); labelHidden(label,true)
    end
end
local function positionExtraTimer(slot,index,top)
    local width=slot.extraTimerWidths and slot.extraTimerWidths[index] or 30
    local height=slot.extraTimerHeights and slot.extraTimerHeights[index] or 20
    local cfg=A.settings
    local cx=index==2 and 16+(cfg.extraLeftX or 0) or 48+(cfg.extraRightX or 0)
    local cy=(top and 11 or 54)+(index==2 and (cfg.extraLeftY or 0) or (cfg.extraRightY or 0))
    reposition(slot.extraTimers[index],slot.container,cx-width/2,cy-height/2)
end
function A:RefreshCornerTimerPositions()
    for _,row in pairs(self.slots) do
        for _,slot in pairs(row) do
            if slot.extraTimers then
                for j=2,3 do positionExtraTimer(slot,j,slot.paActive or (j==2 and slot.recipientCountVisible)) end
            end
        end
    end
end

function A:PreviewCornerTimers(control)
    local w=self.cornerTimerPreview
    if not w then
        w=WM:CreateTopLevelWindow(ADDON.."CornerTimerPreview"); self.cornerTimerPreview=w
        w:SetDimensions(176,176); w:SetDrawTier(DT_HIGH); w:SetClampedToScreen(true); w:SetMouseEnabled(false)
        local bg=WM:CreateControl(nil,w,CT_BACKDROP)
        bg:SetAnchorFill(w); bg:SetCenterColor(.06,.06,.06,.94); bg:SetEdgeColor(.37,.78,.68,1); bg:SetEdgeTexture("",1,1,2)
        local p=panel(w,SIZE,SIZE,56,56)
        local sample={container=p,extraTimers={},extraTimerHeights={}}
        w.sample=sample
        texture(p,GetAbilityIcon(61505),INNER,INNER,INSET,INSET,1)
        texture(p,PATH.."frame.dds",SIZE,SIZE,0,0,3)
        for j=2,3 do
            sample.extraTimers[j]=text(p,16,30,20,0,0)
            setText(sample.extraTimers[j],j==2 and "5" or "10")
        end
        w:SetHandler("OnUpdate",function()
            if w.slider:IsHidden() or GetFrameTimeMilliseconds()>=w.hideAt then w:SetHidden(true) end
        end)
    end
    local cfg=self.settings
    for j=2,3 do
        local label=w.sample.extraTimers[j]
        local size=boundedSize(j==2 and cfg.extraLeftSize or cfg.extraRightSize,cfg.extraSize or 16,10,22)
        local height=math.max(20,size+4)
        w.sample.extraTimerHeights[j]=height; label:SetDimensions(30,height)
        positionExtraTimer(w.sample,j,false)
        self:ApplyNativeFont(label,self.effectiveFont or self:ResolveFont(cfg.fontFace),size,cfg.fontStyle)
        paint(label,j==2 and cfg.secondColor or cfg.thirdColor)
    end
    w.slider=control; w.hideAt=GetFrameTimeMilliseconds()+2500
    w:ClearAnchors()
    if GuiRoot:GetWidth()-control:GetRight()>=188 then w:SetAnchor(LEFT,control,RIGHT,12,0)
    else w:SetAnchor(RIGHT,control,LEFT,-12,0) end
    w:SetHidden(false)
end
-- Reuse the ordinary target label; only add one metallic backing for a
-- supported group buff. Prewarm at binding time, never on the first buff.
function A:PrepareRecipientBadge(slot)
    local cfg=self.settings
    local group=slot.groupBuffCount and true or false
    if group and not slot.recipientBadge then
        slot.recipientBadge=texture(slot.container,PATH.."stackbadge-ready.dds",26,18,1,SIZE-18,17)
        slot.recipientBadge.vabRecipientBadge=true
        slot.recipientBadge:SetHidden(true)
    end
    if slot.targetGroupStyle~=group then
        slot.targetGroupStyle=group
        local label=slot.target
        label.vabLevel=group and 19 or 9
        label:SetDrawLevel(label.vabLevel)
        for _,sh in ipairs(label.vabOutline or {}) do sh:SetDrawLevel(label.vabLevel-1) end
        for _,sh in ipairs(label.vabWeight or {}) do sh:SetDrawLevel(label.vabLevel) end
        label.vabFontGeneration=nil
    end
    local targetSize=boundedSize(cfg.targetSize,16,10,22)
    local width,height=recipientBadgeSize(targetSize,group)
    if slot.recipientW~=width or slot.recipientH~=height or slot.recipientGeometryGroup~=group then
        slot.recipientW,slot.recipientH,slot.recipientGeometryGroup=width,height,group
        slot.target:SetDimensions(width,height)
        local x=(group and 16 or 15)-width/2
        local y=(group and 55 or 11)-height/2
        reposition(slot.target,slot.container,x,y)
        if slot.recipientBadge then
            slot.recipientBadge:SetDimensions(width,height)
            reposition(slot.recipientBadge,slot.container,x,y+1)
        end
    end
    self:ApplyNativeFont(slot.target,self.effectiveFont or self:ResolveFont(cfg.fontFace),targetSize,cfg.fontStyle,group and true or nil)
    slot.target.countFitText=nil
    if slot.recipientBadge and not group then slot.recipientBadge:SetHidden(true) end
end
function A:ShowTargetCount(slot,value)
    setText(slot.target,value)
    if value~="" then
        local size=boundedSize(self.settings.targetSize,16,10,22)
        local label=slot.target
        if label.countFitText~=value or label.countFitSize~=size or label.countFitGeneration~=self.fontGeneration then
            local font=self.effectiveFont or self:ResolveFont(self.settings.fontFace)
            if slot.groupBuffCount then
                -- Metallic group badge: fit inside its bevel, widen a little if needed.
                local _,w=self:FitBadgeText(label,font,self.settings.fontStyle,true,value,size,slot.recipientW or 30,32)
                if w~=slot.recipientW then
                    local h=slot.recipientH or 18
                    slot.recipientW=w; label:SetDimensions(w,h); reposition(label,slot.container,16-w/2,55-h/2)
                    if slot.recipientBadge then slot.recipientBadge:SetDimensions(w,h); reposition(slot.recipientBadge,slot.container,16-w/2,55-h/2+1) end
                end
            else
                self:ApplyNativeFont(label,font,size,self.settings.fontStyle,nil)
                local measured=label.GetStringWidth and label:GetStringWidth(value) or 0
                local room=(slot.recipientW or 30)-2
                if type(measured)=="number" and measured>room and measured>0 then
                    self:ApplyNativeFont(label,font,math.max(8,math.floor(size*room/measured)),self.settings.fontStyle,nil)
                end
            end
            label.countFitText,label.countFitSize,label.countFitGeneration=value,size,self.fontGeneration
        end
    end
    if slot.recipientBadge then
        local visible=slot.groupBuffCount and value~="" and not slot.paActive
        local showBadge=visible and self.settings.stackBadge
        if locallyHidden(slot.recipientBadge)==showBadge then slot.recipientBadge:SetHidden(not showBadge) end
        if not slot.paActive and slot.recipientCountVisible~=visible then
            -- The cyan auxiliary timer uses the lower left by default.
            -- Move it above the skill temporarily if the recipient badge is visible.
            positionExtraTimer(slot,2,visible)
            slot.recipientCountVisible=visible
        end
    end
end
function A:AuxiliaryCount(slot,value)
    local landslide=value:sub(1,2)=="L:" and value:match("^L:(%d+)$") or nil
    if landslide then self:EnsureLandslide(slot) end
    if slot.landslideLabel then
        local visible=landslide~=nil
        local width,height=stackBadgeSize(self.settings.cornerBadgeSize or 16,landslide or "")
        if landslide then
            local _
            _,width=self:FitBadgeText(slot.landslideLabel,self.effectiveFont or self:ResolveFont(self.settings.fontFace),
                self.settings.fontStyle,true,landslide,self.settings.cornerBadgeSize or 16,width,36)
        end
        if slot.landslideWidth~=width or slot.landslideHeight~=height then
            slot.landslideWidth,slot.landslideHeight=width,height
            slot.landslideBadge:SetDimensions(width,height); reposition(slot.landslideBadge,slot.container,1,SIZE-height+2)
            slot.landslideLabel:SetDimensions(width,height); reposition(slot.landslideLabel,slot.container,1,SIZE-height+1)
        end
        if slot.landslideBadge:IsHidden()~=(not visible or not self.settings.stackBadge) then slot.landslideBadge:SetHidden(not visible or not self.settings.stackBadge) end
        setText(slot.landslideLabel,landslide or ""); labelHidden(slot.landslideLabel,not visible)
    end
    if landslide then value="" end
    if value~="" and not slot.auxCount then self:EnsureAuxCount(slot) end
    if slot.auxCount then
        setText(slot.auxCount,value)
        labelHidden(slot.auxCount,value=="" or slot.paActive==true)
    end
end

function A:SyncPA()
    if not self.pa then return end
    local wanted=false
    if self.settings.enabled and self.settings.paEnabled then
        for r=1,2 do if self.categories and self.categories[r] then
            for i=1,5 do if self.slots[r][i].paEligible then wanted=true; break end end
        end end
    end
    self.pa:Sync(wanted)
    -- Putting the set on hands the Assault skills to PA (own timers removed).
    local gear=self.pa.hasGear and wanted or false
    if gear~=self.paGearSeen then
        self.paGearSeen=gear
        if gear and not self.enforcingPA then
            self.enforcingPA=true; self:EnforceTrackingLocks(); self.tracker.syncDirty=true
            self.tracker:Sync(self.slots,self.categories); self.enforcingPA=nil
        end
    end
    if self.pa.hasGear and wanted and self.effectiveFont then
        for r=1,2 do if self.categories and self.categories[r] then
            for i=1,5 do self:PrepareSlotControls(self.slots[r][i]) end
        end end
    end
end

-- Two compact, independently positioned badges. Allocate lazily and reuse
-- the existing texture. Cache geometry and text; no animation/update loop.
local PA_KINDS={Main=true,Time=true,Count=true}
local PA_NAMES={Main="Skill timer",Time="PA timer",Count="PA recipients"}
local function paCenter(x,y) return x>=24 and x<=40 and y>=23 and y<=42 end
local function paGeometry(cfg,kind,value)
    local x,y=cfg["pa"..kind.."X"],cfg["pa"..kind.."Y"]
    local center=paCenter(x,y)
    local size=cfg["pa"..kind.."Size"]
    if size==0 then size=center and cfg.timerSize or (cfg.cornerBadgeSize or 16) end
    size=math.max(9,size)
    if not center and size<=12 then size=math.min(size,math.floor(26/(.67*math.max(1,#value)))) end
    local width=center and 64 or math.max(16,math.ceil(size*.67*math.max(1,#value)+6))
    if not center and cfg["pa"..kind.."Size"]==0 then width=math.min(32,width) end
    return x,y,size,width,center and 64 or size+4,center
end
function A:PaintPABadge(slot,kind,value)
    local cfg=self.settings
    local badge=slot["pa"..kind]
    if value~="" and not badge then
        badge={back=texture(slot.container,PATH.."stackbadge-ready.dds",28,16,0,0,17),
            label=text(slot.container,12,28,16,0,0,19)}
        badge.label.vabPA=kind; slot["pa"..kind]=badge
    end
    if not badge then return end
    local shown=value~=""
    if shown then
        local x,y,size,width,height,center=paGeometry(cfg,kind,value)
        local font=self.effectiveFont or self:ResolveFont(cfg.fontFace)
        if not center then
            size,width=self:FitBadgeText(badge.label,font,cfg.fontStyle,true,value,size,width,math.max(width,44))
        elseif cfg["pa"..kind.."Size"]==0 and #value>2 then
            size=self:FitBadgeText(badge.label,font,cfg.fontStyle,nil,value,size,width,width)
        end
        if badge.w~=width or badge.h~=height or badge.x~=x or badge.y~=y then
            badge.w,badge.h,badge.x,badge.y=width,height,x,y
            badge.back:SetDimensions(width,height); reposition(badge.back,slot.container,x-width/2,y-height/2)
            badge.label:SetDimensions(width,height); reposition(badge.label,slot.container,x-width/2,y-height/2-(center and 0 or 1))
        end
        if badge.font~=font or badge.size~=size or badge.style~=cfg.fontStyle or badge.generation~=self.fontGeneration or badge.center~=center then
            self:ApplyNativeFont(badge.label,font,size,cfg.fontStyle,not center and true or nil)
            badge.font,badge.size,badge.style,badge.generation,badge.center=font,size,cfg.fontStyle,self.fontGeneration,center
        end
        paint(badge.label,cfg["pa"..kind.."Color"])
    end
    local hideBack=not shown or not cfg.paBadge or badge.center==true
    -- IsHidden can reflect a hidden parent (settings/combat scene). Always
    -- update the local flag so a prewarmed badge cannot reappear empty.
    if locallyHidden(badge.back)~=hideBack then badge.back:SetHidden(hideBack) end
    setText(badge.label,value); labelHidden(badge.label,not shown)
end
function A:PositionPAMain(slot,active)
    local cfg=self.settings
    local value=slot.timer.vabText or ""
    local x,y,size,w,h,center=32,33,cfg.timerSize,64,64,true
    if active then x,y,size,w,h,center=paGeometry(cfg,"Main",value) end
    if active and cfg.paMainSize==0 and (not center or #value>2) then
        size,w=self:FitBadgeText(slot.timer,self.effectiveFont or self:ResolveFont(cfg.fontFace),cfg.fontStyle,
            not center and true or nil,value,size,w,center and w or 44)
    end
    local left,top=x-w/2,y-h/2
    if not center then top=top-1 end
    if slot.paMainX~=left or slot.paMainY~=top or slot.paMainW~=w or slot.paMainH~=h then
        slot.timer:SetDimensions(w,h); reposition(slot.timer,slot.container,left,top)
        slot.paMainX,slot.paMainY,slot.paMainW,slot.paMainH=left,top,w,h
    end
    -- Main timer keeps its own text and warning colors; only its geometry
    -- changes. Once PA expires, the normal full-size center returns.
    self:ApplyNativeFont(slot.timer,self.effectiveFont or self:ResolveFont(cfg.fontFace),size,cfg.fontStyle,not center and true or nil)
    local showBack=active and not center and cfg.paBadge and value~=""
    if showBack and not slot.paMainBack then slot.paMainBack=texture(slot.container,PATH.."stackbadge-ready.dds",w,h,left,top+1,13) end
    if slot.paMainBack then
        local b=slot.paMainBack
        if showBack and (b.paX~=left or b.paY~=top or b.paW~=w or b.paH~=h) then
            b:SetDimensions(w,h); reposition(b,slot.container,left,top+1); b.paX,b.paY,b.paW,b.paH=left,top,w,h
        end
        if locallyHidden(b)==showBack then b:SetHidden(not showBack) end
    end
end
function A:ShowPA(slot,count,left,total)
    local cfg=self.settings
    local active=count>0 and left>0 and (slot.paEditorSample or cfg.paEnabled) and (cfg.paShowTime or cfg.paShowCount)
    if active or slot.paActive then self:PositionPAMain(slot,active) end
    if active then
        self:PaintPABadge(slot,"Time",cfg.paShowTime and tostring(wholeSeconds(left)) or "")
        self:PaintPABadge(slot,"Count",cfg.paShowCount and (cfg.paFraction and count.."/"..total or tostring(count)) or "")
        labelHidden(slot.target,true); labelHidden(slot.stack,true); if not slot.stackBadge:IsHidden() then slot.stackBadge:SetHidden(true) end
        if slot.recipientBadge then slot.recipientBadge:SetHidden(true) end
        if slot.auxCount then labelHidden(slot.auxCount,true) end
    else
        self:PaintPABadge(slot,"Time",""); self:PaintPABadge(slot,"Count","")
        if slot.paActive then
            labelHidden(slot.target,false); labelHidden(slot.stack,false)
            slot.stackBadge:SetHidden(not (cfg.stackBadge and (slot.stack.vabText or "")~=""))
            if slot.auxCount then labelHidden(slot.auxCount,(slot.auxCount.vabText or "")=="") end
            slot.recipientCountVisible=nil
        end
    end
    if slot.paActive~=active then
        -- Custom secondary effect timers remain available, moved to the
        -- freed top corners during PA coverage rather than being discarded.
        for j=2,3 do positionExtraTimer(slot,j,active or (j==2 and slot.recipientCountVisible)) end
        slot.paActive=active
    end
end

-- Prepare only the optional controls used by the bound skill. PA sample
-- text is immediately cleared before the next frame, never shown as a buff.
function A:PrepareSlotControls(slot)
    if not self.effectiveFont then return end
    local passiveKind=passiveSlotKind(self.settings,slot)
    if passiveKind then
        self:EnsurePassiveBadge(slot,1)
        if passiveKind=="arcanist" then self:EnsurePassiveBadge(slot,2) end
    end
    self:PrepareRecipientBadge(slot)
    if slot.landslideSlot and self.settings.showLandslide then self:EnsureLandslide(slot) end
    if slot.externalCountEffect and self.settings.showExternalCounts then self:EnsureAuxCount(slot) end
    local cfg=self.settings
    if not slot.paEligible or not cfg.paEnabled or slot.paActive then return end
    if not self.pa or not self.pa.hasGear then return end
    local generation=self.fontGeneration or 0
    if slot.paPrepared==generation and slot.paPreparedLayout==self.paLayoutGeneration then return end
    if cfg.paShowTime then self:PaintPABadge(slot,"Time","0"); self:PaintPABadge(slot,"Time","") end
    if cfg.paShowCount then self:PaintPABadge(slot,"Count","0"); self:PaintPABadge(slot,"Count","") end
    local _,_,size,_,_,center=paGeometry(cfg,"Main","0")
    if not center and not slot.paMainBack then
        slot.paMainBack=texture(slot.container,PATH.."stackbadge-ready.dds",28,16,0,0,13)
        slot.paMainBack:SetHidden(true)
    end
    self:ApplyNativeFont(slot.timer,self.effectiveFont,size,cfg.fontStyle,not center and true or nil)
    self:ApplyNativeFont(slot.timer,self.effectiveFont,cfg.timerSize,cfg.fontStyle)
    slot.paPrepared=generation; slot.paPreparedLayout=self.paLayoutGeneration
end


function A:SwapPABadges(first,second)
    first,second=first or "Time",second or "Count"
    if first==second or not PA_KINDS[first] or not PA_KINDS[second] then return end
    local s=self.settings
    for _,suffix in ipairs({"X","Y","Size"}) do
        local a,b="pa"..first..suffix,"pa"..second..suffix
        s[a],s[b]=s[b],s[a]
    end
    self:RefreshPALayout()
end
function A:RefreshPALayout()
    -- Layout-only edits do not rebuild tracking rules or event filters.
    self.paLayoutGeneration=(self.paLayoutGeneration or 0)+1
    if not self.preview and self.pa then
        local count,left,total=self.pa:Get()
        for r=1,2 do for i=1,5 do
            local slot=self.slots[r][i]
            if self.categories[r] and (slot.paEligible or slot.paActive) then
                self:PrepareSlotControls(slot)
                self:ShowPA(slot,slot.paEligible and count or 0,left,total)
            end
        end end
    end
    self:UpdatePAEditor()
end
function A:ResetPA()
    for k,v in pairs(APPEARANCE) do if k:match("^pa[A-Z]") then self.settings[k]=copyValue(v) end end
    self:ApplySettings()
end
function A:UpdatePAEditor()
    if not self.paEditor or self.paEditor:IsHidden() then return end
    local slot=self.paSample
    local active=self.paPreviewActive
    local cfg=self.settings
    if not active then self:PositionPAMain(slot,false) end
    self:ApplyNativeFont(slot.stack,self.effectiveFont,cfg.stackSize,cfg.fontStyle,true)
    self:ApplyNativeFont(slot.target,self.effectiveFont,cfg.targetSize,cfg.fontStyle)
    setText(slot.timer,"8")
    setText(slot.target,"6"); setText(slot.stack,"2")
    self:ShowPA(slot,active and 12 or 0,4.2,12)
    local roles={Main="8",Time="5",Count=cfg.paFraction and "12/12" or "12"}
    for kind,hit in pairs(self.paEditorHits) do
        local visible=kind=="Main" or (active and (kind=="Time" and cfg.paShowTime or kind=="Count" and cfg.paShowCount))
        local x,y,_,width,height,center=paGeometry(cfg,kind,roles[kind])
        if not active and kind=="Main" then x,y,width,height,center=32,33,36,26,true end
        if center then width,height=36,26 end
        hit:SetDimensions(width,height); reposition(hit,slot.container,x-width/2,y-height/2)
        hit.selection:SetDimensions(width,height); hit.selection:SetHidden(kind~=self.paSelected)
        hit:SetHidden(not visible)
        local card=self.paEditorCards[kind]
        local value=roles[kind]
        if card.displayValue~=value then
            card.value:SetText(value)
            local width=math.max(22,math.ceil(card.value:GetStringWidth(value))+12)
            card.chip:SetWidth(width); card.chip.shadow:SetWidth(width)
            card.displayValue=value
        end
        card.selected:SetHidden(kind~=self.paSelected)
    end
    local selected=self.paSelected
    self.paSwapStep:SetText(selected and "2 / 2" or "1 / 2")
    self.paSwapSource:SetText(selected and PA_NAMES[selected] or "Swap positions")
    self.paEditorStatus:SetText(selected and "Choose the value to swap with" or "Choose the first value")
    self.paEditorStatus:SetAlpha(1)
    self.paEditorState:SetText(active and "PA active" or "PA inactive")
    self.paEditor:SetHandler("OnUpdate",self.paSelected and cfg.animations~=false and self.paPulse or nil)
    if self.paSelected then
        self.paEditorCards[self.paSelected].selected:SetAlpha(1)
        self.paEditorHits[self.paSelected].selection:SetAlpha(1)
    end
    local kind=self.paSelected
    local size=kind and cfg["pa"..kind.."Size"]
    local badge=kind and slot["pa"..kind]
    local resolved=kind and select(3,paGeometry(cfg,kind,roles[kind]))
    if active and kind=="Main" then resolved=slot.timer.vabFontSize or resolved end
    if active and badge and badge.size and kind~="Main" and cfg["paShow"..kind] then resolved=badge.size end
    self.paEditorSize:SetText(size and tostring(size==0 and resolved or size) or "—")
    self.paAuto:SetAccent(size==0 and self.studioStyle.teal or self.studioStyle.card)
    self.paEditorResolvedSize=resolved
    self.paEditorCoords:SetText(kind and ("X: "..cfg["pa"..kind.."X"].."   Y: "..cfg["pa"..kind.."Y"]) or "")
end
function A:SelectPAEditorItem(kind)
    if not self.paSelected then self.paSelected=kind
    elseif self.paSelected==kind then self.paSelected=nil
    else local previous=self.paSelected; self.paSelected=nil; self:SwapPABadges(previous,kind); return end
    self:UpdatePAEditor()
end
function A:MovePAEditorItem(kind,dx,dy)
    if not PA_KINDS[kind] then return end
    local k="pa"..kind; local s=self.settings
    s[k.."X"]=math.max(0,math.min(64,math.floor(s[k.."X"]+dx+.5)))
    s[k.."Y"]=math.max(0,math.min(64,math.floor(s[k.."Y"]+dy+.5)))
    self.paSelected=kind; self:RefreshPALayout()
end
function A:OpenPAEditor()
    if self.editing or (self.IsNativeHudEditorOpen and self:IsNativeHudEditorOpen()) or (IsUnitInCombat and IsUnitInCombat("player")) then d("Zera UI: finish combat or HUD editing first."); return end
    self:CloseTrackMenu()
    if not self.paEditor then
        local w=WM:CreateTopLevelWindow(ADDON.."PAEditor"); self.paEditor=w
        w:SetHidden(true)
        w:SetHandler("OnHide",function() w:SetHandler("OnUpdate",nil); self.paDrag=nil; self.paSelected=nil end)
        if SCENE_MANAGER.RegisterTopLevel and SCENE_MANAGER.ShowTopLevel and SCENE_MANAGER.HideTopLevel then
            SCENE_MANAGER:RegisterTopLevel(w,false); self.paEditorRegistered=true
        end
        w:SetDimensions(536,366); w:SetAnchor(CENTER,GuiRoot,CENTER,0,0); w:SetDrawTier(DT_HIGH); w:SetMouseEnabled(true)
        w:SetMovable(true); w:SetClampedToScreen(true)
        local ui=self.studioStyle
        ui.prepareFont()
        ui.block(w,0,0,536,366,ui.cream,6)
        local titleFace=ui.block(w,18,14,164,38,ui.teal,3,4)
        local title=ui.label(titleFace,"PA TRACKER",0,0,164,18,ui.ink,TEXT_ALIGN_CENTER,38,true)
        title:ClearAnchors(); title:SetAnchorFill(titleFace)
        ui.block(w,18,66,164,207,ui.card,3)
        self.paEditorState=ui.label(w,"",18,76,164,15,ui.ink,TEXT_ALIGN_CENTER,24,true)
        ui.block(w,32,105,136,136,ui.field,3,3)
        local slot=makeSlot(w,36,109,true); self.paSample=slot; slot.paEditorSample=true
        self.paEditorScale=2
        slot.container:SetScale(self.paEditorScale); slot.icon:SetTexture(GetAbilityIcon and GetAbilityIcon(61505) or "/esoui/art/icons/ability_ava_004.dds")
        slot.fill:SetHeight(28); slot.fill:SetColor(.15,1,.12,.75)
        slot.stackBadge:SetHidden(false); slot.stackBadge:SetTexture(PATH.."stackbadge.dds")
        self:ApplyNativeFont(slot.timer,self.effectiveFont,self.settings.timerSize,self.settings.fontStyle)
        self:ApplyNativeFont(slot.stack,self.effectiveFont,self.settings.stackSize,self.settings.fontStyle,true)
        self:ApplyNativeFont(slot.target,self.effectiveFont,self.settings.targetSize,self.settings.fontStyle)
        ui.label(w,"Drag a value to move it",22,241,156,14,ui.soft,TEXT_ALIGN_CENTER,28)
        local listTitle=ui.label(w,"Select a value",202,14,316,18,ui.ink,nil,38,true)
        listTitle:ClearAnchors(); listTitle:SetAnchor(TOPLEFT,w,TOPLEFT,202,14)
        -- Follow the preview and value-list columns, including their gutter.
        local swapSource=ui.block(w,18,283,164,34,ui.card,3)
        local swapHint=ui.block(w,202,283,316,34,ui.card,3)
        local stepFace=ui.fill(swapSource,0,0,42,34,ui.ink,nil,2,4)
        local function centeredStatus(parent,width,size,tint,bold)
            local label=ui.label(parent,"",0,0,width,size,tint,TEXT_ALIGN_CENTER,34,bold)
            label:ClearAnchors(); label:SetAnchor(RIGHT,parent,RIGHT,0,0)
            return label
        end
        self.paSwapStep=centeredStatus(stepFace,42,15,ui.teal,true)
        self.paSwapSource=centeredStatus(swapSource,122,16,ui.ink,true)
        self.paEditorStatus=centeredStatus(swapHint,316,16,ui.ink)
        self.paEditorSize=ui.label(w,"",350,217,54,16,ui.ink,TEXT_ALIGN_CENTER,28,true)
        self.paEditorCoords=ui.label(w,"",202,250,316,14,ui.soft,nil,22)
        local function button(value,x,y,width,fn,accent)
            local b=ui.button(w,value,x,y,width,28,fn,accent or ui.card)
            b.text:ClearAnchors(); b.text:SetAnchorFill(b.face)
            return b
        end
        self.paEditorHits={}; self.paEditorCards={}
        for i,kind in ipairs({"Main","Time","Count"}) do
            local role=kind
            local y=66+(i-1)*47
            local card=panel(w,316,40,202,y); card:SetMouseEnabled(true); card:SetDrawLevel(12)
            -- The window face is at background level 2; keep row faces above it.
            ui.fill(card,0,0,316,40,ui.card,nil,2,3)
            local selected=ui.fill(card,0,0,316,40,ui.teal,nil,2,4); selected:SetHidden(true)
            local name=ui.label(card,PA_NAMES[role],12,0,218,16,ui.ink,nil,40,true)
            name:ClearAnchors(); name:SetAnchor(LEFT,card,LEFT,12,0)
            local chip=ui.block(card,0,0,22,22,ui.cream,2,5)
            chip:ClearAnchors(); chip:SetAnchor(RIGHT,card,RIGHT,-10,0)
            chip.shadow:ClearAnchors(); chip.shadow:SetAnchor(TOPLEFT,chip,TOPLEFT,2,2)
            local value=ui.label(chip,"",0,0,22,16,ui.ink,TEXT_ALIGN_CENTER,22,true)
            value:ClearAnchors(); value:SetAnchorFill(chip)
            card.chip=chip
            card:SetHandler("OnMouseUp",function(_,button,inside) if inside~=false and (button==nil or button==MOUSE_BUTTON_INDEX_LEFT) then self:SelectPAEditorItem(role) end end)
            card.value,card.selected,card.paRole=value,selected,role; self.paEditorCards[role]=card
            local hit=panel(slot.container,24,20,0,0); hit:SetDrawLevel(30); hit:SetMouseEnabled(true); hit.paRole=role
            hit.selection=texture(hit,PATH.."editframe.dds",24,20,0,0,31)
            hit:SetHandler("OnMouseDown",function(_,button)
                if (button==nil or button==MOUSE_BUTTON_INDEX_LEFT) and GetUIMousePosition then
                    local mx,my=GetUIMousePosition(); self.paDrag={role=role,x=mx,y=my}
                end
            end)
            hit:SetHandler("OnMouseUp",function(_,button,inside)
                if button~=nil and button~=MOUSE_BUTTON_INDEX_LEFT then return end
                local drag=self.paDrag; self.paDrag=nil
                if drag and drag.role==role and GetUIMousePosition then
                    local mx,my=GetUIMousePosition(); local dx,dy=(mx-drag.x)/self.paEditorScale,(my-drag.y)/self.paEditorScale
                    if math.abs(dx)>2 or math.abs(dy)>2 then self:MovePAEditorItem(role,dx,dy); return end
                end
                if inside~=false then self:SelectPAEditorItem(role) end
            end)
            self.paEditorHits[role]=hit
        end
        self.paPulse=function()
            local role=self.paSelected
            if not role then return end
            local alpha=.68+.32*math.cos(GetFrameTimeMilliseconds()*.0045)
            self.paEditorCards[role].selected:SetAlpha(alpha)
            self.paEditorHits[role].selection:SetAlpha(alpha)
            self.paEditorStatus:SetAlpha(.5+.5*alpha)
        end
        local function resize(delta)
            if not self.paSelected then return end
            local k="pa"..self.paSelected.."Size"; local size=self.settings[k]; if size==0 then size=self.paEditorResolvedSize end
            self.settings[k]=math.max(9,math.min(40,size+delta)); self:RefreshPALayout()
        end
        ui.label(w,"Font size",202,217,98,15,ui.ink,nil,28,true)
        button("−",312,217,34,function() resize(-1) end); button("+",408,217,34,function() resize(1) end)
        self.paAuto=button("Auto",450,217,68,function() if self.paSelected then self.settings["pa"..self.paSelected.."Size"]=0; self:RefreshPALayout() end end)
        button("Preview on/off",18,328,125,function() self.paPreviewActive=not self.paPreviewActive; self:UpdatePAEditor() end)
        button("Reset layout",151,328,119,function() self.paSelected=nil; self:ResetPA() end)
        button("Settings",278,328,111,function() self:ClosePAEditor(); if LibAddonMenu2 and self.settingsPanel then LibAddonMenu2:OpenToPanel(self.settingsPanel) end end)
        button("Done",397,328,121,function() self:ClosePAEditor() end,ui.teal)
        self.paPreviewActive=true
    end
    self.paSelected=nil; self.paDrag=nil; self.paPreviewActive=true
    if self.paEditorRegistered then SCENE_MANAGER:ShowTopLevel(self.paEditor) else self.paEditor:SetHidden(false) end
    self:EnterEditorInput()
    A.RaiseWindow(self.paEditor)
    self:UpdatePAEditor()
end
function A:ClosePAEditor()
    if self.paEditor and not self.paEditor:IsHidden() then
        if self.paEditorRegistered then SCENE_MANAGER:HideTopLevel(self.paEditor) else self.paEditor:SetHidden(true) end
        self.paDrag=nil; self.paSelected=nil
        -- The HUD UI scene owns a separate input action layer. Merely
        -- disabling camera UI mode leaves that layer attached on some builds.
        -- HideTopLevel already runs the native scene manager's exit lifecycle.
        -- Do not race that asynchronous scene transition with a second exit.
        if not self.paEditorRegistered and not (self.IsNativeHudEditorOpen and self:IsNativeHudEditorOpen()) then self:ReleaseEditorInput() end
    end
end
function A:ResetAttributePositions()
    local s=self.settings
    s.attrX,s.attrY=APPEARANCE.attrX,APPEARANCE.attrY
    if s.attrLayout=="Stacked" then s.attrX,s.attrY=-245,-30 end
    for _,key in ipairs({"attrHealthX","attrHealthY","attrMagickaX","attrMagickaY","attrStaminaX","attrStaminaY"}) do s[key]=0 end
end
function A:NormalizeAttributeLayout()
    local s=self.settings
    if (s.attrLayout=="Stacked" and not s.attrCustomSkin) or
       (s.attrLayout~="Stacked" and s.attrLayout~="Pyramid" and s.attrLayout~="Native") then
        s.attrLayout="Pyramid"
        self:ResetAttributePositions()
    end
end
function A:SetAttributeLayout(layout)
    if layout=="Stacked" and not self.settings.attrCustomSkin then return end
    if self.settings.attrLayout~=layout then
        self.settings.attrLayout=layout
        self:ResetAttributePositions()
    end
    self:ApplySettings()
end
function A:EnterEditorInput()
    local manager=SCENE_MANAGER
    if manager and manager.SetInUIMode then
        manager:SetInUIMode(true)
        if manager.ShowBaseScene then manager:ShowBaseScene() end
    else
        if manager and manager.SetBaseScene then manager:SetBaseScene("hudui") end
        if manager and manager.Show then manager:Show("hudui") end
        if SetGameCameraUIMode then pcall(SetGameCameraUIMode,true) end
    end
end
function A:ReleaseEditorInput()
    local manager=SCENE_MANAGER
    if not manager or (not manager:IsShowing("hudui") and not manager:IsShowing("hud")) then return end
    -- SetInUIMode switches both the base scene AND its input action layer.
    -- Turning the camera off first bypasses that transition in ESO.
    if manager.SetInUIMode then
        manager:SetInUIMode(false)
    else
        if manager.SetBaseScene then manager:SetBaseScene("hud") end
        if SetGameCameraUIMode then pcall(SetGameCameraUIMode,false) end
        if manager.Show then manager:Show("hud") end
    end
end

function A:Tick()
    if self.setCooldowns then self.setCooldowns:PaintNow() end
    if self.effectHUD then self.effectHUD:Update() end
    if self.preview then return end
    local now=GetFrameTimeMilliseconds()
    local active=GetActiveHotbarCategory()
    if active~=self.active or self.slotRefreshPending then self:RefreshSlots(true) end
    if self.swapPending and now>=self.swapPending.untilTime then self.swapPending=nil; self:RefreshSlots() end
    if self.swapTimerUntil and now>=self.swapTimerUntil then self.swapTimerUntil=nil end
    self.tracker:UpdateToggleRecovery(now)
    self.tracker:UpdateOffBalance(now)
    if not self.swapPending then self.tracker:SampleNativeBanner(self.slots[self.activeRow],active,now) end
    self.tracker:Prune(now)
    -- Sample the channel before its skill timer so both read one endpoint.
    self:SampleCast(now)
    local paCount,paLeft,paTotal=self.pa:Get()
    self.tracker:RefreshReticle()
    local follow=self.tracker.followTarget
    for row=1,2 do
        local cat=self.categories[row]
        if cat then for i=1,5 do
            local slot=i+2
            local s=self.slots[row][i]
            -- Inactive availability is deliberately frozen across a swap.
            -- Only recompute it on binding/layout/reticle/death invalidation;
            -- the active bar still samples usability every 100ms as before.
            if cat==active or s.appearanceDirty then self:UpdateSlotAppearance(s,slot,cat,now) end
            local exhaustingChannel=self.castExhaustingSlot==s and self.castExhaustingKey==s.abilityKey
            local remain,duration,stack,estimated=self.tracker:Get(s,now)
            local nativeRead=remain==nil
            if remain==nil then
                if exhaustingChannel then remain,duration=math.max(0,(self.castEnd or now)-now),self.castDuration or 0
                else remain,duration=self:ReadNativeTimer(s,slot,cat,now) end
            end
            local whipLeft,whipDuration,whipEstimated,whipKind=self.tracker:WhipTimer(s,now)
            if whipKind then
                if whipKind=="flame" and whipLeft==0 and not self.tracker.flameSeen and not self.tracker.flameEstimate then
                    -- Native 45s duration is safe; never show the unrelated
                    -- 20s Power Lash charge cooldown as the damage buff.
                    local nativeLeft,nativeDuration=remain,duration
                    if not nativeRead then nativeLeft,nativeDuration=self:ReadNativeTimer(s,slot,cat,now) end
                    if nativeDuration>=40000 and nativeDuration<=50000 and nativeLeft>0 then whipLeft,whipDuration=nativeLeft,nativeDuration end
                end
                remain,duration,estimated=whipLeft,whipDuration,whipEstimated
            end
            -- Your debuff timers follow the enemy you are looking at.
            if follow and not whipKind and not exhaustingChannel then
                local fl,fd=self.tracker:TargetTimer(s,now)
                if fl then remain,duration,estimated,nativeRead=fl,fd,false,false end
            end
            -- A corner timer marked "move to middle" takes over when it ends.
            local track=s.track
            local promote=track and not s.chain and ((track[2] and track[2].promote and 2) or (track[3] and track[3].promote and 3)) or nil
            local promoted
            if promote and not whipKind and remain<=0 then
                local pl,pd=self.tracker:Get(s,now,promote)
                if pl and pl>0 then remain,duration,estimated,promoted=pl,pd,false,promote end
            end
            -- Tracking window "Test": play the typed rows for a few seconds.
            local testing=self.studioTest and self.studioTest.key==s.abilityKey and self:StudioTestTimer(s,now,1)
            if testing then
                remain,duration,estimated=self:StudioTestTimer(s,now,1); promoted=nil
                local tp=self.studioTest and self.studioTest.phases
                local tpi=tp and ((tp[2] and tp[2].promote and 2) or (tp[3] and tp[3].promote and 3)) or nil
                if tpi and remain<=0 then
                    local pl,pd=self:StudioTestTimer(s,now,tpi)
                    if pl and pl>0 then remain,duration,promoted=pl,pd,tpi end
                end
                promote=tpi
            end
            if s.whipTimerKind~=whipKind then s.expiryActive[1]=nil; s.whipTimerKind=whipKind end
            s.isCharge=false
            if s.suppressStack then
                -- Banner aura counts and Knife's slot counters aren't stacks.
                stack=0
            else
                local charge=self.tracker:GetCharge(s,now,s.chargeId==46331 and self:ReadNativeStack(s,slot,cat,now) or nil)
                local trackedStack=self.tracker:GetStack(s,now)
                if charge~=nil then stack=charge; s.isCharge=true
                elseif trackedStack~=nil then stack=trackedStack
                else
                    -- A duration effect's stackCount may be zero even while
                    -- the actual slot has stacks; preserve the independent counter.
                    local nativeStack=self:ReadNativeStack(s,slot,cat,now)
                    stack=nativeStack>0 and nativeStack or (stack or 0)
                end
            end
            local toggled=self.tracker:ToggleActive(s,slot,cat)
            local nw=s.nwSlot and self.settings.showNothingWasted
            local nwLeft,nwCount,nwIndex=0,nil,nil
            if nw then
                nwLeft,nwCount=self.tracker:GetNothingWasted(s,now)
                stack=nwCount or 0
                s.isCharge=false
                if not (s.track and s.track[2]) then nwIndex=2
                elseif not s.track[3] then nwIndex=3 end
            end
            -- Banner's native slot duration can linger after deactivation.
            -- It is a toggle, not an ordinary timed DoT or expiry proc.
            if s.toggleGroup=="banner" and not toggled then remain,duration,stack=0,0,0 end
            if exhaustingChannel then
                remain=math.max(0,(self.castEnd or now)-now); duration=self.castDuration or 0; estimated=false
            elseif s.exhaustingSuppressedKey then
                if s.exhaustingSuppressedKey~=s.abilityKey or remain<=0 then s.exhaustingSuppressedKey=nil
                else remain,duration=0,0 end
            end
            local t=seconds(remain)
            local expired=s.expiryActive[1] and remain<=0 and not toggled
            s.expiryActive[1]=remain>0 and not toggled
            self:SetToggle(s,toggled)
            local showEstimate=estimated and remain>0 or false
            if s.estimatedShown~=showEstimate then labelHidden(s.estimate,not showEstimate); s.estimatedShown=showEstimate end
            s.lastRemaining=remain
            s.effectDuration=duration
            local finish=remain>0 and now+remain or nil
            if not finish or not s.effectEnd or math.abs(finish-s.effectEnd)>65 then s.effectEnd=finish end
            -- Native on/off state is independent of duration and usability.
            -- Never paint a permanently active toggle as an all-green timer.
            local hideFill=s.suppressFill or toggled or s.unavailable or remain<=0 or not self.settings.showFill
            if s.fill:IsHidden()~=hideFill then s.fill:SetHidden(hideFill) end
            self.fillSlots[s]=not hideFill and duration and duration>0 and true or nil
            setText(s.timer,exhaustingChannel and t>0 and string.format("%.1f",t) or timeText(t,duration,nativeRead and not whipKind and not exhaustingChannel and s.skillDuration or nil)); setTint(s.timer,t)
            setStack(s,stack)
            self:AuxiliaryCount(s,self.tracker:AuxCount(s,now))
            local targets=s.toggleGroup~="banner" and whipKind~="charges" and self.tracker:TargetCount(s,now) or 0
            self:ShowTargetCount(s,(targets>1 or (targets==1 and (self.settings.showSingleTarget or (s.groupBuffCount and self.settings.showSingleGroupBuff)))) and tostring(targets) or "")
            self:SetProc(s,not s.unavailable and self.tracker:ProcActive(s,now))
            -- Only live timers/stacks trigger the persistent border. Zero time
            -- is handled by the existing one-shot expiry flash.
            local cfg=self.settings
            -- A phase chain warns for its last phase, not each promotion.
            local loopT=s.chain and seconds(self.tracker:ChainRemaining(s,now)) or t
            local loop=whipKind~="charges" and cfg.animations and not toggled and s.toggleGroup~="banner" and not s.unavailable and not s.icon:IsHidden() and (cat==active or self:SkillOption(s,"loopInactive"))
                and ((self:SkillOption(s,"expiryLoop") and loopT>0 and loopT<=self:SkillOption(s,"loopSeconds")) or (not nw and not s.isCharge and self:SkillOption(s,"stackLoop") and stack>=self:SkillOption(s,"loopStacks")))
            local nwWarn=nw and cfg.animations and cfg.nwWarning and not s.icon:IsHidden() and nwLeft>0 and nwLeft<=cfg.nwWarnSeconds*1000
            local balanceGlow=whipKind=="balance" and cfg.animations and cfg.whipBalanceGlow~=false and not s.icon:IsHidden() and (cat==active or self:SkillOption(s,"loopInactive"))
            self:SetGoldLoop(s,loop or nwWarn or balanceGlow)
            if s.balanceGlow~=balanceGlow then s.balanceGlow=balanceGlow; s.goldLoop:SetAlpha(1) end
            if balanceGlow then
                if (not s.nextWhipPulse or now>=s.nextWhipPulse) and not self.animated[s] then
                    -- Reuse the actual expiry/fade-out effect rather than the
                    -- press flash; allow a short pause between fades.
                    flash(s,true,true); s.nextWhipPulse=now+math.max(1200,cfg.expiryMs+300)
                end
            else
                s.nextWhipPulse=nil
                if s.whipFlash then clearFlash(s) end
            end
            for index=2,3 do
                local left,extraDuration,_,approx=self.tracker:Get(s,now,index)
                if testing then left,extraDuration=self:StudioTestTimer(s,now,index); approx=false end
                if whipKind=="charges" or index==promoted then left=0 end
                if index==nwIndex then left,extraDuration,approx=nwLeft,nil,false end
                local label=s.extraTimers[index]
                local visible=left and left>0 or false
                if index~=nwIndex and s.expiryActive[index] and not visible then expired=true end
                -- A chain's next phase moving to the centre is not an expiry.
                s.expiryActive[index]=index~=nwIndex and visible and not s.chain and index~=promote
                if label.vabVisible~=visible then labelHidden(label,not visible); label.vabVisible=visible end
                if visible then
                    local value=(approx and "~" or "")..timeText(seconds(left),extraDuration)
                    setText(label,value)
                    -- Long decimals or unusually high saved values are fitted
                    -- into their own half of the icon, never over the neighbor.
                    local desired=boundedSize(index==2 and self.settings.extraLeftSize or self.settings.extraRightSize,self.settings.extraSize or 16,10,22)
                    if label.extraFitText~=value or label.extraFitSize~=desired or label.extraFitGeneration~=self.fontGeneration then
                        local font=self.effectiveFont or self:ResolveFont(self.settings.fontFace)
                        self:ApplyNativeFont(label,font,desired,self.settings.fontStyle)
                        local width=label.GetStringWidth and label:GetStringWidth(value) or 0
                        local room=(s.extraTimerWidths and s.extraTimerWidths[index] or 30)-2
                        if type(width)=="number" and width>room and width>0 then
                            self:ApplyNativeFont(label,font,math.max(8,math.floor(desired*room/width)),self.settings.fontStyle)
                        end
                        label.extraFitText,label.extraFitSize,label.extraFitGeneration=value,desired,self.fontGeneration
                    end
                    local col=index==2 and self.settings.secondColor or self.settings.thirdColor
                    setTint(label,seconds(left),col[1],col[2],col[3])
                end
            end
            if s.paEligible or s.paActive then self:ShowPA(s,s.paEligible and paCount or 0,paLeft,paTotal) end
            if s.vampirePassiveSlot or s.arcanistPassiveSlot or s.passiveBadges then
                local left,span,extra,extraSpan,kind=self.tracker:GetPassiveBadges(s,now)
                self:ShowPassiveBadges(s,left,span,extra,extraSpan,kind)
            end
            -- Transition only: refreshes, empty slots, bar swaps and rule edits
            -- never continuously trigger expiry glow.
            if expired and self.updating and not s.unavailable and s.toggleGroup~="banner" then flash(s,true) end
        end end
    end
    setText(self.passiveTimer,self.tracker:PassiveText(now))
    if self.swapDebug and self.swapDebugUntil and now<=self.swapDebugUntil then self:ReportSwapDebug() end
    if self.usableDebug then self:ReportUsableDebug() end
    self:ReadResources(now)
    local ult,cost=self.ultPower,self.mainCost
    local mainState=self.slots[self.activeRow][6]
    local weaponBlocked=self:WrongWeapon(mainState,self.active)
    local ready=cost>0 and ult>=cost and not weaponBlocked
    setText(self.ultimate.value,tostring(ult))
    setCost(self.primaryCost,cost,ult,weaponBlocked)
    local remain,estimate,extra,targets,ultSpan,extraSpan,ultSkillSpan=self:UltDuration(self.active,self.activeRow,now)
    local ultActive=remain>0
    local mainToggle=mainState.toggleGroup and self.tracker:ToggleActive(mainState,8,self.active) and mainState.toggleGroup or nil
    ultimateRing(self.ultimate,ultActive,cost>0 and ult/cost or 0,ready,mainToggle)
    ultimateIcon(self.ultimate,ready)
    if ready and not self.ultReady and mainToggle~="overload" then flash(self.ultimate) end
    self.ultReady=ready
    if self.otherCategory then
        local c2=self.backCost or 0
        local backRemain,backEstimate,backExtra,backTargets,backSpan,backExtraSpan,backSkillSpan=self:UltDuration(self.otherCategory,3-self.activeRow,now)
        local backActive=backRemain>0
        local backState=self.slots[3-self.activeRow][6]
        local backBlocked=self:WrongWeapon(backState,self.otherCategory)
        local backReady=c2>0 and ult>=c2 and not backBlocked
        setCost(self.secondaryCost,c2,ult,backBlocked)
        local backToggle=self.settings.showBackUlt and backState.toggleGroup and self.tracker:ToggleActive(backState,8,self.otherCategory) and backState.toggleGroup or nil
        ultimateRing(self.secondary,backActive,c2>0 and ult/c2 or 0,backReady,backToggle)
        ultimateIcon(self.secondary,backReady)
        -- If the active effect is on the other bar, carry its countdown above
        -- the large meter; when both are active, retain both durations.
        if ultActive or (extra and extra>0) then self:ShowUltDuration(self.ultimate,remain,estimate,extra,targets,ultSpan,extraSpan,ultSkillSpan)
        else self:ShowUltDuration(self.ultimate,backRemain,backEstimate,backExtra,backTargets,backSpan,backExtraSpan,backSkillSpan) end
        self:ShowUltDuration(self.secondary,ultActive and backRemain or 0,backEstimate,ultActive and backExtra or nil,ultActive and backTargets or nil,backSpan,backExtraSpan,backSkillSpan)
    else setCost(self.secondaryCost,nil,ult); self:ShowUltDuration(self.secondary,0,false); self:ShowUltDuration(self.ultimate,remain,estimate,extra,targets,ultSpan,extraSpan,ultSkillSpan); ultimateRing(self.secondary,false,0,false) end
    local q=GetCurrentQuickslot()
    if q and self.settings.showQuickslot then
        local rem,dur,global=GetSlotCooldownInfo(q,HOTBAR_CATEGORY_QUICKSLOT_WHEEL)
        if not self.inventoryEvents or self.quickDirty or not self.quickCountAt or now-self.quickCountAt>=1000 then
            local count=GetSlotItemCount(q,HOTBAR_CATEGORY_QUICKSLOT_WHEEL) or 0
            setText(self.quick.sub,count>0 and tostring(count) or "")
            self.quickDirty=false; self.quickCountAt=now
        end
        -- Global 1s skill cooldown is NOT a potion cooldown.
        if (rem or 0)>0 and (dur or 0)>2000 then
            self.quickEnd=now+rem; self.quickDuration=dur
        elseif (rem or 0)<=0 and not global then self.quickEnd=nil; self.quickDuration=nil end
        local cooling=self.quickEnd and self.quickEnd>now or false
        meterDesaturation(self.quick,cooling and .8 or 0)
        if self.quickCooling~=cooling then self.quick.icon:SetAlpha(cooling and .23 or 1) end
        if not cooling and self.quickCooling then flash(self.quick) end
        self.quickCooling=cooling
    end
    self:RefreshSynergy()
end
function A:SampleCast(now)
    if not self.lastCastSlot or not self.lastCastTime then return end
    local elapsed=now-self.lastCastTime
    local mode=self.castMode
    if self.active~=self.lastCastCategory then
        -- An instant skill has already left the hand: its global cooldown
        -- keeps running on the new bar, so a quick weapon swap must not
        -- erase the bar. The outgoing bar's slot readings are unreliable
        -- after the swap; finish the known endpoint on the frame clock.
        -- Channels and hard casts still clear: a swap either waits for
        -- them to finish or cancels them.
        if mode~="gcd" then self:ClearCast(); return end
        if not self.castEnd then
            if elapsed>200 then self:ClearCast() end
        elseif now>=self.castEnd or elapsed>15000 then self:ClearCast() end
        return
    end
    if mode=="indefinite" then
        local active=self.tracker:ToggleActive(self.castToggleSlot,self.lastCastSlot,self.lastCastCategory)
        if active then self.castToggleSeen=true
        elseif self.castToggleSeen or elapsed>350 then self:ClearCast() end
        return
    end
    if self.castExhaustingSlot then
        local s=self.castExhaustingSlot
        if s.abilityKey~=self.castExhaustingKey then self:ClearCast(); return end
        local blocked=IsBlockActive and IsBlockActive() or false
        if blocked and not self.castBlocked and elapsed>100 then self:ClearCast(); return end
        self.castBlocked=blocked
        -- The slot effect countdown already accounts for consumed Crux.
        -- Do not add Crux again or let the ordinary GCD shorten this timer.
        local remaining,duration=self:ReadNativeTimer(s,self.lastCastSlot,self.lastCastCategory,now)
        local total=elapsed+remaining
        local base=self.castBase
        local valid=remaining>0 and total>=base-600 and total<=base+1600
            and (duration<=0 or (duration>=base-600 and duration<=base+1600))
        if valid and (self.castNative or elapsed>=150 or total>=self.castDuration-250) then
            local finish=now+remaining
            if not self.castNative or math.abs(finish-self.castEnd)>65 then self.castEnd=finish end
            self.castDuration=math.max(base-600,total)
            self.castNative=true
        elseif self.castNative and remaining<=0 and elapsed>200 then self:ClearCast(); return end
        if now>=self.castEnd or elapsed>15000 then self:ClearCast() end
        return
    end
    if self.castEnd and now>=self.castEnd then self:ClearCast(); return end
    if elapsed>15000 then self:ClearCast(); return end
    local rem,dur,global=GetSlotCooldownInfo(self.lastCastSlot,self.lastCastCategory)
    if mode=="channel" or mode=="hardcast" then
        -- A 1s global cooldown is not the channel duration. A longer,
        -- plausible native lock can refine the base time (e.g. Crux).
        local base=self.castBase
        local native=rem and dur and rem>0 and dur>1500 and base>=1500 and dur>=base-500 and dur<=base*1.5+500 and (self.castNative or rem>=dur-elapsed-250)
        if native then
            local finish=now+rem
            if not self.castNative or math.abs(finish-self.castEnd)>65 then self.castEnd=finish end
            self.castDuration=dur; self.castNative=true
        elseif self.castNative and elapsed>200 then self:ClearCast(); return end
        -- Block cancellation is recovered even if the slot reports only
        -- the global cooldown. Do not cancel just because block was held
        -- before the cast (some skills can be used while blocking).
        local blocked=IsBlockActive and IsBlockActive() or false
        if blocked and not self.castBlocked and elapsed>100 then self:ClearCast(); return end
        self.castBlocked=blocked
        return
    end
    if rem and dur and rem>0 and dur>0 and (global or dur<=1500) then
        local finish=now+rem
        -- Ignore minor sample jitter; extrapolate by the real frame clock.
        if not self.castEnd or math.abs(finish-self.castEnd)>65 then self.castEnd=finish end
        self.castDuration=dur
    elseif elapsed>200 then self:ClearCast() end
end
function A:ClearCast()
    if self.castExhaustingSlot and self.castExhaustingSlot.abilityKey==self.castExhaustingKey then
        self.castExhaustingSlot.exhaustingSuppressedKey=self.castExhaustingKey
    end
    self.castExhaustingSlot=nil; self.castExhaustingKey=nil
    self.lastCastSlot=nil; self.lastCastCategory=nil; self.lastCastTime=nil
    self.castEnd=nil; self.castDuration=nil; self.castBase=nil; self.castMode=nil
    self.castNative=nil; self.castToggleSlot=nil; self.castToggleSeen=nil; self.castBlocked=nil
    self.castFillWidth=nil; self.castTimeStep=nil
end
function A:Render(now)
    -- One coalesced slot refresh per frame (see SlotRefreshEvent).
    if self.slotRefreshPending and not self.preview then self:RefreshSlots(true) end
    -- Reassert hidden alpha if a native fade animation has changed it.
    for c in pairs(self.nativeAlpha) do if c:GetAlpha()~=0 then c:SetAlpha(0) end end
    for s in pairs(self.animated) do renderFlash(s,now) end
    local sets=self.setCooldowns
    if sets and (sets.pillCount or 0)>0 then sets:RenderPills(now) end
    for slot,t in pairs(self.iconTransitions) do
        local p=clamp((now-t.at)/135)
        local eased=p*p*(3-2*p)
        slot.desatNow=t.d+(slot.desatTarget-t.d)*eased; slot.alphaNow=t.a+(slot.alphaTarget-t.a)*eased
        slot.icon:SetDesaturation(slot.desatNow); slot.icon:SetAlpha(slot.alphaNow)
        if p>=1 then self.iconTransitions[slot]=nil end
    end
    self:RenderSynergy(now)
    local procAlpha
    for slot in pairs(self.procSlots) do
        if not self.loopSlots[slot] then
            -- Every visible proc uses the same phase on this frame.
            if not procAlpha then procAlpha=self.settings.procPulse and (.70+.30*math.sin(now/170)) or 1 end
            local alpha=procAlpha
            if slot.procAlpha==nil or math.abs(slot.procAlpha-alpha)>=1/255 or alpha==1 and slot.procAlpha~=1 then
                slot.proc:SetAlpha(alpha); slot.procAlpha=alpha
            end
        end
    end
    if next(self.togglePulses) then
        -- All active toggles share one gentle pulse. Keep a visible edge
        -- between peaks; never create textures or restart flash timelines.
        local pulse=.65+.35*math.cos(now*2*math.pi/math.max(250,self.settings.togglePulsePeriod))
        for control,strength in pairs(self.togglePulses) do
            local alpha=strength*pulse
            if not control.vabToggleAlpha or math.abs(control.vabToggleAlpha-alpha)>=1/255 then
                control:SetAlpha(alpha); control.vabToggleAlpha=alpha
            end
        end
    end
    -- At most two existing textures rotate; quantize to 30 Hz to avoid
    -- redundant UI writes at high frame rates. No state/API polling here.
    if self.ultimate.lightningRotating or self.secondary.lightningRotating then
        local rotationStep=math.floor(now/33)
        if self.ultimate.lightningRotating and self.ultimate.lightningStep~=rotationStep then
            local m=self.ultimate
            if m.activeRing.SetTextureRotation then m.activeRing:SetTextureRotation((now%1400)*2*math.pi/1400) end
            m.lightningStep=rotationStep
        end
        if self.secondary.lightningRotating and self.secondary.lightningStep~=rotationStep then
            local m=self.secondary
            if m.activeRing.SetTextureRotation then m.activeRing:SetTextureRotation((now%1400)*2*math.pi/1400) end
            m.lightningStep=rotationStep
        end
    end
    for slot,start in pairs(self.pressAnims) do renderPress(slot,start,now) end
    for slot,start in pairs(self.loopSlots) do
        local period=self.settings.loopPeriod
        local frame=math.floor((math.max(0,now-start)%period)*32/period)
        if slot.loopFrame~=frame then
            local col,row=frame%8,math.floor(frame/8)
            slot.goldLoop:SetTextureCoords(col/8,(col+1)/8,row/4,(row+1)/4)
            slot.loopFrame=frame
            if slot.goldBase then
                -- Gentle breathing in step with the loop, sampled on each
                -- of its 32 sprite frames rather than on every game frame.
                local a=math.floor((.78+.22*math.cos((now-start)*2*math.pi/math.max(250,period)))*40+.5)/40
                if slot.goldBaseAlpha~=a then slot.goldBase:SetAlpha(a); slot.goldBase2:SetAlpha(a*.8); slot.goldBaseAlpha=a end
            end
        end
    end
    if self.widgetDrag then self:RenderWidgetDrag() end
    if self.editing then self:RenderEdit() end
    if self.preview then return end
    -- No game-state API queries in this rendering loop.
    -- A fill drains at a constant rate, so after each write the next frame
    -- that can move it by a quarter pixel is known: frames before that are
    -- skipped with three comparisons. A refreshed effect or a press-sink
    -- change differs from the stored key and is recomputed at once.
    for s in pairs(self.fillSlots) do
        local finish,duration=s.effectEnd,s.effectDuration
        if finish and duration and duration>0 and not (s.lastHeight and s.fillEnd==finish and
            s.fillDuration==duration and s.fillInner==s.pressInner and now<s.fillNextAt) then
            local inner=s.pressInner or INNER
            local height=inner*clamp(math.max(0,finish-now)/duration)
            if not s.lastHeight or math.abs(s.lastHeight-height)>=.25 then
                s.fill:SetHeight(math.max(.1,height)); s.lastHeight=height
                s.fillEnd,s.fillDuration,s.fillInner,s.fillNextAt=finish,duration,s.pressInner,now+.25*duration/inner
            end
        end
    end
    local rem=self.castEnd and math.max(0,self.castEnd-now) or 0
    local mode=self.castMode
    local indefinite=mode=="indefinite" and self.castToggleSeen
    local showCast=self.settings.showGCD and ((indefinite and self.settings.castShowChannels) or (rem>0 and self.castDuration and self.castDuration>0 and ((mode=="channel" and self.settings.castShowChannels) or (mode=="hardcast" and self.settings.castShowHardcasts) or (mode=="gcd" and self.settings.castShowGCD)))) or false
    if self.castShown~=showCast then self.cast:SetHidden(not showCast); self.castShown=showCast end
    if showCast then
        local tint=(mode=="channel" or indefinite) and self.settings.channelColor or self.settings.castColor
        if self.castTint~=tint then paint(self.castFill,tint); self.castTint=tint end
        -- A channel is already doing work and drains; a cast/GCD fills
        -- until ready, making the two states visually distinguishable.
        local fraction=indefinite and 1 or clamp(mode=="channel" and rem/self.castDuration or 1-rem/self.castDuration)
        local hidden=fraction<=0
        if self.castFill:IsHidden()~=hidden then self.castFill:SetHidden(hidden) end
        local width=math.max(.1,CAST_TRACK*fraction)
        if not self.castFillWidth or math.abs(self.castFillWidth-width)>=.25 then self.castFill:SetWidth(width); self.castFillWidth=width end
        local shownTime=indefinite and math.max(0,now-self.lastCastTime) or rem
        local step=math.floor(shownTime/100+.5)
        if self.castTimeStep~=step then
            self.castTimeStep=step
            local display=string.format("%.1f",seconds(shownTime))
            setText(self.castTime,display)
            local slot=self.castExhaustingSlot
            if slot and slot.abilityKey==self.castExhaustingKey then setText(slot.timer,display) end
        end
    else self.castFillWidth=nil; self.castTimeStep=nil
    end
    if self.settings.showQuickslot then
        local qr=self.quickEnd and math.max(0,self.quickEnd-now) or 0
        if qr==0 and self.quickRenderIdle then return end
        self.quickRenderIdle=qr==0
        local qs=seconds(qr)
        local step=qr<=0 and 0 or qs<=self.settings.decimalSeconds and -math.floor(qr/100+.5)-1 or wholeSeconds(qs)
        if self.quickTimeStep~=step then self.quickTimeStep=step; setText(self.quick.value,timeText(qs)) end
        setTint(self.quick.value,seconds(qr))
        local qc=self.settings.quickColor
        arc(self.quick,qr>0 and self.quickDuration and 1-qr/self.quickDuration or 1,qc[1],qc[2],qc[3],qc[4])
        meterAura(self.quick,qr<=0,qc[1],qc[2],qc[3],.9)
    end
end
function A:Build()
    self.root=WM:CreateTopLevelWindow(ADDON .. "HUD")
    -- Extend right for the cost labels without moving the skill grid.
    self.root:SetDimensions(610,245)
    self.root:SetAnchor(BOTTOM,GuiRoot,BOTTOM,self.settings.x+30,self.settings.y)
    self.root:SetScale(self.settings.scale)
    self.root:SetMouseEnabled(false)
    self.root:SetMovable(false)
    self.root:SetDrawTier(DT_HIGH)
    for r=1,2 do
        self.slots[r]={}
        local row=r
        for i=1,5 do
            self.slots[r][i]=makeSlot(self.root,111+(i-1)*PITCH,36+(r-1)*(SIZE+GAP))
            self:BindSkillTooltip(self.slots[r][i].container,i+2,function() return self.categories and self.categories[row] end)
        end
        self.slots[r][6]={expiryActive={}} -- invisible ultimate tracking state, one per hotbar
    end
    self.skillKeys={}
    for i=1,5 do local l=text(self.root,14,SIZE,20,111+(i-1)*PITCH,164); l:SetText(tostring(i)); self.hotkeys[#self.hotkeys+1]=l; self.skillKeys[i]=l end
    self.passiveTimer=text(self.root,14,400,20,75,14,15)
    color(self.passiveTimer,1,.82,.35)
    self.arrow=texture(self.root,PATH .. "arrow.dds",14,20,94,56,5)
    self.quick=makeMeter(self.root,16,66,80,"Q")
    self.ultGroup=panel(self.root,150,130,456,65)
    self.ultimate=makeMeter(self.ultGroup,0,0,82,"R",true)
    -- Keep contrast localized to the number, without dimming the whole icon.
    local value=self.ultimate.value
    value:SetDrawTier(DT_HIGH); value:SetDrawLevel(30); value.vabLevel=30
    self.ultimate.valueBacking=texture(self.ultimate.container,PATH.."ulttextback.dds",40,24,0,0,28)
    self.ultimate.valueBacking:SetDrawTier(DT_HIGH)
    self.ultimate.valueBacking:ClearAnchors()
    self.ultimate.valueBacking:SetAnchor(CENTER,self.ultimate.container,CENTER,0,0)
    self.secondary=makeMeter(self.ultGroup,54,54,42,"",true)
    self:BindSkillTooltip(self.ultimate.container,8,function() return self.active end)
    self:BindSkillTooltip(self.secondary.container,8,function() return self.otherCategory end)
    self.ultimate.duration=text(self.ultimate.container,19,82,23,0,-18+self.settings.ultDurationOffset,15)
    self.secondary.duration=text(self.secondary.container,13,46,18,-2,-12+self.settings.ultDurationOffset,15)
    self.ultimate.target=text(self.ultimate.container,14,23,18,6,4,18)
    self.secondary.target=text(self.secondary.container,11,16,15,0,0,18)
    -- The small back-bar ultimate is a foreground inset, not interleaved
    -- with the large meter's icon, frame and value controls.
    local function lift(c)
        if not c then return end
        if c.SetDrawTier then c:SetDrawTier(DT_HIGH) end
        if c.SetDrawLevel then c:SetDrawLevel((c.GetDrawLevel and c:GetDrawLevel() or 0)+40) end
    end
    for _,c in ipairs({self.secondary.base,self.secondary.aura,self.secondary.arc,self.secondary.activeRing,
        self.secondary.glow,self.secondary.wave,self.secondary.burst,self.secondary.value,self.secondary.sub,
        self.secondary.key,self.secondary.duration,self.secondary.target}) do lift(c) end
    for _,c in ipairs(self.secondary.iconSlices) do lift(c) end
    self.ultimate.duration:SetHidden(true); self.secondary.duration:SetHidden(true)
    self.primaryCost=text(self.ultGroup,20,54,24,83,26,15)
    self.primaryCost:SetHorizontalAlignment(TEXT_ALIGN_LEFT); self.primaryCost.vabHA=TEXT_ALIGN_LEFT
    self.secondaryCost=text(self.ultGroup,15,48,22,99,64,15)
    self.secondaryCost:SetHorizontalAlignment(TEXT_ALIGN_LEFT); self.secondaryCost.vabHA=TEXT_ALIGN_LEFT
    self.secondary.value:SetHidden(true); self.secondary.sub:SetHidden(true)
    self.cast=panel(self.root,CAST_WIDTH,CAST_HEIGHT,111,0)
    -- Solid rectangular geometry avoids stretched rounded texture corners.
    texture(self.cast,PATH .. "castbase.dds",CAST_WIDTH,CAST_HEIGHT,0,0,0)
    texture(self.cast,PATH .. "casttrack.dds",CAST_TRACK,CAST_HEIGHT-4,CAST_LEFT,2,1)
    self.castIcon=texture(self.cast,nil,27,27,2,2,3)
    self.castFill=texture(self.cast,PATH .. "goldfill.dds",1,CAST_HEIGHT-4,CAST_LEFT,2,2)
    self.castName=text(self.cast,15,226,CAST_HEIGHT,37,1,15)
    self.castName:SetHorizontalAlignment(TEXT_ALIGN_LEFT); self.castName.vabHA=TEXT_ALIGN_LEFT
    self.castTime=text(self.cast,15,49,CAST_HEIGHT,270,1,15)
    self.castTime:SetHorizontalAlignment(TEXT_ALIGN_RIGHT or TEXT_ALIGN_CENTER); self.castTime.vabHA=TEXT_ALIGN_RIGHT or TEXT_ALIGN_CENTER
    self.cast:SetHidden(true)
    local sy={}
    sy.container=panel(self.root,200,88,175,178)
    sy.name=text(sy.container,15,200,20,0,0)
    sy.visual=panel(sy.container,53,53,73,17)
    sy.visual:ClearAnchors(); sy.visual:SetAnchor(CENTER,sy.container,TOPLEFT,100,43.5)
    texture(sy.visual,PATH.."square.dds",53,53,0,0,0)
    sy.icon=texture(sy.visual,nil,45,45,4,4,1)
    sy.frame=texture(sy.visual,PATH .. "frame.dds",53,53,0,0,3)
    glowControls(sy,sy.visual,26.5,26.5,79,false)
    sy.key=text(sy.container,14,200,18,0,69)
    sy.key:SetText(self.settings.synergyKey)
    sy.container:SetAlpha(0)
    sy.container:SetHidden(true)
    self.synergy=sy
end
function A:PositionArrow()
    local s=self.settings
    local w=5*s.skillSize+4*s.gapX
    local left=111+(328-w)/2+s.gridX
    reposition(self.arrow,self.root,left-17,36+s.gridY+(self.activeRow-1)*(s.skillSize+s.gapY)+(s.skillSize-20)/2)
    self.arrow:SetHidden(not s.showArrow)
end
function A:PositionElements()
    local s=self.settings
    local width=5*s.skillSize+4*s.gapX
    local left=111+(328-width)/2+s.gridX
    local top=36+s.gridY
    local height=2*s.skillSize+s.gapY
    self.root:ClearAnchors(); self.root:SetAnchor(BOTTOM,GuiRoot,BOTTOM,s.x+30,s.y)
    for row=1,2 do for i=1,5 do
        reposition(self.slots[row][i].container,self.root,left+(i-1)*(s.skillSize+s.gapX),top+(row-1)*(s.skillSize+s.gapY))
    end end
    for i,key in ipairs(self.skillKeys) do reposition(key,self.root,left+(i-1)*(s.skillSize+s.gapX),top+height) end
    self:PositionArrow()
    reposition(self.quick.container,self.root,left-95+s.quickX,top+(height-80)/2+s.quickY)
    reposition(self.ultGroup,self.root,left+width+17+s.ultX,top+(height-82)/2+s.ultY)
    reposition(self.cast,self.root,left+width/2-CAST_WIDTH/2+s.castX,top-55+s.castY)
    reposition(self.synergy.container,self.root,left+width/2-100+s.synergyX,top+height+12+s.synergyY)
    if self.PositionAttributes then self:PositionAttributes() end
end
function A:ApplyLayout()
    local s=self.settings
    local width=5*s.skillSize+4*s.gapX
    local left=111+(328-width)/2+s.gridX
    local top=36+s.gridY
    local height=2*s.skillSize+s.gapY
    local resolved=self:ResolveFont(s.fontFace)
    -- Test the selected face on one real HUD label before applying it to
    -- the rest. Missing optional fonts never become a required dependency.
    local firstTimer=self.slots[1][1].timer
    local loaded=self:ApplyNativeFont(firstTimer,resolved,s.timerSize,s.fontStyle)
    if not loaded then
        resolved=FONTS[DEFAULT_FONT]
        self.fontStatus="Selected: "..tostring(s.fontFace).." | Using Univers 67 (font unavailable). Install the .slug and reselect the font."
    else
        self.fontStatus="Active font: "..tostring(s.fontFace)
        if resolved:lower():sub(-5)==".slug" and not resolved:lower():find("^esoui/") then
            self.fontStatus=self.fontStatus.." | Optional .slug: verify in Preview; ESO may silently substitute a missing face."
        end
    end
    firstTimer.timerTint=nil
    self.effectiveFont=resolved
    local function font(label,size)
        self:ApplyNativeFont(label,resolved,size,s.fontStyle)
        label.timerTint=nil
    end
    for row=1,2 do for i=1,5 do
        local slot=self.slots[row][i]
        slot.container:SetScale(s.skillSize/SIZE)
        reposition(slot.container,self.root,left+(i-1)*(s.skillSize+s.gapX),top+(row-1)*(s.skillSize+s.gapY))
        if slot.timer~=firstTimer then font(slot.timer,s.timerSize) end
        self:ApplyNativeFont(slot.stack,resolved,s.stackSize,s.fontStyle,true)
        self:PrepareRecipientBadge(slot)
        font(slot.estimate,s.extraSize)
        slot.stackReady=nil; paint(slot.stack,s.stackColor); paint(slot.fill,s.fillColor)
        paint(slot.target,s.targetColor); paint(slot.proc,s.procColor)
        paint(slot.toggleGlow,s.togglePulseColor)
        slot.toggleGlow:SetAlpha(s.toggleGlowStrength); slot.toggleGlow.vabToggleAlpha=s.toggleGlowStrength
        paint(slot.glow,s.glowColor); paint(slot.wave,s.glowColor); paint(slot.burst,s.glowColor)
        slot.extraTimerWidths=slot.extraTimerWidths or {}
        slot.extraTimerHeights=slot.extraTimerHeights or {}
        for j=2,3 do
            local extraSize=boundedSize(j==2 and s.extraLeftSize or s.extraRightSize,s.extraSize or 16,10,22)
            local extraW,extraH=30,math.max(20,extraSize+4)
            if slot.extraTimerWidths[j]~=extraW or slot.extraTimerHeights[j]~=extraH then
                slot.extraTimerWidths[j],slot.extraTimerHeights[j]=extraW,extraH
                slot.extraTimers[j]:SetDimensions(extraW,extraH)
            end
            positionExtraTimer(slot,j,slot.paActive or (j==2 and slot.recipientCountVisible))
            font(slot.extraTimers[j],extraSize)
            slot.extraTimers[j].extraFitText=nil
        end
        if slot.auxCount then sizeAuxCount(slot,s.cornerBadgeSize or 16); self:ApplyNativeFont(slot.auxCount,resolved,s.cornerBadgeSize or 16,s.fontStyle,true) end
        if slot.landslideLabel then self:ApplyNativeFont(slot.landslideLabel,resolved,s.cornerBadgeSize or 16,s.fontStyle,true) end
        if slot.passiveBadges then for _,badge in pairs(slot.passiveBadges) do self:ApplyNativeFont(badge.label,resolved,s.cornerBadgeSize or 16,s.fontStyle,true) end end
    end end
    for i,key in ipairs(self.skillKeys) do
        key:SetWidth(s.skillSize)
        reposition(key,self.root,left+(i-1)*(s.skillSize+s.gapX),top+height)
        font(key,s.keySize)
    end
    local passiveWidth=math.max(400,width)
    self.passiveTimer:SetWidth(passiveWidth)
    reposition(self.passiveTimer,self.root,left+(width-passiveWidth)/2,top-22)
    font(self.passiveTimer,s.extraSize)
    self:PositionArrow()
    self.quick.container:SetScale(s.quickScale)
    reposition(self.quick.container,self.root,left-95+s.quickX,top+(height-80)/2+s.quickY)
    self.ultGroup:SetScale(s.ultScale)
    reposition(self.ultGroup,self.root,left+width+17+s.ultX,top+(height-82)/2+s.ultY)
    self:ApplyNativeFont(self.ultimate.value,resolved,s.ultValueSize,s.fontStyle,"strong")
    self.ultimate.valueBacking:SetDimensions(math.min(70,s.ultValueSize*2.05),math.min(56,s.ultValueSize*1.38))
    font(self.ultimate.duration,s.ultDurationSize)
    font(self.secondary.duration,math.max(9,s.ultDurationSize-6))
    font(self.ultimate.target,s.targetSize); font(self.secondary.target,math.max(9,s.targetSize-4))
    paint(self.ultimate.target,s.targetColor); paint(self.secondary.target,s.targetColor)
    reposition(self.ultimate.duration,self.ultimate.container,0,-18+s.ultDurationOffset)
    reposition(self.secondary.duration,self.secondary.container,-2,-12+s.ultDurationOffset)
    font(self.primaryCost,s.ultCostSize); font(self.secondaryCost,math.max(10,s.ultCostSize-5))
    self.primaryCost.ready=nil; self.secondaryCost.ready=nil
    labelHidden(self.primaryCost,not s.showUltCost)
    self.secondary.container:SetHidden(not s.showBackUlt or not self.otherCategory)
    labelHidden(self.secondaryCost,not s.showBackUlt or not s.showUltCost or not self.otherCategory)
    font(self.quick.value,s.quickTimerSize)
    local countSize=boundedSize(s.quickCountSize,12,8,24)
    font(self.quick.sub,countSize)
    local countPosition=s.quickCountPosition or "Bottom"
    local countHeight=math.max(16,countSize+4)
    local countWidth=44
    local qx,qy=(80-countWidth)/2,80*.73
    if countPosition=="Top" then qy=-2
    elseif countPosition=="Left" then qx,qy=-countWidth+9,(80-countHeight)/2
    elseif countPosition=="Top left" then qx,qy=-4,-2
    elseif countPosition=="Top right" then qx,qy=80-countWidth+4,-2 end
    self.quick.sub:SetDimensions(countWidth,countHeight); reposition(self.quick.sub,self.quick.container,qx,qy)
    font(self.quick.key,s.keySize); font(self.ultimate.key,s.keySize)
    for _,m in ipairs({self.quick,self.ultimate,self.secondary}) do
        paint(m.glow,s.glowColor); paint(m.wave,s.glowColor); paint(m.burst,s.glowColor)
    end
    self.cast:SetScale(s.castScale)
    reposition(self.cast,self.root,left+width/2-CAST_WIDTH/2+s.castX,top-55+s.castY)
    -- Keep the global font choice, but never embolden the cast foreground.
    -- At small sizes extra white copies crowd the counters and black outline.
    local castStyle=s.fontStyle=="thick-outline" and "outline" or s.fontStyle
    local compactOutline=s.fontStyle=="thick-outline"
    self:ApplyNativeFont(self.castName,resolved,s.castFontSize,castStyle,compactOutline)
    self:ApplyNativeFont(self.castTime,resolved,s.castTimeSize,castStyle,compactOutline)
    color(self.castName,1,1,1,1); color(self.castTime,1,1,1,1)
    paint(self.castFill,s.castColor); self.castTint=nil
    self.synergy.container:SetScale(s.synergyScale)
    paint(self.synergy.glow,s.glowColor); paint(self.synergy.wave,s.glowColor); paint(self.synergy.burst,s.glowColor)
    reposition(self.synergy.container,self.root,left+width/2-100+s.synergyX,top+height+12+s.synergyY)
    font(self.synergy.name,s.synergyTextSize); font(self.synergy.key,s.synergyKeySize)
    labelHidden(self.synergy.name,not s.synergyName); labelHidden(self.synergy.key,not s.synergyShowKey)
    setText(self.synergy.key,s.synergyKey)
    if self.lastSynergy or self.preview then
        self.synergy.container:SetAlpha(s.synergyOpacity); self.synergy.visual:SetScale(1); self.synergy.visualScale=1; self.synergy.transition=nil
    end
end
function A:ResetAppearance()
    for key in pairs(APPEARANCE) do self.settings[key]=self:DefaultSetting(key) end
    self:ApplySettings()
end
function A:ReplayVisualPreview()
    if not self.preview then self:Command("preview") end
    flash(self.slots[1][2]); flash(self.slots[2][4],true)
    flash(self.ultimate); self:FlashSynergy()
end
function A:UpdatePreview()
    self.quickTimeStep=nil; self.quickRenderIdle=nil; self.castTimeStep=nil; self.castFillWidth=nil
    for r=1,2 do for i=1,5 do
        local slot=self.slots[r][i]
        local toggleSample=r==2 and i==5
        local sample=toggleSample and 0 or (i==2 and 2.5 or i==3 and .8 or i*3+r)
        self:SetToggle(slot,toggleSample)
        slot.container:SetHidden(false); slot.fill:SetHidden(toggleSample or not self.settings.showFill)
        slot.fill:SetHeight(INNER*(.25+i*.12)); paint(slot.fill,self.settings.fillColor)
        setText(slot.timer,timeText(sample)); setTint(slot.timer,sample)
        slot.isCharge=false; setStack(slot,i==2 and 3 or 0)
        self:AuxiliaryCount(slot,"")
        self:ShowPA(slot,0,0,0)
        if slot.passiveBadges then self:ShowPassiveBadges(slot,0,0,0,0,nil) end
        self:ShowTargetCount(slot,self.settings.showTargets and i==1 and "4" or "")
        self:SetProc(slot,self.settings.procHighlight and i==5 and r==1)
        self:SetGoldLoop(slot,self.settings.animations and (r==1 or self.settings.loopInactive) and not toggleSample and
            ((self.settings.expiryLoop and sample>0 and sample<=self.settings.loopSeconds) or
             (self.settings.stackLoop and i==2 and 3>=self.settings.loopStacks)))
        for j=2,3 do
            local label=slot.extraTimers[j]
            labelHidden(label,i~=4); label.vabVisible=i==4
            if i==4 then
                setText(label,j==2 and "5" or "10")
                local c=j==2 and self.settings.secondColor or self.settings.thirdColor
                setTint(label,5,c[1],c[2],c[3])
            end
        end
    end end
    setText(self.ultimate.value,"175")
    self.secondary.container:SetHidden(not self.settings.showBackUlt)
    ultimateRing(self.ultimate,false,175/125,true)
    ultimateRing(self.secondary,false,175/100,true,"overload")
    ultimateIcon(self.ultimate,true); ultimateIcon(self.secondary,true)
    setCost(self.primaryCost,125,175); setCost(self.secondaryCost,100,175)
    setText(self.ultimate.duration,"8"); setTint(self.ultimate.duration,8)
    setText(self.secondary.duration,"")
    setText(self.ultimate.target,""); setText(self.secondary.target,"")
    setText(self.passiveTimer,"")
    labelHidden(self.ultimate.duration,not self.settings.showUltDuration)
    labelHidden(self.secondary.duration,true)
    self.secondary.container:SetHidden(not self.settings.showBackUlt)
    labelHidden(self.secondaryCost,not self.settings.showUltCost or not self.settings.showBackUlt)
    local q=self.settings.quickColor
    setText(self.quick.value,"24"); setTint(self.quick.value,24); arc(self.quick,.5,q[1],q[2],q[3],q[4])
    meterAura(self.quick,true,q[1],q[2],q[3],.9)
    self.cast:SetHidden(not self.settings.showGCD)
    self.castFill:SetHidden(false); self.castFill:SetWidth(CAST_TRACK*.7)
    setText(self.castName,"Echoing Vigor"); setText(self.castTime,"0.3")
    self.synergy.container:SetHidden(not self.settings.showSynergy); setText(self.synergy.name,"Conduit")
    local icon=GetSlotTexture(3,GetActiveHotbarCategory())
    if icon and icon~="" then self.synergy.icon:SetTexture(icon); self.castIcon:SetTexture(icon) end
end
function A:ApplySettings()
    self:NormalizeFonts()
    self:NormalizeAttributeLayout()
    self.quickRenderIdle=nil; self.quickTimeStep=nil; self.castTimeStep=nil; self.castFillWidth=nil
    self.paLayoutGeneration=(self.paLayoutGeneration or 0)+1
    if self.tracker then self.tracker.syncDirty=true end
    self.root:SetScale(self.settings.scale)
    self.root:ClearAnchors()
    self.root:SetAnchor(BOTTOM,GuiRoot,BOTTOM,self.settings.x+30,self.settings.y)
    self:ApplyLayout()
    for _,label in ipairs(self.hotkeys) do labelHidden(label,not self.settings.showHotkeys) end
    self.quick.container:SetHidden(not self.settings.showQuickslot)
    for slot in pairs(self.animated) do
        if not self.settings.animations or (slot.abilityKey and not self:SkillOption(slot,slot.flashExpiry and "expiryGlow" or "pressFlash")) then clearFlash(slot) end
    end
    if not self.settings.synergyPressFlash or not self.settings.animations then clearFlash(self.synergy); self.synergy.offer=nil; self:WatchSynergy(nil) end
    if not self.settings.enabled then self.preview=false end
    if self.preview then self:UpdatePreview() end
    restoreNative()
    self:RefreshSlots(); self:RefreshSynergy(); self:ApplyVisibility()
    if self.setCooldowns then self.setCooldowns:ApplyConfig() end
    if self.effectHUD then self.effectHUD:ApplyConfig() end
    self:SyncNativeTimers()
    self:Tick()
    if self.paEditor and not self.paEditor:IsHidden() then self:UpdatePAEditor() end
end
local function printHelp()
    d("Zera UI: /zera (or /zeraui) on | off | replace | preview | scale 0.9 | y -110 | animations | pa | track | ids | channels | attributes | passives | swapdebug | usabledebug | nwdebug | bannerdebug")
end
local function trackHelp()
    d("Zera UI: /zera track  - open custom tracking menu")
    d("/zera track front 2 martial  |  /zera track back 4 status")
    d("/zera track front 2 217353 5 auto  |  /zera track back 4 217358 10 cast")
    d("/zera track front 2 217353 0 effect  |  /zera untrack front 2  |  /zera ids")
end
local function barCategory(bar)
    if bar=="front" or bar=="f" then return PRIMARY end
    if bar=="back" or bar=="b" then return BACKUP end
    if bar=="active" or bar=="a" then return GetActiveHotbarCategory() end
end
function A:SaveTrackSlot(category,number,effect,duration,mode,index)
    local key,id=Tracker.IdentifySlot(number+2,category)
    if number>5 then return false,"Ultimates keep their built-in tracking." end
    local row=self.categories and (self.categories[1]==category and 1 or self.categories[2]==category and 2) or nil
    local state=row and self.slots[row][number]
    if state and state.abilityKey==key then
        local lock=self:TrackingLock(state)
        if lock then return false,"This skill is locked by another feature." end
        if (index or 1)==1 and self:MiddleBlocked(state) then return false,"The middle timer can't be used for this skill." end
    end
    local ok,result=self.tracker:SetRule(key,effect,duration,mode,index)
    if not ok then return false,result end
    self:RefreshSlots()
    -- Never report success for a rule another feature removed at once.
    if not self.tracker.rules[key] then return false,"This skill is locked by another feature." end
    return true,string.format("%s (%d) -> effect %d, %gs, %s",GetSlotName(number+2,category) or "Skill",id,result.effect,result.duration,result.mode)
end
function A:ClearTrackSlot(category,number,index)
    local key,id=Tracker.IdentifySlot(number+2,category)
    if not key then return false,"No skill in that slot." end
    self.tracker:ClearRule(key,index)
    self:RefreshSlots()
    return true,index and "Effect entry removed (remaining effects shift up)." or "Default tracking restored: "..tostring(GetSlotName(number+2,category) or id)
end
-- The tracking window lives in Studio.lua. Older entry points open it.
function A:OpenTrackMenu() self:OpenStudio() end
function A:CloseTrackMenu() if self.CloseStudio then self:CloseStudio() end end
function A:TrackCommand(cmd,arg)
    if cmd=="track" and arg=="" then
        if self.menuFailed then trackHelp(); return end
        local ok,err=pcall(function() self:OpenTrackMenu() end)
        if not ok then
            self.menuFailed=true
            if self.trackMenu then self.trackMenu:SetHidden(true) end
            d("Zera UI tracking menu: "..tostring(err)); trackHelp()
        end
        return
    end
    if cmd=="ids" then
        for _,category in ipairs({PRIMARY,BACKUP}) do
            for i=1,5 do
                local key,id=Tracker.IdentifySlot(i+2,category)
                local rule=self.tracker:RuleFor(key,id)
                if key then d(string.format("%s %d: %s | %d%s",category==PRIMARY and "front" or "back",i,GetSlotName(i+2,category) or "Skill",id,rule and (" -> "..rule.effect.." ("..rule.mode..")") or "")) end
            end
        end
        return
    end
    local bar,slot,rest=arg:match("^(%S+)%s+(%d+)%s*(.-)%s*$")
    local category,n=barCategory(bar),tonumber(slot)
    if not category or not n or n<1 or n>5 then trackHelp(); return end
    if cmd=="untrack" then local ok,msg=self:ClearTrackSlot(category,n); d(msg); return end
    local preset=Tracker.presets[rest]
    local effect,duration,mode
    if preset then effect,duration,mode=preset.effect,preset.duration,preset.mode
    else effect,duration,mode=rest:match("^(%d+)%s+(%S+)%s*(%S*)$"); if mode=="" then mode="auto" end end
    local ok,message=self:SaveTrackSlot(category,n,effect,duration,mode)
    d(message)
end
-- /zera fonttest: measure every metal badge and small timer with each
-- offered font across its size slider, using the game's own glyph widths.
-- Only a hidden probe label is touched; settings and the HUD stay as they are.
function A:FontAudit()
    local probe=self.fontProbe
    if not probe then probe=text(self.root,16,200,40,0,0,1); probe:SetHidden(true); self.fontProbe=probe end
    local style=self.settings.fontStyle
    local function range(lo,hi,step) local t={} for v=lo,hi,step do t[#t+1]=v end if t[#t]~=hi then t[#t+1]=hi end return t end
    -- Metal badges: shrink, then widen (same call as the HUD).
    local badges={}
    for _,v in ipairs(range(10,28,3)) do for _,value in ipairs({"9","10","99"}) do
        local w=stackCounterSize(v,value); badges[#badges+1]={"Stack",v,value,v,w,60} end end
    for _,v in ipairs(range(10,24,2)) do
        local size,w=passiveBadgeSize(v,"vampire"); badges[#badges+1]={"Vampire",v,"30",size,w,40}
        size,w=passiveBadgeSize(v,"arcanist")
        for _,value in ipairs({"A30","F30"}) do badges[#badges+1]={"Arcanist",v,value,size,w,SIZE/2} end
        badges[#badges+1]={"Molten Whip L:",v,"10",v,(stackBadgeSize(v,"10")),36}
    end
    for _,v in ipairs(range(10,22,2)) do badges[#badges+1]={"Group count",v,"12",v,(recipientBadgeSize(v,true)),32} end
    for _,v in ipairs(range(9,40,4)) do
        for _,value in ipairs({"15","12","12/12"}) do
            local cfg={paTestX=8,paTestY=8,paTestSize=v}
            local _,_,size,w=paGeometry(cfg,"Test",value)
            badges[#badges+1]={"PA",v,value,size,w,math.max(w,44)}
        end
    end
    -- Plain labels in a fixed box: shrink only.
    local boxes={}
    for _,v in ipairs(range(10,22,2)) do for _,value in ipairs({"~12.3","59"}) do boxes[#boxes+1]={"Skill corner timer",v,value,28,8} end end
    for _,v in ipairs(range(12,48,6)) do for _,value in ipairs({"59","1.5","59m"}) do boxes[#boxes+1]={"Buff/debuff timer",v,value,60,8} end end
    for _,v in ipairs(range(10,30,4)) do boxes[#boxes+1]={"Buff/debuff stack",v,"10",26,8} end
    d("Zera UI font test ("..style.."), every offered font:")
    for _,face in ipairs(self:FontChoices()) do
        local font=self:ResolveFont(face)
        if not self:ApplyNativeFont(probe,font,16,style,true) and face~=DEFAULT_FONT then
            d(string.format("  %s: not available in this client (falls back to Univers 67).",face))
        else
            local shrunk,widened,over,smallest={},0,{},nil
            for _,b in ipairs(badges) do
                probe.badgeFitValid=nil
                local size,w,ok=self:FitBadgeText(probe,font,style,true,b[3],b[4],b[5],b[6])
                if not ok then over[#over+1]=string.format("%s %dpx \"%s\"",b[1],b[2],b[3])
                else
                    if size<b[4] then
                        shrunk[#shrunk+1]=string.format("%s %d->%dpx",b[1],b[4],size)
                        if not smallest or size<smallest[2] then smallest={shrunk[#shrunk],size} end
                    end
                    if w>b[5] then widened=widened+1 end
                end
            end
            local pad=style:find("thick%-outline") and 4 or style:find("outline") and 2 or 0
            for _,b in ipairs(boxes) do
                local size=b[2]
                self:ApplyNativeFont(probe,font,size,style,true)
                local width=(probe.GetStringWidth and probe:GetStringWidth(b[3]) or 0)+pad
                while width>b[4] and size>b[5] do size=size-1; self:ApplyNativeFont(probe,font,size,style,true); width=probe:GetStringWidth(b[3])+pad end
                if width>b[4] then over[#over+1]=string.format("%s %dpx \"%s\"",b[1],b[2],b[3]) end
            end
            d(string.format("  %s: %d checks, %d too wide, %d badges shrunk, %d widened.",face,#badges+#boxes,#over,#shrunk,widened))
            for i=1,math.min(6,#over) do d("    too wide: "..over[i]) end
            if #over>6 then d("    ... "..(#over-6).." more") end
            if smallest then d("    smallest text: "..smallest[1]) end
        end
    end
    probe.badgeFitValid=nil
end
function A:Command(input)
    local cmd,arg=input:match("^(%S*)%s*(.-)%s*$")
    if cmd=="sets" then
        if arg=="gear" then self.setCooldowns:ReportGear(); return end
        if arg=="zen" then self.setCooldowns:ReportZen(); return end
        if arg=="probe" then self.setCooldowns:StartProbe(); return end
        if arg=="probe stop" then self.setCooldowns:StopProbe(); return end
        if arg=="on" or arg=="off" then self.settings.setCooldownEnabled=arg=="on"; self:ApplySettings()
        elseif arg=="preview" then
            if not self.settings.setCooldownEnabled then self.settings.setCooldownEnabled=true; self:ApplySettings() end
            self.setCooldowns:ToggleDemo()
        elseif arg=="refresh" then self.setCooldowns:Refresh(true) end
        self.setCooldowns:Report(); return
    end
    if cmd=="attributes" then d("Zera UI attribute bars: "..tostring(self.attrStatus or "Not initialized")); return end
    if cmd=="passives" then
        -- Which passive features this character can get (they lock their skill only then).
        self:ForgetPassives()
        for _,kind in ipairs({"landslide","nw","vampire","arcanist"}) do
            local has=self:CharacterHasPassive(kind)
            local id=LOCK_PASSIVES[kind][1]
            local name=GetAbilityName and plainName(GetAbilityName(id)) or ""
            d(string.format("Zera UI passive %s (%s): %s",kind,name~="" and name or tostring(id),
                has==true and "owned" or has==false and "not owned" or "skill data not ready"))
        end
        return
    end
    if cmd=="fonttest" then
        if arg=="bars" or arg=="bars stop" then
            if self.AttributeFontTest then self:AttributeFontTest(arg=="bars stop" and "stop" or "next") end
            return
        end
        self:FontAudit(); return
    end
    if cmd=="pa" then
        -- Chat's native focus-loss handler may exit UI mode as this command
        -- finishes. Open only after that handler has completed.
        if zo_callLater then zo_callLater(function() self:OpenPAEditor() end,50) else self:OpenPAEditor() end
        return
    end
    if cmd=="finder" or cmd=="tracking" then self:OpenStudio(); return end
    if cmd=="track" or cmd=="untrack" or cmd=="ids" then self:TrackCommand(cmd,arg); return end
    if cmd=="channels" then
        if not GetAbilityCastInfo then d("Zera UI: cast info API unavailable."); return end
        d("Zera UI: slotted cast/channel durations (game API, milliseconds converted to seconds)")
        for _,category in ipairs({PRIMARY,BACKUP}) do
            for slot=3,8 do
                local _,id=Tracker.IdentifySlot(slot,category)
                if id then
                    local channel,duration=GetAbilityCastInfo(id,nil,"player")
                    if channel==true or (type(duration)=="number" and duration>0) then
                        d(string.format("%s %s: %s | %s | %s",category==PRIMARY and "F" or "B",slot==8 and "Ult" or tostring(slot-2),GetSlotName(slot,category) or tostring(id),channel and "Channel" or "Cast",duration and string.format("%.2fs",duration/1000) or "indefinite/unknown"))
                    end
                end
            end
        end
        return
    end
    if cmd=="swapdebug" then
        self.swapDebug=not self.swapDebug; self.swapDebugLast=nil; self.swapDebugUntil=GetFrameTimeMilliseconds()+2000
        d("Zera UI swap debug: "..(self.swapDebug and "ON - swap bars; C/R/W/T = cost/requirement/weapon/target; D = dark; U/X/? = native usable/blocked/unknown" or "OFF")); return
    elseif cmd=="usabledebug" then
        self.usableDebug=not self.usableDebug; self.usableDebugLast=nil
        d("Zera UI availability debug: "..(self.usableDebug and "ON - ID/type/reason; active flags C/R/W/T/G (cost, requirement, weapon, target, range), U/X/? native usable/blocked/unknown." or "OFF")); return
    elseif cmd=="nwdebug" then
        self.tracker.nwDebug=not self.tracker.nwDebug
        d("Zera UI Nothing Wasted debug: "..(self.tracker.nwDebug and "ON - ability 263461 only; count="..tostring(self.tracker.nwCount).." source="..tostring(self.tracker.nwCountSource) or "OFF")); return
    elseif cmd=="bannerdebug" then
        for row=1,2 do
            local cat=self.categories[row]
            if cat then for i=1,5 do
                local s=self.slots[row][i]
                d(string.format("Zera UI %s%d %s raw=%s id=%s key=%s toggle=%s stack=%s suppressed=%s",row==1 and "F" or "B",i,tostring(GetSlotName(i+2,cat)),tostring(s.boundRaw),tostring(s.abilityId),tostring(s.abilityKey),tostring(s.toggleGroup),tostring(s.displayedStack),tostring(s.suppressStack)))
            end end
        end
        return
    elseif cmd=="on" then self.settings.enabled=true
    elseif cmd=="off" then self.settings.enabled=false; self.preview=false
    elseif cmd=="replace" then self.settings.replaceNative=not self.settings.replaceNative; restoreNative(); d("Replace native: "..tostring(self.settings.replaceNative))
    elseif cmd=="animations" then self.settings.animations=not self.settings.animations; d("Animations: "..tostring(self.settings.animations))
    elseif cmd=="scale" and tonumber(arg) then self.settings.scale=math.max(.5,math.min(1.6,tonumber(arg))); self.root:SetScale(self.settings.scale)
    elseif cmd=="y" and tonumber(arg) then self.settings.y=tonumber(arg); self.root:ClearAnchors(); self.root:SetAnchor(BOTTOM,GuiRoot,BOTTOM,self.settings.x+30,self.settings.y)
    elseif cmd=="preview" then
        self.preview=not self.preview
        self:ResetExpiryState()
        if self.preview then
            self.synergy.offer=nil; self:WatchSynergy(nil)
            self.settings.enabled=true
            self:UpdatePreview()
            flash(self.slots[1][4]); flash(self.ultimate); self:FadeSynergy(self.settings.showSynergy,true); self:FlashSynergy()
        else
            clearFlash(self.synergy); self.synergy.offer=nil; self:WatchSynergy(nil); self.synergy.hold=nil
            self.lastSynergy=nil; self.synergy.transition=nil; self.synergy.container:SetHidden(true); self.synergy.container:SetAlpha(0)
            self.cast:SetHidden(true); self.castShown=nil
            self:RefreshSlots(); self:RefreshSynergy()
        end
    else printHelp() end
    self:ApplyVisibility()
end
-- Defaults for the settings menu's per-control reset. Appearance defaults
-- take priority over the original saved-variable seed values.
local BASE_SETTINGS={enabled=true,replaceNative=true,animations=true,expiryGlow=true,scale=1,x=0,y=-70,timerSize=30,fontStyle="thick-outline",warningColors=true,showHotkeys=true,showStacks=true,showQuickslot=true,showSynergy=true,showGCD=true}
-- Widget offsets from TOPRIGHT were authored in a 1920 x 1080 GuiRoot.
-- Convert defaults only; saved coordinates and icon dimensions are in UI units.
local widgetDefaultAxis={}
for _,p in ipairs({"effectSelf","effectSelfDebuff","effectTarget","effectTargetDebuff","offBalance"}) do
    widgetDefaultAxis[p.."X"]="x"; widgetDefaultAxis[p.."Y"]="y"
end
function A:DefaultSetting(key)
    local v=APPEARANCE[key]
    if v==nil then v=BASE_SETTINGS[key] end
    local axis=widgetDefaultAxis[key]
    if axis and GuiRoot then
        local horizontal=axis=="x"
        local extent=horizontal and GuiRoot:GetWidth() or GuiRoot:GetHeight()
        if extent and extent>0 then
            return math.max(horizontal and -4000 or 0,math.min(horizontal and 0 or 3000,
                math.floor(v*extent/(horizontal and 1920 or 1080)+.5)))
        end
    end
    return copyValue(v)
end
function A:EnsureSettings()
    if self.settingsRegistered then return end
    local ok,registered,problem=pcall(ZeraUIRegisterSettings,self)
    if not ok or not registered then
        if not self.settingsErrorShown then
            d("Zera UI settings unavailable: "..tostring(ok and problem or registered))
            self.settingsErrorShown=true
        end
    else self.settingsErrorShown=false end
end
function A:Initialize()
    self.settings=ZO_SavedVars:NewAccountWide("VuralActionBarSaved",1,nil,BASE_SETTINGS)
    if self.settings.menuLanguage~="tr" then self.settings.menuLanguage="en" end
    -- Existing v0.5 saves had warning colors disabled by default.
    if not self.settings.expiryStyleVersion then
        self.settings.warningColors=true
        self.settings.expiryStyleVersion=1
    end
    -- Migrate old defaults, never arbitrary custom values or tracker rules.
    if not self.settings.referenceStyleVersion then
        if self.settings.gapX==2 then self.settings.gapX=3 end
        if self.settings.gapY==2 then self.settings.gapY=4 end
        if self.settings.pressMs==520 then self.settings.pressMs=650 end
        if self.settings.inactiveDesaturation==.8 then self.settings.inactiveDesaturation=.9 end
        local c=self.settings.fillColor
        if c and c[1]==.12 and c[2]==1 and c[3]==.1 and c[4]==.84 then self.settings.fillColor=copyValue(APPEARANCE.fillColor) end
        self.settings.referenceStyleVersion=1
    end
    if not self.settings.rajdhaniStyleVersion then
        -- Preserve existing font preferences. Fresh installs must not
        -- depend on a custom SLUG that is not included in the archive.
        local face=self.settings.fontFace
        if not face or face=="Reference Display" then
            self.settings.fontFace=APPEARANCE.fontFace
        end
        if self.settings.castFontSize==17 then self.settings.castFontSize=15 end
        if self.settings.castTimeSize==16 then self.settings.castTimeSize=15 end
        self.settings.rajdhaniStyleVersion=1
    end
    if not self.settings.ringStyleVersion then
        -- Upgrade prior defaults while keeping individualized spacing/intensity.
        if self.settings.gapX==3 then self.settings.gapX=4 end
        if self.settings.gapY==4 then self.settings.gapY=7 end
        if self.settings.burstStrength==.85 then self.settings.burstStrength=.70 end
        self.settings.ringStyleVersion=1
    end
    if not self.settings.stackBadgeVersion then
        self.settings.stackBadgeVersion=1
    end
    if not self.settings.restoredStackVersion then
        if self.settings.compactStackVersion and self.settings.stackSize==14 then self.settings.stackSize=19 end
        self.settings.restoredStackVersion=1
    end
    -- Upgrade only the old compact PA defaults; preserve all custom sizes.
    if not self.settings.cornerTextVersion then
        if self.settings.paTimeSize==12 then self.settings.paTimeSize=16 end
        if self.settings.paCountSize==12 then self.settings.paCountSize=16 end
        self.settings.cornerTextVersion=1
    end
    -- Adopt the requested set style only for former defaults; explicit custom
    -- faces, sizes and colors remain untouched.
    if not self.settings.setReferenceStyleVersion then
        local s=self.settings
        if s.setCooldownFont=="HUD font" then s.setCooldownFont="Rajdhani Bold" end
        if s.setCooldownSecondarySize==12 then s.setCooldownSecondarySize=16 end
        local c=s.setCooldownSecondaryColor
        if type(c)=="table" and c[1]==.94 and c[2]==.45 and c[3]==1 and (c[4] or 1)==1 then
            s.setCooldownSecondaryColor=copyValue(APPEARANCE.setCooldownSecondaryColor)
        end
        s.setReferenceStyleVersion=1
    end
    -- v0.14.0 shipped both custom grids OFF. Enable the replacement once
    -- on that legacy default, then respect subsequent explicit choices.
    if not self.settings.effectGridActivationVersion then
        if self.settings.effectSelfEnabled==false and self.settings.effectTargetEnabled==false then
            self.settings.effectSelfEnabled=true; self.settings.effectTargetEnabled=true
        end
        self.settings.effectGridActivationVersion=1
    end
    if not self.settings.effectSplitVersion then
        local s=self.settings
        for _,p in ipairs({"effectSelf","effectTarget"}) do
            local dp=p.."Debuff"
            if s[p.."Enabled"]~=nil or s[p.."X"]~=nil or s[p.."Filter"]~=nil then
            for _,key in ipairs(EFFECT_GRID_KEYS) do
                if s[dp..key]==nil and s[p..key]~=nil then s[dp..key]=copyValue(s[p..key]) end
            end
            local enabled=s[p.."Enabled"]~=false
            local filter=s[p.."Filter"]
            if filter=="Debuffs" then s[p.."Enabled"]=false end
            s[dp.."Enabled"]=enabled and filter~="Buffs"
            local x=tonumber(s[p.."X"]) or APPEARANCE[p.."X"]
            local y=tonumber(s[p.."Y"]) or APPEARANCE[p.."Y"]
            local size=tonumber(s[p.."Size"]) or APPEARANCE[p.."Size"]
            local gap=tonumber(s[p.."Gap"]) or APPEARANCE[p.."Gap"]
            local columns=tonumber(s[p.."Columns"]) or APPEARANCE[p.."Columns"]
            s[dp.."X"]=math.max(-4000,x-columns*size-(columns-1)*gap-26)
            s[dp.."Y"]=y
            if s.effectBuffColor then s[p.."Color"]=copyValue(s.effectBuffColor) end
            if s.effectDebuffColor then s[dp.."Color"]=copyValue(s.effectDebuffColor) end
            end
        end
        s.effectSplitVersion=1
    end
    -- The old HUD used one global debuff color. Migrate its inherited
    -- target copy (or stock red), while retaining independent target edits.
    if not self.settings.effectColorSeparationVersion then
        local s=self.settings
        local c=s.effectTargetDebuffColor
        local legacy=s.effectDebuffColor
        local inherited=type(c)=="table" and type(legacy)=="table" and
            c[1]==legacy[1] and c[2]==legacy[2] and c[3]==legacy[3] and (c[4] or 1)==(legacy[4] or 1)
        if not c or inherited or (c[1]==1 and c[2]==.25 and c[3]==.22 and (c[4] or 1)==1) then
            s.effectTargetDebuffColor=copyValue(APPEARANCE.effectTargetDebuffColor)
        else s.effectTargetDebuffColor=copyValue(c) end
        if s.effectSelfDebuffColor then s.effectSelfDebuffColor=copyValue(s.effectSelfDebuffColor) end
        s.effectColorSeparationVersion=1
    end
    if not self.settings.effectTargetNeutralStyleVersion then
        local s=self.settings
        local c=s.effectTargetDebuffColor
        -- Remove both previous default colors from existing installs.
        -- Retain independent custom fill colors and all other geometry.
        if not c or (c[1]==1 and ((c[2]==.76 and c[3]==.16) or (c[2]==.25 and c[3]==.22)) and (c[4] or 1)==1) then
            s.effectTargetDebuffColor=copyValue(APPEARANCE.effectTargetDebuffColor)
        end
        s.effectTargetDebuffHighlightDebuffs=false
        s.effectTargetNeutralStyleVersion=1
    end
    -- Preserve an existing shared secondary-timer size when introducing
    -- independent left/right controls.
    if self.settings.extraLeftSize==nil then self.settings.extraLeftSize=boundedSize(self.settings.extraSize,APPEARANCE.extraLeftSize,10,22) end
    if self.settings.extraRightSize==nil then self.settings.extraRightSize=boundedSize(self.settings.extraSize,APPEARANCE.extraRightSize,10,22) end
    for key in pairs(APPEARANCE) do
        if self.settings[key]==nil then self.settings[key]=self:DefaultSetting(key) end
    end
    -- ESO's Settings > Combat buff/debuff switches are the source of truth
    -- for the matching effect grids (two-way, see GameSettings.lua).
    if ZeraUIGameSettings then ZeraUIGameSettings.Attach(self); self:PullGameSettings() end
    -- Fine-tuning values that are no longer in the settings menu always use
    -- their defaults, so older saves cannot keep hidden custom values.
    -- Positions written by Edit Mode or the PA editor are not in this list.
    for _,key in ipairs({"synergyFadeIn","synergyFadeOut","synergyOpacity","pressMs","expiryMs",
        "glowStrength","burstStrength","loopPeriod","togglePulsePeriod","toggleGlowStrength",
        "unavailableTint","unavailableAlpha","ultDurationOffset","setCooldownTimerX","setCooldownTimerY",
        "setCooldownActiveAlpha","setCooldownCooldownAlpha","setCooldownReadyAlpha","setCooldownValueAlpha",
        "setCooldownOffBarAlpha","editAxis"}) do
        if APPEARANCE[key]~=nil then self.settings[key]=copyValue(APPEARANCE[key]) end
    end
    for _,override in pairs(self.settings.setCooldownOverrides or {}) do
        if type(override)=="table" then override.timerX=nil; override.timerY=nil end
    end
    self.settings.menuView=nil
    self:NormalizeFonts()
    self.settings.customFontPath=nil
    self.settings.paSeparate=nil; self.settings.paSeparateX=nil; self.settings.paSeparateY=nil; self.settings.paSeparateScale=nil
    if (self.settings.attrLayoutVersion or 0)<2 then
        if self.settings.attrWidth==164 or self.settings.attrWidth==168 then self.settings.attrWidth=237 end
        if self.settings.attrGap==0 then self.settings.attrGap=2 end
        self.settings.attrLayoutVersion=2
    end
    if self.settings.attrLayoutVersion<3 then
        if (self.settings.attrX==0 and (self.settings.attrY==0 or self.settings.attrY==265)) then self:ResetAttributePositions() end
        self.settings.attrLayoutVersion=3
    end
    self:NormalizeAttributeLayout()
    self.settings.tracking=self.settings.tracking or {}
    self.settings.procRules=self.settings.procRules or {}
    self.settings.skillVisualRules=self.settings.skillVisualRules or {}
    self.settings.multiTargetBlacklist=self.settings.multiTargetBlacklist or {}
    self.settings.trackingPolicies=self.settings.trackingPolicies or {}
    -- Hidden / whitelisted buffs and debuffs: keys are ability IDs and
    -- lower-case names. Kept apart from appearance so a reset keeps them.
    for _,key in ipairs({"effectBlacklist","effectWhitelistSelf","effectWhitelistTarget"}) do
        if type(self.settings[key])~="table" then self.settings[key]={} end
    end
    if self.settings.showLandslide==nil then self.settings.showLandslide=true end
    if self.settings.showExternalCounts==nil then self.settings.showExternalCounts=false end
    if self.settings.groupRecipientsOnly==nil then self.settings.groupRecipientsOnly=false end
    self.tracker=Tracker.New(self.settings.tracking,self.settings.procRules)
    self.pa=ZeraUIPowerfulAssault.New()
    self.finder=ZeraUIFinder.New()
    self:Build(); self:RefreshSlots()
    self.setCooldowns=ZeraUISetCooldowns.New(self,{panel=panel,texture=texture,text=text,path=PATH,
        setText=setText,color=color,hidden=labelHidden})
    self.effectHUD=ZeraUIEffectHUD.New(self,{panel=panel,texture=texture,text=text,path=PATH,setText=setText,color=color})
    ZeraUIAttachEditor(self,{panel=panel,texture=texture,text=text,place=place,reposition=reposition,path=PATH})
    ZeraUIAttachStudio(self,{panel=panel,texture=texture,text=text,place=place,reposition=reposition,path=PATH})
    ZeraUIAttachAttributes(self,{panel=panel,text=text,texture=texture,path=PATH,reposition=reposition,setText=setText,color=color,hidden=labelHidden,refreshLabel=syncOutline})
    local function register(ev,fn) if ev then EM:RegisterForEvent(ADDON,ev,fn) end end
    register(EVENT_INTERFACE_SETTING_CHANGED,function(_,settingType,settingId)
        if settingType==SETTING_TYPE_UI and settingId==UI_SETTING_SHOW_ACTION_BAR_TIMERS then
            self:SyncNativeTimers()
        end
        if self.OnGameSettingChanged then self:OnGameSettingChanged(settingType,settingId) end
    end)
    register(EVENT_PLAYER_ACTIVATED,function() self:ForgetPassives(); self:ClearCast(); if self.editing then self:FinishEdit(false) end; self:CloseTrackMenu(); self:ClosePAEditor(); self.pa:Reset(); self.synergy.offer=nil; self:WatchSynergy(nil); self.synergy.hold=nil; clearFlash(self.synergy); self:EnsureSettings(); self.finder:Stop("Zone changed"); self.tracker:ResetRuntime(); self.effectHUD:Invalidate(); self:ResetExpiryState(); self:ResetCorpseState(); self.powerAt=nil; self.quickDirty=true; self.swapPending=nil; self.swapTimerUntil=nil; self:RefreshSlots(); self.pa:RefreshRoster(true); self.tracker:ScanUnit("player"); self.tracker:ScanUnit("reticleover"); self:RefreshSynergy(); self:ApplyVisibility(); self.setCooldowns:Refresh(true) end)
    register(EVENT_PLAYER_COMBAT_STATE,function(_,inCombat) if inCombat then self.setCooldowns:ResetProcCounts(); if self.editing then self:FinishEdit(false) end; self:ClosePAEditor() end; self.setCooldowns:Sync(self.setCooldowns.hudShown); self.effectHUD:Sync(self.effectHUD.hudShown) end)
    register(EVENT_ACTION_SLOT_ABILITY_USED,function(_,slot) self:OnCast(slot) end)
    if EVENT_COMBAT_EVENT and ACTION_RESULT_INTERRUPT and REGISTER_FILTER_COMBAT_RESULT and REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE and COMBAT_UNIT_TYPE_PLAYER then
        local ns=ADDON.."CastInterrupt"
        EM:RegisterForEvent(ns,EVENT_COMBAT_EVENT,function(_,result,_,_,_,_,_,_,_,targetType)
            if result==ACTION_RESULT_INTERRUPT and targetType==COMBAT_UNIT_TYPE_PLAYER and self.castMode and self.castMode~="gcd" then self:ClearCast() end
        end)
        EM:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_COMBAT_RESULT,ACTION_RESULT_INTERRUPT)
        EM:AddFilterForEvent(ns,EVENT_COMBAT_EVENT,REGISTER_FILTER_TARGET_COMBAT_UNIT_TYPE,COMBAT_UNIT_TYPE_PLAYER)
    end
    if type(SecurePostHook)=="function" and type(ZO_ActionBar_OnActionButtonDown)=="function" then
        -- Never replace or intercept a protected combat input function.
        pcall(SecurePostHook,"ZO_ActionBar_OnActionButtonDown",function(slot) self:PressedSlot(slot) end)
    end
    register(EVENT_ACTION_SLOT_UPDATED,function() self:SlotRefreshEvent(true) end)
    register(EVENT_ACTION_SLOTS_ACTIVE_HOTBAR_UPDATED,function() self:SlotRefreshEvent(false) end)
    register(EVENT_ACTION_SLOTS_ALL_HOTBARS_UPDATED,function() self:SlotRefreshEvent(false) end)
    -- Skill changes (scribing, respec, lost skill lines) arrive as a full skill update.
    local function skillsChanged() self:ForgetPassives(); self.tracker.syncDirty=true; self:RefreshSlots() end
    register(EVENT_SKILL_LINE_ADDED,skillsChanged)
    register(EVENT_SKILLS_FULL_UPDATE,skillsChanged)
    register(EVENT_ABILITY_LIST_CHANGED,skillsChanged)
    register(EVENT_CRAFTED_ABILITY_RESET,skillsChanged)
    -- Buying or refunding a passive spends or returns skill points.
    register(EVENT_SKILL_POINTS_CHANGED,skillsChanged)
    local function refreshGroup() self.tracker:RefreshGroupNames(); self.pa:RefreshRoster(false) end
    register(EVENT_GROUP_MEMBER_JOINED,refreshGroup)
    register(EVENT_GROUP_MEMBER_LEFT,refreshGroup)
    register(EVENT_GROUP_UPDATE,refreshGroup)
    register(EVENT_RETICLE_TARGET_CHANGED,function()
        self.tracker.offBalanceEvent=nil
        -- Reticle changes invalidate last-known target state on both bars;
        -- the existing 100 ms tick rechecks the active row safely.
        for _,row in ipairs(self.slots) do for _,s in ipairs(row) do
            s.targetBlocked=nil; s.targetBlockReason=nil; s.appearanceDirty=true
            for i,rule in ipairs(s.track or {}) do
                if self.tracker:TimerPolicy(s,rule)=="target" then s.expiryActive[i]=nil end
            end
        end end
        self.tracker:ScanUnit("reticleover")
        self.tracker:ReticleChanged()
        self.setCooldowns:ReticleChanged()
        self.effectHUD:ReticleChanged()
    end)
    register(EVENT_ACTIVE_WEAPON_PAIR_CHANGED,function() self:SlotRefreshEvent(false) end)
    register(EVENT_HOTBAR_SLOT_STATE_UPDATED,function(_,slot,category)
        if category~=GetActiveHotbarCategory() then return end
        if self.active~=category then self:RefreshSlots() end
        -- A slot-state event cannot bypass the category stabilization guard.
        if slot>=3 and slot<=7 and not self.preview and self.updating then
            self:UpdateSlotAppearance(self.slots[self.activeRow][slot-2],slot,category)
        end
    end)
    register(EVENT_ACTION_SLOT_EFFECT_UPDATE,function(_,category,slot)
        -- Preserve the last per-bar countdown during the swap transition;
        -- an early effect event may still describe the outgoing bar.
        if self.swapTimerUntil and GetFrameTimeMilliseconds()<self.swapTimerUntil then return end
        for row=1,2 do
            if self.categories[row]==category and slot>=3 and slot<=7 then self.slots[row][slot-2].nativeTimer=nil end
        end
    end)
    if EVENT_POWER_UPDATE and REGISTER_FILTER_UNIT_TAG then
        self.powerEvents=true
        register(EVENT_POWER_UPDATE,function(_,tag,_,powerType,value,maxValue,effectiveMax)
            if tag~="player" then return end
            self.setCooldowns:OnPower(powerType,value,maxValue,effectiveMax)
            local now=GetFrameTimeMilliseconds()
            if powerType==COMBAT_MECHANIC_FLAGS_ULTIMATE then
                self.ultPower=value; self.powerAt=now
            elseif powerType==COMBAT_MECHANIC_FLAGS_MAGICKA or powerType==COMBAT_MECHANIC_FLAGS_STAMINA or powerType==COMBAT_MECHANIC_FLAGS_HEALTH then
                self:RememberPower(powerType,value,now)
                self:UpdateAttributePower(powerType,value,maxValue,effectiveMax)
            end
        end)
        EM:AddFilterForEvent(ADDON,EVENT_POWER_UPDATE,REGISTER_FILTER_UNIT_TAG,"player")
    end
    if EVENT_ULTIMATE_ABILITY_COST_CHANGED then
        self.costEvents=true
        register(EVENT_ULTIMATE_ABILITY_COST_CHANGED,function() self.costDirty=true end)
    end
    if EVENT_INVENTORY_SINGLE_SLOT_UPDATE and REGISTER_FILTER_BAG_ID and BAG_BACKPACK then
        self.inventoryEvents=true
        register(EVENT_INVENTORY_SINGLE_SLOT_UPDATE,function() self.quickDirty=true end)
        EM:AddFilterForEvent(ADDON,EVENT_INVENTORY_SINGLE_SLOT_UPDATE,REGISTER_FILTER_BAG_ID,BAG_BACKPACK)
    end
    if EVENT_INVENTORY_SINGLE_SLOT_UPDATE and REGISTER_FILTER_BAG_ID and BAG_WORN then
        local ns=ADDON.."PAGear"
        EM:RegisterForEvent(ns,EVENT_INVENTORY_SINGLE_SLOT_UPDATE,function(_,_,_,_,_,reason)
            self.pa.gearDirty=true; self:SyncPA(); self:RefreshWeaponLoadouts()
            if not reason or not INVENTORY_UPDATE_REASON_DEFAULT or reason==INVENTORY_UPDATE_REASON_DEFAULT then self.setCooldowns:Refresh() end
        end)
        EM:AddFilterForEvent(ns,EVENT_INVENTORY_SINGLE_SLOT_UPDATE,REGISTER_FILTER_BAG_ID,BAG_WORN)
    end
    register(EVENT_INVENTORY_FULL_UPDATE,function() self.quickDirty=true; self.pa.gearDirty=true; self:SyncPA(); self:RefreshWeaponLoadouts(); self.setCooldowns:Refresh() end)
    register(EVENT_ACTIVE_QUICKSLOT_CHANGED,function() self.quickDirty=true; self:RefreshSlots() end)
    register(EVENT_SYNERGY_ABILITY_CHANGED,function() self:RefreshSynergy() end)
    register(EVENT_UNIT_DEATH_STATE_CHANGED,function(_,tag,dead)
        if tag~="player" then return end
        self:ClearCast()
        self.synergy.offer=nil; self:WatchSynergy(nil); self.synergy.hold=nil; clearFlash(self.synergy)
        self.tracker:ResetRuntime(); self:ResetExpiryState(); self:ResetCorpseState()
        self.effectHUD:Invalidate()
        self.pa:Reset(); self:SyncPA(); self.pa:RefreshRoster(not dead)
        if not dead then self.tracker:ScanUnit("player"); self.tracker:ScanUnit("reticleover") end
    end)
    if EVENT_UNIT_DEATH_STATE_CHANGED and REGISTER_FILTER_UNIT_TAG then EM:AddFilterForEvent(ADDON,EVENT_UNIT_DEATH_STATE_CHANGED,REGISTER_FILTER_UNIT_TAG,"player") end
    register(EVENT_ARMORY_BUILD_RESTORE_RESPONSE,function()
        -- Equipment of the new build may still be arriving: PA decides after
        -- two seconds, on the gear actually worn then.
        self.armorySettleUntil=GetFrameTimeMilliseconds()+2000
        EM:UnregisterForUpdate(ADDON.."ArmorySettle")
        EM:RegisterForUpdate(ADDON.."ArmorySettle",2000,function() self:ArmorySettled() end)
        self.tracker:ResetRuntime(); self.effectHUD:Invalidate(); self.pa:Reset(); self:RefreshSlots(); self.pa:RefreshRoster(true); self.tracker:ScanUnit("player"); self.tracker:ScanUnit("reticleover"); self.setCooldowns:Refresh(true) end)
    register(EVENT_WEREWOLF_STATE_CHANGED,function() self:RefreshSlots() end)
    register(EVENT_GAMEPAD_PREFERRED_MODE_CHANGED,function() self:ApplyVisibility() end)
    register(EVENT_GAME_CAMERA_UI_MODE_CHANGED,function() self:SyncWidgetDrag(); self:SyncSkillTooltips() end)
    for _,sceneName in ipairs({"hud","hudui"}) do
        local scene=SCENE_MANAGER:GetScene(sceneName)
        if scene then scene:RegisterCallback("StateChange",function() self:ApplyVisibility() end) end
    end
    SLASH_COMMANDS["/zera"]=function(input) self:Command(input) end
    SLASH_COMMANDS["/zeraui"]=SLASH_COMMANDS["/zera"]
    ZeraUI_OpenSettings=function()
        if self.settingsPanel and LibAddonMenu2 and LibAddonMenu2.OpenToPanel then LibAddonMenu2:OpenToPanel(self.settingsPanel)
        else self:OpenTrackMenu() end
    end
    self:EnsureSettings()
    self:ApplySettings()
end
EM:RegisterForEvent(ADDON,EVENT_ADD_ON_LOADED,function(_,name)
    if name~=ADDON then return end
    EM:UnregisterForEvent(ADDON,EVENT_ADD_ON_LOADED)
    A:Initialize()
end)
