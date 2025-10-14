local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteEvent = Instance.new("RemoteEvent")
RemoteEvent.Name = "RemoteEvent"
RemoteEvent.Parent = ReplicatedStorage

local RemoteFunction = Instance.new("RemoteFunction")
RemoteFunction.Name = "RemoteFunction"
RemoteFunction.Parent = ReplicatedStorage

local ModuleLoader = require(ReplicatedStorage.Shared.ModuleLoader)

ModuleLoader.server_events.init()
ModuleLoader.WeaponsMarketService_Server.init()
ModuleLoader.games.init()
ModuleLoader.Gun.init()

local function onCharacterAdded(char)
    char:WaitForChild("HumanoidRootPart").Anchored = true
    char.HumanoidRootPart.CFrame = game:GetService("Workspace").Pre_Spawn.PrimaryPart.CFrame
    
    local player = Players:GetPlayerFromCharacter(char)
    player.CameraMode = Enum.CameraMode.Classic
    player.IsLoaded.Value = false

    ModuleLoader.Gun_m6dManager.run(player)    

    for _, weaponData in pairs(ModuleLoader.WeaponsMarketService_Server:GetWeaponsAccount(player)) do
        if weaponData.equipped then
            local newGun = ModuleLoader.Gun.new(player.Character, ModuleLoader.Gun.gunPresets[weaponData.name .. "_Preset"])
            newGun.tool.Parent = player.Backpack
        else
            ModuleLoader.utilities.createInstance("StringValue", {Name = weaponData.name, Parent = player.unequippedWeapons})
        end
    end
    RemoteEvent:FireClient(player, "readyToInitButtons")
end

local function onPlayerAdded(player)
    -- Lock player's camera in first person:

    -- utilities.createInstance("Folder", {Name = "equippedWeapons", Parent = player})
    ModuleLoader.utilities.createInstance("Folder", {Name = "unequippedWeapons", Parent = player})
    ModuleLoader.utilities.createInstance("BoolValue", {Name = "IsLoaded", Value = false, Parent = player})

    ModuleLoader.DataManager:LoadData(player)
    ModuleLoader.WeaponsMarketService_Server:InitiateAccounts(player)

    if player.Character then
        onCharacterAdded(player.Character)
    end
    player.CharacterAdded:Connect(onCharacterAdded)
end

local function onPlayerRemove(player)
    ModuleLoader.DataManager:SaveData(player)
end

for _, player in pairs(Players:GetPlayers()) do
    onPlayerAdded(player)
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemove)
game:BindToClose(function()
    for _, player in pairs(Players:GetPlayers()) do
        onPlayerRemove(player)
    end
end)

-- while true do
--     ModuleLoader.games.run()
-- end