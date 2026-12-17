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
