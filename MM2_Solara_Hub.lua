--[[
    MM2 Hub | Solara
    Функции: ESP, Aim, Speed, Fly, Noclip
    Открыть/скрыть меню: RightShift
    Fly: клавиша F (WASD + Space вверх, LeftCtrl вниз)
]]

if getgenv and getgenv().MM2Hub_Unload then
	pcall(getgenv().MM2Hub_Unload)
end

--// Сервисы
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Родитель для GUI
local guiParent
pcall(function()
	guiParent = (gethui and gethui()) or CoreGui
end)
if not guiParent then
	guiParent = LP:WaitForChild("PlayerGui")
end

--// Настройки
local S = {
	Running = true,
	-- ESP
	ESP = false,
	ESPNames = true,
	ESPDist = true,
	-- Aim
	Aim = false,
	AimMode = "Авто",
	AimPart = "Head",
	FOV = 150,
	Smooth = 40,
	ShowFOV = true,
	RMBOnly = true,
	WallCheck = true,
	-- Movement
	Speed = false,
	SpeedValue = 32,
	Fly = false,
	FlySpeed = 60,
	Noclip = false,
}

local connections = {}
local function Connect(signal, fn)
	local c = signal:Connect(fn)
	table.insert(connections, c)
	return c
end

--// Тема
local C = {
	bg = Color3.fromRGB(18, 18, 26),
	panel = Color3.fromRGB(28, 28, 40),
	panel2 = Color3.fromRGB(36, 36, 52),
	accent = Color3.fromRGB(135, 95, 255),
	accent2 = Color3.fromRGB(90, 140, 255),
	text = Color3.fromRGB(235, 235, 245),
	sub = Color3.fromRGB(150, 150, 172),
	off = Color3.fromRGB(60, 60, 80),
	murder = Color3.fromRGB(255, 60, 60),
	sheriff = Color3.fromRGB(70, 130, 255),
	innocent = Color3.fromRGB(70, 230, 120),
}

--// Утилиты
local function New(class, props, children)
	local inst = Instance.new(class)
	for k, v in pairs(props or {}) do
		inst[k] = v
	end
	for _, ch in ipairs(children or {}) do
		ch.Parent = inst
	end
	return inst
end

local function Corner(r)
	return New("UICorner", { CornerRadius = UDim.new(0, r or 8) })
end

local function getChar() return LP.Character end
local function getHum()
	local c = getChar()
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function getHRP()
	local c = getChar()
	return c and c:FindFirstChild("HumanoidRootPart")
end

--// Определение роли (MM2: у убийцы Knife, у шерифа Gun)
local function getRole(plr)
	local char = plr.Character
	local bp = plr:FindFirstChild("Backpack")
	local function has(name)
		return (char and char:FindFirstChild(name)) or (bp and bp:FindFirstChild(name))
	end
	if has("Knife") then return "Убийца", C.murder end
	if has("Gun") then return "Шериф", C.sheriff end
	return "Мирный", C.innocent
end

--// ============ GUI ============
local gui = New("ScreenGui", {
	Name = "MM2Hub",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = guiParent,
})

-- FOV круг
local fovCircle = New("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundTransparency = 1,
	Size = UDim2.fromOffset(S.FOV * 2, S.FOV * 2),
	Visible = false,
	Parent = gui,
}, {
	Corner(1000),
	New("UIStroke", { Color = C.accent, Thickness = 1.5, Transparency = 0.2 }),
})

-- Уведомления
local function Notify(text)
	local n = New("TextLabel", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, 300, 1, -20),
		Size = UDim2.fromOffset(260, 40),
		BackgroundColor3 = C.panel,
		Text = text,
		TextColor3 = C.text,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		Parent = gui,
	}, { Corner(10), New("UIStroke", { Color = C.accent, Thickness = 1.2 }) })
	TweenService:Create(n, TweenInfo.new(0.3, Enum.EasingStyle.Quint), { Position = UDim2.new(1, -20, 1, -20) }):Play()
	task.delay(2.5, function()
		local t = TweenService:Create(n, TweenInfo.new(0.3), { Position = UDim2.new(1, 300, 1, -20), TextTransparency = 1 })
		t:Play()
		t.Completed:Wait()
		n:Destroy()
	end)
