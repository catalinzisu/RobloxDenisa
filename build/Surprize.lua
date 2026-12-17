-- 🎀 SURPRIZE: scene 3D + pisicuța Divina + mesaje + lumânări
-- Se lipește în Command Bar, în jocul care are deja harta (HappyBirthdayDiva.rbxl).
-- Doar ADAUGĂ lucruri, nu șterge harta. Îl poți rula de câte ori vrei:
-- își reface numai folderul lui, Workspace > Surprize.

---------------------------------------------------------------------------
-- ⚙️ DE COMPLETAT
---------------------------------------------------------------------------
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
	{ StarterPlayerScripts, "Performanta" },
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
-- scenele 3D de pe traseu: de unde până unde (pe axa X)
local TRASEU_START, TRASEU_FINAL = 45, 540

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

---------------------------------------------------------------------------
-- 🎬 Scene 3D pe traseu, inspirate din amintirile voastre
---------------------------------------------------------------------------
local rgb = Color3.fromRGB
local SKIN = rgb(250, 214, 192)
local BROWN = rgb(112, 78, 54)
local REDHAIR = rgb(176, 44, 34)
local BLACK = rgb(34, 34, 40)
local WOOD = rgb(205, 150, 85)
local HOTPINK = rgb(240, 30, 105)

-- unelte de construit în coordonate locale: x lateral, y sus, -z = fața scenei
local function kit(model, base, s)
	local function place(make, size, x, y, z, color, rx, ry, rz)
		local cf = base * CFrame.new(x * s, y * s, z * s) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
		local part = make(model, "Piesa", size * s, cf, color)
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		return part
	end
	local k = {}
	function k.ball(...)
		return place(blob, ...)
	end
	function k.box(...)
		return place(box, ...)
	end
	-- „braț” rotunjit între două puncte locale
	function k.limb(a, b, thick, color)
		local from, to = base * (a * s), base * (b * s)
		local part = blob(model, "Piesa", Vector3.new(thick * s, thick * s, (to - from).Magnitude + thick * 0.5 * s), CFrame.lookAt((from + to) / 2, to), color)
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
	end
	return k
end

local V = Vector3.new

