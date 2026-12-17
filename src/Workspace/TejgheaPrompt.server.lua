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
