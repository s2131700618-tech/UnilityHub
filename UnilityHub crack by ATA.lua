task.spawn(function()
    pcall(function()
        local madComm = game:GetService("ReplicatedStorage"):WaitForChild("MadCommEvents", 10)
        local ev = madComm and madComm:WaitForChild("6", 10)
        if ev then ev:Destroy() end
    end)
end)

task.spawn(function()
    pcall(function()
        local gui = game:GetService("CoreGui"):WaitForChild("RobloxGui", 10)
        if gui then
            local function checkDesc(desc)
                if desc.Name == "ScriptEditor" then
                    desc:Destroy()
                end
            end
            
            for _, desc in ipairs(gui:GetDescendants()) do
                checkDesc(desc)
            end
            
            gui.DescendantAdded:Connect(checkDesc)
        end
    end)
end)

if game.PlaceId == 18680867089 then
    
    local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
    
    local Window = Rayfield:CreateWindow({
       Name = "UtilityHub | Ultimate Mining Tycoon",
       Icon = 0,
       LoadingTitle = "Ultimate Mining Tycoon",
       LoadingSubtitle = "Loading Utility Hub...",
       Theme = "Default", 
    
        DisableRayfieldPrompts = true,
        DisableBuildWarnings = true,
    
        ConfigurationSaving = {
            Enabled = false,
            FolderName = nil,
            FileName = nil
        },
      
    })
    local initialLoad = false
    
    -- Teleport helper function and tables (must be before any tab creation)
    local function TeleportPlayer(position, locationName)
        local player = game.Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(position)
            Rayfield:Notify({
                Title = "Teleported",
                Content = "Successfully teleported to " .. locationName,
                Duration = 3,
                Image = "map-pin",
            })
        else
            Rayfield:Notify({
                Title = "Error",
                Content = "Could not teleport. Try again.",
                Duration = 3,
                Image = "circle-x",
            })
        end
    end
    local staticLocations = {
        ["ğŸ”ï¸ Mine Entrance"] = Vector3.new(-1854.75, 2.04, -194.96),
        ["ğŸ›’ Shop"] = Vector3.new(-1551.34, 7.16, 20.68),
        ["ğŸ’£ C4 Shop"] = Vector3.new(385.718, 78.8767, -745.346),
        ["ğŸš€ Upgrade Shop"] = Vector3.new(-1450.19763, 10.6423292, 227.80098, -0.566338837, -2.32709585e-08, 0.824172497, 1.8936408e-08, 1, 4.12478975e-08, -0.824172497, 3.89671513e-08, -0.566338837)
    }
    local staticLocationNames = {"ğŸ”ï¸ Mine Entrance", "ğŸ›’ Shop",  "ğŸ’£ C4 Shop", "ğŸš€ Upgrade Shop"}
    
    local Farm = Window:CreateTab("Farm", "pickaxe") 

    local Teleport = Window:CreateTab("Teleport", "map")

    -- Move Mobile tab after Teleport
    local MobileSupport = Window:CreateTab("Mobile", "smartphone")
    local MobileSection = MobileSupport:CreateSection("ğŸ“± Mobile Compatibility")
    MobileSupport:CreateParagraph({
        Title = "â€¢ Mobile Supported",
        Content = "\nWe have updated the script too support mobile devices. If you encounter any issues on mobile, please report them to the Utility Hub Discord Server."
    })
    local MobileDivider = MobileSupport:CreateDivider()
    
    local PlayerSection = Teleport:CreateSection("ğŸ‘½ Player Teleports")
    local function RefreshPlayerList()
        local playerNames = {"Refresh player list"}
        for _, player in pairs(game.Players:GetPlayers()) do
            if player ~= game.Players.LocalPlayer then
                table.insert(playerNames, player.Name)
            end
        end
        if PlayerDropdown then
            PlayerDropdown:Refresh(playerNames)
            PlayerDropdown:Set({selectedPlayer or "Refresh player list"})
        end
        return playerNames
    end
    -- PlayerDropdown and selectedPlayer must be defined before use
    local selectedPlayer = nil
    local PlayerDropdown
    PlayerDropdown = Teleport:CreateDropdown({
        Name = "Select Player",
        Options = RefreshPlayerList(),
        CurrentOption = {"Refresh player list"},
        MultipleOptions = false,
        Flag = nil, 
        Callback = function(Option)
            selectedPlayer = Option[1]
        end,
    })
    Teleport:CreateButton({
        Name = "Teleport to Selected Player",
        Callback = function()
            if not selectedPlayer or selectedPlayer == "Refresh player list" then
                Rayfield:Notify({
                    Title = "Error",
                    Content = "Please select a player to teleport to.",
                    Duration = 3,
                    Image = "circle-x",
                })
                return
            end
            local targetPlayer = game.Players:FindFirstChild(selectedPlayer)
            if targetPlayer and targetPlayer.Character then
                local targetHRP = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
                local localPlayer = game.Players.LocalPlayer
                local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
                local hrp = character:FindFirstChild("HumanoidRootPart")
                if targetHRP and hrp then
                    local offset = targetHRP.CFrame.LookVector * -5 + Vector3.new(0, 3, 0)
                    hrp.CFrame = targetHRP.CFrame + offset
                    Rayfield:Notify({
                        Title = "Teleported",
                        Content = "Successfully teleported to " .. targetPlayer.Name,
                        Duration = 3,
                        Image = "map-pin",
                    })
                else
                    Rayfield:Notify({
                        Title = "Error",
                        Content = "Could not teleport to player. Try again.",
                        Duration = 3,
                        Image = "circle-x",
                    })
                end
            else
                Rayfield:Notify({
                    Title = "Error",
                    Content = "Player not found or not loaded in game.",
                    Duration = 3,
                    Image = "circle-x",
                })
            end
        end,
    })
    -- Automatically refresh player list every 5 seconds, no notifications
    task.spawn(function()
        while true do
            task.wait(5)
            RefreshPlayerList()
        end
    end)
    -- Remove notifications from PlayerAdded and PlayerRemoving
    game.Players.PlayerAdded:Connect(function(player)
        task.wait(1)
        RefreshPlayerList()
    end)
    game.Players.PlayerRemoving:Connect(function(player)
        task.wait(1)
        RefreshPlayerList()
    end)
    
    local PlayerDivider = Teleport:CreateDivider()
    
    local StaticTeleportSection = Teleport:CreateSection("ğŸš€ Static Teleports")
    -- Dropdown and button for static teleports (with emojis)
    local selectedStaticLocation = staticLocationNames[1] -- default
    Teleport:CreateDropdown({
        Name = "Select Static Location",
        Options = staticLocationNames,
        CurrentOption = {selectedStaticLocation},
        MultipleOptions = false,
        Flag = "StaticLocationDropdown",
        Callback = function(Option)
            selectedStaticLocation = Option[1]
        end,
    })
    Teleport:CreateButton({
        Name = "Teleport to Selected Location",
        Callback = function()
            local pos = staticLocations[selectedStaticLocation]
            if pos then
                TeleportPlayer(pos, selectedStaticLocation)
            else
                Rayfield:Notify({
                    Title = "Error",
                    Content = "No location selected.",
                    Duration = 3,
                    Image = "circle-x",
                })
            end
        end,
    })
    
    local LocationDivider = Teleport:CreateDivider()
    
    local PlotSection = Teleport:CreateSection("ğŸ›¸ Plot Teleports")
    -- Dropdown and button for plot teleports (with emojis)
    local plotOptions = {}
    for i = 1, 8 do
        table.insert(plotOptions, "ğŸ  Plot " .. i)
    end
    local selectedPlot = plotOptions[1] -- default
    Teleport:CreateDropdown({
        Name = "Select Plot",
        Options = plotOptions,
        CurrentOption = {selectedPlot},
        MultipleOptions = false,
        Flag = "PlotTeleportDropdown",
        Callback = function(Option)
            selectedPlot = Option[1]
        end,
    })
    Teleport:CreateButton({
        Name = "Teleport to Selected Plot",
        Callback = function()
            local plotNumber = tonumber(string.match(selectedPlot, "Plot (%d+)"))
            if plotNumber then
                local plotsFolder = game:GetService("Workspace"):WaitForChild("Plots")
                local plot = plotsFolder:FindFirstChild(tostring(plotNumber))
                if plot then
                    local centrePart = plot:FindFirstChild("Centre")
                    if centrePart then
                        local player = game.Players.LocalPlayer
                        local character = player.Character or player.CharacterAdded:Wait()
                        local hrp = character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            hrp.CFrame = CFrame.new(centrePart.Position + Vector3.new(0, 2, 0))
                            Rayfield:Notify({
                                Title = "Teleported",
                                Content = "Successfully teleported to " .. selectedPlot,
                                Duration = 3,
                                Image = "map-pin",
                            })
                        else
                            Rayfield:Notify({
                                Title = "Error",
                                Content = "Character not found. Try again.",
                                Duration = 3,
                                Image = "circle-x",
                            })
                        end
                    else
                        Rayfield:Notify({
                            Title = "Error",
                            Content = "Centre part not found in " .. selectedPlot,
                            Duration = 3,
                            Image = "circle-x",
                        })
                    end
                else
                    Rayfield:Notify({
                        Title = "Error",
                        Content = selectedPlot .. " not found in workspace",
                        Duration = 3,
                        Image = "circle-x",
                    })
                end
            end
        end,
    })
    
    local TeleportSection = Teleport:CreateSection("ğŸŒ€ Tycoon Teleport")
    local TycoonButton = Teleport:CreateButton({
        Name = "Teleport to Your Slot",
        Flag = nil,
        Callback = function()
            local function teleportToMyPlot()
                local player = game.Players.LocalPlayer
                local plotsFolder = workspace:WaitForChild("Plots")
                local teleportPartName = "Centre"
                local function isOwned(buildPlot)
                    return #buildPlot:GetChildren() > 0
                end
                local function findMyPlot()
                    for _, plotModel in ipairs(plotsFolder:GetChildren()) do
                        if plotModel:IsA("Model") then
                            local buildPlot = plotModel:FindFirstChild("BuildPlot")
                            if buildPlot and isOwned(buildPlot) then
                                return plotModel
                            end
                        end
                    end
                    return "map-pin"
                end
                local myPlot = findMyPlot()
                if myPlot then
                    local centrePart = myPlot:FindFirstChild(teleportPartName)
                    if centrePart and centrePart:IsA("BasePart") then
                        local character = player.Character or player.CharacterAdded:Wait()
                        local hrp = character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            hrp.CFrame = CFrame.new(centrePart.Position + Vector3.new(0, 2, 0))
                            Rayfield:Notify({
                                Title = "Teleported",
                                Content = "Successfully teleported to your tycoon slot.",
                                Duration = 3,
                                Image = "map-pin",
                            })
                        end
                    else
                        Rayfield:Notify({
                            Title = "Error",
                            Content = "Centre part not found in your plot!",
                            Duration = 3,
                            Image = "circle-x",
                        })
                    end
                else
                    Rayfield:Notify({
                        Title = "Error",
                        Content = "Your plot was not found! Make sure you have a tycoon slot.",
                        Duration = 3,
                        Image = "circle-x",
                    })
                end
            end
            if initialLoad then
                return
            end
            teleportToMyPlot()
        end,
    })
    
    local Misc = Window:CreateTab("Misc", "boxes") 
    
    local Section = Misc:CreateSection("Misc Area")
    
    -- Sell Ore Button for Mobile
    local SellOreSection = MobileSupport:CreateSection("â›°ï¸ Sell Ore")
    local SellOreButton = MobileSupport:CreateButton({
        Name = "Sell Ore",
        Callback = function()
            local player = game.Players.LocalPlayer
            local character = player.Character or player.CharacterAdded:Wait()
            local hrp = character:WaitForChild("HumanoidRootPart")
            local savedCFrame = hrp.CFrame
            
                -- Use a more robust search for the CargoVolume/Unloader
                local cargoPrompt = nil
                local positionCargoVolume = nil
                
                -- Helper function to find the cargo prompt anywhere in FactoryGridItemsServer
                local factoryGridItemsServer = game:GetService("Workspace"):FindFirstChild("FactoryGridItemsServer")
                local factoryGridItemsClient = game:GetService("Workspace"):FindFirstChild("FactoryGridItemsClient")
                
                if factoryGridItemsServer then
                    for _, folder in pairs(factoryGridItemsServer:GetChildren()) do
                        if folder:IsA("Folder") then
                            local cargoVolume = folder:FindFirstChild("CargoVolume") or folder:FindFirstChild("Unloader")
                            if not cargoVolume then
                                -- Check subfolders or descendants for anything named CargoVolume
                                cargoVolume = folder:FindFirstChild("CargoVolume", true)
                            end
                            
                            if cargoVolume then
                                local foundPrompt = cargoVolume:FindFirstChild("CargoPrompt") or cargoVolume:FindFirstChildOfClass("ProximityPrompt") or cargoVolume:FindFirstChild("CargoPrompt", true)
                                if not foundPrompt then
                                    -- Final fallback: search all descendants for a ProximityPrompt
                                    for _, desc in pairs(cargoVolume:GetDescendants()) do
                                        if desc:IsA("ProximityPrompt") then
                                            foundPrompt = desc
                                            break
                                        end
                                    end
                                end
                                
                                if foundPrompt then
                                    cargoPrompt = foundPrompt
                                    -- Match with client folder for positioning
                                    if factoryGridItemsClient then
                                        local clientFolder = factoryGridItemsClient:FindFirstChild(folder.Name)
                                        if clientFolder then
                                            local clientSubFolder = clientFolder:FindFirstChild(folder.Name)
                                            if clientSubFolder then
                                                positionCargoVolume = clientSubFolder:FindFirstChild("Unloader1") and clientSubFolder.Unloader1:FindFirstChild("CargoVolume") or clientSubFolder:FindFirstChild("CargoVolume", true)
                                            end
                                        end
                                    end
                                    if cargoPrompt and positionCargoVolume then break end
                                end
                            end
                        end
                    end
                
                if cargoPrompt and positionCargoVolume then
                    -- Count ores before selling
                    local function countOres()
                        local count = 0
                        local playerWorkspace = game:GetService("Workspace"):FindFirstChild(player.Name)
                        if playerWorkspace then
                            local orePackCargo = playerWorkspace:FindFirstChild("OrePackCargo")
                            if orePackCargo then
                                for _, child in pairs(orePackCargo:GetChildren()) do
                                    if not child:IsA("Weld") and not child:IsA("Motor6D") and not child:IsA("Attachment") then
                                        count = count + 1
                                    end
                                end
                            end
                        end
                        return count
                    end
                    
                    local oreCount = countOres()
                    
                    -- Position near the CargoVolume and fire the ProximityPrompt
                    hrp.CFrame = positionCargoVolume.CFrame * CFrame.new(0, 3, 0)
                    task.wait(0.3)
                    cargoPrompt.HoldDuration = 0
                    fireproximityprompt(cargoPrompt)
                    task.wait(0.3)
                    hrp.CFrame = savedCFrame
                    
                    Rayfield:Notify({
                        Title = "Ore Sold",
                        Content = "Successfully sold " .. oreCount .. " ores.",
                        Duration = 3,
                        Image = "check-circle",
                    })
                else
                    Rayfield:Notify({
                        Title = "Error",
                        Content = "No working CargoVolume with ProximityPrompt found! Make sure someone has built an unloader.",
                        Duration = 3,
                        Image = "circle-x",
                    })
                end
            else
                Rayfield:Notify({
                    Title = "Error",
                    Content = "FactoryGridItemsServer not found! Make sure you have built an unloader.",
                    Duration = 3,
                    Image = "circle-x",
                })
            end
        end,
    })
    
    -- Waypoint System for Mobile
    local MobileWaypointSection = MobileSupport:CreateSection("ğŸ“ Waypoint System")
    local MobileWaypointLabel = MobileSupport:CreateLabel("Set a 
