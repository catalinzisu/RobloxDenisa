# 🎀 Happy Birthday DIVA — joc Roblox (cadou)

Un obby scurt, **roz peste tot**, inspirat de *Keyboard Escape*: alergi pe o tastatură uriașă de dulciuri, fiecare tastă se apasă și face un *click* plăcut. Pe traseu sunt gogoșele roz care se strivesc moale când calci pe ele. La final te așteaptă camera surpriză cu animația **HAPPY… BIRTHDAY… DIVAAAAA**, confetti, muzică și un colț de cafea cu un **5 to go** de unde îți iei un latte și te așezi la măsuță.

**Termen:** azi, 22:00
**Regula de aur:** mai bine 5 taste frumoase decât 50 urâte. Finalul contează cel mai mult.

---

## ⚡ Construiește harta automat

1. Roblox Studio → New → **Baseplate**
2. **Window → Script ▸ → Command Bar** (în Studio-ul nou nu mai e în View)
3. Deschide [`build/Builder.lua`](build/Builder.lua), copiază tot, lipește în Command Bar, Enter
4. Apasă **F5** ca să testezi

Constructorul face tot traseul (snack-uri 3D cu sunete, gogoșele care rămân turtite cât stai pe ele), o sală uriașă roz de petrecere (baloane care plutesc, ghirlande, brioșe, cadouri și lumânări uriașe), căsuța surpriză cu acoperiș de țiglă, ferestre și covor cu leopard, cadouri care se deschid, jeleuri pe care sari, colțul 5 to go, tool-ul Latte, muzica și un soare cald, și pune scripturile la locul lor. Șterge `Baseplate`-ul gri. ID-urile de poze și sunete se pun în secțiunea `CONFIG` de sus; apoi îl rulezi din nou (reface totul, Ctrl+Z anulează).

**Snack-uri realiste (opțional, o singură dată):** Home → **Import** → alege [`assets/DivaSnacks.glb`](assets/DivaSnacks.glb) → Import. Mută modelul `DivaSnacks` apărut în Workspace în **ServerStorage**, apoi rulează din nou constructorul. Așa pernițele Viva, chips-ul pulpă, Kinder Bueno White, biscuiții Nutella și gogoșelele devin modele 3D cu texturi (vezi [`assets/snacks_preview.png`](assets/snacks_preview.png)). Fără ele, constructorul face snack-urile din piese simple. Modelele se generează cu `python tools/make_snacks.py --preview`.

**Pentru cine modifică codul:** scripturile de joc sunt în `src/`, constructorul în `tools/Builder.template.lua`. După orice schimbare: `python tools/make_builder.py` (regenerează `build/Builder.lua`) și `selene src build`.

---

## 🗺️ Cum arată jocul

```
[SPAWN roz]
   ↓
[ZONA 1] Tastatura de snacks   → taste cu Viva Cocos, Viva Vanilie, Viva Chips copănel,
   ↓                              Kinder Bueno White, Nutella Biscuits (sună la apăsare)
[ZONA 2] Drumul de gogoșele    → gogoși roz Lidl pe care sari, se strivesc și fac "pof"
   ↓
[ZONA 3] Tastatura finală      → taste mai mici, sărituri puțin mai grele, "lavă" de glazură roz
   ↓
[CAMERA SURPRIZĂ] 🎂           → animație HAPPY… BIRTHDAY… DIVAAAAA + confetti + muzică
   └── Colțul de cafea ☕       → tejghea 5 to go (îți dă un latte), măsuță + scăunel
```

---

## 🎨 Paleta de culori (folosește DOAR astea)

| Nume | RGB | Unde |
|---|---|---|
| Roz bombon | `255, 105, 180` | taste, pereți, accente |
| Roz pastel | `255, 192, 218` | podele, fundaluri |
| Roz gogoașă | `255, 145, 175` | gogoșele |
| Lila | `200, 150, 255` | detalii, litera DIVA |
| Alb cremă | `255, 245, 250` | taste alternative, text |
| Auriu | `255, 215, 120` | checkpoint-uri, tort |

---

## ✅ TASK-URI

### Faza 0 — Pregătire (acum → 13:00)

- [ ] Instalează / deschide **Roblox Studio** → New → **Baseplate**
- [ ] **Urcă ACUM toate pozele** (Creator Hub → Creations → Development Items → Decals). Moderarea poate dura de la câteva minute la câteva ore.
  - [ ] Viva Cocos
  - [ ] Viva Vanilie (caută o poză cu punga, n-ai trimis-o)
  - [ ] Viva Chips Chicken Style (copănel)
  - [ ] Kinder Bueno White
  - [ ] Nutella Biscuits
  - [ ] Gogoșele roz Lidl
  - [ ] Logo 5 to go (pentru tejghea)
  - [ ] (opțional) o poză cu ea/el pentru camera finală
