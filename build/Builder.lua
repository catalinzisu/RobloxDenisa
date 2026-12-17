--[[
	🎀 HAPPY BIRTHDAY DIVA — constructorul hărții

	CUM SE FOLOSEȘTE
	1. Roblox Studio → New → Baseplate
	2. View → Command Bar
	3. Lipește TOT fișierul ăsta în Command Bar și apasă Enter
	4. Gata. Îl poți rula din nou oricând (ex. după ce pui ID-urile de mai jos):
	   șterge doar ce a construit el data trecută și reface totul.
	   Ctrl+Z anulează o rulare întreagă.

	NU edita build/Builder.lua de mână: e generat din tools/Builder.template.lua
	și din scripturile din src/ (python tools/make_builder.py).
]]

---------------------------------------------------------------------------
-- ⚙️ CONFIG — ID-uri de poze / sunete (doar cifrele, ex. "1234567890"; gol = fără)
-- Sunetele sunt din Creator Store (creatori verificați). Sunetele snack-urilor
-- sunt mai jos, în SNACKS.
---------------------------------------------------------------------------
local IMAGES = {
	CincToGo = "", -- logo-ul 5 to go, pe tejghea
	Poza = "", -- (opțional) poza ei, în rama din camera surpriză
	Confetti = "", -- (opțional) textura de confetti
}

local SOUNDS = {
	KeyClick = "9113147007", -- Apple Keyboard 98 (tastele HAPPYBIRTHDAY)
	Squish = "105700379238132", -- Squish a Dumpling (gogoșelele)
	Fanfare = "9117240781", -- Party Horn 7 (camera surpriză)
	Sip = "9113861348", -- Comic Slurp 1 (latte)
	Music = "",
}

-- Dacă textul de pe taste apare culcat/întors, schimbă în 90, 180 sau -90.
local KEY_TEXT_YAW = 0

---------------------------------------------------------------------------
-- 🎨 Paleta (din README)
---------------------------------------------------------------------------
local PINK = Color3.fromRGB(255, 105, 180)
local PASTEL = Color3.fromRGB(255, 192, 218)
-- gogoșelele din poză: roz, portocalii și crem, cu zahăr
local DONUT = Color3.fromRGB(228, 135, 155)
local DONUT_DARK = Color3.fromRGB(208, 128, 62)
local DONUT_GOLD = Color3.fromRGB(240, 205, 170)
-- snack-urile 3D
local CHIP = Color3.fromRGB(238, 190, 105)
local CHIP_DARK = Color3.fromRGB(200, 135, 58)
local BUENO_WHITE = Color3.fromRGB(250, 244, 230)
local COCOA = Color3.fromRGB(95, 60, 40)
local HAZELNUT = Color3.fromRGB(205, 155, 100)
local BISCUIT = Color3.fromRGB(225, 165, 90)
local BISCUIT_DARK = Color3.fromRGB(190, 125, 60)
local BISCUIT_LIGHT = Color3.fromRGB(242, 192, 118)
local NUTELLA = Color3.fromRGB(80, 45, 25)
local LILAC = Color3.fromRGB(200, 150, 255)
local CREAM = Color3.fromRGB(255, 245, 250)
local GOLD = Color3.fromRGB(255, 215, 120)
local BLACK = Color3.fromRGB(30, 30, 35)
local WHITE = Color3.fromRGB(255, 255, 255)
local BABY_BLUE = Color3.fromRGB(150, 200, 255)
local FROG = Color3.fromRGB(140, 215, 125)
local BEAR = Color3.fromRGB(225, 185, 150)
local PLUM = Color3.fromRGB(70, 50, 90)

-- tastele din Zona 1, în ordinea de pe traseu
-- sounds: id = asset id din Creator Store, clip = câte secunde se aude
local SNACKS = {
	{
		name = "VivaCocos",
		kind = "Pillow",
		crust = Color3.fromRGB(150, 95, 55),
		seam = Color3.fromRGB(120, 72, 40),
		cream = Color3.fromRGB(252, 252, 247),
		flakes = true,
		sounds = { { id = "85966377291898", volume = 1, clip = 1 } }, -- crunch
	},
	{
		name = "VivaVanilie",
		kind = "Pillow",
		crust = Color3.fromRGB(200, 145, 85),
		seam = Color3.fromRGB(170, 115, 60),
		cream = Color3.fromRGB(255, 236, 170),
		sounds = { { id = "85966377291898", volume = 1, clip = 1 } }, -- crunch
	},
	{
		name = "VivaChips",
		kind = "Chip",
		sounds = {
			{ id = "120048375176233", volume = 1, clip = 1.3 }, -- Chips eating sound effect 3
			{ id = "9117409728", volume = 0.35 }, -- foșnet de pungă
		},
	},
	{
		name = "KinderBuenoWhite",
		kind = "Bueno",
		sounds = { { id = "86241549825497", volume = 1, clip = 1.3 } }, -- eat_chocolate2
	},
	{
		name = "NutellaBiscuits",
		kind = "Biscuit",
		sounds = { { id = "121728539387435", volume = 1, clip = 1.3 } }, -- eat_cookie2
	},
}

