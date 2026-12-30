local A = MountnPetAtlas
local current
local function available()
    return TomTom and TomTom.GetCZ and TomTom.AddZWaypoint
end

function A.destination(id)
    local pair = A.routes[id]
    if pair then
        if pair[2] and UnitFactionGroup("player")=="Horde" then return pair[2] end
        return pair[1]
    end
end

function A.routeText(id)
    local p=A.destination(id)
    if not p then return "No fixed waypoint" end
    return string.format("%s   %.1f, %.1f",p[4],p[2],p[3])
end

function A.navigate(id)
    local p=A.destination(id)
    if not p then return end
    if not available() then
        print("Mount'n'Pet Atlas - Enable TomTom for directions. "..A.routeText(id))
        return
    end
    local c,z=TomTom:GetCZ(p[1])
    if not c or not z or z<1 then
        print("Mount'n'Pet Atlas - TomTom cannot resolve "..p[1]..". "..A.routeText(id))
        return
    end
    local title="Atlas - "..A.byID[id][3].." ("..p[4]..")"
    -- Only retire our own temporary pin. TomTom can also clear it on arrival.
    if current and TomTom.RemoveWaypoint then
        pcall(TomTom.RemoveWaypoint,TomTom,current)
        current=nil
    end
    local ok,uid=pcall(TomTom.AddZWaypoint,TomTom,c,z,p[2],p[3],title,
        false,true,true,nil,true,true)
    if ok and uid then
        current=uid
        print("|cff74e2b9TomTom|r  "..title.."  "..p[1].."  "..p[2]..", "..p[3])
    else
        print("Mount'n'Pet Atlas - Could not set waypoint. "..A.routeText(id))
    end
end