-- o = { hair, top, pants, shoes, puffer, hands = { dreapta(+x), stanga(-x) }, pose, turn, kiss, bun, helmet, cap, stole }
local function girl(model, base, s, o)
	local k = kit(model, base, s)
	local h = kit(model, base * CFrame.Angles(0, math.rad(o.turn or 0), 0), s)

	-- corp
	if o.puffer then
		for i = 0, 2 do
			k.ball(V(1.75 - i * 0.08, 0.85, 1.3), 0, 2.15 + i * 0.55, 0, o.top)
		end
		k.ball(V(1.25, 0.55, 1.15), 0, 3.62, 0.05, o.top)
		k.box(V(0.06, 1.5, 0.06), 0, 2.7, -0.64, o.zip or WHITE)
	else
		k.ball(V(1.5, 2.2, 1.05), 0, 2.75, 0, o.top)
		k.ball(V(1.5, 0.7, 0.95), 0, 3.3, 0, o.top)
	end
	k.ball(V(0.5, 0.7, 0.5), 0, 3.65, 0, SKIN)

	-- picioare
	for _, sx in ipairs({ -1, 1 }) do
		if o.pose == "ride" then
			k.ball(V(0.7, 2, 0.8), 1.0 * sx, 1.15, -0.1, o.pants, 0, 0, 12 * sx)
			k.ball(V(0.5, 0.42, 0.95), 1.2 * sx, 0.15, -0.3, o.shoes)
		elseif o.pose ~= "sit" then
			k.ball(V(0.68, 2.2, 0.72), 0.37 * sx, 1.1, 0, o.pants)
			k.ball(V(0.55, 0.4, 0.95), 0.38 * sx, 0.2, -0.15, o.shoes)
		end
	end

	-- brațe cu cot
	for i, sx in ipairs({ 1, -1 }) do
		local hand = o.hands and o.hands[i] or V(1.15 * sx, 1.75, -0.1)
		local shoulder = V(0.72 * sx, 3.25, 0)
		local elbow = (shoulder + hand) / 2 + V(0.28 * sx, -0.25, 0.05)
		local thick = o.puffer and 0.68 or 0.5
		k.limb(shoulder, elbow, thick, o.top)
		k.limb(elbow, hand, thick * 0.9, o.top)
		k.ball(V(0.34, 0.34, 0.34), hand.X, hand.Y, hand.Z, SKIN)
	end

	-- cap și față
	h.ball(V(1.5, 1.6, 1.4), 0, 4.35, 0, SKIN)
	h.ball(V(0.13, 0.15, 0.14), 0, 4.2, -0.69, SKIN)
	for _, sx in ipairs({ -1, 1 }) do
		h.ball(V(0.3, 0.3, 0.1), 0.31 * sx, 4.38, -0.62, WHITE)
		h.ball(V(0.2, 0.26, 0.1), 0.31 * sx, 4.37, -0.66, rgb(70, 95, 115))
		h.ball(V(0.1, 0.14, 0.06), 0.31 * sx, 4.37, -0.7, DARK)
		h.ball(V(0.06, 0.06, 0.04), 0.31 * sx + 0.05, 4.43, -0.72, WHITE)
		h.ball(V(0.36, 0.07, 0.1), 0.32 * sx, 4.54, -0.64, DARK, 0, 0, 8 * sx)
		h.ball(V(0.32, 0.06, 0.07), 0.32 * sx, 4.7, -0.6, o.hair, 0, 0, -6 * sx)
		h.ball(V(0.26, 0.14, 0.07), 0.46 * sx, 4.1, -0.52, rgb(255, 170, 180))
	end
	if o.kiss then
		h.ball(V(0.22, 0.2, 0.18), 0, 3.93, -0.62, rgb(215, 85, 115))
	else
		h.ball(V(0.2, 0.07, 0.08), -0.08, 3.94, -0.62, rgb(205, 75, 105), 0, 0, -14)
		h.ball(V(0.2, 0.07, 0.08), 0.08, 3.94, -0.62, rgb(205, 75, 105), 0, 0, 14)
	end

	-- păr
	h.ball(V(1.7, 1.7, 1.35), 0, 4.5, 0.24, o.hair)
	if o.bun then
		h.ball(V(1.5, 0.5, 0.9), 0, 4.98, -0.12, o.hair)
		h.ball(V(0.55, 0.55, 0.55), 0, 4.5, 1, o.hair)
	else
		h.ball(V(1.5, 2.5, 0.55), 0, 3.6, 0.62, o.hair)
		for _, sx in ipairs({ -1, 1 }) do
			h.ball(V(0.85, 0.42, 0.6), 0.38 * sx, 4.98, -0.36, o.hair, 0, 0, -24 * sx)
			h.ball(V(0.4, 2.4, 0.5), 0.76 * sx, 3.72, -0.12, o.hair)
		end
	end

	if o.helmet then
		h.ball(V(1.85, 1.35, 1.8), 0, 5, 0.06, o.helmet)
		h.ball(V(1.9, 0.26, 1.86), 0, 4.82, 0.04, CREAM)
		h.ball(V(1.2, 0.14, 0.6), 0, 4.78, -0.85, o.helmet)
	end
	if o.cap then
		h.ball(V(1.75, 0.7, 1.65), 0, 5.12, 0.1, BLACK)
		h.box(V(1.9, 0.12, 1.9), 0, 5.46, 0.1, BLACK, 0, 45, 0)
		h.box(V(0.05, 0.8, 0.05), 1.1, 5.05, 0.1, GOLD)
		h.ball(V(0.16, 0.3, 0.16), 1.1, 4.6, 0.1, GOLD)
		for i = -2, 2 do
			h.ball(V(0.36, 0.3, 0.36), i * 0.27, 5.6, -0.35 + math.abs(i) * 0.2, i % 2 == 0 and WHITE or rgb(255, 180, 205))
		end
	end
	if o.stole then
		for _, sx in ipairs({ -1, 1 }) do
			k.box(V(0.42, 2, 0.12), 0.36 * sx, 2.55, -0.56, o.stole)
			k.ball(V(0.2, 0.2, 0.08), 0.36 * sx, 2.0, -0.65, GOLD)
		end
	end
end

local function horse(model, base, s, coat, mane, star)
	local k = kit(model, base, s)
	k.ball(V(2, 2.1, 4.2), 0, 3.4, 0, coat)
	k.ball(V(1.8, 2.1, 1.7), 0, 3.6, -1.5, coat)
	k.ball(V(2, 2.2, 1.9), 0, 3.5, 1.4, coat)
	k.ball(V(1.1, 2.8, 1.4), 0, 4.9, -2.3, coat, -35)
	k.ball(V(0.95, 1, 2.1), 0, 5.95, -3.4, coat, -30)
	k.ball(V(0.75, 0.7, 0.8), 0, 5.5, -4.2, coat)
	if star then
		k.ball(V(0.3, 0.3, 0.3), 0, 6.1, -4.05, WHITE)
	end
	for _, sx in ipairs({ -1, 1 }) do
		k.ball(V(0.28, 0.7, 0.25), 0.3 * sx, 6.7, -2.9, coat)
		k.ball(V(0.12, 0.34, 0.36), 0.44 * sx, 6.1, -3.4, WHITE)
		k.ball(V(0.14, 0.26, 0.26), 0.47 * sx, 6.1, -3.42, DARK)
		k.ball(V(0.12, 0.14, 0.12), 0.2 * sx, 5.55, -4.56, DARK)
		for _, pz in ipairs({ -1.5, 1.5 }) do
			k.ball(V(0.65, 3.4, 0.75), 0.6 * sx, 1.7, pz, coat)
			k.ball(V(0.7, 0.5, 0.85), 0.6 * sx, 0.25, pz, rgb(95, 80, 74))
		end
	end
	for i = 0, 4 do
		k.ball(V(0.4, 0.95, 0.75), 0, 6.5 - i * 0.45, -2.55 + i * 0.32, mane, -35)
	end
	k.ball(V(0.5, 2.6, 0.6), 0, 2.9, 2.5, mane, -12)
	return k
