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
