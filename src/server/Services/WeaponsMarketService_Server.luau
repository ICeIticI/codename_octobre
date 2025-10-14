local RemoteEvent = game:GetService("ReplicatedStorage"):WaitForChild("RemoteEvent")

local WeaponsMarketService_Server = {}

local ModuleLoader

function WeaponsMarketService_Server.init()
    ModuleLoader = require(game:GetService("ReplicatedStorage").Shared.ModuleLoader)

    WeaponsMarketService_Server.cashAccounts = {} -- will hold a name for each player or character that holds currency
    WeaponsMarketService_Server.killsAccounts = {} -- stores kills for each shooter in the server
    WeaponsMarketService_Server.gunsAccounts = {} -- Will hold the names of guns the player owns, if they're equipped, attachments they have (when I add them), etc
    
end

function WeaponsMarketService_Server:InitiateAccounts(plr)
    WeaponsMarketService_Server.killsAccounts[plr.UserId] = Instance.new("NumberValue")
    WeaponsMarketService_Server.killsAccounts[plr.UserId]:GetPropertyChangedSignal("Value"):Connect(function()
        RemoteEvent:FireClient(plr, "changeUiDisplay", {UIToChange = "Kills_Display", killsAmount = WeaponsMarketService_Server.killsAccounts[plr.UserId].Value})
    end)

    local previousCashAmount = 0 -- for the new value, used to track how much has been added/removed from the old
    WeaponsMarketService_Server.cashAccounts[plr.UserId] = Instance.new("IntValue")
    WeaponsMarketService_Server.cashAccounts[plr.UserId]:GetPropertyChangedSignal("Value"):Connect(function()
        RemoteEvent:FireClient(plr, "changeUiDisplay", {UIToChange = "Cash_Display", cashAmount = WeaponsMarketService_Server.cashAccounts[plr.UserId].Value, difference = WeaponsMarketService_Server.cashAccounts[plr.UserId].Value - previousCashAmount})
        previousCashAmount = WeaponsMarketService_Server.cashAccounts[plr.UserId].Value
    end)

    WeaponsMarketService_Server.killsAccounts[plr.UserId].Value = ModuleLoader.DataManager:GetData(plr, "Kills").Value or 0
    WeaponsMarketService_Server.cashAccounts[plr.UserId].Value = ModuleLoader.DataManager:GetData(plr, "Cash").Value or 0
    WeaponsMarketService_Server.gunsAccounts[plr.UserId] = ModuleLoader.DataManager:GetData(plr, "OwnedWeapons") or {}

end

function WeaponsMarketService_Server:AwardKill(plr, amount)
    WeaponsMarketService_Server.killsAccounts[plr.UserId].Value += amount
    ModuleLoader.DataManager:SetData(plr, "Kills", {Value = WeaponsMarketService_Server.killsAccounts[plr.UserId].Value})
end

function WeaponsMarketService_Server:AwardCash(plr, amount)
    WeaponsMarketService_Server.cashAccounts[plr.UserId].Value += amount
    ModuleLoader.DataManager:SetData(plr, "Cash", {Value = WeaponsMarketService_Server.cashAccounts[plr.UserId].Value})
end

function WeaponsMarketService_Server:SubtractCash(plr, amount)
    WeaponsMarketService_Server.cashAccounts[plr.UserId].Value -= amount
    ModuleLoader.DataManager:SetData(plr, "Cash", {Value = WeaponsMarketService_Server.cashAccounts[plr.UserId].Value})
end

function WeaponsMarketService_Server:GetKillsAccount(plr)
    return WeaponsMarketService_Server.killsAccounts[plr.UserId]
end

function WeaponsMarketService_Server:GetCashAccount(plr)
    return WeaponsMarketService_Server.cashAccounts[plr.UserId]
end

function WeaponsMarketService_Server:GetWeaponsAccount(plr)
    return WeaponsMarketService_Server.gunsAccounts[plr.UserId]
end

function WeaponsMarketService_Server:GetEquippedWeaponName(plr)
    for _, weapon in pairs(WeaponsMarketService_Server.gunsAccounts[plr.UserId]) do
        if weapon.equipped then
            return weapon.name
        end
    end
    return nil
end

function WeaponsMarketService_Server:AddWeaponToWeaponsAccount(plr, weaponName, equipped)
    if not equipped then
        ModuleLoader.utilities.createInstance("StringValue", {Name = weaponName, Parent = plr.unequippedWeapons})
    else
        print(weaponName)
        if plr.unequippedWeapons:FindFirstChild(weaponName) then
            plr.unequippedWeapons[weaponName]:Destroy()
        end
    end

    print(weaponName, WeaponsMarketService_Server.gunsAccounts[plr.UserId], WeaponsMarketService_Server.gunsAccounts[plr.UserId][weaponName])
    WeaponsMarketService_Server.gunsAccounts[plr.UserId][weaponName] = {name = weaponName, equipped = equipped}
    ModuleLoader.DataManager:SetData(plr, "OwnedWeapons", WeaponsMarketService_Server.gunsAccounts[plr.UserId])
end

return WeaponsMarketService_Server