local MarketplaceService = game:GetService("MarketplaceService")

local RemoteFunction = game.ReplicatedStorage:WaitForChild("RemoteFunction")

local ModuleLoader

local WeaponsMarketService_Client = {}


local function getPriceOfProductInRobux(productId)
    local success, productInfo = pcall(function()
        return MarketplaceService:GetProductInfo(productId, Enum.InfoType.Product)
    end)

    if success and productInfo then
        return productInfo.PriceInRobux
    else
        warn("Failed to get price of robux with the given id: " .. tostring(productId))
        return 0
    end
end

local function initiatePurchaseButton(itemToDisplay, isLocked)
    local button = {}
    button.productId = tonumber(itemToDisplay:GetAttribute("ProductId"))

    button.instance = WeaponsMarketService_Client.PurchaseButton_Template:Clone()
    button.instance.lockImage.Visible = isLocked
    button.instance.Name = "PurchaseButton"
    button.instance.Visible = true

    button.item = itemToDisplay
    button.item:PivotTo(CFrame.new(0.1, 3.5, 6.5) * CFrame.Angles(0,math.rad(-90), 0))

    -- Methods:

    function button:MissingRequiredToPurchase(message, amountMissingForPurchase) -- runs if the player is missing kills or cash in order to purchase the weapon
        -- they should be prompted to purchase this gun with robux or purchase more cash
            
        if message == "needMoreKills" then
            WeaponsMarketService_Client.equipPurchase_screen.TextLabel.Text = "You need " ..tostring(amountMissingForPurchase) .. " more Kills to be able to purchase the '" ..tostring(self.item.name) .."' gun. Would you like to purchase this gun with Robux?"
        elseif message == "needMoreMoney" then
            WeaponsMarketService_Client.equipPurchase_screen.TextLabel.Text = "You need " ..tostring(amountMissingForPurchase) .. " more Cash to purchase the '" ..tostring(self.item.name) .."' gun. Would you like to purchase more Cash?"
        end

        return 
    end

    function button:SwapParents(bool) -- true means equipped, false means unequipped
        -- changes button parent to either equipped selection or unequipped:
        if bool then
            -- change to equipped section:
            self.instance.Size = WeaponsMarketService_Client.UI_EQUIPPED_SIZE
            self.instance.Parent = WeaponsMarketService_Client.equippedFrame
            print(true)
        else
            -- change to unequipped section:
            self.instance.Size = WeaponsMarketService_Client.UI_SELECTION_SIZE
            self.instance.Parent = WeaponsMarketService_Client.selectionFrame
            print(false)
        end
        return
    end

    function button:closePurchase() -- will notify the player via the equipPurchase_screen that their purchase was complete
        self.instance.lockImage.Visible = false
        WeaponsMarketService_Client.equipPurchase_screen.Yes.Visible = false
        WeaponsMarketService_Client.equipPurchase_screen.No.Visible = false

        WeaponsMarketService_Client.equipPurchase_screen.Ok.Visible = true
        WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.Visible = false
        WeaponsMarketService_Client.equipPurchase_screen.TextLabel.Text = "Thank you! You now own the " ..tostring(self.item.name) .. "!"
        WeaponsMarketService_Client.promptToPurchaseWithRobux = false
