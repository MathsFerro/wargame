--!strict
-- Entrada da Caixa de Shields no client: prompt e ícone das caixas, e a vinheta e o som de cada
-- escudo recebido.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionLock = require(script.Parent.Parent.Input.ActionLock)
local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)
local ShieldBoxConfig = require(ReplicatedStorage.Shared.ShieldBoxConfig)
local ShieldBoxServiceClient = require(script.Parent.ShieldBoxServiceClient)
local ShieldBoxView = require(script.Parent.ShieldBoxView)
local ShieldVignette = require(script.Parent.ShieldVignette)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)

local player = Players.LocalPlayer
local vignette = ShieldVignette.new(player:WaitForChild("PlayerGui"))
local views: { [Instance]: ShieldBoxView.ShieldBoxView } = {}
local characterConnections: { RBXScriptConnection } = {}

local effectsFolder = Instance.new("Folder")
effectsFolder.Name = "ShieldBoxEffects"
effectsFolder.Parent = workspace

local function refreshAll()
	for _, view in views do
		view:refresh()
	end
end

local function addBox(model: Instance)
	if model:IsA("Model") and not views[model] then
		views[model] = ShieldBoxView.new(model, effectsFolder, ShieldBoxServiceClient.use)
	end
end

local function removeBox(model: Instance)
	local view = views[model]
	if view then
		views[model] = nil
		view:Destroy()
	end
end

-- O prompt depende do escudo e da vida do próprio personagem
local function watchCharacter(character: Model)
	for _, connection in characterConnections do
		connection:Disconnect()
	end
	table.clear(characterConnections)
	vignette:clear()

	local attribute = HealthConfig.Shield.CharacterAttribute
	table.insert(
		characterConnections,
		character:GetAttributeChangedSignal(attribute):Connect(refreshAll)
	)

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- Pode ter renascido durante a espera
	if player.Character ~= character then
		return
	end

	table.insert(
		characterConnections,
		humanoid.Died:Connect(function()
			vignette:clear()
			refreshAll()
		end)
	)
	refreshAll()
end

player:GetPropertyChangedSignal("Team"):Connect(refreshAll)
ActionLock.onChanged(refreshAll)

CollectionService:GetInstanceAddedSignal(ShieldBoxConfig.Tag):Connect(addBox)
CollectionService:GetInstanceRemovedSignal(ShieldBoxConfig.Tag):Connect(removeBox)
for _, model in CollectionService:GetTagged(ShieldBoxConfig.Tag) do
	addBox(model)
end

ShieldBoxServiceClient.onShieldReceived(function()
	vignette:flash()
	StudioSounds.playPersonal(ShieldBoxConfig.EquipSoundName)
end)

player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	watchCharacter(player.Character)
end
