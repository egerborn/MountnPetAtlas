local A = MountnPetAtlas
local gold, white, dim, green = "ffd481","fff4db","b2bcca","74e2b9"
local function tint(c,s) return "|cff"..c..s.."|r" end
local function rect(p,x,y,w,h,r,g,b)
    local t=p:CreateTexture(nil,"BACKGROUND")
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    t:SetTexture(r,g,b,1)
    return t
end
local function label(p,x,y,width,font)
    local t=p:CreateFontString(nil,"OVERLAY",font or "GameFontNormal")
    t:SetPoint("TOPLEFT",x,-y)
    t:SetWidth(width)
    t:SetJustifyH("LEFT")
    t:SetJustifyV("TOP")
    t:SetTextColor(1,1,1)
    return t
end
local function button(p,x,y,w,text,click)
    local b=CreateFrame("Button",nil,p,"UIPanelButtonTemplate")
    b:SetSize(w,24)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetText(text)
    b:SetScript("OnClick",click)
    return b
end
-- Keep icons above the opaque row fills regardless of texture batching order.
local function artwork(parent,x,y,size)
    local icon=parent:CreateTexture(nil,"ARTWORK")
    icon:SetPoint("TOPLEFT",x,-y)
    icon:SetSize(size,size)
    return icon
end
local notes={
    Ebonhold="Ebonhold database  /  Listed costs and rates may vary by mode or patch.",
    Wrath="Wrath lead  /  This source is unconfirmed on Ebonhold.",
    Special="Special reward  /  Availability on this realm is unknown.",
    Journal="Learned spell  /  Found in your character's journal."
}