end

-- Главное окно
local main = New("Frame", {
	Name = "Main",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(560, 380),
	BackgroundColor3 = C.bg,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Parent = gui,
}, {
	Corner(14),
	New("UIStroke", { Color = C.accent, Thickness = 1.5, Transparency = 0.35 }),
})

-- Шапка
local header = New("Frame", {
	Size = UDim2.new(1, 0, 0, 44),
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
	Parent = main,
}, {
	New("UIGradient", {
		Color = ColorSequence.new(C.panel, Color3.fromRGB(45, 32, 80)),
		Rotation = 0,
	}),
})

New("TextLabel", {
	BackgroundTransparency = 1,
	Position = UDim2.new(0, 16, 0, 0),
	Size = UDim2.new(1, -120, 1, 0),
	Text = "🔪  MM2 Hub  <font color='#8a62ff'>•</font>  Solara",
	RichText = true,
	Font = Enum.Font.GothamBold,
	TextSize = 17,
	TextColor3 = C.text,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = header,
})

local function HeaderButton(text, xOff, color)
	return New("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, xOff, 0.5, 0),
		Size = UDim2.fromOffset(28, 28),
		BackgroundColor3 = color,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = true,
		Parent = header,
	}, { Corner(8) })
end

local closeBtn = HeaderButton("×", -10, Color3.fromRGB(220, 70, 70))
local miniBtn = HeaderButton("–", -44, C.off)

-- Перетаскивание
do
	local dragging, dragStart, startPos
	Connect(header.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = i.Position
			startPos = main.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	Connect(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- Тело
local body = New("Frame", {
	Position = UDim2.new(0, 0, 0, 44),
	Size = UDim2.new(1, 0, 1, -44),
	BackgroundTransparency = 1,
	Parent = main,
})

local sidebar = New("Frame", {
	Size = UDim2.new(0, 130, 1, 0),
	BackgroundColor3 = C.panel,
	BorderSizePixel = 0,
	Parent = body,
}, {
	New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	New("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
})

local content = New("Frame", {
	Position = UDim2.new(0, 130, 0, 0),
	Size = UDim2.new(1, -130, 1, 0),
	BackgroundTransparency = 1,
	Parent = body,
})

--// Вкладки
local pages, tabButtons = {}, {}

local function SelectTab(name)
	for n, page in pairs(pages) do
		page.Visible = (n == name)
	end
	for n, btn in pairs(tabButtons) do
		local active = (n == name)
		TweenService:Create(btn, TweenInfo.new(0.15), {
			BackgroundColor3 = active and C.accent or C.panel2,
			TextColor3 = active and Color3.new(1, 1, 1) or C.sub,
		}):Play()
	end
end

local function AddTab(name, order)
	local btn = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = C.panel2,
		Text = name,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextColor3 = C.sub,
		AutoButtonColor = false,
		LayoutOrder = order,
		Parent = sidebar,
	}, { Corner(8) })
	local page = New("ScrollingFrame", {
		Size = UDim2.new(1, -8, 1, -8),
		Position = UDim2.new(0, 4, 0, 4),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = C.accent,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Visible = false,
		Parent = content,
	}, {
		New("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		New("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }),
	})
	pages[name] = page
	tabButtons[name] = btn
	btn.MouseButton1Click:Connect(function() SelectTab(name) end)
	return page
end

--// Компоненты
local function Section(page, text)
	return New("TextLabel", {
		Size = UDim2.new(1, -6, 0, 22),
		BackgroundTransparency = 1,
		Text = text:upper(),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = page,
	})