local SOURCES = {
	TasteSiGogosele = [=[
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local function getPlayerFromHit(hit)
	local character = hit.Parent
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		return Players:GetPlayerFromCharacter(character), humanoid
	end
end

-- cântă toate sunetele din obiect; atributul "Clip" (secunde) îl oprește mai devreme
local playCount = {}
local function playSound(part)
	for _, sound in part:GetChildren() do
		if sound:IsA("Sound") then
			sound.PlaybackSpeed = 0.95 + math.random() * 0.12 -- mic variaj, sună mai natural
			sound.TimePosition = 0
			sound:Play()
			local clip = sound:GetAttribute("Clip")
			if clip then
				local n = (playCount[sound] or 0) + 1
				playCount[sound] = n
				task.delay(clip, function()
					if playCount[sound] == n then
						sound:Stop()
					end
				end)
			end
		end
	end
end

-- ⌨️ TASTE: coboară, fac click, revin
local PRESS_DEPTH = 0.7
local downInfo = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local upInfo = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local function setupKey(key)
	if not key:IsA("BasePart") then return end
	key.Anchored = true
	local original = key.CFrame
	local busy = false

	key.Touched:Connect(function(hit)
		if busy then return end
		local player = getPlayerFromHit(hit)
		if not player then return end
		busy = true
		playSound(key)
		TweenService:Create(key, downInfo, { CFrame = original - Vector3.new(0, PRESS_DEPTH, 0) }):Play()
		task.wait(0.3)
		TweenService:Create(key, upInfo, { CFrame = original }):Play()
		task.wait(0.25)
		busy = false
	end)
end

-- 🍩 GOGOȘELE: se strivesc și revin elastic
local squishInfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local bounceInfo = TweenInfo.new(0.6, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)

local function setupSquishy(donut)
	if not donut:IsA("BasePart") then return end
	donut.Anchored = true
	local originalSize = donut.Size
	local originalCFrame = donut.CFrame
	local busy = false

	donut.Touched:Connect(function(hit)
		if busy then return end
		local player = getPlayerFromHit(hit)
		if not player then return end
		busy = true
		playSound(donut)
		local squished = Vector3.new(originalSize.X * 1.2, originalSize.Y * 0.55, originalSize.Z * 1.2)
		local drop = (originalSize.Y - squished.Y) / 2 -- baza rămâne pe loc
		TweenService:Create(donut, squishInfo, {
			Size = squished,
			CFrame = originalCFrame - Vector3.new(0, drop, 0),
		}):Play()
		task.wait(0.15)
		TweenService:Create(donut, bounceInfo, { Size = originalSize, CFrame = originalCFrame }):Play()
		task.wait(0.4)
		busy = false
	end)
end

-- 💀 GLAZURA ROZ: te trimite la checkpoint
local function setupKill(part)
	if not part:IsA("BasePart") then return end
	part.Touched:Connect(function(hit)
		local _, humanoid = getPlayerFromHit(hit)
		if humanoid then humanoid.Health = 0 end
	end)
end

local function bind(tag, fn)
	for _, inst in CollectionService:GetTagged(tag) do fn(inst) end
	CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
end

bind("PressKey", setupKey)
bind("Squishy", setupSquishy)
bind("Kill", setupKill)
]=],
	Checkpoints = [=[
local Players = game:GetService("Players")
local checkpoints = workspace:WaitForChild("Checkpoints")

Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local stage = Instance.new("IntValue")
	stage.Name = "Stage"
	stage.Value = 0
	stage.Parent = leaderstats

	player.CharacterAdded:Connect(function(character)
		local cp = checkpoints:FindFirstChild(tostring(stage.Value))
		if cp then
			character:WaitForChild("HumanoidRootPart")
			task.wait(0.1)
			character:PivotTo(cp.CFrame + Vector3.new(0, 4, 0))
		end
	end)
end)

for _, cp in checkpoints:GetChildren() do
	if cp:IsA("BasePart") then
		cp.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if not player then return end
			local n = tonumber(cp.Name)
			local stage = player.leaderstats.Stage
			if n and n > stage.Value then
				stage.Value = n
			end
		end)
	end
end
]=],
	AnimatieDiva = [=[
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
]=],
	TejgheaPrompt = [=[
local ServerStorage = game:GetService("ServerStorage")
local prompt = script.Parent
local latte = ServerStorage:WaitForChild("Latte")

prompt.Triggered:Connect(function(player)
	local backpack = player:FindFirstChild("Backpack")
	local character = player.Character
	if not backpack then return end
	-- un singur latte odată
	if backpack:FindFirstChild("Latte") or (character and character:FindFirstChild("Latte")) then
		return
	end
	latte:Clone().Parent = backpack
end)
]=],
	LatteSip = [=[
local tool = script.Parent
local handle = tool:WaitForChild("Handle")
local sip = handle:FindFirstChild("Sip")
local cooldown = false

tool.Activated:Connect(function()
	if cooldown then return end
	cooldown = true
	if sip then sip:Play() end
	task.wait(1)
	cooldown = false
end)
]=],
}

---------------------------------------------------------------------------
-- 🔧 Utilitare
---------------------------------------------------------------------------
local CollectionService = game:GetService("CollectionService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local SoundService = game:GetService("SoundService")
local StarterPlayer = game:GetService("StarterPlayer")

local FORWARD = Vector3.new(1, 0, 0) -- traseul merge spre +X

local function asset(id)
	if id and id ~= "" then
		return "rbxassetid://" .. id
	end
	return ""
end

local function new(className, props, parent)
	local inst = Instance.new(className)
	for k, v in props do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

-- o Part ancorată, nerotită, cu fața de sus la înălțimea `top`
-- (Front = -Z, Back = +Z, Left = -X, Right = +X)
local function block(parent, name, size, x, top, z, color, extra)
	local part = new("Part", {
		Name = name,
		Size = size,
		CFrame = CFrame.new(x, top - size.Y / 2, z),
		Anchored = true,
		Color = color,
		Material = Enum.Material.SmoothPlastic,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
	}, parent)
	if extra then
		for k, v in extra do
			part[k] = v
		end
	end
	return part
end

-- cilindru vertical (Part.Shape = Cylinder are axa pe X, așa că îl rotim)
local function cylinder(parent, name, height, diameter, x, bottom, z, color, extra)
	local part = new("Part", {
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(height, diameter, diameter),
		CFrame = CFrame.new(x, bottom + height / 2, z) * CFrame.Angles(0, 0, math.rad(90)),
		Anchored = true,
		Color = color,
		Material = Enum.Material.SmoothPlastic,
	}, parent)
	if extra then
		for k, v in extra do
			part[k] = v
		end
	end
	return part
end

local function sound(parent, name, id, volume, extra)
	local s = new("Sound", { Name = name, SoundId = asset(id), Volume = volume }, parent)
	if extra then
		for k, v in extra do
			s[k] = v
		end
	end
	return s
end

local function surfaceText(part, face, text, textColor, bgColor)
	local gui = new("SurfaceGui", {
		Name = "Eticheta",
		Face = face,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 40,
		LightInfluence = 0.3,
	}, part)
	new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = bgColor and 0 or 1,
		BackgroundColor3 = bgColor or WHITE,
		Text = text,
		TextScaled = true,
		TextWrapped = true,
		TextColor3 = textColor,
		FontFace = Font.fromEnum(Enum.Font.FredokaOne),
	}, gui)
	return gui
