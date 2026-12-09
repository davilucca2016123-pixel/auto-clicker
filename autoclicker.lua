-- autoclicker.lua
-- Target: Qualquer jogo (Roblox) | Runtime: Lua 5.1 (Synapse/Fluxus/Krnl)
-- Features: Bolinha arrastável, clique no mouse virtual

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    ativo = false,
    cps = 10,
    click_pos = Vector2.new(400, 400),
}

local gui = Instance.new("ScreenGui")
gui.Name = "AutoClickerGUI"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

-- A Bolinha
local ball = Instance.new("Frame")
ball.Name = "Ball"
ball.Size = UDim2.new(0, 40, 0, 40)
ball.Position = UDim2.new(0, CONFIG.click_pos.X, 0, CONFIG.click_pos.Y)
ball.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
ball.BackgroundTransparency = 0.3
ball.BorderSizePixel = 0
ball.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = ball

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.Text = "OFF"
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextScaled = true
label.Font = Enum.Font.Code
label.Parent = ball

-- Arrastar
local dragging = false
local dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    ball.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    CONFIG.click_pos = Vector2.new(ball.AbsolutePosition.X + 20, ball.AbsolutePosition.Y + 20)
end

ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = ball.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

ball.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Lógica de clique físico (Bypass de GUI)
local click_connection = nil

local function do_click()
    pcall(function()
        -- Função nativa dos executores pra simular clique no mouse
        if mouse1click then
            -- Salva a posição do mouse atual
            local old_pos = UserInputService:GetMouseLocation()
            
            -- Move o mouse virtual pro botão e clica
            mousemoverel(CONFIG.click_pos.X - old_pos.X, CONFIG.click_pos.Y - old_pos.Y)
            mouse1click()
            
            -- Volta o mouse pro lugar original
            mousemoverel(old_pos.X - CONFIG.click_pos.X, old_pos.Y - CONFIG.click_pos.Y)
        elseif VirtualUser then
            -- Fallback pra quem não tem mouse1click
            game:GetService("VirtualUser"):Button1Down(Vector2.new(CONFIG.click_pos.X, CONFIG.click_pos.Y), Workspace.CurrentCamera.CFrame)
            game:GetService("VirtualUser"):Button1Up(Vector2.new(CONFIG.click_pos.X, CONFIG.click_pos.Y), Workspace.CurrentCamera.CFrame)
        end
    end)
end

local function toggle_clicker()
    CONFIG.ativo = not CONFIG.ativo
    
    if CONFIG.ativo then
        label.Text = "ON"
        ball.BackgroundColor3 = Color3.fromRGB(50, 255, 50)
        click_connection = task.spawn(function()
            while CONFIG.ativo do
                do_click()
                task.wait(1 / CONFIG.cps)
            end
        end)
    else
        label.Text = "OFF"
        ball.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
        if click_connection then
            task.cancel(click_connection)
            click_connection = nil
        end
    end
end

local start_click_time = 0
ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        start_click_time = tick()
    end
end)

ball.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if tick() - start_click_time < 0.2 then
            toggle_clicker()
        end
    end
end)

-- Painel de Configuração (CPS)
local settings_gui = Instance.new("Frame")
settings_gui.Size = UDim2.new(0, 200, 0, 80)
settings_gui.Position = UDim2.new(0, 10, 0, 10)
settings_gui.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
settings_gui.BorderSizePixel = 0
settings_gui.Parent = gui

local cps_title = Instance.new("TextLabel")
cps_title.Size = UDim2.new(1, 0, 0, 25)
cps_title.Text = "Auto-Clicker CPS:"
cps_title.TextColor3 = Color3.fromRGB(255, 255, 255)
cps_title.BackgroundTransparency = 1
cps_title.Font = Enum.Font.Code
cps_title.Parent = settings_gui

local cps_box = Instance.new("TextBox")
cps_box.Size = UDim2.new(0.8, 0, 0, 30)
cps_box.Position = UDim2.new(0.1, 0, 0, 35)
cps_box.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
cps_box.TextColor3 = Color3.fromRGB(255, 255, 255)
cps_box.Font = Enum.Font.Code
cps_box.Text = tostring(CONFIG.cps)
cps_box.Parent = settings_gui

cps_box.FocusLost:Connect(function()
    local val = tonumber(cps_box.Text)
    if val and val > 0 then
        CONFIG.cps = math.floor(val)
        cps_box.Text = tostring(CONFIG.cps)
    else
        cps_box.Text = tostring(CONFIG.cps)
    end
end)
