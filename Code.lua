-- Optimized Player ESP with Head Mesh, Team Color, Name + Distance
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local espObjects = {}

-- Remove ESP function
local function removeESP(player)
    local obj = espObjects[player]
    if obj then
        for _, box in pairs(obj.Parts) do
            box:Destroy()
        end
        if obj.Billboard then
            obj.Billboard:Destroy()
        end
        espObjects[player] = nil
    end
end

-- Create ESP for a player
local function createESP(player)
    if player == LocalPlayer then return end
    local character = player.Character
    if not character then return end

    removeESP(player) -- clean old ESP

    local parts = {}
    local billboard

    -- Add parts
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            local box = Instance.new("BoxHandleAdornment")
            box.Adornee = part
            box.AlwaysOnTop = true
            box.ZIndex = 10
            box.Transparency = 0.2
            box.Color3 = player.TeamColor.Color

            -- Head mesh + Billboard
            if part.Name == "Head" then
                local mesh = part:FindFirstChildWhichIsA("SpecialMesh") or part:FindFirstChildWhichIsA("MeshPart")
                box.Size = (mesh and mesh.Scale) or part.Size

                billboard = Instance.new("BillboardGui")
                billboard.Adornee = part
                billboard.Size = UDim2.new(0,200,0,50)
                billboard.AlwaysOnTop = true

                local textLabel = Instance.new("TextLabel")
                textLabel.Size = UDim2.new(1,0,1,0)
                textLabel.BackgroundTransparency = 1
                textLabel.TextColor3 = Color3.new(1,1,1) -- white
                textLabel.TextStrokeTransparency = 0
                textLabel.Font = Enum.Font.SourceSansBold
                textLabel.TextScaled = false
                textLabel.TextWrapped = false
                textLabel.TextXAlignment = Enum.TextXAlignment.Center
                textLabel.TextYAlignment = Enum.TextYAlignment.Center
                textLabel.Parent = billboard

                billboard.Parent = game.CoreGui
            else
                box.Size = part.Size
            end

            box.Parent = game.CoreGui
            parts[part] = box
        end
    end

    espObjects[player] = {Parts = parts, Billboard = billboard}

    -- Update color on team change
    player:GetPropertyChangedSignal("TeamColor"):Connect(function()
        for _, box in pairs(parts) do
            box.Color3 = player.TeamColor.Color
        end
        if billboard then
            local textLabel = billboard:FindFirstChildWhichIsA("TextLabel")
            if textLabel then
                textLabel.TextColor3 = player.TeamColor.Color
            end
        end
    end)

    -- Remove ESP on death
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.Died:Connect(function()
            removeESP(player)
        end)
    end
end

-- Initialize ESP for existing players
for _, player in pairs(Players:GetPlayers()) do
    if player.Character then
        createESP(player)
    end
    player.CharacterAdded:Connect(createESP)
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(createESP)
end)

Players.PlayerRemoving:Connect(removeESP)

-- Update positions + name/distance every frame
RunService.RenderStepped:Connect(function()
    local localHead = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head")
    if not localHead then return end

    for player, obj in pairs(espObjects) do
        local character = player.Character
        if character then
            for part, box in pairs(obj.Parts) do
                if part and part.Parent then
                    box.Adornee = part
                    if part.Name == "Head" then
                        local mesh = part:FindFirstChildWhichIsA("SpecialMesh") or part:FindFirstChildWhichIsA("MeshPart")
                        box.Size = (mesh and mesh.Scale) or part.Size
                    else
                        box.Size = part.Size
                    end
                else
                    box.Adornee = nil
                end
            end

            if obj.Billboard then
                local head = character:FindFirstChild("Head")
                if head then
                    local textLabel = obj.Billboard:FindFirstChildWhichIsA("TextLabel")
                    local distance = math.floor((head.Position - localHead.Position).Magnitude)
                    textLabel.Text = player.Name.." | "..distance.." studs"

                    -- Limit text size for readability
                    local size = math.clamp(20 + (100 - distance)/2, 14, 30)
                    textLabel.TextSize = size
                end
            end
        end
    end
end)
