local ModuleLoader = {}

if game:GetService("RunService"):IsServer() then
    -- Load server modules:

    for _, module in pairs(game:GetService("ServerScriptService"):GetDescendants()) do
        if module:IsA("ModuleScript") then
            ModuleLoader[module.Name] = require(module)
        end
    end
else
    -- Load client modules:

    for _, module in pairs(game:GetService("StarterPlayer").StarterPlayerScripts:GetDescendants()) do
        if module:IsA("ModuleScript") then
            ModuleLoader[module.Name] = require(module)
        end
    end
end

-- Load shared modules:

for _, module in pairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
    if module:IsA("ModuleScript") and module ~= script then
        ModuleLoader[module.Name] = require(module)
    end
end

print(ModuleLoader)

return ModuleLoader