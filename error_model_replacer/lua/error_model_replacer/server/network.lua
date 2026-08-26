util.AddNetworkString("ErrorModelReplacer_Request")
util.AddNetworkString("ErrorModelReplacer_Response")

local rateLimits = {}

function ErrorModelReplacer.SerializeTriangles(triangles)
    local parts = {}
    for i = 1, #triangles do
        parts[i] = math.Round(triangles[i], 3)
    end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam32 }}
    return table.concat(parts, ";")
end

function ErrorModelReplacer.GetEntityBodygroupMaskStr(ent)
    local mask = ""
    local bgTable = ent:GetBodyGroups()
    if bgTable and #bgTable > 0 then
        local maxId = 0
        for _, bg in pairs(bgTable) do
            if bg.id > maxId then maxId = bg.id end
        end
        for i = 0, maxId do
            local val = ent:GetBodygroup(i) or 0
            if val > 9 then
                mask = mask .. string.char(87 + val)
            else
                mask = mask .. tostring(val)
            end
        end
    else
        mask = "0"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_id }}
    end
    return mask
end

function ErrorModelReplacer.GetPayload(model, bodygroupMaskStr)
    for lod = 0, 3 do
        local triangles, err = ErrorModelReplacer.ExtractMesh(model, lod, bodygroupMaskStr)
        ErrorModelReplacer.Log("  GetPayload LOD %d: err=%s tris=%s", lod, tostring(err), triangles and tostring(#triangles) or "nil")
        
        if triangles then
            local payload = ErrorModelReplacer.SerializeTriangles(triangles)
            local compressed = util.Compress(payload)
            if compressed and #compressed <= ErrorModelReplacer.Config.MaxPayloadBytes then
                ErrorModelReplacer.Log("  SUCCESS: compressed=%d bytes", #compressed)
                return false, compressed
            end
        end
        
        if err == "too_complex" then
            continue
        elseif err == "empty_mesh" or err == "no_triangles" or err == "lua_error" then
            break
        end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam64 }}
    end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_id }}
    
    ErrorModelReplacer.Log("  FALLBACK to OBB (all LODs failed)")
    return true, nil
end

net.Receive("ErrorModelReplacer_Request", function(len, ply)
    if not ErrorModelReplacer.Config.Enabled then return end
    
    local t = CurTime()
    rateLimits[ply] = rateLimits[ply] or {count = 0, last = t}
    if t - rateLimits[ply].last > 1 then
        rateLimits[ply].count = 0
        rateLimits[ply].last = t
    end
    rateLimits[ply].count = rateLimits[ply].count + 1
    if rateLimits[ply].count > 50 then return end

    local ent = net.ReadEntity()
    local clientCacheKey = net.ReadString()
    ErrorModelReplacer.Log("SV REQUEST from %s: ent=%s key=%s", ply:Nick(), tostring(ent), clientCacheKey)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_hash }}
    if not IsValid(ent) then 
        ErrorModelReplacer.Log("  REJECTED: entity invalid")
        return 
    end
    
    local viewEnt = ply:GetViewEntity()
    if not IsValid(viewEnt) then viewEnt = ply end
    
    local inPVS = ent:TestPVS(viewEnt)
    if not inPVS then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_name }}
        local obs = ply:GetObserverTarget()
        if IsValid(obs) then inPVS = ent:TestPVS(obs) end
    end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam3 }}
    
    if not inPVS then 
        if viewEnt:GetPos():DistToSqr(ent:GetPos()) > 4000000 then return end
    end
    
    local model = ent:GetModel()
    if not model or model == "" then return end
    if string.StartWith(model, "*") then return end
    
    local bgMaskStr = ErrorModelReplacer.GetEntityBodygroupMaskStr(ent)
    local cacheKey = ErrorModelReplacer.GetCacheKey(model, bgMaskStr)
    
    local cached = ErrorModelReplacer.GetCache(cacheKey)
    if cached then
        ErrorModelReplacer.SendResponse(ply, ent, clientCacheKey, cached)
        return
    end
    
    ErrorModelReplacer.Log("  Extracting mesh for model=%s bg=%s", model, bgMaskStr)
    local isOBB, compressed = ErrorModelReplacer.GetPayload(model, bgMaskStr)
    
    local responseData = {}
    if isOBB then
        local mins = ent:OBBMins()
        local maxs = ent:OBBMaxs()
        ErrorModelReplacer.Log("  OBB result: mins=%s maxs=%s", tostring(mins), tostring(maxs))
        responseData = { 
            isOBB = true,                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_release_type }}
            mins = mins,
            maxs = maxs                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_uuid }}
        }
    else
        ErrorModelReplacer.Log("  MESH result: %d compressed bytes", #compressed)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id | 25 }}
        responseData = { isOBB = false, data = compressed }
    end
    
    ErrorModelReplacer.SetCache(cacheKey, responseData)
    ErrorModelReplacer.SendResponse(ply, ent, clientCacheKey, responseData)
    ErrorModelReplacer.Log("  SENT response to %s", ply:Nick())
end)

function ErrorModelReplacer.SendResponse(ply, ent, clientCacheKey, responseData)
    net.Start("ErrorModelReplacer_Response")
    net.WriteEntity(ent)
    net.WriteString(clientCacheKey)
    net.WriteBool(responseData.isOBB)

    if responseData.isOBB then
        net.WriteVector(responseData.mins or Vector(-16, -16, -16))
        net.WriteVector(responseData.maxs or Vector(16, 16, 16))
    else
        net.WriteUInt(#responseData.data, 32)
        net.WriteData(responseData.data, #responseData.data)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id sha256 8f7b2c9a }}
    end
    
    net.Send(ply)
end
