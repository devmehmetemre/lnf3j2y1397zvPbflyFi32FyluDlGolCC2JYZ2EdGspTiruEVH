-- EKRANDA CANLI İLERLEME GÖSTERGELİ HARİTA KOPYALAMA
-- Xeno için - Konsol gerektirmez

local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Ekran GUI'si oluştur
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MapCopierGUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Ana çerçeve
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 400, 0, 250)
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -125)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui

-- Köşe yuvarlama
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

-- Başlık
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.Position = UDim2.new(0, 0, 0, 10)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🗺️ HARİTA KOPYALANIYOR"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 20
titleLabel.Parent = mainFrame

-- Durum metni
local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "Status"
statusLabel.Size = UDim2.new(1, -40, 0, 60)
statusLabel.Position = UDim2.new(0, 20, 0, 55)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Başlatılıyor..."
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 14
statusLabel.TextWrapped = true
statusLabel.Parent = mainFrame

-- Sayaç
local counterLabel = Instance.new("TextLabel")
counterLabel.Name = "Counter"
counterLabel.Size = UDim2.new(1, -40, 0, 40)
counterLabel.Position = UDim2.new(0, 20, 0, 115)
counterLabel.BackgroundTransparency = 1
counterLabel.Text = "0 / 0"
counterLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
counterLabel.Font = Enum.Font.GothamBold
counterLabel.TextSize = 24
counterLabel.Parent = mainFrame

-- İlerleme çubuğu arka plan
local progressBg = Instance.new("Frame")
progressBg.Name = "ProgressBg"
progressBg.Size = UDim2.new(1, -40, 0, 30)
progressBg.Position = UDim2.new(0, 20, 0, 155)
progressBg.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
progressBg.BorderSizePixel = 0
progressBg.Parent = mainFrame

local progressCorner = Instance.new("UICorner")
progressCorner.CornerRadius = UDim.new(0, 15)
progressCorner.Parent = progressBg

-- İlerleme çubuğu dolgu
local progressFill = Instance.new("Frame")
progressFill.Name = "ProgressFill"
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
progressFill.BorderSizePixel = 0
progressFill.Parent = progressBg

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 15)
fillCorner.Parent = progressFill

-- Yüzde etiketi
local percentLabel = Instance.new("TextLabel")
percentLabel.Name = "Percent"
percentLabel.Size = UDim2.new(1, -40, 0, 30)
percentLabel.Position = UDim2.new(0, 20, 0, 155)
percentLabel.BackgroundTransparency = 1
percentLabel.Text = "%0"
percentLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
percentLabel.Font = Enum.Font.GothamBold
percentLabel.TextSize = 16
percentLabel.Parent = mainFrame

-- Nesne sayacı
local objectCounter = Instance.new("TextLabel")
objectCounter.Name = "ObjectCounter"
objectCounter.Size = UDim2.new(1, -40, 0, 25)
objectCounter.Position = UDim2.new(0, 20, 0, 195)
objectCounter.BackgroundTransparency = 1
objectCounter.Text = "Nesneler: 0"
objectCounter.TextColor3 = Color3.fromRGB(150, 150, 150)
objectCounter.Font = Enum.Font.Gotham
objectCounter.TextSize = 12
objectCounter.Parent = mainFrame

-- Tamamlandı etiketi
local doneLabel = Instance.new("TextLabel")
doneLabel.Name = "DoneLabel"
doneLabel.Size = UDim2.new(1, -40, 0, 25)
doneLabel.Position = UDim2.new(0, 20, 0, 220)
doneLabel.BackgroundTransparency = 1
doneLabel.Text = ""
doneLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
doneLabel.Font = Enum.Font.GothamBold
doneLabel.TextSize = 14
doneLabel.Visible = false
doneLabel.Parent = mainFrame

-- İstatistikler
local stats = {
    currentObject = 0,
    totalObjects = 0,
    copiedParts = 0,
    copiedModels = 0,
    copiedScripts = 0,
    copiedSounds = 0,
    copiedOthers = 0,
    errors = 0
}