end

local function Toggle(page, text, default, cb)
	local frame = New("Frame", {
		Size = UDim2.new(1, -6, 0, 38),
		BackgroundColor3 = C.panel,
		BorderSizePixel = 0,
		Parent = page,
	}, { Corner(8) })
	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -70, 1, 0),
		Text = text,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = frame,
	})
	local sw = New("TextButton", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(40, 20),
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = C.off,
		Parent = frame,
	}, { Corner(10) })
	local knob = New("Frame", {
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(0, 2, 0.5, -8),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = sw,
	}, { Corner(8) })

	local state = default
	local obj = {}
	local function render()
		TweenService:Create(sw, TweenInfo.new(0.15), { BackgroundColor3 = state and C.accent or C.off }):Play()
		TweenService:Create(knob, TweenInfo.new(0.15, Enum.EasingStyle.Quad), {
			Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
		}):Play()
	end
	function obj.Set(v)
		state = v
		render()
		cb(v)
	end
	function obj.Get() return state end
	sw.MouseButton1Click:Connect(function() obj.Set(not state) end)
	render()
	return obj
end

local function Slider(page, text, min, max, default, cb)
	local frame = New("Frame", {
		Size = UDim2.new(1, -6, 0, 54),
		BackgroundColor3 = C.panel,
		BorderSizePixel = 0,
		Parent = page,
	}, { Corner(8) })
	New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 4),
		Size = UDim2.new(1, -80, 0, 22),
		Text = text,
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Parent = frame,
	})
	local valLabel = New("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -12, 0, 4),
		Size = UDim2.fromOffset(60, 22),
		Text = tostring(default),
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = C.accent,
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = frame,
	})
	local bar = New("Frame", {
		Position = UDim2.new(0, 12, 0, 36),
		Size = UDim2.new(1, -24, 0, 6),
		BackgroundColor3 = C.off,
		BorderSizePixel = 0,
		Parent = frame,
	}, { Corner(3) })
	local rel0 = (default - min) / (max - min)
	local fill = New("Frame", {
		Size = UDim2.new(rel0, 0, 1, 0),
		BackgroundColor3 = C.accent,
		BorderSizePixel = 0,
		Parent = bar,
	}, { Corner(3), New("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2) }) })
	local knob = New("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(rel0, -7, 0.5, -7),
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = bar,
	}, { Corner(7) })
	local hit = New("TextButton", {
		BackgroundTransparency = 1,
		Text = "",
		Position = UDim2.new(0, 0, 0, -10),
		Size = UDim2.new(1, 0, 1, 20),
		Parent = bar,
	})

	local dragging = false
	local function setFromX(x)
		local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
		local v = math.floor(min + (max - min) * rel + 0.5)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		knob.Position = UDim2.new(rel, -7, 0.5, -7)
		valLabel.Text = tostring(v)
		cb(v)
	end
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			setFromX(i.Position.X)
		end
	end)
	Connect(UIS.InputChanged, function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			setFromX(i.Position.X)
		end
	end)
	Connect(UIS.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local function Cycle(page, text, options, default, cb)
	local idx = table.find(options, default) or 1
	local btn = New("TextButton", {
		Size = UDim2.new(1, -6, 0, 38),
		BackgroundColor3 = C.panel,
		Text = "",
		AutoButtonColor = false,
		Parent = page,
	}, { Corner(8) })
	local lbl = New("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 12, 0, 0),
		Size = UDim2.new(1, -24, 1, 0),
		Font = Enum.Font.GothamMedium,
		TextSize = 14,
		TextColor3 = C.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		RichText = true,
		Parent = btn,
	})
	local function render()
		lbl.Text = text .. ":  <font color='#8a62ff'>" .. options[idx] .. "</font>"
	end
	btn.MouseButton1Click:Connect(function()
		idx = idx % #options + 1
		render()
		cb(options[idx])
	end)
	render()
end

local function Button(page, text, color, cb)
	local btn = New("TextButton", {
		Size = UDim2.new(1, -6, 0, 38),
		BackgroundColor3 = color or C.accent,
		Text = text,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1),
		Parent = page,
	}, { Corner(8) })
	btn.MouseButton1Click:Connect(cb)
	return btn
