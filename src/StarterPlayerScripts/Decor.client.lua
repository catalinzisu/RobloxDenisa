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