end

    -- Connections:

    button.instance.Activated:Connect(function()

        if ModuleLoader.ClientVariables.player.unequippedWeapons:FindFirstChild(button.item.Name) then
            -- weapon is currently unequipped
            WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.Visible = false
            WeaponsMarketService_Client.equipPurchase_screen.TextLabel.Text = "Equip?"
        elseif ModuleLoader.ClientVariables.gunTool and ModuleLoader.ClientVariables.gunTool.Name == button.item.Name and (ModuleLoader.utilities.FindChildByNameWhichIsA(ModuleLoader.ClientVariables.player.Backpack, ModuleLoader.ClientVariables.gunTool.Name, "Tool") or ModuleLoader.utilities.FindChildByNameWhichIsA(ModuleLoader.ClientVariables.player.Character, ModuleLoader.ClientVariables.gunTool.Name, "Tool")) then
            -- weapon is already equipped
            WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.Visible = false
            WeaponsMarketService_Client.equipPurchase_screen.TextLabel.Text = "Unequip?"
        else
            -- Weapon isn't owned
            WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.Visible = true
            WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.PurchaseWithRobuxButton:WaitForChild("Amount").Text = getPriceOfProductInRobux(button.productId)
            if tonumber(WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.PurchaseWithRobuxButton.Amount.Text) <= 0 then WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.Visible = false end

            WeaponsMarketService_Client.equipPurchase_screen.TextLabel.Text = "Would you like to purchase the " .. button.item.Name .. " for " .. button.item:GetAttribute("Cost") .." cash?"
        end
        
        WeaponsMarketService_Client.promptToPurchaseWithRobux = false
        WeaponsMarketService_Client.explanationOfItem.TextLabel.Text = itemToDisplay:GetAttribute("Description")
        WeaponsMarketService_Client.currentlySelectedButton = button
        WeaponsMarketService_Client.equipPurchase_screen.Visible = true
    end)

    button.item.Parent = button.instance.ViewportFrame
    button.instance.Parent = WeaponsMarketService_Client.selectionFrame
    
    return button
end