end

local function Info(page, text, h)
	return New("TextLabel", {
		Size = UDim2.new(1, -6, 0, h or 20),
		BackgroundTransparency = 1,
		Text = text,
		RichText = true,
		TextWrapped = true,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextColor3 = C.sub,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		Parent = page,
	})
end

--// ============ ФУНКЦИОНАЛ ============

-- ESP
local function clearESP()
	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p.Character
		if ch then
			local hl = ch:FindFirstChild("MM2_HL")
			if hl then hl:Destroy() end
			local head = ch:FindFirstChild("Head")
			local bb = head and head:FindFirstChild("MM2_BB")
			if bb then bb:Destroy() end
		end
	end
end

local function updateESP()
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local ch = p.Character
			local hum = ch:FindFirstChildOfClass("Humanoid")
			local head = ch:FindFirstChild("Head")
			if hum and hum.Health > 0 and head then
				local role, color = getRole(p)

				local hl = ch:FindFirstChild("MM2_HL")
				if not hl then
					hl = New("Highlight", {
						Name = "MM2_HL",
						DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
						FillTransparency = 0.5,
						OutlineTransparency = 0,
						Parent = ch,
					})
				end
				hl.FillColor = color
				hl.OutlineColor = color

				local bb = head:FindFirstChild("MM2_BB")
				if S.ESPNames then
					if not bb then
						bb = New("BillboardGui", {
							Name = "MM2_BB",
							Adornee = head,
							AlwaysOnTop = true,
							Size = UDim2.fromOffset(160, 34),
							StudsOffset = Vector3.new(0, 2.6, 0),
							Parent = head,
						}, {
							New("TextLabel", {
								Name = "T",
								Size = UDim2.fromScale(1, 1),
								BackgroundTransparency = 1,
								Font = Enum.Font.GothamBold,
								TextSize = 13,
								TextStrokeTransparency = 0.3,
								RichText = true,
							}),
						})
						bb.T.Parent = bb
					end
					local txt = p.DisplayName .. "  [" .. role .. "]"
					local hrp = getHRP()
					if S.ESPDist and hrp and ch:FindFirstChild("HumanoidRootPart") then
						local d = math.floor((hrp.Position - ch.HumanoidRootPart.Position).Magnitude)
						txt = txt .. "\n" .. d .. " м"
					end
					bb.T.Text = txt
					bb.T.TextColor3 = color
				elseif bb then
					bb:Destroy()
				end
			end
		end
	end
end

task.spawn(function()
	while S.Running do
		if S.ESP then
			pcall(updateESP)
		end
		task.wait(0.2)
	end
end)

-- AIM
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function isVisible(part)
	local ignore = { part.Parent }
	if LP.Character then table.insert(ignore, LP.Character) end
	rayParams.FilterDescendantsInstances = ignore
	local origin = Camera.CFrame.Position
	return workspace:Raycast(origin, part.Position - origin, rayParams) == nil
end

local function getTarget()
	local best, bestDist
	local mouse = UIS:GetMouseLocation()
	local myRole = getRole(LP)

	local onlyMurderer
	if S.AimMode == "Только убийца" then
		onlyMurderer = true
	elseif S.AimMode == "Авто" then
		onlyMurderer = (myRole ~= "Убийца")
	else
		onlyMurderer = false
	end

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LP and p.Character then
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			local part = p.Character:FindFirstChild(S.AimPart)
			if hum and hum.Health > 0 and part then
				if onlyMurderer and getRole(p) ~= "Убийца" then continue end
				local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local d = (Vector2.new(pos.X, pos.Y) - mouse).Magnitude
					if d <= S.FOV and (not bestDist or d < bestDist) then
						if not S.WallCheck or isVisible(part) then
							best, bestDist = part, d
						end
					end
				end
			end
		end
	end
	return best
