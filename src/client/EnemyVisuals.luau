local EnemyVisuals = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")


local EnemyTemplate = ReplicatedStorage:WaitForChild("EnemyTemplate")
local Events = ReplicatedStorage:WaitForChild("Events")

local EnemyContainer = Instance.new("Folder")
EnemyContainer.Parent = workspace

local VisualisedEnemies = {}

function EnemyVisuals.CreateEnemy(UID,EnCF)
	--Tomparally it will be humanoid
	--TODO:Chage to humanoidless character
	--TODO:Add color, speed, etc sync
	
	if VisualisedEnemies[UID] then
		if VisualisedEnemies[UID].Model and VisualisedEnemies.Model.Parent then
			warn("Removal of enemy wasnt succesful, phantom data in client array")
		end
		warn("Tried to spawn enemy locally that exists, aborting\n",UID)
		return
	end
	
	local Enemy = {}
	
	local Model = EnemyTemplate:Clone()
	Model:PivotTo(EnCF)
	Model.Parent = EnemyContainer
	
	Enemy.Model = Model
	Enemy.LastPos = EnCF.Position
	
	
	VisualisedEnemies[UID] = Enemy
end

function EnemyVisuals.ReconcileEnemy(UID,EnData)
	local Enemy = VisualisedEnemies[UID]
	if not Enemy then warn("Enemy to reconcile does not exist locally...") return end
	
	--TODO:Lerp
	Enemy.Model:PivotTo(EnData.CFrame)
	--TODO:Reconcile Other stats, not just cframe
end


function EnemyVisuals.Update(PackedData)
	for UID,EnData in pairs(PackedData) do
		if VisualisedEnemies[UID] then
			EnemyVisuals.ReconcileEnemy(UID,EnData)
		else
			EnemyVisuals.CreateEnemy(UID,EnData.CFrame)
		end
	end
end

function EnemyVisuals.Init()
	Events.ReplicationEvent.OnClientEvent:Connect(EnemyVisuals.Update)
end


return EnemyVisuals
