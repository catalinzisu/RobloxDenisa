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