end

local SCENE = {
	{
		text = "Diva și pisica 🐱",
		build = function(model, base, s, k)
			k.box(V(8, 6.6, 0.3), 0, 3.3, 1.8, rgb(238, 234, 232))
			k.box(V(2.2, 6, 0.3), -2.5, 3, 1.6, rgb(240, 230, 200))
			k.box(V(0.25, 6.2, 0.5), -1.3, 3.1, 1.55, rgb(125, 30, 60))
			for _, py in ipairs({ 1.2, 3, 4.8 }) do
				k.box(V(1.5, 1.3, 0.1), -2.6, py, 1.42, rgb(225, 214, 182))
			end
			k.ball(V(0.55, 0.14, 0.14), -1.75, 3, 1.3, WHITE)
			girl(model, base, s, {
				hair = BROWN, top = BLACK, zip = rgb(90, 90, 100), pants = rgb(95, 98, 108), shoes = WHITE, puffer = true,
				hands = { V(0.75, 2.3, -1.15), V(-0.65, 2.2, -1.2) },
			})
			local GINGER, STRIPE = rgb(226, 162, 98), rgb(196, 128, 70)
			k.ball(V(2, 1.05, 0.95), -0.05, 2.7, -1.05, GINGER, 0, 0, 14)
			k.ball(V(1.1, 0.75, 0.5), -0.05, 2.78, -1.35, WHITE, 0, 0, 14)
			k.ball(V(1, 0.92, 0.9), 0.85, 3.35, -1.2, GINGER)
			k.ball(V(0.5, 0.34, 0.3), 0.85, 3.17, -1.6, WHITE)
			k.ball(V(0.12, 0.09, 0.08), 0.85, 3.27, -1.75, rgb(225, 130, 125))
			for _, sx in ipairs({ -1, 1 }) do
				k.ball(V(0.3, 0.55, 0.2), 0.85 + 0.32 * sx, 3.82, -1.15, GINGER, 0, 0, -16 * sx)
				k.ball(V(0.2, 0.2, 0.1), 0.85 + 0.22 * sx, 3.43, -1.6, rgb(215, 195, 90))
				k.ball(V(0.08, 0.16, 0.05), 0.85 + 0.22 * sx, 3.43, -1.66, DARK)
				k.ball(V(0.5, 0.02, 0.02), 0.85 + 0.42 * sx, 3.15, -1.65, WHITE, 0, 0, 6 * sx)
			end
			for i = -1, 1 do
				k.ball(V(0.08, 0.24, 0.08), 0.85 + i * 0.15, 3.67, -1.48, STRIPE)
			end
			k.limb(V(0.2, 2.75, -1.35), V(-0.75, 2.75, -1.75), 0.34, GINGER)
			k.ball(V(0.36, 0.34, 0.36), -0.85, 2.75, -1.8, WHITE)
			k.limb(V(-0.7, 2.35, -1.2), V(-1.1, 2.95, -1.6), 0.36, GINGER)
			k.ball(V(0.34, 0.4, 0.34), -1.13, 3.05, -1.63, WHITE)
			k.limb(V(-0.6, 2.3, -1.2), V(-0.35, 1, -1.35), 0.3, GINGER)
		end,
	},
	{
		text = "Diva călare 🐴",
		build = function(model, base, s, k)
			k.box(V(10.5, 0.14, 2.6), 0, 0.06, -1.9, rgb(205, 200, 195))
			k.box(V(10.5, 0.12, 4), 0, 0.05, 1.3, rgb(130, 190, 95))
			for i = -2, 2 do
				local tx, big = i * 2.2, 1 + (i % 2) * 0.2
				k.box(V(0.4, 1.4, 0.4), tx, 0.7, 2.7, rgb(110, 75, 50))
				for j = 0, 4 do
					local w = (2.5 - j * 0.48) * big
					k.ball(V(w, 1.7, w * 0.75), tx, 1.7 + j * 1.15 * big, 2.7, rgb(50 + j * 8, 110 + j * 9, 62))
				end
			end
			local side = base * CFrame.Angles(0, math.rad(-90), 0)
			local coat, mane = rgb(54, 43, 44), rgb(22, 18, 22)
			local hk = horse(model, side, s, coat, mane, true)
			hk.ball(V(2.2, 1.6, 2), 0, 3.75, 0.35, rgb(128, 106, 88))
			hk.ball(V(1.5, 0.6, 1.6), 0, 4.45, 0.3, rgb(40, 34, 36))
			hk.ball(V(1.0, 0.14, 0.9), 0, 5.62, -4, rgb(70, 50, 40))
			for _, sx in ipairs({ -1, 1 }) do
				hk.limb(V(0.4 * sx, 5.5, -4), V(0.25 * sx, 5.1, -0.85), 0.1, rgb(70, 50, 40))
			end
			girl(model, side * CFrame.new(0, 2.75 * s, 0.3 * s), s, {
				hair = BROWN, top = rgb(56, 52, 66), pants = rgb(104, 116, 134), shoes = WHITE, pose = "ride",
				turn = 60, helmet = rgb(160, 45, 70), hands = { V(0.25, 2.35, -1.1), V(-0.25, 2.35, -1.1) },
			})
		end,
	},
	{
		text = "Diva la curs 📚",
		build = function(model, base, s, k)
			k.box(V(9, 6.6, 0.3), 0, 3.3, 2.2, rgb(232, 205, 155))
			k.box(V(6.6, 3.2, 0.2), 0, 4.6, 1.95, WOOD)
			local board = k.box(V(6.2, 2.8, 0.2), 0, 4.6, 1.85, rgb(45, 95, 75))
			local chalk = gui(board, "DIVA = 10 ⭐", WHITE):FindFirstChildOfClass("TextLabel")
			chalk.Position = UDim2.fromScale(0.5, 0.2)
			chalk.Size = UDim2.fromScale(0.9, 0.3)
			girl(model, base * CFrame.new(0, -0.5 * s, 0) * CFrame.Angles(0, math.rad(45), 0), s, {
				hair = BROWN, top = BLACK, pants = BLACK, shoes = BLACK, pose = "sit", bun = true, turn = -45,
				hands = { V(0.7, 2.45, -1.1), V(-0.5, 2.45, -1.2) },
			})
			k.box(V(7.5, 0.2, 1.9), 0, 1.75, -1.5, WOOD)
			k.box(V(7.5, 1.6, 0.15), 0, 0.85, -0.75, rgb(180, 125, 70))
			k.box(V(7.5, 0.25, 1.1), 0, 1.1, 0.5, rgb(180, 125, 70))
			for _, sx in ipairs({ -1, 1 }) do
				k.box(V(0.25, 1.7, 1.8), 3.5 * sx, 0.85, -1.5, rgb(165, 112, 62))
			end
			k.box(V(1.5, 0.08, 1.1), 1.9, 1.9, -1.7, WHITE, 0, 12, 0)
			for i = -2, 2 do
				k.box(V(1.2, 0.02, 0.03), 1.9, 1.95, -1.7 + i * 0.16, rgb(150, 180, 230), 0, 12, 0)
			end
			k.box(V(0.5, 0.08, 0.95), -2, 1.9, -1.6, BLACK, 0, -15, 0)
			k.box(V(0.08, 0.08, 1), 0.8, 1.9, -1.9, PINK, 0, 50, 0)
		end,
	},
	{
		text = "Pupici 💋",
		build = function(model, base, s, k)
			k.box(V(9, 0.12, 6), 0, 0.05, 0, rgb(92, 94, 102))
			k.box(V(9, 0.3, 0.45), 0, 0.14, 1.5, rgb(170, 165, 160))
			k.box(V(9, 6, 0.3), 0, 3, 2.7, rgb(215, 208, 178))
			k.box(V(0.4, 0.04, 1.8), -3.4, 0.13, -1.4, WHITE)
			for _, sx in ipairs({ -1, 1 }) do
				k.box(V(0.35, 0.04, 1), -3.4 + 0.3 * sx, 0.13, -2.3, WHITE, 0, 40 * sx, 0)
			end
			girl(model, base * CFrame.new(-0.9 * s, 0, 0.1 * s) * CFrame.Angles(0, math.rad(8), 0), s, {
				hair = BROWN, top = HOTPINK, pants = BLACK, shoes = BLACK, puffer = true, kiss = true,
				hands = { V(0.45, 2.35, -1.3), V(-0.65, 2.35, -1.3) },
			})
			girl(model, base * CFrame.new(1.2 * s, -0.1 * s, -0.1 * s) * CFrame.Angles(0, math.rad(-8), 0), s, {
				hair = REDHAIR, top = rgb(215, 20, 115), zip = BLACK, pants = BLACK, shoes = BLACK, puffer = true, kiss = true,
				hands = { V(1.7, 4.1, -1.2), V(-1, 1.8, -0.3) },
			})
			-- laptopul, cu ecranul spre privitor, și telefonul de selfie
			k.box(V(1.6, 0.1, 1.1), -1, 2.45, -1.55, rgb(64, 66, 74))
			local screen = k.box(V(1.6, 1.1, 0.08), -1, 3, -1.0, rgb(40, 40, 48))
			gui(screen, "💖", WHITE)
			k.box(V(0.45, 0.85, 0.08), 3.05, 4.3, -1.2, BLACK)
			k.ball(V(0.4, 1.4, 0.4), 0.4, 1, -0.7, rgb(215, 30, 45))
		end,
	},
	{
		text = "Diva și calul alb 🐎",
		build = function(model, base, s, k)
			k.box(V(9, 0.12, 6), 0, 0.05, 0.4, rgb(196, 165, 115))
			k.box(V(9, 7.4, 0.2), 0, 3.7, 3.4, rgb(236, 232, 226))
			k.box(V(3.4, 1.2, 0.1), 1.5, 5.6, 3.25, rgb(210, 235, 255))
			local side = base * CFrame.new(1.2 * s, 0, 1.9 * s) * CFrame.Angles(0, math.rad(90), 0)
			horse(model, side, s, rgb(232, 230, 228), rgb(62, 60, 68), false)
			k.box(V(9, 2.6, 0.25), 0, 1.3, 0.6, rgb(214, 158, 92))
			k.box(V(9, 0.25, 0.4), 0, 2.7, 0.6, rgb(140, 125, 108))
			for _, px in ipairs({ -4.4, 0.6, 4.4 }) do
				k.box(V(0.3, 7.4, 0.4), px, 3.7, 0.6, rgb(150, 132, 110))
			end
			for i = 0, 5 do
				k.box(V(0.1, 3.6, 0.1), 1.15 + i * 0.55, 4.6, 0.6, rgb(150, 132, 110))
			end
			k.box(V(9, 0.3, 0.4), 0, 6.5, 0.6, rgb(150, 132, 110))
			for i = -1, 1 do
				k.box(V(0.4, 0.4, 3.2), i * 3, 7.4, 2, rgb(125, 85, 55))
			end
			local plate = k.box(V(1.5, 1.2, 0.08), -2.5, 1.5, 0.4, BLACK)
			gui(plate, "🐴💖", WHITE)
			girl(model, base * CFrame.new(0.5 * s, 0, -0.5 * s), s, {
				hair = BROWN, top = rgb(225, 25, 65), pants = rgb(125, 155, 190), shoes = WHITE, puffer = true,
				hands = { V(1.1, 1.8, -0.2), V(-1.75, 4.1, 0.6) },
			})
			-- geanta neagră cu lanț
			k.ball(V(0.5, 0.85, 0.75), 1.55, 2.1, -0.5, BLACK)
			k.limb(V(1.5, 2.4, -0.7), V(0.95, 3.7, -0.75), 0.08, GOLD)
		end,
	},
	{
		text = "Absolventele 🎓",
		build = function(model, base, s, k)
			k.box(V(9.5, 6.8, 0.3), 0, 3.4, 2.2, rgb(224, 230, 236))
			for i = -2, 2 do
				k.ball(V(1, 1.2, 1), i * 1.8, 6.1 + (i % 2) * 0.4, 1.6, i % 2 == 0 and rgb(70, 110, 225) or WHITE)
			end
			for i, hair in ipairs({ BROWN, REDHAIR }) do
				local sx = i == 1 and 1 or -1 -- șatena în stânga privitorului
				girl(model, base * CFrame.new(1.5 * sx * s, -0.4 * s, 0.2 * s), s, {
					hair = hair, top = BLACK, pants = BLACK, shoes = BLACK, pose = "sit", cap = true, stole = rgb(30, 180, 210),
					hands = { V(0.4, 2.25, -1.3), V(-0.4, 2.25, -1.3) },
				})
				-- cutie roz cu fundiță auriu-deschis
				k.box(V(1.5, 0.55, 1), 3 * sx, 2.05, -1.6, rgb(255, 195, 185))
				bow(model, base * CFrame.new(3 * sx * s, 2.45 * s, -1.6 * s), 0.45 * s, GOLD)
			end
			k.box(V(8.5, 0.2, 2), 0, 1.65, -1.6, rgb(235, 205, 160))
			for _, sx in ipairs({ -1, 1 }) do
				k.box(V(0.25, 1.6, 1.7), 4 * sx, 0.8, -1.6, rgb(205, 170, 120))
			end
			-- garoafe albe și un telefon pe masă
			for i = -1, 1 do
				k.limb(V(i * 0.22, 1.8, -2.1), V(i * 0.45, 2.75, -2), 0.08, rgb(90, 165, 85))
				k.ball(V(0.42, 0.36, 0.42), i * 0.47, 2.85, -2, i == 0 and rgb(255, 185, 205) or WHITE)
			end
			k.box(V(0.5, 0.08, 0.9), 1.5, 1.8, -2, BLACK, 0, 60, 0)
		end,
	},
}

