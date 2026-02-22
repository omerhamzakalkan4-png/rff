local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- UI LIBRARY
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("MM2 SAFE FARM", "DarkTheme")
local MainTab = Window:NewTab("Main Menu")
local Section = MainTab:NewSection("Auto Farm Settings")

_G.AutoFarm = false
local FarmSpeed = 15 -- Default speed

-- TWEEN MOVEMENT FUNCTION
local function MoveTo(targetCFrame)
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("HumanoidRootPart") then
        local part = character.HumanoidRootPart
        local distance = (part.Position - targetCFrame.p).Magnitude
        local info = TweenInfo.new(distance / FarmSpeed, Enum.EasingStyle.Linear)
        local tween = TweenService:Create(part, info, {CFrame = targetCFrame})
        tween:Play()
        return tween
    end
end

-- UI TOGGLE
Section:NewToggle("Enable Auto-Farm", "Glides safely to coins", function(state)
    _G.AutoFarm = state
    
    task.spawn(function()
        while _G.AutoFarm do
            task.wait(0.5)
            local coins = workspace:FindFirstChild("CoinContainer", true)
            
            if coins then
                for _, coin in pairs(coins:GetChildren()) do
                    if not _G.AutoFarm then break end
                    if coin:IsA("BasePart") then
                        local move = MoveTo(coin.CFrame)
                        if move then
                            move.Completed:Wait() 
                            task.wait(0.2) -- Stay on coin for a moment
                        end
                    end
                end
            else
                task.wait(2) -- Wait for match
            end
        end
    end)
end)

-- SPEED SLIDER (Capped at 25)
Section:NewSlider("Farm Speed", "Max 25 for safety", 25, 5, function(s)
    FarmSpeed = s
end)

-- ANTI-AFK
local Section2 = MainTab:NewSection("Utility")
Section2:NewButton("Enable Anti-AFK", "Prevents idle kick", function()
    local vu = game:GetService("VirtualUser")
    LocalPlayer.Idled:Connect(function()
        vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end)
end)

print("Script updated and loaded successfully.")
