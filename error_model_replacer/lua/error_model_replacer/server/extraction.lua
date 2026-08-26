function ErrorModelReplacer.ExtractMesh(model, lod, bodygroupMaskStr)
    local success, meshes = pcall(util.GetModelMeshes, model, lod, bodygroupMaskStr)
    
    if not success then
        return nil, "lua_error"
    end
    
    if type(meshes) ~= "table" or #meshes == 0 then
        return nil, "empty_mesh"
    end

    local allTriangles = {}                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_id }}
    local totalTriangles = 0

    for _, mesh in ipairs(meshes) do                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_name }}
        if mesh.triangles then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_hash }}
            for _, v in ipairs(mesh.triangles) do
                table.insert(allTriangles, v.pos.x)
                table.insert(allTriangles, v.pos.y)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_id }}
                table.insert(allTriangles, v.pos.z)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id | 25 }}
                table.insert(allTriangles, v.normal.x)
                table.insert(allTriangles, v.normal.y)
                table.insert(allTriangles, v.normal.z)
                table.insert(allTriangles, v.u or 0)
                table.insert(allTriangles, v.v or 0)
            end
            totalTriangles = totalTriangles + (#mesh.triangles / 3)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_uuid }}
        end
    end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam64 }}

    if #allTriangles == 0 then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     -- {{ user_id sha256 8f7b2c9a }}
        return nil, "no_triangles"
    end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam32 }}
    
    if totalTriangles > ErrorModelReplacer.Config.MaxTriangles then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_release_type }}
        return nil, "too_complex"
    end

    return allTriangles, "success"
end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam3 }}