end

-- FLY
local flyBV, flyBG
local function stopFly()
	if flyBV then flyBV:Destroy() flyBV = nil end
	if flyBG then flyBG:Destroy() flyBG = nil end
	local hum = getHum()
	if hum then hum.PlatformStand = false end
end

local function startFly()
	local hrp, hum = getHRP(), getHum()
	if not hrp or not hum then return end
	stopFly()
	flyBV = New("BodyVelocity", {
		MaxForce = Vector3.new(9e9, 9e9, 9e9),
		Velocity = Vector3.zero,
		Parent = hrp,
	})
	flyBG = New("BodyGyro", {
		MaxTorque = Vector3.new(9e9, 9e9, 9e9),
		P = 9e4,
		CFrame = hrp.CFrame,
		Parent = hrp,
	})
	hum.PlatformStand = true
end

-- Главный цикл
local wasSpeed = false
Connect(RunService.RenderStepped, function()
	Camera = workspace.CurrentCamera

	-- FOV круг
	local showFov = S.Aim and S.ShowFOV
	fovCircle.Visible = showFov
	if showFov then
		local m = UIS:GetMouseLocation()
		fovCircle.Position = UDim2.fromOffset(m.X, m.Y)
		fovCircle.Size = UDim2.fromOffset(S.FOV * 2, S.FOV * 2)
	end

	-- Aim
	if S.Aim and (not S.RMBOnly or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then
		local t = getTarget()
		if t then
			local alpha = math.clamp(1 - S.Smooth / 100, 0.03, 1)
			local camPos = Camera.CFrame.Position
			Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(camPos, t.Position), alpha)
		end
	end

	-- Fly
	if S.Fly then
		local hrp = getHRP()
		if hrp then
			if not flyBV or not flyBV.Parent then startFly() end
			if flyBV and flyBG then
				local cf = Camera.CFrame
				local dir = Vector3.zero
				if UIS:IsKeyDown(Enum.KeyCode.W) then dir += cf.LookVector end
				if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= cf.LookVector end
				if UIS:IsKeyDown(Enum.KeyCode.D) then dir += cf.RightVector end
				if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= cf.RightVector end
				if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
				if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
				flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * S.FlySpeed or Vector3.zero
				flyBG.CFrame = cf
			end
		end
	end
end)

Connect(RunService.Heartbeat, function()
	local hum = getHum()
	if hum then
		if S.Speed then
			hum.WalkSpeed = S.SpeedValue
			wasSpeed = true
		elseif wasSpeed then
			hum.WalkSpeed = 16
			wasSpeed = false
		end
	end
end)

Connect(RunService.Stepped, function()
	if S.Noclip then
		local ch = getChar()
		if ch then
			for _, v in ipairs(ch:GetDescendants()) do
				if v:IsA("BasePart") and v.CanCollide then
					v.CanCollide = false
				end
			end
		end
	end
end)

Connect(LP.CharacterAdded, function()
	task.wait(0.5)
	if S.Fly then startFly() end
end)

--// ============ СТРАНИЦЫ ============
local pVisuals = AddTab("👁  Визуалы", 1)
local pCombat = AddTab("🎯  Аим", 2)
local pMove = AddTab("🚀  Движение", 3)
local pInfo = AddTab("ℹ  Инфо", 4)

-- Визуалы
Section(pVisuals, "ESP")
Toggle(pVisuals, "ESP игроков", S.ESP, function(v)
	S.ESP = v
	if not v then clearESP() end
end)
Toggle(pVisuals, "Показывать имена и роли", S.ESPNames, function(v) S.ESPNames = v end)
Toggle(pVisuals, "Показывать дистанцию", S.ESPDist, function(v) S.ESPDist = v end)
Section(pVisuals, "Цвета")
Info(pVisuals, "<font color='#ff3c3c'>■</font> Убийца   <font color='#4682ff'>■</font> Шериф   <font color='#46e678'>■</font> Мирный", 20)