function WeaponsMarketService_Client.init()
    ModuleLoader = require(game:GetService("ReplicatedStorage").Shared.ModuleLoader)

    WeaponsMarketService_Client.ScreenGui = ModuleLoader.ClientVariables.player.PlayerGui.ScreenGui
    WeaponsMarketService_Client.shop_frame = WeaponsMarketService_Client.ScreenGui.shop_frame -- frame containing the shop and equipped
    WeaponsMarketService_Client.equipPurchase_screen = WeaponsMarketService_Client.shop_frame.equipPurchase_screen -- the screen that pops up every time we want to buy/equip/unequip a weapon, confirming if we do or not
    WeaponsMarketService_Client.selectionFrame = WeaponsMarketService_Client.shop_frame.selection.selectionFrame -- frame containing all the UIs of avaliable items for purchase
    WeaponsMarketService_Client.equippedFrame = WeaponsMarketService_Client.shop_frame.equipped
    WeaponsMarketService_Client.explanationOfItem = WeaponsMarketService_Client.shop_frame.selection.explanationOfItem -- text that describes the item selected
    WeaponsMarketService_Client.ShopButton = WeaponsMarketService_Client.ScreenGui.ShopButton -- the button that shows/hides the shop_frame
    
    WeaponsMarketService_Client.shop_frame.Visible = false
    
    
    WeaponsMarketService_Client.buttons = {} -- table that will be filled with each button that will allow the player to purchase/equip/unequip a weapon.
    
    WeaponsMarketService_Client.UI_FONT = Enum.Font.Sarpanch
    WeaponsMarketService_Client.UI_PRIMARY_COLOR = Color3.fromRGB(255, 106, 0)
    WeaponsMarketService_Client.UI_SECONDARY_COLOR = Color3.fromRGB(0,0,0)
    
    WeaponsMarketService_Client.UI_SELECTION_SIZE = UDim2.fromScale(0.496,0.333)
    WeaponsMarketService_Client.UI_EQUIPPED_SIZE = UDim2.fromScale(1,1)
    
    for _, child in pairs(WeaponsMarketService_Client.ScreenGui:GetDescendants()) do
    
        if ModuleLoader.utilities.HasProperty(child, "BorderSizePixel") then
            child.BorderColor3 = WeaponsMarketService_Client.UI_PRIMARY_COLOR
            child.BorderSizePixel = 2
        end
    
        if child:IsA("TextButton") or child:IsA("TextLabel") then
            child.Font = WeaponsMarketService_Client.UI_FONT
        end
    end
    
    WeaponsMarketService_Client.PurchaseButton_Template = WeaponsMarketService_Client.selectionFrame.PurchaseButton_Template -- template of each button in your shop that will be clicked to purchase said item
    
    WeaponsMarketService_Client.promptToPurchaseWithRobux = false
    WeaponsMarketService_Client.currentlySelectedButton = nil

    ModuleLoader.ClientVariables.readyToInitButtons = false
    task.spawn(function()
        while not ModuleLoader.ClientVariables.readyToInitButtons do task.wait() end

        for _, weapon in pairs(game:GetService("ReplicatedStorage").ToolPresets:GetChildren()) do
            if weapon:IsA("Tool") then
                local isLocked
                if (ModuleLoader.ClientVariables.player.unequippedWeapons:FindFirstChild(weapon.Name)) or (ModuleLoader.ClientVariables.gunTool and ModuleLoader.ClientVariables.gunTool.Name == weapon.Name and (ModuleLoader.utilities.FindChildByNameWhichIsA(ModuleLoader.ClientVariables.player.Backpack, ModuleLoader.ClientVariables.gunTool.Name, "Tool"))) then
                    -- we own the weapon. Dont add the lock image
                    isLocked = false
                else
                    isLocked = true
                end
                print(weapon.Name, isLocked)
                WeaponsMarketService_Client.buttons[weapon.Name] = initiatePurchaseButton(weapon, isLocked)
            end
        end
    end)

    WeaponsMarketService_Client.equipPurchase_screen.Yes.Activated:Connect(function()
    
        if WeaponsMarketService_Client.promptToPurchaseWithRobux then
            MarketplaceService:PromptProductPurchase(ModuleLoader.ClientVariables.player, WeaponsMarketService_Client.currentlySelectedButton.productId)
            return
        end
    
        local getItem, amountMissingForPurchase
        local success, result = pcall(function()
            getItem, amountMissingForPurchase = RemoteFunction:InvokeServer("getItem", {name = WeaponsMarketService_Client.currentlySelectedButton.item.name})
        end)
    
        if not success then
            getItem = false
            warn(result)
            return
        end
    
        if getItem ~= true and getItem ~= "purchased" then
            WeaponsMarketService_Client.currentlySelectedButton:MissingRequiredToPurchase(getItem, amountMissingForPurchase)
            WeaponsMarketService_Client.promptToPurchaseWithRobux = true
            return 
        end
    
        if getItem ~= "purchased" then -- we dont want to switch button parents on purchase, only on equip/unequip.
            -- changes button parent to either equipped selection or unequipped:
            -- currentlySelectedButton:SwapParents()
    
            ModuleLoader.ClientVariables.gunTool = ModuleLoader.utilities.FindChildByAttributes(ModuleLoader.ClientVariables.player.Backpack, {Gun = true})
            WeaponsMarketService_Client.equipPurchase_screen.Visible = false
            WeaponsMarketService_Client.explanationOfItem.TextLabel.Text = ""
            return
        end
    
        -- purchased weapon:
        WeaponsMarketService_Client.currentlySelectedButton:closePurchase()
    end)
    
    WeaponsMarketService_Client.equipPurchase_screen.No.Activated:Connect(function()
        WeaponsMarketService_Client.equipPurchase_screen.Visible = false
        WeaponsMarketService_Client.explanationOfItem.TextLabel.Text = ""
        WeaponsMarketService_Client.promptToPurchaseWithRobux = false
    end)
    
    WeaponsMarketService_Client.equipPurchase_screen.Ok.Activated:Connect(function()
        WeaponsMarketService_Client.equipPurchase_screen.Visible = false
        WeaponsMarketService_Client.equipPurchase_screen.Ok.Visible = false
    
        WeaponsMarketService_Client.equipPurchase_screen.Yes.Visible = true
        WeaponsMarketService_Client.equipPurchase_screen.No.Visible = true
        WeaponsMarketService_Client.explanationOfItem.TextLabel.Text = ""
    end)
    
    local purchaseWithRobuxButton = WeaponsMarketService_Client.equipPurchase_screen.purchaseWithRobuxFrame.PurchaseWithRobuxButton
    purchaseWithRobuxButton.Activated:Connect(function()
        MarketplaceService:PromptProductPurchase(ModuleLoader.ClientVariables.player, WeaponsMarketService_Client.currentlySelectedButton.productId)
    end)
    
    WeaponsMarketService_Client.ShopButton.Activated:Connect(function()
        WeaponsMarketService_Client.shop_frame.Visible = not WeaponsMarketService_Client.shop_frame.Visible
    end)

end

return WeaponsMarketService_Client