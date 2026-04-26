local Replicator = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Events = ReplicatedStorage:WaitForChild("Events")
local ReplicationEvent = Events:WaitForChild("ReplicationEvent")

--Consts
local UpdateFreq = .2 --in seconds

--Vars
local TimeSinceUpdate = 0
local ArrayToReplicate = {}

function Replicator.Add(Enemy,UID)
	ArrayToReplicate[UID] = {
		Humanoid = Enemy:FindFirstChildOfClass("Humanoid",true),
		Model = Enemy,
	}

	ArrayToReplicate[UID].SpecialColors = {}
	for _,Part in pairs(Enemy:GetChildren()) do--Not valid if parts share same names, excepting default R6
		if Part:IsA("BasePart") then
			ArrayToReplicate[UID].SpecialColors[Part.Name] = Part.Color
		end
	end
	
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
		
		
		
		ModelData.CFrame = Enemy.Model:GetPivot()
		if Enemy.Humanoid and Enemy.Humanoid.Health > 0 and Enemy.Humanoid.Parent then
			ModelData.Health = Enemy.Humanoid.Health
			ModelData.MaxHealth = Enemy.Humanoid.MaxHealth
			ModelData.Speed = Enemy.Humanoid.WalkSpeed
			ModelData.SpecialColors = Enemy.SpecialColors
		else
			warn("No humanoid, aborting update for ",UID)
			ModelData = nil
			continue
		end
		
		ToSend[UID] = ModelData
	end
	
	ReplicationEvent:FireAllClients(ToSend)
	
	--Limited by data size | TODO:Test limits
	--Split? Local structure need to confirm removal of character
	--Decrase data? Still limited, but will do for now
	--Diff? Optimal
	
	--TODO:Build split data sending friendly system
end


function Replicator.Init()
	RunService.Heartbeat:Connect(Replicator.Update)
end


return Replicator
