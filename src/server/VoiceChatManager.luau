--!strict
--[[
    🏎️ APEX COAST — SPATIAL VOICE CHAT MANAGER
    Enables proximity voice chat with 3D audio rolloff tailored for fast-paced arcade racing.
]]

local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")

local VoiceChatManager = {}

function VoiceChatManager.Init()
    -- Configure SoundService for rich spatial 3D audio rolloff
    -- Players hear each other yell/taunt as they pass or draft each other!
    pcall(function()
        SoundService.RolloffScale = 1.0
        SoundService.DistanceFactor = 1.0
        SoundService.DopplerScale = 1.2 -- Comic Doppler pitch-drop on high-speed flybys!
    end)

    -- Configure VoiceChatService settings if service is available in place
    local success, voiceChatService = pcall(function()
        return game:GetService("VoiceChatService")
    end)

    if success and voiceChatService then
        local enabled, reason = pcall(function()
            -- Enable default spatial proximity voice
            (voiceChatService :: any).EnableDefaultVoice = true
        end)
        if enabled then
            print("[Apex Coast]: Default voice requested; availability depends on place settings and player eligibility.")
        else
            warn("[Apex Coast]: Default voice could not be configured: " .. tostring(reason))
        end
    else
        print("ℹ️ [Apex Coast]: VoiceChatService not active in current test environment (must be enabled in Game Settings).")
    end

    -- Hook up player listeners to ensure voice emitters attach cleanly to driving characters
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(character)
            local head = character:WaitForChild("Head", 5)
            if head and head:IsA("BasePart") then
                -- Head acts as the 3D spatial voice emitter while seated in the race car
                head.CanCollide = false
            end
        end)
    end)
end

return VoiceChatManager
