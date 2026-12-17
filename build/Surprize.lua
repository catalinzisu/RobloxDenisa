-- 🎀 SURPRIZE: galerie de poze + pisicuța Divina + mesaje
-- Se lipește în Command Bar, în jocul care are deja harta (HappyBirthdayDiva.rbxl).
-- Doar ADAUGĂ lucruri, nu șterge harta. Îl poți rula de câte ori vrei:
-- își reface numai folderul lui, Workspace > Surprize.

---------------------------------------------------------------------------
-- ⚙️ DE COMPLETAT
---------------------------------------------------------------------------
-- id = cifrele din linkul pozei (Creator Hub > Decals). Maxim 8 poze.
-- inalta = true pentru poze pe înalt, false pentru poze pe lat.
-- text = apare în ramă dacă poza lipsește sau nu e aprobată încă.
local POZE = {
	{ id = "", inalta = true, text = "Cea mai frumoasă 💖" },
	{ id = "", inalta = true, text = "DIVA 👑" },
	{ id = "", inalta = true, text = "Te iubim! 🎀" },
	{ id = "", inalta = true, text = "Best friend ever 💕" },
	{ id = "", inalta = true, text = "Sărbătorita 🎂" },
	{ id = "", inalta = true, text = "Pupici 💋" },
}

-- Maxim 5 mesaje.
local MESAJE = {
	"La mulți ani, DIVA! 🎂",
	"Să ai un an la fel de minunat ca tine 💖",
	"Îți mulțumim că ești prietena noastră 🎀",
}

-- Altă melodie din Creator Store (doar cifrele); gol = rămâne cea de acum.
local MUZICA = ""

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

local photos = 0
for i, poza in ipairs(POZE) do
	local loc = LOCURI[i]
	if not loc then
		warn("Sunt doar " .. #LOCURI .. " locuri pentru poze; restul sunt ignorate.")
		break
	end
	local w, h = 7.2, 5.4
	if poza.inalta then
		w, h = 5.8, 7.6
	end
	local cf = onWall(loc[1], loc[2], 12)
	local model = Instance.new("Model")
	model.Name = "Poza" .. i
	model.Parent = root
	box(model, "Rama", Vector3.new(w + 0.8, h + 0.8, 0.4), cf * CFrame.new(0, 0, -0.2), GOLD)
	local panel = box(model, "Panou", Vector3.new(w, h, 0.1), cf * CFrame.new(0, 0, -0.45), CREAM)
	local g = gui(panel, poza.text, PINK)
	if poza.id ~= "" then
		local image = Instance.new("ImageLabel")
		image.Name = "Imagine"
		image.Size = UDim2.fromScale(1, 1)
		image.BackgroundTransparency = 1
		image.ScaleType = Enum.ScaleType.Crop
		image.ZIndex = 2
		image.Image = imageUrl(poza.id)
		image.Parent = g
		photos = photos + 1
	end
	bow(model, cf * CFrame.new(0, h / 2 + 0.4, -0.7), 1, RED)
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

local function divina(position, lookAt, s)
	local model = Instance.new("Model")
	model.Name = "Divina"
	model.Parent = root
	local base = CFrame.lookAt(position, Vector3.new(lookAt.X, position.Y, lookAt.Z))
	local function piece(name, size, px, py, pz, color, tilt)
		return blob(model, name, size * s, base * CFrame.new(px * s, py * s, pz * s) * CFrame.Angles(0, 0, math.rad(tilt or 0)), color)
	end
	piece("Corp", Vector3.new(1.6, 2.2, 1.5), 0, 1.1, 0, LILAC)
	piece("Rochita", Vector3.new(2.3, 1.1, 2.1), 0, 0.95, 0, MINT)
	piece("Cap", Vector3.new(2.5, 2.3, 2.1), 0, 3, 0, LILAC)
	piece("Bot", Vector3.new(1.1, 0.7, 0.5), 0, 2.6, -0.9, CREAM)
	piece("Nas", Vector3.new(0.26, 0.2, 0.16), 0, 2.78, -1.14, PINK)
	piece("Zambet", Vector3.new(0.3, 0.07, 0.07), -0.12, 2.5, -1.14, DARK, -25)
	piece("Zambet", Vector3.new(0.3, 0.07, 0.07), 0.12, 2.5, -1.14, DARK, 25)
	for _, sx in ipairs({ -1, 1 }) do
		piece("Ureche", Vector3.new(0.7, 1.5, 0.5), 0.85 * sx, 4.1, 0, PLUM, -20 * sx)
		piece("Ochi", Vector3.new(0.46, 0.54, 0.16), 0.58 * sx, 3.1, -0.91, DARK)
		piece("Sclipici", Vector3.new(0.16, 0.18, 0.08), 0.58 * sx + 0.08, 3.22, -1, WHITE)
		piece("Obraz", Vector3.new(0.4, 0.24, 0.12), 0.85 * sx, 2.68, -0.74, PINK)
		piece("Mana", Vector3.new(0.45, 1, 0.45), 0.95 * sx, 1.7, -0.2, LILAC, 35 * sx)
		piece("Picior", Vector3.new(0.65, 0.5, 0.9), 0.42 * sx, 0.25, -0.5, PLUM)
	end
	for k = -2, 2 do
		local color = ({ PINK, GOLD, WHITE, GOLD, PINK })[k + 3]
		piece("Floare", Vector3.new(0.45, 0.45, 0.4), k * 0.38, 4.02 - math.abs(k) * 0.12, -0.6, color)
	end
	piece("Coada", Vector3.new(0.4, 1.8, 0.4), 0.9, 1.4, 0.9, PLUM, -30)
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

-- fundiță uriașă deasupra ușii, în interior
bow(root, onWall("fata", 0, 16.8) * CFrame.new(0, 0, -0.8), 2.4, RED)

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

ChangeHistoryService:SetWaypoint("Surprize DIVA")
print("🎀 Gata! Poze puse: " .. photos .. ". Apasă F5 ca să testezi, apoi Ctrl+S.")
