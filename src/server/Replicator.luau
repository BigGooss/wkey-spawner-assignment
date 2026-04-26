local Replicator = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Events = ReplicatedStorage:WaitForChild("Events")
local ReplicationEvent = Events:WaitForChild("ReplicationEvent")


local BufferUtils = require(ReplicatedStorage.Shared.BufferUtils)
--Consts
local UpdateFreq = .2 --in seconds

--Vars
local TimeSinceUpdate = 0
local ArrayToReplicate = {}
local LastReplicationData = {}


function Replicator.Add(Enemy,UID)
	ArrayToReplicate[UID] = {
		Humanoid = Enemy:FindFirstChildOfClass("Humanoid"),
		Model = Enemy,
	}
end



function Replicator.Update(Deltatime)
	TimeSinceUpdate += Deltatime
	if TimeSinceUpdate >= UpdateFreq then
		TimeSinceUpdate = 0
	else
		return
	end
	
	local ToSend = {}
	
	for UID,Enemy in pairs(ArrayToReplicate) do
		local ModelData = {}
		
		
		
		ModelData.Position = Enemy.Model:GetPivot().Position
		if Enemy.Humanoid and Enemy.Humanoid.Health > 0 and Enemy.Humanoid.Parent and Enemy.Model.Parent then
			ModelData.Health = Enemy.Humanoid.Health
		else
			warn("No valid enemy, aborting update for ",UID)
			Enemy.Model:Destroy()
			ModelData = nil
			ArrayToReplicate[UID] = nil
			Events.DestroyEnemy:FireAllClients(UID)
			continue
		end
		
		
		ToSend[UID] = ModelData
	end
	
	local BufferToSend = BufferUtils.PackUpdates(ToSend)
	ReplicationEvent:FireAllClients(BufferToSend)
	
	--Limited by data size | TODO:Test limits
	--Split? Local structure need to confirm removal of character
	--Decrase data? Still limited, but will do for now
	--Diff? Optimal
	
	--TODO:Build split data friendly system
end


function Replicator.Init()
	RunService.Heartbeat:Connect(Replicator.Update)
end


return Replicator
