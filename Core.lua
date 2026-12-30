local A = { catalog = MountnPetAtlasData, byID = {}, known = {}, extra = {} }
MountnPetAtlas = A
local function index(row)
    A.byID[row[1]] = row
    row.search = string.lower(table.concat(row, " ", 1, 10))
end
for _, row in ipairs(A.catalog) do index(row) end

-- Use client texture names directly, even before the spell or item cache is warm.
local function usable(path)
    return type(path)=="string" and path~="" and path
end
function A.iconPath(row)
    if usable(row[11]) then return "Interface\\Icons\\"..row[11] end
    local _,_,spellIcon=GetSpellInfo(row[1])
    return usable(A.known[row[1]]) or usable(spellIcon) or "Interface\\Icons\\INV_Misc_QuestionMark"
end

function A.scan()
    local known, extra, tally = {}, {}, {M=0, P=0}
    for kind, token in pairs({M="MOUNT", P="CRITTER"}) do
        for i=1, GetNumCompanions(token) or 0 do
            local _, name, spell, icon = GetCompanionInfo(token, i)
            if spell and spell > 0 and not known[spell] then
                known[spell] = icon or true
                tally[kind] = tally[kind]+1
                if not A.byID[spell] then
                    local row = {spell, kind, GetSpellInfo(spell) or name or ("Spell "..spell),
                        "Learned", "From your companion journal",
                        "The client reports this spell as learned. No source is recorded for this ID.",
                        "", "", "", "Journal"}
                    row.search = string.lower(table.concat(row, " ", 1, 10))
                    extra[#extra+1] = row
                end
            end
        end
    end
    A.known, A.extra, A.tally = known, extra, tally
end

function A.filter(kind, status, evidence, query, nearby)
    local list, total, owned = {}, 0, 0
    local zone = string.lower(GetRealZoneText() or "")
    local sub = string.lower(GetSubZoneText() or "")
    local function matches(r)
        if kind ~= "All" and r[2] ~= kind then return end
        if evidence ~= "All" and evidence ~= r[10] then return end
        if nearby and not ((zone ~= "" and r.search:find(zone,1,true)) or
            (sub ~= "" and r.search:find(sub,1,true))) then return end
        for word in string.lower(query):gmatch("%S+") do
            if not r.search:find(word,1,true) then return end
        end
        local has = A.known[r[1]]
        total = total+1
        if has then owned = owned+1 end
        if status=="Missing" and has or status=="Owned" and not has then return end
        if A.db.hideOwned and has and status~="Owned" then return end
        if status=="Hunt list" and not A.db.pins[r[1]] then return end
        list[#list+1] = r
    end
    for _,r in ipairs(A.catalog) do matches(r) end
    for _,r in ipairs(A.extra) do matches(r) end
    table.sort(list,function(a,b)
        if A.db.order=="Missing first" or A.db.order=="Owned first" then
            local x,y=not not A.known[a[1]],not not A.known[b[1]]
            if x~=y then return x==(A.db.order=="Owned first") end
        end
        if a[3] == b[3] then return a[1] < b[1] end
        return a[3] < b[3]
    end)
    return list, owned, total
end

local events = CreateFrame("Frame")
for _,e in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","COMPANION_LEARNED",
    "COMPANION_UPDATE","ZONE_CHANGED","ZONE_CHANGED_INDOORS","ZONE_CHANGED_NEW_AREA"}) do
    events:RegisterEvent(e)
end
local delay
events:SetScript("OnEvent",function(self,e)
    if e=="PLAYER_LOGIN" then
        MountnPetAtlasDB = MountnPetAtlasDB or {}
        A.db = MountnPetAtlasDB
        A.db.pins = A.db.pins or {}
        A.scan()
        print("|cffffce72Mount'n'Pet Atlas|r   /mpa to open   /mpa here for local farms")
    elseif A.window and A.window:IsShown() then
        delay = 0.35
        self:SetScript("OnUpdate",function(frame,elapsed)
            delay = delay-elapsed
            if delay<=0 then
                frame:SetScript("OnUpdate",nil)
                A.scan()
                A.refresh()
            end
        end)
    end
end)

SLASH_MOUNTNPETATLAS1 = "/mpa"
SLASH_MOUNTNPETATLAS2 = "/mountnpetatlas"
SlashCmdList.MOUNTNPETATLAS = function(msg)
    msg = (msg or ""):match("^%s*(.-)%s*$")
    if A.lootCommand(msg:lower()) then return end
    if msg=="" and A.window and A.window:IsShown() then A.window:Hide() return end
    if not A.window then A.create() end
    A.scan()
    A.window:Show()
    A.open(msg)
end