for i, scene in ipairs(SCENE) do
	local s = 2.4
	local px = TRASEU_START + (TRASEU_FINAL - TRASEU_START) * (i - 1) / (#SCENE - 1)
	local side = i % 2 == 0 and 1 or -1
	local top = 7 + math.max(0, px - 440) * 0.08 -- zona finală urcă
	local model = Instance.new("Model")
	model.Name = "Scena" .. i
	model.Parent = root
	local pos = V(px, top, side * 35)
	local base = CFrame.lookAt(pos, V(px - 40, top, 0))
	-- podium cu titlu
	local height = top - 1
	local podium = box(model, "Podium", V(11 * s, height, 7.6 * s), base * CFrame.new(0, -height / 2, 0.2 * s), PINK)
	box(model, "Bordura", V(11.3 * s, 0.6, 7.9 * s), base * CFrame.new(0, -0.35, 0.2 * s), CREAM)
	gui(podium, scene.text, WHITE)
	scene.build(model, base, s, kit(model, base, s))
end

---------------------------------------------------------------------------
-- 🍭 Tărâmul de dulciuri: umple podeaua de pe lângă sărituri
---------------------------------------------------------------------------
local candy = Instance.new("Folder")
candy.Name = "TaramDulciuri"
candy.Parent = root
local rng = Random.new(1812) -- mereu același aranjament
local PASTELS = { rgb(255, 150, 200), rgb(205, 165, 250), rgb(255, 222, 140), rgb(165, 215, 255), rgb(175, 238, 210), CREAM }
local function pastel()
	return PASTELS[rng:NextInteger(1, #PASTELS)]
end

-- fiecare piesă de decor: 1 unitate locală = s unități în joc
local TALL = {
	function(k) -- acadea
		local c = pastel()
		k.box(V(0.35, 8, 0.35), 0, 4, 0, WHITE)
		k.ball(V(5, 5, 1), 0, 9.5, 0, c)
		k.ball(V(3.7, 3.7, 1.15), 0, 9.5, 0, WHITE)
		k.ball(V(2.5, 2.5, 1.3), 0, 9.5, 0, c)
		k.ball(V(1.2, 1.2, 1.45), 0, 9.5, 0, WHITE)
		k.ball(V(1.5, 1.1, 0.5), -0.75, 6.8, -0.3, RED, 0, 0, -18)
		k.ball(V(1.5, 1.1, 0.5), 0.75, 6.8, -0.3, RED, 0, 0, 18)
		k.ball(V(0.6, 0.6, 0.6), 0, 6.8, -0.4, RED)
	end,
	function(k) -- turn de macarons
		for i = 0, 4 do
			local c, w = pastel(), 4.6 - i * 0.55
			local x = (i % 2 == 0 and 0.2 or -0.2)
			k.ball(V(w, 1.3, w), x, 0.7 + i * 1.75, 0, c)
			k.ball(V(w * 0.94, 0.7, w * 0.94), x, 1.2 + i * 1.75, 0, WHITE)
			k.ball(V(w, 1.3, w), x, 1.7 + i * 1.75, 0, c)
		end
		k.ball(V(1.1, 1.1, 1.1), 0, 10, 0, rgb(225, 40, 75))
	end,
	function(k) -- copac din vată de zahăr
		local c = pastel()
		k.box(V(0.7, 6, 0.7), 0, 3, 0, WHITE)
		k.ball(V(5.5, 4, 5), 0, 7, 0, c)
		k.ball(V(3.6, 3, 3.4), -1.9, 6.3, -0.6, c:Lerp(WHITE, 0.25))
		k.ball(V(3.6, 3, 3.4), 1.9, 6.5, 0.4, c:Lerp(WHITE, 0.15))
		k.ball(V(3.6, 3, 3.6), 0.2, 8.8, 0, c:Lerp(WHITE, 0.4))
	end,
	function(k) -- floare uriașă
		local c = pastel()
		k.box(V(0.35, 7, 0.35), 0, 3.5, 0, rgb(130, 205, 135))
		k.ball(V(2.4, 0.5, 1), 1.1, 2.6, 0, rgb(130, 205, 135), 0, 0, 25)
		k.ball(V(2.4, 0.5, 1), -1.1, 3.6, 0, rgb(130, 205, 135), 0, 0, -25)
		for i = 0, 5 do
			local a = i / 6 * math.pi * 2
			k.ball(V(2.2, 2.2, 0.7), math.cos(a) * 1.5, 8 + math.sin(a) * 1.5, 0, c)
		end
		k.ball(V(1.6, 1.6, 1.1), 0, 8, -0.1, GOLD)
	end,
	function(k) -- inimă pe băț
		local c = rng:NextInteger(1, 2) == 1 and PINK or RED
		k.box(V(0.3, 6, 0.3), 0, 3, 0, WHITE)
		k.ball(V(2.6, 4.6, 1.5), -0.85, 7.7, 0, c, 0, 0, 38)
		k.ball(V(2.6, 4.6, 1.5), 0.85, 7.7, 0, c, 0, 0, -38)
		k.ball(V(0.6, 1, 0.3), 1.6, 8.7, -0.6, WHITE, 0, 0, -38)
	end,
}

local LOW = {
	function(k) -- ciupercuțe
		for _, m in ipairs({ { 0, 0, 1 }, { 1.7, 0.7, 0.65 } }) do
			local x, z, w = m[1], m[2], m[3]
			k.ball(V(0.9 * w, 2 * w, 0.9 * w), x, 0.9 * w, z, CREAM)
			k.ball(V(2.8 * w, 1.6 * w, 2.8 * w), x, 2 * w, z, w == 1 and PINK or rgb(205, 165, 250))
			k.ball(V(0.55 * w, 0.3 * w, 0.55 * w), x, 2.75 * w, z, WHITE)
			k.ball(V(0.5 * w, 0.5 * w, 0.3 * w), x - 0.6 * w, 2.3 * w, z - 1.1 * w, WHITE)
		end
	end,
	function(k) -- buchet de flori
		for i = -1, 1 do
			local c, h = pastel(), 1.7 + (i % 2) * 0.6
			k.box(V(0.14, h, 0.14), i * 1.1, h / 2, i * 0.4, rgb(130, 205, 135))
			k.ball(V(1.3, 0.4, 1.3), i * 1.1, h, i * 0.4, c)
			k.ball(V(0.5, 0.5, 0.5), i * 1.1, h + 0.15, i * 0.4, GOLD)
		end
	end,
	function(k) -- jeleuri rotunde
		for _, m in ipairs({ { 0, 0, 2.2 }, { 1.8, -0.5, 1.6 }, { 0.7, 1.6, 1.3 } }) do
			k.ball(V(m[3], m[3], m[3]), m[1], m[3] * 0.4, m[2], pastel())
		end
	end,
	function(k) -- norișor
		k.ball(V(4.5, 1.8, 2.6), 0, 0.7, 0, WHITE)
		k.ball(V(2.4, 2.2, 2.2), -0.8, 1.5, 0, WHITE)
		k.ball(V(2, 1.7, 1.9), 1, 1.3, 0, CREAM)
	end,
}

-- locuri ocupate: { x, z, rază }
local taken = {}
for _, g in ipairs(GIGANTICE) do
	table.insert(taken, { g[1], g[2], 14 })
end
local scenes = {}
for i = 1, #SCENE do
	local px = TRASEU_START + (TRASEU_FINAL - TRASEU_START) * (i - 1) / (#SCENE - 1)
	local side = i % 2 == 0 and 1 or -1
	table.insert(taken, { px, side * 35, 17 })
	table.insert(scenes, { px, side })
end

local function free(x, z, radius, tall)
	-- culoarul săriturilor și căsuța rămân libere
	if math.abs(z) < 15 + radius or (x > 555 and math.abs(z) < 40 + radius) then
		return false
	end
	for _, t in ipairs(taken) do
		local dx, dz, r = x - t[1], z - t[2], t[3] + radius
		if dx * dx + dz * dz < r * r then
			return false
		end
	end
	if tall then
		-- nimic înalt între jucător și o scenă
		for _, sc in ipairs(scenes) do
			if z * sc[2] > 0 and math.abs(z) < 48 and x > sc[1] - 48 and x < sc[1] then
				return false
			end
		end
	end
	return true
end

local function scatter(kinds, count, radius, minScale, maxScale, tall)
	local placed = 0
	for _ = 1, count * 25 do
		if placed >= count then
			break
		end
		local x, z = rng:NextNumber(-65, 745), rng:NextNumber(-74, 74)
		if free(x, z, radius, tall) then
			placed = placed + 1
			table.insert(taken, { x, z, radius })
			local model = Instance.new("Model")
			model.Name = tall and "DecorMare" or "DecorMic"
			model.Parent = candy
			local pos = V(x, 1, z)
			-- întors spre cine vine pe traseu
			local base = CFrame.lookAt(pos, V(x - 45, 1, 0))
			kinds[(placed - 1) % #kinds + 1](kit(model, base, rng:NextNumber(minScale, maxScale)))
		end
	end
	return placed
end
local decorCount = scatter(TALL, 45, 7, 1.7, 2.6, true) + scatter(LOW, 75, 4, 1.5, 2.4, false)

-- arcade de baloane peste traseu: start, cele două checkpoint-uri, înainte de căsuță
for _, arch in ipairs({ { 8, 10 }, { 292, 10 }, { 428, 10 }, { 566, 21 } }) do
	local model = Instance.new("Model")
	model.Name = "ArcadaBaloane"
	model.Parent = candy
	local k = kit(model, CFrame.new(arch[1], arch[2] - 4, 0), 1)
	for i = 0, 16 do
		local a = i / 16 * math.pi
		local d = 4.2 + (i % 3) * 0.5
		k.ball(V(d, d * 1.1, d), (i % 2) * 1.2, math.sin(a) * 22, math.cos(a) * 17, PASTELS[i % 5 + 1])
	end
end

-- sclipici care plutește ușor deasupra traseului
for i = 0, 4 do
	local cloud = box(candy, "Sclipici", V(110, 1, 90), CFrame.new(60 + i * 115, 46, 0), WHITE)
	cloud.Transparency = 1
	cloud.CanQuery = false
	cloud.CanTouch = false
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkle.Color = ColorSequence.new(rgb(255, 190, 225), rgb(255, 235, 180))
	sparkle.LightEmission = 0.6
	sparkle.Size = NumberSequence.new(0.7)
	sparkle.Rate = 10
	sparkle.Lifetime = NumberRange.new(8, 11)
	sparkle.Speed = NumberRange.new(3, 5)
	sparkle.SpreadAngle = Vector2.new(20, 20)
	sparkle.EmissionDirection = Enum.NormalId.Bottom
	sparkle.Parent = cloud
end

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

-- ecran roz care ține până se încarcă modelele și pozele (maxim 12 secunde)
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
				-- doar ce are de descărcat: modele, texturi, sunete
				for _, item in ipairs(folder:GetDescendants()) do
					if item:IsA("MeshPart") or item:IsA("SurfaceAppearance") or item:IsA("Sound") then
						table.insert(list, item)
					end
				end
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
while not done and os.clock() - start < 12 do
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

---------------------------------------------------------------------------
-- 🚀 Optimizare pentru calculatoare slabe și telefoane
---------------------------------------------------------------------------
-- piesele mici, luminoase sau care se mișcă nu mai fac umbre
local NO_SHADOW = { Bec = true, Stegulet = true, Sfoara = true, Balon = true, Luciu = true, Nod = true, Flacara = true, Lampa = true }
local shadowsOff = 0
for _, folder in ipairs({ map or root, root }) do
	for _, part in ipairs(folder:GetDescendants()) do
		if part:IsA("BasePart") and part.CastShadow then
			local size = part.Size
			if NO_SHADOW[part.Name] or part.Transparency >= 0.5 or math.max(size.X, size.Y, size.Z) < 4 then
				part.CastShadow = false
				shadowsOff = shadowsOff + 1
			end
		end
	end
end

-- baloanele din spate sau de departe nu se mai mișcă degeaba
local decor = StarterPlayerScripts:FindFirstChild("Decor")
if decor and not string.find(decor.Source, "BOB_DISTANCE", 1, true) then
	local loop = "for model, f in floating do\n"
	local from, to = string.find(decor.Source, loop, 1, true)
	if from then
		decor.Source = string.sub(decor.Source, 1, to)
			.. "\t\tlocal BOB_DISTANCE = 160\n"
			.. "\t\tif (f.base.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > BOB_DISTANCE then\n"
			.. "\t\t\tcontinue\n\t\tend\n"
			.. string.sub(decor.Source, to + 1)
	else
		warn("Nu am putut optimiza baloanele (scriptul Decor e diferit).")
	end
end

-- dacă jocul merge greu pe un dispozitiv, scoate treptat din decor, doar acolo
local perf = Instance.new("LocalScript")
perf.Name = "Performanta"
perf.Source = [[
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local candy = workspace:WaitForChild("Surprize"):WaitForChild("TaramDulciuri")

local function hide(name)
	for _, item in ipairs(candy:GetChildren()) do
		if item.Name == name then
			item.Parent = nil
		end
	end
end
local function disable(className)
	for _, effect in ipairs(Lighting:GetChildren()) do
		if effect:IsA(className) then
			effect.Enabled = false
		end
	end
end
local steps = {
	function()
		hide("Sclipici")
		disable("SunRaysEffect")
		hide("DecorMic")
	end,
	function()
		disable("BloomEffect")
		hide("DecorMare")
	end,
	function()
		Lighting.GlobalShadows = false
	end,
}

local function fps(seconds)
	local frames, start = 0, os.clock()
	while os.clock() - start < seconds do
		RunService.RenderStepped:Wait()
		frames = frames + 1
	end
	return frames / (os.clock() - start)
end

task.wait(15) -- după încărcare
local step, slow = 1, 0
while step <= #steps do
	if fps(3) < 30 then
		slow = slow + 1
	else
		slow = 0
	end
	if slow >= 2 then
		steps[step]()
		step = step + 1
		slow = 0
		task.wait(2)
	end
	task.wait(1)
end
]]
perf.Parent = StarterPlayerScripts
print("🚀 Umbre inutile oprite: " .. shadowsOff)

ChangeHistoryService:SetWaypoint("Surprize DIVA")
print("🎀 Gata! Scene puse: " .. #SCENE .. ", decoruri: " .. decorCount .. ". Apasă F5 ca să testezi, apoi Ctrl+S.")
