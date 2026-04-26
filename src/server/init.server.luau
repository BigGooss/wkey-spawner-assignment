local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")


local Events = ReplicatedStorage:WaitForChild("Events")
local Server = ServerScriptService.Server


local Replicator = require(Server.Replicator)
local Spawner = require(Server.Spawner)




Replicator.Init()


Events.SpawnEnemy.OnServerEvent:Connect(function()
	Spawner.Spawn(Vector3.new(math.random(0,100),100,math.random(0,100)))--Remove after tests, dont remove event itself
end)


