-- TAM OYUN HARİTA KOPYALAMA SİSTEMİ
-- Bu script workspace'teki HER ŞEYİ kopyalar

local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MapCopier = {}

-- Ana kopyalama fonksiyonu
function MapCopier.CopyEverything()
    local mapData = {
        Parts = {},
        Models = {},
        Scripts = {},
        Meshes = {},
        Textures = {},
        Sounds = {},
        UIs = {},
        Lights = {},
        Effects = {},
        Constraints = {},
        Joints = {},
        Terrain = {},
        Settings = {}
    }
    
    -- Workspace'teki her şeyi tara
    for _, descendant in pairs(workspace:GetDescendants()) do
        
        -- Parçaları kopyala
        if descendant:IsA("BasePart") then
            local partData = {
                Name = descendant.Name,
                ClassName = descendant.ClassName,
                Position = {descendant.Position.X, descendant.Position.Y, descendant.Position.Z},
                Size = {descendant.Size.X, descendant.Size.Y, descendant.Size.Z},
                Rotation = {descendant.Rotation.X, descendant.Rotation.Y, descendant.Rotation.Z},
                Color = descendant.Color,
                Material = descendant.Material,
                Transparency = descendant.Transparency,
                Reflectance = descendant.Reflectance,
                Anchored = descendant.Anchored,
                CanCollide = descendant.CanCollide,
                Massless = descendant.Massless,
                CustomPhysicalProperties = descendant.CustomPhysicalProperties,
                Shape = descendant.Shape
            }
            
            -- Mesh varsa ekle
            if descendant:IsA("MeshPart") then
                partData.MeshId = descendant.MeshId
                partData.TextureID = descendant.TextureID
            end
            
            -- Neon varsa ekle
            if descendant:IsA("Part") and descendant:FindFirstChild("Neon") then
                partData.NeonColor = descendant.Neon.Color
                partData.NeonEnabled = descendant.Neon.Enabled
            end
            
            table.insert(mapData.Parts, partData)
        end
        
        -- Modelleri kopyala
        if descendant:IsA("Model") then
            local modelData = {
                Name = descendant.Name,
                PrimaryPart = descendant.PrimaryPart and descendant.PrimaryPart.Name or nil,
                WorldPivot = descendant.WorldPivot
            }
            table.insert(mapData.Models, modelData)
        end
        
        -- Scriptleri kopyala
        if descendant:IsA("Script") or descendant:IsA("LocalScript") or descendant:IsA("ModuleScript") then
            local scriptData = {
                Name = descendant.Name,
                ClassName = descendant.ClassName,
                Source = descendant.Source,
                Disabled = descendant.Disabled,
                RunContext = descendant:IsA("Script") and descendant.RunContext or nil
            }
            table.insert(mapData.Scripts, scriptData)
        end
        
        -- Sesleri kopyala
        if descendant:IsA("Sound") then
            local soundData = {
                Name = descendant.Name,
                SoundId = descendant.SoundId,
                Volume = descendant.Volume,
                Pitch = descendant.Pitch,
                Looped = descendant.Looped,
                PlaybackSpeed = descendant.PlaybackSpeed,
                TimePosition = descendant.TimePosition
            }
            table.insert(mapData.Sounds, soundData)
        end
        
        -- Işıkları kopyala
        if descendant:IsA("Light") then
            local lightData = {
                Name = descendant.Name,
                ClassName = descendant.ClassName,
                Color = descendant.Color,
                Brightness = descendant.Brightness,
                Range = descendant.Range,
                Angle = descendant:IsA("SpotLight") and descendant.Angle or nil,
                Face = descendant:IsA("SurfaceLight") and descendant.Face or nil,
                Shadows = descendant.Shadows
            }
            table.insert(mapData.Lights, lightData)
        end
        
        -- Efektleri kopyala
        if descendant:IsA("ParticleEmitter") or descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("Fire") or descendant:IsA("Smoke") or descendant:IsA("Sparkles") then
            local effectData = {
                Name = descendant.Name,
                ClassName = descendant.ClassName,
                Parent = descendant.Parent.Name,
                Properties = {}
            }
            
            for prop, value in pairs(descendant:GetProperties()) do
                if typeof(value) == "string" or typeof(value) == "number" or typeof(value) == "boolean" then
                    effectData.Properties[prop] = value
                end
            end
            
            table.insert(mapData.Effects, effectData)
        end
        
        -- UI elementlerini kopyala
        if descendant:IsA("ScreenGui") or descendant:IsA("SurfaceGui") or descendant:IsA("BillboardGui") then
            local uiData = {
                Name = descendant.Name,
                ClassName = descendant.ClassName,
                Parent = descendant.Parent.Name,
                Properties = {}
            }
            
            for prop, value in pairs(descendant:GetProperties()) do
                if typeof(value) == "string" or typeof(value) == "number" or typeof(value) == "boolean" then
                    uiData.Properties[prop] = value
                end
            end
            
            table.insert(mapData.UIs, uiData)
        end
        
        -- Jointleri kopyala
        if descendant:IsA("JointInstance") then
            local jointData = {
                Name = descendant.Name,
                ClassName = descendant.ClassName,
                Part0 = descendant.Part0 and descendant.Part0.Name or nil,
                Part1 = descendant.Part1 and descendant.Part1.Name or nil,
                C0 = descendant.C0,
                C1 = descendant.C1
            }
            table.insert(mapData.Joints, jointData)
        end
        
        -- Constraintleri kopyala
        if descendant:IsA("Constraint") then
            local constraintData = {
                Name = descendant.Name,
                ClassName = descendant.ClassName,
                Attachment0 = descendant.Attachment0 and descendant.Attachment0.Name or nil,
                Attachment1 = descendant.Attachment1 and descendant.Attachment1.Name or nil,
                Enabled = descendant.Enabled
            }
            table.insert(mapData.Constraints, constraintData)
        end
    end
    
    -- Terrain kopyala
    if workspace.Terrain then
        local terrainRegion = workspace.Terrain:CopyRegion(workspace.Terrain.MaxExtents)
        mapData.Terrain = terrainRegion
    end
    
    return mapData
