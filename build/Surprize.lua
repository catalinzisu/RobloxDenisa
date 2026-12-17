-- 🎀 SURPRIZE: galerie de poze + pisicuța Divina + mesaje
-- Se lipește în Command Bar, în jocul care are deja harta (HappyBirthdayDiva.rbxl).
-- Doar ADAUGĂ lucruri, nu șterge harta. Îl poți rula de câte ori vrei:
-- își reface numai folderul lui, Workspace > Surprize.

---------------------------------------------------------------------------
-- ⚙️ DE COMPLETAT
---------------------------------------------------------------------------
-- Ramele cu amintiri (maxim 8). desen = emoji mare, text = ce scrie sub el.
-- inalta = true pentru ramă pe înalt, false pentru ramă pe lat.
-- id rămâne gol: Roblox nu acceptă poze cu persoane reale.
local POZE = {
	{ id = "", inalta = true, desen = "🐱", text = "Diva și pisica", fundal = Color3.fromRGB(255, 190, 130) },
	{ id = "", inalta = true, desen = "🐴", text = "Diva călare", fundal = Color3.fromRGB(150, 200, 255) },
	{ id = "", inalta = true, desen = "👑", text = "DIVA", fundal = Color3.fromRGB(200, 150, 255) },
	{ id = "", inalta = true, desen = "💋", text = "Pupici", fundal = Color3.fromRGB(255, 120, 170) },
	{ id = "", inalta = false, desen = "🎓", text = "Absolventele", fundal = Color3.fromRGB(80, 195, 215) },
}

-- Maxim 5 mesaje.
local MESAJE = {
	"La mulți ani, Denisa! 🎂",
	"La mulți bani! 💸",
	"Galbin 💛",
}

-- Altă melodie din Creator Store (doar cifrele); gol = rămâne cea de acum.
local MUZICA = ""

-- Melodia care pornește când intri în căsuță (Happy Birthday to You, Dance Pop,
-- din lista verificată în README). Cea de pe traseu se oprește cât ești înăuntru.
local MUZICA_CASUTA = "126436011786439"

