local A = MountnPetAtlas
local collectibles, patterns, pending = {}, {}, {}
for _,row in ipairs(A.catalog) do
    for id in row[7]:gmatch("%d+") do collectibles[tonumber(id)] = row end
end

-- Match the client's localized personal-loot lines, including indexed placeholders.
local function addFormat(fmt)
    if not fmt or fmt=="" then return end
    local pattern = fmt:gsub("%%[0-9]+%$", "%%")
    pattern = pattern:gsub("([%^%$%(%)%.%[%]%*%+%-%?])", "%%%1")
    pattern = pattern:gsub("%%s", ".+"):gsub("%%d", "%%d+")
    patterns[#patterns+1] = "^"..pattern.."$"
end
addFormat(LOOT_ITEM_SELF or "You receive loot: %s.")
addFormat(LOOT_ITEM_SELF_MULTIPLE or "You receive loot: %sx%d.")

local toast = CreateFrame("Frame","MountnPetAtlasLoot",UIParent)
toast:SetSize(328,60)
toast:SetPoint("TOP",UIParent,"TOP",0,-115)
toast:SetFrameStrata("DIALOG")
toast:EnableMouse(false)
toast:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",
    edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,
    insets={left=3,right=3,top=3,bottom=3}})
toast:SetBackdropColor(.035,.06,.085,.96)
toast:SetBackdropBorderColor(.93,.73,.37,1)
local icon=toast:CreateTexture(nil,"ARTWORK")
icon:SetSize(38,38)
icon:SetPoint("LEFT",11,0)
icon:SetTexCoord(.07,.93,.07,.93)
local heading=toast:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
heading:SetPoint("TOPLEFT",60,-11)
heading:SetTextColor(.45,.90,.75)
local name=toast:CreateFontString(nil,"OVERLAY","GameFontHighlight")
name:SetPoint("TOPLEFT",60,-25)
name:SetWidth(256)
name:SetJustifyH("LEFT")
toast:Hide()

local elapsed=0
local function advance()
    local entry=table.remove(pending,1)
    if not entry then toast:Hide() return end
    local row=entry.row
    local itemIcon=GetItemIcon(entry.id)
    icon:SetTexture(type(itemIcon)=="string" and itemIcon~="" and itemIcon or A.iconPath(row))
    local text=row[2]=="M" and "Mount looted" or "Companion looted"
    if entry.preview then text="Preview  /  "..text
    elseif A.db.pins[row[1]] then text=text.."  /  Hunt list" end
    heading:SetText(text)
    name:SetText(entry.name or row[8])
    elapsed=0
    toast:SetAlpha(1)
    toast:Show()
end

local function enqueue(id,itemName,preview)
    pending[#pending+1]={id=id,row=collectibles[id],name=itemName,preview=preview}
    if not toast:IsShown() then advance() end
end

toast:SetScript("OnUpdate",function(self,dt)
    elapsed=elapsed+dt
    if elapsed>=4 then advance()
    elseif elapsed>3.5 then self:SetAlpha((4-elapsed)*2) end
end)
toast:RegisterEvent("CHAT_MSG_LOOT")
toast:SetScript("OnEvent",function(_,_,msg)
    if not A.db or A.db.muteLoot or not msg then return end
    local id=tonumber(msg:match("|Hitem:(%d+)"))
    if not collectibles[id] then return end
    for _,pattern in ipairs(patterns) do
        if msg:match(pattern) then
            enqueue(id,msg:match("|h%[(.-)%]|h"))
            return
        end
    end
end)

function A.lootCommand(cmd)
    if cmd=="test" then
        enqueue(32768,nil,true)
    elseif cmd=="alerts" then
        A.db.muteLoot=not A.db.muteLoot
        if A.db.muteLoot then pending={} toast:Hide() end
        print("|cffffce72Mount'n'Pet Atlas|r  Loot alerts "..(A.db.muteLoot and "off" or "on"))
    else return false end
    return true
end