-- Аим
Section(pCombat, "Аим")
Toggle(pCombat, "Включить аим", S.Aim, function(v) S.Aim = v end)
Toggle(pCombat, "Только при зажатой ПКМ", S.RMBOnly, function(v) S.RMBOnly = v end)
Toggle(pCombat, "Проверка стен", S.WallCheck, function(v) S.WallCheck = v end)
Toggle(pCombat, "Показывать FOV круг", S.ShowFOV, function(v) S.ShowFOV = v end)
Cycle(pCombat, "Режим цели", { "Авто", "Только убийца", "Ближайший" }, S.AimMode, function(v) S.AimMode = v end)
Cycle(pCombat, "Часть тела", { "Head", "HumanoidRootPart" }, S.AimPart, function(v) S.AimPart = v end)
Slider(pCombat, "Размер FOV", 50, 500, S.FOV, function(v) S.FOV = v end)
Slider(pCombat, "Плавность", 0, 95, S.Smooth, function(v) S.Smooth = v end)

-- Движение
Section(pMove, "Скорость")
Toggle(pMove, "Спидхак", S.Speed, function(v) S.Speed = v end)
Slider(pMove, "Скорость бега", 16, 120, S.SpeedValue, function(v) S.SpeedValue = v end)
Section(pMove, "Полёт")
local flyToggle = Toggle(pMove, "Fly (клавиша F)", S.Fly, function(v)
	S.Fly = v
	if v then startFly() else stopFly() end
end)
Slider(pMove, "Скорость полёта", 20, 200, S.FlySpeed, function(v) S.FlySpeed = v end)
Section(pMove, "Прочее")
Toggle(pMove, "Noclip", S.Noclip, function(v) S.Noclip = v end)

-- Инфо
Section(pInfo, "Управление")
Info(pInfo, "RightShift — открыть / скрыть меню\nF — вкл/выкл полёт\nПолёт: WASD, Space — вверх, LeftCtrl — вниз\nАим: зажми ПКМ (если включено)", 80)
Section(pInfo, "Аим режимы")
Info(pInfo, "Авто — если ты мирный/шериф, целишься в убийцу; если ты убийца — в ближайшего.", 50)
Button(pInfo, "Выгрузить скрипт", Color3.fromRGB(200, 60, 60), function()
	if getgenv then getgenv().MM2Hub_Unload() end
end)

SelectTab("👁  Визуалы")

--// Кнопки окна
local minimized = false
miniBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	body.Visible = not minimized
	TweenService:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {
		Size = minimized and UDim2.fromOffset(560, 44) or UDim2.fromOffset(560, 380),
	}):Play()
end)

local function Unload()
	if not S.Running then return end
	S.Running = false
	S.Fly = false
	S.Speed = false
	S.Noclip = false
	stopFly()
	clearESP()
	local hum = getHum()
	if hum then hum.WalkSpeed = 16 end
	for _, c in ipairs(connections) do
		pcall(function() c:Disconnect() end)
	end
	gui:Destroy()
end
if getgenv then getgenv().MM2Hub_Unload = Unload end
closeBtn.MouseButton1Click:Connect(Unload)

-- Горячие клавиши
Connect(UIS.InputBegan, function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		main.Visible = not main.Visible
	elseif input.KeyCode == Enum.KeyCode.F then
		flyToggle.Set(not flyToggle.Get())
	end
end)

-- Анимация появления
main.Size = UDim2.fromOffset(560, 0)
TweenService:Create(main, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Size = UDim2.fromOffset(560, 380),
}):Play()
Notify("MM2 Hub загружен • RightShift — меню")
