local Spawner = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local HTTPS = game:GetService("HttpService")
local Players = game:GetService("Players")


local Replicator = require(ServerScriptService.Server.Replicator)

local EnemyTemplate = ReplicatedStorage:WaitForChild("EnemyTemplate")

local Enemycontainer = Instance.new("Camera")
Enemycontainer.Parent = workspace


function Spawner.Spawn(Position)
	local Enemy = EnemyTemplate:Clone()
	
	--TODO:Randomise speed, color, etc etc
	Enemy:PivotTo(CFrame.new(Position))
	
	
	local UID = HTTPS:GenerateGUID(false)
	Enemy:SetAttribute("UID",UID)--Information purposes, wont be used in code
	
	
	Enemy.Parent = Enemycontainer
	Enemy.PrimaryPart:SetNetworkOwner(nil)
	
	
	Replicator.Add(Enemy,UID)
	
	--TODO:Add Enemy AI
end



return Spawner
