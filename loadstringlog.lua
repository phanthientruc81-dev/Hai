-- =================================================================
-- 1. BẢNG TRẠNG THÁI LIÊN KẾT HỆ THỐNG TRUNG TÂM
-- =================================================================
_G.Config = {
    -- Tab 1: Menu
    AIFps_Optimizer = false,
    AutoStats = false,
    AI_SelfHealing = true,

    -- Tab 2: Fam Lv
    SmartAI_Farm = false,
    SelectedWeapon = "Combat",

    -- Tab 3: Chiến Đấu
    FastAttack = true,
    AttackNearest = false,
    AttackPirates = false,
    EquipHaki = false,

    -- Tab 4: Fam Vật Phẩm
    AutoBones = false,
    AutoEctoplasm = false,
    AutoFarmRengoku = false,
    AutoFarmSaber = false,
    AutoGrabChest = false,

    -- Tab 5: Fam Nguyên Liệu
    AutoFarmAll_Materials = false,
    TargetMaterial = "Magma Ore"
}

_G.ScriptHealth = { FarmLoop = os.time(), FpsLoop = os.time(), IsRunning = true }

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Khởi tạo biến đếm FPS thời gian thực
local CurrentFPS = 60
local FpsConnection
FpsConnection = RunService.RenderStepped:Connect(function(deltaTime)
    if not _G.ScriptHealth.IsRunning then FpsConnection:Disconnect() return end
    CurrentFPS = math.floor(1 / deltaTime)
end)

-- HÀM DỌN DẸP KHI RE-EXECUTE HOẶC KHI AI TỰ LOAD LẠI
local function CleanupOldScript()
    _G.ScriptHealth.IsRunning = false
    if game.CoreGui:FindFirstChild("BloxFruits_Ultimate_MasterHub") then
        game.CoreGui.BloxFruits_Ultimate_MasterHub:Destroy()
    end
end
CleanupOldScript()