end

-- Kopyalanan haritayı yükleme fonksiyonu
function MapCopier.LoadMap(mapData, targetParent)
    targetParent = targetParent or workspace
    
    local newMap = Instance.new("Folder")
    newMap.Name = "KopyalananHarita_" .. os.time()
    newMap.Parent = targetParent
    
    -- Parçaları oluştur
    for _, partData in ipairs(mapData.Parts) do
        local newPart = Instance.new(partData.ClassName)
        newPart.Name = partData.Name
        newPart.Position = Vector3.new(partData.Position[1], partData.Position[2], partData.Position[3])
        newPart.Size = Vector3.new(partData.Size[1], partData.Size[2], partData.Size[3])
        newPart.Rotation = Vector3.new(partData.Rotation[1], partData.Rotation[2], partData.Rotation[3])
        newPart.Color = partData.Color
        newPart.Material = partData.Material
        newPart.Transparency = partData.Transparency
        newPart.Reflectance = partData.Reflectance
        newPart.Anchored = partData.Anchored
        newPart.CanCollide = partData.CanCollide
        newPart.Massless = partData.Massless
        
        if partData.MeshId and newPart:IsA("MeshPart") then
            newPart.MeshId = partData.MeshId
            newPart.TextureID = partData.TextureID
        end
        
        newPart.Parent = newMap
    end
    
    -- Scriptleri oluştur
    for _, scriptData in ipairs(mapData.Scripts) do
        local newScript = Instance.new(scriptData.ClassName)
        newScript.Name = scriptData.Name
        newScript.Source = scriptData.Source
        newScript.Disabled = scriptData.Disabled
        if scriptData.RunContext and newScript:IsA("Script") then
            newScript.RunContext = scriptData.RunContext
        end
        newScript.Parent = newMap
    end
    
    -- Sesleri oluştur
    for _, soundData in ipairs(mapData.Sounds) do
        local newSound = Instance.new("Sound")
        newSound.Name = soundData.Name
        newSound.SoundId = soundData.SoundId
        newSound.Volume = soundData.Volume
        newSound.Pitch = soundData.Pitch
        newSound.Looped = soundData.Looped
        newSound.PlaybackSpeed = soundData.PlaybackSpeed
        newSound.Parent = newMap
    end
    
    -- Işıkları oluştur
    for _, lightData in ipairs(mapData.Lights) do
        local newLight = Instance.new(lightData.ClassName)
        newLight.Name = lightData.Name
        newLight.Color = lightData.Color
        newLight.Brightness = lightData.Brightness
        newLight.Range = lightData.Range
        newLight.Shadows = lightData.Shadows
        if lightData.Angle and newLight:IsA("SpotLight") then
            newLight.Angle = lightData.Angle
        end
        if lightData.Face and newLight:IsA("SurfaceLight") then
            newLight.Face = lightData.Face
        end
        newLight.Parent = newMap
    end
    
    -- Efektleri oluştur
    for _, effectData in ipairs(mapData.Effects) do
        local newEffect = Instance.new(effectData.ClassName)
        newEffect.Name = effectData.Name
        for prop, value in pairs(effectData.Properties) do
            pcall(function()
                newEffect[prop] = value
            end)
        end
        newEffect.Parent = newMap
    end
    
    print("Harita başarıyla kopyalandı ve yüklendi!")
    return newMap
end

-- Ana kopyalama ve kaydetme fonksiyonu
function MapCopier.SaveToServer()
    local mapData = MapCopier.CopyEverything()
    
    -- JSON olarak kaydet
    local jsonData = HttpService:JSONEncode(mapData)
    
    local dataStore = Instance.new("StringValue")
    dataStore.Name = "MapData_" .. os.time()
    dataStore.Value = jsonData
    dataStore.Parent = ServerStorage
    
    print("Harita verisi ServerStorage'a kaydedildi!")
    return dataStore
end

-- Anında kopyalama fonksiyonu
function MapCopier.InstantCopy()
    local mapData = MapCopier.CopyEverything()
    return MapCopier.LoadMap(mapData)
end

-- Scripti çalıştır
MapCopier.InstantCopy()
-- MapCopier.SaveToServer() -- İsterseniz bu satırı açın

return MapCopier