end

local function decal(part, face, id)
	return new("Decal", { Name = "Poza", Face = face, Texture = asset(id) }, part)
end

-- elipsoid moale (Part + SpecialMesh Sphere), pentru plușuri și perne
local function blob(parent, name, size, cf, color)
	local part = new("Part", {
		Name = name,
		Size = size,
		CFrame = cf,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Color = color,
		Material = Enum.Material.Fabric,
	}, parent)
	new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, part)
	return part
end

---------------------------------------------------------------------------
-- 🧸 Plușuri (personaje originale, stil kawaii)
---------------------------------------------------------------------------
local PLUSHES = {
	Pisicuta = { body = BABY_BLUE, head = WHITE, ears = "cat", bow = PINK, nose = GOLD },
	Iepuras = { body = PINK, head = WHITE, ears = "bunny", earColor = WHITE, bow = LILAC },
	IepurasLila = { body = LILAC, head = WHITE, ears = "bunny", earColor = PLUM, bow = PINK },
	Broscuta = { body = FROG, head = FROG, ears = "frog" },
	Ursulet = { body = BEAR, head = BEAR, ears = "bear", bow = PINK, nose = Color3.fromRGB(110, 75, 60) },
}

-- `position` = unde stă (jos, la mijloc), `lookAt` = spre ce privește
local function plush(parent, kind, position, lookAt, scale)
	local t = PLUSHES[kind]
	local model = new("Model", { Name = "Plus_" .. kind }, parent)
	local base = CFrame.lookAt(position, Vector3.new(lookAt.X, position.Y, lookAt.Z))
	local EYE = Color3.fromRGB(40, 30, 40)

	-- coordonate locale: y în sus, -z = fața plușului
	local function piece(name, size, x, y, z, color, tilt)
		local cf = base * CFrame.new(x * scale, y * scale, z * scale)
		if tilt then
			cf *= CFrame.Angles(0, 0, math.rad(tilt))
		end
		return blob(model, name, size * scale, cf, color)
	end

	local function bow(x, y, z, color)
		piece("FundaMijloc", Vector3.new(0.35, 0.35, 0.3), x, y, z, color)
		piece("Funda", Vector3.new(0.65, 0.55, 0.3), x - 0.4, y, z, color, 15)
		piece("Funda", Vector3.new(0.65, 0.55, 0.3), x + 0.4, y, z, color, -15)
	end

	model.PrimaryPart = piece("Corp", Vector3.new(1.8, 1.8, 1.6), 0, 0.9, 0, t.body)
	piece("Cap", Vector3.new(2.6, 2.1, 2.1), 0, 2.75, 0, t.head)
	for _, sx in { -1, 1 } do
		piece("Picior", Vector3.new(0.6, 0.4, 0.7), 0.45 * sx, 0.2, -0.55, t.head)
		piece("Labuta", Vector3.new(0.5, 0.9, 0.5), 0.95 * sx, 1.1, -0.2, t.head)
		piece("Obraz", Vector3.new(0.38, 0.22, 0.1), 0.85 * sx, 2.5, -0.75, PASTEL)

		if t.ears == "frog" then
			piece("OchiAlb", Vector3.new(0.8, 0.8, 0.8), 0.6 * sx, 3.75, -0.2, WHITE)
			piece("Pupila", Vector3.new(0.3, 0.35, 0.15), 0.6 * sx, 3.75, -0.58, EYE)
		else
			piece("Ochi", Vector3.new(0.22, 0.32, 0.15), 0.55 * sx, 2.8, -0.93, EYE)
		end

		if t.ears == "cat" then
			piece("Ureche", Vector3.new(0.7, 0.8, 0.45), 0.85 * sx, 3.7, 0, t.head, -20 * sx)
		elseif t.ears == "bunny" then
			piece("Ureche", Vector3.new(0.6, 1.9, 0.4), 0.5 * sx, 4.5, 0.1, t.earColor, -10 * sx)
		elseif t.ears == "bear" then
			piece("Ureche", Vector3.new(0.7, 0.7, 0.35), 1.0 * sx, 3.6, 0, t.head)
		end
	end

	if t.ears == "frog" then
		piece("Gura", Vector3.new(0.8, 0.12, 0.1), 0, 2.45, -1.0, Color3.fromRGB(200, 70, 100))
	end
	if t.nose then
		piece("Nas", Vector3.new(0.25, 0.18, 0.12), 0, 2.6, -1.02, t.nose)
	end
	if t.bow then
		if t.ears == "cat" then
			bow(0.95, 3.6, -0.3, t.bow)
		elseif t.ears == "bunny" then
			bow(0, 3.75, -0.5, t.bow)
		else
			bow(0, 2.05, -0.75, t.bow) -- papion
		end
	end
	return model
end

local function addScript(className, name, source, parent)
	return new(className, { Name = name, Source = source }, parent)
end

---------------------------------------------------------------------------
-- 🧹 Curățenie: șterge ce a construit rularea anterioară
---------------------------------------------------------------------------
local function cleanup()
	local targets = {
		{ workspace, "DivaMap" },
		{ workspace, "Checkpoints" },
		{ workspace, "FinishPad" },
		{ ServerScriptService, "TasteSiGogosele" },
		{ ServerScriptService, "Checkpoints" },
		{ StarterPlayer.StarterPlayerScripts, "AnimatieDiva" },
		{ ServerStorage, "Latte" },
		{ SoundService, "Muzica" },
		-- din template-ul Baseplate
		{ workspace, "Baseplate" },
		{ workspace, "SpawnLocation" },
	}
	for _, target in targets do
		local inst = target[1]:FindFirstChild(target[2])
		if inst then
			inst:Destroy()
		end
	end
	for _, child in Lighting:GetChildren() do
		if
			child:IsA("Atmosphere")
			or child:IsA("ColorCorrectionEffect")
			or child:IsA("BloomEffect")
			or child:IsA("SunRaysEffect")
		then
			child:Destroy()
		end
	end
