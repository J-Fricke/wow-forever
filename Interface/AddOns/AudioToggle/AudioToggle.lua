-- AudioToggle addon v1.1
-- Toggles between two audio device/volume configurations
-- Default: Device 1 at 0.05 volume (headset)
-- TV: Device 2 at 0.30 volume (Samsung TV)

local DEFAULT_DEVICE = 1
local DEFAULT_VOLUME = 0.05
local ALT_DEVICE = 2
local ALT_VOLUME = 0.30

-- Initialize saved variables
if not AudioToggleDB then
    AudioToggleDB = {
        currentDevice = DEFAULT_DEVICE,
        currentVolume = DEFAULT_VOLUME,
    }
end

-- Get current audio settings from slider
local function GetCurrentVolume()
    local volume = tonumber(GetCVar("Sound_MasterVolume"))
    return volume or AudioToggleDB.currentVolume
end

-- Toggle between two audio configurations
local function ToggleAudio()
    if AudioToggleDB.currentDevice == DEFAULT_DEVICE then
        -- Switch to TV
        AudioToggleDB.currentDevice = ALT_DEVICE
        AudioToggleDB.currentVolume = ALT_VOLUME
    else
        -- Switch back to headset
        AudioToggleDB.currentDevice = DEFAULT_DEVICE
        AudioToggleDB.currentVolume = DEFAULT_VOLUME
    end
    
    -- Apply settings
    SetCVar("Sound_MasterVolume", AudioToggleDB.currentVolume)
    ShowStatus()
end

-- Set volume for specific device
local function SetDeviceVolume(volume)
    if volume and tonumber(volume) then
        AudioToggleDB.currentVolume = tonumber(volume)
        SetCVar("Sound_MasterVolume", AudioToggleDB.currentVolume)
        print("|cFF87CEEB[AudioToggle]|r Volume set to: " .. AudioToggleDB.currentVolume)
    else
        print("|cFF87CEEB[AudioToggle]|r Usage: /at set <volume>")
    end
end

-- Show current status
function ShowStatus()
    local deviceName = (AudioToggleDB.currentDevice == DEFAULT_DEVICE) and "Headset (Device 1)" or "TV (Device 2)"
    print("|cFF87CEEB[AudioToggle]|r " .. deviceName .. " - Volume: " .. AudioToggleDB.currentVolume)
end

-- Update volume from audio slider
local function UpdateFromSlider()
    AudioToggleDB.currentVolume = GetCurrentVolume()
    print("|cFF87CEEB[AudioToggle]|r Volume updated from slider: " .. AudioToggleDB.currentVolume)
end

-- Slash command handler
SLASH_AUDIOTOGGLE1 = "/at"
SlashCmdList["AUDIOTOGGLE"] = function(msg)
    if msg == "" then
        ToggleAudio()
    elseif msg == "status" then
        ShowStatus()
    elseif msg:sub(1, 3) == "set" then
        local volume = msg:sub(5)
        SetDeviceVolume(volume)
    elseif msg == "sync" then
        UpdateFromSlider()
    else
        print("|cFF87CEEB[AudioToggle]|r Commands:")
        print("  /at              - Toggle audio (Headset <-> TV)")
        print("  /at status       - Show current settings")
        print("  /at set <vol>    - Set volume (0.0 to 1.0)")
        print("  /at sync         - Sync from audio slider")
    end
end

-- Initialize
print("|cFF87CEEB[AudioToggle]|r Loaded v1.1")
ShowStatus()
