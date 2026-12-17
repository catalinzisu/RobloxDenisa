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
	Ding = "4612374495", -- clinchet la checkpoint
	Boing = "131916027000817", -- jeleurile pe care sari
	Gift = "9117241274", -- Party Horn 12 (cadourile)
	-- Melodie licențiată din Creator Store (dance-pop, voce feminină).
	-- Zara Larsson nu există în Creator Store; vezi README pentru alte variante.
	Music = "120317635822527", -- Happy Birthday Soulful Dance Pop (Female)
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
		mesh = "PernitaCocos",
		halves = { "PernitaCocosStanga", "PernitaCocosDreapta" },
		creamMesh = "CremaCocos",
		crust = Color3.fromRGB(150, 95, 55),
		seam = Color3.fromRGB(120, 72, 40),
		cream = Color3.fromRGB(252, 252, 247),
		flakes = true,
		sounds = { { id = "85966377291898", volume = 1, clip = 1 } }, -- crunch
	},
	{
		name = "VivaVanilie",
		kind = "Pillow",
		mesh = "PernitaVanilie",
		halves = { "PernitaVanilieStanga", "PernitaVanilieDreapta" },
		creamMesh = "CremaVanilie",
		crust = Color3.fromRGB(200, 145, 85),
		seam = Color3.fromRGB(170, 115, 60),
		cream = Color3.fromRGB(255, 236, 170),
		sounds = { { id = "85966377291898", volume = 1, clip = 1 } }, -- crunch
	},
	{
		name = "VivaChips",
		kind = "Chip",
		mesh = "Chips",
		sounds = {
			{ id = "120048375176233", volume = 1, clip = 1.3 }, -- Chips eating sound effect 3
			{ id = "9117409728", volume = 0.35 }, -- foșnet de pungă
		},
	},
	{
		name = "KinderBuenoWhite",
		kind = "Bueno",
		mesh = "Bueno",
		sounds = { { id = "86241549825497", volume = 1, clip = 1.3 } }, -- eat_chocolate2
	},
	{
		name = "NutellaBiscuits",
		kind = "Biscuit",
		mesh = "Biscuit",
		sounds = { { id = "121728539387435", volume = 1, clip = 1.3 } }, -- eat_cookie2
	},
}

