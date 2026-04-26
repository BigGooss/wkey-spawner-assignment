local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local EnemyVisuals = require(script["EnemyVisuals"])
local Events = ReplicatedStorage:WaitForChild("Events")

EnemyVisuals.Init()




--TODO:Refactor the next code:
local function SetupClickableBoundingBox(enemyModel)
	local enemyHrp = enemyModel:FindFirstChild("HumanoidRootPart")

	if not enemyHrp then 
		warn("No HumanoidRootPart")
		return 
	end


	local BoundingBox = Instance.new("Part")
	BoundingBox.Name = "ClickableHitbox"

	local modelSize = enemyModel:GetExtentsSize()
	BoundingBox.Size = modelSize + Vector3.new(0.5, 0.5, 0.5)

	BoundingBox.Transparency = 1
	BoundingBox.Color = Color3.fromRGB(0, 255, 0)
	BoundingBox.CanCollide = false
	BoundingBox.Massless = true
	BoundingBox.CanTouch = false
	
	BoundingBox.CFrame = enemyHrp.CFrame
	BoundingBox.Parent = enemyModel

	local Weld = Instance.new("WeldConstraint")
	Weld.Part0 = BoundingBox
	Weld.Part1 = enemyHrp
	Weld.Parent = BoundingBox

	local ClickDetector = Instance.new("ClickDetector")
	ClickDetector.Parent = BoundingBox

	ClickDetector.MouseClick:Connect(function(player)
		local uid = enemyModel:GetAttribute("UID")
		print("UID: ", tostring(uid))
		Events.PrintUID:FireServer(uid)
	end)
end

local EnemyContainer = workspace:WaitForChild("EnemyContainer")

EnemyContainer.ChildAdded:Connect(function(model)
	SetupClickableBoundingBox(model)
end)