-- UI güncelleme fonksiyonu
local function updateUI(current, total)
    local percent = total > 0 and math.floor((current / total) * 100) or 0
    
    -- Sayaç güncelle
    counterLabel.Text = current .. " / " .. total
    
    -- İlerleme çubuğunu güncelle
    local barWidth = 360 -- Toplam genişlik
    local fillWidth = math.floor((percent / 100) * barWidth)
    progressFill.Size = UDim2.new(0, fillWidth, 1, 0)
    
    -- Yüzde güncelle
    percentLabel.Text = "%" .. percent
    
    -- Renk değişimi
    if percent < 30 then
        progressFill.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    elseif percent < 70 then
        progressFill.BackgroundColor3 = Color3.fromRGB(255, 200, 0)
    else
        progressFill.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
    end
    
    -- Nesne sayacı güncelle
    objectCounter.Text = "Parçalar: " .. stats.copiedParts .. 
                        " | Modeller: " .. stats.copiedModels .. 
                        " | Scriptler: " .. stats.copiedScripts
    
    -- Durum mesajı
    if percent < 100 then
        statusLabel.Text = "Kopyalanıyor: " .. current .. ". nesne işleniyor..."
    else
        statusLabel.Text = "Kopyalama tamamlandı!"
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
    end
end

-- RBXLX serileştirme
local function serializeInstance(instance, depth)
    depth = depth or 0
    local indent = string.rep("  ", depth)
    local lines = {}
    
    -- İstatistik güncelle
    stats.currentObject = stats.currentObject + 1
    
    if instance:IsA("BasePart") then
        stats.copiedParts = stats.copiedParts + 1
    elseif instance:IsA("Model") then
        stats.copiedModels = stats.copiedModels + 1
    elseif instance:IsA("Script") or instance:IsA("LocalScript") or instance:IsA("ModuleScript") then
        stats.copiedScripts = stats.copiedScripts + 1
    elseif instance:IsA("Sound") then
        stats.copiedSounds = stats.copiedSounds + 1
    else
        stats.copiedOthers = stats.copiedOthers + 1
    end
    
    -- UI'ı güncelle (her 10 nesnede bir)
    if stats.currentObject % 10 == 0 then
        updateUI(stats.currentObject, stats.totalObjects)
        task.wait() -- UI'ın güncellenmesi için kısa bekleme
    end
    
    pcall(function()
        local className = instance.ClassName
        local name = instance.Name
        
        table.insert(lines, indent .. "<Item class=\"" .. className .. "\" referent=\"" .. instance:GetDebugId() .. "\">")
        
        table.insert(lines, indent .. "  <Properties>")
        
        local importantProps = {
            "Name", "Position", "Size", "Color", "Material", "Transparency",
            "Anchored", "CanCollide", "Reflectance", "CFrame", "Rotation",
            "MeshId", "TextureID", "Shape"
        }
        
        for _, propName in ipairs(importantProps) do
            pcall(function()
                local propValue = instance[propName]
                if propValue ~= nil then
                    local propType = typeof(propValue)
                    
                    if propType == "string" then
                        table.insert(lines, indent .. "    <string name=\"" .. propName .. "\">" .. tostring(propValue) .. "</string>")
                    elseif propType == "number" then
                        table.insert(lines, indent .. "    <float name=\"" .. propName .. "\">" .. tostring(propValue) .. "</float>")
                    elseif propType == "boolean" then
                        table.insert(lines, indent .. "    <bool name=\"" .. propName .. "\">" .. tostring(propValue) .. "</bool>")
                    elseif propType == "Vector3" then
                        table.insert(lines, indent .. "    <Vector3 name=\"" .. propName .. "\">")
                        table.insert(lines, indent .. "      <X>" .. propValue.X .. "</X>")
                        table.insert(lines, indent .. "      <Y>" .. propValue.Y .. "</Y>")
                        table.insert(lines, indent .. "      <Z>" .. propValue.Z .. "</Z>")
                        table.insert(lines, indent .. "    </Vector3>")
                    elseif propType == "Color3" then
                        table.insert(lines, indent .. "    <Color3 name=\"" .. propName .. "\">" .. tostring(propValue) .. "</Color3>")
                    elseif propType == "CFrame" then
                        table.insert(lines, indent .. "    <CoordinateFrame name=\"" .. propName .. "\">")
                        table.insert(lines, indent .. "      <X>" .. propValue.X .. "</X>")
                        table.insert(lines, indent .. "      <Y>" .. propValue.Y .. "</Y>")
                        table.insert(lines, indent .. "      <Z>" .. propValue.Z .. "</Z>")
                        table.insert(lines, indent .. "      <R00>" .. propValue.RightVector.X .. "</R00>")
                        table.insert(lines, indent .. "      <R01>" .. propValue.RightVector.Y .. "</R01>")
                        table.insert(lines, indent .. "      <R02>" .. propValue.RightVector.Z .. "</R02>")
                        table.insert(lines, indent .. "      <R10>" .. propValue.UpVector.X .. "</R10>")
                        table.insert(lines, indent .. "      <R11>" .. propValue.UpVector.Y .. "</R11>")
                        table.insert(lines, indent .. "      <R12>" .. propValue.UpVector.Z .. "</R12>")
                        table.insert(lines, indent .. "      <R20>" .. propValue.LookVector.X .. "</R20>")
                        table.insert(lines, indent .. "      <R21>" .. propValue.LookVector.Y .. "</R21>")
                        table.insert(lines, indent .. "      <R22>" .. propValue.LookVector.Z .. "</R22>")
                        table.insert(lines, indent .. "    </CoordinateFrame>")
                    end
                end
            end)
        end
        
        table.insert(lines, indent .. "  </Properties>")
        
        if #instance:GetChildren() > 0 then
            for _, child in ipairs(instance:GetChildren()) do
                local childLines = serializeInstance(child, depth + 1)
                for _, line in ipairs(childLines) do
                    table.insert(lines, line)
                end
            end
        end
        
        table.insert(lines, indent .. "</Item>")
    end)
    
    return lines
