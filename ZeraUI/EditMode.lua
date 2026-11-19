-- Mouse-only layout editing. All movement is visual; combat inputs are untouched.
function ZeraUIAttachEditor(A,UI)
    local WM=WINDOW_MANAGER
    local function tr(text) return A.settings and A.settings.menuLanguage=="tr" and ZeraUITranslate(text) or text end
    local keys={"x","y","gridX","gridY","quickX","quickY","ultX","ultY","castX","castY","synergyX","synergyY","attrX","attrY","attrHealthX","attrHealthY","attrMagickaX","attrMagickaY","attrStaminaX","attrStaminaY"}
    for _,prefix in ipairs({"setCooldown","offBalance","effectSelf","effectTarget","effectSelfDebuff","effectTargetDebuff"}) do
        keys[#keys+1]=prefix.."X"; keys[#keys+1]=prefix.."Y"
    end
    local parts={
        {name="Action bar",x="gridX",y="gridY",grid=true},
        {name="Ultimate",x="ultX",y="ultY"},
        {name="Potion",x="quickX",y="quickY"},
        {name="Cast bar",x="castX",y="castY"},
        {name="Synergy",x="synergyX",y="synergyY"},
        {name="Attributes",x="attrX",y="attrY"},
        {name="Health",x="attrHealthX",y="attrHealthY",independent=true,attributeIndividual=true},
        {name="Magicka",x="attrMagickaX",y="attrMagickaY",independent=true,attributeIndividual=true},
        {name="Stamina",x="attrStaminaX",y="attrStaminaY",independent=true,attributeIndividual=true},
    }
    local function snapshot(s)
        local t={}; for _,key in ipairs(keys) do t[key]=s[key] end; return t
    end
    local function restore(s,t)
        for _,key in ipairs(keys) do s[key]=t[key] end
    end
    local function snap(value,step)
        if step<=0 then return value end
        return math.floor(value/step+.5)*step
    end
    -- Drag the whole widget using cursor-space coordinates, not action-bar
    -- scale. No mouse polling in normal play: RenderWidgetDrag runs only
    -- from an actual mouse-down until release/scene exit/lock.
    A.widgetWindows={}
    local widgetTitles={
        effectSelf="Self Buffs",effectSelfDebuff="Self Debuffs",
        effectTarget="Target Buffs",effectTargetDebuff="Target Debuffs",
        setCooldown="Set Cooldowns",offBalance="Off Balance",
    }
    -- Read the rendered control center, not its differently anchored saved
    -- offsets. Both coordinates use the same GuiRoot coordinate space.
    local function centerOffset(control)
        if not control or not control.GetCenter or not GuiRoot.GetCenter then return end
        local x,y=control:GetCenter()
        local cx,cy=GuiRoot:GetCenter()
        if type(x)=="number" and type(y)=="number" and type(cx)=="number" and type(cy)=="number" then
            return math.floor(x-cx+.5),math.floor(y-cy+.5)
        end
    end
    local function buildCenterGuides(self)
        local guide=WM:CreateTopLevelWindow("ZeraUICenterGuides")
        guide:SetAnchor(TOPLEFT,GuiRoot,TOPLEFT,0,0)
        guide:SetAnchor(BOTTOMRIGHT,GuiRoot,BOTTOMRIGHT,0,0)
        guide:SetMouseEnabled(false); guide:SetDrawTier(DT_MEDIUM or DT_HIGH)
        local function line(vertical)
            local c=WM:CreateControl(nil,guide,CT_BACKDROP)
            c:SetMouseEnabled(false); c:SetEdgeColor(0,0,0,0)
            c:SetCenterColor(.3,.83,1,.58)
            if vertical then
                c:SetWidth(1); c:SetAnchor(TOP,guide,TOP,0,0); c:SetAnchor(BOTTOM,guide,BOTTOM,0,0)
            else
                c:SetHeight(1); c:SetAnchor(LEFT,guide,LEFT,0,0); c:SetAnchor(RIGHT,guide,RIGHT,0,0)
            end
        end
        line(true); line(false)
        local origin=UI.text(guide,13,80,22,0,0,5)
        origin:ClearAnchors(); origin:SetAnchor(TOPLEFT,guide,CENTER,5,5)
        origin:SetText("0, 0"); origin:SetColor(.5,.9,1,1); origin:SetMouseEnabled(false)
        guide:SetHidden(true); self.editCenterGuides=guide
    end
    local function updateWidgetTitle(w)
        local name=widgetTitles[w.prefix]
        local visible=not not (A.editing and A.settings.enabled and name)
        if visible and not w.title then
            -- Lazy, reusable edit-only controls. They do not intercept clicks
            -- or require an update handler during normal gameplay.
            local title=UI.panel(w.window,174,22,0,0)
            title:SetMouseEnabled(false); title:SetDrawLevel(40)
            local bg=UI.texture(title,UI.path.."square.dds",174,22,0,0,41)
            bg:SetColor(0,0,0,.85); bg:SetMouseEnabled(false)
            local label=UI.text(title,16,174,22,0,0,42)
            label:SetText(tr(name)); label:SetMouseEnabled(false)
            w.title,w.titleText=title,label
        end
        if w.title then
            if w.titleVisible~=visible then
                w.titleVisible=visible; w.title:SetHidden(not visible)
            end
            if visible then
                -- At the top edge there is no room above the grid.
                local below=w.prefix~="setCooldown" and (A.settings[w.prefix.."Y"] or 0)<26
                if w.titleBelow~=below then
                    w.titleBelow=below; w.title:ClearAnchors()
                    if below then w.title:SetAnchor(TOP,w.window,BOTTOM,0,4)
                    else w.title:SetAnchor(BOTTOM,w.window,TOP,0,-4) end
                end
            end
        end
    end
    -- Selection: one module at a time, shown with a gold frame. Its center
    -- offset from the middle of the screen can be typed in the toolbar.
    local function selectionTarget(sel)
        if not sel then return end
        if sel.kind=="widget" then return sel.widget.window,widgetTitles[sel.widget.prefix] or sel.widget.prefix end
        local h=A.editHandles and A.editHandles[sel.part.name]
        return h and h.control,sel.part.name
    end
    local function wholeHud(sel)
        return sel and sel.kind=="part" and A.settings.moveTogether and not sel.part.independent
    end
    function A:RefreshEditReadout(force)
        if not self.editing or not self.editStatus then return end
        local sel=self.editSelected
        local target,name=selectionTarget(sel)
        if not target or target:IsHidden() then
            if sel then self:SelectEdit(nil) end
            return
        end
        local x,y=centerOffset(target)
        if not x then return end
        for _,pair in ipairs({{self.editX,x},{self.editY,y}}) do
            local box,value=pair[1],pair[2]
            if box and (force or not (box.HasFocus and box:HasFocus())) then
                local text=tostring(value)
                if box:GetText()~=text then box:SetText(text) end
            end
        end
        local label=string.format(tr("Selected: %s"),tr(name))..(wholeHud(sel) and "  ("..tr("whole HUD moves").. ")" or "")
        if label~=self.editCoordinateText then self.editCoordinateText=label; self.editStatus:SetText(label) end
    end
    function A:SelectEdit(sel)
        self.editSelected=sel
        self.editCoordinateText=nil
        local target=selectionTarget(sel)
        local frame=self.editSelectionFrame
        if frame then
            frame:ClearAnchors()
            if target then
                frame:SetAnchor(TOPLEFT,target,TOPLEFT,-4,-4)
                frame:SetAnchor(BOTTOMRIGHT,target,BOTTOMRIGHT,4,4)
            end
            frame:SetHidden(not target)
        end
        for name,h in pairs(self.editHandles or {}) do
            local on=sel and sel.kind=="part" and sel.part.name==name
            h.border:SetColor(on and 1 or 1,on and .78 or 1,on and .3 or 1,on and 1 or .55)
            h.label:SetColor(on and 1 or 1,on and .84 or 1,on and .45 or 1,1)
        end
        for _,box in ipairs({self.editX,self.editY}) do
            if box and not target then box:SetText("") end
        end
        if not target and self.editStatus then self.editStatus:SetText(tr("Click a box or widget to select it")) end
        self:RefreshEditReadout(true)
    end
    function A:ShowEditCoordinates() self:RefreshEditReadout() end
    local function clampWidget(p,x,y)
        if p=="setCooldown" then return math.max(-2500,math.min(2500,x)),math.max(-1500,math.min(1500,y)) end
        return math.max(-4000,math.min(0,x)),math.max(0,math.min(3000,y))
    end
    local function moveSelection(sel,dx,dy)
        local s=A.settings
        if sel.kind=="widget" then
            local w=sel.widget; local p=w.prefix
            s[p.."X"],s[p.."Y"]=clampWidget(p,s[p.."X"]+dx,s[p.."Y"]+dy)
            w.position(); updateWidgetTitle(w)
            return
        end
        local part=sel.part
        if wholeHud(sel) then s.x=math.floor(s.x+dx+.5); s.y=math.floor(s.y+dy+.5)
        else
            dx,dy=dx/s.scale,dy/s.scale
            s[part.x]=math.floor(s[part.x]+dx+.5); s[part.y]=math.floor(s[part.y]+dy+.5)
            if part.grid then
                for _,p in ipairs(parts) do if not p.grid and not p.attributeIndividual then
                    s[p.x]=math.floor(s[p.x]-dx+.5); s[p.y]=math.floor(s[p.y]-dy+.5)
                end end
            end
        end
        A:PositionElements(); A:UpdateEditHandles()
    end
    function A:ApplyEditCoordinates()
        local sel=self.editSelected
        local target=selectionTarget(sel)
        if not target then return end
        local tx,ty=tonumber(self.editX:GetText()),tonumber(self.editY:GetText())
        local cx,cy=centerOffset(target)
        -- "1e309" reads as infinity: only finite numbers, kept on the screen.
        local function finite(v) return v and v==v and v>-math.huge and v<math.huge end
        if not finite(tx) or not finite(ty) or not cx then self:RefreshEditReadout(true); return end
        local w=GuiRoot.GetWidth and tonumber(GuiRoot:GetWidth()) or 0
        local h=GuiRoot.GetHeight and tonumber(GuiRoot:GetHeight()) or 0
        local halfW=(w>0 and w or 3840)/2; local halfH=(h>0 and h or 2160)/2
        tx=math.floor(math.max(-halfW,math.min(halfW,tx))+.5)
        ty=math.floor(math.max(-halfH,math.min(halfH,ty))+.5)
        if tx~=cx or ty~=cy then moveSelection(sel,tx-cx,ty-cy) end
        -- Anchors settle on the next frame; the readout refreshes then.
        self.editReadoutAt=0
    end
    function A:ResetEditSelection()
        local sel=self.editSelected
        if not sel then return end
        local s=self.settings
        if sel.kind=="widget" then
            local p=sel.widget.prefix
            s[p.."X"],s[p.."Y"]=self:DefaultSetting(p.."X"),self:DefaultSetting(p.."Y")
            sel.widget.position(); updateWidgetTitle(sel.widget)
        elseif wholeHud(sel) then s.x,s.y=0,-70
        else
            local part=sel.part
            if part.grid then
                local x,y=self:DefaultSetting("gridX"),self:DefaultSetting("gridY")
                local dx,dy=x-s.gridX,y-s.gridY
                s.gridX,s.gridY=x,y
                for _,p in ipairs(parts) do if not p.grid and not p.attributeIndividual then s[p.x]=s[p.x]-dx; s[p.y]=s[p.y]-dy end end
            elseif part.name=="Attributes" then
                s.attrX,s.attrY=self:DefaultSetting("attrX"),self:DefaultSetting("attrY")
                if s.attrLayout=="Stacked" then s.attrX,s.attrY=-245,-30 end
            else s[part.x],s[part.y]=self:DefaultSetting(part.x),self:DefaultSetting(part.y) end
        end
        self:PositionElements(); self:UpdateEditHandles()
        self.editReadoutAt=0
    end
    function A:WidgetDragAllowed(prefix)
        local hud=SCENE_MANAGER:IsShowing("hud") or SCENE_MANAGER:IsShowing("hudui")
        local cursor=SCENE_MANAGER:IsShowing("hudui") or (IsGameCameraUIModeActive and IsGameCameraUIModeActive())
        return self.settings.enabled and (self.editing or (hud and cursor and not self.settings[prefix.."Locked"])) and not (self.IsNativeHudEditorOpen and self:IsNativeHudEditorOpen())
    end
    function A:BindWidgetDrag(window,prefix,position)
        local w={window=window,prefix=prefix,position=position}; self.widgetWindows[prefix]=w
        window:SetHandler("OnMouseDown",function(_,button)
            if (not MOUSE_BUTTON_INDEX_LEFT or button==MOUSE_BUTTON_INDEX_LEFT) and self:WidgetDragAllowed(prefix) and GetUIMousePosition then
                self.drag=nil; local x,y=GetUIMousePosition(); local s=self.settings
                self.widgetDrag={widget=w,x=x,y=y,startX=s[prefix.."X"],startY=s[prefix.."Y"]}
                if self.editing then self:SelectEdit({kind="widget",widget=w}) end
            end
        end)
        window:SetHandler("OnMouseUp",function() if self.widgetDrag and self.widgetDrag.widget==w then self:RenderWidgetDrag(true); self.widgetDrag=nil end end)
        window:SetHandler("OnHide",function() if self.widgetDrag and self.widgetDrag.widget==w then self.widgetDrag=nil end end)
        self:SyncWidgetDrag()
    end
    function A:SyncWidgetDrag()
        for prefix,w in pairs(self.widgetWindows) do
            local allow=not not self:WidgetDragAllowed(prefix)
            if w.mouse~=allow then w.mouse=allow; w.window:SetMouseEnabled(allow) end
            if not allow and self.widgetDrag and self.widgetDrag.widget==w then self.widgetDrag=nil end
            if self.editing or w.titleVisible then updateWidgetTitle(w) end
        end
    end
    function A:RenderWidgetDrag(released)
        local drag=self.widgetDrag; if not drag then return end
        local w=drag.widget; local p=w.prefix
        if not self:WidgetDragAllowed(p) then self.widgetDrag=nil; return end
        local x,y=GetUIMousePosition(); local s=self.settings
        local dx,dy=x-drag.x,y-drag.y
        if self.editing then
            if s.editAxis=="Horizontal" then dy=0 elseif s.editAxis=="Vertical" then dx=0 end
            dx,dy=snap(dx,s.editSnap),snap(dy,s.editSnap)
        end
        local nx,ny=drag.startX+dx,drag.startY+dy
        if p=="setCooldown" then nx=math.max(-2500,math.min(2500,nx)); ny=math.max(-1500,math.min(1500,ny))
        else nx=math.max(-4000,math.min(0,nx)); ny=math.max(0,math.min(3000,ny)) end
        if nx~=s[p.."X"] or ny~=s[p.."Y"] then
            s[p.."X"],s[p.."Y"]=nx,ny; w.position()
            if self.editing then updateWidgetTitle(w) end
        end
        if self.editing then self:RefreshEditReadout() end
        if released or (IsMouseButtonDown and MOUSE_BUTTON_INDEX_LEFT and not IsMouseButtonDown(MOUSE_BUTTON_INDEX_LEFT)) then self.widgetDrag=nil end
    end
    function A:BuildEditControls()
        if self.editHandles then return end
        self.editHandles={}
        buildCenterGuides(self)
        for _,part in ipairs(parts) do
            local descriptor=part
            local c=UI.panel(self.root,100,50,0,0)
            c:SetDrawTier(DT_HIGH); c:SetDrawLevel(30); c:SetMouseEnabled(true)
            local border=UI.texture(c,UI.path.."editframe.dds",100,50,0,0,31)
            local label=UI.text(c,14,120,20,0,-20,32)
            label:SetText(tr(part.name))
            c:SetHidden(true)
            c:SetHandler("OnMouseDown",function(_,button)
                if self.editing and (not MOUSE_BUTTON_INDEX_LEFT or button==MOUSE_BUTTON_INDEX_LEFT) then
                    self:SelectEdit({kind="part",part=descriptor})
                    self:StartDrag(descriptor)
                end
            end)
            c:SetHandler("OnMouseUp",function() self:EndDrag() end)
            self.editHandles[part.name]={control=c,border=border,label=label}
        end
        local bar=WM:CreateTopLevelWindow("ZeraUIEditToolbar")
        bar:SetDimensions(560,150); bar:SetAnchor(TOP,GuiRoot,TOP,0,90)
        bar:SetDrawTier(DT_HIGH); bar:SetMouseEnabled(true); bar:SetMovable(true); bar:SetClampedToScreen(true)
        UI.texture(bar,UI.path.."castbase.dds",560,150,0,0,0)
        local title=UI.text(bar,18,556,27,2,2,5); title:SetText(tr("ZERA UI — EDIT MODE"))
        self.editStatus=UI.text(bar,14,550,24,5,29,5)
        local function button(name,x,y,width,fn)
            local b=WM:CreateControl(nil,bar,CT_BUTTON)
            UI.place(b,width,31,x,y,bar)
            b:SetFont("$(BOLD_FONT)|15|thick-outline")
            b:SetNormalTexture(UI.path.."square.dds"); b:SetMouseOverTexture(UI.path.."frame.dds")
            b:SetPressedTexture(UI.path.."square.dds"); b:SetText(tr(name)); b:SetMouseEnabled(true)
            b:SetHandler("OnClicked",fn)
            return b
        end
        local function coordinate(name,x)
            local l=UI.text(bar,16,24,31,x,60,5); l:SetText(name)
            -- ESO's own edit template: reliable focus, caret and typing.
            local bg=WM:CreateControl(nil,bar,CT_BACKDROP)
            bg:SetDimensions(86,31); bg:SetAnchor(TOPLEFT,bar,TOPLEFT,x+26,60)
            bg:SetCenterColor(0,0,0,.85); bg:SetEdgeColor(.62,.49,.25,1); bg:SetEdgeTexture("",1,1,1)
            local box
            if WM.CreateControlFromVirtual then
                local ok,created=pcall(WM.CreateControlFromVirtual,WM,nil,bg,"ZO_DefaultEditForBackdrop")
                if ok then box=created end
            end
            if not box then
                box=WM:CreateControl(nil,bg,CT_EDITBOX)
                box:SetAnchor(TOPLEFT,bg,TOPLEFT,6,4); box:SetAnchor(BOTTOMRIGHT,bg,BOTTOMRIGHT,-6,-4)
            end
            box:SetFont("$(BOLD_FONT)|$(KB_16)|soft-shadow-thick"); box:SetMaxInputChars(6)
            box:SetMouseEnabled(true)
            box:SetHandler("OnMouseDown",function(c) if not c:HasFocus() then c:TakeFocus() end end)
            box:SetHandler("OnEnter",function(c) c:LoseFocus(); self:ApplyEditCoordinates() end)
            box:SetHandler("OnEscape",function(c) c:LoseFocus(); self:RefreshEditReadout(true) end)
            box:SetHandler("OnTab",function() if box==self.editX and self.editY then self.editY:TakeFocus() else box:LoseFocus(); self:ApplyEditCoordinates() end end)
            box:SetHandler("OnFocusGained",function() bg:SetEdgeColor(1,.86,.5,1) end)
            box:SetHandler("OnFocusLost",function() bg:SetEdgeColor(.62,.49,.25,1) end)
            return box
        end
        self.editX=coordinate("X",8)
        self.editY=coordinate("Y",126)
        button("Apply",246,60,90,function() self:ApplyEditCoordinates() end)
        button("Reset selected",344,60,208,function() self:EndDrag(); self:ResetEditSelection() end)
        self.editLinkButton=button("Move together",8,104,170,function()
            self:EndDrag(); self.settings.moveTogether=not self.settings.moveTogether; self:UpdateEditHandles(); self:RefreshEditReadout(true)
        end)
        self.editResetAll=button("Reset all",186,104,170,function()
            self:EndDrag()
            local now=GetFrameTimeMilliseconds()
            if not self.editResetArmed or now-self.editResetArmed>3000 then
                self.editResetArmed=now; self.editResetAll:SetText(tr("Click again to confirm")); return
            end
            self.editResetArmed=nil; self.editResetAll:SetText(tr("Reset all"))
            for _,key in ipairs(keys) do self.settings[key]=self:DefaultSetting(key) end
            for _,w in pairs(self.widgetWindows) do w.position() end
            self:ResetAttributePositions()
            self:PositionElements(); self:UpdateEditHandles(); self.editReadoutAt=0
        end)
        button("Cancel",364,104,90,function() self:FinishEdit(false) end)
        button("Save",462,104,90,function() self:FinishEdit(true) end)
        local holder=WM:CreateTopLevelWindow("ZeraUIEditSelection")
        holder:SetDrawTier(DT_HIGH); holder:SetMouseEnabled(false)
        holder:SetAnchor(TOPLEFT,GuiRoot,TOPLEFT,0,0); holder:SetDimensions(1,1)
        -- Four solid edges and a faint fill, all plain backdrop centers.
        local frame=WM:CreateControl(nil,holder,CT_CONTROL)
        frame:SetMouseEnabled(false)
        local function edge(p1,p2,x1,y1,x2,y2,w,h,alpha)
            local e=WM:CreateControl(nil,frame,CT_BACKDROP)
            e:SetMouseEnabled(false); e:SetDrawLayer(DL_OVERLAY or DL_CONTROLS); e:SetDrawLevel(50)
            e:SetEdgeColor(0,0,0,0); e:SetCenterColor(1,.78,.3,alpha or 1)
            e:SetAnchor(p1,frame,p1,x1,y1); e:SetAnchor(p2,frame,p2,x2,y2)
            if w then e:SetWidth(w) end; if h then e:SetHeight(h) end
        end
        edge(TOPLEFT,BOTTOMRIGHT,0,0,0,0,nil,nil,.08)
        edge(TOPLEFT,TOPRIGHT,0,0,0,0,nil,2)
        edge(BOTTOMLEFT,BOTTOMRIGHT,0,0,0,0,nil,2)
        edge(TOPLEFT,BOTTOMLEFT,0,0,0,0,2,nil)
        edge(TOPRIGHT,BOTTOMRIGHT,0,0,0,0,2,nil)
        frame:SetHidden(true)
        self.editSelectionFrame=frame
        bar:SetHidden(true); self.editToolbar=bar
    end
    function A:UpdateEditHandles()
        if not self.editing then return end
        local s=self.settings
        local width=5*s.skillSize+4*s.gapX
        local height=2*s.skillSize+s.gapY
        local left=111+(328-width)/2+s.gridX
        local top=36+s.gridY
        local geometry={
            ["Action bar"]={left,top,width,height+20},
            ["Ultimate"]={left+width+17+s.ultX,top+(height-82)/2+s.ultY,150*s.ultScale,111*s.ultScale},
            ["Potion"]={left-95+s.quickX,top+(height-80)/2+s.quickY,80*s.quickScale,100*s.quickScale},
            ["Cast bar"]={left+width/2-164+s.castX,top-55+s.castY,328*s.castScale,31*s.castScale},
            ["Synergy"]={left+width/2-100+s.synergyX,top+height+12+s.synergyY,200*s.synergyScale,88*s.synergyScale},
        }
        for name,g in pairs(self:AttributeGeometry()) do geometry[name]=g end
        for name,h in pairs(self.editHandles) do
            local g=geometry[name]; UI.reposition(h.control,self.root,g[1],g[2])
            h.control:SetDimensions(g[3],g[4]); h.border:SetDimensions(g[3],g[4])
            h.label:SetWidth(math.max(90,g[3])); local attr=name=="Attributes" or name=="Health" or name=="Magicka" or name=="Stamina"
            h.control:SetHidden(attr and (not self.attrOwned or (name=="Attributes" and s.attrSplit) or (name~="Attributes" and not s.attrSplit)))
        end
        self.editLinkButton:SetText(tr(s.moveTogether and "Move together: ON" or "Move together: OFF"))
        if not self.editSelected then self.editStatus:SetText(string.format(tr("Click a box or widget to select it  •  Snap %d px"),s.editSnap)) end
    end
    function A:StartDrag(part)
        if not self.editing or not GetUIMousePosition then return end
        local x,y=GetUIMousePosition()
        self.drag={part=part,x=x,y=y,origin=snapshot(self.settings),linked=self.settings.moveTogether and not part.independent}
        self:RefreshEditReadout()
    end
    function A:RenderEdit()
        local now=GetFrameTimeMilliseconds()
        if self.editSelected and (not self.editReadoutAt or now-self.editReadoutAt>=100) then
            self.editReadoutAt=now; self:RefreshEditReadout()
        end
        if not self.drag then return end
        if IsMouseButtonDown and MOUSE_BUTTON_INDEX_LEFT and not IsMouseButtonDown(MOUSE_BUTTON_INDEX_LEFT) then self:EndDrag(); return end
        local d=self.drag; local s=self.settings
        local x,y=GetUIMousePosition()
        local dx,dy=x-d.x,y-d.y
        if s.editAxis=="Horizontal" then dy=0 elseif s.editAxis=="Vertical" then dx=0 end
        if not d.linked then dx=dx/s.scale; dy=dy/s.scale end
        dx,dy=snap(dx,s.editSnap),snap(dy,s.editSnap)
        if d.dx==dx and d.dy==dy then return end
        d.dx,d.dy=dx,dy
        restore(s,d.origin)
        if d.linked then s.x=s.x+dx; s.y=s.y+dy
        else
            local part=d.part
            s[part.x]=s[part.x]+dx; s[part.y]=s[part.y]+dy
            -- The other element anchors follow the skill grid by design.
            -- Counter-offset them when only the grid should move.
            if part.grid then
                for _,p in ipairs(parts) do if not p.grid and not p.attributeIndividual then
                    s[p.x]=s[p.x]-dx; s[p.y]=s[p.y]-dy
                end end
            end
        end
        self:PositionElements(); self:UpdateEditHandles()
        self:RefreshEditReadout()
    end
    function A:EndDrag()
        self.drag=nil
        self:UpdateEditHandles()
    end
    function A:BeginEdit()
        if self.editing then return end
        if self:IsNativeHudEditorOpen() then d("Zera UI: exit ESO's HUD editor first."); return end
        if IsUnitInCombat and IsUnitInCombat("player") then d("Zera UI: leave combat before editing the HUD."); return end
        if self.CloseTrackMenu then self:CloseTrackMenu() end
        if self.ClosePAEditor then self:ClosePAEditor() end
        self:BuildEditControls()
        self.editOriginal=snapshot(self.settings)
        self.editPreview=not not self.preview
        self.editing=true
        self.editSelection=nil; self.editCoordinateText=nil
        self.editResetArmed=nil; self.editResetAll:SetText(tr("Reset all"))
        self:SelectEdit(nil)
        self.editCenterGuides:SetHidden(false)
        if not self.preview then self:Command("preview") end
        self:ApplyVisibility() -- show sample widgets even with no target/equipped proc
        self.editToolbar:SetHidden(false)
        self:UpdateEditHandles()
        -- Exit the Settings scene into the game's cursor-mode HUD.
        self:EnterEditorInput()
    end
    function A:FinishEdit(save,nativeTakeover)
        if not self.editing then return end
        self.drag=nil
        self.widgetDrag=nil
        if not save then restore(self.settings,self.editOriginal) end
        self.editing=false; self.editOriginal=nil
        self.editSelection=nil; self.editCoordinateText=nil
        self:SelectEdit(nil)
        if self.editX then self.editX:LoseFocus(); self.editY:LoseFocus() end
        self.editCenterGuides:SetHidden(true)
        for _,h in pairs(self.editHandles) do h.control:SetHidden(true) end
        self.editToolbar:SetHidden(true)
        local wasPreview=self.editPreview; self.editPreview=nil
        if (not not self.preview)~=wasPreview then self:Command("preview") end
        self:ApplySettings()
        if nativeTakeover then return end
        if self.ReleaseEditorInput then self:ReleaseEditorInput()
        elseif SetGameCameraUIMode then pcall(SetGameCameraUIMode,false) end
    end
end