---------------------------------------------------------------------------
local SoundService = game:GetService("SoundService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local pad = workspace:FindFirstChild("FinishPad")
if not pad then
	error("Nu găsesc FinishPad: deschide HappyBirthdayDiva.rbxl înainte să rulezi scriptul.")
end

-- camera surpriză, calculată din poziția lui FinishPad (ca în Builder.lua)
local cx = pad.Position.X + 24
local y = pad.Position.Y - 0.2
local INNER = 31.5 -- distanța de la centru la fața interioară a pereților

local WHITE = Color3.fromRGB(255, 255, 255)
local CREAM = Color3.fromRGB(255, 245, 250)
local PINK = Color3.fromRGB(255, 105, 180)
local GOLD = Color3.fromRGB(255, 215, 120)
local RED = Color3.fromRGB(235, 45, 85)
local DARK = Color3.fromRGB(34, 26, 36)
local SMOOTH = Enum.Material.SmoothPlastic

local old = workspace:FindFirstChild("Surprize")
if old then
	old:Destroy()
end
local ServerScriptService = game:GetService("ServerScriptService")
local StarterPlayerScripts = game:GetService("StarterPlayer").StarterPlayerScripts
for _, item in ipairs({
	{ SoundService, "MuzicaCasuta" },
	{ StarterPlayerScripts, "MuzicaInCasuta" },
	{ StarterPlayerScripts, "DorintaEfecte" },
	{ ServerScriptService, "Dorinta" },
}) do
	local previous = item[1]:FindFirstChild(item[2])
	if previous then
		previous:Destroy()
	end
end
local root = Instance.new("Folder")
root.Name = "Surprize"
root.Parent = workspace

local function box(parent, name, size, cf, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.Color = color
	p.Material = SMOOTH
	p.Parent = parent
	return p
end

local function blob(parent, name, size, cf, color)
	local p = box(parent, name, size, cf, color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

local function gui(part, text, color)
	local g = Instance.new("SurfaceGui")
	g.Face = Enum.NormalId.Front
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 60
	g.LightInfluence = 0.2
	g.Parent = part
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.Size = UDim2.fromScale(0.86, 0.8)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextScaled = true
	label.TextWrapped = true
	label.TextColor3 = color
	label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	label.Parent = g
	return g
end

-- fundiță; cf privește spre cameră (fața = -Z)
local function bow(parent, cf, s, color)
	blob(parent, "Funda", Vector3.new(1.1, 0.9, 0.4) * s, cf * CFrame.new(-0.6 * s, 0, 0) * CFrame.Angles(0, 0, math.rad(-18)), color)
	blob(parent, "Funda", Vector3.new(1.1, 0.9, 0.4) * s, cf * CFrame.new(0.6 * s, 0, 0) * CFrame.Angles(0, 0, math.rad(18)), color)
	blob(parent, "FundaMijloc", Vector3.new(0.5, 0.5, 0.5) * s, cf * CFrame.new(0, 0, -0.08 * s), color)
end

-- loc pe perete: poziția și direcția spre interior
local function onWall(wall, along, height)
	local pos, dir
	if wall == "stanga" then
		pos, dir = Vector3.new(cx + along, y + height, -INNER), Vector3.new(0, 0, 1)
	elseif wall == "dreapta" then
		pos, dir = Vector3.new(cx + along, y + height, INNER), Vector3.new(0, 0, -1)
	elseif wall == "spate" then
		pos, dir = Vector3.new(cx + INNER, y + height, along), Vector3.new(-1, 0, 0)
	else -- fata
		pos, dir = Vector3.new(cx - INNER, y + height, along), Vector3.new(1, 0, 0)
	end
	return CFrame.lookAt(pos, pos + dir)
end

---------------------------------------------------------------------------
-- 🖼️ Galeria de poze
---------------------------------------------------------------------------
-- Creator Hub dă ID-ul de Decal; în joc e nevoie de imaginea din el.
local function imageUrl(id)
	local url = "rbxassetid://" .. id
	local ok, objects = pcall(function()
		return game:GetObjects(url)
	end)
	if ok and objects and objects[1] and objects[1]:IsA("Decal") then
		return objects[1].Texture
	end
	warn("Poza " .. id .. " nu se poate citi încă (poate e în verificare). Rulează din nou scriptul mai târziu.")
	return url
end

local LOCURI = {
	{ "stanga", -13.2 },
	{ "stanga", -4.8 },
	{ "dreapta", -9 },
	{ "dreapta", 9 },
	{ "stanga", 12 },
	{ "spate", -26 },
	{ "spate", 26 },
	{ "dreapta", 26 },
}

-- o poză înrămată; scale = 1 în cameră, mai mare pe traseu
local function framedPhoto(name, cf, poza, url, scale)
	local w, h = 7.8 * scale, 5.2 * scale -- 3:2
	if poza.inalta then
		w, h = 5.7 * scale, 7.6 * scale -- 3:4
	end
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = root
	box(model, "Rama", Vector3.new(w + 0.8 * scale, h + 0.8 * scale, 0.4), cf * CFrame.new(0, 0, -0.2), GOLD)
	local panel = box(model, "Panou", Vector3.new(w, h, 0.1), cf * CFrame.new(0, 0, -0.45), CREAM)
	local g = gui(panel, poza.text, WHITE)
	if poza.fundal then
		panel.Color = poza.fundal
	end
	if poza.desen then
		local text = g:FindFirstChildOfClass("TextLabel")
		text.Position = UDim2.fromScale(0.5, 0.79)
		text.Size = UDim2.fromScale(0.9, 0.32)
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(150, 40, 100)
		stroke.Thickness = 6
		stroke.Parent = text
		local art = Instance.new("TextLabel")
		art.Name = "Desen"
		art.AnchorPoint = Vector2.new(0.5, 0.5)
		art.Position = UDim2.fromScale(0.5, 0.34)
		art.Size = UDim2.fromScale(0.9, 0.54)
		art.BackgroundTransparency = 1
		art.Text = poza.desen
		art.TextScaled = true
		art.TextColor3 = WHITE
		art.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
		art.Parent = g
	end
	if url then
		local image = Instance.new("ImageLabel")
		image.Name = "Imagine"
		image.Size = UDim2.fromScale(1, 1)
		image.BackgroundTransparency = 1
		image.ScaleType = Enum.ScaleType.Crop
		image.ZIndex = 2
		image.Image = url
		image.Parent = g
	end
	bow(model, cf * CFrame.new(0, h / 2 + 0.4 * scale, -0.7 * scale), scale, RED)
	return model, h
end

-- pe traseu: panouri mari, stânga-dreapta, întoarse spre cine vine
local TRASEU_START, TRASEU_FINAL = 45, 540
local total = math.min(#POZE, #LOCURI)

for i, poza in ipairs(POZE) do
	local loc = LOCURI[i]
	if not loc then
		warn("Sunt doar " .. #LOCURI .. " locuri pentru poze; restul sunt ignorate.")
		break
	end
	local url = nil
	if poza.id ~= "" then
		url = imageUrl(poza.id)
	end
	framedPhoto("Poza" .. i, onWall(loc[1], loc[2], 12), poza, url, 1)

	local px = TRASEU_START
	if total > 1 then
		px = TRASEU_START + (TRASEU_FINAL - TRASEU_START) * (i - 1) / (total - 1)
	end
	local side = i % 2 == 0 and 1 or -1
	-- zona finală urcă, așa că urcă și panourile
	local pos = Vector3.new(px, 23 + math.max(0, px - 440) * 0.08, side * 26)
	local cf = CFrame.lookAt(pos, Vector3.new(px - 45, pos.Y - 4, 0))
	local model, h = framedPhoto("PozaTraseu" .. i, cf, poza, url, 2.2)
	local poleTop = pos.Y - h / 2
	local behind = cf * CFrame.new(0, 0, 0.6)
	box(model, "Stalp", Vector3.new(1, poleTop + 2, 1), CFrame.new(behind.Position.X, poleTop / 2 + 1, behind.Position.Z), WHITE)
end

---------------------------------------------------------------------------
-- 💌 Mesajele
---------------------------------------------------------------------------
local LOCURI_MESAJE = {
	{ "spate", -5, 7.6 },
	{ "spate", -14, 7.6 },
	{ "spate", 4, 7.6 },
	{ "fata", -19, 14 },
	{ "fata", 19, 14 },
}
for i, text in ipairs(MESAJE) do
	local loc = LOCURI_MESAJE[i]
	if not loc then
		warn("Sunt doar " .. #LOCURI_MESAJE .. " locuri pentru mesaje; restul sunt ignorate.")
		break
	end
	local cf = onWall(loc[1], loc[2], loc[3])
	local model = Instance.new("Model")
	model.Name = "Mesaj" .. i
	model.Parent = root
	box(model, "Margine", Vector3.new(8.4, 5.8, 0.4), cf * CFrame.new(0, 0, -0.2), PINK)
	local card = box(model, "Card", Vector3.new(7.8, 5.2, 0.1), cf * CFrame.new(0, 0, -0.45), WHITE)
	gui(card, text, PINK)
end

---------------------------------------------------------------------------
-- 🐱 Divina, pisicuța voastră (personaj original): lila, cu coroniță de flori
---------------------------------------------------------------------------
local LILAC = Color3.fromRGB(200, 160, 245)
local PLUM = Color3.fromRGB(150, 100, 205)
local MINT = Color3.fromRGB(165, 235, 210)

local function divina(position, lookAt, s, colors)
	local BODY = colors and colors[1] or LILAC
	local ACCENT = colors and colors[2] or PLUM
	local DRESS = colors and colors[3] or MINT
	local model = Instance.new("Model")
	model.Name = "Divina"
	model.Parent = root
	local base = CFrame.lookAt(position, Vector3.new(lookAt.X, position.Y, lookAt.Z))
	local function piece(name, size, px, py, pz, color, tilt)
		return blob(model, name, size * s, base * CFrame.new(px * s, py * s, pz * s) * CFrame.Angles(0, 0, math.rad(tilt or 0)), color)
	end
	piece("Corp", Vector3.new(1.6, 2.2, 1.5), 0, 1.1, 0, BODY)
	piece("Rochita", Vector3.new(2.3, 1.1, 2.1), 0, 0.95, 0, DRESS)
	piece("Cap", Vector3.new(2.5, 2.3, 2.1), 0, 3, 0, BODY)
	piece("Bot", Vector3.new(1.1, 0.7, 0.5), 0, 2.6, -0.9, CREAM)
	piece("Nas", Vector3.new(0.26, 0.2, 0.16), 0, 2.78, -1.14, PINK)
	piece("Zambet", Vector3.new(0.3, 0.07, 0.07), -0.12, 2.5, -1.14, DARK, -25)
	piece("Zambet", Vector3.new(0.3, 0.07, 0.07), 0.12, 2.5, -1.14, DARK, 25)
	for _, sx in ipairs({ -1, 1 }) do
		piece("Ureche", Vector3.new(0.7, 1.5, 0.5), 0.85 * sx, 4.1, 0, ACCENT, -20 * sx)
		piece("Ochi", Vector3.new(0.46, 0.54, 0.16), 0.58 * sx, 3.1, -0.91, DARK)
		piece("Sclipici", Vector3.new(0.16, 0.18, 0.08), 0.58 * sx + 0.08, 3.22, -1, WHITE)
		piece("Obraz", Vector3.new(0.4, 0.24, 0.12), 0.85 * sx, 2.68, -0.74, PINK)
		piece("Mana", Vector3.new(0.45, 1, 0.45), 0.95 * sx, 1.7, -0.2, BODY, 35 * sx)
		piece("Picior", Vector3.new(0.65, 0.5, 0.9), 0.42 * sx, 0.25, -0.5, ACCENT)
	end
	for k = -2, 2 do
		local color = ({ PINK, GOLD, WHITE, GOLD, PINK })[k + 3]
		piece("Floare", Vector3.new(0.45, 0.45, 0.4), k * 0.38, 4.02 - math.abs(k) * 0.12, -0.6, color)
	end
	piece("Coada", Vector3.new(0.4, 1.8, 0.4), 0.9, 1.4, 0.9, ACCENT, -30)
	return model
end

-- una mare lângă măsuță, una pe tort, una pe tejgheaua 5 to go
local big = Vector3.new(cx - 2, y, 22)
divina(big, Vector3.new(cx - 12, y, 0), 2)
local solid = box(root, "ColiziuneDivina", Vector3.new(4, 8, 4), CFrame.new(big + Vector3.new(0, 4, 0)), WHITE)
solid.Transparency = 1
solid.CanCollide = true
divina(Vector3.new(cx + 4, y + 10.5, -6), Vector3.new(cx - 32, y, -6), 0.55)
divina(Vector3.new(cx + 27, y + 4.4, 15), Vector3.new(cx, y, 15), 0.55)

-- 🐈 pisicile gigantice din fundal (cam 44 de unități înălțime)
local GIGANTICE = {
	{ 60, -80 },
	{ 160, 80, { Color3.fromRGB(255, 225, 190), Color3.fromRGB(240, 165, 110), PINK } },
	{ 270, -80, { WHITE, Color3.fromRGB(255, 150, 195), LILAC } },
	{ 380, 80, { Color3.fromRGB(255, 185, 215), PINK, CREAM } },
	{ 490, -80, { Color3.fromRGB(190, 215, 255), Color3.fromRGB(130, 165, 240), GOLD } },
}
for _, g in ipairs(GIGANTICE) do
	local model = divina(Vector3.new(g[1], 1, g[2]), Vector3.new(g[1] - 50, 1, 0), 9, g[3])
	model.Name = "PisicaGigantica"
	for _, part in ipairs(model:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CastShadow = false
			part.CanQuery = false
			part.CanTouch = false
		end
	end
end

-- 🐴 animalele din pozele voastre, pe marginea traseului
local function animal(name, position, lookAt, s)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = root
	local base = CFrame.lookAt(position, Vector3.new(lookAt.X, position.Y, lookAt.Z))
	-- pitch: negativ = partea din față coboară; tilt = înclinare laterală
	local function piece(pieceName, size, px, py, pz, color, pitch, tilt)
		local part = blob(
			model,
			pieceName,
			size * s,
			base * CFrame.new(px * s, py * s, pz * s) * CFrame.Angles(math.rad(pitch or 0), 0, math.rad(tilt or 0)),
			color
		)
		part.CanQuery = false
		part.CanTouch = false
		return part
	end
	return piece, model, base
end

local function horse(name, position, lookAt, s, coat, mane, hoof, star)
	local piece, model, base = animal(name, position, lookAt, s)
	piece("Corp", Vector3.new(2, 2.1, 4.2), 0, 3.4, 0, coat)
	piece("Piept", Vector3.new(1.8, 2.1, 1.7), 0, 3.6, -1.5, coat)
	piece("Crupa", Vector3.new(2, 2.2, 1.9), 0, 3.5, 1.4, coat)
	piece("Gat", Vector3.new(1.1, 2.8, 1.4), 0, 4.9, -2.3, coat, -35)
	piece("Cap", Vector3.new(0.95, 1, 2.1), 0, 5.95, -3.4, coat, -30)
	piece("Bot", Vector3.new(0.75, 0.7, 0.8), 0, 5.5, -4.2, coat)
	if star then
		piece("Stea", Vector3.new(0.3, 0.3, 0.3), 0, 6.1, -4.05, WHITE)
	end
	for _, sx in ipairs({ -1, 1 }) do
		piece("Ureche", Vector3.new(0.28, 0.7, 0.25), 0.3 * sx, 6.7, -2.9, coat)
		piece("OchiAlb", Vector3.new(0.12, 0.34, 0.36), 0.44 * sx, 6.1, -3.4, WHITE)
		piece("Ochi", Vector3.new(0.14, 0.26, 0.26), 0.47 * sx, 6.1, -3.42, DARK)
		piece("Nara", Vector3.new(0.12, 0.14, 0.12), 0.2 * sx, 5.55, -4.56, DARK)
		for _, pz in ipairs({ -1.5, 1.5 }) do
			piece("Picior", Vector3.new(0.65, 3.4, 0.75), 0.6 * sx, 1.7, pz, coat)
			piece("Copita", Vector3.new(0.7, 0.5, 0.85), 0.6 * sx, 0.25, pz, hoof)
		end
	end
	for k = 0, 4 do
		piece("Coama", Vector3.new(0.4, 0.95, 0.75), 0, 6.5 - k * 0.45, -2.55 + k * 0.32, mane, -35)
	end
	piece("Coada", Vector3.new(0.5, 2.6, 0.6), 0, 2.9, 2.5, mane, -12)
	bow(model, base * CFrame.new(0, 3.9 * s, -2.5 * s), 0.8 * s, PINK)
end

local function orangeCat(position, lookAt, s)
	local GINGER = Color3.fromRGB(225, 160, 95)
	local STRIPE = Color3.fromRGB(195, 125, 65)
	local piece = animal("PisicaPortocalie", position, lookAt, s)
	piece("Corp", Vector3.new(1.8, 2.6, 1.8), 0, 1.4, 0.2, GINGER)
	piece("Piept", Vector3.new(1.1, 1.6, 0.6), 0, 1.6, -0.55, WHITE)
	piece("Cap", Vector3.new(1.7, 1.5, 1.5), 0, 3.2, -0.2, GINGER)
	piece("Bot", Vector3.new(0.8, 0.5, 0.45), 0, 2.95, -0.85, WHITE)
	piece("Nas", Vector3.new(0.18, 0.13, 0.12), 0, 3.08, -1.07, PINK)
	for _, sx in ipairs({ -1, 1 }) do
		piece("Ureche", Vector3.new(0.5, 0.85, 0.3), 0.55 * sx, 3.95, -0.1, GINGER, 0, -18 * sx)
		piece("UrecheRoz", Vector3.new(0.28, 0.55, 0.1), 0.54 * sx, 3.92, -0.23, PINK, 0, -18 * sx)
		piece("Ochi", Vector3.new(0.34, 0.36, 0.14), 0.38 * sx, 3.35, -0.85, GOLD)
		piece("Pupila", Vector3.new(0.14, 0.28, 0.08), 0.38 * sx, 3.35, -0.93, DARK)
		piece("PiciorFata", Vector3.new(0.5, 1.5, 0.5), 0.4 * sx, 0.9, -0.65, GINGER)
		piece("Labuta", Vector3.new(0.5, 0.4, 0.8), 0.4 * sx, 0.2, -0.85, WHITE)
		for k = -1, 1, 2 do
			piece("Mustata", Vector3.new(0.75, 0.03, 0.03), 0.65 * sx, 2.95 + k * 0.07, -0.95, WHITE, 0, k * 8 * sx)
		end
	end
	for k = -1, 1 do
		piece("Dunga", Vector3.new(0.13, 0.4, 0.14), k * 0.25, 3.75, -0.69, STRIPE)
	end
	piece("Coada", Vector3.new(0.4, 0.4, 2), 1, 0.35, 0.1, GINGER)
	piece("VarfCoada", Vector3.new(0.42, 0.42, 0.6), 1, 0.35, -0.8, WHITE)
end

orangeCat(Vector3.new(70, 1, -34), Vector3.new(30, 1, 0), 3.5)
horse("CalNegru", Vector3.new(195, 1, 38), Vector3.new(150, 1, 0), 2.6, Color3.fromRGB(52, 42, 44), Color3.fromRGB(22, 18, 22), Color3.fromRGB(90, 75, 70), true)
horse("CalAlb", Vector3.new(335, 1, -38), Vector3.new(290, 1, 0), 2.6, Color3.fromRGB(232, 230, 228), Color3.fromRGB(62, 60, 68), Color3.fromRGB(110, 100, 98), false)

---------------------------------------------------------------------------
-- 🎂 Suflă în lumânări
---------------------------------------------------------------------------
local wish = box(root, "Dorinta", Vector3.new(1, 1, 1), CFrame.new(cx - 3, y + 3, -6), WHITE)
wish.Transparency = 1
wish.CanQuery = false
wish.CanTouch = false
wish:SetAttribute("Tort", Vector3.new(cx + 4, y, -6))
wish:SetAttribute("Centru", Vector3.new(cx, y, 0))
wish:SetAttribute("Suflat", 0)
local prompt = Instance.new("ProximityPrompt")
prompt.Name = "Sufla"
prompt.ActionText = "Suflă în lumânări 🎂"
prompt.ObjectText = "Pune-ți o dorință"
prompt.HoldDuration = 1
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = wish

local wishServer = Instance.new("Script")
wishServer.Name = "Dorinta"
wishServer.Source = [[
local wish = workspace:WaitForChild("Surprize"):WaitForChild("Dorinta")
local prompt = wish:WaitForChild("Sufla")
local cake = wish:GetAttribute("Tort")

-- doar flăcările de pe tort, nu și cele de la lumânările uriașe
local flames = {}
for _, part in ipairs(workspace:WaitForChild("DivaMap"):GetDescendants()) do
	if part.Name == "Flacara" and part:IsA("BasePart") then
		local d = part.Position - cake
		if math.abs(d.X) < 5 and math.abs(d.Z) < 5 then
			table.insert(flames, part)
		end
	end
end

local function setFlames(lit)
	for _, flame in ipairs(flames) do
		flame.Transparency = lit and 0 or 1
		local light = flame:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = lit
		end
	end
end

prompt.Triggered:Connect(function()
	if not prompt.Enabled then
		return
	end
	prompt.Enabled = false
	setFlames(false)
	wish:SetAttribute("Suflat", wish:GetAttribute("Suflat") + 1)
	task.wait(20) -- apoi se reaprind, ca să mai sufle cineva
	setFlames(true)
	prompt.Enabled = true
end)
]]
wishServer.Parent = ServerScriptService

local wishClient = Instance.new("LocalScript")
wishClient.Name = "DorintaEfecte"
wishClient.Source = [[
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local wish = workspace:WaitForChild("Surprize"):WaitForChild("Dorinta")
local center = wish:GetAttribute("Centru")
local colors = {
	Color3.fromRGB(255, 105, 180),
	Color3.fromRGB(200, 150, 255),
	Color3.fromRGB(255, 215, 120),
	Color3.fromRGB(150, 200, 255),
	Color3.fromRGB(255, 255, 255),
}

local function burst()
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 1, 1)
	part.Position = center + Vector3.new(math.random(-22, 22), math.random(10, 16), math.random(-22, 22))
	part.Parent = workspace
	local color = colors[math.random(1, #colors)]
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(color)
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(0.9, 0)
	sparks.Lifetime = NumberRange.new(0.8, 1.5)
	sparks.Speed = NumberRange.new(12, 20)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Acceleration = Vector3.new(0, -9, 0)
	sparks.Drag = 1.5
	sparks.Enabled = false
	sparks.Parent = part
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 24
	light.Brightness = 3
	light.Parent = part
	TweenService:Create(light, TweenInfo.new(1), { Brightness = 0 }):Play()
	sparks:Emit(70)
	Debris:AddItem(part, 3)
end

local function message()
	local gui = Instance.new("ScreenGui")
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 50
	gui.ResetOnSpawn = false
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, 0.25)
	label.Size = UDim2.fromScale(0.1, 0.03)
	label.BackgroundTransparency = 1
	label.Text = "🎂 La mulți ani, Denisa! 🎂"
	label.TextScaled = true
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
	label.Parent = gui
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 105, 180)
	stroke.Thickness = 4
	stroke.Parent = label
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	TweenService:Create(
		label,
		TweenInfo.new(0.8, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Size = UDim2.fromScale(0.8, 0.2) }
	):Play()
	task.wait(6)
	TweenService:Create(label, TweenInfo.new(1), { TextTransparency = 1 }):Play()
	TweenService:Create(stroke, TweenInfo.new(1), { Transparency = 1 }):Play()
	Debris:AddItem(gui, 1.2)
end

wish:GetAttributeChangedSignal("Suflat"):Connect(function()
	local pad = workspace:FindFirstChild("FinishPad")
	local fanfare = pad and pad:FindFirstChild("Fanfare")
	if fanfare then
		fanfare:Play()
	end
	task.spawn(message)
	for _ = 1, 24 do
		burst()
		task.wait(0.28)
	end
end)
]]
wishClient.Parent = StarterPlayerScripts

-- fundiță uriașă deasupra ușii, în interior
bow(root, onWall("fata", 0, 16.8) * CFrame.new(0, 0, -0.8), 2.4, RED)

---------------------------------------------------------------------------
-- ⚡ Încărcare mai rapidă
---------------------------------------------------------------------------
-- podeaua era din sticlă semitransparentă, pe toată sala: greu de afișat
local map = workspace:FindFirstChild("DivaMap")
local glaze = map and map:FindFirstChild("Glazura", true)
if glaze then
	glaze.Material = SMOOTH
	glaze.Transparency = 0
	glaze.Reflectance = 0.08
else
	warn("Nu găsesc podeaua (Glazura), a rămas neschimbată.")
end

-- harta întreagă se încarcă de la început, nu pe bucăți
pcall(function()
	workspace.StreamingEnabled = false
end)
if workspace.StreamingEnabled then
	warn("Debifează de mână: Explorer > Workspace > Properties > StreamingEnabled")
end

-- ecran roz care ține până se încarcă modelele și pozele (maxim 15 secunde)
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local oldLoader = ReplicatedFirst:FindFirstChild("IncarcareSurprize")
if oldLoader then
	oldLoader:Destroy()
end
local loader = Instance.new("LocalScript")
loader.Name = "IncarcareSurprize"
loader.Source = [[
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Players = game:GetService("Players")

local gui = Instance.new("ScreenGui")
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1000
gui.ResetOnSpawn = false
local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundColor3 = Color3.fromRGB(255, 192, 218)
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.FontFace = Font.fromEnum(Enum.Font.FredokaOne)
label.TextSize = 42
label.TextWrapped = true
label.Text = "🎀 Se pregătește surpriza... 🎀"
label.Parent = gui
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
ReplicatedFirst:RemoveDefaultLoadingScreen()

local done = false
task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end
	pcall(function()
		local list = {}
		for _, name in ipairs({ "DivaMap", "Surprize" }) do
			local folder = workspace:FindFirstChild(name)
			if folder then
				table.insert(list, folder)
			end
		end
		local song = game:GetService("SoundService"):FindFirstChild("MuzicaCasuta")
		if song then
			table.insert(list, song)
		end
		ContentProvider:PreloadAsync(list)
	end)
	done = true
end)
local start = os.clock()
while not done and os.clock() - start < 15 do
	task.wait(0.1)
end
gui:Destroy()
]]
loader.Parent = ReplicatedFirst

---------------------------------------------------------------------------
-- 🎵 Muzica
---------------------------------------------------------------------------
if MUZICA ~= "" then
	local music = SoundService:FindFirstChild("Muzica")
	if music and music:IsA("Sound") then
		music.SoundId = "rbxassetid://" .. MUZICA
	else
		warn("Nu găsesc SoundService.Muzica, melodia a rămas neschimbată.")
	end
end

-- 🏠 melodia din căsuță
if MUZICA_CASUTA ~= "" then
	local song = Instance.new("Sound")
	song.Name = "MuzicaCasuta"
	song.SoundId = "rbxassetid://" .. MUZICA_CASUTA
	song.Volume = 0
	song.Looped = true
	song:SetAttribute("Centru", Vector3.new(cx, y, 0))
	song.Parent = SoundService

	local switcher = Instance.new("LocalScript")
	switcher.Name = "MuzicaInCasuta"
	switcher.Source = [[
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local song = SoundService:WaitForChild("MuzicaCasuta")
local background = SoundService:WaitForChild("Muzica", 10)
local backgroundVolume = background and background.Volume or 0
local center = song:GetAttribute("Centru")
local fade = TweenInfo.new(1.5)
local inside = false

while true do
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local now = false
	if root then
		local d = root.Position - center
		now = math.abs(d.X) < 32 and math.abs(d.Z) < 32 and d.Y > -3 and d.Y < 20
	end
	if now ~= inside then
		inside = now
		if inside then
			song.TimePosition = 0
			song:Play()
		end
		TweenService:Create(song, fade, { Volume = inside and 0.5 or 0 }):Play()
		if background then
			TweenService:Create(background, fade, { Volume = inside and 0 or backgroundVolume }):Play()
		end
	end
	task.wait(0.2)
end
]]
	switcher.Parent = StarterPlayerScripts
end

ChangeHistoryService:SetWaypoint("Surprize DIVA")
print("🎀 Gata! Rame puse: " .. total .. ". Apasă F5 ca să testezi, apoi Ctrl+S.")
