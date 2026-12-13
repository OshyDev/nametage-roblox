-- Roblox nametag
-- Place this file in StarterPlayerScripts as a LocalScript.

local Players = game:GetService("Players")

local NAMETAG_DISTANCE = 100
local NAMETAG_HEIGHT = 2.9

local function hideDefaultNametag(character: Model)
    local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
    if humanoid then
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        humanoid.NameDisplayDistance = 0
    end
end

local function makeNametag(character: Model, player: Player)
    local head = character:WaitForChild("Head", 10)
    if not head or not head:IsA("BasePart") then
        return
    end

    local oldNametag = head:FindFirstChild("CustomNametag")
    if oldNametag then
        oldNametag:Destroy()
    end

    hideDefaultNametag(character)

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CustomNametag"
    billboard.Adornee = head
    billboard.Size = UDim2.fromOffset(260, 82)
    billboard.StudsOffset = Vector3.new(0, NAMETAG_HEIGHT, 0)
    billboard.MaxDistance = NAMETAG_DISTANCE
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.Parent = head

    local frame = Instance.new("Frame")
    frame.Name = "Card"
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.Size = UDim2.fromOffset(224, 58)
    frame.BackgroundColor3 = Color3.fromRGB(12, 14, 22)
    frame.BackgroundTransparency = 0.12
    frame.BorderSizePixel = 0
    frame.Parent = billboard

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 255, 255)
    stroke.Transparency = 0.78
    stroke.Thickness = 1.5
    stroke.Parent = frame

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(172, 190, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
    })
    gradient.Rotation = 25
    gradient.Parent = frame

    local accent = Instance.new("Frame")
    accent.Name = "Accent"
    accent.Size = UDim2.new(1, 0, 0, 3)
    accent.Position = UDim2.fromScale(0, 0)
    accent.BackgroundColor3 = player.TeamColor.Color
    accent.BorderSizePixel = 0
    accent.Parent = frame

    local accentCorner = Instance.new("UICorner")
    accentCorner.CornerRadius = UDim.new(0, 12)
    accentCorner.Parent = accent

    local nameLabel = Instance.new("TextLabel")
    nameLabel.Name = "Name"
    nameLabel.AnchorPoint = Vector2.new(0.5, 0)
    nameLabel.Position = UDim2.fromScale(0.5, 0.12)
    nameLabel.Size = UDim2.new(1, -20, 0, 27)
    nameLabel.BackgroundTransparency = 1
    nameLabel.FontFace = Font.new(
        "rbxasset://fonts/families/GothamSSm.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Normal
    )
    nameLabel.Text = player.DisplayName
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.TextStrokeTransparency = 0.75
    nameLabel.TextSize = 18
    nameLabel.TextXAlignment = Enum.TextXAlignment.Center
    nameLabel.Parent = frame

    local subtitle = Instance.new("TextLabel")
    subtitle.Name = "Subtitle"
    subtitle.AnchorPoint = Vector2.new(0.5, 1)
    subtitle.Position = UDim2.new(0.5, 0, 1, -7)
    subtitle.Size = UDim2.new(1, -20, 0, 16)
    subtitle.BackgroundTransparency = 1
    subtitle.FontFace = Font.new(
        "rbxasset://fonts/families/GothamSSm.json",
        Enum.FontWeight.Medium,
        Enum.FontStyle.Normal
    )
    subtitle.Text = if player.Team then player.Team.Name else "PLAYER"
    subtitle.TextColor3 = player.TeamColor.Color
    subtitle.TextSize = 12
    subtitle.TextXAlignment = Enum.TextXAlignment.Center
    subtitle.Parent = frame

    local function updateTeam()
        accent.BackgroundColor3 = player.TeamColor.Color
        subtitle.Text = if player.Team then player.Team.Name else "PLAYER"
        subtitle.TextColor3 = player.TeamColor.Color
    end

    player:GetPropertyChangedSignal("Team"):Connect(updateTeam)
end

local function setupPlayer(player: Player)
    local function onCharacterAdded(character: Model)
        task.defer(makeNametag, character, player)
    end

    if player.Character then
        task.defer(onCharacterAdded, player.Character)
    end

    player.CharacterAdded:Connect(onCharacterAdded)
end

for _, player in Players:GetPlayers() do
    setupPlayer(player)
end

Players.PlayerAdded:Connect(setupPlayer)
