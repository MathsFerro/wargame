--!strict
-- Identifica a Caixa de Terra do time de um jogador. O server decide com o dado dele; o client
-- usa isto para o contorno, o balanço e o ícone.

local DeployableBoxConfig = require(script.Parent.Parent.DeployableBoxConfig)
local DeployableBoxModule = require(script.Parent.DeployableBoxModule)
local DirtBoxConfig = require(script.Parent.Parent.DirtBoxConfig)

local DirtBoxModule = {}

function DirtBoxModule.isTeamBox(player: Player, box: Model): boolean
	local team = player.Team

	return team ~= nil
		and box:HasTag(DirtBoxConfig.Tag)
		and box:GetAttribute(DeployableBoxConfig.TeamAttribute) == team.Name
end

-- A caixa inteira a que a peça pertence, se for uma Caixa de Terra do time do jogador
function DirtBoxModule.findTeamBox(player: Player, part: Instance): Model?
	local box = DeployableBoxModule.find(part)

	return if box and DirtBoxModule.isTeamBox(player, box) then box else nil
end

-- Centro da base, em pé como o corpo: de onde a reação ao golpe encolhe as peças
function DirtBoxModule.findBase(box: Model): CFrame?
	local position = box:GetAttribute(DeployableBoxConfig.PositionAttribute)
	local body = box:FindFirstChild("Body")
	if typeof(position) ~= "Vector3" or not body or not body:IsA("BasePart") then
		return nil
	end

	return CFrame.new(position) * body.CFrame.Rotation
end

return table.freeze(DirtBoxModule)