- [ ] Notează ID-ul fiecărei imagini într-un fișier (îți trebuie la Decal → Texture)
- [ ] ⚠️ **Plan B pentru poze:** pozele cu logo-uri de brand pot fi respinse. Dacă se întâmplă, faci tasta roz cu un **SurfaceGui + TextLabel** pe care scrie „VIVA COCOS 🥥”. Arată tot drăguț și nu trece prin moderarea de imagini.
- [ ] Caută în **Creator Store → Audio** și salvează ID-urile:
  - [ ] Click de tastatură: caută `keyboard click`, `mechanical keyboard`, `key press`, `thock`
  - [ ] Gogoașă: caută `squish`, `pop`, `boing`, `jelly`
  - [ ] Fanfară final: caută `tada`, `celebration`, `party horn`
  - [ ] Sorbitură cafea: caută `sip`, `drink`
  - [ ] Muzică (vezi secțiunea 🎵 mai jos)

### Faza 1 — Atmosfera roz (13:00 → 13:45)

- [ ] **Lighting** (în Explorer):
  - [ ] `Ambient` = `255, 200, 225`
  - [ ] `OutdoorAmbient` = `255, 190, 220`
  - [ ] `ClockTime` = `14`
- [ ] Adaugă în Lighting **Atmosphere**: `Color` = `255, 182, 213`, `Decay` = `255, 140, 190`, `Density` = `0.3`
- [ ] Adaugă în Lighting **ColorCorrectionEffect**: `TintColor` = `255, 235, 245`, `Saturation` = `0.15`
- [ ] Adaugă în Lighting **BloomEffect**: `Intensity` = `0.6`, `Size` = `30` (dă strălucire)
- [ ] Skybox roz: Toolbox → caută `pink sky` / `cotton candy sky` → pune-l în Lighting
- [ ] Șterge Baseplate-ul gri sau colorează-l Roz pastel
- [ ] Pune nori roz / baloane / acadele din Toolbox pe margini (doar decor, fără scripturi în ele!)

> ⚠️ Când iei modele din Toolbox, uită-te în ele după `Script`-uri ciudate și șterge-le. Unele modele gratuite au viruși.

### Faza 2 — Tastatura de snacks (13:45 → 16:00) ⭐ partea principală

- [ ] Fă o tastă model: **Part**, `Size` = `8, 2, 8`, `Anchored` = ✅, culoare Roz bombon, `Material` = SmoothPlastic
- [ ] Rotunjește-o vizual: pune deasupra o tastă puțin mai mică (`7, 0.5, 7`) alb cremă, sudată (WeldConstraint) sau grupată. Varianta simplă: o singură Part, merge și așa.
- [ ] Pune în tastă un **Sound** cu click-ul de tastatură (`Volume` = `0.6`)
- [ ] Pune pe fața de sus (`Face` = Top) un **Decal** cu poza snack-ului
- [ ] Adaugă tag-ul **`PressKey`** pe tastă (View → Tag Editor sau Properties → Tags)
- [ ] Duplică (Ctrl+D) și fă **un drum de ~20–30 de taste** cu goluri între ele, alternând snack-urile:
  - Viva Cocos → Viva Vanilie → Viva Chips → Kinder Bueno White → Nutella Biscuits → repeat
- [ ] Pune **Script-ul 1 (Taste & Gogoșele)** din Anexă în `ServerScriptService`
- [ ] ▶️ Testează (F5): calci pe tastă → coboară, face click, revine

### Faza 3 — Drumul de gogoșele (16:00 → 17:00)

- [ ] Gogoașa model: **Part** cu `Shape` = Ball, `Size` = `6, 4, 6` (turtită), culoare Roz gogoașă, `Material` = **Sand** (arată ca zahărul de pe ea)
- [ ] Variante de culoare ca în poză: roz, roz închis, portocaliu-auriu
- [ ] Pune în ea un **Sound** „squish/pop” (`Volume` = `0.7`)
- [ ] Adaugă tag-ul **`Squishy`**
- [ ] Fă un drum de ~10–15 gogoși, la distanțe la care se sare ușor
- [ ] (Același Script 1 se ocupă și de ele, nu trebuie altul)
- [ ] ▶️ Testează: sari pe gogoașă → se strivește, sună, revine elastic