end

---------------------------------------------------------------------------
-- 🌸 Atmosfera roz
---------------------------------------------------------------------------
local function buildLighting()
	Lighting.Ambient = Color3.fromRGB(255, 200, 225)
	Lighting.OutdoorAmbient = Color3.fromRGB(255, 190, 220)
	Lighting.Brightness = 3
	Lighting.ColorShift_Top = Color3.fromRGB(255, 205, 160) -- lumină caldă de vară
	new("Atmosphere", {
		Name = "DivaAtmosphere",
		Color = Color3.fromRGB(255, 182, 213),
		Decay = Color3.fromRGB(255, 140, 190),
		Density = 0.3,
		Glare = 0.5, -- strălucire mare în jurul soarelui
		Haze = 1.2,
	}, Lighting)
	new("ColorCorrectionEffect", {
		Name = "DivaColor",
		TintColor = Color3.fromRGB(255, 236, 232),
		Saturation = 0.15,
		Brightness = 0.03,
	}, Lighting)
	new("BloomEffect", { Name = "DivaBloom", Intensity = 0.6, Size = 30 }, Lighting)

	-- ☀️ soare MARE, cald, chiar în fața traseului
	local sky = Lighting:FindFirstChildOfClass("Sky") or new("Sky", { Name = "Sky" }, Lighting)
	sky.CelestialBodiesShown = true
	sky.SunAngularSize = 40
	new("SunRaysEffect", { Name = "DivaSunRays", Intensity = 0.12, Spread = 0.8 }, Lighting)

	-- alege ora la care soarele e jos-mediu pe cer și în direcția traseului (+X)
	local bestTime, bestScore = 15, -math.huge
	for step = 0, 120 do
		local t = 6 + step * 0.1
		Lighting.ClockTime = t
		local dir = Lighting:GetSunDirection()
		local elevation = math.deg(math.asin(dir.Y))
		local flat = Vector3.new(dir.X, 0, dir.Z)
		if flat.Magnitude > 0.01 and elevation >= 15 and elevation <= 35 then
			local score = flat.Unit:Dot(FORWARD) - math.abs(elevation - 25) / 100
			if score > bestScore then
				bestTime, bestScore = t, score
			end
		end
	end
	Lighting.ClockTime = bestTime

	sound(SoundService, "Muzica", SOUNDS.Music, 0.3, { Looped = true, Playing = SOUNDS.Music ~= "" })
	Players.RespawnTime = 2
end

---------------------------------------------------------------------------
-- 🍫 Snack-uri 3D (tastele din Zona 1)
-- Tasta = o cutie invizibilă (pe ea calci și ea se mișcă); snack-ul e lipit
-- de ea cu WeldConstraint, așa că se apasă împreună cu ea.
---------------------------------------------------------------------------
local function deco(key, origin, name, size, offset, color, material, shape)
	local part = new("Part", {
		Name = name,
		Size = size,
		CFrame = origin * offset,
		Anchored = false,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Massless = true,
		CastShadow = shape ~= nil,
		Color = color,
		Material = material or Enum.Material.SmoothPlastic,
		TopSurface = Enum.SurfaceType.Smooth,
		BottomSurface = Enum.SurfaceType.Smooth,
	}, key)
	if shape == "sphere" then
		new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, part)
	elseif shape == "cylinder" then
		part.Shape = Enum.PartType.Cylinder
		part.Size = size
	end
	new("WeldConstraint", { Part0 = key, Part1 = part }, part)
	return part
end

local SAND = Enum.Material.Sand
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- cilindru culcat → vertical
local SNACK_BUILDERS = {}

-- perniță Viva (cocos / vanilie), cu crema ieșind spre jucător
function SNACK_BUILDERS.Pillow(key, o, snack)
	local crust = snack.crust
	deco(key, o, "Miez", Vector3.new(7, 1.8, 7), CFrame.new(0, -0.2, 0), crust, SAND)
	deco(key, o, "Pernita", Vector3.new(8.2, 2.6, 8.2), CFrame.new(0, -0.1, 0), crust, SAND, "sphere")
	for _, sz in { -1, 1 } do
		deco(key, o, "Margine", Vector3.new(8.4, 0.5, 1.3), CFrame.new(0, -0.3, 3.9 * sz), crust, SAND)
		for j = -3, 3 do
			deco(key, o, "Zimt", Vector3.new(0.18, 0.56, 1.32), CFrame.new(j * 1.15, -0.3, 3.9 * sz), snack.seam, SAND)
		end
	end
	deco(key, o, "Crema", Vector3.new(2.6, 1.3, 3), CFrame.new(-3.9, 0, 0), snack.cream, nil, "sphere")
	deco(
		key,
		o,
		"CremaVarf",
		Vector3.new(1.3, 1, 1.4),
		CFrame.new(-4.6, 0.45, 0) * CFrame.Angles(0, 0, math.rad(-25)),
		snack.cream,
		nil,
		"sphere"
	)
	if snack.flakes then
		local rng = Random.new(7)
		for _ = 1, 12 do
			local fx, fz = rng:NextNumber(-2.6, 2.6), rng:NextNumber(-2.6, 2.6)
			local r2 = (fx / 4.1) ^ 2 + (fz / 4.1) ^ 2
			local y = -0.1 + 1.3 * math.sqrt(math.max(0, 1 - r2)) + 0.02
			deco(
				key,
				o,
				"FulgCocos",
				Vector3.new(0.5, 0.08, 0.28),
				CFrame.new(fx, y, fz) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
				WHITE
			)
		end
	end
end

