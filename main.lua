--// BLESSED HUB - FINAL VERSION //--
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- CONFIGURAÇÕES
local UI_TOGGLE_KEY = Enum.KeyCode.RightControl
local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50

local function new(instType, props)
	local inst = Instance.new(instType)
	for k, v in pairs(props or {}) do inst[k] = v end
	return inst
end

-- Root GUI
local screenGui = new("ScreenGui", {Name = "BLESSED_HUB", ResetOnSpawn = false, Parent = player:WaitForChild("PlayerGui")})

-- Main Frame
local main = new("Frame", {
	Name = "Main", Parent = screenGui,
	Size = UDim2.new(0, 320, 0, 380), -- Aumentado para caber todos os botões novos
	Position = UDim2.new(0.5, -160, 0.4, -190),
	BackgroundColor3 = Color3.fromRGB(28, 28, 30),
	BorderSizePixel = 0, Active = true, Draggable = true, Visible = false
})
new("UICorner", {Parent = main, CornerRadius = UDim.new(0, 10)})

-- Header
local header = new("Frame", {Parent = main, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = Color3.fromRGB(20, 20, 22), BorderSizePixel = 0})
new("UICorner", {Parent = header, CornerRadius = UDim.new(0, 10)})

local title = new("TextLabel", {Parent = header, Size = UDim2.new(1, -150, 1, 0), Position = UDim2.new(0, 12, 0, 0), Text = "BLESSED HUB", TextColor3 = Color3.fromRGB(230, 230, 230), Font = Enum.Font.GothamBold, TextSize = 16, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left})

-- Botões do Header (Fechar, Redimensionar, Deletar)
local function createHeaderBtn(txt, xOff, color)
	local btn = new("TextButton", {Parent = header, Size = UDim2.new(0, 28, 0, 22), Position = UDim2.new(1, xOff, 0.5, -11), Text = txt, Font = Enum.Font.SourceSansBold, TextSize = 16, TextColor3 = color or Color3.fromRGB(200, 200, 200), BackgroundColor3 = Color3.fromRGB(40, 40, 44), BorderSizePixel = 0})
	new("UICorner", {Parent = btn, CornerRadius = UDim.new(0, 6)})
	return btn
end

local closeBtn = createHeaderBtn("✕", -36)
local resizeBtn = createHeaderBtn("⇱", -70)
local destroyBtn = createHeaderBtn("🗑️", -104, Color3.fromRGB(230, 100, 100))

-- Body (Scrolling para não cortar botões)
local body = new("ScrollingFrame", {Parent = main, Size = UDim2.new(1, -16, 1, -70), Position = UDim2.new(0, 8, 0, 44), BackgroundTransparency = 1, CanvasSize = UDim2.new(0, 0, 0, 400), ScrollBarThickness = 4})

local function makeLabel(text, y)
	return new("TextLabel", {Parent = body, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 0, y), Text = text, TextColor3 = Color3.fromRGB(220, 220, 220), Font = Enum.Font.Gotham, TextSize = 14, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left})
end

-- Sliders (Speed & Jump)
local function createSlider(name, y, min, max, def, color, prop)
	makeLabel(name, y)
	local slider = new("TextButton", {Parent = body, Size = UDim2.new(1, -10, 0, 26), Position = UDim2.new(0, 0, 0, y+20), Text = "", BackgroundColor3 = Color3.fromRGB(40, 40, 44)})
	new("UICorner", {Parent = slider})
	local bar = new("Frame", {Parent = slider, Size = UDim2.new((def-min)/(max-min), 0, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0})
	new("UICorner", {Parent = bar})
	local valLbl = new("TextLabel", {Parent = slider, Size = UDim2.new(0, 40, 1, 0), Position = UDim2.new(1, -45, 0, 0), Text = tostring(def), Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(255,255,255), BackgroundTransparency = 1})
	
	local function update(input)
		local x = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
		bar.Size = UDim2.new(x, 0, 1, 0)
		local val = math.floor(min + (max - min) * x)
		valLbl.Text = tostring(val)
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum[prop] = val end
	end
	slider.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then update(i) end end)
