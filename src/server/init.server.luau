local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Events = ReplicatedStorage:WaitForChild("Events")
local Server = ServerScriptService.Server


local Replicator = require(Server.Replicator)
local Spawner = require(Server.Spawner)




Replicator.Init()


--TODO:Refactor this code
local SpawnRate = 1
local EnemyCap = 20

local i = 0
local AliveCount = 0


task.spawn(function()
	while task.wait(SpawnRate) do
		if AliveCount >= EnemyCap then continue end
		
		i+=1
		AliveCount += 1
		
		local Platform = Instance.new("Part")
		Platform.Size = Vector3.new(50,1,50)
		Platform.Position = Vector3.new(math.cos((i+5)) * (i+5) * 9,.5, math.sin((i+5)) * (i+5) * 9)
		Platform.Anchored = true
		Platform.Parent = workspace
		--local RelSpawnPos = Vector3.new( (math.random()-.5)*20,100, (math.random()-.5)*20)
		local RelSpawnPos = Vector3.new(0,100,0)
		
		local Enemy = Spawner.Spawn(Platform.Position + RelSpawnPos)
		
		local enemyHumanoid = Enemy:FindFirstChild("Humanoid")
		local enemyHrp = Enemy:FindFirstChild("HumanoidRootPart")

		local function ChasePlayer(targetPlayer)
			if Enemy:GetAttribute("IsAwake") or not enemyHumanoid or enemyHumanoid.Health <= 0 then return end
			Enemy:SetAttribute("IsAwake", true)

			task.spawn(function()
				while true do
					task.wait(0.2)

					if not enemyHumanoid or enemyHumanoid.Health <= 0 then break end

					local char = targetPlayer.Character
					local targetHrp = char and char:FindFirstChild("HumanoidRootPart")
					if not targetHrp then break end

					local offset = targetHrp.Position - Platform.Position
					local isOffX = math.abs(offset.X) > 25
					local isOffZ = math.abs(offset.Z) > 25
					local isOffY = offset.Y < -3 or offset.Y > 20

					if isOffX or isOffZ or isOffY then
						break
					end

					enemyHumanoid:MoveTo(targetHrp.Position)

					if (enemyHrp.Position - targetHrp.Position).Magnitude <= 3 then
						print("proizofla ataka")
					end
				end

				if enemyHumanoid and enemyHumanoid.Health > 0 then
					Enemy:SetAttribute("IsAwake", false)
					enemyHumanoid:MoveTo(Platform.Position + Vector3.new(0,3,0))
				end
			end)
		end

		Platform.Touched:Connect(function(hit)
			local player = Players:GetPlayerFromCharacter(hit.Parent)
			if player then
				ChasePlayer(player)
			end
		end)
	end
end)

local Regulators = workspace:WaitForChild("Regulators")


local function SetupRegulator(buttonName, actionFunc)
	local button = Regulators:WaitForChild(buttonName)
	local clickDetector = button:WaitForChild("ClickDetector")

	local originalColor = button.Color
	local isOnCooldown = false
	local cooldownDuration = .1

	clickDetector.MouseClick:Connect(function()
		if isOnCooldown then return end
		isOnCooldown = true

		button.Color = Color3.fromRGB(255, 0, 0)

		actionFunc()

		task.wait(cooldownDuration)

		button.Color = originalColor
		isOnCooldown = false
	end)
end

SetupRegulator("CapPlus", function()
	EnemyCap += 5
end)

SetupRegulator("CapMinus", function()
	EnemyCap = math.max(1, EnemyCap - 5)
end)

SetupRegulator("RatePlus", function()
	SpawnRate += 0.2
end)

SetupRegulator("RateMinus", function()
	SpawnRate = math.max(0.2, SpawnRate - 0.2) 
end)

SetupRegulator("KillAll", function()
	local killedCount = 0
	local NonReplicatingContainer = workspace:FindFirstChild("NonReplicatingContainer")
	for _, object in ipairs(NonReplicatingContainer:GetChildren()) do
		local humanoid = object:FindFirstChild("Humanoid")
		if humanoid then
			humanoid.Health = 0 
			killedCount += 1
		end
	end
	AliveCount = 0
	print("Killed all, total:", killedCount)
end)


Events.PrintUID.OnServerEvent:Connect(function(plr,UID)
	print("UID: ", tostring(UID))
end)