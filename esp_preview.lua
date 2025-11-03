-- ============================================================
-- ESP PREVIEW PANEL - Interactive ESP Customization Module
-- ============================================================

function RenderESPPreview()
    local preview = Features.espPreview
    if not preview or not preview.enabled then return end
    
    local x, y, w, h = preview.x, preview.y, preview.w, preview.h
    local alpha = Features.menu.animProgress
    
    if alpha == 0 then return end
    
    -- Background
    DrawRoundedRect(x, y, w, h, 0.05, 0.07, 0.12, 0.95 * alpha)
    DrawOutlineRect(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.8, 2)
    
    -- Title
    Susano.DrawText(x + 40, y + 10, "Interactive ESP Preview", 16, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], alpha)
    
    -- Settings gear icon (top left)
    Susano.DrawCircle(x + 20, y + 20, 10, false, 0.6, 0.65, 0.7, alpha * 0.8, 2, 8)
    Susano.DrawCircle(x + 20, y + 20, 5, true, 0.15, 0.2, 0.25, alpha, 1, 8)
    
    -- Close button (top right)
    local closeX, closeY = x + w - 30, y + 10
    Susano.DrawCircle(closeX, closeY, 12, true, 0.8, 0.2, 0.3, alpha * 0.8, 1, 16)
    Susano.DrawLine(closeX - 5, closeY - 5, closeX + 5, closeY + 5, 1, 1, 1, alpha, 2)
    Susano.DrawLine(closeX + 5, closeY - 5, closeX - 5, closeY + 5, 1, 1, 1, alpha, 2)
    
    -- Character silhouette
    local centerX, centerY = x + w / 2, y + h / 2
    local charScale = 150
    local espColor = Features.esp.color
    
    -- Head
    Susano.DrawCircle(centerX, centerY - charScale * 0.8, 25, false, espColor[1], espColor[2], espColor[3], alpha * 0.9, 3, 24)
    
    -- Body
    local bodyTop = centerY - charScale * 0.5
    local bodyBottom = centerY + charScale * 0.2
    Susano.DrawLine(centerX, bodyTop, centerX, bodyBottom, espColor[1], espColor[2], espColor[3], alpha * 0.9, 3)
    
    -- Arms
    Susano.DrawLine(centerX, bodyTop + 10, centerX - 40, bodyTop + 60, espColor[1], espColor[2], espColor[3], alpha * 0.9, 3)
    Susano.DrawLine(centerX, bodyTop + 10, centerX + 40, bodyTop + 60, espColor[1], espColor[2], espColor[3], alpha * 0.9, 3)
    
    -- Legs
    Susano.DrawLine(centerX, bodyBottom, centerX - 25, centerY + charScale, espColor[1], espColor[2], espColor[3], alpha * 0.9, 3)
    Susano.DrawLine(centerX, bodyBottom, centerX + 25, centerY + charScale, espColor[1], espColor[2], espColor[3], alpha * 0.9, 3)
    
    -- ESP Box
    if Features.esp.showBox then
        local boxX = centerX - 60
        local boxY = centerY - charScale - 20
        local boxW = 120
        local boxH = charScale * 2 + 40
        
        if Features.esp.boxType == "2D" then
            DrawOutlineRect(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
        elseif Features.esp.boxType == "2D Filled" then
            DrawRoundedRect(boxX, boxY, boxW, boxH, espColor[1] * 0.2, espColor[2] * 0.2, espColor[3] * 0.2, alpha * 0.3)
            DrawOutlineRect(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
        elseif Features.esp.boxType == "Corners" then
            local cornerSize = 15
            Susano.DrawLine(boxX, boxY, boxX + cornerSize, boxY, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            Susano.DrawLine(boxX, boxY, boxX, boxY + cornerSize, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            Susano.DrawLine(boxX + boxW, boxY, boxX + boxW - cornerSize, boxY, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            Susano.DrawLine(boxX + boxW, boxY, boxX + boxW, boxY + cornerSize, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            Susano.DrawLine(boxX, boxY + boxH, boxX + cornerSize, boxY + boxH, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            Susano.DrawLine(boxX, boxY + boxH, boxX, boxY + boxH - cornerSize, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            Susano.DrawLine(boxX + boxW, boxY + boxH, boxX + boxW - cornerSize, boxY + boxH, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            Susano.DrawLine(boxX + boxW, boxY + boxH, boxX + boxW, boxY + boxH - cornerSize, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
        elseif Features.esp.boxType == "3D" then
            -- Simple 3D box effect
            local depth = 10
            DrawOutlineRect(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], alpha * 0.8, 2)
            DrawOutlineRect(boxX + depth, boxY - depth, boxW, boxH, espColor[1] * 0.6, espColor[2] * 0.6, espColor[3] * 0.6, alpha * 0.5, 1)
            Susano.DrawLine(boxX, boxY, boxX + depth, boxY - depth, espColor[1], espColor[2], espColor[3], alpha * 0.6, 1)
            Susano.DrawLine(boxX + boxW, boxY, boxX + boxW + depth, boxY - depth, espColor[1], espColor[2], espColor[3], alpha * 0.6, 1)
            Susano.DrawLine(boxX, boxY + boxH, boxX + depth, boxY + boxH - depth, espColor[1], espColor[2], espColor[3], alpha * 0.6, 1)
            Susano.DrawLine(boxX + boxW, boxY + boxH, boxX + boxW + depth, boxY + boxH - depth, espColor[1], espColor[2], espColor[3], alpha * 0.6, 1)
        end
    end
    
    -- Name
    if Features.esp.showName then
        local nameY = centerY + preview.nameOffsetY
        local nameText = "Michael"
        local nameWidth = Susano.GetTextWidth(nameText, 14)
        DrawRoundedRect(centerX - nameWidth / 2 - 5, nameY - 2, nameWidth + 10, 20, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], alpha * 0.8)
        Susano.DrawText(centerX - nameWidth / 2, nameY + 2, nameText, 14, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha)
    end
    
    -- Health bar
    if Features.esp.showHealth then
        local healthY = centerY + preview.healthOffsetY
        local healthW, healthH = 100, 8
        local healthX = centerX - healthW / 2
        DrawRoundedRect(healthX, healthY, healthW, healthH, 0.2, 0.2, 0.2, alpha * 0.8)
        DrawRoundedRect(healthX, healthY, healthW * 0.75, healthH, 0.2, 0.8, 0.3, alpha)
        DrawOutlineRect(healthX, healthY, healthW, healthH, 0.3, 0.3, 0.3, alpha * 0.8, 1)
    end
    
    -- Distance
    if Features.esp.showDistance then
        local distY = centerY + preview.distanceOffsetY
        local distText = "25m"
        local distWidth = Susano.GetTextWidth(distText, 12)
        DrawRoundedRect(centerX - distWidth / 2 - 3, distY - 1, distWidth + 6, 16, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], alpha * 0.8)
        Susano.DrawText(centerX - distWidth / 2, distY + 2, distText, 12, 0.8, 0.8, 0.9, alpha)
    end
    
    -- Skeleton preview
    if Features.esp.showSkeleton then
        -- Simple skeleton lines
        Susano.DrawLine(centerX, centerY - charScale * 0.8 + 25, centerX, bodyTop, espColor[1], espColor[2], espColor[3], alpha * 0.7, 2)
        Susano.DrawLine(centerX - 40, bodyTop + 60, centerX - 40, bodyTop + 100, espColor[1], espColor[2], espColor[3], alpha * 0.7, 2)
        Susano.DrawLine(centerX + 40, bodyTop + 60, centerX + 40, bodyTop + 100, espColor[1], espColor[2], espColor[3], alpha * 0.7, 2)
        Susano.DrawLine(centerX - 25, centerY + charScale, centerX - 25, centerY + charScale - 40, espColor[1], espColor[2], espColor[3], alpha * 0.7, 2)
        Susano.DrawLine(centerX + 25, centerY + charScale, centerX + 25, centerY + charScale - 40, espColor[1], espColor[2], espColor[3], alpha * 0.7, 2)
    end
    
    -- Instructions
    Susano.DrawText(x + 20, y + h - 35, "Preview updates with your ESP settings", 11, 0.5, 0.55, 0.6, alpha * 0.8)
    Susano.DrawText(x + 20, y + h - 20, "Toggle options to see changes", 11, 0.5, 0.55, 0.6, alpha * 0.8)
end

print("^2[ESP Preview Module] Loaded successfully!^0")