end

createSlider("WalkSpeed", 0, 16, 300, 16, Color3.fromRGB(120, 90, 240), "WalkSpeed")
createSlider("JumpPower", 55, 50, 500, 50, Color3.fromRGB(90, 200, 120), "JumpPower")

-- Botões de Funções
local function createActionBtn(txt, y, callback)
	local btn = new("TextButton", {Parent = body, Size = UDim2.new(1, -10, 0, 30), Position = UDim2.new(0, 0, 0, y), Text = txt, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(240,240,240), BackgroundColor3 = Color3.fromRGB(60,60,64)})
	new("UICorner", {Parent = btn})
	btn.MouseButton1Click:Connect(function() callback(btn) end)
	return btn
end

createActionBtn("Teleport to Mouse", 115, function()
	if mouse.Hit then player.Character:MoveTo(mouse.Hit.p + Vector3.new(0,3,0)) end
end)

local noclip = false
createActionBtn("NoClip: OFF", 150, function(btn)
	noclip = not noclip
	btn.Text = noclip and "NoClip: ON" or "NoClip: OFF"
end)
RunService.Stepped:Connect(function()
	if noclip and player.Character then
		for _, v in pairs(player.Character:GetDescendants()) do
			if v:IsA("BasePart") then v.CanCollide = false end
		end
	end
end)

local infJump = false
createActionBtn("Infinity Jump: OFF", 185, function(btn)
	infJump = not infJump
	btn.Text = infJump and "Infinity Jump: ON" or "Infinity Jump: OFF"
end)
UserInputService.JumpRequest:Connect(function()
	if infJump then player.Character:FindFirstChildOfClass("Humanoid"):ChangeState(3) end
end)

local fakeLag = false
local lagPos = nil
createActionBtn("Lag Falso: OFF", 220, function(btn)
	fakeLag = not fakeLag
	btn.Text = fakeLag and "Lag Falso: ON" or "Lag Falso: OFF"
	if fakeLag and player.Character then lagPos = player.Character.PrimaryPart.CFrame end
end)
RunService.RenderStepped:Connect(function()
	if fakeLag and player.Character and lagPos then player.Character.PrimaryPart.CFrame = lagPos end
end)

-- Botão Abrir (Flutuante)
local openBtn = new("TextButton", {Parent = screenGui, Size = UDim2.new(0, 100, 0, 30), Position = UDim2.new(0, 10, 0.5, 0), Text = "Abrir Hub", BackgroundColor3 = Color3.fromRGB(50,50,55), TextColor3 = Color3.fromRGB(255,255,255), Visible = false})
new("UICorner", {Parent = openBtn})

-- Lógica de Abrir/Fechar
closeBtn.MouseButton1Click:Connect(function() main.Visible = false openBtn.Visible = true end)
openBtn.MouseButton1Click:Connect(function() main.Visible = true openBtn.Visible = false end)
destroyBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)

-- Splash Screen Inicial
local splash = new("Frame", {Parent = screenGui, Size = UDim2.new(1,0,1,0), BackgroundColor3 = Color3.fromRGB(20,20,22), ZIndex = 100})
local stxt = new("TextLabel", {Parent = splash, Size = UDim2.new(1,0,1,0), Text = "BLESSED HUB", TextColor3 = Color3.fromRGB(255,255,255), Font = Enum.Font.GothamBold, TextSize = 50, BackgroundTransparency = 1})

task.delay(2, function()
	TweenService:Create(splash, TweenInfo.new(1), {BackgroundTransparency = 1}):Play()
	TweenService:Create(stxt, TweenInfo.new(1), {TextTransparency = 1}):Play()
	task.wait(1)
	splash:Destroy()
	main.Visible = true
end)
