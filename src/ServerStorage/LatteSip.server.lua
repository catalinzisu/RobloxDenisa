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
