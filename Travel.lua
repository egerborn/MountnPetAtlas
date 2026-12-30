local A = MountnPetAtlas
local byMap = {}
for _,bounds in pairs(A.travelMaps) do byMap[bounds[1]]=bounds end

-- Project zone-local points into the same coordinate system before comparing them.
local function project(b,x,y)
    return b[4]+x*(b[5]-b[4]), b[6]+y*(b[7]-b[6])
end

local function service()
    local s=ProjectEbonhold and ProjectEbonhold.CheckpointService
    if s and type(s.GetCheckpoints)=="function" and type(s.UseCheckpoint)=="function" then
        return s
    end
end

function A.nearestStone(spell)
    local p=A.destination(spell)
    local zone=p and A.travelMaps[p[1]]
    if not zone then return nil,"No mapped farm" end
    local s=service()
    if not s then return nil,"Waystone service unavailable" end
    local ok,points=pcall(s.GetCheckpoints)
    if not ok or type(points)~="table" then return nil,"Waiting for waystones" end
    local x,y=project(zone,p[2]/100,p[3]/100)
    local best,min
    for _,v in ipairs(points) do
        local b=byMap[v.mapId]
        if b and b[2]==v.serverMapId and b[3]==zone[3]
           and type(v.id)=="number" and v.id>0 and type(v.name)=="string"
           and type(v.x)=="number" and type(v.y)=="number"
           and v.x>=0 and v.x<=1 and v.y>=0 and v.y<=1 then
            local sx,sy=project(b,v.x,v.y)
            local d=(x-sx)^2+(y-sy)^2
            if not min or d<min or (d==min and v.unlocked and not best.unlocked) or (d==min and v.unlocked==best.unlocked and v.id<best.id) then
                best,min=v,d
            end
        end
    end
    if not best then return nil,"No waystone in this region" end
    return best,math.floor(math.sqrt(min)+0.5)
end

function A.bindTravel(button,name,info)
    local target,shown
    local timer,delay=0,0
    button:SetDisabledFontObject(GameFontDisable)
    local function state(enabled)
        if enabled then button:Enable() else button:Disable() end
        local tex=button:GetDisabledTexture()
        if tex then
            tex:SetDesaturated(true)
            tex:SetVertexColor(.65,.65,.65)
        end
    end
    local function refresh()
        local node,dist=A.nearestStone(target)
        shown=node and node.unlocked==true and node.id or nil
        button:SetText(node and not shown and "Locked" or "Teleport")
        if not node then
            name:SetText("|cffb2bcca"..dist.."|r")
            info:SetText("")
            state(false)
            return
        end
        name:SetText((shown and "|cffffd481" or "|ffaaaaaa")..node.name.."|r")
        if not shown then
            info:SetText("|ffaaaaaaWaystone  /  ~"..dist.." yd to farm|r")
            state(false)
            return
        end
        local reason
        if InCombatLockdown() or UnitAffectingCombat("player") then reason="In combat"
        elseif UnitIsDeadOrGhost("player") then reason="Player dead"
        elseif UnitInVehicle and UnitInVehicle("player") then reason="In vehicle"
        elseif UnitCastingInfo("player") or UnitChannelInfo("player") then reason="Casting"
        elseif delay>0 then reason="Travel requested" end
        info:SetText(reason or ("~"..dist.." yd to farm"..(node.viaGroup and " (group)" or "")))
        state(not reason)
        return not reason
    end
    function button:SelectTarget(spell)
        target=spell
        refresh()
    end
    button:SetScript("OnUpdate",function(_,dt)
        delay=math.max(0,delay-dt)
        timer=timer+dt
        if timer>=1 then timer=0 refresh() end
    end)
    button:SetScript("OnClick",function()
        -- Never substitute a different destination on the click that detected a change.
        local expected=shown
        if not refresh() or not expected then return end
        if expected~=shown then
            print("Mount'n'Pet Atlas - Waystone changed. Check the destination and click again.")
            return
        end
        local s=service()
        if not s then return end
        delay=2
        state(false)
        local ok=pcall(s.UseCheckpoint,expected)
        info:SetText(ok and "Travel requested" or "Travel unavailable")
    end)
end