-- chips Viva în formă de pulpiță, cu model de vafă
function SNACK_BUILDERS.Chip(key, o)
	local h = 1.3
	deco(key, o, "Pulpa", Vector3.new(5.6, h, 5.4), CFrame.new(1, 0, 0), CHIP, SAND, "sphere")
	deco(key, o, "Picior", Vector3.new(3.2, 1, 1.7), CFrame.new(-2.6, -0.05, 0), CHIP, SAND)
	for _, sz in { -1, 1 } do
		deco(key, o, "Os", Vector3.new(1.6, 1, 1.5), CFrame.new(-4.2, -0.05, 0.7 * sz), CHIP, SAND, "sphere")
	end
	local diamond = CFrame.Angles(0, math.rad(45), 0)
	for gx = -1, 3 do
		for gz = -2, 2 do
			local lx, lz = gx * 1.05, gz * 1.05
			local r2 = ((lx - 1) / 2.8) ^ 2 + (lz / 2.7) ^ 2
			if r2 < 0.7 then
				local y = (h / 2) * math.sqrt(1 - r2) - 0.03
				deco(key, o, "Vafa", Vector3.new(0.5, 0.1, 0.5), CFrame.new(lx, y, lz) * diamond, CHIP_DARK, SAND)
			end
		end
	end
	for _, lx in { -3.4, -2.2 } do
		deco(key, o, "Vafa", Vector3.new(0.45, 0.1, 0.45), CFrame.new(lx, 0.47, 0) * diamond, CHIP_DARK, SAND)
	end
end

-- baton Kinder Bueno White: 4 cocoașe albe cu dungi de cacao
function SNACK_BUILDERS.Bueno(key, o)
	deco(key, o, "Baza", Vector3.new(4.6, 1.1, 11), CFrame.new(0, -0.55, 0), BUENO_WHITE)
	for i = 0, 3 do
		local z = -4.05 + i * 2.7
		deco(key, o, "Cocoasa", Vector3.new(4.4, 2, 2.75), CFrame.new(0, 0.1, z), BUENO_WHITE, nil, "sphere")
		for _, yaw in { 28, -28 } do
			deco(
				key,
				o,
				"DungaCacao",
				Vector3.new(2.6, 0.12, 0.22),
				CFrame.new(0, 1.06, z) * CFrame.Angles(0, math.rad(yaw), 0),
				COCOA
			)
		end
	end
	for _, sz in { -1, 1 } do
		deco(key, o, "Napolitana", Vector3.new(3.8, 1.4, 0.12), CFrame.new(0, -0.2, 5.52 * sz), HAZELNUT)
		deco(key, o, "CremaAlune", Vector3.new(2.6, 0.6, 0.14), CFrame.new(0, -0.2, 5.53 * sz), COCOA)
	end
end

-- biscuit Nutella: doi biscuiți rotunzi cu cremă la mijloc și o inimioară
function SNACK_BUILDERS.Biscuit(key, o)
	local function disc(name, height, diameter, x, y, z, color, material)
		return deco(
			key,
			o,
			name,
			Vector3.new(height, diameter, diameter),
			CFrame.new(x, y, z) * UPRIGHT,
			color,
			material,
			"cylinder"
		)
	end
	disc("BiscuitJos", 0.8, 8, 0, -0.7, 0, BISCUIT, SAND)
	disc("Nutella", 0.6, 7.5, 0, 0, 0, NUTELLA)
	disc("BiscuitSus", 0.8, 8, 0, 0.7, 0, BISCUIT, SAND)
	for i = 1, 22 do
		local a = i / 22 * math.pi * 2
		deco(
			key,
			o,
			"Bulina",
			Vector3.new(0.35, 0.35, 0.35),
			CFrame.new(math.cos(a) * 3.45, 1.1, math.sin(a) * 3.45),
			BISCUIT_DARK,
			SAND,
			"sphere"
		)
	end
	-- inimioara (vârful spre jucător)
	for _, sz in { -1, 1 } do
		disc("Inimioara", 0.2, 1.7, 0.45, 1.15, 0.6 * sz, BISCUIT_LIGHT, SAND)
	end
	deco(
		key,
		o,
		"Inimioara",
		Vector3.new(1.7, 0.2, 1.7),
		CFrame.new(-0.35, 1.15, 0) * CFrame.Angles(0, math.rad(45), 0),
		BISCUIT_LIGHT,
		SAND
	)
end

local SNACK_HITBOX = {
	Pillow = Vector3.new(8, 2.4, 8),
	Chip = Vector3.new(7.6, 1.3, 5.4),
	Bueno = Vector3.new(4.6, 2.2, 11),
	Biscuit = Vector3.new(2.2, 8, 8), -- cilindru: înălțime, diametru
}

local function snackKey(parent, snack, x, top, z)
	local size = SNACK_HITBOX[snack.kind]
	local k
	if snack.kind == "Biscuit" then
		k = cylinder(parent, snack.name, size.X, size.Y, x, top - size.X, z, BISCUIT)
	else
		k = block(parent, snack.name, size, x, top, z, WHITE)
	end
	k.Transparency = 1
	CollectionService:AddTag(k, "PressKey")
	for i, s in snack.sounds do
		local snd = sound(k, "Sunet" .. i, s.id, s.volume)
		if s.clip then
			snd:SetAttribute("Clip", s.clip)
		end
	end
	SNACK_BUILDERS[snack.kind](k, CFrame.new(k.Position), snack)
	return k
end

---------------------------------------------------------------------------
-- 🛤️ Traseul
---------------------------------------------------------------------------
local BASE = 10 -- înălțimea traseului
local map, checkpoints

local function checkpoint(n, x, top)
	local cp = block(checkpoints, tostring(n), Vector3.new(12, 1, 12), x, top, 0, GOLD, {
		Material = Enum.Material.Neon,
	})
	cp.CFrame = CFrame.lookAt(cp.Position, cp.Position + FORWARD) -- reapari cu fața spre traseu
	surfaceText(cp, Enum.NormalId.Top, "⭐ " .. n, WHITE)
	return cp
end

