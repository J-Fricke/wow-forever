-- AudioToggle addon v1.2
-- Toggles between two audio output device/volume profiles
-- Profile 1: Headset (output device 1, default volume 0.05)
-- Profile 2: TV      (output device 2, default volume 0.30)

local ADDON_NAME = ...
local PREFIX = "|cFF87CEEB[AudioToggle]|r "

local PROFILES = {
    [1] = { name = "Headset", device = 1, defaultVolume = 0.05 },
    [2] = { name = "TV",      device = 2, defaultVolume = 0.30 },
}

local db -- set on ADDON_LOADED, once SavedVariables are available

local function Print(msg)
    print(PREFIX .. msg)
end

local function DeviceName(index)
    if Sound_GameSystem_GetOutputDriverNameByIndex then
        return Sound_GameSystem_GetOutputDriverNameByIndex(index) or ("Device " .. index)
    end
    return "Device " .. index
end

local function ShowStatus()
    local profile = PROFILES[db.profile]
    Print(string.format("%s (%s) - Volume: %.2f",
        profile.name, DeviceName(profile.device), db.volumes[db.profile]))
end

-- Apply the current profile: output device + master volume
local function ApplyProfile()
    local profile = PROFILES[db.profile]
    local currentDevice = tonumber(GetCVar("Sound_OutputDriverIndex"))

    SetCVar("Sound_MasterVolume", db.volumes[db.profile])

    if currentDevice ~= profile.device then
        SetCVar("Sound_OutputDriverIndex", profile.device)
        -- Device changes only take effect after the sound system restarts
        if Sound_GameSystem_RestartSoundSystem then
            Sound_GameSystem_RestartSoundSystem()
        else
            Print("Sound restart API unavailable; device change applies after /reload.")
        end
    end
end

local function ToggleAudio()
    db.profile = (db.profile == 1) and 2 or 1
    ApplyProfile()
    ShowStatus()
end

local function SetVolume(arg)
    local volume = tonumber(arg)
    if not volume or volume < 0 or volume > 1 then
        Print("Usage: /at set <volume 0.0-1.0>")
        return
    end
    db.volumes[db.profile] = volume
    SetCVar("Sound_MasterVolume", volume)
    ShowStatus()
end

-- Save the in-game volume slider value into the current profile
local function SyncFromSlider()
    local volume = tonumber(GetCVar("Sound_MasterVolume"))
    if volume then
        db.volumes[db.profile] = volume
    end
    ShowStatus()
end

local function ShowHelp()
    Print("Commands:")
    print("  /at              - Toggle audio (Headset <-> TV)")
    print("  /at status       - Show current settings")
    print("  /at set <vol>    - Set volume for current profile (0.0 to 1.0)")
    print("  /at sync         - Save audio slider volume to current profile")
end

SLASH_AUDIOTOGGLE1 = "/at"
SlashCmdList["AUDIOTOGGLE"] = function(msg)
    msg = strtrim(msg or ""):lower()
    local cmd, arg = msg:match("^(%S*)%s*(.-)$")
    if cmd == "" then
        ToggleAudio()
    elseif cmd == "status" then
        ShowStatus()
    elseif cmd == "set" then
        SetVolume(arg)
    elseif cmd == "sync" then
        SyncFromSlider()
    else
        ShowHelp()
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, name)
    if name ~= ADDON_NAME then return end
    self:UnregisterEvent("ADDON_LOADED")

    AudioToggleDB = AudioToggleDB or {}
    db = AudioToggleDB

    -- Migrate v1.1 data (currentDevice/currentVolume)
    if db.currentDevice then
        db.profile = (db.currentDevice == PROFILES[2].device) and 2 or 1
        db.volumes = { [db.profile] = db.currentVolume }
        db.currentDevice, db.currentVolume = nil, nil
    end

    db.profile = PROFILES[db.profile] and db.profile or 1
    db.volumes = db.volumes or {}
    for i, profile in ipairs(PROFILES) do
        db.volumes[i] = db.volumes[i] or profile.defaultVolume
    end

    Print("Loaded v1.2")
    ShowStatus()
end)