function A.create()
    local f=CreateFrame("Frame","MountnPetAtlasWindow",UIParent)
    A.window=f
    f:SetSize(800,620)
    f:SetScale(math.min(1,UIParent:GetWidth()/810,UIParent:GetHeight()/630))
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize=16,insets={left=4,right=4,top=4,bottom=4}})
    f:SetBackdropColor(.045,.065,.09,.99)
    f:SetBackdropBorderColor(.85,.69,.38,1)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    table.insert(UISpecialFrames,"MountnPetAtlasWindow")
    local close=CreateFrame("Button",nil,f,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",-5,-5)
    label(f,20,16,315,"GameFontNormalLarge"):SetText(tint(gold,"Mount'n'Pet Atlas"))
    local tally=label(f,222,20,225)
    rect(f,16,46,768,1,.48,.38,.21)
    local box=CreateFrame("EditBox","MountnPetAtlasSearch",f,"InputBoxTemplate")
    box:SetSize(212,24)
    box:SetPoint("TOPLEFT",27,-57)
    box:SetAutoFocus(false)
    box:SetMaxLetters(80)
    box:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
    box:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)
    local hint=label(f,28,63,208,"GameFontHighlightSmall")
    hint:SetText(tint(dim,"Search name, zone, NPC or ID"))
    local page,selected,near,limit=1,nil,false,9
    local kind,state,scope="All","All","Ebonhold"
    local function restart()
        page,selected=1,nil
        A.refresh()
    end
    local function cycle(x,w,options,change)
        return button(f,x,57,w,"",function(self,mouse)
            local step=IsShiftKeyDown() and -1 or 1
            change(options,step)
            restart()
        end)
    end
    local function nextValue(t,s,v)
        for i,k in ipairs(t) do if k==v then return t[(i-1+s)%#t+1] end end
    end
    local order=button(f,453,12,153,"",function()
        A.db.order=nextValue({"Name","Missing first","Owned first"},1,A.db.order or "Name")
        restart()
    end)
    local hide=button(f,609,12,142,"",function()
        A.db.hideOwned=not A.db.hideOwned
        if state=="Owned" or state=="Missing" then state="All" end
        restart()
    end)
    local tab=cycle(250,102,{"All","M","P"},function(t,s) kind=nextValue(t,s,kind) end)
    local status=cycle(355,102,{"All","Missing","Owned","Hunt list"},function(t,s)
        state=nextValue(t,s,state)
        if state=="Hunt list" or state=="Owned" then scope="All" end
        if state=="Owned" then A.db.hideOwned=false end
    end)
    local source=cycle(460,124,{"Ebonhold","Wrath","Special","Journal","All"},function(t,s) scope=nextValue(t,s,scope) end)
    local here=button(f,587,57,99,"Nearby",function() near=not near restart() end)
    button(f,689,57,92,"Reset",function() A.open("reset") end)
    local progress=label(f,19,94,445,"GameFontHighlightSmall")
    label(f,467,94,313,"GameFontHighlightSmall"):SetText(tint(dim,"TomTom pin and waystone travel are separate"))
    rect(f,459,112,1,488,.27,.28,.29)
    local detail=CreateFrame("Frame",nil,f)
    detail:SetSize(303,486)
    detail:SetPoint("TOPLEFT",473,-115)
    local pic=artwork(detail,0,1,44)
    local name=label(detail,55,1,243,"GameFontNormalLarge")
    local meta=label(detail,0,53,300)
    local dest=label(detail,0,80,300)
    local body=label(detail,0,129,300,"GameFontHighlight")
    local item=label(detail,0,277,300,"GameFontHighlightSmall")
    local proof=label(detail,0,328,300,"GameFontHighlightSmall")
    local pin=button(detail,0,459,148,"",function()
        if selected then
            A.db.pins[selected]=not A.db.pins[selected] or nil
            A.refresh()
        end
    end)
    local coords=label(detail,0,366,302,"GameFontHighlightSmall")
    local waypoint=button(detail,155,459,145,"Set waypoint",function() A.navigate(selected) end)
    local travelName=label(detail,0,404,302,"GameFontHighlightSmall")
    local travelInfo=label(detail,0,432,180,"GameFontHighlightSmall")
    local teleport=button(detail,188,425,112,"Teleport",function() end)
    A.bindTravel(teleport,travelName,travelInfo)
    local function show(r)
        if not r then detail:Hide() return end
        detail:Show()
        selected=r[1]
        teleport:SelectTarget(selected)
        coords:SetText(tint(green,A.routeText(selected)))
        if A.destination(selected) then waypoint:Enable() else waypoint:Disable() end
        pic:SetTexture(A.iconPath(r))
        name:SetText(tint(gold,r[3]))
        meta:SetText(tint(A.known[selected] and green or dim,A.known[selected] and "Owned" or "Missing")..
            "   /   "..r[4]..(r[9]~="" and "   /   "..r[9] or ""))
        dest:SetText(tint(green,r[5]))
        body:SetText(r[6])
        item:SetText(tint(dim,(r[8]~="" and r[8].."\n" or "").."Spell "..r[1]..(r[7]~="" and "    Item "..r[7] or "")))
        proof:SetText(tint(gold,notes[r[10]]))
        pin:SetText(A.db.pins[selected] and "Remove from list" or "Add to hunt list")
    end
    local rows={}
    local empty=label(f,30,162,394)
    empty:SetText(tint(dim,"No matches. Try Reset or choose All sources."))
    for i=1,limit do
        local b=CreateFrame("Button",nil,f)
        rows[i]=b
        b:SetSize(432,39)
        b:SetPoint("TOPLEFT",16,-112-40*(i-1))
        b.bg=rect(b,0,0,432,39,.09,.12,.15)
        b.icon=artwork(b,6,4,31)
        b.title=label(b,46,5,303)
        b.zone=label(b,46,22,374,"GameFontHighlightSmall")
        b.zone:SetHeight(13)
        b.state=label(b,360,5,70,"GameFontHighlightSmall")
        b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
        b:SetScript("OnClick",function(self)
            selected=self.id
            A.refresh()
        end)
    end
    label(f,20,527,427,"GameFontHighlightSmall"):SetText(tint(dim,"Sort and Hide owned are saved per character."))
    local counter=label(f,193,493,103)
    local function turn(step)
        page=page+step
        selected=nil
        A.refresh()
    end
    local prev=button(f,16,486,100,"< Previous",function() turn(-1) end)
    local after=button(f,348,486,100,"Next >",function() turn(1) end)
    f:EnableMouseWheel(true)
    f:SetScript("OnMouseWheel",function(_,d) turn(d>0 and -1 or 1) end)
    function A.refresh()
        local q=box:GetText() or ""
        if q=="" then hint:Show() else hint:Hide() end
        local list,owned,total=A.filter(kind,state,scope,q,near)
        local pages=math.max(1,math.ceil(#list/limit))
        page=math.max(1,math.min(page,pages))
        if page>1 then prev:Enable() else prev:Disable() end
        if page<pages then after:Enable() else after:Disable() end
        counter:SetText(page.."  /  "..pages)
        tally:SetText(tint(green,A.tally.M.." mounts     "..A.tally.P.." pets"))
        order:SetText("Sort: "..(A.db.order or "Name"))
        hide:SetText(A.db.hideOwned and "Hide owned: On" or "Hide owned: Off")
        tab:SetText(kind=="All" and "Both types" or kind=="M" and "Mounts" or "Pets")
        status:SetText(state=="All" and "All states" or state)
        source:SetText(scope=="All" and "All sources" or scope)
        here:SetText(near and "Local: on" or "Nearby")
        progress:SetText(tint(gold,#list.." results").."     "..owned.." / "..total.." learned"..(near and "    "..GetRealZoneText() or ""))
        if #list==0 then empty:Show() else empty:Hide() end
        local start=(page-1)*limit
        local choice=list[start+1]
        for i=1,limit do
            local r=list[start+i]
            if r and r[1]==selected then choice=r end
        end
        show(choice)
        for i,b in ipairs(rows) do
            local r=list[start+i]
            if r then
                b:Show()
                b.id=r[1]
                b.icon:SetTexture(A.iconPath(r))
                b.title:SetText(tint(white,(A.db.pins[b.id] and "* " or "")..r[3]))
                b.zone:SetText(tint(dim,(r[2]=="M" and "Mount" or "Pet").."  /  "..r[4].."  /  "..r[5]))
                b.state:SetText(A.known[b.id] and tint(green,"Owned") or tint(dim,"Missing"))
                if selected==b.id then b.bg:SetTexture(.12,.26,.27,1)
                else b.bg:SetTexture(.085,.115,.15,1) end
            else b:Hide() end
        end
    end
    function A.open(msg)
        if msg~="" then
            local cmd=string.lower(msg)
            kind,state,scope,near="All","All","Ebonhold",cmd=="here"
            if cmd=="pins" then state,scope="Hunt list","All"
            elseif cmd=="owned" then state,scope="Owned","All" A.db.hideOwned=false
            elseif cmd=="reset" then A.db.hideOwned=false A.db.order="Name"
            elseif cmd=="missing" then state="Missing"
            elseif cmd~="reset" and not near then scope="All" box:SetText(msg) restart() return end
            box:SetText("")
            restart()
        else A.refresh() end
    end
    box:SetScript("OnTextChanged",restart)
    f:SetScript("OnHide",function() box:ClearFocus() end)
end