local function key(parent, size, x, top, z, color, textColor, text)
	local k = block(parent, "Tasta", size, x, top, z, color)
	k.CFrame = CFrame.lookAt(k.Position, k.Position + FORWARD) * CFrame.Angles(0, math.rad(KEY_TEXT_YAW), 0)
	CollectionService:AddTag(k, "PressKey")
	sound(k, "Click", SOUNDS.KeyClick, 0.6)
	surfaceText(k, Enum.NormalId.Top, text, textColor)
	return k
end

-- zigzag care pornește și se termină pe z = 0
local function wave(i, n, amplitude)
	return amplitude * math.sin(2 * math.pi * i / (n + 1))
end

local function buildCourse()
	map = new("Folder", { Name = "DivaMap" }, workspace)
	checkpoints = new("Folder", { Name = "Checkpoints" }, workspace)

	-- spawn
	local spawnPos = Vector3.new(0, BASE - 0.5, 0)
	new("SpawnLocation", {
		Name = "SpawnRoz",
		Size = Vector3.new(14, 1, 14),
		CFrame = CFrame.lookAt(spawnPos, spawnPos + FORWARD),
		Anchored = true,
		Neutral = true,
		Duration = 0,
		Color = PASTEL,
		Material = Enum.Material.SmoothPlastic,
	}, map)
	plush(map, "Pisicuta", Vector3.new(5, BASE, -5.5), Vector3.new(0, BASE, 0), 0.9)
	plush(map, "Iepuras", Vector3.new(5, BASE, 5.5), Vector3.new(0, BASE, 0), 0.9)

	-- ZONA 1: tastatura de snacks
	local zone1 = new("Folder", { Name = "Zona1_Snacks" }, map)
	local n1 = 25
	local x = 0
	for i = 1, n1 do
		x = 4 + i * 11
		local snack = SNACKS[(i - 1) % #SNACKS + 1]
		snackKey(zone1, snack, x, BASE + 1 + 1.2 * math.sin(i * 0.7), wave(i, n1, 6))
	end
	x += 13
	checkpoint(1, x, BASE)

	-- ZONA 2: drumul de gogoșele
	local zone2 = new("Folder", { Name = "Zona2_Gogosele" }, map)
	local donutColors = { DONUT, DONUT_DARK, DONUT_GOLD }
	local n2 = 12
	x += 3
	for i = 1, n2 do
		x += 10
		local donut = block(
			zone2,
			"Gogoasa",
			Vector3.new(7, 3, 7),
			x,
			BASE + 1 + 1.5 * math.sin(i * 0.9),
			wave(i, n2, 7),
			donutColors[(i - 1) % #donutColors + 1],
			{ Material = Enum.Material.Sand }
		)
		new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, donut)
		CollectionService:AddTag(donut, "Squishy")
		sound(donut, "Squish", SOUNDS.Squish, 0.7)
	end
	x += 13
	checkpoint(2, x, BASE)

	-- ZONA 3: tastatura finală (mai mici, urcă ușor) — scrie HAPPYBIRTHDAY
	local zone3 = new("Folder", { Name = "Zona3_Final" }, map)
	local letters = "HAPPYBIRTHDAY"
	local n3 = #letters
	local top = BASE
	x += 2
	for i = 1, n3 do
		x += 10
		top = BASE + 1 + i * 0.8
		local pink = i % 2 == 1
		key(
			zone3,
			Vector3.new(6, 2, 6),
			x,
			top,
			wave(i, n3, 4),
			pink and PINK or LILAC,
			WHITE,
			letters:sub(i, i)
		)
	end
	x += 12
	local finalTop = top + 1
	checkpoint(3, x, finalTop)

	-- glazura roz de dedesubt
	local courseEnd = x + 80
	local glaze = new("Part", {
		Name = "Glazura",
		Size = Vector3.new(courseEnd + 200, 2, 220),
		CFrame = CFrame.new(courseEnd / 2, 0, 0),
		Anchored = true,
		Color = PINK,
		Material = Enum.Material.Glass,
		Transparency = 0.15,
	}, map)
	CollectionService:AddTag(glaze, "Kill")

	return x + 6, finalTop
end

---------------------------------------------------------------------------
-- 🎂 Camera surpriză + ☕ colțul 5 to go
---------------------------------------------------------------------------
local function buildRoom(startX, floorTop)
	local room = new("Folder", { Name = "CameraSurpriza" }, map)
	local W = 64 -- latura camerei
	local cx = startX + 2 + W / 2
	local y = floorTop
	local wallH = 18

	block(room, "Podea", Vector3.new(W, 1, W), cx, y, 0, PASTEL)

	local function wall(name, size, x, z)
		block(room, name, size, x, y + size.Y, z, PINK)
	end
	local half = W / 2
	wall("PereteSpate", Vector3.new(1, wallH, W), cx + half, 0)
	wall("PereteStanga", Vector3.new(W, wallH, 1), cx, -half)
	wall("PereteDreapta", Vector3.new(W, wallH, 1), cx, half)
	local door = 14
	local seg = (W - door) / 2
	wall("PereteFata1", Vector3.new(1, wallH, seg), cx - half, -half + seg / 2)
	wall("PereteFata2", Vector3.new(1, wallH, seg), cx - half, half - seg / 2)

	-- FinishPad (Script 3 îl caută exact cu numele ăsta, direct în Workspace)
	local pad = block(workspace, "FinishPad", Vector3.new(12, 0.4, 12), cx - half + 8, y + 0.4, 0, PINK, {
		Material = Enum.Material.Neon,
		Transparency = 0.5,
		CanCollide = false,
	})
	sound(pad, "Fanfare", SOUNDS.Fanfare, 1)

	-- banner pe peretele din spate
	local banner = block(room, "Banner", Vector3.new(0.4, 6, 40), cx + half - 0.8, y + wallH - 2, 0, CREAM)
	surfaceText(banner, Enum.NormalId.Left, "🎀 HAPPY BIRTHDAY DIVA 🎀", PINK)

	-- tortul
	local cakeX, cakeZ = cx + 4, -6
	cylinder(room, "Tort1", 4, 12, cakeX, y, cakeZ, PINK)
	cylinder(room, "Tort2", 3.5, 9, cakeX, y + 4, cakeZ, CREAM)
	cylinder(room, "Tort3", 3, 6, cakeX, y + 7.5, cakeZ, PINK)
	for i = 1, 5 do
		local a = i / 5 * math.pi * 2
		local lx, lz = cakeX + math.cos(a) * 1.8, cakeZ + math.sin(a) * 1.8
		cylinder(room, "Lumanare", 1.6, 0.35, lx, y + 10.5, lz, GOLD)
		local flame = new("Part", {
			Name = "Flacara",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(0.45, 0.45, 0.45),
			CFrame = CFrame.new(lx, y + 12.35, lz),
			Anchored = true,
			CanCollide = false,
			Color = Color3.fromRGB(255, 200, 80),
			Material = Enum.Material.Neon,
		}, room)
		new("PointLight", { Color = Color3.fromRGB(255, 190, 120), Range = 8, Brightness = 1 }, flame)
	end

	-- baloane
	local balloonColors = { PINK, LILAC, CREAM, PASTEL }
	local spots = {
		{ -24, -24 },
		{ 24, -24 },
		{ -10, 26 },
		{ 26, 0 },
		{ 12, -26 },
		{ -26, -12 },
		{ -26, 12 },
	}
	for i, spot in spots do
		local bx, bz = cx + spot[1], spot[2]
		local h = 9 + (i % 3) * 2
		new("Part", {
			Name = "Balon",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(3.5, 3.5, 3.5),
			CFrame = CFrame.new(bx, y + h, bz),
			Anchored = true,
			CanCollide = false,
			Color = balloonColors[(i - 1) % #balloonColors + 1],
			Material = Enum.Material.SmoothPlastic,
			Reflectance = 0.1,
		}, room)
		block(room, "Sfoara", Vector3.new(0.1, h - 1.75, 0.1), bx, y + h - 1.75, bz, WHITE, { CanCollide = false })
	end

	------------------------------------------------------------------
	-- 🛋️ Colțul cu canapea și plușuri (peretele din stânga)
	------------------------------------------------------------------
	local cozy = new("Folder", { Name = "ColtCanapea" }, room)
	local fabric = { Material = Enum.Material.Fabric }
	local sofaX, sofaZ = cx - 10, -half + 4
	local facing = Vector3.new(0, 0, 1) -- canapeaua privește spre mijlocul camerei

	cylinder(cozy, "Covor", 0.1, 12, sofaX, y, sofaZ + 7, LILAC, { Material = Enum.Material.Fabric, CanCollide = false })
	block(cozy, "BazaCanapea", Vector3.new(16, 2, 5), sofaX, y + 2, sofaZ, PINK, fabric)
	block(cozy, "Spatar", Vector3.new(16, 4.5, 1.2), sofaX, y + 6.5, sofaZ - 1.9, PINK, fabric)
	for _, sx in { -1, 1 } do
		block(cozy, "Brat", Vector3.new(1.2, 4.4, 5), sofaX + 7.6 * sx, y + 4.4, sofaZ, PINK, fabric)
		blob(cozy, "Perna", Vector3.new(2.2, 2.2, 0.8), CFrame.new(sofaX + 5.2 * sx, y + 4, sofaZ - 0.9) * CFrame.Angles(0, 0, math.rad(12 * sx)), LILAC)
	end
	for i = -1, 1 do
		local pos = Vector3.new(sofaX + i * 4.6, y + 2.4, sofaZ + 0.6)
		new("Seat", {
			Name = "PernaSezut",
			Size = Vector3.new(4.4, 0.8, 3.8),
			CFrame = CFrame.lookAt(pos, pos + facing),
			Anchored = true,
			Color = PASTEL,
			Material = Enum.Material.Fabric,
		}, cozy)
	end

	local center = Vector3.new(cx, y, 0)
	plush(cozy, "Pisicuta", Vector3.new(sofaX - 7.6, y + 4.4, sofaZ), Vector3.new(sofaX - 7.6, y, sofaZ + 10), 0.5)
	plush(cozy, "Iepuras", Vector3.new(sofaX + 7.6, y + 4.4, sofaZ), Vector3.new(sofaX + 7.6, y, sofaZ + 10), 0.5)
	plush(cozy, "Broscuta", Vector3.new(cx - 21, y, -24), center, 1.1)
	plush(cozy, "IepurasLila", Vector3.new(cx + 1, y, -24), center, 1.1)
	-- ursulețul mare te întâmpină la intrare
	plush(cozy, "Ursulet", Vector3.new(cx - 23, y, 21), Vector3.new(cx - 32, y, 0), 2.4)

	-- confetti
	for i = -1, 1 do
		local emitterPart = new("Part", {
			Name = "Confetti",
			Size = Vector3.new(18, 1, 18),
			CFrame = CFrame.new(cx + i * 18, y + wallH, i * 8),
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
		}, room)
		local emitter = new("ParticleEmitter", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, PINK),
				ColorSequenceKeypoint.new(0.5, LILAC),
				ColorSequenceKeypoint.new(1, WHITE),
			}),
			Rate = 40,
			Lifetime = NumberRange.new(4),
			Speed = NumberRange.new(5),
			SpreadAngle = Vector2.new(30, 30),
			Size = NumberSequence.new(0.3),
			Acceleration = Vector3.new(0, -5, 0),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(100, 200),
			EmissionDirection = Enum.NormalId.Bottom,
		}, emitterPart)
		if IMAGES.Confetti ~= "" then
			emitter.Texture = asset(IMAGES.Confetti)
		end
	end

	-- (opțional) poza ei într-o ramă, pe peretele din stânga
	if IMAGES.Poza ~= "" then
		local frame = block(room, "Rama", Vector3.new(12, 10, 0.6), cx - 8, y + 13, -half + 0.8, GOLD)
		frame.CFrame = CFrame.lookAt(frame.Position, frame.Position + Vector3.new(0, 0, 1))
		local photo = block(room, "Poza", Vector3.new(10.6, 8.6, 0.2), cx - 8, y + 12.3, -half + 1.2, WHITE)
		photo.CFrame = CFrame.lookAt(photo.Position, photo.Position + Vector3.new(0, 0, 1))
		decal(photo, Enum.NormalId.Front, IMAGES.Poza)
	end

	------------------------------------------------------------------
	-- ☕ Colțul 5 to go (în colțul din dreapta-spate)
	------------------------------------------------------------------
	local cafe = new("Folder", { Name = "Cafea5toGo" }, room)
	local counterX, counterZ = cx + half - 5, 20
	local counter = block(cafe, "Tejghea", Vector3.new(4, 4, 16), counterX, y + 4, counterZ, BLACK)
	block(cafe, "Blat", Vector3.new(4.6, 0.4, 16.6), counterX, y + 4.4, counterZ, WHITE)
	if IMAGES.CincToGo ~= "" then
		decal(counter, Enum.NormalId.Left, IMAGES.CincToGo)
	else
		surfaceText(counter, Enum.NormalId.Left, "5 to go ☕", WHITE, BLACK)
	end

	-- espressor
	block(cafe, "Espressor", Vector3.new(2.5, 3, 3.5), counterX + 0.5, y + 7.4, counterZ + 4, Color3.fromRGB(180, 180, 190), {
		Material = Enum.Material.Metal,
	})
	block(cafe, "EspressorFata", Vector3.new(0.3, 1.2, 2.5), counterX - 0.9, y + 6.4, counterZ + 4, BLACK)

	local prompt = new("ProximityPrompt", {
		Name = "IaLatte",
		ActionText = "Ia un latte ☕",
		ObjectText = "5 to go",
		HoldDuration = 0.5,
		MaxActivationDistance = 12,
		RequiresLineOfSight = false,
	}, counter)
	addScript("Script", "TejgheaPrompt", SOURCES.TejgheaPrompt, prompt)

	-- măsuța
	local tableX, tableZ = cx + 10, 20
	cylinder(cafe, "PiciorMasa", 3.4, 0.6, tableX, y, tableZ, WHITE)
	cylinder(cafe, "BlatMasa", 0.4, 6, tableX, y + 3.4, tableZ, CREAM)
	cylinder(cafe, "Tulpina", 1.2, 0.15, tableX, y + 3.8, tableZ, Color3.fromRGB(120, 200, 120))
	new("Part", {
		Name = "Floare",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(0.9, 0.9, 0.9),
		CFrame = CFrame.new(tableX, y + 5.2, tableZ),
		Anchored = true,
		Color = PINK,
		Material = Enum.Material.SmoothPlastic,
	}, cafe)

	-- două scăunele cu fața spre masă
	for _, side in { -1, 1 } do
		local seatPos = Vector3.new(tableX + side * 5, y + 2, tableZ)
		local look = CFrame.lookAt(seatPos, Vector3.new(tableX, seatPos.Y, tableZ))
		new("Seat", {
			Name = "Scaunel",
			Size = Vector3.new(2.4, 0.6, 2.4),
			CFrame = look,
			Anchored = true,
			Color = PINK,
			Material = Enum.Material.SmoothPlastic,
		}, cafe)
		new("Part", {
			Name = "Spatar",
			Size = Vector3.new(2.4, 2.6, 0.4),
			CFrame = look * CFrame.new(0, 1.5, 1.1),
			Anchored = true,
			Color = PINK,
			Material = Enum.Material.SmoothPlastic,
		}, cafe)
		block(cafe, "PiciorScaun", Vector3.new(0.4, 1.7, 0.4), seatPos.X, y + 1.7, seatPos.Z, WHITE)
	end
