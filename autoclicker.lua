-- autoclicker.lua
-- Target: Qualquer jogo (Roblox) | Runtime: Lua 5.1 (Synapse/Fluxus/Krnl)
-- Features: Bolinha de Arrastar + Botão de Ativar/Desativar

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    ativo = false,
    cps = 10,
    click_pos = Vector2.new(400, 400), -- Posição central da bolinha de arrastar
}

local gui = Instance.new("ScreenGui")
gui.Name = "AutoClickerGUI"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

-- ==========================================
-- 1. A BOLINHA DE ARRASTAR (Fica invisível na tela, você move ela pro alvo)
-- ==========================================
local target_ball = Instance.new("Frame")
target_ball.Name = "TargetBall"
target_ball.Size = UDim2.new(0, 20, 0, 20)
target_ball.Position = UDim2.new(0, CONFIG.click_pos.X, 0, CONFIG.click_pos.Y)
target_ball.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
target_ball.BackgroundTransparency = 0.5
target_ball.BorderSizePixel = 0
target_ball.Parent = gui

local t_corner = Instance.new("UICorner")
t_corner.CornerRadius = UDim.new(1, 0)
t_corner.Parent = target_ball

-- Arrastar a bolinha alvo
local dragging = false
local dragStart, startPos

target_ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = target_ball.Position
    end
end)

target_ball.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        target_ball.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        -- Atualiza a posição exata pro clique
        CONFIG.click_pos = Vector2.new(target_ball.AbsolutePosition.X + 10, target_ball.AbsolutePosition.Y + 10)
    end
end)

-- ==========================================
-- 2. O BOTÃO DE ATIVAR (A bolinha que não faz nada, só liga/desliga)
-- ==========================================
local toggle_ball = Instance.new("Frame")
toggle_ball.Name = "ToggleBall"
toggle_ball.Size = UDim2.new(0, 50, 0, 50)
toggle_ball.Position = UDim2.new(0, 20, 0, 20)
toggle_ball.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
toggle_ball.BackgroundTransparency = 0.2
toggle_ball.BorderSizePixel = 0
toggle_ball.Parent = gui

local b_corner = Instance.new("UICorner")
b_corner.CornerRadius = UDim.new(1, 0)
b_corner.Parent = toggle_ball

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.Text = "OFF"
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextScaled = true
label.Font = Enum.Font.Code
label.Parent = toggle_ball

-- ==========================================
-- 3. LÓGICA DE CLIQUE (VirtualUser com Bypass de física)
-- ==========================================
local click_connection = nil

local function do_click()
    pcall(function()
        -- Usa o hook nativo do mouse (não move o mouse físico, só dispara o clique)
        if mouse1click then
            mouse1click()
        else
            -- Fallback VirtualUser (clica no centro da tela, onde o cursor virtual tá focado)
            local vu = game:GetService("VirtualUser")
            vu:Button1Down(Vector2.new(CONFIG.click_pos.X, CONFIG.click_pos.Y), Workspace.CurrentCamera.CFrame)
            vu:Button1Up(Vector2.new(CONFIG.click_pos.X, CONFIG.click_pos.Y), Workspace.CurrentCamera.CFrame)
        end
    end)
end

local function toggle_clicker()
    CONFIG.ativo = not CONFIG.ativo
    
    if CONFIG.ativo then
        label.Text = "ON"
        toggle_ball.BackgroundColor3 = Color3.fromRGB(50, 255, 50) -- Verde
        
        -- Dispara o clique sem parar o resto do script
        click_connection = task.spawn(function()
            while CONFIG.ativo do
                do_click()
                task.wait(1 / CONFIG.cps)
            end
        end)
    else
        label.Text = "OFF"
        toggle_ball.BackgroundColor3 = Color3.fromRGB(255, 50, 50) -- Vermelho
        if click_connection then
            task.cancel(click_connection)
            click_connection = nil
        end
    end
end

toggle_ball.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        toggle_clicker()
    end
end)

-- ==========================================
-- 4. PAINEL DE CONFIGURAÇÃO (CPS)
-- ==========================================
local settings_gui = Instance.new("Frame")
settings_gui.Size = UDim2.new(0, 200, 0, 80)
settings_gui.Position = UDim2.new(0, 80, 0, 20)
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
