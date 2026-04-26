local EnemyVisuals = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")


local EnemyTemplate = ReplicatedStorage:WaitForChild("EnemyTemplate")
local Events = ReplicatedStorage:WaitForChild("Events")
local EnemyContainer = Instance.new("Folder")
EnemyContainer.Name = "EnemyContainer"
EnemyContainer.Parent = workspace

local BufferUtils = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BufferUtils"))

local VisualisedEnemies = {}

function EnemyVisuals.CreateEnemy(UID,EnData)
	--Tomparally it will be humanoid
	--TODO:Chage to humanoidless character
	--TODO:Add color, speed, etc sync
	
	if VisualisedEnemies[UID] then
		if VisualisedEnemies[UID].Model and VisualisedEnemies[UID].Model.Parent then
			warn("Removal of enemy wasnt succesful, phantom data in client array")
		end
		warn("Tried to spawn enemy locally that exists, aborting\n",UID)
		return
	end
	
	local Enemy = {}
	
	local Model = EnemyTemplate:Clone()
	Model:PivotTo(CFrame.new(EnData.Position))
	Model.Parent = EnemyContainer
	Model:SetAttribute("UID",UID)
	
	Enemy.Model = Model
	Enemy.LastPos = EnData.Position
	for i,v in pairs(Model:GetDescendants()) do
		if v:IsA("BasePart") then
			v.Color = EnData.Color
		end
	end
	
	
	VisualisedEnemies[UID] = Enemy
end

function EnemyVisuals.ReconcileEnemy(UID,EnData)
	local Enemy = VisualisedEnemies[UID]
	if not Enemy then warn("Enemy to reconcile does not exist locally!") return end
	
	--TODO:Lerp
	--Enemy.Model:PivotTo(CFrame.new(EnData.Position))
	local Humanoid = Enemy.Model:FindFirstChildOfClass("Humanoid")
	if Humanoid then
		Humanoid:MoveTo(EnData.Position)
		Humanoid.Health = EnData.Health
		if EnData.Health <= 0 then
			Enemy.Model:Destroy()
			VisualisedEnemies[UID] = nil
		end
	end
	--TODO:Reconcile Other stats, not just cframe
end

function EnemyVisuals.DestroyEnemy(UID)
	local Enemy = VisualisedEnemies[UID]
	if not Enemy then warn("Enemy to destroy does not exist locally!") return end
	
	Enemy.Model:Destroy()
	VisualisedEnemies[UID] = nil
end


function EnemyVisuals.Update(PackedData)
	if not PackedData then return end
	
	local UnpackedData = BufferUtils.UnpackUpdates(PackedData)
	
	for UID,EnData in pairs(UnpackedData) do
		if VisualisedEnemies[UID] then
			EnemyVisuals.ReconcileEnemy(UID,EnData)
		else
			warn("Enemy does not exist locally yet")
		end
	end
end

function EnemyVisuals.Init()
	Events.ReplicationEvent.OnClientEvent:Connect(EnemyVisuals.Update)
	Events.SpawnEnemy.OnClientEvent:Connect(EnemyVisuals.CreateEnemy)
	Events.DestroyEnemy.OnClientEvent:Connect(EnemyVisuals.DestroyEnemy)
end


return EnemyVisuals