### Faza 4 — Checkpoint-uri și „lava” (17:00 → 17:30)

- [ ] Creează un **Folder** în Workspace numit `Checkpoints`
- [ ] În el, Part-uri aurii plate (`8, 1, 8`) numite **`1`**, **`2`**, **`3`**… (exact cifre), puse la începutul fiecărei zone
- [ ] Sub traseu pune Part-uri mari de „glazură roz” (Roz bombon, `Material` = Neon sau Glass) cu tag-ul **`Kill`**
- [ ] Pune **Script-ul 2 (Checkpoint-uri)** în `ServerScriptService`
- [ ] ▶️ Testează: cazi → reapari la ultimul checkpoint

### Faza 5 — Camera surpriză + animația DIVA (17:30 → 19:00) ⭐

- [ ] Construiește o cameră roz mare: podea roz pastel, pereți roz bombon, baloane, ghirlande (Toolbox: `balloons`, `party decorations`, `birthday cake`)
- [ ] Un **tort** în mijloc (Toolbox sau din cilindri: roz + alb + lumânări)
- [ ] (opțional) poza ei pe perete, într-o ramă
- [ ] La intrare: o **Part** plată numită exact **`FinishPad`** în Workspace (`Transparency` = 0.5, roz neon)
- [ ] Confetti: în tavan pune 2–3 Part-uri invizibile cu **ParticleEmitter**:
  - `Color` = gradient roz → lila → alb
  - `Rate` = `40`, `Lifetime` = `4`, `Speed` = `5`, `SpreadAngle` = `30, 30`
  - `Size` = `0.3`, `Acceleration` = `0, -5, 0`, `Rotation` = `0, 360`, `RotSpeed` = `100, 200`
  - Texture: caută în Toolbox `confetti particle`
- [ ] Pune un **Sound** numit `Fanfare` în `FinishPad` (sunetul tada)
- [ ] Pune **Script-ul 3 (Animație DIVA)** ca **LocalScript** în `StarterPlayer → StarterPlayerScripts`
- [ ] ▶️ Testează: intri în cameră → pe ecran apare HAPPY… BIRTHDAY… DIVAAAAA, cu fanfară

### Faza 6 — Colțul de cafea 5 to go ☕ (19:00 → 19:45)

- [ ] **Tejgheaua 5 to go**: un bloc lung alb + negru (culorile lor), cu un Decal sau SurfaceGui cu logo-ul / textul „5 to go”
- [ ] Un espressor pe tejghea (Toolbox: `coffee machine`)
- [ ] În tejghea pune un **ProximityPrompt**: `ActionText` = `Ia un latte ☕`, `ObjectText` = `5 to go`, `HoldDuration` = `0.5`
- [ ] **Tool-ul Latte**: în `ServerStorage` creează un **Tool** numit exact `Latte`
  - [ ] În el, o Part numită exact **`Handle`** (cilindru mic alb, `Size` = `0.8, 1.2, 0.8`, sau un model de pahar de cafea din Toolbox)
  - [ ] Pune în Handle un **Sound** numit `Sip`
- [ ] Pune **Script-ul 4 (Cafea)** ca **Script** direct în ProximityPrompt
- [ ] Pune **Script-ul 5 (Sorbitură)** ca **Script** direct în Tool-ul `Latte`
- [ ] **Măsuța**: blat rotund (cilindru) alb cremă + picior subțire, florală roz pe ea
- [ ] **Scăunelul**: din Toolbox caută `cute chair` / `cafe chair`, sau fă unul și pune un obiect **Seat** ca șezut (pe Seat te poți așeza singur, fără script)
- [ ] ▶️ Testează: mergi la tejghea → E → primești latte → click = sorbitură → te așezi pe scaun

### Faza 7 — Muzică 🎵 (19:45 → 20:00)

- [ ] **Zara Larsson:** NU urca melodia ta. Roblox o respinge (copyright) și poți primi avertisment pe cont.
  - [ ] Caută în **Creator Store → Audio** numele ei. Dacă apare oficial, publicat de un cont verificat, îl poți folosi.
  - [ ] Dacă nu apare, caută `pop`, `happy pop`, `dance pop`, `upbeat` și alege ceva vesel din biblioteca licențiată (au sute de piese).