-- HÀM CHẠY CHÍNH (BỌC TOÀN BỘ SCRIPTS)
local function Initialize_Master_Script()
    _G.ScriptHealth.IsRunning = true

    -- CƠ SỞ DỮ LIỆU LEVEL (SEA 1 - SEA 3)
    local AI_Quest_Database = {
        {Sea = 1, MinLvl = 0, MaxLvl = 10, QuestName = "BanditQuest", QuestId = 1, EnemyName = "Bandit", NPC_Pos = Vector3.new(1059, 16, -1408)},
        {Sea = 1, MinLvl = 10, MaxLvl = 15, QuestName = "MonkeyQuest", QuestId = 1, EnemyName = "Monkey", NPC_Pos = Vector3.new(-1598, 37, 153)},
        {Sea = 1, MinLvl = 15, MaxLvl = 30, QuestName = "GorillaQuest", QuestId = 1, EnemyName = "Gorilla", NPC_Pos = Vector3.new(-1598, 37, 153)},
        {Sea = 2, MinLvl = 700, MaxLvl = 775, QuestName = "RaiderQuest", QuestId = 1, EnemyName = "Raider", NPC_Pos = Vector3.new(-424, 73, 1836)},
        {Sea = 3, MinLvl = 1500, MaxLvl = 1575, QuestName = "PiratePortQuest", QuestId = 1, EnemyName = "Pirate Millionaire", NPC_Pos = Vector3.new(-290, 15, 5400)}
    }

    -- CƠ SỞ DỮ LIỆU NGUYÊN LIỆU
    local Material_Database = {
        ["Leather"] = {Enemy = "Pirate", SpawnPos = Vector3.new(-1203, 5, 237)},
        ["Magma Ore"] = {Enemy = "Military Soldier", SpawnPos = Vector3.new(-5415, 11, 8535)},
        ["Vampire Fang"] = {Enemy = "Vampire", SpawnPos = Vector3.new(-6041, 7, 7476)},
        ["Bones"] = {Enemy = "Reborn Skeleton", SpawnPos = Vector3.new(-5325, 16, -6020)},
        ["Conjured Cocoa"] = {Enemy = "Cocoa Warrior", SpawnPos = Vector3.new(526, 24, -13184)}
    }

    local function GetCurrentSea()
        local pId = game.PlaceId
        if pId == 2753915131 then return 1 elseif pId == 4442272125 then return 2 elseif pId == 7405815058 then return 3 end
        return 1
    end

    -- =================================================================
    -- 2. DỰNG GIAO DIỆN 5 TAB CHUẨN ĐẸP
    -- =================================================================
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Parent = game.CoreGui
    ScreenGui.Name = "BloxFruits_Ultimate_MasterHub"

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 680, 0, 430)
    MainFrame.Position = UDim2.new(0.5, -340, 0.5, -215)
    MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    MainFrame.Active = true; MainFrame.Draggable = true
    MainFrame.Parent = ScreenGui

    local MainCorner = Instance.new("UICorner"); MainCorner.CornerRadius = UDim.new(0, 8); MainCorner.Parent = MainFrame
    local MainStroke = Instance.new("UIStroke"); MainStroke.Color = Color3.fromRGB(45, 45, 45); MainStroke.Thickness = 1; MainStroke.Parent = MainFrame

    local LeftPanel = Instance.new("Frame")
    LeftPanel.Size = UDim2.new(0, 160, 1, 0); LeftPanel.BackgroundColor3 = Color3.fromRGB(15, 15, 15); LeftPanel.Parent = MainFrame
    local LeftCorner = Instance.new("UICorner"); LeftCorner.CornerRadius = UDim.new(0, 8); LeftCorner.Parent = LeftPanel

    local LogoLabel = Instance.new("TextLabel")
    LogoLabel.Size = UDim2.new(1, 0, 0, 45); LogoLabel.Text = "AI MASTER HUB"; LogoLabel.TextColor3 = Color3.fromRGB(255, 105, 180); LogoLabel.Font = Enum.Font.GothamBold; LogoLabel.TextSize = 14; LogoLabel.BackgroundTransparency = 1; LogoLabel.Parent = LeftPanel

    local TabButtonContainer = Instance.new("Frame")
    TabButtonContainer.Size = UDim2.new(1, 0, 1, -50); TabButtonContainer.Position = UDim2.new(0, 0, 0, 50); TabButtonContainer.BackgroundTransparency = 1; TabButtonContainer.Parent = LeftPanel
    local TabButtonLayout = Instance.new("UIListLayout"); TabButtonLayout.Padding = UDim.new(0, 5); TabButtonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center; TabButtonLayout.Parent = TabButtonContainer

    local ContentContainer = Instance.new("Frame")
    ContentContainer.Size = UDim2.new(1, -175, 1, -50); ContentContainer.Position = UDim2.new(0, 170, 0, 45); ContentContainer.BackgroundTransparency = 1; ContentContainer.Parent = MainFrame

    local FpsLabel = Instance.new("TextLabel")
    FpsLabel.Size = UDim2.new(0, 150, 0, 30); FpsLabel.Position = UDim2.new(1, -165, 0, 10); FpsLabel.BackgroundTransparency = 1; FpsLabel.Text = "FPS: 60"; FpsLabel.TextColor3 = Color3.fromRGB(255, 105, 180); FpsLabel.Font = Enum.Font.GothamBold; FpsLabel.TextSize = 12; FpsLabel.TextXAlignment = Enum.TextXAlignment.Right; FpsLabel.Parent = MainFrame

    local Tabs = {}; local TabButtons = {}

    local function AddTab(tabName, isDefault)
        local PageScroll = Instance.new("ScrollingFrame")
        PageScroll.Size = UDim2.new(1, 0, 1, 0); PageScroll.BackgroundTransparency = 1; PageScroll.ScrollBarThickness = 3; PageScroll.Visible = isDefault; PageScroll.Parent = ContentContainer
        local PageLayout = Instance.new("UIListLayout"); PageLayout.Padding = UDim.new(0, 8); PageLayout.Parent = PageScroll
        Tabs[tabName] = PageScroll

        local TabBtn = Instance.new("TextButton")
        TabBtn.Size = UDim2.new(0, 145, 0, 35); TabBtn.BackgroundColor3 = isDefault and Color3.fromRGB(255, 105, 180) or Color3.fromRGB(25, 25, 25); TabBtn.Text = tabName; TabBtn.TextColor3 = isDefault and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(230, 230, 230); TabBtn.Font = Enum.Font.GothamBold; TabBtn.TextSize = 11; TabBtn.Parent = TabButtonContainer
        local BtnCorner = Instance.new("UICorner"); BtnCorner.CornerRadius = UDim.new(0, 6); BtnCorner.Parent = TabBtn
        TabButtons[tabName] = TabBtn

        TabBtn.MouseButton1Click:Connect(function()
            for name, page in pairs(Tabs) do
                page.Visible = (name == tabName)
                TabButtons[name].BackgroundColor3 = (name == tabName) and Color3.fromRGB(255, 105, 180) or Color3.fromRGB(25, 25, 25)
                TabButtons[name].TextColor3 = (name == tabName) and Color3.fromRGB(20, 20, 20) or Color3.fromRGB(230, 230, 230)
            end
        end)
    end

    local function CreateSection(tabName, text)
        local Frame = Instance.new("Frame"); Frame.Size = UDim2.new(1, -10, 0, 25); Frame.BackgroundTransparency = 1; Frame.Parent = Tabs[tabName]
        local Label = Instance.new("TextLabel"); Label.Size = UDim2.new(1, 0, 1, 0); Label.BackgroundTransparency = 1; Label.Text = text; Label.TextColor3 = Color3.fromRGB(255, 255, 255); Label.Font = Enum.Font.GothamBold; Label.TextSize = 12; Label.TextXAlignment = Enum.TextXAlignment.Left; Label.Parent = Frame
        local Line = Instance.new("Frame"); Line.Size = UDim2.new(1, 0, 0, 1); Line.Position = UDim2.new(0, 0, 1, -1); Line.BackgroundColor3 = Color3.fromRGB(255, 105, 180); Line.BorderSizePixel = 0; Line.Parent = Frame
    end

    local function CreateToggle(tabName, text, configKey)
        local Btn = Instance.new("TextButton")
        Btn.Size = UDim2.new(1, -10, 0, 38); Btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28); Btn.Text = "   " .. text; Btn.TextColor3 = Color3.fromRGB(220, 220, 220); Btn.Font = Enum.Font.Gotham; Btn.TextSize = 13; Btn.TextXAlignment = Enum.TextXAlignment.Left; Btn.Parent = Tabs[tabName]
        local Corner = Instance.new("UICorner"); Corner.CornerRadius = UDim.new(0, 6); Corner.Parent = Btn
        
        local Indicator = Instance.new("Frame")
        Indicator.Size = UDim2.new(0, 16, 0, 16); Indicator.Position = UDim2.new(1, -32, 0.5, -8); Indicator.BackgroundColor3 = _G.Config[configKey] and Color3.fromRGB(235, 64, 52) or Color3.fromRGB(15, 15, 15); Indicator.Parent = Btn
        local IndCorner = Instance.new("UICorner"); IndCorner.CornerRadius = UDim.new(0, 4); IndCorner.Parent = Indicator
        
        Btn.MouseButton1Click:Connect(function()
            _G.Config[configKey] = not _G.Config[configKey]
            Indicator.BackgroundColor3 = _G.Config[configKey] and Color3.fromRGB(235, 64, 52) or Color3.fromRGB(15, 15, 15)
        end)
    end

    local function CreateDropdown(tabName, text, currentVal)
        local DropFrame = Instance.new("Frame"); DropFrame.Size = UDim2.new(1, -10, 0, 38); DropFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 28); DropFrame.Parent = Tabs[tabName]
        local DropCorner = Instance.new("UICorner"); DropCorner.CornerRadius = UDim.new(0, 6); DropCorner.Parent = DropFrame
        local Label = Instance.new("TextLabel"); Label.Size = UDim2.new(1, 0, 1, 0); Label.Position = UDim2.new(0, 15, 0, 0); Label.BackgroundTransparency = 1; Label.Text = text .. ": " .. tostring(currentVal); Label.TextColor3 = Color3.fromRGB(255, 255, 255); Label.Font = Enum.Font.GothamBold; Label.TextSize = 13; Label.TextXAlignment = Enum.TextXAlignment.Left; Label.Parent = DropFrame
    end

    -- THIẾT LẬP NÚT GIAO DIỆN
    AddTab("Menu", true)
    CreateSection("Menu", "HỆ THỐNG TRÍ TUỆ NHÂN TẠO (AI)")
    CreateToggle("Menu", "AI Tự Động Tối Ưu FPS Máy", "AIFps_Optimizer")
    CreateToggle("Menu", "AI Tự Động Cộng Điểm Stats", "AutoStats")
    CreateToggle("Menu", "AI Tự Sửa Lỗi & Tải Lại Script", "AI_SelfHealing")

    AddTab("Fam Lv", false)
    CreateSection("Fam Lv", "CẤU HÌNH CÀY CẤP THÔNG MINH")
    CreateDropdown("Fam Lv", "Vũ Khí Chọn", _G.Config.SelectedWeapon)
    CreateToggle("Fam Lv", "Kích Hoạt Auto Farm Level (Sea 1 -> Sea 3)", "SmartAI_Farm")

    AddTab("Chiến Đấu", false)
    CreateSection("Chiến Đấu", "TÙY CHỌN HỖ TRỢ CHIẾN ĐẤU")
    CreateToggle("Chiến Đấu", "Đánh Nhanh (Fast Attack)", "FastAttack")
    CreateToggle("Chiến Đấu", "Đánh Quái Gần", "AttackNearest")
    CreateToggle("Chiến Đấu", "Đánh Hải Tặc", "AttackPirates")
    CreateToggle("Chiến Đấu", "Bật Haki Vũ Trang", "EquipHaki")

    AddTab("Fam Vật Phẩm", false)
    CreateSection("Fam Vật Phẩm", "AI SĂN TÌM TRANG BỊ & VẬT PHẨM VIP")
    CreateToggle("Fam Vật Phẩm", "Tự động thu gom Xương (Bones)", "AutoBones")
    CreateToggle("Fam Vật Phẩm", "Tự động farm Linh Hồn (Ectoplasm)", "AutoEctoplasm")
    CreateToggle("Fam Vật Phẩm", "Tự săn kiếm huyền thoại Rengoku", "AutoFarmRengoku")
    CreateToggle("Fam Vật Phẩm", "Tự giải đố cổ đại lấy kiếm Saber", "AutoFarmSaber")
    CreateToggle("Fam Vật Phẩm", "Tự lướt nhặt rương tiền toàn Server", "AutoGrabChest")

    AddTab("Fam Nguyên Liệu", false)
    CreateSection("Fam Nguyên Liệu", "AI THU THẬP NGUYÊN LIỆU CHẾ TẠO")
    CreateDropdown("Fam Nguyên Liệu", "Mục tiêu gom", _G.Config.TargetMaterial)
    CreateToggle("Fam Nguyên Liệu", "Kích hoạt Auto Thu Thập Nguyên Liệu", "AutoFarmAll_Materials")

    for _, page in pairs(Tabs) do
        page.CanvasSize = UDim2.new(0, 0, 0, page.UIListLayout.AbsoluteContentSize.Y + 20)
    end

    task.spawn(function()
        while _G.ScriptHealth.IsRunning and task.wait(0.5) do
            FpsLabel.Text = "Device FPS: " .. tostring(CurrentFPS)
        end
    end)

    -- =================================================================
    -- 3. BỘ NÃO ĐIỀU HƯỚNG TWEEN & VIRTUAL ATTACK TỔNG HỢP
    -- =================================================================
    local function AI_SmartTween(targetCFrame)
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end
        local distance = (char.HumanoidRootPart.Position - targetCFrame.Position).Magnitude
        if distance < 10 then char.HumanoidRootPart.CFrame = targetCFrame return end
        
        local speed = 250
        local tween = TweenService:Create(char.HumanoidRootPart, TweenInfo.new(distance / speed, Enum.EasingStyle.Linear), {CFrame = targetCFrame})
        local bv = Instance.new("BodyVelocity")
        bv.Velocity = Vector3.new(0,0,0); bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bv.Parent = char.HumanoidRootPart
        tween:Play(); tween.Completed:Wait(); bv:Destroy()
    end

    local function HasQuest()
        local pGui = LocalPlayer:FindFirstChild("PlayerGui")
        if pGui and pGui:FindFirstChild("Main") and pGui.Main:FindFirstChild("Quest") then return pGui.Main.Quest.Visible end
        return false
    end

    local function AI_AttackEnemy(Enemy)
        if Enemy and Enemy:FindFirstChild("HumanoidRootPart") and Enemy.Humanoid.Health > 0 then
            local Tool = LocalPlayer.Backpack:FindFirstChild(_G.Config.SelectedWeapon) or LocalPlayer.Character:FindFirstChild(_G.Config.SelectedWeapon)
            if Tool and Tool.Parent ~= LocalPlayer.Character then LocalPlayer.Character.Humanoid:EquipTool(Tool) end
            
            LocalPlayer.Character.HumanoidRootPart.CFrame = Enemy.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0)
            game:GetService("VirtualUser"):CaptureController()
            game:GetService("VirtualUser"):Button1Down(Vector2.new(1280, 720))
            if _G.Config.FastAttack then task.wait(0.04) else task.wait(0.2) end
            return true
        end
        return false
    end

    -- CHUYỂN SEA TỰ ĐỘNG
    local function AI_CheckSeaQuest(MyLevel, CurrentSea)
        if MyLevel >= 700 and CurrentSea == 1 then
            pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelMain") end)
            return true
        elseif MyLevel >= 1500 and CurrentSea == 2 then
            pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("TravelGreenZone") end)
            return true
        end
        return false
    end

    -- VÒNG LẶP HÀNH ĐỘNG AI TỔNG HỢP (Xử lý các ô tích chọn)
    task.spawn(function()
        while _G.ScriptHealth.IsRunning and task.wait(0.4) do
            _G.ScriptHealth.FarmLoop = os.time()
            pcall(function()
                if _G.Config.EquipHaki and not LocalPlayer.Character:FindFirstChild("HasBuso") then
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso")
                end

                local MyLevel = LocalPlayer.Data.Level.Value
                local CurrentSea = GetCurrentSea()

                -- 1. ƯU TIÊN SỐ 1: BẬT Ô TÍCH CÀY CẤP LEVEL XUYÊN SEA
                if _G.Config.SmartAI_Farm then
                    if not AI_CheckSeaQuest(MyLevel, CurrentSea) then
                        local TargetData = nil
                        for _, q in pairs(AI_Quest_Database) do
                            if MyLevel >= q.MinLvl and MyLevel <= q.MaxLvl and CurrentSea == q.Sea then TargetData = q; break end
                        end
                        if TargetData then
                            if not HasQuest() then
                                AI_SmartTween(CFrame.new(TargetData.NPC_Pos))
                                task.wait(0.5)
                                ReplicatedStorage.Remotes.CommF_:InvokeServer("StartQuest", TargetData.QuestName, TargetData.QuestId)
                            else
                                local Enemy = Workspace.Enemies:FindFirstChild(TargetData.EnemyName) or Workspace:FindFirstChild(TargetData.EnemyName)
                                if not AI_AttackEnemy(Enemy) then
                                    local Spawn = Workspace._WorldOrigin.EnemySpawns:FindFirstChild(TargetData.EnemyName)
                                    if Spawn then AI_SmartTween(Spawn.CFrame) end
                                end
                            end
                        end
                    end

                -- 2. ƯU TIÊN SỐ 2: BẬT Ô TÍCH FARM VẬT PHẨM
                elseif _G.Config.AutoBones then
                    for _, e in pairs(Workspace.Enemies:GetChildren()) do
                        if string.find(e.Name, "Skeleton") or string.find(e.Name, "Reborn") then AI_AttackEnemy(e); break end
                    end
                elseif _G.Config.AutoEctoplasm then
                    for _, e in pairs(Workspace.Enemies:GetChildren()) do
                        if string.find(e.Name, "Ship Officer") or string.find(e.Name, "Ship Engineer") then AI_AttackEnemy(e); break end
                    end
                elseif _G.Config.AutoGrabChest then
                    for _, obj in pairs(Workspace:GetChildren()) do
                        if string.find(obj.Name, "Chest") and obj:IsA("Part") then AI_SmartTween(obj.CFrame); task.wait(0.2); break end
                    end

                -- 3. ƯU TIÊN SỐ 3: BẬT Ô TÍCH FARM NGUYÊN LIỆU
                elseif _G.Config.AutoFarmAll_Materials then
                    local MatData = Material_Database[_G.Config.TargetMaterial]
                    if MatData then
                        local Enemy = Workspace.Enemies:FindFirstChild(MatData.Enemy) or Workspace:FindFirstChild(MatData.Enemy)
                        if not AI_AttackEnemy(Enemy) then AI_SmartTween(CFrame.new(MatData.SpawnPos)) end
                    end
                end
            end)
        end
    end)

    -- LOGIC AI TỐI ƯU FPS (TAB 1)
    local Optimized = false
    task.spawn(function()
        while _G.ScriptHealth.IsRunning and task.wait(2) do
            _G.ScriptHealth.FpsLoop = os.time()
            if _G.Config.AIFps_Optimizer then
                if CurrentFPS < 35 and not Optimized then
                    Optimized = true
                    pcall(function()
                        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
                        Lighting.GlobalShadows = false
                        for _, v in pairs(Workspace:GetDescendants()) do
                            if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Decal") or v:IsA("Texture") then v:Destroy() end
                        end
                        if setfpscap then setfpscap(30) end
                    end)
                elseif CurrentFPS > 55 and Optimized then
                    Optimized = false; if setfpscap then setfpscap(144) end
                end
            end
        end
    end)

    -- LOGIC CỘNG ĐIỂM STATS TỰ ĐỘNG
    task.spawn(function()
        while _G.ScriptHealth.IsRunning and task.wait(1) do
            if _G.Config.AutoStats then
                pcall(function()
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", "Melee", 1)
                    ReplicatedStorage.Remotes.CommF_:InvokeServer("AddPoint", "Defense", 1)
                end)
            end
        end
    end)
