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
