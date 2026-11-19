-- Layout only: keep ESO's actual resource controls and visualizer modules.

-- The largest value a resource pool can actually reach. ESO's own bar fills
-- current/powerMax and uses effectiveMax only for its number label. During
-- some encounter mechanics effectiveMax stays above the reachable pool, which
-- held the custom fill (and its percentage) at about 70% at full health.
-- A pool never exceeds powerMax, so the smaller positive value is always
-- reachable; when effectiveMax is the lower one, the result is unchanged.
function ZeraUIReachableMax(maxValue,effectiveMax)
    local m=type(maxValue)=="number" and maxValue>0 and maxValue or nil
    local e=type(effectiveMax)=="number" and effectiveMax>0 and effectiveMax or nil
    if m and e then return m<e and m or e end
    return m or e
end
function ZeraUIAttachAttributes(A,UI)
    local entries={
        {name="Health",control="ZO_PlayerAttributeHealth",power="COMBAT_MECHANIC_FLAGS_HEALTH",stat="STAT_HEALTH_MAX"},
        {name="Magicka",control="ZO_PlayerAttributeMagicka",power="COMBAT_MECHANIC_FLAGS_MAGICKA",stat="STAT_MAGICKA_MAX"},
        {name="Stamina",control="ZO_PlayerAttributeStamina",power="COMBAT_MECHANIC_FLAGS_STAMINA",stat="STAT_STAMINA_MAX"},
    }
    local unpack=unpack or table.unpack
    local function anchors(c)
        if not c.GetAnchor then return end
        local result={}
        for i=0,1 do
            local valid,p,r,rp,x,y,constrains=c:GetAnchor(i)
            if valid then result[#result+1]={p,r,rp,x,y,constrains} end
        end
        return result
    end
    local function scale(c)
        if not c then return 1 end
        return (c.GetEffectiveScale and c:GetEffectiveScale()) or (c.GetScale and c:GetScale()) or 1
    end
    local function findModule()
        local v=PLAYER_ATTRIBUTE_BARS and PLAYER_ATTRIBUTE_BARS.attributeVisualizer
        for m in pairs(v and v.visualModules or {}) do
            if ZO_UnitVisualizer_ShrinkExpandModule and m.IsInstanceOf and m:IsInstanceOf(ZO_UnitVisualizer_ShrinkExpandModule) then return m end
        end
    end
    local function post(obj,name,fn)
        if obj and type(obj[name])=="function" and type(SecurePostHook)=="function" then
            return pcall(SecurePostHook,obj,name,fn)
        end
    end
    local function pre(obj,name,fn)
        if obj and type(obj[name])=="function" and type(ZO_PreHook)=="function" then
            return pcall(ZO_PreHook,obj,name,fn)
        end
    end
    function A:IsNativeHudEditorOpen()
        local editor=HUD_EDITOR_KEYBOARD
        return self.attrNativeSuspended or (editor and editor.IsShowing and editor:IsShowing()) or false
    end
    function A:AttributeGeometry()
        local s=self.settings
        local w,h=s.attrWidth*s.attrScale,(self.attrBaseHeight or 24)*s.attrScale
        local g=s.attrGap
        local layout=s.attrLayout
        local gw,gh=layout=="Native" and 3*w+2*g or layout=="Stacked" and w or 2*w+g,
            layout=="Native" and h or layout=="Stacked" and 3*h+2*g or 2*h+g
        local top=36+s.gridY-(s.showGCD==false and 22 or 55)-4
        local x,y=275+s.gridX-gw/2+s.attrX,top-gh+s.attrY
        local result={Attributes={x,y,gw,gh}}
        local positions=layout=="Native" and {{w+g,0},{0,0},{2*(w+g),0}} or
            layout=="Stacked" and {{0,0},{0,h+g},{0,2*(h+g)}} or {{(w+g)/2,0},{0,h+g},{w+g,h+g}}
        for i,e in ipairs(entries) do
            local ox,oy=0,0
            if s.attrSplit then ox,oy=s["attr"..e.name.."X"],s["attr"..e.name.."Y"] end
            result[e.name]={x+positions[i][1]+ox,y+positions[i][2]+oy,w,h}
        end
        return result
    end
    local function fixedWidth(c,w)
        if c:GetWidth()~=w then c:SetWidth(w) end
        if c.bgContainer and c.bgContainer:GetWidth()~=w then c.bgContainer:SetWidth(w) end
    end
    local function named(c,suffix)
        if c.GetNamedChild then return c:GetNamedChild(suffix) end
    end
    -- Optional artwork only: the original controls remain responsible for
    -- resource values, visibility and visualizer modules.
    local classicColors={Health={218/255,52/255,53/255},Magicka={50/255,145/255,246/255},Stamina={32/255,186/255,118/255}}
    local warningBlank=UI.path.."attribute_no_glow.dds"
    local warningArt=UI.path.."attribute_classic_warning.dds"
    -- Keep the game's resource warning animator (Warner), including its
    -- threshold, pulse and fade. Only its pointed art is replaced; the new
    -- texture inherits the native parent's visibility and alpha.
    local function restoreClassicWarning(e)
        if e.warningOverlay then e.warningOverlay:SetHidden(true) end
        for texture,file in pairs(e.warningOriginal or {}) do texture:SetTexture(file) end
        e.warningOriginal={}
    end
    local function applyClassicWarning(e,w,h)
        if e.name~="Health" then return end
        local warner=named(e.bar,"Warner")
        if not warner then return end
        e.warningOriginal=e.warningOriginal or {}
        e.warningHooks=e.warningHooks or {}
        local function mask(c)
            if c==e.warningOverlay then return end
            if c.GetTextureFileName and c.SetTexture then
                local file=c:GetTextureFileName()
                if type(file)=="string" and file~="" and file:lower()~=warningBlank:lower() then
                    e.warningOriginal[c]=file
                    if not e.warningHooks[c] then
                        e.warningHooks[c]=true
                        post(c,"SetTexture",function(_,path)
                            if e.skinActive and e.warningOriginal[c] and type(path)=="string" and path:lower()~=warningBlank:lower() then
                                e.warningOriginal[c]=path
                                c:SetTexture(warningBlank)
                            end
                        end)
                    end
                    c:SetTexture(warningBlank)
                end
            end
            if c.GetNumChildren and c.GetChild then
                for i=1,c:GetNumChildren() do local child=c:GetChild(i); if child then mask(child) end end
            end
        end
        mask(warner)
        -- Older templates expose named Left/Right warning textures without
        -- enumerating the children; mask those too.
        for _,side in ipairs({"Left","Right","Center"}) do local c=named(warner,side); if c then mask(c) end end
        if not next(e.warningOriginal) then return end
        if not e.warningOverlay then
            e.warningOverlay=UI.texture(warner,warningArt,1,1,0,0,10)
            e.warningOverlay:SetDrawTier(DT_HIGH)
            e.warningOverlay:SetColor(1,.12,.10,1)
            if TEX_BLEND_MODE_ADD and e.warningOverlay.SetBlendMode then e.warningOverlay:SetBlendMode(TEX_BLEND_MODE_ADD) end
        end
        e.warningOverlay:SetDimensions(w+10,h+10)
        e.warningOverlay:ClearAnchors()
        e.warningOverlay:SetAnchor(TOPLEFT,e.bar,TOPLEFT,-5,-5)
        e.warningOverlay:SetHidden(false)
    end
    local function stopSkinMotion(e)
        if e.skinMoving then e.skin:SetHandler("OnUpdate",nil); e.skinMoving=false end
        e.skinTarget=nil; e.skinIdleSince=nil
    end
    local function restoreStackSkin(e)
        if not e.skinActive then return end
        stopSkinMotion(e)
        e.skinActive=false
        restoreClassicWarning(e)
        for c,alpha in pairs(e.skinOriginal) do c:SetAlpha(alpha) end
        e.skinOriginal={}
        e.skin:SetHidden(true)
        e.skinFraction,e.skinMode,e.skinShieldFraction=nil,nil,nil
    end
    local function drawSkinFill(e,fraction)
        if not e.skinActive then return end
        local w,h=e.width,e.old.height
        local reverse=e.skinReverse
        if e.skinFraction==fraction and e.skinWidth==w and e.skinHeight==h and e.skinDrawReverse==reverse then return end
        e.skinFraction,e.skinWidth,e.skinHeight,e.skinDrawReverse=fraction,w,h,reverse
        local pad=2
        local room=math.max(1,w-2*pad)
        local amount=room*fraction
        local x=pad+(reverse and room-amount or 0)
        e.skinFill:SetHidden(fraction<=0)
        if fraction>0 then
            e.skinFill:SetDimensions(amount,h-2*pad)
            UI.reposition(e.skinFill,e.skin,x,pad)
        end
        if e.skinEdge then
            local visible=fraction>0 and fraction<1 and amount>=1
            e.skinEdge:SetHidden(not visible)
            if visible then
                e.skinEdge:SetDimensions(1,math.max(1,h-2*pad-2))
                UI.reposition(e.skinEdge,e.skin,reverse and x or x+amount-1,pad+1)
            end
        end
    end
    -- Only run a frame handler while the fill is moving. Retarget from the
    -- currently displayed fraction, so rapid damage/regeneration never jumps.
    -- In combat a new value arrives several times per second; detaching and
    -- reattaching the native handler for each one costs more than the idle
    -- frames in between, so it is released after half a second of rest.
    local SKIN_IDLE_MS=500
    local function stackFill(e,fraction)
        if not e.skinActive then return end
        if e.skinTarget==fraction then return end
        if e.skinFraction==nil or not GetFrameTimeMilliseconds then
            drawSkinFill(e,fraction); e.skinTarget=fraction; return
        end
        e.skinTarget=fraction
        if e.skinFraction==fraction then
            if e.skinMoving then e.skin:SetHandler("OnUpdate",nil); e.skinMoving=false end
            e.skinIdleSince=nil
            return
        end
        e.skinStart,e.skinStartTime=e.skinFraction,GetFrameTimeMilliseconds()
        e.skinIdleSince=nil
        if not e.skinTick then
            e.skinTick=function()
                if not e.skinActive then stopSkinMotion(e); return end
                local now=GetFrameTimeMilliseconds()
                if e.skinIdleSince then
                    -- Already drawn at its target; nothing to redraw.
                    if now-e.skinIdleSince>=SKIN_IDLE_MS then
                        e.skin:SetHandler("OnUpdate",nil); e.skinMoving=false; e.skinIdleSince=nil
                    end
                    return
                end
                local t=math.max(0,math.min(1,(now-e.skinStartTime)/160))
                local eased=t*t*(3-2*t)
                drawSkinFill(e,t>=1 and e.skinTarget or e.skinStart+(e.skinTarget-e.skinStart)*eased)
                if t>=1 then e.skinIdleSince=now end
            end
        end
        if not e.skinMoving then e.skinMoving=true; e.skin:SetHandler("OnUpdate",e.skinTick) end
    end
    local function classicShield(e,value)
        if not e.skinActive or e.skinMode~="classic" or not e.skinShield then return end
        local fraction=e.maximum and math.max(0,math.min(1,value/e.maximum)) or 0
        if fraction==e.skinShieldFraction and e.skinShieldWidth==e.width then return end
        e.skinShieldFraction,e.skinShieldWidth=fraction,e.width
        e.skinShield:SetHidden(fraction<=0)
        if fraction>0 then e.skinShield:SetDimensions(math.max(1,(e.width-4)*fraction),2) end
    end
    local function applyStackSkin(e,enabled,layout)
        if not enabled then restoreStackSkin(e); return end
        local c=e.bar
        local frame={named(c,"Frame"),named(c,"FrameLeft"),named(c,"FrameRight"),named(c,"FrameCenter")}
        local fills={named(c,"Bar"),named(c,"BarLeft"),named(c,"BarRight")}
        -- No changes to unknown native cuts/templates; fail safely.
        if not next(frame) or not next(fills) or not UI.texture then return end
        if not e.skin then
            e.skin=UI.panel(c,1,1,0,0)
            e.skin:SetDrawTier(DT_HIGH); e.skin:SetDrawLevel(0)
            e.skinBase=UI.texture(e.skin,nil,1,1,0,0,5)
            e.skinFill=UI.texture(e.skin,nil,1,1,0,0,7)
            e.skinBase:SetDrawTier(DT_HIGH); e.skinFill:SetDrawTier(DT_HIGH)
        end
        -- Stacked bars all drain right-to-left; side-by-side layouts retain
        -- the native inward-facing Magicka fill direction.
        e.skinReverse=e.name=="Magicka" and layout~="Stacked"
        if not e.skinActive then
            e.skinOriginal={}
            e.skinActive=true
            e.skinMode="classic"
            e.skinBase:SetTexture(UI.path.."attribute_classic_base.dds")
            e.skinFill:SetTexture(UI.path.."attribute_classic_fill.dds")
            e.skinFill:SetTextureCoords(0,1,0,1)
            local rgb=classicColors[e.name]
            e.skinFill:SetColor(rgb[1],rgb[2],rgb[3],1)
            if not e.skinTrack then
                e.skinTrack=UI.texture(e.skin,UI.path.."casttrack.dds",1,1,2,2,6)
                e.skinEdge=UI.texture(e.skin,UI.path.."attribute_classic_fill.dds",1,1,0,0,8)
                e.skinTrack:SetDrawTier(DT_HIGH); e.skinEdge:SetDrawTier(DT_HIGH)
                e.skinEdge:SetColor(math.min(1,rgb[1]+.18),math.min(1,rgb[2]+.18),math.min(1,rgb[3]+.18),1)
                if e.name=="Health" then
                    e.skinShield=UI.texture(e.skin,UI.path.."attribute_classic_fill.dds",1,2,2,2,9)
                    e.skinShield:SetDrawTier(DT_HIGH); e.skinShield:SetColor(.30,.65,1,1)
                    e.skinShield:SetHidden(true)
                end
            end
            if e.skinTrack then e.skinTrack:SetHidden(false); e.skinEdge:SetHidden(true) end
            if e.skinShield then e.skinShield:SetHidden(true) end
        end
        local function suppress(control)
            if control and control.GetAlpha and control.SetAlpha then
                if e.skinOriginal[control]==nil then e.skinOriginal[control]=control:GetAlpha() end
                if control:GetAlpha()~=0 then control:SetAlpha(0) end
            end
        end
        for _,control in pairs(frame) do suppress(control) end
        for _,control in pairs(fills) do suppress(control) end
        suppress(c.bgContainer or named(c,"BgContainer"))
        local w,h=e.width,e.old.height
        e.skin:SetDimensions(w,h); e.skinBase:SetDimensions(w,h)
        e.skinTrack:SetDimensions(w-4,h-4)
        e.skin:SetHidden(false)
        applyClassicWarning(e,w,h)
        if e.skinFraction~=nil then drawSkinFill(e,e.skinFraction) end
    end
    -- Scope the native width override to each actual resource update. Other
    -- bars (mount, werewolf, siege) and native HUD Edit retain stock widths.
    local function installWidthHook(m)
        local pending,depth={},0
        local okPost=post(m,"OnValueChanged",function(_,bar)
            local ctx=pending[depth]
            if ctx and ctx.bar==bar then
                depth=depth-1
                m.normalWidth,m.expandedWidth,m.shrunkWidth=ctx.normal,ctx.expanded,ctx.shrunk
                if ctx.entry and A.attrOwned and A.attrModule==m then fixedWidth(bar,ctx.entry.width) end
            end
        end)
        if not okPost then return false end
        return pre(m,"OnValueChanged",function(_,bar,info,_,instant)
            if A.attrOwned and A.attrModule==m and not A:IsNativeHudEditorOpen() then
                for _,e in ipairs(entries) do
                    if e.bar==bar and e.width then
                        depth=depth+1
                        local ctx=pending[depth]
                        if not ctx then ctx={}; pending[depth]=ctx end
                        ctx.bar,ctx.entry,ctx.normal,ctx.expanded,ctx.shrunk=bar,e,m.normalWidth,m.expandedWidth,m.shrunkWidth
                        m.normalWidth,m.expandedWidth,m.shrunkWidth=e.width,e.width,e.width
                        -- The native max-resource animation also drives the
                        -- triangular Warner glow, even when widths are equal.
                        -- Keep the real stat state without playing that visual.
                        if A.settings.attrCleanGlow~=false and not instant and info and type(info.value)=="number"
                            and ATTRIBUTE_BAR_STATE_NORMAL and ATTRIBUTE_BAR_STATE_EXPANDED and ATTRIBUTE_BAR_STATE_SHRUNK then
                            info.state=info.value>0 and ATTRIBUTE_BAR_STATE_EXPANDED or
                                info.value<0 and ATTRIBUTE_BAR_STATE_SHRUNK or ATTRIBUTE_BAR_STATE_NORMAL
                        end
                        return
                    end
                end
            end
        end)
    end
    -- Suspend the player visualizer's glow-producing modules at the source,
    -- using the same module registry as HUDitor. Shield and shrink/expand
    -- stay registered; restoration re-reads the current native visual state.
    local function glowKind(m)
        if not m.IsInstanceOf then return end
        if ZO_UnitVisualizer_UnwaveringModule and m:IsInstanceOf(ZO_UnitVisualizer_UnwaveringModule) then return "unwavering" end
        if ZO_UnitVisualizer_ArmorDamage and m:IsInstanceOf(ZO_UnitVisualizer_ArmorDamage) then return "armor" end
        if ZO_UnitVisualizer_PossessionModule and m:IsInstanceOf(ZO_UnitVisualizer_PossessionModule) then return "possession" end
    end
    local armorPoolMethods={"GetOrCreateIncreaseArmorPool","GetOrCreateDecreaseArmorPool","GetOrCreateIncreasePowerPool","GetOrCreateDecreasePowerPool"}
    local armorControls={"increasedArmorBg","increasedArmorFrame","decreasedArmorOverlay","increasedPowerTexture","increasedPowerGlow","decreasedPowerTexture"}
    local possessionControls={"possessionHaloTexture","possessionHaloGlow"}
    local function isOwnedBar(bar)
        for _,e in ipairs(entries) do if e.bar and bar==e.bar then return true end end
        return false
    end
    local function isOwnedResource(control)
        local parent=control and control.GetParent and control:GetParent()
        return isOwnedBar(parent)
    end
    local function belongsToResource(control)
        -- Pooled overlays can contain texture children. Check the current
        -- ancestry, not the control's original owner: ESO reuses its pools
        -- between player, target and other attribute visualizers.
        local current=control
        for _=1,16 do
            if not current then return false end
            if isOwnedBar(current) then return true end
            current=current.GetParent and current:GetParent() or nil
        end
        return false
    end
    local function visitPool(pool,fields,visit)
        if not pool or not pool.ActiveObjectIterator then return end
        for _,object in pool:ActiveObjectIterator() do
            if isOwnedResource(object) then visit(object)
            elseif type(object)=="table" then
                for _,field in ipairs(fields) do
                    local control=object[field]
                    if isOwnedResource(control) then visit(control) end
                end
            end
        end
    end
    local function visitGlow(m,kind,visit)
        if kind=="unwavering" then
            for _,info in pairs(m.barInfo or {}) do
                if info.control then visit(info.control,info.value) end
            end
        elseif kind=="armor" then
            for _,method in ipairs(armorPoolMethods) do
                if type(m[method])=="function" then visitPool(m[method](m),armorControls,visit) end
            end
        elseif kind=="possession" then
            for _,info in pairs(m.barInfo or {}) do
                if isOwnedResource(info.barOverlayControl) then visit(info.barOverlayControl,info.value) end
            end
            if type(m.GetOrCreatePossessionPool)=="function" then visitPool(m:GetOrCreatePossessionPool(),possessionControls,visit) end
        end
    end
    local function glowEnabled()
        return A.attrOwned and A.settings.attrCleanGlow~=false and not A:IsNativeHudEditorOpen()
    end
    local blankGlowPath=UI.path.."attribute_no_glow.dds"
    local function blankGlowArtwork(c)
        if not glowEnabled() or not belongsToResource(c) then return end
        if c.GetTextureFileName and c.SetTexture then
            local file=c:GetTextureFileName()
            if type(file)=="string" and file~="" and file:lower()~=blankGlowPath:lower() then
                A.attrGlowTextures[c]=file
                if not A.attrGlowTextureHooks[c] then
                    A.attrGlowTextureHooks[c]=true
                    post(c,"SetTexture",function(_,texture)
                        if texture~=blankGlowPath and A.attrGlowTextures[c] and glowEnabled() and belongsToResource(c) then blankGlowArtwork(c) end
                    end)
                end
                c:SetTexture(blankGlowPath)
            end
        end
        if c.GetNumChildren and c.GetChild then
            for i=1,c:GetNumChildren() do local child=c:GetChild(i); if child then blankGlowArtwork(child) end end
        end
    end
    local function hideGlowControl(c)
        if not glowEnabled() or not belongsToResource(c) or not c.SetHidden or not c.IsHidden then return end
        -- IsHidden can reflect a hidden HUD parent, even when the actual
        -- glow is locally shown. Check the local hidden flag instead.
        local hidden=c.IsControlHidden and c:IsControlHidden()
        if not c.IsControlHidden then hidden=c:IsHidden() end
        if not hidden then
            A.attrGlowHidden[c]=true
            c:SetHidden(true)
        end
        -- A native alpha timeline can retain bright artwork during a layout
        -- switch. Keep the visual control transparent as well as hidden.
        if c.GetAlpha and c.SetAlpha then
            local alpha=c:GetAlpha()
            if A.attrGlowAlpha[c]==nil then A.attrGlowAlpha[c]=alpha end
            if alpha~=0 then c:SetAlpha(0) end
        end
        -- Native timelines can animate visibility and opacity without Lua
        -- callbacks. A transparent effect texture still cannot render glow.
        blankGlowArtwork(c)
    end
    local function releasePooledGlow(c,show)
        -- Reset only controls previously modified by us. On pool release the
        -- parent is nil and the engine intentionally leaves the object hidden.
        local file=A.attrGlowTextures[c]
        if file then A.attrGlowTextures[c]=nil; c:SetTexture(file) end
        local alpha=A.attrGlowAlpha[c]
        if alpha~=nil then A.attrGlowAlpha[c]=nil; c:SetAlpha(alpha) end
        local hidden=A.attrGlowHidden[c]
        A.attrGlowHidden[c]=nil
        if show and hidden and c.SetHidden then c:SetHidden(false) end
        if c.GetNumChildren and c.GetChild then
            for i=1,c:GetNumChildren() do local child=c:GetChild(i); if child then releasePooledGlow(child,show) end end
        end
    end
    local function silenceGlow(m,kind)
        if not glowEnabled() then return end
        visitGlow(m,kind,function(c)
            if not A.attrGlowControlHooks[c] then
                A.attrGlowControlHooks[c]=true
                -- Native timelines may reveal these exact visual controls
                -- after the module callback (e.g. on skin or scene changes).
                -- Never hook general attribute, target or shield controls.
                post(c,"SetHidden",function(_,hidden) if not hidden then hideGlowControl(c) end end)
                if ZO_PostHookHandler then pcall(ZO_PostHookHandler,c,"OnEffectivelyShown",function() hideGlowControl(c) end) end
            end
            if (kind=="armor" or kind=="possession") and not A.attrGlowParentHooks[c] then
                A.attrGlowParentHooks[c]=post(c,"SetParent",function(_,parent)
                    if not belongsToResource(c) then releasePooledGlow(c,parent~=nil) end
                end)
            end
            hideGlowControl(c)
        end)
    end
    -- Identify the exact native white glow artwork even if another addon or
    -- a future template creates it outside a recognized module's barInfo.
    -- Only inspect our player resource bars, never target or shield art.
    local function silenceLooseGlow(c)
        if c.GetTextureFileName then
            local file=c:GetTextureFileName()
            if type(file)=="string" and file:lower():find("attributebar_dynamic_increasedpowerglow",1,true) then blankGlowArtwork(c) end
        end
        if c.GetNumChildren and c.GetChild then
            for i=1,c:GetNumChildren() do local child=c:GetChild(i); if child then silenceLooseGlow(child) end end
        end
    end
    local function silenceResourceWarning(e)
        if e.name=="Health" or not e.bar then return end
        local warner=e.bar.warner
        if warner and type(warner.SetPaused)=="function" then
            if not A.attrResourceWarners[warner] then
                A.attrResourceWarners[warner]={paused=warner.paused==true,power=e.power}
            end
            if not A.attrResourceWarnerHooks[warner] then
                A.attrResourceWarnerHooks[warner]=post(warner,"SetPaused",function(_,paused)
                    if paused==false and glowEnabled() then warner:SetPaused(true) end
                end)
            end
            if not warner.paused then warner:SetPaused(true) end
        end
        local control=e.bar.warnerContainer or named(e.bar,"Warner")
        if control then
            A.attrResourceWarningControls[control]=true
            if not A.attrGlowControlHooks[control] then
                A.attrGlowControlHooks[control]=true
                post(control,"SetHidden",function(_,hidden) if not hidden then hideGlowControl(control) end end)
            end
            hideGlowControl(control)
        end
    end
    local function silenceRegeneration(m)
        if not A.attrRegenHooks[m] then
            A.attrRegenHooks[m]=pre(m,"PlayArrow",function(_,bar)
                if glowEnabled() and isOwnedBar(bar) then return true end
            end)
        end
        -- Stop only arrows owned by the player's three bars; the pool and
        -- visualizers of other frames/addons are never globally released.
        local pool=m.arrowPool
        local active=pool and pool.GetActiveObjects and pool:GetActiveObjects()
        if active then for _,arrow in pairs(active) do
            if isOwnedResource(arrow) then
                if arrow.animation and arrow.animation.Stop then arrow.animation:Stop()
                elseif arrow.SetHidden then arrow:SetHidden(true) end
            end
        end end
    end
    function A:RestoreAttributeGlow()
        if not self.attrGlowHidden then return end
        for c,file in pairs(self.attrGlowTextures or {}) do c:SetTexture(file) end
        for c,alpha in pairs(self.attrGlowAlpha or {}) do c:SetAlpha(alpha) end
        for c in pairs(self.attrResourceWarningControls or {}) do
            if self.attrGlowHidden[c] then c:SetHidden(false) end
        end
        for m,kind in pairs(self.attrGlowHooks or {}) do
            visitGlow(m,kind,function(c,v)
                if self.attrGlowHidden[c] and (v==nil or v==true or (type(v)=="number" and v>0)) then c:SetHidden(false) end
            end)
        end
        self.attrGlowHidden={}
        self.attrGlowAlpha={}
        self.attrGlowTextures={}
        self.attrResourceWarningControls={}
        local warners=self.attrResourceWarners or {}
        self.attrResourceWarners={}
        for warner,old in pairs(warners) do
            -- A stopped native blink must not be restored half-lit.
            if warner.warning and warner.warning.SetAlpha then warner.warning:SetAlpha(0) end
            if not old.paused and GetUnitPower and _G[old.power] then
                local value=GetUnitPower("player",_G[old.power])
                if type(value)=="number" then warner.currentPower=value end
            end
            warner:SetPaused(old.paused)
        end
        local detached=self.attrGlowDetached or {}
        self.attrGlowDetached={}
        for m,record in pairs(detached) do
            if record.modules[m]==nil then record.modules[m]=record.value end
            -- Effects can have changed while the module was detached.
            if m.InitializeBarValues then m:InitializeBarValues() end
        end
    end
    function A:SyncAttributeGlow()
        if self.settings.attrCleanGlow==false then self:RestoreAttributeGlow(); return end
        self.attrGlowHidden=self.attrGlowHidden or {}
        self.attrGlowAlpha=self.attrGlowAlpha or {}
        self.attrGlowTextures=self.attrGlowTextures or {}
        self.attrGlowTextureHooks=self.attrGlowTextureHooks or {}
        self.attrGlowDetached=self.attrGlowDetached or {}
        self.attrGlowControlHooks=self.attrGlowControlHooks or {}
        self.attrGlowParentHooks=self.attrGlowParentHooks or {}
        self.attrGlowHooks=self.attrGlowHooks or {}
        self.attrResourceWarners=self.attrResourceWarners or {}
        self.attrResourceWarnerHooks=self.attrResourceWarnerHooks or {}
        self.attrResourceWarningControls=self.attrResourceWarningControls or {}
        self.attrRegenHooks=self.attrRegenHooks or {}
        local v=PLAYER_ATTRIBUTE_BARS and PLAYER_ATTRIBUTE_BARS.attributeVisualizer
        local modules=v and v.visualModules
        if not modules then return end
        -- Finish existing native max-stat animations before pausing resource
        -- warners. Health's separate low-health Warner remains untouched.
        local resize=self.attrModule
        for _,e in ipairs(entries) do
            local info=resize and resize.barInfo and resize.barInfo[_G[e.stat]]
            local animation=info and info.animation
            if animation and animation.IsPlaying and animation:IsPlaying() then animation:Stop() end
            silenceResourceWarning(e)
        end
        for m,record in pairs(self.attrGlowDetached) do silenceGlow(m,record.kind) end
        for m,value in pairs(modules) do
            if ZO_UnitVisualizer_ArrowRegenerationModule and m.IsInstanceOf and m:IsInstanceOf(ZO_UnitVisualizer_ArrowRegenerationModule) then
                silenceRegeneration(m)
            end
            local kind=glowKind(m)
            if kind then
                if not self.attrGlowHooks[m] then
                    self.attrGlowHooks[m]=kind
                    local function update() silenceGlow(m,kind) end
                    -- A detached module may still have its own player-activated
                    -- callback. Skip its refresh until we restore the module.
                    pre(m,"InitializeBarValues",function() return glowEnabled() and A.attrGlowDetached[m]~=nil end)
                    for _,method in ipairs({"OnValueChanged","InitializeBarValues","ApplyPlatformStyle","OnUnitChanged","PlayAnimation","PlayPowerIncreaseAnimation","PlayPowerDecreaseAnimation","PlayArmorIncreaseAnimation","PlayArmorDecreaseAnimation"}) do post(m,method,update) end
                end
                silenceGlow(m,kind)
                if not self.attrGlowDetached[m] then
                    self.attrGlowDetached[m]={modules=modules,value=value,kind=kind}
                    modules[m]=nil
                end
            end
        end
        for _,e in ipairs(entries) do if e.bar then silenceLooseGlow(e.bar) end end
    end
    local function valueText(v,format,maxValue)
        if format=="Full / Max" then return tostring(v).." / "..tostring(maxValue) end
        if format=="Full" or v<1000 then return tostring(v) end
        -- Match the native ESO abbreviated resource number (one decimal).
        local tenths=math.floor(v/100+.5)
        if tenths%10==0 then return tostring(tenths/10):gsub("%.0$","").."k" end
        return string.format("%.1fk",tenths/10)
    end
    local function shieldValue(module)
        local bar=module and module.attributeInfo and module.attributeInfo[ATTRIBUTE_HEALTH]
        local info=bar and bar.visualInfo and bar.visualInfo[ATTRIBUTE_VISUAL_POWER_SHIELDING]
        return info and type(info.value)=="number" and math.max(0,info.value) or 0
    end
    -- Use the same native PowerShield visualizer as the reference addon.
    -- This event fires even when the player's actual health stays unchanged.
    function A:SyncAttributeShield()
        local v=PLAYER_ATTRIBUTE_BARS and PLAYER_ATTRIBUTE_BARS.attributeVisualizer
        local module
        for m in pairs(v and v.visualModules or {}) do
            if ZO_UnitVisualizer_PowerShieldModule and m.IsInstanceOf and m:IsInstanceOf(ZO_UnitVisualizer_PowerShieldModule) then module=m; break end
        end
        self.attrShieldModule=module
        self.attrShieldAmount=shieldValue(module)
        if not module then return end
        self.attrShieldHooks=self.attrShieldHooks or {}
        if not self.attrShieldHooks[module] then
            self.attrShieldHooks[module]=post(module,"OnValueChanged",function(_,_,_,visualType)
                if not self.attrOwned or self.attrShieldModule~=module or visualType~=ATTRIBUTE_VISUAL_POWER_SHIELDING then return end
                local amount=shieldValue(module)
                if amount==self.attrShieldAmount then return end
                self.attrShieldAmount=amount
                if self.settings.attrShieldValue==false and not self.settings.attrCustomSkin then return end
                local health=entries[1]
                if health.value and health.maximum then self:UpdateAttributePower(_G[health.power],health.value,health.maximum,health.maximum) end
            end)
        end
    end
    function A:UpdateAttributePower(kind,value,maxValue,effectiveMax)
        if not self.attrOwned then return end
        local e=self.attrByPower[kind]
        if not e or type(value)~="number" then return end
        local maximum=ZeraUIReachableMax(maxValue,effectiveMax)
        if type(maximum)~="number" or maximum<=0 then maximum=e.maximum end
        if not maximum or maximum<=0 then return end
        e.value,e.maximum=value,maximum
        local s=self.settings
        local n=math.max(0,math.floor(value+.5))
        local pct=math.max(0,math.min(100,value/maximum*100))
        stackFill(e,pct/100)
        classicShield(e,self.attrShieldAmount or 0)
        -- Cache displayed numbers, not just raw values (short format and percentage).
        local displayKey=s.attrFormat=="Short" and n>=1000 and math.floor(n/100+.5)*100 or n
        local maxKey=s.attrFormat=="Full / Max" and maximum or 0
        local rounded=s.attrPercent and math.floor(pct+.5) or -1
        -- Clean resource visuals keep only the health low-resource warning.
        local danger=s.attrLowWarning and pct<=25 and (e.name=="Health" or s.attrCleanGlow==false)
        local shield=e.name=="Health" and s.attrShieldValue~=false and (self.attrShieldAmount or 0) or 0
        local shieldText=shield>0 and valueText(math.floor(shield+.5),"Short",shield) or ""
        local richLow=shieldText~="" and danger or false
        if e.displayKey~=displayKey or e.maxKey~=maxKey or e.format~=s.attrFormat or e.lastPercent~=rounded or e.shieldText~=shieldText or e.richLow~=richLow then
            local display=valueText(n,s.attrFormat,math.floor(maximum+.5))
            if richLow then display="|cFF3030"..display.."|r" end
            if shieldText~="" then display=display.." |c4DA6FF("..shieldText..")|r" end
            if rounded>=0 then
                local percent=tostring(rounded).."%"
                display=display.." "..(richLow and "|cFF3030"..percent.."|r" or percent)
            end
            UI.setText(e.number,display)
            e.displayKey,e.maxKey,e.format,e.lastPercent=displayKey,maxKey,s.attrFormat,rounded
            e.shieldText,e.richLow=shieldText,richLow
        end
        local redLabel=danger and shieldText=="" or false
        if e.danger~=redLabel then
            local gb=redLabel and .19 or 1
            UI.color(e.number,1,gb,gb,1); e.danger=redLabel
        end
    end
    function A:PositionAttributes()
        if not self.attrOwned or self:IsNativeHudEditorOpen() then return end
        local s=self.settings; local geometry=self:AttributeGeometry()
        for _,e in ipairs(entries) do
            local c=e.bar; local g=geometry[e.name]
            UI.reposition(e.anchor,self.root,g[1],g[2]); e.anchor:SetDimensions(g[3],g[4])
            c:ClearAnchors(); c:SetAnchor(TOPLEFT,e.anchor,TOPLEFT,0,0)
            c:SetScale(scale(self.root)*s.attrScale/scale(c:GetParent()))
            local width=g[3]/s.attrScale
            local changed=e.width~=width
            e.width=width
            -- Snap an existing native expand/shrink animation to the new width.
            -- Force a valid state transition exactly once per width change.
            local m=self.attrModule
            local stat=_G[e.stat]
            local info=stat and m.barInfo and m.barInfo[stat]
            if changed and info and type(info.value)=="number" and ANIMATION_INSTANT and ATTRIBUTE_BAR_STATE_EXPANDED and ATTRIBUTE_BAR_STATE_NORMAL then
                info.state=info.value==0 and ATTRIBUTE_BAR_STATE_EXPANDED or ATTRIBUTE_BAR_STATE_NORMAL
                m:OnValueChanged(c,info,stat,ANIMATION_INSTANT)
            end
            fixedWidth(c,width)
            applyStackSkin(e,s.attrCustomSkin,s.attrLayout)
        end
    end
    function A:ReleaseAttributes()
        if not self.attrOwned then return end
        self.attrOwned=false
        local m=self.attrModule
        self:RestoreAttributeGlow()
        for _,e in ipairs(entries) do
            local c,old=e.bar,e.old
            UI.hidden(e.number,true)
            restoreStackSkin(e)
            c:ClearAnchors()
            for _,anchor in ipairs(old.anchors) do c:SetAnchor(unpack(anchor,1,anchor[6]~=nil and 6 or 5)) end
            local width=old.width
            local info=m and m.barInfo and m.barInfo[_G[e.stat]]
            if info and info.state~=old.state then
                if ATTRIBUTE_BAR_STATE_EXPANDED and info.state==ATTRIBUTE_BAR_STATE_EXPANDED then width=m.expandedWidth
                elseif ATTRIBUTE_BAR_STATE_SHRUNK and info.state==ATTRIBUTE_BAR_STATE_SHRUNK then width=m.shrunkWidth
                else width=m.normalWidth end
            end
            c:SetScale(old.scale); c:SetDimensions(width,old.height)
            if c.bgContainer and old.bgWidth then c.bgContainer:SetWidth(width==old.width and old.bgWidth or width) end
            if old.label then old.label:SetAlpha(old.alpha) end
            if e.forced and c.playerAttributeBarObject and c.playerAttributeBarObject.RemoveForcedVisibleReference then
                c.playerAttributeBarObject:RemoveForcedVisibleReference("ZeraUI"); e.forced=nil
            end
            e.old=nil; e.width=nil
        end
    end
    function A:SyncAttributes()
        if self.NormalizeAttributeLayout then self:NormalizeAttributeLayout() end
        local s=self.settings
        local hud=SCENE_MANAGER:IsShowing("hud") or SCENE_MANAGER:IsShowing("hudui")
        if not s.enabled or not s.attrEnabled or not hud or self:IsNativeHudEditorOpen() or (IsInGamepadPreferredMode and IsInGamepadPreferredMode()) then self:ReleaseAttributes(); self.attrStatus="Native layout (disabled, outside HUD or native editor active)"; return end
        if not self.attrOwned then
            local m=findModule()
            -- Fail closed if the game is not initialized or the native editor cannot be guarded.
            if not self.attrEditorGuard then self.attrStatus="Native HUD editor lifecycle unavailable; integration safely disabled"; return end
            if not m or not m.normalWidth or not m.expandedWidth or not m.shrunkWidth then self.attrStatus="Waiting for native attribute visualizer"; return end
            for _,e in ipairs(entries) do
                local c=_G[e.control]
                if not c or not c.GetAnchor or not c.GetWidth or not c.GetHeight or not c.GetScale or not c:GetParent() then self.attrStatus="Waiting for native attribute controls"; return end
                local a=anchors(c); if not a or #a==0 then self.attrStatus="Waiting for native attribute anchors"; return end
                local l=c.resourceNumbersLabel
                local info=m.barInfo and m.barInfo[_G[e.stat]]
                e.bar=c; e.old={anchors=a,width=c:GetWidth(),height=c:GetHeight(),scale=c:GetScale(),bgWidth=c.bgContainer and c.bgContainer:GetWidth(),label=l,alpha=l and l:GetAlpha(),state=info and info.state}
            end
            self.attrModule=m
            if self.attrHookedModule~=m then
                self.attrShrinkHookReady=installWidthHook(m)
                self.attrHookedModule=m
            end
            if not self.attrShrinkHookReady then self.attrStatus="Native width hooks unavailable; integration safely disabled"; return end
            self.attrByPower={}; self.attrBaseHeight=0
            for _,e in ipairs(entries) do
                local c=e.bar
                self.attrByPower[_G[e.power] or e.name]=e
                self.attrBaseHeight=math.max(self.attrBaseHeight,e.old.height)
                if not e.anchor then e.anchor=UI.panel(self.root,1,1,0,0) end
                if not e.number then
                    e.number=UI.text(c,16,100,24,0,0,30)
                    e.number:SetHorizontalAlignment(TEXT_ALIGN_CENTER)
                    e.number:SetVerticalAlignment(TEXT_ALIGN_CENTER)
                    e.number:SetDrawTier(DT_HIGH)
                    e.number.vabStripOutlineColors=true
                    -- Native scene fragments may reveal the parent after our
                    -- HUD callback. Resynchronize once that label is visible.
                    if UI.refreshLabel then e.number:SetHandler("OnEffectivelyShown",function(label) UI.refreshLabel(label) end) end
                end
                if e.old.label then e.old.label:SetAlpha(0) end
                local obj=c.playerAttributeBarObject
                if obj and obj.AddForcedVisibleReference and obj.RemoveForcedVisibleReference then
                    local ok=pcall(obj.AddForcedVisibleReference,obj,"ZeraUI"); e.forced=ok
                end
                if obj and not e.hookedLabel then
                    e.hookedLabel=post(obj,"UpdateResourceNumbersLabel",function()
                        if self.attrOwned and e.old and e.old.label and e.old.label:GetAlpha()~=0 then e.old.label:SetAlpha(0) end
                    end)
                end
            end
            self.attrOwned=true
        end
        self.attrStatus="Active: "..s.attrLayout..(s.attrSplit and " (individual)" or " (grouped)")..(s.attrCustomSkin and " / Cast Classic" or "")
        self:PositionAttributes()
        self:SyncAttributeGlow()
        self:SyncAttributeShield()
        local face=self:ResolveFont(s.attrFont=="HUD font" and s.fontFace or s.attrFont)
        for _,e in ipairs(entries) do
            local c=e.bar; local h=e.old.height; local w=e.width
            -- Native style/scene refreshes may restore stock number opacity.
            if e.old.label and e.old.label:GetAlpha()~=0 then e.old.label:SetAlpha(0) end
            local padding=math.min(12,w*.08)
            local nw=w-2*padding
            local ts=math.min(s.attrTextSize,math.max(10,math.floor(h*.85)))
            -- Size from the real glyph widths of the widest text this format can
            -- show (GetStringWidth), for every font. Reserve the health shield
            -- on each bar, so a shield cannot change the size later and the
            -- three bars keep matching sizes on narrow layouts.
            local sample=(s.attrFormat=="Full / Max" and "88888 / 88888") or (s.attrFormat=="Full" and "88888") or "88.8k"
            if s.attrShieldValue~=false then sample=sample.." (88.8k)" end
            if s.attrPercent then sample=sample.." 100%" end
            local style=s.attrOutline or "thick-outline"
            local pad=style:find("thick%-outline") and 4 or style:find("outline") and 2 or 0
            local numberSize=ts
            local function measured()
                local ok,width=pcall(e.number.GetStringWidth,e.number,sample)
                return ok and type(width)=="number" and width>0 and width+pad or nil
            end
            if e.number.GetStringWidth then
                self:ApplyNativeFont(e.number,face,numberSize,style,"attribute")
                local width=measured()
                local tries=0
                while width and width>nw and numberSize>8 and tries<10 do
                    numberSize=math.max(8,math.min(numberSize-1,math.floor(numberSize*nw/width)))
                    self:ApplyNativeFont(e.number,face,numberSize,style,"attribute")
                    width=measured(); tries=tries+1
                end
                e.numberFits=not width or width<=nw
            else
                local chars=#sample
                numberSize=math.min(ts,math.max(10,math.floor(nw/(chars*.58))))
            end
            e.numberSize=numberSize
            -- The stock keyboard bar's visible glyphs sit above the font's
            -- geometric center; nudge their baseline down inside the frame.
            -- Cast Classic has its own fill geometry and keeps its alignment.
            -- Fonts whose visible digits ESO does not center (outlined Rajdhani)
            -- get a size-proportional correction; attrTextOffsetY is the
            -- player's own fine adjustment for any font, in pixels.
            -- The face's own vertical correction comes with ApplyNativeFont.
            self:ApplyNativeFont(e.number,face,numberSize,style,"attribute")
            local offsetY=(s.attrCustomSkin and 0 or 3)+(s.attrTextOffsetY or 0)
            e.number:SetDimensions(nw,h); UI.reposition(e.number,c,padding,offsetY)
            for _,outline in ipairs(e.number.vabOutline or {}) do outline:SetDrawTier(DT_HIGH) end
            UI.hidden(e.number,false,true)
            e.displayKey,e.lastPercent,e.danger=nil,nil,nil
            local power=_G[e.power]
            if power and GetUnitPower then self:UpdateAttributePower(power,GetUnitPower("player",power)) end
        end
        if self.editing and self.UpdateEditHandles then self:UpdateEditHandles() end
    end
    -- /zera fonttest bars [stop]: steps through every offered font, three text
    -- sizes and both skins (native / Cast Classic). Red guide lines mark the
    -- center of each bar, so vertical centering can be checked by eye or from
    -- a screenshot. The player's own settings are restored on stop.
    local TEST_KEYS={"attrFont","attrCustomSkin","attrTextSize","attrTextOffsetY"}
    local function testGuides(on)
        for _,e in ipairs(entries) do
            local c=e.bar
            if on and c and e.old then
                if not e.testH then
                    e.testH=UI.texture(c,UI.path.."fill.dds",1,1,0,0,45); e.testV=UI.texture(c,UI.path.."fill.dds",1,1,0,0,45)
                    for _,g in ipairs({e.testH,e.testV}) do g:SetDrawTier(DT_HIGH); g:SetColor(1,.12,.12,.95) end
                end
                local w,h=e.width or c:GetWidth(),e.old.height
                e.testH:SetDimensions(w,1); UI.reposition(e.testH,c,0,math.floor(h/2))
                e.testV:SetDimensions(1,h); UI.reposition(e.testV,c,math.floor(w/2),0)
            end
            if e.testH then e.testH:SetHidden(not on); e.testV:SetHidden(not on) end
        end
    end
    function A:AttributeFontTest(action)
        local t=self.attrTest
        if action=="stop" then
            if not t then d("Zera UI bar font test is not running."); return end
            for _,k in ipairs(TEST_KEYS) do self.settings[k]=t.saved[k] end
            self.attrTest=nil; testGuides(false)
            if self.attrTestCaption then self.attrTestCaption:SetHidden(true) end
            self:SyncAttributes(); d("Zera UI bar font test stopped, settings restored."); return
        end
        if not t then
            t={saved={},steps={},index=0}
            for _,k in ipairs(TEST_KEYS) do t.saved[k]=self.settings[k] end
            for _,face in ipairs(self:FontChoices()) do
                for _,skin in ipairs({false,true}) do
                    for _,size in ipairs({12,18,26}) do t.steps[#t.steps+1]={face,skin,size} end
                end
            end
            self.attrTest=t
        end
        t.index=t.index%#t.steps+1
        local step=t.steps[t.index]
        local s=self.settings
        s.attrFont,s.attrCustomSkin,s.attrTextSize,s.attrTextOffsetY=step[1],step[2],step[3],0
        -- Font, size and skin only need the attribute layout pass.
        self:SyncAttributes()
        if not self.attrOwned then d("Zera UI bar font test: attribute bars are not attached ("..tostring(self.attrStatus)..")."); return end
        testGuides(true)
        local first=entries[1] and entries[1].bar
        if first then
            -- One caption for every test session: ESO controls cannot be destroyed.
            if not self.attrTestCaption then self.attrTestCaption=UI.text(first,16,420,22,0,-26,46); self.attrTestCaption:SetDrawTier(DT_HIGH) end
            self.attrTestCaption:SetHidden(false)
        end
        local sizes={}
        for _,e in ipairs(entries) do sizes[#sizes+1]=(e.numberSize or "?")..(e.numberFits==false and "!" or "") end
        local label=string.format("Bar font test %d/%d: %s | %s | %dpx (actual %s)",t.index,#t.steps,step[1],step[2] and "Cast Classic" or "Native",step[3],table.concat(sizes,"/"))
        if self.attrTestCaption then self.attrTestCaption:SetText(label) end
        d(label.."   Next: /zera fonttest bars   Stop: /zera fonttest bars stop")
    end
    local function suspend()
        if A.attrNativeSuspended then return end
        A.attrNativeSuspended=true
        if A.editing then A:FinishEdit(false,true) end
        if A.ClosePAEditor then A:ClosePAEditor() end
        if A.CloseTrackMenu then A:CloseTrackMenu() end
        A:ReleaseAttributes(); A:ApplyVisibility()
    end
    local function resume()
        A.attrNativeSuspended=false
        local function refresh() if not A:IsNativeHudEditorOpen() then A:ApplyVisibility() end end
        if zo_callLater then zo_callLater(refresh,0) else refresh() end
    end
    local editor=HUD_EDITOR_KEYBOARD
    if editor then
        -- Use native lifecycle when available; the RebuildAllElements pre-hook
        -- additionally releases before the editor reads the current geometry.
        local opening,closing=false,false
        for _,name in ipairs({"Show","OnShowing","ShowEditor"}) do if pre(editor,name,suspend) then opening=true end end
        pre(editor,"RebuildAllElements",function() if editor:IsShowing() then suspend() end end)
        for _,name in ipairs({"Hide","OnHidden","HideEditor"}) do if post(editor,name,resume) then closing=true end end
        local c=editor.control
        if c and ZO_PreHookHandler then
            for _,pair in ipairs({{"OnShow","OnHide"},{"OnEffectivelyShown","OnEffectivelyHidden"}}) do
                opening=pcall(ZO_PreHookHandler,c,pair[1],suspend) or opening
                if ZO_PostHookHandler then closing=pcall(ZO_PostHookHandler,c,pair[2],resume) or closing
                elseif zo_callLater then closing=pcall(ZO_PreHookHandler,c,pair[2],resume) or closing end
            end
        end
        local scene=editor.scene
        if scene and scene.RegisterCallback and SCENE_SHOWING and SCENE_HIDDEN then
            scene:RegisterCallback("StateChange",function(_,state)
                if state==SCENE_SHOWING then suspend() elseif state==SCENE_HIDDEN then resume() end
            end); opening,closing=true,true
        end
        local fragment=editor.fragment
        if fragment and fragment.RegisterCallback and SCENE_FRAGMENT_SHOWING and SCENE_FRAGMENT_HIDDEN then
            fragment:RegisterCallback("StateChange",function(_,state)
                if state==SCENE_FRAGMENT_SHOWING then suspend() elseif state==SCENE_FRAGMENT_HIDDEN then resume() end
            end); opening,closing=true,true
        end
        A.attrEditorGuard=opening and closing
    end
    for _,method in ipairs({"ApplyStyle","OnScreenResized"}) do
        post(PLAYER_ATTRIBUTE_BARS,method,function() if A.attrOwned and not A:IsNativeHudEditorOpen() then A:SyncAttributes() end end)
    end
end