end

---------------------------------------------------------------------------
-- 🥤 Tool-ul Latte (în ServerStorage)
---------------------------------------------------------------------------
local function buildLatte()
	local tool = new("Tool", { Name = "Latte", CanBeDropped = false, ToolTip = "Latte de la 5 to go" }, ServerStorage)
	local handle = new("Part", {
		Name = "Handle",
		Size = Vector3.new(0.8, 1.2, 0.8),
		Color = WHITE,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Massless = true,
	}, tool)
	new("SpecialMesh", { MeshType = Enum.MeshType.Cylinder }, handle)
	sound(handle, "Sip", SOUNDS.Sip, 0.8)

	local lid = new("Part", {
		Name = "Capac",
		Size = Vector3.new(0.85, 0.2, 0.85),
		CFrame = handle.CFrame * CFrame.new(0, 0.7, 0),
		Color = PINK,
		Material = Enum.Material.SmoothPlastic,
		CanCollide = false,
		Massless = true,
	}, tool)
	new("SpecialMesh", { MeshType = Enum.MeshType.Cylinder }, lid)
	new("WeldConstraint", { Part0 = handle, Part1 = lid }, handle)

	addScript("Script", "LatteSip", SOURCES.LatteSip, tool)
end

---------------------------------------------------------------------------
-- 📜 Scripturile de joc
---------------------------------------------------------------------------
local function installScripts()
	addScript("Script", "TasteSiGogosele", SOURCES.TasteSiGogosele, ServerScriptService)
	addScript("Script", "Checkpoints", SOURCES.Checkpoints, ServerScriptService)
	addScript("LocalScript", "AnimatieDiva", SOURCES.AnimatieDiva, StarterPlayer.StarterPlayerScripts)
end

---------------------------------------------------------------------------
-- ▶️ Rulează
---------------------------------------------------------------------------
local _, recording = pcall(ChangeHistoryService.TryBeginRecording, ChangeHistoryService, "Construieste harta DIVA")
local ok, err = pcall(function()
	cleanup()
	buildLighting()
	local roomX, roomTop = buildCourse()
	buildRoom(roomX, roomTop)
	buildLatte()
	installScripts()
end)
if type(recording) == "string" then
	pcall(
		ChangeHistoryService.FinishRecording,
		ChangeHistoryService,
		recording,
		ok and Enum.FinishRecordingOperation.Commit or Enum.FinishRecordingOperation.Cancel
	)
end
if ok then
	print("🎀 Harta DIVA e gata! Apasă F5 ca s-o testezi.")
else
	warn("❌ Constructorul a dat eroare: " .. tostring(err))
end
