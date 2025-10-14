local Players = game:GetService("Players")

local RemoteEvent = game:GetService("ReplicatedStorage"):WaitForChild("RemoteEvent")

local games = {}

-- function games.sendPlayersInRoundToClients()
--     RemoteEvent:FireAllClients("sendPlayerScoresToClients", {playerScores = playerScores})
-- end

local ModuleLoader

function games.init()
    ModuleLoader = require(game:GetService("ReplicatedStorage").Shared.ModuleLoader)
    
    games.currentRoundPlayers = {}
    games.playerScores = {}
    games.winnerId = nil -- will be the id of the game winner to announce to each client

    games.gamePeriod = "Ongoing"
    games.countdown = ModuleLoader.utilities.createInstance("IntValue", {Name = "Countdown", Value = 0})
    games.countdown:GetPropertyChangedSignal("Value"):Connect(function()
        RemoteEvent:FireAllClients("CountdownChange", {gamePeriod = games.gamePeriod, Value = games.countdown.Value, playerScores = games.playerScores, winnerId = games.winnerId})
    end)
end

function games.getGamePeriod()
    return games.gamePeriod
end

function games.spawnCharacter(char)
    -- Spawn at a random spot on the map. If team deathmatch, make sure to spawn on team SpawnLocation:
    local spawnPoints = game.Workspace.SpawnPoints:GetChildren()
    local spawnCFrame = spawnPoints[math.random(1, #spawnPoints)].CFrame

    char.HumanoidRootPart.CFrame = spawnCFrame
    if games.gamePeriod ~= "Ongoing" then
        char.HumanoidRootPart.Anchored = true
    end
end

function games.addPlayerToRound(player)
    if games.currentRoundPlayers[player.UserId] ~= nil then return end

    games.currentRoundPlayers[player.UserId] = player
    games.playerScores[player.UserId] = 0
    print(player.Name .. " has been added to the games!")

    if games.gamePeriod ~= "Ongoing" then
        player.Character.HumanoidRootPart.Anchored = true
    end
end

local gamemodes = { 
    {
        gamemode_name = "Free For All",
        timer = 120,
        run = function() -- Determines how scoring will work for FFA
            for _, player in pairs(games.currentRoundPlayers) do

                -- for free-for-all, we track kills and add that to playerScores:
                local killsTrackerConnect
                killsTrackerConnect = ModuleLoader.WeaponsMarketService_Server:GetKillsAccount(player):GetPropertyChangedSignal("Value"):Connect(function()
                    games.playerScores[player.UserId] += 1
                end)

                -- disconnect tracking kills after the round ends:
                local timerTrackerConnect
                timerTrackerConnect = games.countdown:GetPropertyChangedSignal("Value"):Connect(function()
                    if games.countdown.Value == 0 then
                        killsTrackerConnect:Disconnect()
                        timerTrackerConnect:Disconnect()
                    end
                end)
            end
        end
    },

}

function games.run()

    -- Pick gamemode:
    local chosenGamemode = gamemodes[math.random(1, #gamemodes)]


    -- Clear old-round data for the new:
    table.clear(games.currentRoundPlayers)
    table.clear(games.playerScores)

    -- Intermission:
    games.gamePeriod = "Intermission"
    games.countdown.Value = 10
    for i = games.countdown.Value, 0, -1 do
        games.countdown.Value = i
        task.wait(1)
    end


    -- Gather the players:
    for _, player in pairs(game.Players:GetPlayers()) do -- currentRoundPlayers gets added as players join the game and press Play
        games.addPlayerToRound(player)
        if player.IsLoaded.Value then
            games.spawnCharacter(player.Character)
        end
    end


    -- Restart intermission if not enough players:
    if game.PlaceId > 0 then -- not concerned about the # of players in studio testing
        if ModuleLoader.utilities.getLength(games.currentRoundPlayers) < 2 then
            games.gamePeriod = "Not enough players. Restarting intermission.."
            games.countdown.Value = 3
            for i = games.countdown.Value, 0, -1 do
                games.countdown.Value = i
                task.wait(1)
            end
            return
        end
    end


    -- Countdown until match starts:
    games.gamePeriod = "Countdown"
    for i = 5, 0, -1 do
        games.countdown.Value = i
        task.wait(1)
    end


    -- Let the games begin!
    warn("Let the games begin!")
    chosenGamemode.run()
    for _, player in pairs(games.currentRoundPlayers) do
        if not player.IsLoaded then continue end
        player.Character.HumanoidRootPart.Anchored = false
    end
    games.gamePeriod = "Ongoing"


    -- Start a timer to countdown until match ends:
   games.countdown.Value = chosenGamemode.timer
    for i = games.countdown.Value, 0, -1 do
        games.countdown.Value = i
        task.wait(1)
    end

    -- Match ended! Freeze players, count scores, declare winner!
    games.gamePeriod = "Ended"
    for _, plr in pairs(games.currentRoundPlayers) do
        if plr.Character then
            plr.Character.HumanoidRootPart.Anchored = true
        end
    end

    local max = 0 -- starts the comparison with the smallest possible number.
    
    for plrId, score in pairs(games.playerScores) do
        if score > max then
            max = score
            games.winnerId = plrId
        end
    end

    if games.winnerId then
        local winner = Players:GetPlayerByUserId(games.winnerId)
        warn(winner)
        ModuleLoader.WeaponsMarketService_Server:AwardCash(winner, 200)
    end
    
    for i = 5, 0, -1 do
        games.countdown.Value = i
        task.wait(1)
    end
    games.winnerId = nil
end

return games