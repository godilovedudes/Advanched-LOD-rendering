local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local SWAP_RADIUS = 100
local SWAP_RADIUS_SQR = SWAP_RADIUS * SWAP_RADIUS
local HOUSE_MAP = {
	House_1_LowRes = "House_1_HighRes",
	House_2_LowRes = "House_2_HighRes",
	House_3_LowRes = "House_3_HighRes"
}
-- ^ house mapping make sure they are named accordingly to your models
local HighResCache = {}

for lowName, highName in pairs(HOUSE_MAP) do
	local highTemplate = ReplicatedStorage:WaitForChild(highName)
	highTemplate.Parent = ServerStorage
	HighResCache[lowName] = highTemplate
end
local ActiveHighRes = {}
local function getPlayerPositions()
	local positions = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local char = player.Character
		if char then
			positions[#positions + 1] = char:GetPivot().Position
		end
	end
	return positions
end
local function isPlayerNearby(pos, playerPositions)
	for i = 1, #playerPositions do
		local diff = pos - playerPositions[i]
		if diff:Dot(diff) <= SWAP_RADIUS_SQR then
			return true
		end
	end
	return false
end
local function swapToHighRes(lowres)
	local highTemplate = HighResCache[lowres.Name]
	if not highTemplate then return end

	local highInstance = highTemplate:Clone()
	highInstance:PivotTo(lowres.CFrame)
	highInstance.Parent = lowres.Parent

	ActiveHighRes[lowres] = highInstance
	lowres:Destroy()
end
local function swapToLowRes(lowresName, highres)
	local lowTemplate = ReplicatedStorage:FindFirstChild(lowresName)
	if not lowTemplate then return end

	local lowInstance = lowTemplate:Clone()
	lowInstance.CFrame = highres:GetPivot()
	lowInstance.Parent = highres.Parent
	highres.Parent = ServerStorage
	ActiveHighRes[lowInstance] = nil
end
local function updateHouses()
	local playerPositions = getPlayerPositions()
	local renderingFolder = Workspace:WaitForChild("Rendering")

	for _, obj in ipairs(renderingFolder:GetChildren()) do
		if HOUSE_MAP[obj.Name] and obj:IsA("MeshPart") then
			if isPlayerNearby(obj.Position, playerPositions) then
				swapToHighRes(obj)
			end

		elseif obj:IsA("Model") then
			for lowName, highName in pairs(HOUSE_MAP) do
				if obj.Name == highName then
					local nearby = isPlayerNearby(obj:GetPivot().Position, playerPositions)
					if not nearby then
						swapToLowRes(lowName, obj)
					end
					break
				end
			end
		end
	end
end
while true do
	updateHouses()
	task.wait(2) -- dont put this higher than 2 and lower than 1
end
