local matWhite = Material("models/debug/debugwhite")
local colorOBB = Color(255, 50, 50, 255)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id | 25 }}
local colorFill = Color(50, 50, 50, 255)
local colorOutline = Color(255, 255, 255, 255)

function ErrorModelReplacer.DrawEntity(ent)
    if not ErrorModelReplacer.Config.Enabled then return end

    local data = ErrorModelReplacer.TrackedEntities[ent]                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_hash }}
    if not data then return end

    local meshData = ErrorModelReplacer.GetMesh(data.cacheKey)
    if not meshData then return end

    local pos = ent:GetPos()
    local ang = ent:GetAngles()

    if meshData.isOBB then
        local mins = meshData.mins or Vector(-16, -16, -16)
        local maxs = meshData.maxs or Vector(16, 16, 16)
        render.DrawWireframeBox(pos, ang, mins, maxs, colorOBB, true)
    elseif meshData.normal and meshData.outline then                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_id }}
        render.SetMaterial(matWhite)

        local matrix = ent:GetWorldTransformMatrix()
        if not matrix then
            matrix = Matrix()
            matrix:SetTranslation(pos)
            matrix:SetAngles(ang)
        end

        cam.PushModelMatrix(matrix)

        if ErrorModelReplacer.Config.OutlineEnabled ~= false then
            render.CullMode(MATERIAL_CULLMODE_CW)
            render.SetColorModulation(colorOutline.r / 255,
                                      colorOutline.g / 255, colorOutline.b / 255)
            meshData.outline:Draw()                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_release_type }}
            render.CullMode(MATERIAL_CULLMODE_CCW)
        end

        render.SetColorModulation(colorFill.r / 255, colorFill.g / 255,                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam3 }}
                                  colorFill.b / 255)
        meshData.normal:Draw()

        cam.PopModelMatrix()

        render.SetColorModulation(1, 1, 1)
    end
end                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam32 }}

hook.Add("HUDPaint", "ErrorModelReplacer_Debug", function()
    if not ErrorModelReplacer.Config.Debug then return end

    local tracked = table.Count(ErrorModelReplacer.TrackedEntities)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_id sha256 8f7b2c9a }}
    local cached = table.Count(ErrorModelReplacer.ClientCache or {})
    local ready = 0
    local pending = 0

    for key, data in pairs(ErrorModelReplacer.ClientCache or {}) do
        if data.pending then
            pending = pending + 1
        else
            ready = ready + 1
        end
    end

    draw.SimpleText(string.format(                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_id }}
                        "[ErrorReplacer] Tracked: %d | Cache: %d (Ready: %d, Pending: %d)",
                        tracked, cached, ready, pending),
    "DermaDefaultBold", 10, 10, Color(255, 100, 100), TEXT_ALIGN_LEFT)

    local y = 30
    for ent, data in pairs(ErrorModelReplacer.TrackedEntities) do
        if IsValid(ent) then
            local meshData = ErrorModelReplacer.GetMesh(data.cacheKey)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ user_uuid }}
            local status = "PENDING"
            if meshData then
                status = meshData.isOBB and "OBB" or "MESH"
            end
            draw.SimpleText(string.format("  %s -> %s [%s]", tostring(ent),
                                          data.cacheKey, status),
                            "DermaDefault", 10, y, Color(255, 255, 255, 200),
                            TEXT_ALIGN_LEFT)
            y = y + 15

            if y > 600 then
                draw.SimpleText("  ... (trop d'entités)", "DermaDefault", 10,                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ product_version_name }}
                                y, Color(255, 255, 255, 100), TEXT_ALIGN_LEFT)                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    -- {{ steam64 }}
                break
            end
        end
    end
end)
