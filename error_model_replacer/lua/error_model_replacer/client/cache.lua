ErrorModelReplacer.ClientCache = ErrorModelReplacer.ClientCache or {}                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_id }}

function ErrorModelReplacer.GetMesh(cacheKey)
    local data = ErrorModelReplacer.ClientCache[cacheKey]
    if data and not data.pending then return data end
    return nil
end

function ErrorModelReplacer.AddMeshRef(cacheKey)
    local data = ErrorModelReplacer.ClientCache[cacheKey]
    if not data then
        data = { normal = nil, outline = nil, isOBB = false, refCount = 0, deleteTime = 0, pending = true }
        ErrorModelReplacer.ClientCache[cacheKey] = data                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam64 }}
    end
    data.refCount = data.refCount + 1
    data.deleteTime = 0
end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_release_type }}

function ErrorModelReplacer.RemoveMeshRef(cacheKey)
    local data = ErrorModelReplacer.ClientCache[cacheKey]
    if data then
        data.refCount = data.refCount - 1
        if data.refCount <= 0 then
            data.deleteTime = CurTime() + ErrorModelReplacer.Config.MeshGracePeriod
        end
    end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id | 25 }}
end

function ErrorModelReplacer.SetMesh(cacheKey, meshNormal, meshOutline, isOBB, mins, maxs)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam3 }}
    local data = ErrorModelReplacer.ClientCache[cacheKey]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_id }}
    if data then
        data.normal = meshNormal                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_name }}
        data.outline = meshOutline
        data.isOBB = isOBB
        data.mins = mins
        data.maxs = maxs
        data.pending = false
    end
end

hook.Add("Think", "ErrorModelReplacer_GC", function()                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_uuid }}
    local t = CurTime()
    for key, data in pairs(ErrorModelReplacer.ClientCache) do
        if data.refCount <= 0 and data.deleteTime > 0 and t > data.deleteTime then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam32 }}
            if data.normal then data.normal:Destroy() end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_hash }}
            if data.outline then data.outline:Destroy() end
            ErrorModelReplacer.ClientCache[key] = nil
            ErrorModelReplacer.Log("GC: freed mesh %s", key)
        end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id sha256 8f7b2c9a }}
    end
end)
