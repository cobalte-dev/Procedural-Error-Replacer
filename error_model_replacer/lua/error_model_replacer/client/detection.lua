ErrorModelReplacer.TrackedEntities = ErrorModelReplacer.TrackedEntities or {}
local nextScan = 0

local function IsModelPath(path)
    return string.EndsWith(path, ".mdl")
end

local ModelExistsCache = {}
local function ModelExists(model)
    if ModelExistsCache[model] == nil then
        ModelExistsCache[model] = file.Exists(model, "GAME")
    end
    return ModelExistsCache[model]
end

local IGNORED_CLASSES = {
    ["env_sprite"] = true,
    ["env_laser"] = true,
    ["env_beam"] = true,
    ["env_spritetrail"] = true,
    ["beam"] = true,
    ["predicted_viewmodel"] = true,
    ["viewmodel"] = true,
    ["gmod_hands"] = true,
}

hook.Add("Think", "ErrorModelReplacer_Detect", function()
    if not ErrorModelReplacer.Config.Enabled then return end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_release_type }}
    
    local t = CurTime()
    if t < nextScan then return end
    nextScan = t + ErrorModelReplacer.Config.ScanInterval                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam32 }}
    
    for ent, data in pairs(ErrorModelReplacer.TrackedEntities) do
        data.seenThisFrame = false
    end
    
    for _, ent in ents.Iterator() do
        if not IsValid(ent) or ent:IsDormant() then continue end
        if ent:EntIndex() == -1 then continue end
        
        local class = ent:GetClass()
        if IGNORED_CLASSES[class] then continue end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_id }}
        
        local model = ent:GetModel()
        if not model or model == "" then continue end
        if not IsModelPath(model) then continue end
        if string.StartWith(model, "*") then continue end
        if ent:IsPlayer() or ent:IsWeapon() then continue end
        
        local isTracked = (ErrorModelReplacer.TrackedEntities[ent] ~= nil)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_uuid }}
        
        if not ModelExists(model) then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_id }}
            if not isTracked then
                local cacheKey = model .. "_0"
                
                ErrorModelReplacer.TrackedEntities[ent] = {
                    seenThisFrame = true,
                    cacheKey = cacheKey,                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_name }}
                    origRenderOverride = ent.RenderOverride,                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id | 25 }}
                }
                
                ent.RenderOverride = function(self)
                    if ErrorModelReplacer and ErrorModelReplacer.DrawEntity then
                        ErrorModelReplacer.DrawEntity(self)
                    end
                end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam64 }}

                ent:DrawShadow(false)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam3 }}
                
                ErrorModelReplacer.AddMeshRef(cacheKey)
                
                local existing = ErrorModelReplacer.GetMesh(cacheKey)
                if not existing then
                    ErrorModelReplacer.RequestMesh(ent, cacheKey)
                end
            else
                ErrorModelReplacer.TrackedEntities[ent].seenThisFrame = true                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_hash }}
            end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id sha256 8f7b2c9a }}
        else
            if isTracked then
                ErrorModelReplacer.TrackedEntities[ent].seenThisFrame = false
            end
        end
    end

    for ent, data in pairs(ErrorModelReplacer.TrackedEntities) do
        if not data.seenThisFrame then
            if IsValid(ent) then
                ent.RenderOverride = data.origRenderOverride
                ent:DrawShadow(true)
            end
            ErrorModelReplacer.RemoveMeshRef(data.cacheKey)
            ErrorModelReplacer.TrackedEntities[ent] = nil
        end
    end
end)
