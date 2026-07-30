local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- Interfaz Gráfica para el Server Hopper (Optimizada para Delta)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BrainrotServerHopperGui"
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 160)
frame.Position = UDim2.new(0, 10, 0, 240)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 0
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 150, 50)
stroke.Thickness = 1
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
title.Text = "Brainrot Server Hopper"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.BorderSizePixel = 0
title.Parent = frame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = title

-- Estado / Info de servidores
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 35)
statusLabel.Position = UDim2.new(0.05, 0, 0, 35)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Pulsa para buscar servidores activos"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.TextSize = 11
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextWrapped = true
statusLabel.Parent = frame

-- Botón de Buscar / Siguiente Servidor
local hopButton = Instance.new("TextButton")
hopButton.Size = UDim2.new(0.9, 0, 0, 35)
hopButton.Position = UDim2.new(0.05, 0, 0, 75)
hopButton.BackgroundColor3 = Color3.fromRGB(50, 150, 250)
hopButton.Text = "Cambiar a Servidor Aleatorio"
hopButton.TextColor3 = Color3.fromRGB(255, 255, 255)
hopButton.TextSize = 12
hopButton.Font = Enum.Font.GothamBold
hopButton.Parent = frame

local hopCorner = Instance.new("UICorner")
hopCorner.CornerRadius = UDim.new(0, 6)
hopCorner.Parent = hopButton

-- Botón de reintentar / Servidor con menos gente (más botín libre)
local lowPlayerButton = Instance.new("TextButton")
lowPlayerButton.Size = UDim2.new(0.9, 0, 0, 30)
lowPlayerButton.Position = UDim2.new(0.05, 0, 0, 118)
lowPlayerButton.BackgroundColor3 = Color3.fromRGB(200, 100, 50)
lowPlayerButton.Text = "Buscar Servidor Vacío"
lowPlayerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
lowPlayerButton.TextSize = 12
lowPlayerButton.Font = Enum.Font.GothamBold
lowPlayerButton.Parent = frame

local lowCorner = Instance.new("UICorner")
lowCorner.CornerRadius = UDim.new(0, 6)
lowCorner.Parent = lowPlayerButton

-- Función para saltar a otro servidor usando la API pública de Roblox
local function hopServer(preferLowPlayers)
    statusLabel.Text = "Buscando servidores..."
    local servers = {}
    local cursor = ""
    
    local success, result = pcall(function()
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        return HttpService:JSONDecode(game:HttpGet(url))
    end)
    
    if success and result and result.data then
        for _, server in ipairs(result.data) do
            if server.playing < server.maxPlayers and server.id ~= game.JobId then
                if preferLowPlayers then
                    if server.playing <= 4 then -- Servidores con poca gente ideales para robar tranquilo
                        table.insert(servers, server.id)
                    end
                else
                    table.insert(servers, server.id)
                end
            end
        end
        
        if #servers > 0 then
            local randomServer = servers[math.random(1, #servers)]
            statusLabel.Text = "¡Cambiando de servidor!"
            TeleportService:TeleportToPlaceInstance(game.PlaceId, randomServer, LocalPlayer)
        else
            statusLabel.Text = "No se encontraron servidores óptimos. Reintentando..."
            task.wait(1)
            hopServer(false)
        end
    else
        statusLabel.Text = "Error al conectar con la API de servidores."
    end
end

hopButton.MouseButton1Click:Connect(function()
    hopServer(false)
end)

lowPlayerButton.MouseButton1Click:Connect(function()
    hopServer(true)
end)

-- Sistema de arrastre para la GUI en Delta
local dragging, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

print("[Server Hopper] ¡Interfaz cargada correctamente!")
