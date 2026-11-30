--!strict
-- Server bootstrap: require and init server modules here. Logic lives in ModuleScripts.
local Players = game:GetService("Players")

Players.PlayerAdded:Connect(function(player)
	-- DataManager.loadPlayerData(player)
end)

Players.PlayerRemoving:Connect(function(player)
	-- DataManager.savePlayerData(player)
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		-- DataManager.savePlayerData(player)
	end
end)
