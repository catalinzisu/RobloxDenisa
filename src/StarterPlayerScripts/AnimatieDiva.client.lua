local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local finishPad = workspace:WaitForChild("FinishPad")
local playing = false

local PINK = Color3.fromRGB(255, 105, 180)
local LILAC = Color3.fromRGB(200, 150, 255)
local WHITE = Color3.fromRGB(255, 255, 255)

local function makeLabel(parent, text, height, yPos, color)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, yPos)
	label.Size = UDim2.fromScale(0.9, height)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = color
	label.TextTransparency = 1

	local stroke = Instance.new("UIStroke")
	stroke.Color = WHITE
	stroke.Thickness = 5
	stroke.Transparency = 1
	stroke.Parent = label

	local scale = Instance.new("UIScale")
	scale.Scale = 0.1
	scale.Parent = label

	label.Parent = parent
	return label, stroke, scale
end

local function popIn(label, stroke, scale)
	local info = TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(label, info, { TextTransparency = 0 }):Play()
	TweenService:Create(stroke, info, { Transparency = 0 }):Play()
	TweenService:Create(scale, info, { Scale = 1 }):Play()
end

local function playBirthday()
	if playing then return end
	playing = true

	local fanfare = finishPad:FindFirstChild("Fanfare")
	if fanfare then fanfare:Play() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "BirthdayGui"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	-- fundal roz transparent
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = PINK
	bg.BackgroundTransparency = 1
	bg.BorderSizePixel = 0
	bg.Parent = gui
	TweenService:Create(bg, TweenInfo.new(0.5), { BackgroundTransparency = 0.55 }):Play()

	local happy = { makeLabel(gui, "HAPPY", 0.14, 0.2, WHITE) }
	local birthday = { makeLabel(gui, "BIRTHDAY", 0.14, 0.36, WHITE) }
	local diva = { makeLabel(gui, "DIVAAAAA 💖", 0.3, 0.62, LILAC) }

	task.wait(0.4)
	popIn(table.unpack(happy))
	task.wait(1)
	popIn(table.unpack(birthday))
	task.wait(1.2)
	popIn(table.unpack(diva))

	-- DIVA pulsează
	task.wait(0.6)
	local divaScale = diva[3]
	local pulse = TweenService:Create(divaScale,
		TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Scale = 1.12 })
	pulse:Play()

	-- DIVA schimbă culoarea roz ↔ lila
	local colorPulse = TweenService:Create(diva[1],
		TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ TextColor3 = PINK })
	colorPulse:Play()

	task.wait(8)
	pulse:Cancel()
	colorPulse:Cancel()

	-- dispare încet
	local fade = TweenInfo.new(1)
	TweenService:Create(bg, fade, { BackgroundTransparency = 1 }):Play()
	for _, set in { happy, birthday, diva } do
		TweenService:Create(set[1], fade, { TextTransparency = 1 }):Play()
		TweenService:Create(set[2], fade, { Transparency = 1 }):Play()
	end
	task.wait(1.2)
	gui:Destroy()

	task.wait(10) -- se poate relua după 10 secunde
	playing = false
end

finishPad.Touched:Connect(function(hit)
	if hit.Parent == player.Character then
		task.spawn(playBirthday)
	end
end)
