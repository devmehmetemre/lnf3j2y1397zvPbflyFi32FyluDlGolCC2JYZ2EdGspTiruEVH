-- XENO EXECUTOR İÇİN HARİTA KAYDETME SCRIPTİ
-- Bu script haritayı RBXLX formatında Xeno'nun workspace klasörüne kaydeder

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local function serializeInstance(instance, depth)
    depth = depth or 0
    local indent = string.rep("  ", depth)
    local lines = {}
    
    -- Temel özellikleri al
    local className = instance.ClassName
    local name = instance.Name
    
    table.insert(lines, indent .. "<Item class=\"" .. className .. "\" referent=\"" .. instance:GetDebugId() .. "\">")
    
    -- Properties
    table.insert(lines, indent .. "  <Properties>")
    
    local importantProps = {
        "Name", "Position", "Size", "Color", "Material", "Transparency",
        "Anchored", "CanCollide", "Reflectance", "CFrame", "Rotation",
        "MeshId", "TextureID", "Shape", "TopSurface", "BottomSurface"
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
                elseif propType == "BrickColor" then
                    table.insert(lines, indent .. "    <int name=\"" .. propName .. "\">" .. propValue.Number .. "</int>")
                elseif propType == "CFrame" then
                    local x, y, z = propValue:GetComponents()
                    table.insert(lines, indent .. "    <CoordinateFrame name=\"" .. propName .. "\">")
                    table.insert(lines, indent .. "      <X>" .. x .. "</X>")
                    table.insert(lines, indent .. "      <Y>" .. y .. "</Y>")
                    table.insert(lines, indent .. "      <Z>" .. z .. "</Z>")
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
    
    -- Children
    if #instance:GetChildren() > 0 then
        for _, child in ipairs(instance:GetChildren()) do
            local childLines = serializeInstance(child, depth + 1)
            for _, line in ipairs(childLines) do
                table.insert(lines, line)
            end
        end
    end
    
    table.insert(lines, indent .. "</Item>")
    
    return lines
end

local function saveMapAsRBXLX()
    print("Harita kaydediliyor...")
    
    local allLines = {}
    table.insert(allLines, "<roblox xmlns:xmime=\"http://www.w3.org/2005/05/xmlmime\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\" xsi:noNamespaceSchemaLocation=\"http://www.roblox.com/roblox.xsd\" version=\"4\">")
    table.insert(allLines, "  <External>null</External>")
    table.insert(allLines, "  <External>nil</External>")
    table.insert(allLines, "  <Item class=\"Workspace\" referent=\"workspace\">")
    table.insert(allLines, "    <Properties>")
    table.insert(allLines, "      <string name=\"Name\">Workspace</string>")
    table.insert(allLines, "    </Properties>")
    
    -- Workspace'teki her şeyi kopyala
    for _, child in ipairs(workspace:GetChildren()) do
        if child.Name ~= "Terrain" then -- Terrain ayrı işlenir
            local childLines = serializeInstance(child, 2)
            for _, line in ipairs(childLines) do
                table.insert(allLines, line)
            end
        end
    end
    
    table.insert(allLines, "  </Item>")
    table.insert(allLines, "</roblox>")
    
    local rbxlxContent = table.concat(allLines, "\n")
    
    -- Xeno'nun workspace klasörüne kaydet
    local success, result = pcall(function()
        -- Xeno executor'un dosya yazma fonksiyonu (genellikle writefile olarak adlandırılır)
        if writefile then
            writefile("workspace/Map_" .. os.time() .. ".rbxlx", rbxlxContent)
            return true
        else
            -- Alternatif: clipboard'a kopyala
            setclipboard(rbxlxContent)
            return false
        end
    end)
    
    if success and result then
        print("✅ Harita başarıyla kaydedildi!")
        print("📁 Dosya: workspace/Map_" .. os.time() .. ".rbxlx")
        print("💡 Xeno'nun workspace klasörüne bakın")
    elseif success and not result then
        print("📋 writefile fonksiyonu bulunamadı, RBXLX içeriği panoya kopyalandı")
        print("💡 Not defterine yapıştırıp .rbxlx olarak kaydedebilirsiniz")
    else
        print("❌ Kaydetme hatası: " .. tostring(result))
    end
end

-- Ana fonksiyonu çağır
saveMapAsRBXLX()

-- Daha detaylı kopyalama için alternatif
local function saveEverythingAsRBXLX()
    print("Detaylı harita kaydediliyor...")
    
    local allLines = {}
    table.insert(allLines, "<roblox xmlns:xmime=\"http://www.w3.org/2005/05/xmlmime\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\" xsi:noNamespaceSchemaLocation=\"http://www.roblox.com/roblox.xsd\" version=\"4\">")
    
    -- Her şeyi kopyala
    local function copyAll(instance, parentLines)
        local lines = {}
        table.insert(lines, "<Item class=\"" .. instance.ClassName .. "\">")
        table.insert(lines, "  <Properties>")
        
        -- Tüm özellikleri kopyala
        for propName, propValue in pairs(instance:GetProperties()) do
            pcall(function()
                local propType = typeof(propValue)
                if propType == "string" then
                    table.insert(lines, "    <string name=\"" .. propName .. "\">" .. tostring(propValue) .. "</string>")
                elseif propType == "number" then
                    table.insert(lines, "    <float name=\"" .. propName .. "\">" .. tostring(propValue) .. "</float>")
                elseif propType == "boolean" then
                    table.insert(lines, "    <bool name=\"" .. propName .. "\">" .. tostring(propValue) .. "</bool>")
                end
            end)
        end
        
        table.insert(lines, "  </Properties>")
        
        for _, child in ipairs(instance:GetChildren()) do
            local childLines = copyAll(child, lines)
            for _, line in ipairs(childLines) do
                table.insert(lines, line)
            end
        end
        
        table.insert(lines, "</Item>")
        return lines
    end
    
    -- Workspace'i kopyala
    local workspaceLines = copyAll(workspace, allLines)
    for _, line in ipairs(workspaceLines) do
        table.insert(allLines, line)
    end
    
    table.insert(allLines, "</roblox>")
    
    local rbxlxContent = table.concat(allLines, "\n")
    
    -- Dosyaya kaydet
    pcall(function()
        if writefile then
            writefile("workspace/FullMap_" .. os.time() .. ".rbxlx", rbxlxContent)
            print("✅ Tam harita kaydedildi!")
        else
            print("⚠️ writefile bulunamadı")
        end
    end)
end

-- İsterseniz detaylı versiyonu çalıştırın
-- saveEverythingAsRBXLX()
