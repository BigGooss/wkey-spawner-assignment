local Spawner = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local HTTPS = game:GetService("HttpService")
local Players = game:GetService("Players")


local Replicator = require(ServerScriptService.Server.Replicator)

local Events = ReplicatedStorage:WaitForChild("Events")
local EnemyTemplate = ReplicatedStorage:WaitForChild("EnemyTemplate")

local Enemycontainer = Instance.new("Camera")
Enemycontainer.Name = "NonReplicatingContainer"
Enemycontainer.Parent = workspace

local LastEnemyId = 0


function Spawner.Spawn(Position)
	local Enemy = EnemyTemplate:Clone()
	Enemy:PivotTo(CFrame.new(Position))

	local PickedColor = Color3.new(math.random(),math.random(),math.random())
	for i,v in pairs(Enemy:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Color = PickedColor
		end
	end
	
	LastEnemyId += 1--will be wrapped into int16, if total enemy count exceed 65k, it will cause overflow
	local UID = LastEnemyId
	Enemy:SetAttribute("UID",UID)--Information purposes, wont be used in code
	
	
	Enemy.Parent = Enemycontainer
	Enemy.PrimaryPart:SetNetworkOwner(nil)

	local DataToClient = {}
	DataToClient.Position = Enemy:GetPivot().Position
	DataToClient.Health = Enemy:FindFirstChildOfClass("Humanoid").Health
	DataToClient.Color = PickedColor
	
	Events.SpawnEnemy:FireAllClients(UID,DataToClient)
	Replicator.Add(Enemy,UID)
	
	
	return Enemy
	--TODO:Add Enemy AI
end



return Spawner
