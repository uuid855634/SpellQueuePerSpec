SpellQueuePerSpecDB = SpellQueuePerSpecDB or {}

local frame = CreateFrame("Frame")

local function GetSpecID()
    local specIndex = GetSpecialization()
    if not specIndex then return nil end
    return select(1, GetSpecializationInfo(specIndex))
end

local function GetClassFile()
    local _, classFile = UnitClass("player")
    return classFile
end

local function Print(msg)
    print("|cff00ff00[SQPS]|r " .. msg)
end

local DEFAULT_VALUE = 400

-- 防重复缓存
local lastValue = nil
local lastSpecID = nil

local function ApplySetting(showMsg)
    if not SpellQueuePerSpecDB.enabled then return end

    local classFile = GetClassFile()
    local specID = GetSpecID()
    if not specID then return end

    local value = DEFAULT_VALUE
    local hasSavedValue = false

    if SpellQueuePerSpecDB[classFile]
        and SpellQueuePerSpecDB[classFile][specID] then

        value = SpellQueuePerSpecDB[classFile][specID]
        hasSavedValue = true
    end

    -- 防止重复触发
    if lastSpecID == specID and lastValue == value then
        return
    end

    lastSpecID = specID
    lastValue = value

    SetCVar("SpellQueueWindow", value)

    if showMsg then
        if not hasSavedValue and value == DEFAULT_VALUE then
            Print("No saved value. Using default = 400")
        else
            Print("Applied SpellQueueWindow = " .. value)
        end
    end
end

local function InitDB()
    if SpellQueuePerSpecDB.enabled == nil then
        SpellQueuePerSpecDB.enabled = true
    end
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")

frame:SetScript("OnEvent", function(self, event, arg1)

    if event == "PLAYER_LOGIN" then
        InitDB()
        ApplySetting(true)

    elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
        if arg1 == "player" then
            ApplySetting(true)
        end
    end
end)

SLASH_SpellQueuePerSpec1 = "/sqps"

SlashCmdList["SpellQueuePerSpec"] = function(msg)

    msg = msg:lower()

    if msg == "on" then
        SpellQueuePerSpecDB.enabled = true
        Print("Enabled")
        ApplySetting(true)
        return
    end

    if msg == "off" then
        SpellQueuePerSpecDB.enabled = false
        Print("Disabled")
        return
    end

    local value = tonumber(msg)
    if value then

        local classFile = GetClassFile()
        local specID = GetSpecID()

        if not specID then
            Print("No specialization detected.")
            return
        end

        SpellQueuePerSpecDB[classFile] = SpellQueuePerSpecDB[classFile] or {}
        SpellQueuePerSpecDB[classFile][specID] = value

        lastValue = nil -- 强制重新应用

        SetCVar("SpellQueueWindow", value)

        local actual = tonumber(GetCVar("SpellQueueWindow"))

        if actual ~= value then
            Print("Requested = " .. value .. " (Clamped to " .. actual .. ")")
        else
            Print("Set SpellQueueWindow = " .. actual)
        end

        return
    end

    Print("Usage:")
    Print("/sqps 200  - Set current spec value")
    Print("/sqps on   - Enable")
    Print("/sqps off  - Disable")
end