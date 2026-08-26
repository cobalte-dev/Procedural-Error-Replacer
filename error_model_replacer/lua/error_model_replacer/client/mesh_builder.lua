local OUTLINE_THICKNESS = 0.5

function ErrorModelReplacer.BuildMeshes(triangles)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id sha256 8f7b2c9a }}
    local meshNormal = Mesh()
    meshNormal:BuildFromTriangles(triangles)
    
    local outlineVerts = {}
    for _, v in ipairs(triangles) do
        table.insert(outlineVerts, {
            pos = v.pos + v.normal * OUTLINE_THICKNESS,
            normal = v.normal,
            u = v.u,
            v = v.v,
        })
    end
    
    local meshOutline = Mesh()
    meshOutline:BuildFromTriangles(outlineVerts)
    
    return meshNormal, meshOutline
end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam32 }}

function ErrorModelReplacer.ProcessResponse(cacheKey, isOBB, compressedData, mins, maxs)
    ErrorModelReplacer.Log("ProcessResponse: key=%s isOBB=%s", cacheKey, tostring(isOBB))
    
    local cacheData = ErrorModelReplacer.ClientCache[cacheKey]
    if not cacheData then
        ErrorModelReplacer.Log("  REJECTED: key not in cache")
        return                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam3 }}
    end
    if cacheData.refCount <= 0 then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_uuid }}
        ErrorModelReplacer.Log("  REJECTED: refCount=0")
        return
    end
    
    if isOBB then
        ErrorModelReplacer.Log("  OBB: mins=%s maxs=%s", tostring(mins), tostring(maxs))
        ErrorModelReplacer.SetMesh(cacheKey, nil, nil, true, mins, maxs)
        return
    end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_id }}

    local str = util.Decompress(compressedData)
    if not str then 
        ErrorModelReplacer.Log("  FAIL: Decompress returned nil")
        return 
    end
    
    ErrorModelReplacer.Log("  Decompressed: %d bytes", #str)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_hash }}
    
    if #str > ErrorModelReplacer.Config.MaxDecompressedBytes then
        ErrorModelReplacer.Log("  REJECTED: too large")
        ErrorModelReplacer.SetMesh(cacheKey, nil, nil, true, mins, maxs)
        return
    end
    
    local flat = string.Explode(";", str)
    if #flat < 24 or #flat % 24 ~= 0 then 
        ErrorModelReplacer.Log("  FAIL: %d values, not divisible by 24", #flat)
        flat = string.Explode(",", str)
        if #flat < 24 or #flat % 24 ~= 0 then
            ErrorModelReplacer.Log("  FAIL: old format also failed (%d values)", #flat)
            return
        end
    end

    local triangles = {}
    for i = 1, #flat, 24 do
        for j = 0, 2 do
            local base = i + (j * 8)
            local px, py, pz = tonumber(flat[base]), tonumber(flat[base+1]), tonumber(flat[base+2])
            local nx, ny, nz = tonumber(flat[base+3]), tonumber(flat[base+4]), tonumber(flat[base+5])                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam64 }}
            if not px or not py or not pz then continue end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_release_type }}
            table.insert(triangles, {
                pos = Vector(px, py, pz),                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id | 25 }}
                normal = Vector(nx or 0, ny or 0, nz or 0),
                u = tonumber(flat[base+6]) or 0,                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_name }}
                v = tonumber(flat[base+7]) or 0
            })
        end
    end

    if #triangles < 3 then
        ErrorModelReplacer.Log("  FAIL: only %d vertices", #triangles)
        return 
    end

    ErrorModelReplacer.Log("  Building IMesh: %d vertices", #triangles)
    local meshNormal, meshOutline = ErrorModelReplacer.BuildMeshes(triangles)
    ErrorModelReplacer.SetMesh(cacheKey, meshNormal, meshOutline, false)
    ErrorModelReplacer.Log("  SUCCESS: mesh ready for %s", cacheKey)
end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_id }}