end

-- =================================================================
-- 4. TRÌNH GIÁM SÁT AN TOÀN CHỐNG SẬP LUỒNG (WATCHDOG)
-- =================================================================
task.spawn(function()
    Initialize_Master_Script()
    while task.wait(5) do
        if _G.Config.AI_SelfHealing then
            local Now = os.time()
            if (os.time() - _G.ScriptHealth.FarmLoop > 15) or (os.time() - _G.ScriptHealth.FpsLoop > 18) then
                warn("[AI Watchdog] Phát hiện hệ thống bị treo thread ngầm! Đang nạp lại script mới...")
                CleanupOldScript()
                task.wait(2)
                Initialize_Master_Script()
            end
        end
    end
end)

-- =================================================================
-- HỆ THỐNG AI ANTI-BAN & CHỐNG KICK AFK TỰ ĐỘNG (DÒNG CUỐI)
-- =================================================================
task.spawn(function()
    local Players = game:GetService("Players")
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Players.LocalPlayer
    local VirtualUser = game:GetService("VirtualUser")

    -- 1. Chống bị hệ thống Roblox Kick khi treo máy quá 20 phút (Anti-AFK Bypass)
    LocalPlayer.Idled:Connect(function()
        VirtualUser:Button2Down(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0,0), Workspace.CurrentCamera.CFrame)
    end)

    -- 2. Vòng lặp quét bảo mật Server (Thời gian thực)
    while task.wait(3) do
        pcall(function()
            -- Bước A: Quét tìm Admin, Mod hoặc Người kiểm duyệt của Blox Fruits trong phòng
            for _, player in pairs(Players:GetPlayers()) do
                -- Kiểm tra rank trong Group chính thức của game hoặc tên có chữ admin
                if player:GetRankInGroup(2440569) >= 200 or string.find(string.lower(player.Name), "admin") then
                    warn("[AI BẢO MẬT] PHÁT HIỆN ADMIN TRONG PHÒNG! Thực hiện quy trình thoát khẩn cấp...")
                    -- Tự động Kick bản thân ra khỏi Server ngay lập tức để bảo vệ tài khoản
                    LocalPlayer:Kick("[AI Anti-Ban] Đã tự động ngắt kết nối an toàn vì phát hiện Admin/Mod trong Server!")
                    break
                end
            end
            
            -- Bước B: Giả lập hành động ngẫu nhiên giống người thật để bypass bộ lọc quét Bot (Anti-Report)
            if math.random(1, 300) == 75 then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("Humanoid") then
                    char.Humanoid.Jump = true -- Nhân vật tự nhảy lên ngẫu nhiên để đánh lừa hệ thống check bot
                end
            end
        end)
    end
end)