- [x] Constructorul pune deja muzica: **Happy Birthday Soulful Dance Pop (Female)**, `120317635822527` (licențiată, din Creator Store). Zara Larsson nu există în Creator Store.
  - Alte piese verificate, de pus în `CONFIG → SOUNDS.Music`: `95445572059453` (Happy Birthday Dance-Pop Playtime), `126436011786439` (Happy Birthday to You, Dance Pop), `9043574701` (Pop Happy Birthday, APM), `140175169828824` (Kawaii Future Pop), `132764607139692` (Sunshine State of Mind)
- [ ] Pune Sound-ul în `SoundService` sau `Workspace`, cu `Looped` = ✅, `Playing` = ✅, `Volume` = `0.3`
- [ ] (opțional) Altă piesă doar în camera surpriză: Sound în FinishPad, pornită din Script 3

### Faza 8 — Testare și publicare (20:00 → 21:30)

- [ ] Parcurge tot traseul de 2–3 ori, de la zero. Fiecare săritură trebuie să fie **ușoară**: e cadou, nu probă de sport.
- [ ] Verifică să nu existe taste/gogoși la care e imposibil să ajungi
- [ ] File → **Publish to Roblox** → nume: `Happy Birthday DIVA 🎀`
- [ ] Pe Creator Hub: setează jocul **Private** sau doar pentru prieteni, apoi verifică că o poate deschide ea
- [ ] Testează de pe telefon (dacă ea joacă de pe telefon: butoanele, textul animației să se vadă bine)
- [ ] Fă un thumbnail roz (screenshot din camera surpriză)

### Faza 9 — Buffer (21:30 → 22:00)
- [ ] Respiră. Repari ce s-a stricat. Îi trimiți link-ul. 🎂

---

## 🎁 Extra (DOAR dacă ai timp, după ce tot ce e mai sus merge)

- [ ] **+Viteză pe tastă**, ca în Keyboard Escape: fiecare tastă apăsată îi crește puțin `WalkSpeed`
- [ ] Un NPC care zice „La mulți ani!” când te apropii (ProximityPrompt + Dialog)
- [ ] O **insignă (Badge)** „Ai terminat traseul DIVEI”
- [ ] Taste care cântă note diferite (schimbi `PlaybackSpeed` per tastă: 1.0, 1.12, 1.26, 1.33, 1.5…)

---

## 📦 ANEXĂ — Scripturi gata de lipit

> ⚠️ Asta e varianta inițială. Codul la zi (gogoșele care rămân turtite, firimituri, confetti la checkpoint, cadouri, jeleuri, baloane) e în [`src/`](src/), iar constructorul îl pune singur în joc.

### Script 1 — Taste & Gogoșele
📍 **Script** în `ServerScriptService` · funcționează pe tot ce are tag-ul `PressKey`, `Squishy` sau `Kill`

```lua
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
```

### Script 2 — Checkpoint-uri
📍 **Script** în `ServerScriptService` · are nevoie de folderul `Workspace/Checkpoints` cu Part-uri numite `1`, `2`, `3`…

```lua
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
```

### Script 3 — Animația HAPPY… BIRTHDAY… DIVAAAAA
📍 **LocalScript** în `StarterPlayer → StarterPlayerScripts` · are nevoie de Part-ul `Workspace/FinishPad`

```lua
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
```

### Script 4 — Tejgheaua 5 to go (dă un Latte)
📍 **Script** direct în **ProximityPrompt**-ul de pe tejghea · are nevoie de Tool-ul `ServerStorage/Latte`

```lua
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
```

### Script 5 — Sorbitura de latte
📍 **Script** direct în **Tool-ul `Latte`** (din ServerStorage)

```lua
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
```

---

## 🧯 Dacă ceva nu merge

| Problema | Cauza cea mai probabilă |
|---|---|
| Tastele nu se mișcă | Lipsește tag-ul `PressKey` sau Script 1 nu e în ServerScriptService |
| Nu se aude nimic | Sound-ul nu e **în** tastă/gogoașă, sau ID-ul audio e privat sau respins |
| Animația nu apare | Part-ul nu se numește exact `FinishPad`, sau Script 3 nu e **LocalScript** |
| Nu primesc latte | Tool-ul nu se numește exact `Latte`, nu e în ServerStorage, sau Part-ul nu se numește `Handle` |
| Reapar la start | Checkpoint-urile nu se numesc `1`, `2`, `3`… sau nu sunt în folderul `Checkpoints` |
| Pozele sunt gri / lipsesc | Încă sunt în moderare sau au fost respinse → Plan B cu SurfaceGui + text |

**Unde vezi erorile:** View → **Output**. Când ceri ajutor de la AI, copiază eroarea roșie de acolo.