local SOURCES = {
	TasteSiGogosele = [=[
-- ⌨️ Taste, 🍩 gogoșele și 💀 glazură
-- Funcționează pe tot ce are tag-ul PressKey, Squishy sau Kill.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local function getPlayerFromHit(hit)
	local character = hit.Parent
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		return Players:GetPlayerFromCharacter(character), humanoid
	end
end

-- jumătățile cutiei aliniate la axe pe care o ocupă o piesă, oricum ar fi rotită
local function halfExtents(cf, size)
	local h = size / 2
	local x, y, z = cf.XVector, cf.YVector, cf.ZVector
	return Vector3.new(
		math.abs(x.X) * h.X + math.abs(y.X) * h.Y + math.abs(z.X) * h.Z,
		math.abs(x.Y) * h.X + math.abs(y.Y) * h.Y + math.abs(z.Y) * h.Z,
		math.abs(x.Z) * h.X + math.abs(y.Z) * h.Y + math.abs(z.Z) * h.Z
	)
end

-- stă cineva deasupra obiectului?
local function anyoneOn(center, half)
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root and humanoid and humanoid.Health > 0 then
			local d = root.Position - center
			if
				math.abs(d.X) <= half.X + 0.5
				and math.abs(d.Z) <= half.Z + 0.5
				and d.Y > 0
				and d.Y < half.Y + 5.5
			then
				return true
			end
		end
	end
	return false
end

-- așteaptă până coboară toată lumea de pe obiect
local function waitUntilFree(center, half)
	task.wait(0.2)
	while anyoneOn(center, half) do
		task.wait(0.1)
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

-- 🍪 firimituri care sar din snack (atributul "Crumbs" = culoarea lor)
local crumbsFolder = workspace:FindFirstChild("Firimituri") or Instance.new("Folder")
crumbsFolder.Name = "Firimituri"
crumbsFolder.Parent = workspace

local function crumbs(part, center, half)
	local color = part:GetAttribute("Crumbs")
	if typeof(color) ~= "Color3" then
		return
	end
	for _ = 1, 10 do
		local s = 0.2 + math.random() * 0.3
		local crumb = Instance.new("Part")
		crumb.Name = "Firimitura"
		crumb.Size = Vector3.new(s, s * 0.7, s)
		crumb.Color = color:Lerp(Color3.new(0, 0, 0), math.random() * 0.25)
		crumb.Material = Enum.Material.Sand
		crumb.CanTouch = false
		crumb.CanQuery = false
		crumb.CFrame = CFrame.new(
			center
				+ Vector3.new((math.random() - 0.5) * half.X, half.Y + 0.4, (math.random() - 0.5) * half.Z)
		) * CFrame.Angles(math.random() * 6, math.random() * 6, math.random() * 6)
		crumb.Parent = crumbsFolder
		crumb.AssemblyLinearVelocity =
			Vector3.new((math.random() - 0.5) * 16, 12 + math.random() * 10, (math.random() - 0.5) * 16)
		crumb.AssemblyAngularVelocity = Vector3.new(math.random() * 20, math.random() * 20, math.random() * 20)
		Debris:AddItem(crumb, 1.6)
	end
end

-- ⌨️ TASTE: coboară, fac zgomot, rămân apăsate cât stai pe ele
local PRESS_DEPTH = 0.7
local downInfo = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local upInfo = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

-- 🥥 PERNIȚELE VIVA: se rup la mijloc, capetele urcă, crema iese între bucăți
local BREAK_ANGLE = math.rad(20)
local PIVOT = CFrame.new(0, 1, 0) -- colțul de sus de la mijloc, față de centrul tastei
local breakInfo = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local creamInfo = TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
local mendInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local creamHideInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local function setupBreak(key, original)
	local left = key:FindFirstChild("JumatateStanga")
	local right = key:FindFirstChild("JumatateDreapta")
	if not (left and right) then
		return nil
	end
	local cream = key:FindFirstChild("CremaRupta")
	local whole = key:FindFirstChild("Intreaga") -- pernița întreagă, cât timp nu e ruptă
	local function showHalves(on)
		left.Transparency = if on then 0 else 1
		right.Transparency = if on then 0 else 1
		if whole then
			whole.Transparency = if on then 1 else 0
		end
	end
	showHalves(whole == nil)
	local rest, broken = {}, {}
	for part, side in { [left] = -1, [right] = 1 } do
		rest[part] = part.CFrame
		local localCF = original:Inverse() * part.CFrame
		broken[part] = original
			* CFrame.new(side * 0.3, -0.35, 0)
			* PIVOT
			* CFrame.Angles(0, 0, side * BREAK_ANGLE)
			* PIVOT:Inverse()
			* localCF
	end
	local creamCF, creamSize
	if cream then
		creamCF, creamSize = cream.CFrame, cream.Size
		cream.Size = creamSize * 0.15
		cream.Transparency = 1
	end
	local isOpen = false

	return {
		open = function()
			isOpen = true
			showHalves(true)
			for part, cf in broken do
				TweenService:Create(part, breakInfo, { CFrame = cf }):Play()
			end
			if cream then
				cream.Transparency = 0
				TweenService:Create(cream, creamInfo, {
					Size = creamSize,
					CFrame = creamCF * CFrame.new(0, -0.2, 0),
				}):Play()
			end
		end,
		close = function()
			isOpen = false
			local mend
			for part, cf in rest do
				mend = TweenService:Create(part, mendInfo, { CFrame = cf })
				mend:Play()
			end
			mend.Completed:Once(function()
				if not isOpen then
					showHalves(false) -- s-a lipit la loc: se vede din nou pernița întreagă
				end
			end)
			if cream then
				local hide = TweenService:Create(cream, creamHideInfo, { Size = creamSize * 0.15, CFrame = creamCF })
				hide.Completed:Once(function()
					if not isOpen then
						cream.Transparency = 1
					end
				end)
				hide:Play()
			end
		end,
	}
end

local function setupKey(key)
	if not key:IsA("BasePart") then
		return
	end
	key.Anchored = true
	local original = key.CFrame
	local half = halfExtents(original, key.Size)
	local breaker = setupBreak(key, original)
	local depth = if breaker then 0.45 else PRESS_DEPTH
	local busy = false

	key.Touched:Connect(function(hit)
		if busy or not getPlayerFromHit(hit) then
			return
		end
		busy = true
		playSound(key)
		crumbs(key, original.Position, half)
		if breaker then
			breaker.open()
			crumbs(key, original.Position, half) -- se rupe: și mai multe firimituri
		end
		TweenService:Create(key, downInfo, { CFrame = original - Vector3.new(0, depth, 0) }):Play()
		waitUntilFree(original.Position, half)
		TweenService:Create(key, upInfo, { CFrame = original }):Play()
		if breaker then
			breaker.close()
		end
		task.wait(0.3)
		busy = false
	end)
end

-- 🍩 GOGOȘELE: se strivesc, rămân turtite cât stai pe ele, apoi revin elastic
local squishInfo = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local bounceInfo = TweenInfo.new(0.6, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)

local function setupSquishy(donut)
	if not donut:IsA("BasePart") then
		return
	end
	donut.Anchored = true
	local originalSize = donut.Size
	local originalCFrame = donut.CFrame
	local visual = donut:FindFirstChild("Vizual") -- modelul 3D lipit de gogoașă
	local visualSize = visual and visual.Size
	local half = halfExtents(originalCFrame, originalSize)
	local busy = false

	donut.Touched:Connect(function(hit)
		if busy or not getPlayerFromHit(hit) then
			return
		end
		busy = true
		playSound(donut)
		local squished = Vector3.new(originalSize.X * 1.2, originalSize.Y * 0.55, originalSize.Z * 1.2)
		local drop = (originalSize.Y - squished.Y) / 2 -- baza rămâne pe loc
		TweenService:Create(donut, squishInfo, {
			Size = squished,
			CFrame = originalCFrame - Vector3.new(0, drop, 0),
		}):Play()
		if visual then
			TweenService:Create(visual, squishInfo, { Size = visualSize * Vector3.new(1.2, 0.55, 1.2) }):Play()
		end
		waitUntilFree(originalCFrame.Position, half)
		TweenService:Create(donut, bounceInfo, { Size = originalSize, CFrame = originalCFrame }):Play()
		if visual then
			TweenService:Create(visual, bounceInfo, { Size = visualSize }):Play()
		end
		task.wait(0.4)
		busy = false
	end)
end

-- 💀 GLAZURA ROZ: te trimite la checkpoint
local function setupKill(part)
	if not part:IsA("BasePart") then
		return
	end
	part.Touched:Connect(function(hit)
		local _, humanoid = getPlayerFromHit(hit)
		if humanoid then
			humanoid.Health = 0
		end
	end)
end

local function bind(tag, fn)
	for _, inst in CollectionService:GetTagged(tag) do
		fn(inst)
	end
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
				-- 🎉 mică sărbătoare: confetti + clinchet
				local confetti = cp:FindFirstChild("Confetti")
				if confetti then
					confetti:Emit(70)
				end
				local ding = cp:FindFirstChild("Ding")
				if ding then
					ding:Play()
				end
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
	Cadouri = [=[
-- 🎁 Cadouri: atingi cutia (tag "Gift") → capacul sare, confetti, trompetă
-- Cutia și capacul ("Capac") stau în același Model.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local openInfo = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local closeInfo = TweenInfo.new(0.6, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out)

local function setupGift(box)
	if not box:IsA("BasePart") then
		return
	end
	local lid = box.Parent and box.Parent:FindFirstChild("Capac")
	if not lid then
		return
	end
	local closed = lid.CFrame
	local busy = false

	local function onTouched(hit)
		if busy or not Players:GetPlayerFromCharacter(hit.Parent) then
			return
		end
		busy = true
		local open = closed * CFrame.new(0, box.Size.Y * 0.9, 0) * CFrame.Angles(math.rad(25), 0, math.rad(-15))
		TweenService:Create(lid, openInfo, { CFrame = open }):Play()
		local confetti = box:FindFirstChild("Confetti")
		if confetti then
			confetti:Emit(90)
		end
		local sound = box:FindFirstChildOfClass("Sound")
		if sound then
			sound:Play()
		end
		task.wait(2.5)
		TweenService:Create(lid, closeInfo, { CFrame = closed }):Play()
		task.wait(1.5)
		busy = false
	end

	-- oricare parte a cadoului (cutie, panglici, capac) îl deschide
	for _, part in box.Parent:GetDescendants() do
		if part:IsA("BasePart") then
			part.Touched:Connect(onTouched)
		end
	end
end

for _, box in CollectionService:GetTagged("Gift") do
	setupGift(box)
end
CollectionService:GetInstanceAddedSignal("Gift"):Connect(setupGift)
]=],
	Decor = [=[
-- 🎈 Decor animat (rulează pe ecranul fiecărui jucător)
--   • Modelele cu tag-ul "Bobbing" plutesc ușor în sus și-n jos (baloanele)
--   • Piesele cu tag-ul "Bouncy" te aruncă în sus când sari pe ele (jeleurile)
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

-- 🎈 baloane care plutesc
local floating = {}

local function addFloating(model)
	if not model:IsA("Model") or floating[model] then
		return
	end
	floating[model] = {
		base = model:GetPivot(),
		phase = math.random() * math.pi * 2,
		speed = 0.5 + math.random() * 0.5,
		amp = model:GetAttribute("Bob") or 1.5,
	}
end

for _, model in CollectionService:GetTagged("Bobbing") do
	addFloating(model)
end
CollectionService:GetInstanceAddedSignal("Bobbing"):Connect(addFloating)
CollectionService:GetInstanceRemovedSignal("Bobbing"):Connect(function(model)
	floating[model] = nil
end)

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for model, f in floating do
		local BOB_DISTANCE = 160
		if (f.base.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > BOB_DISTANCE then
			continue
		end
		local y = math.sin(t * f.speed + f.phase) * f.amp
		local sway = math.sin(t * f.speed * 0.7 + f.phase) * 0.05
		model:PivotTo(f.base * CFrame.new(0, y, 0) * CFrame.Angles(sway, 0, sway * 0.6))
	end
end)

-- 🍮 jeleuri pe care sari
local squash = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local wobble = TweenInfo.new(0.7, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)

local function addBouncy(part)
	if not part:IsA("BasePart") then
		return
	end
	local mesh = part:FindFirstChildOfClass("SpecialMesh")
	local last = 0
	part.Touched:Connect(function(hit)
		local character = player.Character
		if not character or not hit:IsDescendantOf(character) then
			return
		end
		local root = character:FindFirstChild("HumanoidRootPart")
		if not root or root.Position.Y < part.Position.Y + part.Size.Y / 2 then
			return
		end
		if os.clock() - last < 0.35 then
			return
		end
		last = os.clock()
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, part:GetAttribute("Bounce") or 95, v.Z)
		local sound = part:FindFirstChildOfClass("Sound")
		if sound then
			sound:Play()
		end
		if mesh then
			TweenService:Create(mesh, squash, { Scale = Vector3.new(1.15, 0.7, 1.15) }):Play()
			task.delay(0.08, function()
				TweenService:Create(mesh, wobble, { Scale = Vector3.one }):Play()
			end)
		end
	end)
end

for _, part in CollectionService:GetTagged("Bouncy") do
	addBouncy(part)
end
CollectionService:GetInstanceAddedSignal("Bouncy"):Connect(addBouncy)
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

-- materialele noi pot lipsi în versiuni vechi de Studio
local function optionalMaterial(name, fallback)
	local ok, value = pcall(function()
		return Enum.Material[name]
	end)
	return ok and value or fallback
end
local PLASTER = optionalMaterial("Plaster", Enum.Material.SmoothPlastic)
local ROOF_TILES = optionalMaterial("ClayRoofTiles", Enum.Material.Slate)
local CARPET = optionalMaterial("Carpet", Enum.Material.Fabric)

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
local function blob(parent, name, size, cf, color, mat)
	local part = new("Part", {
		Name = name,
		Size = size,
		CFrame = cf,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Color = color,
		Material = mat or Enum.Material.Fabric,
	}, parent)
	new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, part)
	return part
end

---------------------------------------------------------------------------
-- 🧸 Plușuri (personaje originale, stil kawaii)
---------------------------------------------------------------------------
local PEACH = Color3.fromRGB(252, 218, 178)
local PINK_SOFT = Color3.fromRGB(255, 170, 196)
local PLUSHES = {
	-- pisicuță piersicie cu dungi și zgardă cu clopoțel
	Pisicuta = {
		body = PEACH,
		head = PEACH,
		belly = Color3.fromRGB(255, 244, 230),
		ears = "cat",
		stripes = Color3.fromRGB(236, 168, 108),
		nose = PINK_SOFT,
		collar = PINK,
		tail = "cat",
	},
	Iepuras = { body = PINK, head = WHITE, belly = WHITE, ears = "bunny", earColor = WHITE, bow = LILAC, nose = PINK_SOFT, tail = "puff" },
	IepurasLila = {
		body = LILAC,
		head = WHITE,
		belly = WHITE,
		ears = "bunny",
		earColor = PLUM,
		flower = PINK,
		nose = PINK_SOFT,
		tail = "puff",
	},
	Broscuta = { body = FROG, head = FROG, belly = Color3.fromRGB(214, 240, 180), ears = "frog", flower = PINK },
	Ursulet = {
		body = BEAR,
		head = BEAR,
		belly = Color3.fromRGB(236, 206, 170),
		ears = "bear",
		bowtie = PINK,
		nose = Color3.fromRGB(90, 58, 46),
		tail = "bear",
	},
}

-- `position` = unde stă (jos, la mijloc), `lookAt` = spre ce privește
local function plush(parent, kind, position, lookAt, scale)
	local t = PLUSHES[kind]
	local model = new("Model", { Name = "Plus_" .. kind }, parent)
	local base = CFrame.lookAt(position, Vector3.new(lookAt.X, position.Y, lookAt.Z))
	local EYE = Color3.fromRGB(34, 26, 36)
	local muzzle = t.belly
	local inner = PINK_SOFT

	-- coordonate locale: y în sus, -z = fața plușului
	local function piece(name, size, x, y, z, color, tilt, mat)
		local cf = base * CFrame.new(x * scale, y * scale, z * scale)
		if tilt then
			cf *= CFrame.Angles(0, 0, math.rad(tilt))
		end
		return blob(model, name, size * scale, cf, color, mat)
	end
	local function shiny(name, size, x, y, z, color)
		return piece(name, size, x, y, z, color, nil, Enum.Material.SmoothPlastic)
	end
	local function bow(x, y, z, color, tilt)
		piece("FundaMijloc", Vector3.new(0.32, 0.32, 0.28), x, y, z, color)
		piece("Funda", Vector3.new(0.62, 0.5, 0.28), x - 0.36, y, z, color, 18 + (tilt or 0))
		piece("Funda", Vector3.new(0.62, 0.5, 0.28), x + 0.36, y, z, color, -18 + (tilt or 0))
	end
	local function flower(x, y, z, color)
		for k = 0, 4 do
			local a = k / 5 * math.pi * 2
			piece("Petala", Vector3.new(0.3, 0.3, 0.14), x + math.cos(a) * 0.2, y + math.sin(a) * 0.2, z, color)
		end
		shiny("MijlocFloare", Vector3.new(0.18, 0.18, 0.16), x, y, z - 0.03, GOLD)
	end

	-- corp, burtică, cap
	model.PrimaryPart = piece("Corp", Vector3.new(1.95, 1.9, 1.7), 0, 0.95, 0, t.body)
	piece("Burtica", Vector3.new(1.25, 1.2, 0.4), 0, 0.92, -0.68, t.belly)
	local frog = t.ears == "frog"
	local headY = 2.85
	piece("Cap", Vector3.new(2.75, 2.2, 2.25), 0, headY, 0, t.head)
	if not frog then
		piece("Bot", Vector3.new(1.15, 0.65, 0.5), 0, headY - 0.42, -0.95, muzzle)
	end

	for _, sx in { -1, 1 } do
		-- lăbuțe cu pernuțe roz
		piece("Picior", Vector3.new(0.72, 0.46, 0.9), 0.5 * sx, 0.23, -0.55, t.body)
		piece("Pernuta", Vector3.new(0.36, 0.3, 0.08), 0.5 * sx, 0.24, -1.0, inner)
		piece("Labuta", Vector3.new(0.55, 1.05, 0.55), 1.02 * sx, 1.2, -0.25, t.body, -18 * sx)
		piece("Obraz", Vector3.new(0.42, 0.24, 0.1), 0.88 * sx, headY - 0.32, -0.92, PINK_SOFT)

		-- ochi lucioși cu sclipici
		local eyeY, eyeZ, eyeX = headY + 0.02, -1.06, 0.56
		if frog then
			eyeY, eyeZ, eyeX = headY + 0.95, -0.42, 0.62
			piece("OchiAlb", Vector3.new(0.85, 0.85, 0.85), eyeX * sx, eyeY, -0.1, WHITE)
		end
		shiny("Ochi", Vector3.new(0.27, 0.36, 0.14), eyeX * sx, eyeY, eyeZ, EYE)
		shiny("Sclipici", Vector3.new(0.1, 0.1, 0.06), eyeX * sx + 0.05, eyeY + 0.09, eyeZ - 0.07, WHITE)

		if t.ears == "cat" then
			piece("Ureche", Vector3.new(0.75, 0.85, 0.42), 0.85 * sx, headY + 0.95, 0.05, t.head, -22 * sx)
			piece("UrecheInterior", Vector3.new(0.42, 0.52, 0.1), 0.83 * sx, headY + 0.93, -0.16, inner, -22 * sx)
			-- mustăți
			for k = -1, 1, 2 do
				piece("Mustata", Vector3.new(0.55, 0.04, 0.04), 0.85 * sx, headY - 0.42 + k * 0.08, -1.12, EYE, k * 8 * sx)
			end
		elseif t.ears == "bunny" then
			piece("Ureche", Vector3.new(0.62, 1.95, 0.42), 0.5 * sx, headY + 1.65, 0.1, t.earColor, -10 * sx)
			piece("UrecheInterior", Vector3.new(0.32, 1.4, 0.1), 0.5 * sx, headY + 1.62, -0.1, inner, -10 * sx)
		elseif t.ears == "bear" then
			piece("Ureche", Vector3.new(0.75, 0.75, 0.38), 1.0 * sx, headY + 0.85, 0, t.head)
			piece("UrecheInterior", Vector3.new(0.4, 0.4, 0.1), 1.0 * sx, headY + 0.83, -0.18, muzzle)
		end
	end

	-- nas și guriță
	if frog then
		piece("Gura", Vector3.new(0.95, 0.14, 0.1), 0, headY - 0.3, -1.08, Color3.fromRGB(200, 70, 100))
	else
		shiny("Nas", Vector3.new(0.26, 0.18, 0.14), 0, headY - 0.28, -1.2, t.nose or EYE)
		piece("Gura", Vector3.new(0.16, 0.06, 0.06), -0.08, headY - 0.5, -1.18, EYE, 25)
		piece("Gura", Vector3.new(0.16, 0.06, 0.06), 0.08, headY - 0.5, -1.18, EYE, -25)
	end

	-- dungi de pisică pe frunte
	if t.stripes then
		for k = -1, 1 do
			piece("Dunga", Vector3.new(0.16, 0.42, 0.1), k * 0.3, headY + 0.72, -0.92, t.stripes, k * 12)
		end
	end
	-- codițe
	if t.tail == "cat" then
		piece("Coada", Vector3.new(0.4, 0.4, 0.8), 0.25, 0.45, 1.0, t.body)
		piece("Coada", Vector3.new(0.38, 0.8, 0.38), 0.45, 1.0, 1.3, t.body, -15)
		piece("VarfCoada", Vector3.new(0.4, 0.45, 0.4), 0.55, 1.45, 1.32, t.stripes or t.body)
	elseif t.tail == "puff" then
		piece("Codita", Vector3.new(0.7, 0.7, 0.7), 0, 0.55, 0.85, WHITE)
	elseif t.tail == "bear" then
		piece("Codita", Vector3.new(0.45, 0.45, 0.45), 0, 0.5, 0.85, t.body)
	end
	-- accesorii
	if t.collar then
		piece("Zgarda", Vector3.new(1.7, 0.22, 1.55), 0, 1.86, -0.02, t.collar)
		shiny("Clopotel", Vector3.new(0.3, 0.3, 0.3), 0, 1.72, -0.82, GOLD)
	end
	if t.bow then
		bow(0.55, headY + 0.95, -0.3, t.bow, 0)
	end
	if t.flower then
		if frog then
			flower(-0.95, headY + 0.55, -0.75, t.flower)
		else
			flower(0.85, headY + 0.85, -0.55, t.flower)
		end
	end
	if t.bowtie then
		bow(0, 1.95, -0.82, t.bowtie)
	end

	-- corp solid invizibil, ca să nu treci prin pluș
	local cf, size = model:GetBoundingBox()
	new("Part", {
		Name = "Coliziune",
		Size = Vector3.new(size.X * 0.8, size.Y * 0.95, size.Z * 0.8),
		CFrame = cf,
		Anchored = true,
		CanCollide = true,
		CanQuery = false,
		CanTouch = false,
		Transparency = 1,
	}, model)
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
		{ ServerScriptService, "Cadouri" },
		{ StarterPlayer.StarterPlayerScripts, "AnimatieDiva" },
		{ StarterPlayer.StarterPlayerScripts, "Decor" },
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
	Lighting.Brightness = 2
	Lighting.ExposureCompensation = -0.25 -- puțin mai puțin luminos
	Lighting.ColorShift_Top = Color3.fromRGB(255, 205, 160) -- lumină caldă de vară
	new("Atmosphere", {
		Name = "DivaAtmosphere",
		Color = Color3.fromRGB(255, 182, 213),
		Decay = Color3.fromRGB(255, 140, 190),
		Density = 0.28,
		Glare = 0.2,
		Haze = 0.8,
	}, Lighting)
	new("ColorCorrectionEffect", {
		Name = "DivaColor",
		TintColor = Color3.fromRGB(255, 236, 232),
		Saturation = 0.12,
		Contrast = 0.05,
	}, Lighting)
	new("BloomEffect", { Name = "DivaBloom", Intensity = 0.35, Size = 24, Threshold = 1.6 }, Lighting)

	-- ☀️ soare mare și cald, dar blând, chiar în fața traseului
	local sky = Lighting:FindFirstChildOfClass("Sky") or new("Sky", { Name = "Sky" }, Lighting)
	sky.CelestialBodiesShown = true
	sky.SunAngularSize = 24
	new("SunRaysEffect", { Name = "DivaSunRays", Intensity = 0.05, Spread = 0.6 }, Lighting)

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

	sound(SoundService, "Muzica", SOUNDS.Music, 0.25, { Looped = true, Playing = SOUNDS.Music ~= "" })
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

-- 🍪 Modele 3D realiste: assets/DivaSnacks.glb, importat cu Import 3D și pus în
-- ServerStorage sub numele „DivaSnacks” (vezi README). Dacă lipsesc, snack-urile
-- se fac din piese simple, ca înainte.
local SNACK_MESHES = ServerStorage:FindFirstChild("DivaSnacks")
local meshesUsed = 0

-- lipește pe `key` o copie a modelului `name`, încăput în cutia `box` (păstrează proporțiile)
local function meshDeco(key, name, cf, box)
	local source = SNACK_MESHES and name and SNACK_MESHES:FindFirstChild(name, true)
	if not (source and source:IsA("MeshPart")) then
		return nil
	end
	local m = source:Clone()
	m.Name = name
	local s = math.min(box.X / source.Size.X, box.Z / source.Size.Z)
	m.Size = source.Size * s
	m.CFrame = cf
	m.Anchored = false
	m.CanCollide = false
	m.CanQuery = false
	m.CanTouch = false
	m.Massless = true
	m.Parent = key
	new("WeldConstraint", { Part0 = key, Part1 = m }, m)
	meshesUsed += 1
	return m
end

-- o copie a unui model din DivaSnacks, ancorată și fără coliziune (o mișcă scriptul)
local function looseMesh(key, name, newName, cf)
	local source = SNACK_MESHES and name and SNACK_MESHES:FindFirstChild(name, true)
	if not (source and source:IsA("MeshPart")) then
		return nil
	end
	local m = source:Clone()
	m.Name = newName
	m.Anchored = true
	m.CanCollide = false
	m.CanQuery = false
	m.CanTouch = false
	m.CFrame = cf(m.Size)
	m.Parent = key
	meshesUsed += 1
	return m
end

-- 🥥 perniță din două jumătăți care se rup (scriptul TasteSiGogosele le animă)
local CREAM_SCALE = Vector3.new(1.7, 1.35, 1.15) -- mai multă cremă decât în model
local function pillowHalves(key, snack, o, box)
	if not snack.halves then
		return false
	end
	local mid = o * CFrame.new(0, -0.2, 0) -- planul din mijlocul perniței
	-- importul din Studio întoarce modelele: rotim 180° ca ruptura să stea la mijloc
	local flip = CFrame.Angles(0, math.pi, 0)
	local left = looseMesh(key, snack.halves[1], "JumatateStanga", function(s)
		return mid * CFrame.new(-4 + s.X / 2, -0.95 + s.Y / 2, 0) * flip
	end)
	local right = looseMesh(key, snack.halves[2], "JumatateDreapta", function(s)
		return mid * CFrame.new(4 - s.X / 2, -0.95 + s.Y / 2, 0) * flip
	end)
	if not (left and right) then
		if left then
			left:Destroy()
		end
		if right then
			right:Destroy()
		end
		return false
	end
	local cream = looseMesh(key, snack.creamMesh, "CremaRupta", function(s)
		return mid * CFrame.new(0, -0.9 + s.Y * CREAM_SCALE.Y / 2, 0)
	end)
	if cream then
		cream.Size = cream.Size * CREAM_SCALE
		cream.Transparency = 1
	end
	-- până calci pe ea se vede pernița întreagă; jumătățile apar doar când se rupe
	local whole = meshDeco(key, snack.mesh, o, box)
	if whole then
		whole.Name = "Intreaga"
		left.Transparency = 1
		right.Transparency = 1
	end
	return true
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
	local crumbColors = {
		Pillow = snack.crust,
		Chip = CHIP,
		Bueno = Color3.fromRGB(238, 222, 196),
		Biscuit = BISCUIT,
	}
	k:SetAttribute("Crumbs", crumbColors[snack.kind])
	for i, s in snack.sounds do
		local snd = sound(k, "Sunet" .. i, s.id, s.volume)
		if s.clip then
			snd:SetAttribute("Clip", s.clip)
		end
	end
	local o = CFrame.new(k.Position)
	local box = if snack.kind == "Biscuit" then Vector3.new(size.Y, size.X, size.Z) else size
	if pillowHalves(k, snack, o, box) then
		k:SetAttribute("Rupe", true)
	elseif not meshDeco(k, snack.mesh, o, box) then
		SNACK_BUILDERS[snack.kind](k, o, snack)
	end
	return k
end

---------------------------------------------------------------------------
-- 🛤️ Traseul
---------------------------------------------------------------------------
local BASE = 10 -- înălțimea traseului
local map, checkpoints

local CONFETTI_COLORS = ColorSequence.new({
	ColorSequenceKeypoint.new(0, PINK),
	ColorSequenceKeypoint.new(0.35, LILAC),
	ColorSequenceKeypoint.new(0.7, GOLD),
	ColorSequenceKeypoint.new(1, WHITE),
})

-- confetti care se aruncă o dată (Emit) din script
local function confettiBurst(parent)
	return new("ParticleEmitter", {
		Name = "Confetti",
		Enabled = false,
		Color = CONFETTI_COLORS,
		Lifetime = NumberRange.new(1.5, 2.6),
		Speed = NumberRange.new(18, 30),
		SpreadAngle = Vector2.new(40, 40),
		Size = NumberSequence.new(0.35),
		Acceleration = Vector3.new(0, -30, 0),
		Drag = 1.2,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(150, 300),
		EmissionDirection = Enum.NormalId.Top,
	}, parent)
end

-- 🍮 jeleu pe care sari (îl animă scriptul Decor)
local function jelly(parent, x, top, z, size)
	local part = block(parent, "Jeleu", size, x, top, z, Color3.fromRGB(255, 110, 185), {
		Material = Enum.Material.Glass,
		Transparency = 0.2,
		Reflectance = 0.15,
	})
	new("SpecialMesh", { MeshType = Enum.MeshType.Brick }, part)
	CollectionService:AddTag(part, "Bouncy")
	sound(part, "Boing", SOUNDS.Boing, 0.8)
	return part
end

-- 🎈 balon care plutește (Model cu tag-ul Bobbing)
local function balloon(parent, pos, color, size, stringLen)
	local model = new("Model", { Name = "Balon" }, parent)
	local function piece(name, psize, cf, pcolor, sphere, extra)
		local p = new("Part", {
			Name = name,
			Size = psize,
			CFrame = cf,
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Color = pcolor,
			Material = Enum.Material.SmoothPlastic,
		}, model)
		if sphere then
			new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
		end
		if extra then
			for k, v in extra do
				p[k] = v
			end
		end
		return p
	end
	local ball = piece("Balon", Vector3.new(size, size * 1.15, size), CFrame.new(pos), color, true, { Reflectance = 0.12 })
	piece(
		"Luciu",
		Vector3.new(size * 0.22, size * 0.3, size * 0.22),
		CFrame.new(pos + Vector3.new(-size * 0.36, size * 0.2, -size * 0.12)),
		WHITE,
		true,
		{ Transparency = 0.35 }
	)
	piece("Nod", Vector3.new(size * 0.18, size * 0.14, size * 0.18), CFrame.new(pos - Vector3.new(0, size * 0.6, 0)), color, true)
	piece(
		"Sfoara",
		Vector3.new(0.12, stringLen, 0.12),
		CFrame.new(pos - Vector3.new(0, size * 0.62 + stringLen / 2, 0)),
		WHITE,
		false
	)
	model.PrimaryPart = ball
	model:SetAttribute("Bob", math.min(2, size * 0.15))
	CollectionService:AddTag(model, "Bobbing")
	return model
end

-- 🎁 cutie de cadou; dacă `interactive`, se deschide când o atingi
local function giftBox(parent, x, bottom, z, size, boxColor, ribbonColor, interactive)
	local model = new("Model", { Name = "Cadou" }, parent)
	local top = bottom + size.Y
	local box = block(model, "Cutie", size, x, top, z, boxColor)
	local rw = math.min(size.X, size.Z) * 0.16
	block(model, "Panglica", Vector3.new(size.X + 0.12, size.Y, rw), x, top, z, ribbonColor)
	block(model, "Panglica", Vector3.new(rw, size.Y, size.Z + 0.12), x, top, z, ribbonColor)
	local lidH = size.Y * 0.2
	local lid = block(model, "Capac", Vector3.new(size.X * 1.08, lidH, size.Z * 1.08), x, top + lidH * 0.6, z, boxColor)
	local o = CFrame.new(lid.Position)
	deco(lid, o, "PanglicaCapac", Vector3.new(size.X * 1.1, lidH + 0.06, rw), CFrame.new(), ribbonColor)
	deco(lid, o, "PanglicaCapac", Vector3.new(rw, lidH + 0.06, size.Z * 1.1), CFrame.new(), ribbonColor)
	local b = math.min(size.X, size.Z) * 0.32
	deco(lid, o, "Fundita", Vector3.new(b * 0.5, b * 0.5, b * 0.5), CFrame.new(0, lidH / 2 + b * 0.2, 0), ribbonColor, nil, "sphere")
	for _, sx in { -1, 1 } do
		deco(
			lid,
			o,
			"Fundita",
			Vector3.new(b, b * 0.6, b * 0.45),
			CFrame.new(sx * b * 0.5, lidH / 2 + b * 0.35, 0) * CFrame.Angles(0, 0, math.rad(-25 * sx)),
			ribbonColor,
			nil,
			"sphere"
		)
	end
	if interactive then
		CollectionService:AddTag(box, "Gift")
		confettiBurst(box)
		sound(box, "Trompeta", SOUNDS.Gift, 0.9)
	end
	return model
end

local function checkpoint(n, x, top)
	local cp = block(checkpoints, tostring(n), Vector3.new(12, 1, 12), x, top, 0, GOLD, {
		Material = Enum.Material.Neon,
	})
	cp.CFrame = CFrame.lookAt(cp.Position, cp.Position + FORWARD) -- reapari cu fața spre traseu
	surfaceText(cp, Enum.NormalId.Top, "⭐ " .. n, WHITE)
	confettiBurst(cp)
	sound(cp, "Ding", SOUNDS.Ding, 0.8)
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
	jelly(map, -4.5, BASE + 1.5, -4.5, Vector3.new(4.5, 1.5, 4.5))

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
	local donutMeshes = { "GogoasaRoz", "GogoasaPortocalie", "GogoasaCrem" }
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
		local look = CFrame.new(donut.Position) * CFrame.Angles(0, i * 1.7, 0)
		local visual = meshDeco(donut, donutMeshes[(i - 1) % #donutMeshes + 1], look, donut.Size)
		if visual then
			visual.Name = "Vizual" -- scriptul îl turtește împreună cu gogoașa
			donut.Transparency = 1
		else
			new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, donut)
		end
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

	return x + 6, finalTop
end

---------------------------------------------------------------------------
-- 🐆 Covor cu model de leopard
---------------------------------------------------------------------------
local function leopardRug(parent, x0, y, z0, sizeX, sizeZ)
	local rug = new("Model", { Name = "CovorLeopard" }, parent)
	-- modelul 3D cu blană de leopard, dacă e importat în ServerStorage.DivaSnacks
	local source = SNACK_MESHES and SNACK_MESHES:FindFirstChild("CovorLeopard", true)
	if source and source:IsA("MeshPart") then
		local m = source:Clone()
		m.Name = "Covor"
		m.Size = Vector3.new(sizeX, source.Size.Y, sizeZ)
		m.CFrame = CFrame.new(x0, y + source.Size.Y / 2 + 0.02, z0)
		m.Anchored = true
		m.CanCollide = false
		m.CanQuery = false
		m.CanTouch = false
		m.Parent = rug
		meshesUsed += 1
		return rug
	end
	local top = y + 0.15
	local flat = { Material = CARPET, CanCollide = false, CanQuery = false, CanTouch = false }
	block(rug, "Covor", Vector3.new(sizeX, 0.15, sizeZ), x0, top, z0, Color3.fromRGB(222, 168, 92), flat)
	-- tiv închis la culoare
	local EDGE = Color3.fromRGB(70, 45, 30)
	block(rug, "Tiv", Vector3.new(sizeX, 0.17, 0.5), x0, top + 0.02, z0 - sizeZ / 2 + 0.25, EDGE, flat)
	block(rug, "Tiv", Vector3.new(sizeX, 0.17, 0.5), x0, top + 0.02, z0 + sizeZ / 2 - 0.25, EDGE, flat)
	block(rug, "Tiv", Vector3.new(0.5, 0.17, sizeZ), x0 - sizeX / 2 + 0.25, top + 0.02, z0, EDGE, flat)
	block(rug, "Tiv", Vector3.new(0.5, 0.17, sizeZ), x0 + sizeX / 2 - 0.25, top + 0.02, z0, EDGE, flat)

	local DARK = Color3.fromRGB(38, 26, 18)
	local MID = Color3.fromRGB(188, 125, 60)
	local rng = Random.new(42)
	local function spot(name, size, px, pz, yaw, color, h)
		local p = new("Part", {
			Name = name,
			Size = size,
			CFrame = CFrame.new(px, top + h, pz) * CFrame.Angles(0, yaw, 0),
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Color = color,
			Material = CARPET,
		}, rug)
		new("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p)
	end
	local step = 2.3
	for gx = -sizeX / 2 + 1.4, sizeX / 2 - 1.4, step do
		for gz = -sizeZ / 2 + 1.4, sizeZ / 2 - 1.4, step do
			local px = x0 + gx + rng:NextNumber(-0.45, 0.45)
			local pz = z0 + gz + rng:NextNumber(-0.45, 0.45)
			if rng:NextNumber() < 0.78 then
				-- rozetă: centru mai închis + pete în cerc, cu goluri
				local r = rng:NextNumber(0.6, 0.8)
				spot("Rozeta", Vector3.new(r * 1.7, 0.04, r * 1.5), px, pz, rng:NextNumber(0, math.pi), MID, 0.01)
				local count = rng:NextInteger(3, 5)
				local a0 = rng:NextNumber(0, math.pi * 2)
				for k = 1, count do
					local a = a0 + k / count * math.pi * 2 + rng:NextNumber(-0.25, 0.25)
					local len = rng:NextNumber(0.55, 0.85)
					spot(
						"Pata",
						Vector3.new(len, 0.05, 0.32),
						px + math.cos(a) * r,
						pz + math.sin(a) * r,
						-(a + math.pi / 2),
						DARK,
						0.02
					)
				end
			else
				spot(
					"Pata",
					Vector3.new(rng:NextNumber(0.45, 0.7), 0.05, rng:NextNumber(0.35, 0.55)),
					px,
					pz,
					rng:NextNumber(0, math.pi),
					DARK,
					0.02
				)
			end
		end
	end
	return rug
end

---------------------------------------------------------------------------
-- 🏠 Căsuța surpriză (stil căsuță de poveste) + ☕ colțul 5 to go
---------------------------------------------------------------------------
local function buildRoom(startX, floorTop)
	local room = new("Folder", { Name = "CameraSurpriza" }, map)
	local W = 64 -- latura casei
	local cx = startX + 2 + W / 2
	local y = floorTop
	local wallH = 20
	local half = W / 2
	local WALL = Color3.fromRGB(255, 208, 226)
	local ROOF = Color3.fromRGB(226, 88, 152)
	local plaster = { Material = PLASTER }

	block(room, "Podea", Vector3.new(W, 1, W), cx, y, 0, Color3.fromRGB(250, 214, 222), {
		Material = Enum.Material.WoodPlanks,
	})

	-- pereți
	local function wall(name, size, x, z)
		block(room, name, size, x, y + size.Y, z, WALL, plaster)
	end
	wall("PereteSpate", Vector3.new(1, wallH, W), cx + half, 0)
	wall("PereteStanga", Vector3.new(W, wallH, 1), cx, -half)
	wall("PereteDreapta", Vector3.new(W, wallH, 1), cx, half)
	local door, doorH = 14, 13
	local seg = (W - door) / 2
	wall("PereteFata1", Vector3.new(1, wallH, seg), cx - half, -half + seg / 2)
	wall("PereteFata2", Vector3.new(1, wallH, seg), cx - half, half - seg / 2)
	block(room, "DeasupraUsii", Vector3.new(1, wallH - doorH, door), cx - half, y + wallH, 0, WALL, plaster)

	-- brâu roz jos, stâlpi albi la colțuri, cornișă albă sus
	block(room, "Brau", Vector3.new(1.6, 3.5, W), cx + half, y + 3.5, 0, PINK)
	block(room, "Brau", Vector3.new(W, 3.5, 1.6), cx, y + 3.5, -half, PINK)
	block(room, "Brau", Vector3.new(W, 3.5, 1.6), cx, y + 3.5, half, PINK)
	for _, sz in { -1, 1 } do
		block(room, "Brau", Vector3.new(1.6, 3.5, seg), cx - half, y + 3.5, sz * (half - seg / 2), PINK)
	end
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			block(room, "Stalp", Vector3.new(2.2, wallH, 2.2), cx + sx * half, y + wallH, sz * half, WHITE)
		end
		block(room, "Cornisa", Vector3.new(2.2, 1.4, W + 2.4), cx + sx * half, y + wallH, 0, WHITE)
		block(room, "Cornisa", Vector3.new(W + 2.4, 1.4, 2.2), cx, y + wallH, sx * half, WHITE)
	end

	-- ușa: toc alb, copertină în dungi, două felinare
	for _, sz in { -1, 1 } do
		block(room, "TocUsa", Vector3.new(1.8, doorH, 1.4), cx - half, y + doorH, sz * (door / 2 + 0.7), WHITE)
		local lantern = block(room, "Felinar", Vector3.new(1.2, 1.8, 1.2), cx - half - 1, y + 11, sz * (door / 2 + 2.8), WHITE)
		local glow = block(room, "Lumina", Vector3.new(0.8, 1.2, 0.8), cx - half - 1, y + 10.7, sz * (door / 2 + 2.8), GOLD, {
			Material = Enum.Material.Neon,
			CanCollide = false,
		})
		new("PointLight", { Range = 12, Brightness = 1, Color = Color3.fromRGB(255, 210, 150) }, glow)
		lantern.Transparency = 0.6
	end
	block(room, "TocUsaSus", Vector3.new(1.8, 1.4, door + 2.8), cx - half, y + doorH + 1.4, 0, WHITE)
	local stripes = 6
	local sw = (door + 2) / stripes
	for i = 0, stripes - 1 do
		new("WedgePart", {
			Name = "Copertina",
			Size = Vector3.new(sw, 2.6, 4.5),
			CFrame = CFrame.new(cx - half - 0.5 - 2.25, y + doorH + 3.2, -door / 2 - 1 + (i + 0.5) * sw)
				* CFrame.Angles(0, math.rad(90), 0),
			Anchored = true,
			Color = i % 2 == 0 and PINK or WHITE,
			Material = Enum.Material.Fabric,
		}, room)
	end

	-- ferestre cu obloane și jardiniere cu flori
	local GLASS = Color3.fromRGB(190, 228, 255)
	local function window(wx, side)
		local wy = y + 7.5 -- marginea de jos a geamului
		for _, outside in { true, false } do
			local zf = side * (outside and (half + 0.5) or (half - 0.5))
			local out = outside and side or -side -- direcția spre care privește fața
			block(room, "Geam", Vector3.new(6, 7, 0.2), wx, wy + 7, zf + out * 0.1, GLASS, {
				Material = Enum.Material.Glass,
				Reflectance = 0.25,
			})
			local zr = zf + out * 0.25
			block(room, "Rama", Vector3.new(7.2, 0.6, 0.5), wx, wy + 7.6, zr, WHITE)
			block(room, "Rama", Vector3.new(7.2, 0.6, 0.5), wx, wy + 0.6, zr, WHITE)
			block(room, "Rama", Vector3.new(0.6, 7.6, 0.5), wx - 3.3, wy + 7.6, zr, WHITE)
			block(room, "Rama", Vector3.new(0.6, 7.6, 0.5), wx + 3.3, wy + 7.6, zr, WHITE)
			block(room, "Rama", Vector3.new(0.3, 7, 0.4), wx, wy + 7, zr, WHITE)
			block(room, "Rama", Vector3.new(6, 0.3, 0.4), wx, wy + 3.65, zr, WHITE)
			if outside then
				for _, sx in { -1, 1 } do
					block(room, "Oblon", Vector3.new(2.6, 7.4, 0.3), wx + sx * 5, wy + 7.4, zf + out * 0.2, LILAC)
				end
				local boxZ = zf + out * 0.9
				block(room, "Jardiniera", Vector3.new(7, 1.2, 1.4), wx, wy - 0.1, boxZ, PINK)
				for i = -2, 2 do
					local flowerColor = ({ WHITE, GOLD, LILAC, PINK, WHITE })[i + 3]
					local f = new("Part", {
						Name = "Floare",
						Shape = Enum.PartType.Ball,
						Size = Vector3.new(0.9, 0.9, 0.9),
						CFrame = CFrame.new(wx + i * 1.3, wy + 0.35, boxZ),
						Anchored = true,
						CanCollide = false,
						Color = flowerColor,
						Material = Enum.Material.SmoothPlastic,
					}, room)
					f.Name = "Floare"
				end
			end
		end
	end
	for _, wx in { -22, 4, 20 } do
		window(cx + wx, -1)
	end
	for _, wx in { -18, 0, 18 } do
		window(cx + wx, 1)
	end

	-- tavan + acoperiș în două ape, cu țigle
	block(room, "Tavan", Vector3.new(W, 0.5, W), cx, y + wallH, 0, CREAM)
	local roofH, over = 14, 3
	for _, sz in { -1, 1 } do
		local depth = half + over
		new("WedgePart", {
			Name = "Acoperis",
			Size = Vector3.new(W + over * 2, roofH, depth),
			CFrame = CFrame.new(cx, y + wallH + roofH / 2, sz * depth / 2)
				* (sz > 0 and CFrame.Angles(0, math.pi, 0) or CFrame.identity),
			Anchored = true,
			Color = ROOF,
			Material = ROOF_TILES,
		}, room)
	end
	block(room, "Coama", Vector3.new(W + over * 2 + 0.4, 1, 1.4), cx, y + wallH + roofH + 0.5, 0, WHITE)
	-- horn
	block(room, "Horn", Vector3.new(4, 9, 4), cx + 12, y + wallH + 14.5, 10, Color3.fromRGB(236, 140, 165), {
		Material = Enum.Material.Brick,
	})
	block(room, "HornCapac", Vector3.new(5, 1, 5), cx + 12, y + wallH + 15.5, 10, WHITE)
	-- firma și fereastra rotundă de pe fronton
	local sign = block(room, "Firma", Vector3.new(0.4, 4.5, 18), cx - half - over - 0.3, y + wallH + 6, 0, WHITE)
	surfaceText(sign, Enum.NormalId.Left, "🎀 DIVA 🎀", PINK)
	new("Part", {
		Name = "FereastraRotunda",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(0.4, 3.6, 3.6),
		CFrame = CFrame.new(cx - half - over - 0.3, y + wallH + 9.5, 0),
		Anchored = true,
		Color = GLASS,
		Material = Enum.Material.Glass,
		Reflectance = 0.25,
	}, room)

	-- lămpi în tavan (acoperișul ține soarele afară)
	for _, p in { { -14, -12 }, { 14, -12 }, { -14, 12 }, { 14, 12 } } do
		local lx, lz = cx + p[1], p[2]
		block(room, "FirLampa", Vector3.new(0.15, 4, 0.15), lx, y + wallH - 0.5, lz, WHITE, { CanCollide = false })
		local bulb = new("Part", {
			Name = "Lampa",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(2, 2, 2),
			CFrame = CFrame.new(lx, y + wallH - 5.5, lz),
			Anchored = true,
			CanCollide = false,
			Color = Color3.fromRGB(255, 240, 220),
			Material = Enum.Material.Neon,
		}, room)
		new("PointLight", { Range = 26, Brightness = 1.1, Color = Color3.fromRGB(255, 225, 200) }, bulb)
	end

	-- FinishPad (Script 3 îl caută exact cu numele ăsta, direct în Workspace)
	local pad = block(workspace, "FinishPad", Vector3.new(12, 0.4, 12), cx - half + 8, y + 0.4, 0, PINK, {
		Material = Enum.Material.Neon,
		Transparency = 0.5,
		CanCollide = false,
	})
	sound(pad, "Fanfare", SOUNDS.Fanfare, 1)

	-- banner pe peretele din spate
	local banner = block(room, "Banner", Vector3.new(0.4, 6, 40), cx + half - 0.8, y + wallH - 3, 0, CREAM)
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

	-- baloane care plutesc
	local balloonColors = { PINK, LILAC, CREAM, PASTEL, GOLD }
	local spots = { { -24, -24 }, { 24, -24 }, { -10, 26 }, { 26, 0 }, { 12, -26 }, { -26, -12 }, { -26, 12 } }
	for i, spot in spots do
		local h = 9 + (i % 3) * 1.5
		balloon(room, Vector3.new(cx + spot[1], y + h, spot[2]), balloonColors[(i - 1) % #balloonColors + 1], 3.5, h - 2.2)
	end

	-- cadouri care se deschid + un jeleu
	giftBox(room, cx + 14, y + 0.5, -16, Vector3.new(4, 3.5, 4), LILAC, PINK, true)
	giftBox(room, cx + 19, y + 0.5, -10, Vector3.new(3, 3, 3), PINK, WHITE, true)
	giftBox(room, cx + 20, y + 0.5, -18, Vector3.new(3.5, 2.5, 3.5), CREAM, GOLD, true)
	jelly(room, cx - 12, y + 2, 12, Vector3.new(6, 1.5, 6))

	------------------------------------------------------------------
	-- 🛋️ Colțul cu canapea, covor de leopard și plușuri
	------------------------------------------------------------------
	local cozy = new("Folder", { Name = "ColtCanapea" }, room)
	local fabric = { Material = Enum.Material.Fabric }
	local sofaX, sofaZ = cx - 10, -half + 4
	local facing = Vector3.new(0, 0, 1) -- canapeaua privește spre mijlocul camerei

	leopardRug(cozy, sofaX, y, sofaZ + 12, 22, 12)
	block(cozy, "BazaCanapea", Vector3.new(16, 2, 5), sofaX, y + 2, sofaZ, PINK, fabric)
	block(cozy, "Spatar", Vector3.new(16, 4.5, 1.2), sofaX, y + 6.5, sofaZ - 1.9, PINK, fabric)
	for _, sx in { -1, 1 } do
		block(cozy, "Brat", Vector3.new(1.2, 4.4, 5), sofaX + 7.6 * sx, y + 4.4, sofaZ, PINK, fabric)
		blob(
			cozy,
			"Perna",
			Vector3.new(2.2, 2.2, 0.8),
			CFrame.new(sofaX + 5.2 * sx, y + 4, sofaZ - 0.9) * CFrame.Angles(0, 0, math.rad(12 * sx)),
			LILAC
		)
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

	-- confetti care cade din tavan
	for i = -1, 1 do
		local emitterPart = new("Part", {
			Name = "Confetti",
			Size = Vector3.new(18, 1, 18),
			CFrame = CFrame.new(cx + i * 18, y + wallH - 1.5, i * 8),
			Anchored = true,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = 1,
		}, room)
		local emitter = new("ParticleEmitter", {
			Color = CONFETTI_COLORS,
			Rate = 30,
			Lifetime = NumberRange.new(4),
			Speed = NumberRange.new(4),
			SpreadAngle = Vector2.new(30, 30),
			Size = NumberSequence.new(0.3),
			Acceleration = Vector3.new(0, -4, 0),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(100, 200),
			EmissionDirection = Enum.NormalId.Bottom,
		}, emitterPart)
		if IMAGES.Confetti ~= "" then
			emitter.Texture = asset(IMAGES.Confetti)
		end
	end

	-- (opțional) poza ei într-o ramă, deasupra canapelei
	if IMAGES.Poza ~= "" then
		local frame = block(room, "Rama", Vector3.new(12, 10, 0.6), cx - 8, y + 17, -half + 0.8, GOLD)
		frame.CFrame = CFrame.lookAt(frame.Position, frame.Position + Vector3.new(0, 0, 1))
		local photo = block(room, "Poza", Vector3.new(10.6, 8.6, 0.2), cx - 8, y + 16.3, -half + 1.2, WHITE)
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
-- 🎉 Sala uriașă de petrecere din jurul traseului
---------------------------------------------------------------------------
local function cupcake(parent, x, bottom, z, s, wrapper, frosting)
	local m = new("Model", { Name = "Briosa" }, parent)
	cylinder(m, "Hartie", 5 * s, 8 * s, x, bottom, z, wrapper)
	for i = 1, 18 do
		local a = i / 18 * math.pi * 2
		block(m, "Pliu", Vector3.new(0.5 * s, 5 * s, 0.5 * s), x + math.cos(a) * 4 * s, bottom + 5 * s, z + math.sin(a) * 4 * s, wrapper:Lerp(WHITE, 0.35))
	end
	local smooth = Enum.Material.SmoothPlastic
	blob(m, "Blat", Vector3.new(8.6 * s, 3 * s, 8.6 * s), CFrame.new(x, bottom + 5 * s, z), Color3.fromRGB(215, 160, 100), Enum.Material.Sand)
	local layers = { { 8, 2.6, 6.2 }, { 6.2, 2.4, 7.8 }, { 4.4, 2.2, 9.2 }, { 2, 1.8, 10.4 } }
	for _, l in layers do
		blob(m, "Frisca", Vector3.new(l[1] * s, l[2] * s, l[1] * s), CFrame.new(x, bottom + l[3] * s, z), frosting, smooth)
	end
	local rng = Random.new(math.floor(x + z))
	local sprinkleColors = { PINK, LILAC, GOLD, BABY_BLUE, WHITE }
	for _ = 1, 24 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(1, 3.6) * s
		local h = bottom + (6.2 + 1.3 * (1 - r / (4 * s))) * s
		block(m, "Ornament", Vector3.new(0.9 * s, 0.25 * s, 0.25 * s), x + math.cos(a) * r, h, z + math.sin(a) * r, sprinkleColors[rng:NextInteger(1, #sprinkleColors)], {
			CFrame = CFrame.new(x + math.cos(a) * r, h, z + math.sin(a) * r) * CFrame.Angles(0, rng:NextNumber(0, math.pi), 0),
			CanCollide = false,
		})
	end
	local cherry = new("Part", {
		Name = "Cireasa",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(2 * s, 2 * s, 2 * s),
		CFrame = CFrame.new(x, bottom + 11.8 * s, z),
		Anchored = true,
		Color = Color3.fromRGB(220, 30, 60),
		Material = Enum.Material.SmoothPlastic,
		Reflectance = 0.15,
	}, m)
	cherry.Name = "Cireasa"
	return m
end

local function bigCandle(parent, x, bottom, z, height, d)
	local m = new("Model", { Name = "Lumanare" }, parent)
	local segs = 6
	for i = 0, segs - 1 do
		cylinder(m, "Dunga", height / segs, d, x, bottom + i * height / segs, z, i % 2 == 0 and PINK or WHITE)
	end
	cylinder(m, "Fitil", 1.2, 0.3, x, bottom + height, z, Color3.fromRGB(40, 30, 30))
	local outer = blob(m, "Flacara", Vector3.new(d * 0.45, d * 0.8, d * 0.45), CFrame.new(x, bottom + height + 1.2 + d * 0.35, z), Color3.fromRGB(255, 150, 60), Enum.Material.Neon)
	blob(m, "FlacaraMiez", Vector3.new(d * 0.25, d * 0.45, d * 0.25), CFrame.new(x, bottom + height + 1 + d * 0.3, z), Color3.fromRGB(255, 240, 160), Enum.Material.Neon)
	new("PointLight", { Range = 30, Brightness = 1.2, Color = Color3.fromRGB(255, 190, 120) }, outer)
	return m
end

local function bigText(part, face, text, color)
	local gui = new("SurfaceGui", {
		Name = "Text",
		Face = face,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = 12,
		LightInfluence = 0.2,
	}, part)
	local label = new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = text,
		TextScaled = true,
		TextColor3 = color,
		FontFace = Font.fromEnum(Enum.Font.FredokaOne),
	}, gui)
	new("UIStroke", { Color = WHITE, Thickness = 6 }, label)
end

local function buildHall(x1)
	local hall = new("Folder", { Name = "SalaPetrecere" }, map)
	local x0, Z, H = -90, 120, 70
	local len = x1 - x0
	local mid = (x0 + x1) / 2
	local FLOOR = 1 -- fața de sus a glazurii

	-- podeaua = glazura roz (te trimite la checkpoint)
	local glaze = new("Part", {
		Name = "Glazura",
		Size = Vector3.new(len, 2, Z * 2),
		CFrame = CFrame.new(mid, 0, 0),
		Anchored = true,
		Color = PINK,
		Material = Enum.Material.Glass,
		Transparency = 0.15,
	}, hall)
	CollectionService:AddTag(glaze, "Kill")

	-- pereți cu tapet în dungi, plintă albă și cornișă aurie
	local STRIPE_A = Color3.fromRGB(255, 182, 213)
	local STRIPE_B = Color3.fromRGB(255, 214, 230)
	local function stripedWall(from, to, fixed, alongX, height)
		local n = math.max(1, math.floor((to - from) / 12))
		local w = (to - from) / n
		for i = 0, n - 1 do
			local c = from + (i + 0.5) * w
			local size = alongX and Vector3.new(w, height, 2) or Vector3.new(2, height, w)
			local px, pz = if alongX then c else fixed, if alongX then fixed else c
			block(hall, "Tapet", size, px, FLOOR + height, pz, i % 2 == 0 and STRIPE_A or STRIPE_B, { Material = PLASTER })
		end
		local length, center = to - from, (from + to) / 2
		local px, pz = if alongX then center else fixed, if alongX then fixed else center
		block(hall, "Plinta", if alongX then Vector3.new(length, 6, 2.8) else Vector3.new(2.8, 6, length), px, FLOOR + 6, pz, WHITE)
		block(hall, "Cornisa", if alongX then Vector3.new(length, 3, 3.2) else Vector3.new(3.2, 3, length), px, FLOOR + height, pz, GOLD)
	end
	stripedWall(x0, x1, -Z, true, H)
	stripedWall(x0, x1, Z, true, H)
	stripedWall(-Z, Z, x0, false, H)
	stripedWall(-Z, Z, x1, false, 55) -- mai jos, ca soarele să intre

	-- inscripții mari pe pereții de la capete
	local endSign = block(hall, "InscriptieFinal", Vector3.new(0.4, 26, 170), x1 - 1.4, FLOOR + 44, 0, WHITE, {
		Transparency = 1,
		CanCollide = false,
	})
	bigText(endSign, Enum.NormalId.Left, "HAPPY BIRTHDAY DIVA 🎀", PINK)
	local startSign = block(hall, "InscriptieStart", Vector3.new(0.4, 22, 150), x0 + 1.4, FLOOR + 50, 0, WHITE, {
		Transparency = 1,
		CanCollide = false,
	})
	bigText(startSign, Enum.NormalId.Right, "🎂 LA MULȚI ANI! 🎂", LILAC)

	-- beculețe colorate de-a lungul pereților
	local bulbColors = { PINK, LILAC, GOLD, WHITE, BABY_BLUE }
	for _, side in { -1, 1 } do
		local i = 0
		for bx = x0 + 6, x1 - 6, 10 do
			i += 1
			local sag = math.sin(i * 0.9) * 1.2
			new("Part", {
				Name = "Bec",
				Shape = Enum.PartType.Ball,
				Size = Vector3.new(1.4, 1.4, 1.4),
				CFrame = CFrame.new(bx, FLOOR + H - 7 + sag, side * (Z - 1.8)),
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				Color = bulbColors[(i - 1) % #bulbColors + 1],
				Material = Enum.Material.Neon,
			}, hall)
		end
	end

	-- ghirlande cu stegulețe peste toată sala
	local flagColors = { PINK, LILAC, GOLD, WHITE, BABY_BLUE }
	local function garland(gx, topY, sag)
		local n = 30
		local pts = {}
		for i = 0, n do
			local z = -Z + 3 + (2 * Z - 6) * i / n
			local t = z / Z
			pts[i + 1] = Vector3.new(gx, topY - sag * (1 - t * t), z)
		end
		local loose = { CanCollide = false, CanQuery = false, CanTouch = false, Anchored = true }
		for i = 1, n do
			local a, b = pts[i], pts[i + 1]
			local m = (a + b) / 2
			local rope = new("Part", {
				Name = "Sfoara",
				Size = Vector3.new(0.25, 0.25, (b - a).Magnitude),
				CFrame = CFrame.lookAt(m, b),
				Color = WHITE,
				Material = Enum.Material.SmoothPlastic,
			}, hall)
			for k, v in loose do
				rope[k] = v
			end
			local fw, fh = 5, 6
			local color = flagColors[(i - 1) % #flagColors + 1]
			for _, side in { -1, 1 } do
				local rot = if side > 0 then CFrame.Angles(math.pi, 0, 0) else CFrame.Angles(0, 0, math.pi)
				local flag = new("WedgePart", {
					Name = "Stegulet",
					Size = Vector3.new(0.15, fh, fw / 2),
					CFrame = CFrame.new(gx, m.Y - 0.1 - fh / 2, m.Z + side * fw / 4) * rot,
					Color = color,
					Material = Enum.Material.Fabric,
				}, hall)
				for k, v in loose do
					flag[k] = v
				end
			end
		end
	end
	for _, gx in { 30, 130, 230, 330, 430, 530, x1 - 60 } do
		garland(gx, FLOOR + H - 8, 16)
	end

	-- baloane mari lângă pereți și câteva deasupra traseului
	local rng = Random.new(2026)
	local balloonColors = { PINK, LILAC, GOLD, WHITE, BABY_BLUE, PASTEL }
	for _, side in { -1, 1 } do
		for bx = x0 + 40, x1 - 40, 60 do
			for _ = 1, 3 do
				local size = rng:NextNumber(6, 9)
				local h = rng:NextNumber(14, 42)
				balloon(
					hall,
					Vector3.new(bx + rng:NextNumber(-8, 8), FLOOR + h, side * (Z - rng:NextNumber(10, 22))),
					balloonColors[rng:NextInteger(1, #balloonColors)],
					size,
					h - size * 0.7
				)
			end
		end
	end
	for _ = 1, 12 do
		local side = rng:NextInteger(0, 1) * 2 - 1
		balloon(
			hall,
			Vector3.new(rng:NextNumber(20, x1 - 120), FLOOR + rng:NextNumber(45, 58), side * rng:NextNumber(25, 70)),
			balloonColors[rng:NextInteger(1, #balloonColors)],
			rng:NextNumber(5, 7),
			8
		)
	end

	-- cadouri uriașe, brioșe uriașe și lumânări uriașe pe margini
	local giftColors = { { LILAC, PINK }, { PINK, WHITE }, { BABY_BLUE, PINK }, { CREAM, GOLD }, { PINK, LILAC } }
	local i = 0
	for gx = x0 + 60, x1 - 80, 110 do
		i += 1
		local side = if i % 2 == 0 then 1 else -1
		local c = giftColors[(i - 1) % #giftColors + 1]
		local sz = rng:NextNumber(14, 22)
		giftBox(hall, gx, FLOOR, side * (Z - 24), Vector3.new(sz, sz * 0.8, sz), c[1], c[2], false)
		cupcake(hall, gx + 50, FLOOR, -side * (Z - 26), 2.6, if i % 2 == 0 then PINK else LILAC, if i % 2 == 0 then CREAM else PASTEL)
	end
	for _, p in { { x0 + 18, -Z + 18 }, { x0 + 18, Z - 18 }, { x1 - 18, -Z + 18 }, { x1 - 18, Z - 18 } } do
		bigCandle(hall, p[1], FLOOR, p[2], 34, 6)
	end
end

---------------------------------------------------------------------------
-- 🥤 Tool-ul Latte (în ServerStorage)
---------------------------------------------------------------------------
-- Cum stă cana în mână (rotirea față de mână); reglată în Play ca să stea dreaptă
local LATTE_GRIP = CFrame.new()

local function buildLatte()
	local tool = new("Tool", { Name = "Latte", CanBeDropped = false, ToolTip = "Latte de la 5 to go" }, ServerStorage)
	tool.Grip = LATTE_GRIP
	-- mânerul (invizibil) e chiar toarta: de ea ține mâna; cana stă în dreapta ei, verticală pe Y
	local handle = new("Part", {
		Name = "Handle",
		Size = Vector3.new(0.3, 0.7, 0.3),
		Transparency = 1,
		CanCollide = false,
		Massless = true,
	}, tool)
	sound(handle, "Sip", SOUNDS.Sip, 0.8)

	local function piece(name, shape, size, offset, color, material, transparency)
		local p = new("Part", {
			Name = name,
			Shape = shape,
			Size = size,
			CFrame = handle.CFrame * offset,
			Color = color,
			Material = material or Enum.Material.SmoothPlastic,
			Transparency = transparency or 0,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Massless = true,
			CastShadow = false,
		}, tool)
		new("WeldConstraint", { Part0 = handle, Part1 = p }, p)
		return p
	end
	local function disk(name, y0, y1, d, x, z, color, material, transparency)
		return piece(
			name,
			Enum.PartType.Cylinder,
			Vector3.new(y1 - y0, d, d),
			CFrame.new(x, (y0 + y1) / 2, z) * UPRIGHT,
			color,
			material,
			transparency
		)
	end

	local B = 0.62 -- centrul cănii față de toartă
	local glass = Color3.fromRGB(236, 246, 252)
	-- paharul de sticlă, cu fundul gros
	disk("Pahar", -0.6, 0.6, 1.0, B, 0, glass, Enum.Material.Glass, 0.6)
	disk("Fund", -0.6, -0.48, 1.0, B, 0, glass, Enum.Material.Glass, 0.25)
	-- straturile de latte: espresso, lapte, spumă
	disk("Espresso", -0.48, -0.16, 0.88, B, 0, Color3.fromRGB(70, 40, 22))
	disk("Amestec", -0.16, -0.08, 0.88, B, 0, Color3.fromRGB(140, 94, 58))
	disk("Lapte", -0.08, 0.32, 0.88, B, 0, Color3.fromRGB(214, 180, 136))
	disk("Spuma", 0.32, 0.52, 0.88, B, 0, Color3.fromRGB(250, 245, 234))
	-- desenul de deasupra: cremă maronie cu o inimioară albă
	disk("Crema", 0.52, 0.535, 0.78, B, 0, Color3.fromRGB(196, 140, 92))
	local milk = Color3.fromRGB(255, 251, 244)
	disk("InimaSt", 0.535, 0.55, 0.22, B + 0.06, -0.085, milk)
	disk("InimaDr", 0.535, 0.55, 0.22, B + 0.06, 0.085, milk)
	piece(
		"InimaVarf",
		Enum.PartType.Block,
		Vector3.new(0.22, 0.015, 0.22),
		CFrame.new(B - 0.06, 0.5425, 0) * CFrame.Angles(0, math.rad(45), 0),
		milk
	)
	-- toarta, lipită de pahar
	local ear = Color3.fromRGB(246, 196, 216)
	piece("ToartaSus", Enum.PartType.Block, Vector3.new(0.34, 0.13, 0.16), CFrame.new(0.02, 0.3, 0), ear, Enum.Material.Glass, 0.15)
	piece("ToartaJos", Enum.PartType.Block, Vector3.new(0.34, 0.13, 0.16), CFrame.new(0.02, -0.3, 0), ear, Enum.Material.Glass, 0.15)
	piece("Toarta", Enum.PartType.Block, Vector3.new(0.13, 0.73, 0.16), CFrame.new(-0.1, 0, 0), ear, Enum.Material.Glass, 0.15)

	-- aburi
	local steam = new("Attachment", { Name = "Aburi", Position = Vector3.new(B, 0.7, 0) }, handle)
	new("ParticleEmitter", {
		Texture = "rbxasset://textures/particles/smoke_main.dds",
		Rate = 5,
		Lifetime = NumberRange.new(1, 1.6),
		Speed = NumberRange.new(0.6, 1),
		SpreadAngle = Vector2.new(10, 10),
		Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.9) }),
		Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.75), NumberSequenceKeypoint.new(1, 1) }),
		Color = ColorSequence.new(Color3.fromRGB(255, 255, 255)),
		LightEmission = 0.1,
	}, steam)

	addScript("Script", "LatteSip", SOURCES.LatteSip, tool)
end

---------------------------------------------------------------------------
-- 📜 Scripturile de joc
---------------------------------------------------------------------------
local function installScripts()
	addScript("Script", "TasteSiGogosele", SOURCES.TasteSiGogosele, ServerScriptService)
	addScript("Script", "Checkpoints", SOURCES.Checkpoints, ServerScriptService)
	addScript("Script", "Cadouri", SOURCES.Cadouri, ServerScriptService)
	addScript("LocalScript", "AnimatieDiva", SOURCES.AnimatieDiva, StarterPlayer.StarterPlayerScripts)
	addScript("LocalScript", "Decor", SOURCES.Decor, StarterPlayer.StarterPlayerScripts)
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
	buildHall(roomX + 200)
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
	if meshesUsed > 0 then
		print("🍪 Modele 3D realiste folosite: " .. meshesUsed)
	else
		print("🍪 Snack-uri din piese simple (importă assets/DivaSnacks.glb în ServerStorage pentru cele realiste)")
	end
else
	warn("❌ Constructorul a dat eroare: " .. tostring(err))
end
