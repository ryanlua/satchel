--!strict

const RunService = game:GetService("RunService")

const TopbarPlus = require("@Packages/topbarplus")

const function getTopbarIcon(): TopbarPlus.Icon
	assert(RunService:IsClient(), "getTopbarIcon can only be called on the client")

	return TopbarPlus.getIcon("SatchelInventory") :: TopbarPlus.Icon
end

return getTopbarIcon