end

-- Ana kopyalama fonksiyonu
local function startCopying()
    -- Toplam nesne sayısını hesapla
    stats.totalObjects = #workspace:GetDescendants()
    
    updateUI(0, stats.totalObjects)
    statusLabel.Text = "Nesneler sayılıyor..."
    task.wait(1)
    
    local allLines = {}
    table.insert(allLines, "<roblox xmlns:xmime=\"http://www.w3.org/2005/05/xmlmime\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\" xsi:noNamespaceSchemaLocation=\"http://www.roblox.com/roblox.xsd\" version=\"4\">")
    table.insert(allLines, "  <External>null</External>")
    table.insert(allLines, "  <External>nil</External>")
    table.insert(allLines, "  <Item class=\"Workspace\" referent=\"workspace\">")
    table.insert(allLines, "    <Properties>")
    table.insert(allLines, "      <string name=\"Name\">Workspace</string>")
    table.insert(allLines, "    </Properties>")
    
    statusLabel.Text = "Kopyalama başlıyor..."
    task.wait(0.5)
    
    -- Workspace'teki her şeyi kopyala
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name ~= "Terrain" then
            local childLines = serializeInstance(child, 2)
            for _, line in ipairs(childLines) do
                table.insert(allLines, line)
            end
        end
    end
    
    table.insert(allLines, "  </Item>")
    table.insert(allLines, "</roblox>")
    
    local rbxlxContent = table.concat(allLines, "\n")
    
    -- Kaydetme
    statusLabel.Text = "Dosya kaydediliyor..."
    updateUI(stats.totalObjects, stats.totalObjects)
    task.wait(1)
    
    local success, result = pcall(function()
        if writefile then
            local fileName = "workspace/Map_" .. os.time() .. ".rbxlx"
            writefile(fileName, rbxlxContent)
            return fileName
        else
            setclipboard(rbxlxContent)
            return nil
        end
    end)
    
    if success and result then
        statusLabel.Text = "✅ BAŞARIYLA KAYDEDİLDİ!"
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        doneLabel.Text = "📁 " .. result
        doneLabel.Visible = true
    elseif success and not result then
        statusLabel.Text = "📋 Panoya kopyalandı!"
        doneLabel.Text = "Not defterine yapıştırın"
        doneLabel.Visible = true
    else
        statusLabel.Text = "❌ HATA: " .. tostring(result)
        statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
    end
    
    -- Son istatistikleri göster
    objectCounter.Text = "✅ Parçalar: " .. stats.copiedParts .. 
                        " | Modeller: " .. stats.copiedModels .. 
                        " | Scriptler: " .. stats.copiedScripts ..
                        " | Sesler: " .. stats.copiedSounds
    
    -- 5 saniye sonra GUI'yi kapat
    task.wait(5)
    screenGui:Destroy()
end

-- Başlat
task.spawn(startCopying)
