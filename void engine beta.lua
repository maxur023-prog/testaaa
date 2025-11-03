local CONFIG = {
    MENU_KEY = 0x74,
    PERF_KEY = 0x75,
    KEYS_KEY = 0x76,
    HUD_KEY = 0x78,
    HEAL_COVER_KEY = 0x7A,
    EDIT_MODE_KEY = 0x7B,
    COMBAT_STANCE_KEY = 0x70,
    WATERMARK_KEY = 0x13,
    FPS_BOOST_KEY = 0x73,
    ESP_KEY = 0x77,
    RAINBOW_KEY = 0x71,
    CAR_THROW_KEY = 0x72,
    CAR_YEET_KEY = 0x79,
    UP_KEY = 0x26,
    DOWN_KEY = 0x28,
    SELECT_KEY = 0x0D,
    LEFT_MOUSE = 0x01,
    RIGHT_MOUSE = 0x02,
    SCROLL_UP = 0x0A,
    SCROLL_DOWN = 0x0B,
    SCREEN_W = 1920,
    SCREEN_H = 1080,
}

local CustomFonts = {
    loaded = false,
    main = nil,
    title = nil,
}
local Features = {
    menu = {enabled = false, selectedIndex = 1, animProgress = 0, x = 100, y = 150, w = 550, h = 520, scale = 1, dragging = false, resizing = false, activeTab = 1},
    performance = {enabled = false, lastFrameTime = 0, lastUpdateTime = 0, currentFPS = 0, displayFPS = 0, x = 20, y = 20, w = 180, h = 80, scale = 1, dragging = false, resizing = false, toggleAnim = 0},
    keyvis = {enabled = false, keyStates = {}, x = 960 - 160, y = 900, w = 320, h = 160, scale = 1, dragging = false, resizing = false, toggleAnim = 0},
    hud = {enabled = false, x = 20, y = 960, w = 300, h = 100, scale = 1, dragging = false, resizing = false, toggleAnim = 0, lastHealth = 200, lastArmor = 0, healthSegments = {}, armorSegments = {}, hitEffect = 0, critEffect = {active = false, x = 0, y = 0, time = 0, particles = {}}},
    healCover = {enabled = false, toggleAnim = 0},
    noCombatStance = {enabled = false, toggleAnim = 0},
    editMode = {enabled = false, toggleAnim = 0},
    fpsBoost = {enabled = false, toggleAnim = 0},
    watermark = {enabled = false, toggleAnim = 0, x = CONFIG.SCREEN_W - 180, y = 20, dragging = false},
    esp = {enabled = false, toggleAnim = 0, maxDistance = 150, showBox = false, showName = false, showHealth = false, showSkeleton = false, showDistance = false, boxType = "2D", color = {0.95, 0.3, 0.7}, settingsOpen = false},
    rainbowMode = {enabled = false, toggleAnim = 0, hue = 0},
    forceThirdPerson = {enabled = false, toggleAnim = 0},
    disableScreenEffects = {enabled = false, toggleAnim = 0},
    ramVehicles = {enabled = false, toggleAnim = 0, avoidDistance = 30.0, pushForce = 50.0, checkInterval = 50},
    carThrow = {enabled = false, toggleAnim = 0, attachedCar = nil, pickupRange = 100.0},
    carYeet = {enabled = false, toggleAnim = 0, attachedCar = nil, pickupRange = 100.0},
    ragdollPlayers = {enabled = false, toggleAnim = 0, range = 50.0, checkInterval = 500},
    loading = {active = true, progress = 0, startTime = 0, holdTime = 0},
    rebinding = {active = false, targetFeature = nil, waitingForKey = false},
}

local InputStates = {
    lastMenuKey = false,
    lastPerfKey = false,
    lastKeysKey = false,
    lastHudKey = false,
    lastHealCoverKey = false,
    lastEditModeKey = false,
    lastCombatStanceKey = false,
    lastWatermarkKey = false,
    lastFpsBoostKey = false,
    lastEspKey = false,
    lastRainbowKey = false,
    lastCarThrowKey = false,
    lastCarYeetKey = false,
    lastUpKey = false,
    lastDownKey = false,
    lastSelectKey = false,
    lastLeftMouse = false,
    mouseX = 0,
    mouseY = 0,
    dragStartX = 0,
    dragStartY = 0,
    dragOffsetX = 0,
    dragOffsetY = 0,
    currentDragging = nil,
}

local GALAXY = {
    DEEP_PURPLE = {0.25, 0.15, 0.45},
    COSMIC_PINK = {0.95, 0.3, 0.7},
    NEBULA_BLUE = {0.3, 0.5, 1},
    CYAN_GLOW = {0.2, 0.8, 1},
    MAGENTA = {0.8, 0.2, 0.9},
    DARK_SPACE = {0.08, 0.05, 0.15},
    STAR_WHITE = {1, 0.95, 1},
}

-- HSV to RGB conversion (needed for color picker)
local function HSVtoRGB(h, s, v)
    local c = v * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    
    local r, g, b = 0, 0, 0
    if h < 60 then
        r, g, b = c, x, 0
    elseif h < 120 then
        r, g, b = x, c, 0
    elseif h < 180 then
        r, g, b = 0, c, x
    elseif h < 240 then
        r, g, b = 0, x, c
    elseif h < 300 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end
    
    return r + m, g + m, b + m
end

local function VKeyToString(vk)
    local keyNames = {
        [0x70] = "F1", [0x71] = "F2", [0x72] = "F3", [0x73] = "F4",
        [0x74] = "F5", [0x75] = "F6", [0x76] = "F7", [0x77] = "F8",
        [0x78] = "F9", [0x79] = "F10", [0x7A] = "F11", [0x7B] = "F12",
        [0x30] = "0", [0x31] = "1", [0x32] = "2", [0x33] = "3", [0x34] = "4",
        [0x35] = "5", [0x36] = "6", [0x37] = "7", [0x38] = "8", [0x39] = "9",
        [0x41] = "A", [0x42] = "B", [0x43] = "C", [0x44] = "D", [0x45] = "E",
        [0x46] = "F", [0x47] = "G", [0x48] = "H", [0x49] = "I", [0x4A] = "J",
        [0x4B] = "K", [0x4C] = "L", [0x4D] = "M", [0x4E] = "N", [0x4F] = "O",
        [0x50] = "P", [0x51] = "Q", [0x52] = "R", [0x53] = "S", [0x54] = "T",
        [0x55] = "U", [0x56] = "V", [0x57] = "W", [0x58] = "X", [0x59] = "Y",
        [0x5A] = "Z",
        [0x60] = "NUM0", [0x61] = "NUM1", [0x62] = "NUM2", [0x63] = "NUM3",
        [0x64] = "NUM4", [0x65] = "NUM5", [0x66] = "NUM6", [0x67] = "NUM7",
        [0x68] = "NUM8", [0x69] = "NUM9",
        [0x20] = "SPACE", [0x0D] = "ENTER", [0x1B] = "ESC", [0x09] = "TAB",
        [0x10] = "SHIFT", [0x11] = "CTRL", [0x12] = "ALT",
        [0xA0] = "LSHIFT", [0xA1] = "RSHIFT", [0xA2] = "LCTRL", [0xA3] = "RCTRL",
        [0x08] = "BACK", [0x2E] = "DEL", [0x21] = "PGUP", [0x22] = "PGDN",
        [0x23] = "END", [0x24] = "HOME", [0x2D] = "INS",
        [0x25] = "LEFT", [0x26] = "UP", [0x27] = "RIGHT", [0x28] = "DOWN",
        [0x13] = "PAUSE",
    }
    return keyNames[vk] or string.format("0x%X", vk)
end

local function DrawRoundedRect(x, y, w, h, r, g, b, a)
    Susano.DrawRectFilled(x, y, w, h, r, g, b, a)
end

local function DrawOutlineRect(x, y, w, h, r, g, b, a, thickness)
    Susano.DrawRect(x, y, w, h, r, g, b, a, thickness or 2)
end

local function DrawGradientRect(x, y, w, h, r1, g1, b1, r2, g2, b2, a)
    local steps = 20
    local stepH = h / steps
    for i = 0, steps - 1 do
        local progress = i / steps
        local r = r1 + (r2 - r1) * progress
        local g = g1 + (g2 - g1) * progress
        local b = b1 + (b2 - b1) * progress
        DrawRoundedRect(x, y + i * stepH, w, stepH + 1, r, g, b, a)
    end
end

local function DrawGlow(x, y, w, h, r, g, b, intensity)
    local glowSize = 8
    for i = 1, 3 do
        local offset = i * glowSize
        local alpha = intensity * (0.3 - i * 0.08)
        DrawRoundedRect(x - offset, y - offset, w + offset * 2, h + offset * 2, r, g, b, alpha)
    end
end

local function IsMouseOver(x, y, w, h)
    local mx, my = InputStates.mouseX, InputStates.mouseY
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

local function UpdateMousePosition()
    local cursorX, cursorY = Susano.GetCursorPos()
    InputStates.mouseX = cursorX or 0
    InputStates.mouseY = cursorY or 0
end

local function ProcessDragAndDrop()
    if not Features.editMode.enabled then
        InputStates.currentDragging = nil
        return
    end
    
    local leftDown, leftPressed = Susano.GetAsyncKeyState(CONFIG.LEFT_MOUSE)
    local mx, my = InputStates.mouseX, InputStates.mouseY
    
    if leftPressed and not InputStates.lastLeftMouse then
        if not InputStates.currentDragging then
            local p = Features.performance
            local w = p.w * p.scale
            local h = p.h * p.scale
            if IsMouseOver(p.x, p.y, w, h) then
                InputStates.currentDragging = "performance"
                InputStates.dragOffsetX = mx - p.x
                InputStates.dragOffsetY = my - p.y
                p.dragging = true
            end
        end
        
        if not InputStates.currentDragging then
            local kv = Features.keyvis
            local kvW = kv.w * kv.scale
            local kvH = kv.h * kv.scale
            if IsMouseOver(kv.x - 10, kv.y - 35, kvW, kvH) then
                InputStates.currentDragging = "keyvis"
                InputStates.dragOffsetX = mx - kv.x
                InputStates.dragOffsetY = my - kv.y
                kv.dragging = true
            end
        end
        
        if not InputStates.currentDragging then
            local hud = Features.hud
            local w = hud.w * hud.scale
            local h = hud.h * hud.scale
            if IsMouseOver(hud.x, hud.y, w, h) then
                InputStates.currentDragging = "hud"
                InputStates.dragOffsetX = mx - hud.x
                InputStates.dragOffsetY = my - hud.y
                hud.dragging = true
            end
        end
        
        if not InputStates.currentDragging then
            local hl = Features.hitlog
            if IsMouseOver(hl.x, hl.y, 300, 300) then
                InputStates.currentDragging = "hitlog"
                InputStates.dragOffsetX = mx - hl.x
                InputStates.dragOffsetY = my - hl.y
                hl.dragging = true
            end
        end
        
        if not InputStates.currentDragging then
            local ch = Features.combatHud
            if IsMouseOver(ch.x, ch.y, 220, 110) then
                InputStates.currentDragging = "combathud"
                InputStates.dragOffsetX = mx - ch.x
                InputStates.dragOffsetY = my - ch.y
                ch.dragging = true
            end
        end
        
        if not InputStates.currentDragging then
            local wm = Features.watermark
            if IsMouseOver(wm.x, wm.y, 170, 28) then
                InputStates.currentDragging = "watermark"
                InputStates.dragOffsetX = mx - wm.x
                InputStates.dragOffsetY = my - wm.y
                wm.dragging = true
            end
        end
        
        -- Check menu header/title bar for dragging last (top 45px)
        if not InputStates.currentDragging then
            local m = Features.menu
            local w = 550
            local titleBarHeight = 45
            if IsMouseOver(m.x, m.y, w, titleBarHeight) then
                InputStates.currentDragging = "menu"
                InputStates.dragOffsetX = mx - m.x
                InputStates.dragOffsetY = my - m.y
                m.dragging = true
            end
        end
    end
    
    -- Update dragging position
    if leftDown and InputStates.currentDragging then
        local newX = mx - InputStates.dragOffsetX
        local newY = my - InputStates.dragOffsetY
        
        if InputStates.currentDragging == "menu" then
            Features.menu.x = newX
            Features.menu.y = newY
        elseif InputStates.currentDragging == "performance" then
            Features.performance.x = newX
            Features.performance.y = newY
        elseif InputStates.currentDragging == "keyvis" then
            Features.keyvis.x = newX
            Features.keyvis.y = newY
        elseif InputStates.currentDragging == "hud" then
            Features.hud.x = newX
            Features.hud.y = newY
        elseif InputStates.currentDragging == "hitlog" then
            Features.hitlog.x = newX
            Features.hitlog.y = newY
        elseif InputStates.currentDragging == "combathud" then
            Features.combatHud.x = newX
            Features.combatHud.y = newY
        elseif InputStates.currentDragging == "watermark" then
            Features.watermark.x = newX
            Features.watermark.y = newY
        end
    end
    
    -- Stop dragging
    if not leftDown and InputStates.currentDragging then
        Features.menu.dragging = false
        Features.performance.dragging = false
        Features.keyvis.dragging = false
        Features.hud.dragging = false
        Features.hitlog.dragging = false
        Features.combatHud.dragging = false
        Features.watermark.dragging = false
        InputStates.currentDragging = nil
    end
    
    InputStates.lastLeftMouse = leftPressed
end

-- ============================================================
-- FEATURE 1: INTERACTIVE MENU SYSTEM
-- ============================================================

local MenuItems = {
    {name = "--- VOID ENGINE ---", action = nil},
    {name = "Performance Monitor [F6]", action = function() Features.performance.enabled = not Features.performance.enabled end},
    {name = "Key Visualizer [F7]", action = function() Features.keyvis.enabled = not Features.keyvis.enabled end},
    {name = "Custom HUD [F9]", action = function() Features.hud.enabled = not Features.hud.enabled end},
    {name = "Hit Log", action = function() Features.hitlog.enabled = not Features.hitlog.enabled end},
    {name = "--- SETTINGS ---", action = nil},
    {name = "Edit Mode [F10]", action = function() Features.editMode.enabled = not Features.editMode.enabled end},
    {name = "Enable All", action = function() 
        Features.performance.enabled = true
        Features.keyvis.enabled = true
        Features.hud.enabled = true
        Features.hitlog.enabled = true
    end},
    {name = "Disable All", action = function() 
        Features.performance.enabled = false
        Features.keyvis.enabled = false
        Features.hud.enabled = false
        Features.hitlog.enabled = false
    end},
    {name = "Close Menu", action = function() Features.menu.enabled = false end},
}

local function RenderMenu()
    local m = Features.menu
    if not m.enabled and m.animProgress <= 0 then return end
    
    -- Animation
    if m.enabled then
        m.animProgress = math.min(1, m.animProgress + 0.15)
    else
        m.animProgress = math.max(0, m.animProgress - 0.15)
    end
    
    local alpha = m.animProgress
    local offsetX = (1 - alpha) * -50
    
    local x = m.x + offsetX
    local y = m.y
    local w = 550
    local h = 520
    
    if m.dragging then
        DrawGlow(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.2)
    end
    
    DrawGlow(x, y, w, h, GALAXY.MAGENTA[1], GALAXY.MAGENTA[2], GALAXY.MAGENTA[3], alpha * 0.1)
    DrawRoundedRect(x, y, w, h, 0.05, 0.08, 0.12, 0.95 * alpha)
    
    DrawGradientRect(x, y, w, 45, 0.08, 0.12, 0.18, 0.06, 0.10, 0.15, alpha * 0.9)
    DrawRoundedRect(x, y + 45, w, 2, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.6)
    
    Susano.DrawCircle(x + 22, y + 22, 12, true, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.3, 1, 16)
    Susano.DrawCircle(x + 22, y + 22, 8, false, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * 0.8, 2, 16)
    
    if CustomFonts.loaded and CustomFonts.title then
        Susano.PushFont(CustomFonts.title)
    end
    Susano.DrawText(x + 45, y + 13, "Void Engine Beta", 18, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], alpha)
    if CustomFonts.loaded and CustomFonts.title then
        Susano.PopFont()
    end
    
    local function easeOutCubic(t)
        return 1 - math.pow(1 - t, 3)
    end
    
    local animSpeed = 0.2
    for name, feature in pairs(Features) do
        if feature.toggleAnim ~= nil then
            if feature.enabled then
                feature.toggleAnim = math.min(1, feature.toggleAnim + animSpeed)
                if feature.toggleAnim < 1 then
                    local easedProgress = easeOutCubic(feature.toggleAnim)
                    feature.toggleAnim = easedProgress
                end
            else
                feature.toggleAnim = math.max(0, feature.toggleAnim - animSpeed)
            end
        end
    end
    
    local tabY = y + 52
    local tabW = w / 4
    local tabH = 35
    local tabs = {"COMBAT", "VISUAL", "UTILITY", "TROLL"}
    
    for i, tab in ipairs(tabs) do
        local tabX = x + (i - 1) * tabW
        local isActive = (m.activeTab == i)
        
            if isActive then
            DrawRoundedRect(tabX, tabY, tabW, tabH, GALAXY.COSMIC_PINK[1] * 0.3, GALAXY.COSMIC_PINK[2] * 0.3, GALAXY.COSMIC_PINK[3] * 0.3, alpha * 0.5)
            DrawRoundedRect(tabX, tabY + tabH - 2, tabW, 2, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha)
        else
            DrawRoundedRect(tabX, tabY, tabW, tabH, 0.1, 0.13, 0.16, alpha * 0.3)
        end
        
            local textColor = isActive and GALAXY.COSMIC_PINK or {0.5, 0.55, 0.6}
        local textSize = 14
        local textWidth = Susano.GetTextWidth(tab, textSize)
        local textX = tabX + (tabW / 2) - (textWidth / 2)
        Susano.DrawText(textX, tabY + 10, tab, textSize, textColor[1], textColor[2], textColor[3], alpha)
    end
    
    local toggleItems = {
        {name = "Heal Behind Cover", enabled = Features.healCover.enabled, feature = "healcover", animProgress = Features.healCover.toggleAnim, category = "COMBAT", tabId = 1, column = 1},
        {name = "No Combat Stance", enabled = Features.noCombatStance.enabled, feature = "nocombat", animProgress = Features.noCombatStance.toggleAnim, category = "COMBAT", tabId = 1, column = 1},
        {name = "Player ESP", enabled = Features.esp.enabled, feature = "esp", animProgress = Features.esp.toggleAnim, category = "VISUAL", tabId = 2, column = 1},
        {name = "  > Box", enabled = Features.esp.showBox, feature = "espbox", animProgress = Features.esp.showBox and 1 or 0, category = "VISUAL", tabId = 2, column = 1},
        {name = "  > Name", enabled = Features.esp.showName, feature = "espname", animProgress = Features.esp.showName and 1 or 0, category = "VISUAL", tabId = 2, column = 1},
        {name = "  > Health", enabled = Features.esp.showHealth, feature = "esphealth", animProgress = Features.esp.showHealth and 1 or 0, category = "VISUAL", tabId = 2, column = 1},
        {name = "  > Skeleton", enabled = Features.esp.showSkeleton, feature = "espskeleton", animProgress = Features.esp.showSkeleton and 1 or 0, category = "VISUAL", tabId = 2, column = 1},
        {name = "  > Distance", enabled = Features.esp.showDistance, feature = "espdistance", animProgress = Features.esp.showDistance and 1 or 0, category = "VISUAL", tabId = 2, column = 1},
        {name = "Custom HUD", enabled = Features.hud.enabled, feature = "hud", animProgress = Features.hud.toggleAnim, category = "VISUAL", tabId = 2, column = 2},
        {name = "Performance Monitor", enabled = Features.performance.enabled, feature = "performance", animProgress = Features.performance.toggleAnim, category = "UTILITY", tabId = 3},
        {name = "Key Visualizer", enabled = Features.keyvis.enabled, feature = "keyvis", animProgress = Features.keyvis.toggleAnim, category = "UTILITY", tabId = 3},
        {name = "Rainbow Mode", enabled = Features.rainbowMode.enabled, feature = "rainbow", animProgress = Features.rainbowMode.toggleAnim, category = "UTILITY", tabId = 3},
        {name = "Watermark", enabled = Features.watermark.enabled, feature = "watermark", animProgress = Features.watermark.toggleAnim, category = "UTILITY", tabId = 3},
        {name = "Edit Mode", enabled = Features.editMode.enabled, feature = "editmode", animProgress = Features.editMode.toggleAnim, category = "UTILITY", tabId = 3},
        {name = "FPS Booster", enabled = Features.fpsBoost.enabled, feature = "fpsboost", animProgress = Features.fpsBoost.toggleAnim, category = "UTILITY", tabId = 3},
        {name = "Ram Vehicles", enabled = Features.ramVehicles.enabled, feature = "ramvehicles", animProgress = Features.ramVehicles.toggleAnim, category = "TROLL", tabId = 4},
        {name = "Car Throw", enabled = Features.carThrow.enabled, feature = "carthrow", animProgress = Features.carThrow.toggleAnim, category = "TROLL", tabId = 4},
        {name = "Car Yeet", enabled = Features.carYeet.enabled, feature = "caryeet", animProgress = Features.carYeet.toggleAnim, category = "TROLL", tabId = 4},
        {name = "Ragdoll Players", enabled = Features.ragdollPlayers.enabled, feature = "ragdollplayers", animProgress = Features.ragdollPlayers.toggleAnim, category = "TROLL", tabId = 4},
    }
    
    local visibleItems = {}
    for _, item in ipairs(toggleItems) do
        if item.tabId == m.activeTab then
            table.insert(visibleItems, item)
        end
    end
    
    local leftX = x + 20
    local rightX = x + w/2 + 10
    local startY = y + 100
    local itemHeight = 32
    local categoryY = startY
    
    -- Separate items by column for VISUAL tab
    local leftColumnItems = {}
    local rightColumnItems = {}
    if m.activeTab == 2 then
        for _, item in ipairs(visibleItems) do
            if item.column == 1 then
                table.insert(leftColumnItems, item)
            else
                table.insert(rightColumnItems, item)
            end
        end
    else
        leftColumnItems = visibleItems
    end
    
    -- Render left column
    for i, item in ipairs(leftColumnItems) do
        local itemY = startY + (i - 1) * itemHeight
        local isSelected = (i == m.selectedIndex)
        
        -- Hover/selected background
        if isSelected then
            DrawRoundedRect(leftX - 5, itemY - 2, (w/2) - 30, itemHeight - 4, 0.1, 0.15, 0.2, 0.6 * alpha)
            DrawRoundedRect(leftX - 5, itemY - 2, 2, itemHeight - 4, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha)
        end
        
        -- Item name
        local textColor = isSelected and GALAXY.STAR_WHITE or {0.7, 0.75, 0.8}
        Susano.DrawText(leftX, itemY, item.name, 14, textColor[1], textColor[2], textColor[3], alpha)
        
        -- Switch toggle indicator
        local toggleX = leftX + 200
        local toggleY = itemY + 7
        
        -- Smooth ease-out-cubic for perfect smoothness (no overshoot)
        local function easeOutCubic(t)
            return 1 - math.pow(1 - t, 3)
        end
        
        -- Apply easing to animation progress
        local animEased = easeOutCubic(item.animProgress)
        
        -- Toggle background with smooth color transition and glow
        local bgR = 0.15 + (GALAXY.CYAN_GLOW[1] - 0.15) * item.animProgress
        local bgG = 0.2 + (GALAXY.CYAN_GLOW[2] - 0.2) * item.animProgress
        local bgB = 0.25 + (GALAXY.CYAN_GLOW[3] - 0.25) * item.animProgress
        local bgAlpha = alpha * (0.5 + 0.5 * item.animProgress)
        
        -- Outer glow when enabled
        if item.animProgress > 0.1 then
            DrawRoundedRect(toggleX - 2, toggleY - 2, 36, 18, bgR, bgG, bgB, bgAlpha * 0.3 * item.animProgress)
        end
        
        -- Background shadow/outline
        DrawRoundedRect(toggleX - 1, toggleY - 1, 34, 16, bgR * 0.5, bgG * 0.5, bgB * 0.5, bgAlpha * 0.4)
        DrawRoundedRect(toggleX, toggleY, 32, 14, bgR, bgG, bgB, bgAlpha)
        
        -- Toggle circle with smooth position animation
        local circleStartX = toggleX + 7
        local circleEndX = toggleX + 21
        local circleX = circleStartX + (circleEndX - circleStartX) * animEased
        
        -- Multi-layer glow effect when enabled (more intense)
        if item.animProgress > 0 then
            Susano.DrawCircle(circleX, toggleY + 7, 11, true, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * 0.2 * item.animProgress, 1, 16)
            Susano.DrawCircle(circleX, toggleY + 7, 9, true, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * 0.35 * item.animProgress, 1, 14)
            Susano.DrawCircle(circleX, toggleY + 7, 7.5, true, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], alpha * 0.5 * item.animProgress, 1, 12)
        end
        
        -- Main toggle circle with subtle scale effect (grows when enabled)
        local circleSize = 6 + (item.animProgress * 1)
        Susano.DrawCircle(circleX, toggleY + 7, circleSize, true, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], alpha, 1, 16)
        
        -- Add gear icon for Player ESP box type settings
        if item.feature == "esp" then
            -- Gear icon for settings
            local gearX = toggleX + 38
            local gearY = itemY + 6
            Susano.DrawCircle(gearX + 6, gearY + 6, 7, false, 0.6, 0.65, 0.7, alpha * 0.8, 2, 8)
            Susano.DrawCircle(gearX + 6, gearY + 6, 3, true, 0.15, 0.2, 0.25, alpha, 1, 8)
            
            -- ESP Settings popup
            if Features.esp.settingsOpen then
                local popupX = gearX + 20
                local popupY = itemY
                local popupW = 120
                local popupH = 90
                
                DrawRoundedRect(popupX, popupY, popupW, popupH, 0.08, 0.12, 0.18, 1.0)
                DrawOutlineRect(popupX, popupY, popupW, popupH, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.8, 2)
                
                Susano.DrawText(popupX + 10, popupY + 8, "Box Type", 12, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha)
                
                local boxTypes = {"2D", "2D Filled", "3D", "Corners"}
                for idx, boxType in ipairs(boxTypes) do
                    local optY = popupY + 25 + (idx - 1) * 16
                    local isActive = (Features.esp.boxType == boxType)
                    local optColor = isActive and GALAXY.COSMIC_PINK or {0.6, 0.65, 0.7}
                    
                    if isActive then
                        DrawRoundedRect(popupX + 5, optY - 2, popupW - 10, 14, GALAXY.COSMIC_PINK[1] * 0.3, GALAXY.COSMIC_PINK[2] * 0.3, GALAXY.COSMIC_PINK[3] * 0.3, alpha * 0.5)
                    end
                    
                    Susano.DrawText(popupX + 10, optY, boxType, 11, optColor[1], optColor[2], optColor[3], alpha)
                end
            end
        end
    end
    
    -- Render right column (VISUAL tab only) - hide when ESP settings popup is open
    if m.activeTab == 2 and not Features.esp.settingsOpen then
        for i, item in ipairs(rightColumnItems) do
            local itemY = startY + (i - 1) * itemHeight
            local isSelected = (i + #leftColumnItems == m.selectedIndex)
            
            if isSelected then
                DrawRoundedRect(rightX - 5, itemY - 2, (w/2) - 30, itemHeight - 4, 0.1, 0.15, 0.2, 0.6 * alpha)
                DrawRoundedRect(rightX - 5, itemY - 2, 2, itemHeight - 4, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha)
            end
            
            local textColor = isSelected and GALAXY.STAR_WHITE or {0.7, 0.75, 0.8}
            Susano.DrawText(rightX, itemY, item.name, 14, textColor[1], textColor[2], textColor[3], alpha)
            
            local toggleX = rightX + 200
            local toggleY = itemY + 7
            
            local function easeOutCubic(t)
                return 1 - math.pow(1 - t, 3)
            end
            
            local animEased = easeOutCubic(item.animProgress)
            local bgR = 0.15 + (GALAXY.CYAN_GLOW[1] - 0.15) * item.animProgress
            local bgG = 0.2 + (GALAXY.CYAN_GLOW[2] - 0.2) * item.animProgress
            local bgB = 0.25 + (GALAXY.CYAN_GLOW[3] - 0.25) * item.animProgress
            local bgAlpha = alpha * (0.5 + 0.5 * item.animProgress)
            
            if item.animProgress > 0.1 then
                DrawRoundedRect(toggleX - 2, toggleY - 2, 36, 18, bgR, bgG, bgB, bgAlpha * 0.3 * item.animProgress)
            end
            
            DrawRoundedRect(toggleX - 1, toggleY - 1, 34, 16, bgR * 0.5, bgG * 0.5, bgB * 0.5, bgAlpha * 0.4)
            DrawRoundedRect(toggleX, toggleY, 32, 14, bgR, bgG, bgB, bgAlpha)
            
            local circleStartX = toggleX + 7
            local circleEndX = toggleX + 21
            local circleX = circleStartX + (circleEndX - circleStartX) * animEased
            
            if item.animProgress > 0 then
                Susano.DrawCircle(circleX, toggleY + 7, 11, true, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * 0.2 * item.animProgress, 1, 16)
                Susano.DrawCircle(circleX, toggleY + 7, 9, true, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * 0.35 * item.animProgress, 1, 14)
                Susano.DrawCircle(circleX, toggleY + 7, 7.5, true, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], alpha * 0.5 * item.animProgress, 1, 12)
            end
            
            local circleSize = 6 + (item.animProgress * 1)
            Susano.DrawCircle(circleX, toggleY + 7, circleSize, true, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], alpha, 1, 16)
        end
    end
    
    -- Bottom section - Quick actions
    local bottomY = y + h - 95
    DrawRoundedRect(x, bottomY, w, 1, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.3)
    
    Susano.DrawText(leftX, bottomY + 15, "QUICK ACTIONS", 15, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * 0.9)
    
    -- Action buttons
    local btnY = bottomY + 45
    local btn1Selected = (m.selectedIndex == 13)
    local btn2Selected = (m.selectedIndex == 14)
    local btn3Selected = (m.selectedIndex == 15)
    
    -- Enable All button
    if btn1Selected then
        DrawRoundedRect(leftX - 3, btnY - 3, 90, 26, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.3)
    end
    DrawRoundedRect(leftX, btnY, 85, 22, 0.1, 0.15, 0.2, alpha * 0.7)
    DrawOutlineRect(leftX, btnY, 85, 22, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * (btn1Selected and 0.9 or 0.4), 1)
    Susano.DrawText(leftX + 10, btnY + 5, "Enable All", 13, btn1Selected and GALAXY.STAR_WHITE[1] or 0.7, btn1Selected and GALAXY.STAR_WHITE[2] or 0.75, btn1Selected and GALAXY.STAR_WHITE[3] or 0.8, alpha)
    
    -- Disable All button
    if btn2Selected then
        DrawRoundedRect(leftX + 92, btnY - 3, 95, 26, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.3)
    end
    DrawRoundedRect(leftX + 95, btnY, 90, 22, 0.1, 0.15, 0.2, alpha * 0.7)
    DrawOutlineRect(leftX + 95, btnY, 90, 22, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * (btn2Selected and 0.9 or 0.4), 1)
    Susano.DrawText(leftX + 103, btnY + 5, "Disable All", 13, btn2Selected and GALAXY.STAR_WHITE[1] or 0.7, btn2Selected and GALAXY.STAR_WHITE[2] or 0.75, btn2Selected and GALAXY.STAR_WHITE[3] or 0.8, alpha)
    
    -- Close Menu button
    if btn3Selected then
        DrawRoundedRect(leftX + 192, btnY - 3, 110, 26, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha * 0.3)
    end
    DrawRoundedRect(leftX + 195, btnY, 105, 22, 0.1, 0.15, 0.2, alpha * 0.7)
    DrawOutlineRect(leftX + 195, btnY, 105, 22, GALAXY.MAGENTA[1], GALAXY.MAGENTA[2], GALAXY.MAGENTA[3], alpha * (btn3Selected and 0.9 or 0.4), 1)
    Susano.DrawText(leftX + 203, btnY + 5, "Close Menu", 13, btn3Selected and GALAXY.STAR_WHITE[1] or 0.7, btn3Selected and GALAXY.STAR_WHITE[2] or 0.75, btn3Selected and GALAXY.STAR_WHITE[3] or 0.8, alpha)
    
    -- Footer info
    Susano.DrawText(x + 15, y + h - 20, "F5: Close Menu | Click: Toggle", 11, 0.4, 0.45, 0.5, alpha * 0.8)
    
    -- Mouse cursor indicator (render last, on top of everything)
    local mx, my = InputStates.mouseX, InputStates.mouseY
    Susano.DrawCircle(mx, my, 8, true, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.9 * alpha, 2, 16)
    Susano.DrawCircle(mx, my, 12, false, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.7 * alpha, 2, 16)
end

local function ProcessMenuInput()
    if not Features.menu.enabled then return end
    
    local m = Features.menu
    local mx, my = InputStates.mouseX, InputStates.mouseY
    local leftDown, leftPressed = Susano.GetAsyncKeyState(CONFIG.LEFT_MOUSE)
    
    -- Calculate menu position and dimensions
    local alpha = m.animProgress
    local offsetX = (1 - alpha) * -50
    local x = m.x + offsetX
    local y = m.y
    local w = 550
    local h = 520
    
    local leftX = x + 20
    local rightX = x + w/2 + 10
    local startY = y + 70
    local itemHeight = 32
    local categoryY = startY + 30
    
    local toggleItems = {
        {name = "Heal Behind Cover", enabled = Features.healCover.enabled, feature = "healcover", tabId = 1, column = 1},
        {name = "No Combat Stance", enabled = Features.noCombatStance.enabled, feature = "nocombat", tabId = 1, column = 1},
        {name = "Player ESP", enabled = Features.esp.enabled, feature = "esp", tabId = 2, column = 1},
        {name = "  > Box", enabled = Features.esp.showBox, feature = "espbox", tabId = 2, column = 1},
        {name = "  > Name", enabled = Features.esp.showName, feature = "espname", tabId = 2, column = 1},
        {name = "  > Health", enabled = Features.esp.showHealth, feature = "esphealth", tabId = 2, column = 1},
        {name = "  > Skeleton", enabled = Features.esp.showSkeleton, feature = "espskeleton", tabId = 2, column = 1},
        {name = "  > Distance", enabled = Features.esp.showDistance, feature = "espdistance", tabId = 2, column = 1},
        {name = "Custom HUD", enabled = Features.hud.enabled, feature = "hud", tabId = 2, column = 2},
        {name = "Performance Monitor", enabled = Features.performance.enabled, feature = "performance", tabId = 3},
        {name = "Key Visualizer", enabled = Features.keyvis.enabled, feature = "keyvis", tabId = 3},
        {name = "Rainbow Mode", enabled = Features.rainbowMode.enabled, feature = "rainbow", tabId = 3},
        {name = "Watermark", enabled = Features.watermark.enabled, feature = "watermark", tabId = 3},
        {name = "Edit Mode", enabled = Features.editMode.enabled, feature = "editmode", tabId = 3},
        {name = "FPS Booster", enabled = Features.fpsBoost.enabled, feature = "fpsboost", tabId = 3},
        {name = "Ram Vehicles", enabled = Features.ramVehicles.enabled, feature = "ramvehicles", tabId = 4},
        {name = "Car Throw", enabled = Features.carThrow.enabled, feature = "carthrow", tabId = 4},
        {name = "Car Yeet", enabled = Features.carYeet.enabled, feature = "caryeet", tabId = 4},
        {name = "Ragdoll Players", enabled = Features.ragdollPlayers.enabled, feature = "ragdollplayers", tabId = 4},
    }
    
    -- Check tab clicks
    local tabY = y + 52
    local tabW = w / 4
    local tabH = 35
    for i = 1, 4 do
        local tabX = x + (i - 1) * tabW
        if leftPressed and not InputStates.lastLeftMouse and IsMouseOver(tabX, tabY, tabW, tabH) then
            m.activeTab = i
            InputStates.lastLeftMouse = leftPressed
            return
        end
    end
    
    -- Reset selected index (hover-based)
    m.selectedIndex = 0
    
    -- Get visible items for current tab
    local visibleItems = {}
    for _, item in ipairs(toggleItems) do
        if item.tabId == m.activeTab then
            table.insert(visibleItems, item)
        end
    end
    
    -- Check hover for visible items (support two columns for VISUAL tab)
    local startY = y + 100
    local itemHeight = 32
    
    -- Don't highlight items when ESP settings popup is open
    if not Features.esp.settingsOpen then
        if m.activeTab == 2 then
            local leftColumnItems = {}
            local rightColumnItems = {}
            for _, item in ipairs(visibleItems) do
                if item.column == 1 then
                    table.insert(leftColumnItems, item)
                else
                    table.insert(rightColumnItems, item)
                end
            end
            
            for i, item in ipairs(leftColumnItems) do
                local itemY = startY + (i - 1) * itemHeight
                if IsMouseOver(leftX - 5, itemY - 2, (w/2) - 30, itemHeight - 4) then
                    m.selectedIndex = i
                end
            end
            
            for i, item in ipairs(rightColumnItems) do
                local itemY = startY + (i - 1) * itemHeight
                if IsMouseOver(rightX - 5, itemY - 2, (w/2) - 30, itemHeight - 4) then
                    m.selectedIndex = i + #leftColumnItems
                end
            end
        else
            for i, item in ipairs(visibleItems) do
                local itemY = startY + (i - 1) * itemHeight
                if IsMouseOver(leftX - 5, itemY - 2, w - 40, itemHeight - 4) then
                    m.selectedIndex = i
                end
            end
        end
    end
    
    -- Check hover for action buttons (adjust based on visible items)
    local bottomY = y + h - 95
    local btnY = bottomY + 45
    
    if IsMouseOver(leftX, btnY, 85, 22) then
        m.selectedIndex = 13 -- Enable All
    elseif IsMouseOver(leftX + 95, btnY, 90, 22) then
        m.selectedIndex = 14 -- Disable All
    elseif IsMouseOver(leftX + 195, btnY, 105, 22) then
        m.selectedIndex = 15 -- Close Menu
    end
    
    -- Handle mouse clicks (only when not in edit mode)
    if leftPressed and not InputStates.lastLeftMouse then
        local idx = m.selectedIndex
        
        -- Check toggle switch clicks for visible items (support two columns)
        if m.activeTab == 2 then
            local leftColumnItems = {}
            local rightColumnItems = {}
            for _, item in ipairs(visibleItems) do
                if item.column == 1 then
                    table.insert(leftColumnItems, item)
                else
                    table.insert(rightColumnItems, item)
                end
            end
            
            for i, item in ipairs(leftColumnItems) do
                local itemY = startY + (i - 1) * itemHeight
                local toggleX = leftX + 200
                local toggleY = itemY + 7
                
                -- Check gear icon click for ESP
                if item.feature == "esp" then
                    local gearX = toggleX + 38
                    local gearY = itemY + 6
                    
                    -- Check if settings popup is open and clicking options
                    if Features.esp.settingsOpen then
                        local popupX = gearX + 20
                        local popupY = itemY
                        local popupW = 120
                        local boxTypes = {"2D", "2D Filled", "3D", "Corners"}
                        
                        for idx, boxType in ipairs(boxTypes) do
                            local optY = popupY + 25 + (idx - 1) * 16
                            if IsMouseOver(popupX + 5, optY - 2, popupW - 10, 14) then
                                Features.esp.boxType = boxType
                                Features.esp.settingsOpen = false
                                InputStates.lastLeftMouse = leftPressed
                                return
                            end
                        end
                        
                        -- Check ESP Preview button click
                        local previewBtnY = popupY + popupH - 25
                        if IsMouseOver(popupX + 5, previewBtnY, popupW - 10, 20) then
                            Features.espPreview.enabled = not Features.espPreview.enabled
                            Features.esp.settingsOpen = false
                            InputStates.lastLeftMouse = leftPressed
                            return
                        end
                        
                        -- Click outside popup to close
                        if not IsMouseOver(popupX, popupY, popupW, 90) then
                            Features.esp.settingsOpen = false
                        end
                    end
                    
                    -- Check gear icon click
                    if IsMouseOver(gearX, gearY, 14, 14) then
                        Features.esp.settingsOpen = not Features.esp.settingsOpen
                        InputStates.lastLeftMouse = leftPressed
                        return
                    end
                end
                
                if IsMouseOver(toggleX, toggleY, 32, 14) then
                    if item.feature == "esp" then
                        Features.esp.enabled = not Features.esp.enabled
                    elseif item.feature == "espbox" then
                        Features.esp.showBox = not Features.esp.showBox
                    elseif item.feature == "espname" then
                        Features.esp.showName = not Features.esp.showName
                    elseif item.feature == "esphealth" then
                        Features.esp.showHealth = not Features.esp.showHealth
                    elseif item.feature == "espskeleton" then
                        Features.esp.showSkeleton = not Features.esp.showSkeleton
                    elseif item.feature == "espdistance" then
                        Features.esp.showDistance = not Features.esp.showDistance
                    end
                    InputStates.lastLeftMouse = leftPressed
                    return
                end
            end
            
            for i, item in ipairs(rightColumnItems) do
                local itemY = startY + (i - 1) * itemHeight
                local toggleX = rightX + 200
                local toggleY = itemY + 7
                if IsMouseOver(toggleX, toggleY, 32, 14) then
                    if item.feature == "hud" then
                        Features.hud.enabled = not Features.hud.enabled
                    end
                    InputStates.lastLeftMouse = leftPressed
                    return
                end
            end
        else
            local toggleX = leftX + 200
            for i, item in ipairs(visibleItems) do
                local itemY = startY + (i - 1) * itemHeight
                local toggleY = itemY + 7
                
                if IsMouseOver(toggleX, toggleY, 32, 14) then
                -- Toggle the feature
                if item.feature == "healcover" then
                    Features.healCover.enabled = not Features.healCover.enabled
                elseif item.feature == "nocombat" then
                    Features.noCombatStance.enabled = not Features.noCombatStance.enabled
                elseif item.feature == "performance" then
                    Features.performance.enabled = not Features.performance.enabled
                elseif item.feature == "keyvis" then
                    Features.keyvis.enabled = not Features.keyvis.enabled
                elseif item.feature == "hud" then
                    Features.hud.enabled = not Features.hud.enabled
                elseif item.feature == "esp" then
                    Features.esp.enabled = not Features.esp.enabled
                elseif item.feature == "espbox" then
                    Features.esp.showBox = not Features.esp.showBox
                elseif item.feature == "espname" then
                    Features.esp.showName = not Features.esp.showName
                elseif item.feature == "esphealth" then
                    Features.esp.showHealth = not Features.esp.showHealth
                elseif item.feature == "espskeleton" then
                    Features.esp.showSkeleton = not Features.esp.showSkeleton
                elseif item.feature == "espdistance" then
                    Features.esp.showDistance = not Features.esp.showDistance
                elseif item.feature == "rainbow" then
                    Features.rainbowMode.enabled = not Features.rainbowMode.enabled
                elseif item.feature == "watermark" then
                    Features.watermark.enabled = not Features.watermark.enabled
                elseif item.feature == "editmode" then
                    Features.editMode.enabled = not Features.editMode.enabled
                elseif item.feature == "fpsboost" then
                    Features.fpsBoost.enabled = not Features.fpsBoost.enabled
                elseif item.feature == "ramvehicles" then
                    Features.ramVehicles.enabled = not Features.ramVehicles.enabled
                elseif item.feature == "carthrow" then
                    Features.carThrow.enabled = not Features.carThrow.enabled
                elseif item.feature == "caryeet" then
                    Features.carYeet.enabled = not Features.carYeet.enabled
                elseif item.feature == "ragdollplayers" then
                    Features.ragdollPlayers.enabled = not Features.ragdollPlayers.enabled
                end
                InputStates.lastLeftMouse = leftPressed
                return
            end
        end
        end
        
        -- Toggle items (dynamically based on visible items)
        if idx > 0 and idx <= #visibleItems then
            local item = visibleItems[idx]
            if item.feature == "healcover" then
                Features.healCover.enabled = not Features.healCover.enabled
            elseif item.feature == "nocombat" then
                Features.noCombatStance.enabled = not Features.noCombatStance.enabled
            elseif item.feature == "performance" then
                Features.performance.enabled = not Features.performance.enabled
            elseif item.feature == "keyvis" then
                Features.keyvis.enabled = not Features.keyvis.enabled
            elseif item.feature == "hud" then
                Features.hud.enabled = not Features.hud.enabled
            elseif item.feature == "esp" then
                Features.esp.enabled = not Features.esp.enabled
            elseif item.feature == "espbox" then
                Features.esp.showBox = not Features.esp.showBox
            elseif item.feature == "espname" then
                Features.esp.showName = not Features.esp.showName
            elseif item.feature == "esphealth" then
                Features.esp.showHealth = not Features.esp.showHealth
            elseif item.feature == "espskeleton" then
                Features.esp.showSkeleton = not Features.esp.showSkeleton
            elseif item.feature == "espdistance" then
                Features.esp.showDistance = not Features.esp.showDistance
            elseif item.feature == "rainbow" then
                Features.rainbowMode.enabled = not Features.rainbowMode.enabled
            elseif item.feature == "watermark" then
                Features.watermark.enabled = not Features.watermark.enabled
            elseif item.feature == "editmode" then
                Features.editMode.enabled = not Features.editMode.enabled
            elseif item.feature == "fpsboost" then
                Features.fpsBoost.enabled = not Features.fpsBoost.enabled
            elseif item.feature == "ramvehicles" then
                Features.ramVehicles.enabled = not Features.ramVehicles.enabled
            elseif item.feature == "carthrow" then
                Features.carThrow.enabled = not Features.carThrow.enabled
            elseif item.feature == "caryeet" then
                Features.carYeet.enabled = not Features.carYeet.enabled
            elseif item.feature == "ragdollplayers" then
                Features.ragdollPlayers.enabled = not Features.ragdollPlayers.enabled
            end
        -- Action buttons (13-15)
        elseif idx == 13 then
            -- Enable All
            Features.healCover.enabled = true
            Features.noCombatStance.enabled = true
            Features.performance.enabled = true
            Features.keyvis.enabled = true
            Features.hud.enabled = true
            Features.esp.enabled = true
            Features.rainbowMode.enabled = true
            Features.watermark.enabled = true
            Features.editMode.enabled = true
            Features.fpsBoost.enabled = true
        elseif idx == 14 then
            -- Disable All
            Features.healCover.enabled = false
            Features.noCombatStance.enabled = false
            Features.performance.enabled = false
            Features.keyvis.enabled = false
            Features.hud.enabled = false
            Features.esp.enabled = false
            Features.rainbowMode.enabled = false
            Features.watermark.enabled = false
            Features.editMode.enabled = false
            Features.fpsBoost.enabled = false
        elseif idx == 15 then
            -- Close Menu
            Features.menu.enabled = false
        end
    end
    
    -- ESP Preview close button
    if Features.espPreview.enabled then
        local preview = Features.espPreview
        local closeX, closeY = preview.x + preview.w - 30, preview.y + 10
        if IsMouseOver(closeX - 12, closeY - 12, 24, 24) then
            Features.espPreview.enabled = false
            InputStates.lastLeftMouse = leftPressed
            return
        end
    end
    
    InputStates.lastLeftMouse = leftPressed
end

-- ============================================================
-- FEATURE 2: PERFORMANCE MONITOR (CLEAN)
-- ============================================================

local function UpdatePerformance()
    local p = Features.performance
    local currentTime = GetGameTimer()
    
    if p.lastFrameTime == 0 then
        p.lastFrameTime = currentTime
        p.lastUpdateTime = currentTime
        return
    end
    
    local deltaTime = currentTime - p.lastFrameTime
    if deltaTime > 0 then
        p.currentFPS = math.floor(1000 / deltaTime)
    end
    
    -- Only update display FPS every 1 second to prevent flickering
    if (currentTime - p.lastUpdateTime) >= 1000 then
        p.displayFPS = p.currentFPS
        p.lastUpdateTime = currentTime
    end
    
    -- Initialize displayFPS on first run
    if p.displayFPS == 0 then
        p.displayFPS = p.currentFPS
    end
    
    p.lastFrameTime = currentTime
end

local function RenderPerformance()
    if not Features.performance.enabled then return end
    
    local p = Features.performance
    local x, y = p.x, p.y
    local w, h = 180, 80 -- Increased size for better aesthetics
    
    -- Drag indicator with reduced glow
    if p.dragging then
        DrawGlow(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.2)
    end
    
    -- Background with reduced glow
    DrawGlow(x, y, w, h, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.08)
    DrawRoundedRect(x, y, w, h, 0.05, 0.08, 0.12, 0.95)
    
    -- Top header bar with gradient
    DrawGradientRect(x, y, w, 30, 0.08, 0.12, 0.18, 0.06, 0.10, 0.15, 0.9)
    DrawRoundedRect(x, y + 30, w, 2, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.6)
    
    -- Icon circle
    Susano.DrawCircle(x + 15, y + 15, 10, true, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.3, 1, 16)
    Susano.DrawCircle(x + 15, y + 15, 7, false, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.8, 2, 16)
    
    -- Title
    Susano.DrawText(x + 30, y + 8, "Performance", 16, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
    
    -- FPS display with dynamic color - clean and sharp
    local fpsColor = p.displayFPS >= 60 and GALAXY.CYAN_GLOW or (p.displayFPS >= 30 and {1, 0.8, 0.3} or GALAXY.COSMIC_PINK)
    local fpsText = tostring(p.displayFPS)
    local fpsSize = 24 -- Smaller size for crisp rendering
    local fpsY = y + 38
    
    -- Use GetTextWidth for perfect centering
    local fpsWidth = Susano.GetTextWidth(fpsText, fpsSize)
    local fpsX = x + (w / 2) - (fpsWidth / 2)
    
    -- Single clean render - no multiple layers that cause blur
    Susano.DrawText(fpsX, fpsY, fpsText, fpsSize, fpsColor[1], fpsColor[2], fpsColor[3], 1)
    
    -- "FPS" label centered below
    local labelText = "FPS"
    local labelSize = 13
    local labelWidth = Susano.GetTextWidth(labelText, labelSize)
    Susano.DrawText(x + (w / 2) - (labelWidth / 2), fpsY + 28, labelText, labelSize, 0.6, 0.65, 0.7, 0.9)
end

-- ============================================================
-- FEATURE 3: KEY PRESS VISUALIZER
-- ============================================================

local KeyDefs = {
    {vk = 0x57, label = "W", x = 1, y = 0},
    {vk = 0x41, label = "A", x = 0, y = 1},
    {vk = 0x53, label = "S", x = 1, y = 1},
    {vk = 0x44, label = "D", x = 2, y = 1},
    {vk = 0x20, label = "SPC", x = 0.5, y = 2, w = 2},
    {vk = 0x01, label = "LMB", x = 4, y = 0},
    {vk = 0x02, label = "RMB", x = 5, y = 0},
}

for _, key in ipairs(KeyDefs) do
    Features.keyvis.keyStates[key.vk] = {pressed = false, anim = 0}
end

local function RenderKeyVisualizer()
    if not Features.keyvis.enabled then return end
    
    local kv = Features.keyvis
    local keySize = 45
    local spacing = 6
    local baseX = kv.x
    local baseY = kv.y
    
    -- Drag indicator
    if kv.dragging then
        DrawGlow(baseX - 10, baseY - 35, 320, 195, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.15)
    end
    
    -- Background panel with reduced glow
    DrawGlow(baseX - 10, baseY - 10, 320, 160, GALAXY.MAGENTA[1], GALAXY.MAGENTA[2], GALAXY.MAGENTA[3], 0.08)
    DrawRoundedRect(baseX - 10, baseY - 10, 320, 160, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.85)
    
    -- Title with gradient
    DrawGradientRect(baseX - 10, baseY - 35, 320, 22, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3],
                     GALAXY.NEBULA_BLUE[1], GALAXY.NEBULA_BLUE[2], GALAXY.NEBULA_BLUE[3], 0.7)
    Susano.DrawText(baseX, baseY - 30, "KEYPRESS", 15, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
    
    for _, key in ipairs(KeyDefs) do
        local down = Susano.GetAsyncKeyState(key.vk)
        local state = kv.keyStates[key.vk]
        
        if down and not state.pressed then
            state.pressed = true
            state.anim = 1
        elseif not down and state.pressed then
            state.pressed = false
        end
        
        if state.anim > 0 then
            state.anim = state.anim - 0.1
        end
        
        local keyW = (key.w or 1) * keySize + ((key.w or 1) - 1) * spacing
        local x = baseX + key.x * (keySize + spacing)
        local y = baseY + key.y * (keySize + spacing)
        
        local scale = 1 - (state.anim * 0.1)
        local scaledW = keyW * scale
        local scaledH = keySize * scale
        local offsetX = (keyW - scaledW) / 2
        local offsetY = (keySize - scaledH) / 2
        
        if state.pressed then
            -- Pressed key with galaxy glow
            DrawGlow(x + offsetX, y + offsetY, scaledW, scaledH, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.5)
            DrawGradientRect(x + offsetX, y + offsetY, scaledW, scaledH, 
                           GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3],
                           GALAXY.MAGENTA[1], GALAXY.MAGENTA[2], GALAXY.MAGENTA[3], 0.95)
            DrawOutlineRect(x + offsetX, y + offsetY, scaledW, scaledH, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 1, 2)
        else
            -- Unpressed key
            DrawRoundedRect(x + offsetX, y + offsetY, scaledW, scaledH, GALAXY.DARK_SPACE[1] * 2, GALAXY.DARK_SPACE[2] * 2, GALAXY.DARK_SPACE[3] * 2, 0.8)
            DrawOutlineRect(x + offsetX, y + offsetY, scaledW, scaledH, GALAXY.DEEP_PURPLE[1], GALAXY.DEEP_PURPLE[2], GALAXY.DEEP_PURPLE[3], 0.5, 2)
        end
        
        local textX = x + (keyW - #key.label * 8) / 2
        local textY = y + (keySize - 15) / 2
        local textColor = state.pressed and GALAXY.STAR_WHITE or {0.7, 0.7, 0.8}
        Susano.DrawText(textX, textY, key.label, 15, textColor[1], textColor[2], textColor[3], 1)
    end
end

-- ============================================================
-- FEATURE 4: LOADING ANIMATION
-- ============================================================

local function RenderLoadingAnimation()
    local load = Features.loading
    if not load.active then return end
    
    -- Safety check: if startTime is 0, initialize it now
    if load.startTime == 0 then
        load.startTime = GetGameTimer()
    end
    
    -- Calculate animation progress (0 to 1)
    local currentTime = GetGameTimer()
    local elapsed = (currentTime - load.startTime) / 1000
    local loadDuration = 2.5 -- Animation to 100%
    local holdDuration = 2.0 -- Hold at 100%
    local totalDuration = loadDuration + holdDuration
    
    -- Safety: disable after 10 seconds regardless
    if elapsed > 10 then
        load.active = false
        return
    end
    
    -- Quick skip: Press ENTER to skip loading animation
    local enterDown, enterPressed = Susano.GetAsyncKeyState(0x0D) -- Enter key
    if enterPressed then
        load.active = false
        return
    end
    
    -- Smooth easing function (ease out cubic)
    local function easeOutCubic(t)
        return 1 - math.pow(1 - t, 3)
    end
    
    if elapsed < loadDuration then
        -- Loading phase with smooth easing
        local rawProgress = elapsed / loadDuration
        load.progress = easeOutCubic(rawProgress)
        -- Keep at 100% without fading out to dark
        if load.progress >= 100 then
            if load.holdTime >= 2000 then -- Hold for 2 seconds at 100%
                load.active = false
                -- Enable watermark after loading ends
                Features.watermark.enabled = true
                return
            end
            alpha = 1 -- Stay at full brightness
        end
    elseif elapsed < totalDuration then
        -- Hold at 100%
        load.progress = 1
        load.holdTime = elapsed - loadDuration
    else
        -- Fade out and end
        load.active = false
        -- Enable watermark after loading ends
        Features.watermark.enabled = true
        return
    end
    
    local screenW = CONFIG.SCREEN_W
    local screenH = CONFIG.SCREEN_H
    
    -- Keep at full brightness - no fade out to dark
    local fadeOutAlpha = 1
    
    -- Full screen dark overlay - consistent brightness throughout
    local overlayAlpha = 0.75 -- Keep constant at moderate level
    DrawRoundedRect(0, 0, screenW, screenH, 0, 0, 0, overlayAlpha)
    
    -- Calculate position (moves from bottom to center, perfectly centered)
    local startY = screenH + 200
    local endY = (screenH / 2) - 100
    local y = startY + (endY - startY) * easeOutCubic(math.min(load.progress * 1.2, 1))
    
    local w = 500
    local h = 200
    local x = (screenW / 2) - (w / 2) -- Perfectly centered
    
    -- Fade in alpha
    local alpha = math.min(load.progress * 2.5, 1) * fadeOutAlpha
    
    -- Logo box with reduced glow
    DrawGlow(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.2 * alpha)
    DrawGradientRect(x, y, w, h, 
                     GALAXY.DEEP_PURPLE[1], GALAXY.DEEP_PURPLE[2], GALAXY.DEEP_PURPLE[3],
                     GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.95 * alpha)
    
    -- Border glow
    DrawOutlineRect(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.9 * alpha, 3)
    
    -- Title in upper area - 28px for optimal sharpness
    local titleText = "VOID ENGINE BETA"
    local titleSize = 28
    local titleWidth = Susano.GetTextWidth(titleText, titleSize)
    local titleX = x + (w / 2) - (titleWidth / 2) -- Perfectly centered using GetTextWidth
    local titleY = y + 40 -- Position in upper area of box
    
    if CustomFonts.loaded and CustomFonts.title then
        Susano.PushFont(CustomFonts.title)
    end
    Susano.DrawText(titleX, titleY, titleText, titleSize, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], alpha)
    if CustomFonts.loaded and CustomFonts.title then
        Susano.PopFont()
    end
    
    -- Subtitle message centered using GetTextWidth for precision
    local subtitleText = "Please wait a moment..."
    local subtitleSize = 16
    local subtitleWidth = Susano.GetTextWidth(subtitleText, subtitleSize)
    local subtitleX = x + (w / 2) - (subtitleWidth / 2) -- Perfectly centered
    local subtitleY = y + 95 -- Between title and progress bar
    Susano.DrawText(subtitleX, subtitleY, subtitleText, subtitleSize, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * 0.85)
    
    -- Loading bar
    local barW = w - 60
    local barH = 10
    local barX = x + 30
    local barY = y + h - 50
    
    DrawRoundedRect(barX, barY, barW, barH, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.8 * alpha)
    
    -- Progress bar with gradient
    local progressW = barW * load.progress
    if progressW > 0 then
        DrawGradientRect(barX, barY, progressW, barH,
                        GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3],
                        GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha)
        -- Reduced glow on progress bar
        DrawGlow(barX, barY, progressW, barH, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.15 * alpha)
    end
    
    -- Loading text (centered) - higher quality with dynamic centering
    local loadText = string.format("Loading... %d%%", math.floor(load.progress * 100))
    local loadTextSize = 18
    local loadTextWidth = Susano.GetTextWidth(loadText, loadTextSize)
    local textX = x + (w / 2) - (loadTextWidth / 2) -- Perfectly centered
    Susano.DrawText(textX, y + h - 28, loadText, loadTextSize, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], alpha * 0.8)
    
    -- Particles effect (smoother orbit)
    for i = 1, 15 do
        local time = elapsed * 1.5
        local angle = (time * 60 + i * 24) * (math.pi / 180)
        local radius = 170 + math.sin(time * 2 + i) * 25
        local px = x + w/2 + math.cos(angle) * radius
        local py = y + h/2 + math.sin(angle) * radius
        local particleAlpha = alpha * (0.4 + math.sin(time * 8 + i) * 0.3)
        
        Susano.DrawCircle(px, py, 5, true, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], particleAlpha, 1, 12)
    end
end

-- ============================================================
-- FEATURE 5: HIT LOG SYSTEM
-- ============================================================

-- Add hit to log
local function AddHit(playerName, bodyPart, damage)
    local hit = {
        player = playerName,
        part = bodyPart,
        damage = damage,
        time = GetGameTimer(),
        fadeTime = 2000, -- 2 seconds
        slideProgress = 0
    }
    
    table.insert(Features.hitlog.hits, 1, hit)
    
    -- Keep only max hits
    while #Features.hitlog.hits > Features.hitlog.maxHits do
        table.remove(Features.hitlog.hits)
    end
end

-- Get body part name
local function GetBodyPartName(boneId)
    local parts = {
        [31086] = "HEAD",
        [24818] = "NECK", 
        [11816] = "PELVIS",
        [24816] = "LEFT ARM",
        [40269] = "RIGHT ARM",
        [58271] = "LEFT LEG",
        [63931] = "RIGHT LEG",
        [24817] = "SPINE",
        [64729] = "LEFT HAND",
        [28422] = "RIGHT HAND",
    }
    return parts[boneId] or "BODY"
end

local function RenderHitLog()
    if not Features.hitlog.enabled then return end
    
    local hl = Features.hitlog
    local baseX = hl.x
    local baseY = hl.y
    local currentTime = GetGameTimer()
    
    if #hl.hits == 0 then return end
    
    -- Render each hit as a slide-in message
    local yOffset = 0
    for i = #hl.hits, 1, -1 do -- Render from bottom to top
        local hit = hl.hits[i]
        local elapsed = currentTime - hit.time
        
        -- Update slide animation
        if hit.slideProgress < 1 then
            hit.slideProgress = math.min(1, hit.slideProgress + 0.15)
        end
        
        -- Calculate fade (fade in first 200ms, fade out last 500ms)
        local alpha = 1
        if elapsed < 200 then
            alpha = elapsed / 200
        elseif elapsed > hit.fadeTime - 500 then
            alpha = (hit.fadeTime - elapsed) / 500
        end
        
        if alpha > 0 then
            -- Slide animation (ease out)
            local slideOffset = (1 - hit.slideProgress) * -150
            local slideEase = 1 - math.pow(1 - hit.slideProgress, 3)
            local xPos = baseX + slideOffset
            local yPos = baseY + yOffset
            
            local w = 250
            local h = 35
            
            -- Background with glow
            DrawGlow(xPos, yPos, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.4 * alpha * slideEase)
            DrawRoundedRect(xPos, yPos, w, h, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.9 * alpha * slideEase)
            
            -- Left border accent
            DrawRoundedRect(xPos, yPos, 4, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 1 * alpha * slideEase)
            
            -- Hit text
            local hitText = string.format("HIT %s [%s] -%d HP", hit.player, hit.part, hit.damage)
            Susano.DrawText(xPos + 12, yPos + 10, hitText, 14, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], alpha * slideEase)
            
            yOffset = yOffset + h + 5
        else
            -- Remove faded hits
            table.remove(hl.hits, i)
        end
    end
end

-- Track entity health to detect actual hits with real damage
local trackedEntities = {}

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100) -- Check every 100ms
        
        if Features.hitlog.enabled then
            local playerPed = PlayerPedId()
            local allPeds = GetGamePool('CPed')
            
            for _, entity in ipairs(allPeds) do
                if entity ~= playerPed and DoesEntityExist(entity) then
                    local currentHealth = GetEntityHealth(entity)
                    
                    -- Initialize tracking for new entities
                    if not trackedEntities[entity] then
                        trackedEntities[entity] = currentHealth
                    else
                        local previousHealth = trackedEntities[entity]
                        
                        -- Check if health decreased (damage taken)
                        if currentHealth < previousHealth and currentHealth > 0 then
                            local damage = previousHealth - currentHealth
                            
                            -- Check if WE caused the damage
                            if HasEntityBeenDamagedByEntity(entity, playerPed, 1) then
                                -- Get target name
                                local targetName = "NPC"
                                if IsPedAPlayer(entity) then
                                    local playerId = NetworkGetPlayerIndexFromPed(entity)
                                    if playerId ~= -1 then
                                        targetName = GetPlayerName(playerId)
                                    end
                                end
                                
                                -- Get body part hit
                                local bodyPart = "BODY"
                                local success, boneHit = GetPedLastDamageBone(entity)
                                if success then
                                    bodyPart = GetBodyPartName(boneHit)
                                end
                                
                                -- Add to log with REAL damage
                                AddHit(targetName, bodyPart, math.floor(damage))
                                
                                -- Clear damage flag
                                ClearEntityLastDamageEntity(entity)
                            end
                        end
                        
                        -- Update tracked health
                        trackedEntities[entity] = currentHealth
                    end
                end
            end
            
            -- Clean up dead/removed entities
            for entity, _ in pairs(trackedEntities) do
                if not DoesEntityExist(entity) then
                    trackedEntities[entity] = nil
                end
            end
        end
    end
end)

-- ============================================================
-- FEATURE 6: CUSTOM HUD
-- ============================================================

local function RenderCustomHUD()
    if not Features.hud.enabled then return end
    
    local ped = PlayerPedId()
    if not ped or not DoesEntityExist(ped) then return end
    
    local hud = Features.hud
    local x, y = hud.x, hud.y
    local width = hud.w * hud.scale
    local height = hud.h * hud.scale
    
    -- Drag indicator
    if hud.dragging then
        DrawGlow(x, y, width, height, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.15)
    end
    
    -- Background with reduced glow
    DrawGlow(x, y, width, height, GALAXY.MAGENTA[1], GALAXY.MAGENTA[2], GALAXY.MAGENTA[3], 0.08)
    DrawRoundedRect(x, y, width, height, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.88)
    
    -- Hit flash effect
    if hud.hitEffect > 0 then
        DrawRoundedRect(x, y, width, height, 1, 0.2, 0.2, hud.hitEffect * 0.3)
    end
    
    -- Health
    local health = GetEntityHealth(ped) - 100
    local maxHealth = GetEntityMaxHealth(ped) - 100
    local healthPercent = math.max(0, math.min(100, (health / maxHealth) * 100))
    
    Susano.DrawText(x + 10, y + 10, "HEALTH", 14, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 1)
    
    -- Simple health bar (no segments)
    local barWidth = width - 20
    local barHeight = 15
    local barY = y + 28
    
    -- Background bar
    DrawRoundedRect(x + 10, barY, barWidth, barHeight, GALAXY.DARK_SPACE[1] * 1.5, GALAXY.DARK_SPACE[2] * 1.5, GALAXY.DARK_SPACE[3] * 1.5, 0.9)
    
    -- Filled health bar with gradient
    local healthBarWidth = barWidth * (healthPercent / 100)
    if healthBarWidth > 0 then
        DrawGradientRect(x + 10, barY, healthBarWidth, barHeight,
                        GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3],
                        GALAXY.MAGENTA[1], GALAXY.MAGENTA[2], GALAXY.MAGENTA[3], 0.9)
        -- Glow on top
        DrawRoundedRect(x + 10, barY, healthBarWidth, 3, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 1)
    end
    
    -- Warning glow when low health
    if healthPercent < 30 then
        local pulse = 0.5 + math.sin(GetGameTimer() / 200) * 0.5
        DrawGlow(x + 10, barY, barWidth, barHeight, 1, 0.1, 0.1, pulse * 0.3)
    end
    
    -- Health percentage text
    local healthText = string.format("%.0f%%", healthPercent)
    local healthTextWidth = Susano.GetTextWidth(healthText, 13)
    Susano.DrawText(x + (width / 2) - (healthTextWidth / 2), barY + 1, healthText, 13, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
    
    -- Armor
    local armor = GetPedArmour(ped)
    Susano.DrawText(x + 10, y + 50, "ARMOR", 14, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 1)
    
    -- Simple armor bar (no segments)
    local armorBarY = y + 68
    
    -- Background bar
    DrawRoundedRect(x + 10, armorBarY, barWidth, barHeight, GALAXY.DARK_SPACE[1] * 1.5, GALAXY.DARK_SPACE[2] * 1.5, GALAXY.DARK_SPACE[3] * 1.5, 0.9)
    
    -- Filled armor bar with gradient
    local armorBarWidth = barWidth * (armor / 100)
    if armorBarWidth > 0 then
        DrawGradientRect(x + 10, armorBarY, armorBarWidth, barHeight,
                        GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3],
                        GALAXY.NEBULA_BLUE[1], GALAXY.NEBULA_BLUE[2], GALAXY.NEBULA_BLUE[3], 0.9)
        -- Glow on top
        DrawRoundedRect(x + 10, armorBarY, armorBarWidth, 3, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 1)
    end
    
    -- Warning glow when low armor
    if armor > 0 and armor < 30 then
        local pulse = 0.5 + math.sin(GetGameTimer() / 250) * 0.5
        DrawGlow(x + 10, armorBarY, barWidth, barHeight, 0.2, 0.6, 1, pulse * 0.3)
    end
    
    -- Armor percentage text
    local armorText = string.format("%d%%", armor)
    local armorTextWidth = Susano.GetTextWidth(armorText, 13)
    Susano.DrawText(x + (width / 2) - (armorTextWidth / 2), armorBarY + 1, armorText, 13, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
end

-- ============================================================
-- FEATURE 7: COMBAT HUD (STATS TRACKER)
-- ============================================================

-- Track combat statistics
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if Features.combatHud.enabled then
            local ped = PlayerPedId()
            local currentTime = GetGameTimer()
            
            -- Track shots fired
            if IsPedShooting(ped) then
                if currentTime - Features.combatHud.lastShotTime > 100 then
                    Features.combatHud.shotsFired = Features.combatHud.shotsFired + 1
                    Features.combatHud.lastShotTime = currentTime
                    
                    -- Check if we hit something
                    local hasHit, hitEntity = GetEntityPlayerIsFreeAimingAt(PlayerId())
                    if hasHit and IsEntityAPed(hitEntity) then
                        Features.combatHud.shotsHit = Features.combatHud.shotsHit + 1
                    end
                end
            end
            
            -- Clean up old damage entries (keep last 1 second for DPS)
            local damageWindow = Features.combatHud.damageWindow
            for i = #damageWindow, 1, -1 do
                if currentTime - damageWindow[i].time > 1000 then
                    table.remove(damageWindow, i)
                end
            end
        end
    end
end)

-- Hook into hit log to track damage
local originalAddHit = AddHit
function AddHit(playerName, bodyPart, damage)
    -- Track damage for combat HUD
    if Features.combatHud.enabled then
        Features.combatHud.totalDamage = Features.combatHud.totalDamage + damage
        table.insert(Features.combatHud.damageWindow, {damage = damage, time = GetGameTimer()})
    end
    
    -- Call original function
    originalAddHit(playerName, bodyPart, damage)
end

local function RenderCombatHUD()
    if not Features.combatHud.enabled then return end
    
    local ch = Features.combatHud
    local x, y = ch.x, ch.y
    local width = 220
    local height = 110
    
    -- Drag indicator
    if ch.dragging then
        DrawGlow(x, y, width, height, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.15)
    end
    
    -- Background with reduced glow
    DrawGlow(x, y, width, height, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.08)
    DrawRoundedRect(x, y, width, height, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.92)
    
    -- Top header
    DrawGradientRect(x, y, width, 28, 0.08, 0.12, 0.18, 0.06, 0.10, 0.15, 0.9)
    DrawRoundedRect(x, y + 28, width, 2, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.6)
    
    -- Title
    Susano.DrawCircle(x + 15, y + 14, 8, true, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.3, 1, 16)
    Susano.DrawCircle(x + 15, y + 14, 5, false, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.8, 2, 16)
    Susano.DrawText(x + 28, y + 7, "Combat Stats", 15, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
    
    -- Calculate stats
    local accuracy = ch.shotsFired > 0 and (ch.shotsHit / ch.shotsFired * 100) or 0
    
    -- Calculate DPS (damage in last 1 second)
    local dps = 0
    for _, dmg in ipairs(ch.damageWindow) do
        dps = dps + dmg.damage
    end
    
    local yPos = y + 42
    
    -- Accuracy
    Susano.DrawText(x + 10, yPos, "Accuracy:", 14, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.9)
    Susano.DrawText(x + width - 50, yPos, string.format("%.0f%%", accuracy), 14, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
    
    yPos = yPos + 28
    
    -- DPS
    Susano.DrawText(x + 10, yPos, "Damage/sec:", 14, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.9)
    Susano.DrawText(x + width - 50, yPos, tostring(dps), 14, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
end

-- ============================================================
-- COMBAT FEATURES
-- ============================================================

-- Heal Behind Cover - Heal when in cover
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000) -- Check every second
        
        if Features.healCover.enabled then
            local ped = PlayerPedId()
            
            -- Check if player is in cover
            if IsPedInCover(ped, false) then
                local health = GetEntityHealth(ped)
                local maxHealth = GetEntityMaxHealth(ped)
                
                if health < maxHealth then
                    SetEntityHealth(ped, math.min(health + 5, maxHealth))
                end
            end
        end
    end
end)

-- No Combat Stance - Prevents weapon aiming stance
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if Features.noCombatStance.enabled then
            local ped = PlayerPedId()
            
            -- Disable combat crouch/stance
            SetPedUsingActionMode(ped, false, -1, "DEFAULT_ACTION")
            SetPedStealthMovement(ped, false, "DEFAULT_ACTION")
        end
    end
end)

-- ============================================================
-- ENHANCED HUD TRACKING
-- ============================================================

-- Track health/armor changes for segment animations
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(50)
        
        if Features.hud.enabled then
            local ped = PlayerPedId()
            if ped and DoesEntityExist(ped) then
                local currentHealth = GetEntityHealth(ped)
                local currentArmor = GetPedArmour(ped)
                local hud = Features.hud
                
                -- Detect health loss
                if currentHealth < hud.lastHealth then
                    hud.hitEffect = 1.0 -- Trigger hit flash
                    -- Add cracked segment animation
                    local damageTaken = hud.lastHealth - currentHealth
                    table.insert(hud.healthSegments, {time = GetGameTimer(), damage = damageTaken, fade = 1.0})
                end
                
                -- Detect armor loss
                if currentArmor < hud.lastArmor then
                    hud.hitEffect = 1.0
                    local damageTaken = hud.lastArmor - currentArmor
                    table.insert(hud.armorSegments, {time = GetGameTimer(), damage = damageTaken, fade = 1.0})
                end
                
                -- Fade out hit effect
                if hud.hitEffect > 0 then
                    hud.hitEffect = math.max(0, hud.hitEffect - 0.1)
                end
                
                -- Update tracked values
                hud.lastHealth = currentHealth
                hud.lastArmor = currentArmor
                
                -- Clean up old segments
                for i = #hud.healthSegments, 1, -1 do
                    hud.healthSegments[i].fade = hud.healthSegments[i].fade - 0.02
                    if hud.healthSegments[i].fade <= 0 then
                        table.remove(hud.healthSegments, i)
                    end
                end
                
                for i = #hud.armorSegments, 1, -1 do
                    hud.armorSegments[i].fade = hud.armorSegments[i].fade - 0.02
                    if hud.armorSegments[i].fade <= 0 then
                        table.remove(hud.armorSegments, i)
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- CRITICAL HIT PARTICLE BURST EFFECT
-- ============================================================

local function RenderCriticalHitEffect()
    local hud = Features.hud
    local crit = hud.critEffect
    
    if not crit.active then return end
    
    local currentTime = GetGameTimer()
    local elapsed = (currentTime - crit.time) / 1000
    
    -- Effect lasts 1 second
    if elapsed > 1.0 then
        crit.active = false
        return
    end
    
    -- ✨ ENHANCED: Controller Vibration
    if Features.critAlerts.enabled and Features.critAlerts.vibration and elapsed < 0.3 then
        -- Pulse vibration effect
        local vibIntensity = math.floor((1 - elapsed / 0.3) * 255)
        SetControlNormal(0, 27, vibIntensity / 255) -- Trigger vibration
    end
    
    -- Update and render particles
    for i = #crit.particles, 1, -1 do
        local p = crit.particles[i]
        
        -- Update particle position
        p.x = p.x + p.vx
        p.y = p.y + p.vy
        p.vy = p.vy + 0.5 -- Gravity
        p.life = p.life - 0.05
        
        if p.life > 0 then
            local particleX = crit.x + p.x
            local particleY = crit.y + p.y
            
            -- Draw particle with fade
            local alpha = p.life
            Susano.DrawCircle(particleX, particleY, p.size, true, 1, 0.8, 0.2, alpha, 1, 12)
            -- Inner glow
            Susano.DrawCircle(particleX, particleY, p.size - 1, true, 1, 1, 0.5, alpha * 0.8, 1, 10)
        else
            table.remove(crit.particles, i)
        end
    end
    
    -- ✨ ENHANCED: Screen Flash Effect
    if Features.critAlerts.enabled and elapsed < 0.2 then
        local flashAlpha = (1 - elapsed / 0.2) * 0.4 -- Increased intensity
        DrawRoundedRect(0, 0, CONFIG.SCREEN_W, CONFIG.SCREEN_H, 1, 0.9, 0.3, flashAlpha)
        
        -- ✨ Screen Shake Effect
        if Features.critAlerts.screenShake then
            local shakeIntensity = (1 - elapsed / 0.2) * 5
            GameplayCamShake("SMALL_EXPLOSION_SHAKE", shakeIntensity)
        end
    end
    
    -- "CRITICAL!" text with enhanced effects
    if elapsed < 0.8 then
        local textAlpha = elapsed < 0.1 and (elapsed / 0.1) or (elapsed < 0.6 and 1.0 or (1 - (elapsed - 0.6) / 0.2))
        local textScale = 1.0 + (1 - elapsed) * 0.5
        local textY = crit.y - 50 - (elapsed * 30)
        
        -- Multi-layer shadow for depth
        Susano.DrawText(crit.x - 60 + 3, textY + 3, "CRITICAL!", math.floor(24 * textScale), 0, 0, 0, textAlpha * 0.9)
        Susano.DrawText(crit.x - 60 + 2, textY + 2, "CRITICAL!", math.floor(24 * textScale), 0, 0, 0, textAlpha * 0.7)
        -- Main text
        Susano.DrawText(crit.x - 60, textY, "CRITICAL!", math.floor(24 * textScale), 1, 0.8, 0.2, textAlpha)
        -- Enhanced glow
        Susano.DrawText(crit.x - 61, textY - 1, "CRITICAL!", math.floor(24 * textScale), 1, 1, 0.5, textAlpha * 0.6)
        Susano.DrawText(crit.x - 62, textY - 2, "CRITICAL!", math.floor(24 * textScale), 1, 1, 0.8, textAlpha * 0.3)
    end
end

-- ============================================================
-- NEW FEATURE: 3D ESP (Using WorldToScreen API)
-- ============================================================

local function Render3DESP()
    if not Features.esp.enabled then return end
    
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    
    for _, playerId in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(playerId)
        
        if targetPed ~= playerPed and DoesEntityExist(targetPed) then
            local targetPos = GetEntityCoords(targetPed)
            local distance = #(playerPos - targetPos)
            
            if distance <= Features.esp.maxDistance then
                local headPos = GetPedBoneCoords(targetPed, 31086, 0.0, 0.0, 0.0)
                local footPos = vector3(targetPos.x, targetPos.y, targetPos.z - 1.0)
                
                local onScreenHead, headX, headY = GetScreenCoordFromWorldCoord(headPos.x, headPos.y, headPos.z + 0.3)
                local onScreenFoot, footX, footY = GetScreenCoordFromWorldCoord(footPos.x, footPos.y, footPos.z)
                
                if onScreenHead and onScreenFoot then
                    headX = headX * CONFIG.SCREEN_W
                    headY = headY * CONFIG.SCREEN_H
                    footX = footX * CONFIG.SCREEN_W
                    footY = footY * CONFIG.SCREEN_H
                    
                    local isDead = IsEntityDead(targetPed)
                    local isInVehicle = IsPedInAnyVehicle(targetPed, false)
                    
                    local boxH = footY - headY
                    local boxW = boxH * 0.4
                    local boxX = headX - (boxW / 2)
                    local boxY = headY
                    
                    if Features.esp.showBox then
                        local espColor = Features.esp.color
                        
                        if Features.esp.boxType == "2D" then
                            DrawOutlineRect(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], 0.8, 2)
                        elseif Features.esp.boxType == "2D Filled" then
                            DrawRoundedRect(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], 0.2)
                            DrawOutlineRect(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], 0.8, 2)
                        elseif Features.esp.boxType == "3D" then
                            DrawGlow(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], 0.2)
                            DrawOutlineRect(boxX, boxY, boxW, boxH, espColor[1], espColor[2], espColor[3], 0.8, 2)
                        elseif Features.esp.boxType == "Corners" then
                            local cornerSize = math.min(boxW, boxH) * 0.25
                            Susano.DrawLine(boxX, boxY, boxX + cornerSize, boxY, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            Susano.DrawLine(boxX, boxY, boxX, boxY + cornerSize, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            Susano.DrawLine(boxX + boxW, boxY, boxX + boxW - cornerSize, boxY, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            Susano.DrawLine(boxX + boxW, boxY, boxX + boxW, boxY + cornerSize, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            Susano.DrawLine(boxX, boxY + boxH, boxX + cornerSize, boxY + boxH, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            Susano.DrawLine(boxX, boxY + boxH, boxX, boxY + boxH - cornerSize, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            Susano.DrawLine(boxX + boxW, boxY + boxH, boxX + boxW - cornerSize, boxY + boxH, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            Susano.DrawLine(boxX + boxW, boxY + boxH, boxX + boxW, boxY + boxH - cornerSize, espColor[1], espColor[2], espColor[3], 0.8, 2)
                        end
                    end
                    
                    if Features.esp.showSkeleton then
                        local bones = {
                            -- Spine
                            {31086, 24816}, -- Head to Upper Spine
                            {24816, 23553}, -- Upper Spine to Pelvis
                            -- Left Arm
                            {24816, 45509}, -- Spine to L Upper Arm
                            {45509, 61163}, -- L Upper Arm to L Forearm
                            {61163, 18905}, -- L Forearm to L Hand
                            -- Right Arm
                            {24816, 40269}, -- Spine to R Upper Arm
                            {40269, 28252}, -- R Upper Arm to R Forearm
                            {28252, 57005}, -- R Forearm to R Hand
                            -- Left Leg
                            {23553, 51826}, -- Pelvis to L Thigh
                            {51826, 36864}, -- L Thigh to L Calf
                            {36864, 20781}, -- L Calf to L Foot
                            -- Right Leg
                            {23553, 58271}, -- Pelvis to R Thigh
                            {58271, 63931}, -- R Thigh to R Calf
                            {63931, 2108}, -- R Calf to R Foot
                        }
                        local espColor = Features.esp.color
                        for _, bone in ipairs(bones) do
                            local bone1Pos = GetPedBoneCoords(targetPed, bone[1], 0.0, 0.0, 0.0)
                            local bone2Pos = GetPedBoneCoords(targetPed, bone[2], 0.0, 0.0, 0.0)
                            local onScreen1, x1, y1 = GetScreenCoordFromWorldCoord(bone1Pos.x, bone1Pos.y, bone1Pos.z)
                            local onScreen2, x2, y2 = GetScreenCoordFromWorldCoord(bone2Pos.x, bone2Pos.y, bone2Pos.z)
                            if onScreen1 and onScreen2 then
                                x1, y1 = x1 * CONFIG.SCREEN_W, y1 * CONFIG.SCREEN_H
                                x2, y2 = x2 * CONFIG.SCREEN_W, y2 * CONFIG.SCREEN_H
                                Susano.DrawLine(x1, y1, x2, y2, espColor[1], espColor[2], espColor[3], 0.8, 2)
                            end
                        end
                    end
                    
                    -- Draw name if enabled
                    if Features.esp.showName then
                        local playerName = GetPlayerName(playerId)
                        local nameSize = 13
                        local nameWidth = Susano.GetTextWidth(playerName, nameSize)
                        
                        -- Background for name
                        DrawRoundedRect(headX - (nameWidth / 2) - 5, boxY - 25, nameWidth + 10, 20, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.8)
                        
                        -- Shadow
                        Susano.DrawText(headX - (nameWidth / 2) + 1, boxY - 21 + 1, playerName, nameSize, 0, 0, 0, 0.9)
                        -- Name with glow
                        Susano.DrawText(headX - (nameWidth / 2), boxY - 21, playerName, nameSize, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 1)
                    end
                    
                    -- Draw health bar if enabled
                    if Features.esp.showHealth then
                        local health = GetEntityHealth(targetPed)
                        local maxHealth = GetEntityMaxHealth(targetPed)
                        local healthPercent = math.max(0, math.min(1, health / maxHealth))
                        
                        -- Health bar background with border
                        local barW = boxW * 0.9
                        local barH = 6
                        local barX = headX - (barW / 2)
                        local barY = footY + 5
                        
                        DrawRoundedRect(barX - 1, barY - 1, barW + 2, barH + 2, 0.2, 0.2, 0.2, 0.9)
                        DrawRoundedRect(barX, barY, barW, barH, 0.1, 0.1, 0.1, 0.9)
                        
                        -- Health bar fill with darker green
                        local r = (1 - healthPercent) * 0.8
                        local g = healthPercent * 0.5
                        DrawRoundedRect(barX, barY, barW * healthPercent, barH, r, g, 0.0, 1)
                        
                        -- Health text with background
                        local healthText = tostring(math.floor(health))
                        local healthSize = 10
                        local healthWidth = Susano.GetTextWidth(healthText, healthSize)
                        Susano.DrawText(headX - (healthWidth / 2), barY - 1, healthText, healthSize, 1, 1, 1, 1)
                    end
                    
                    -- Status indicators
                    local statusY = footY + 15
                    if isDead then
                        local deadText = "[DEAD]"
                        local deadSize = 10
                        local deadWidth = Susano.GetTextWidth(deadText, deadSize)
                        Susano.DrawText(headX - (deadWidth / 2), statusY, deadText, deadSize, 1, 0.2, 0.2, 1)
                        statusY = statusY + 12
                    end
                    
                    if isInVehicle then
                        local vehText = "[IN VEHICLE]"
                        local vehSize = 9
                        local vehWidth = Susano.GetTextWidth(vehText, vehSize)
                        Susano.DrawText(headX - (vehWidth / 2), statusY, vehText, vehSize, 0.8, 0.8, 0.2, 0.9)
                        statusY = statusY + 12
                    end
                    
                    if Features.esp.showDistance then
                        local distText = string.format("%.0fm", distance)
                        local distSize = 10
                        local distWidth = Susano.GetTextWidth(distText, distSize)
                        DrawRoundedRect(headX - (distWidth / 2) - 3, statusY - 2, distWidth + 6, 14, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.7)
                        Susano.DrawText(headX - (distWidth / 2), statusY, distText, distSize, 0.9, 0.9, 0.9, 0.9)
                    end
                end
            end
        end
    end
end

-- ============================================================
-- NEW FEATURE: WATERMARK
-- ============================================================

local function RenderWatermark()
    if not Features.watermark.enabled then return end
    
    local wm = Features.watermark
    local x = wm.x
    local y = wm.y
    local time = GetGameTimer() / 1000
    
    -- Drag indicator
    if wm.dragging then
        DrawGlow(x, y, 170, 28, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.15)
    end
    
    -- Animated background
    local pulse = 0.7 + math.sin(time * 2) * 0.3
    DrawRoundedRect(x, y, 170, 28, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.85)
    DrawGlow(x, y, 170, 28, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], pulse * 0.1)
    
    -- Border with gradient effect
    local borderGlow = 0.5 + math.sin(time * 3) * 0.3
    DrawOutlineRect(x, y, 170, 28, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], borderGlow, 2)
    
    -- Icon
    Susano.DrawCircle(x + 15, y + 14, 8, true, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.4, 1, 16)
    Susano.DrawCircle(x + 15, y + 14, 5, false, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.9, 2, 16)
    
    -- Text with font
    if CustomFonts.loaded and CustomFonts.title then
        Susano.PushFont(CustomFonts.title)
    end
    
    Susano.DrawText(x + 30, y + 6, "VOID ENGINE", 14, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 1)
    Susano.DrawText(x + 30, y + 18, "v1.2 Beta", 10, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.8)
    
    if CustomFonts.loaded and CustomFonts.title then
        Susano.PopFont()
    end
end

-- ============================================================
-- ESP PREVIEW PANEL - Load External Module
-- ============================================================

-- Try to load from local file first, then from GitHub if not found
local espPreviewCode = LoadResourceFile(GetCurrentResourceName(), "esp_preview.lua")

if not espPreviewCode then
    print("^3[ESP Preview] Local file not found, trying GitHub...^0")
    
    -- GitHub raw URL (replace with your actual URL)
    local githubUrl = "https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/esp_preview.lua"
    
    PerformHttpRequest(githubUrl, function(statusCode, responseText, headers)
        if statusCode == 200 and responseText then
            print("^2[ESP Preview] Downloaded from GitHub!^0")
            local loadFunc, loadErr = load(responseText, "esp_preview.lua")
            if loadFunc then
                local success, execErr = pcall(loadFunc)
                if success then
                    print("^2[ESP Preview] Module loaded successfully from GitHub!^0")
                else
                    print("^1[ESP Preview] Error executing module: " .. tostring(execErr) .. "^0")
                end
            else
                print("^1[ESP Preview] Error loading module: " .. tostring(loadErr) .. "^0")
            end
        else
            print("^1[ESP Preview] Failed to download from GitHub (Status: " .. tostring(statusCode) .. ")^0")
            -- Fallback
            function RenderESPPreview()
                if Features.espPreview and Features.espPreview.enabled then
                    local x, y = Features.espPreview.x, Features.espPreview.y
                    Susano.DrawText(x + 20, y + 20, "ESP Preview not available", 14, 1, 0.3, 0.3, 1)
                end
            end
        end
    end, "GET")
else
    -- Local file found
    local loadFunc, loadErr = load(espPreviewCode, "esp_preview.lua")
    if loadFunc then
        local success, execErr = pcall(loadFunc)
        if success then
            print("^2[ESP Preview] Module loaded successfully from local file!^0")
        else
            print("^1[ESP Preview] Error executing module: " .. tostring(execErr) .. "^0")
        end
    else
        print("^1[ESP Preview] Error loading module: " .. tostring(loadErr) .. "^0")
    end
end

-- ============================================================
-- NEW FEATURE: FPS BOOSTER
-- ============================================================

-- FPS Booster runs as a background optimization
Citizen.CreateThread(function()
    while true do
        if Features.fpsBoost.enabled then
            -- Reduce draw distance for better FPS
            SetTimecycleModifier("cinema")
            
            -- Disable some expensive effects
            SetArtificialLightsState(true)
            
            Citizen.Wait(100)
        else
            -- Reset to normal
            ClearTimecycleModifier()
            SetArtificialLightsState(false)
            Citizen.Wait(1000)
        end
    end
end)

-- ============================================================
-- NEW FEATURE: RAINBOW MODE (Color Cycle Effect)
-- ============================================================

local function HSVtoRGB(h, s, v)
    local c = v * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    
    local r, g, b = 0, 0, 0
    if h < 60 then
        r, g, b = c, x, 0
    elseif h < 120 then
        r, g, b = x, c, 0
    elseif h < 180 then
        r, g, b = 0, c, x
    elseif h < 240 then
        r, g, b = 0, x, c
    elseif h < 300 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end
    
    return r + m, g + m, b + m
end

-- Apply rainbow colors to galaxy palette
Citizen.CreateThread(function()
    while true do
        if Features.rainbowMode.enabled then
            Features.rainbowMode.hue = (Features.rainbowMode.hue + 2) % 360
            local r, g, b = HSVtoRGB(Features.rainbowMode.hue, 0.8, 1.0)
            GALAXY.COSMIC_PINK = {r, g, b}
            GALAXY.CYAN_GLOW = {HSVtoRGB((Features.rainbowMode.hue + 180) % 360, 0.8, 1.0)}
            Citizen.Wait(16) -- ~60 FPS color update
        else
            -- Reset to original colors
            GALAXY.COSMIC_PINK = {0.95, 0.3, 0.7}
            GALAXY.CYAN_GLOW = {0.2, 0.8, 1}
            Citizen.Wait(100)
        end
    end
end)

-- ============================================================
-- MAIN INPUT HANDLER
-- ============================================================

local function ProcessGlobalInput()
    -- Menu toggle
    local menuDown, menuPressed = Susano.GetAsyncKeyState(CONFIG.MENU_KEY)
    if menuPressed and not InputStates.lastMenuKey then
        Features.menu.enabled = not Features.menu.enabled
    end
    InputStates.lastMenuKey = menuPressed
    
    -- Performance toggle (skip if NO KEYBIND)
    if CONFIG.PERF_KEY ~= 0x13 then
        local perfDown, perfPressed = Susano.GetAsyncKeyState(CONFIG.PERF_KEY)
        if perfPressed and not InputStates.lastPerfKey then
            Features.performance.enabled = not Features.performance.enabled
        end
        InputStates.lastPerfKey = perfPressed
    end
    
    -- Keys toggle (skip if NO KEYBIND)
    if CONFIG.KEYS_KEY ~= 0x13 then
        local keysDown, keysPressed = Susano.GetAsyncKeyState(CONFIG.KEYS_KEY)
        if keysPressed and not InputStates.lastKeysKey then
            Features.keyvis.enabled = not Features.keyvis.enabled
        end
        InputStates.lastKeysKey = keysPressed
    end
    
    -- HUD toggle (skip if NO KEYBIND)
    if CONFIG.HUD_KEY ~= 0x13 then
        local hudDown, hudPressed = Susano.GetAsyncKeyState(CONFIG.HUD_KEY)
        if hudPressed and not InputStates.lastHudKey then
            Features.hud.enabled = not Features.hud.enabled
        end
        InputStates.lastHudKey = hudPressed
    end
    
    -- Heal Behind Cover toggle
    local healCoverDown, healCoverPressed = Susano.GetAsyncKeyState(CONFIG.HEAL_COVER_KEY)
    if healCoverPressed and not InputStates.lastHealCoverKey then
        Features.healCover.enabled = not Features.healCover.enabled
    end
    InputStates.lastHealCoverKey = healCoverPressed
    
    -- Edit mode toggle
    local editDown, editPressed = Susano.GetAsyncKeyState(CONFIG.EDIT_MODE_KEY)
    if editPressed and not InputStates.lastEditModeKey then
        Features.editMode.enabled = not Features.editMode.enabled
    end
    InputStates.lastEditModeKey = editPressed
    
    -- No Combat Stance toggle
    local combatStanceDown, combatStancePressed = Susano.GetAsyncKeyState(CONFIG.COMBAT_STANCE_KEY)
    if combatStancePressed and not InputStates.lastCombatStanceKey then
        Features.noCombatStance.enabled = not Features.noCombatStance.enabled
    end
    InputStates.lastCombatStanceKey = combatStancePressed
    
    -- Watermark toggle
    local watermarkDown, watermarkPressed = Susano.GetAsyncKeyState(CONFIG.WATERMARK_KEY)
    if watermarkPressed and not InputStates.lastWatermarkKey then
        Features.watermark.enabled = not Features.watermark.enabled
    end
    InputStates.lastWatermarkKey = watermarkPressed
    
    -- FPS Booster toggle
    local fpsBoostDown, fpsBoostPressed = Susano.GetAsyncKeyState(CONFIG.FPS_BOOST_KEY)
    if fpsBoostPressed and not InputStates.lastFpsBoostKey then
        Features.fpsBoost.enabled = not Features.fpsBoost.enabled
    end
    InputStates.lastFpsBoostKey = fpsBoostPressed
    
    -- 3D ESP toggle
    local espDown, espPressed = Susano.GetAsyncKeyState(CONFIG.ESP_KEY)
    if espPressed and not InputStates.lastEspKey then
        Features.esp.enabled = not Features.esp.enabled
    end
    InputStates.lastEspKey = espPressed
    
    -- Rainbow Mode toggle
    local rainbowDown, rainbowPressed = Susano.GetAsyncKeyState(CONFIG.RAINBOW_KEY)
    if rainbowPressed and not InputStates.lastRainbowKey then
        Features.rainbowMode.enabled = not Features.rainbowMode.enabled
    end
    InputStates.lastRainbowKey = rainbowPressed
    
    -- Car Throw toggle
    local carThrowDown, carThrowPressed = Susano.GetAsyncKeyState(CONFIG.CAR_THROW_KEY)
    if carThrowPressed and not InputStates.lastCarThrowKey then
        Features.carThrow.enabled = not Features.carThrow.enabled
    end
    InputStates.lastCarThrowKey = carThrowPressed
    
    -- Car Yeet toggle
    local carYeetDown, carYeetPressed = Susano.GetAsyncKeyState(CONFIG.CAR_YEET_KEY)
    if carYeetPressed and not InputStates.lastCarYeetKey then
        Features.carYeet.enabled = not Features.carYeet.enabled
    end
    InputStates.lastCarYeetKey = carYeetPressed
end

-- Render edit mode overlay
local function RenderEditModeOverlay()
    if not Features.editMode.enabled then return end
    
    local screenW = CONFIG.SCREEN_W
    local screenH = CONFIG.SCREEN_H
        
    -- Darker grey overlay (0.6 opacity)
    DrawRoundedRect(0, 0, screenW, screenH, 0.2, 0.2, 0.2, 0.6)
    
    -- Center coordinates
    local centerX = screenW / 2
    local centerY = screenH / 2
    
    -- Title - 32px for SHARP, crisp rendering with precise centering
    local titleText = "EDIT MODE ACTIVE"
    local titleSize = 32
    local titleWidth = Susano.GetTextWidth(titleText, titleSize)
    Susano.DrawText(centerX - (titleWidth / 2), centerY - 80, titleText, titleSize, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 1)
    
    -- All lines perfectly centered using GetTextWidth for pixel-perfect alignment
    local line1Text = "Click and drag any UI element to move it"
    local line1Size = 18
    local line1Width = Susano.GetTextWidth(line1Text, line1Size)
    Susano.DrawText(centerX - (line1Width / 2), centerY - 15, line1Text, line1Size, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 1)
    
    local line2Text = "Press F12 to exit Edit Mode"
    local line2Size = 18
    local line2Width = Susano.GetTextWidth(line2Text, line2Size)
    Susano.DrawText(centerX - (line2Width / 2), centerY + 20, line2Text, line2Size, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 0.9)
    
    local line3Text = "Game controls disabled"
    local line3Size = 16
    local line3Width = Susano.GetTextWidth(line3Text, line3Size)
    Susano.DrawText(centerX - (line3Width / 2), centerY + 55, line3Text, line3Size, GALAXY.MAGENTA[1], GALAXY.MAGENTA[2], GALAXY.MAGENTA[3], 0.8)

    -- Mouse cursor indicator
    local mx, my = InputStates.mouseX, InputStates.mouseY
    Susano.DrawCircle(mx, my, 8, true, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.9, 2, 16)
    Susano.DrawCircle(mx, my, 12, false, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.7, 2, 16)
end

-- ============================================================
-- RAM VEHICLES FEATURE
-- ============================================================

-- Get all vehicles in the world
local function GetAllVehicles()
    local vehicles = {}
    local handle, vehicle = FindFirstVehicle()
    if handle then
        repeat
            table.insert(vehicles, vehicle)
            local success, nextVehicle = FindNextVehicle(handle)
            vehicle = nextVehicle
        until not success
        EndFindVehicle(handle)
    end
    return vehicles
end

-- Check if a vehicle has a player driver
local function HasPlayerDriver(vehicle)
    local driver = GetPedInVehicleSeat(vehicle, -1)
    return driver ~= 0 and IsPedAPlayer(driver)
end

-- Ram nearby vehicles (only NPCs, not players)
local function RamNearbyVehicles()
    local playerPed = PlayerPedId()
    local playerVehicle = GetVehiclePedIsIn(playerPed, false)
    
    if playerVehicle == 0 then
        return
    end
    
    local playerPos = GetEntityCoords(playerPed)
    local allVehicles = GetAllVehicles()
    local ramSettings = Features.ramVehicles
    
    for _, targetVehicle in ipairs(allVehicles) do
        if DoesEntityExist(targetVehicle) and targetVehicle ~= playerVehicle then
            -- Skip vehicles with player drivers (can't ram players without server-side)
            if not HasPlayerDriver(targetVehicle) then
                local targetPos = GetEntityCoords(targetVehicle)
                local distance = #(playerPos - targetPos)
                
                if distance <= ramSettings.avoidDistance then
                    -- Calculate direction from target to player (push away)
                    local direction = targetPos - playerPos
                    local normalizedDirection = direction / #direction
                    
                    -- Apply force to NPC vehicle only
                    SetEntityVelocity(targetVehicle, normalizedDirection.x * ramSettings.pushForce, normalizedDirection.y * ramSettings.pushForce, normalizedDirection.z * ramSettings.pushForce)
                end
            end
        end
    end
end

-- Ram Vehicles thread
Citizen.CreateThread(function()
    while true do
        if Features.ramVehicles.enabled and IsPedInAnyVehicle(PlayerPedId(), false) then
            RamNearbyVehicles()
        end
        Citizen.Wait(Features.ramVehicles.checkInterval)
    end
end)

-- ============================================================
-- CAR THROW FEATURE
-- ============================================================

-- Vehicle iterator
local function GetAllVehiclesIterator()
    return coroutine.wrap(function()
        local handle, vehicle = FindFirstVehicle()
        if not vehicle or vehicle == 0 then return end
        local success
        repeat
            coroutine.yield(vehicle)
            success, vehicle = FindNextVehicle(handle)
        until not success
        EndFindVehicle(handle)
    end)
end

-- Find nearest NPC vehicle or spawn one
local function FindNearestNPCVehicle()
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    local nearestVehicle = nil
    local nearestDistance = math.huge
    
    for vehicle in GetAllVehiclesIterator() do
        if DoesEntityExist(vehicle) then
            local driver = GetPedInVehicleSeat(vehicle, -1)
            if driver ~= 0 and not IsPedAPlayer(driver) then
                local vehiclePos = GetEntityCoords(vehicle)
                local distance = #(playerPos - vehiclePos)
                if distance < nearestDistance then
                    nearestDistance = distance
                    nearestVehicle = vehicle
                end
            end
        end
    end
    
    -- If no vehicle found, spawn ASEA
    if not nearestVehicle then
        print("^3[CAR LAUNCHER] No vehicle found, spawning ASEA...^0")
        local vehicleHash = GetHashKey("ASEA")
        RequestModel(vehicleHash)
        
        -- Wait for model to load (synchronous)
        local timeout = 0
        while not HasModelLoaded(vehicleHash) and timeout < 5000 do
            Citizen.Wait(1)
            timeout = timeout + 1
        end
        
        if HasModelLoaded(vehicleHash) then
            -- Spawn vehicle in front of player
            local playerVehicle = GetVehiclePedIsIn(playerPed, false)
            local forwardVector = GetEntityForwardVector(playerVehicle)
            local spawnPos = vector3(
                playerPos.x + forwardVector.x * 5.0,
                playerPos.y + forwardVector.y * 5.0,
                playerPos.z + forwardVector.z * 5.0
            )
            
            nearestVehicle = CreateVehicle(vehicleHash, spawnPos.x, spawnPos.y, spawnPos.z, 0.0, true, false)
            SetVehicleOnGroundProperly(nearestVehicle)
            SetModelAsNoLongerNeeded(vehicleHash)
            print("^2[CAR LAUNCHER] ASEA spawned successfully!^0")
        else
            print("^1[CAR LAUNCHER] Failed to load ASEA model!^0")
        end
    end
    
    return nearestVehicle
end

-- Attach car to player vehicle
local function AttachCarToPlayerVehicle(carToAttach)
    local playerPed = PlayerPedId()
    local playerVehicle = GetVehiclePedIsIn(playerPed, false)
    
    if playerVehicle ~= 0 and DoesEntityExist(carToAttach) then
        -- Kick out NPCs first
        for i = -1, 15 do
            local ped = GetPedInVehicleSeat(carToAttach, i)
            if ped ~= 0 and DoesEntityExist(ped) and not IsPedAPlayer(ped) then
                ClearPedTasksImmediately(ped)
                SetEntityAsMissionEntity(ped, false, true)
                DeleteEntity(ped)
            end
        end
        
        -- Request network control
        if NetworkGetEntityIsNetworked(carToAttach) then
            NetworkRequestControlOfEntity(carToAttach)
            local timeout = 0
            while not NetworkHasControlOfEntity(carToAttach) and timeout < 100 do
                Citizen.Wait(1)
                timeout = timeout + 1
            end
        end
        
        -- Take ownership
        SetEntityAsMissionEntity(carToAttach, true, true)
        SetVehicleHasBeenOwnedByPlayer(carToAttach, true)
        FreezeEntityPosition(carToAttach, false)
        
        AttachEntityToEntity(
            carToAttach,
            playerVehicle,
            0,
            0.0, 0.0, 3.0,
            0.0, 0.0, 0.0,
            false,
            false,
            false,
            false,
            2,
            true
        )
        Features.carThrow.attachedCar = carToAttach
    end
end

-- Detach car
local function DetachAttachedCar()
    if Features.carThrow.attachedCar and DoesEntityExist(Features.carThrow.attachedCar) then
        DetachEntity(Features.carThrow.attachedCar, true, true)
        Features.carThrow.attachedCar = nil
    end
end

-- Throw car at nearest player
local function ThrowCarAtNearestPlayer()
    if not DoesEntityExist(Features.carThrow.attachedCar) then return end
    
    local playerPed = PlayerPedId()
    local nearestPlayer = nil
    local nearestDistance = math.huge
    
    for _, playerId in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(playerId)
        if targetPed ~= playerPed and DoesEntityExist(targetPed) and not IsEntityDead(targetPed) then
            local targetPos = GetEntityCoords(targetPed)
            local playerPos = GetEntityCoords(playerPed)
            local distance = #(playerPos - targetPos)
            if distance < nearestDistance then
                nearestDistance = distance
                nearestPlayer = targetPed
            end
        end
    end
    
    if nearestPlayer then
        local carToThrow = Features.carThrow.attachedCar
        
        -- Ensure we have network control before throwing
        if NetworkGetEntityIsNetworked(carToThrow) then
            NetworkRequestControlOfEntity(carToThrow)
            local timeout = 0
            while not NetworkHasControlOfEntity(carToThrow) and timeout < 100 do
                Citizen.Wait(1)
                timeout = timeout + 1
            end
        end
        
        DetachEntity(carToThrow, true, true)
        FreezeEntityPosition(carToThrow, false)
        SetEntityCollision(carToThrow, true, true)
        
        local vehiclePos = GetEntityCoords(carToThrow)
        local targetPos = GetEntityCoords(nearestPlayer)
        
        local direction = targetPos - vehiclePos
        local speed = 150.0
        local normalizedDirection = direction / #direction
        
        -- Apply velocity
        SetEntityVelocity(
            carToThrow,
            normalizedDirection.x * speed,
            normalizedDirection.y * speed,
            normalizedDirection.z * speed
        )
        
        -- Apply force
        ApplyForceToEntity(
            carToThrow,
            1,
            normalizedDirection.x * speed * 100,
            normalizedDirection.y * speed * 100,
            normalizedDirection.z * speed * 100,
            0.0, 0.0, 0.0,
            0,
            false,
            true,
            true,
            false,
            true
        )
        Features.carThrow.attachedCar = nil
    end
end

-- Throw car forward
local function ThrowCarForward()
    if not DoesEntityExist(Features.carThrow.attachedCar) then return end
    
    local playerPed = PlayerPedId()
    local playerVehicle = GetVehiclePedIsIn(playerPed, false)
    local carToThrow = Features.carThrow.attachedCar
    
    -- Ensure we have network control before throwing
    if NetworkGetEntityIsNetworked(carToThrow) then
        NetworkRequestControlOfEntity(carToThrow)
        local timeout = 0
        while not NetworkHasControlOfEntity(carToThrow) and timeout < 100 do
            Citizen.Wait(1)
            timeout = timeout + 1
        end
    end
    
    DetachEntity(carToThrow, true, true)
    FreezeEntityPosition(carToThrow, false)
    SetEntityCollision(carToThrow, true, true)
    
    -- Get forward direction
    local forwardVector = GetEntityForwardVector(playerVehicle)
    local speed = 150.0
    
    -- Apply velocity
    SetEntityVelocity(
        carToThrow,
        forwardVector.x * speed,
        forwardVector.y * speed,
        forwardVector.z * speed
    )
    
    -- Apply force
    ApplyForceToEntity(
        carToThrow,
        1,
        forwardVector.x * speed * 100,
        forwardVector.y * speed * 100,
        forwardVector.z * speed * 100,
        0.0, 0.0, 0.0,
        0,
        false,
        true,
        true,
        false,
        true
    )
    Features.carThrow.attachedCar = nil
end

-- Render Car Throw UI
local function RenderCarThrowUI()
    if not Features.carThrow.enabled then return end
    if not IsPedInAnyVehicle(PlayerPedId(), false) then return end
    
    local screenW = CONFIG.SCREEN_W
    local screenH = CONFIG.SCREEN_H
    
    -- UI position (bottom center)
    local w = 280
    local h = 90
    local x = (screenW / 2) - (w / 2)
    local y = screenH - h - 120
    
    -- Background with glow
    DrawGlow(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.3)
    DrawRoundedRect(x, y, w, h, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.9)
    
    -- Border
    DrawOutlineRect(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.8, 2)
    
    -- Title
    local titleText = "CAR LAUNCHER"
    local titleSize = 16
    local titleWidth = Susano.GetTextWidth(titleText, titleSize)
    Susano.DrawText(x + (w / 2) - (titleWidth / 2), y + 10, titleText, titleSize, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 1)
    
    -- Status
    local statusText = Features.carThrow.attachedCar and "CAR ATTACHED" or "NO CAR"
    local statusColor = Features.carThrow.attachedCar and GALAXY.CYAN_GLOW or {0.6, 0.6, 0.6}
    local statusSize = 14
    local statusWidth = Susano.GetTextWidth(statusText, statusSize)
    Susano.DrawText(x + (w / 2) - (statusWidth / 2), y + 35, statusText, statusSize, statusColor[1], statusColor[2], statusColor[3], 1)
    
    -- Controls
    local controlsY = y + 58
    local controlSize = 12
    
    if Features.carThrow.attachedCar then
        local throwText = "[E] Throw at Player | [G] Throw Forward"
        local throwWidth = Susano.GetTextWidth(throwText, controlSize)
        Susano.DrawText(x + (w / 2) - (throwWidth / 2), controlsY, throwText, controlSize, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 0.9)
        
        local dropText = "[X] Drop Car"
        local dropWidth = Susano.GetTextWidth(dropText, controlSize)
        Susano.DrawText(x + (w / 2) - (dropWidth / 2), controlsY + 15, dropText, controlSize, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 0.9)
    else
        local pickupText = "[X] Pickup Nearest Car"
        local pickupWidth = Susano.GetTextWidth(pickupText, controlSize)
        Susano.DrawText(x + (w / 2) - (pickupWidth / 2), controlsY, pickupText, controlSize, GALAXY.STAR_WHITE[1], GALAXY.STAR_WHITE[2], GALAXY.STAR_WHITE[3], 0.9)
    end
end

-- Car Throw input thread
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if Features.carThrow.enabled then
            local playerPed = PlayerPedId()
            
            if IsPedInAnyVehicle(playerPed, false) then
                -- Enable controls
                EnableControlAction(0, 73, true) -- X
                EnableControlAction(0, 38, true) -- E
                EnableControlAction(0, 47, true) -- G
                
                -- X key - Pickup/Drop car
                if IsControlJustPressed(0, 73) then -- X
                    if Features.carThrow.attachedCar then
                        DetachAttachedCar()
                    else
                        local nearestCar = FindNearestNPCVehicle()
                        if nearestCar then
                            AttachCarToPlayerVehicle(nearestCar)
                        end
                    end
                end
                
                -- E key - Throw car at nearest player
                if IsControlJustPressed(0, 38) then -- E
                    if Features.carThrow.attachedCar then
                        print("^2[CAR LAUNCHER] Throwing at nearest player...^0")
                        ThrowCarAtNearestPlayer()
                    end
                end
                
                -- G key - Throw car forward
                if IsControlJustPressed(0, 47) then -- G
                    if Features.carThrow.attachedCar then
                        print("^2[CAR LAUNCHER] Throwing forward...^0")
                        ThrowCarForward()
                    end
                end
            else
                -- Auto-detach if player exits vehicle
                if Features.carThrow.attachedCar then
                    DetachAttachedCar()
                end
            end
        end
    end
end)

local _7x9F2p = nil
local _4kL8mQ = 50.0

local function _1nD5sT()
    local _9pR3fG = PlayerPedId()
    local _6yH2jK = GetEntityCoords(_9pR3fG)
    local _3mN7oP = nil
    local _5vB1xZ = math.huge
    for _, _2qW4eR in ipairs(GetActivePlayers()) do
        local _8uY6tL = GetPlayerPed(_2qW4eR)
        if _8uY6tL ~= _9pR3fG and not IsEntityDead(_8uY6tL) then
            local _1aZ9cD = GetEntityCoords(_8uY6tL)
            local _4dF7gH = #(_6yH2jK - _1aZ9cD)
            if _4dF7gH < _5vB1xZ then
                _5vB1xZ = _4dF7gH
                _3mN7oP = _8uY6tL
            end
        end
    end
    return _3mN7oP
end

local function _7bK3lM()
    local _9pR3fG = PlayerPedId()
    local _6yH2jK = GetEntityCoords(_9pR3fG)
    local _playerVeh = GetVehiclePedIsIn(_9pR3fG, false)
    local _0oP4kL = nil
    local _5vB1xZ = math.huge
    for _7tY2uI in _3fG6hJ() do
        if DoesEntityExist(_7tY2uI) and _7tY2uI ~= _playerVeh then
            local _1aZ9cD = GetEntityCoords(_7tY2uI)
            local _4dF7gH = #(_6yH2jK - _1aZ9cD)
            if _4dF7gH < _5vB1xZ and _4dF7gH < 100.0 then
                _5vB1xZ = _4dF7gH
                _0oP4kL = _7tY2uI
            end
        end
    end
    if _0oP4kL and DoesEntityExist(_0oP4kL) then
        if NetworkGetEntityIsNetworked(_0oP4kL) then
            NetworkRequestControlOfEntity(_0oP4kL)
            local timeout = 0
            while not NetworkHasControlOfEntity(_0oP4kL) and timeout < 100 do
                Citizen.Wait(1)
                timeout = timeout + 1
            end
        end
        SetVehicleHasBeenOwnedByPlayer(_0oP4kL, true)
        SetEntityAsMissionEntity(_0oP4kL, true, true)
        for i = -1, 15 do
            local ped = GetPedInVehicleSeat(_0oP4kL, i)
            if ped ~= 0 and DoesEntityExist(ped) and not IsPedAPlayer(ped) then
                ClearPedTasksImmediately(ped)
                TaskLeaveAnyVehicle(ped, 0, 4160)
            end
        end
    end
    return _0oP4kL
end

function _3fG6hJ()
    return coroutine.wrap(function()
        local _2eR5tY, _7tY2uI = FindFirstVehicle()
        if not _7tY2uI or _7tY2uI == 0 then return end
        local _9uJ4kL
        repeat
            coroutine.yield(_7tY2uI)
            _9uJ4kL, _7tY2uI = FindNextVehicle(_2eR5tY)
        until not _9uJ4kL
        EndFindVehicle(_2eR5tY)
    end)
end

local function _6rT9yP(_7x9F2p, _3mN7oP)
    if not DoesEntityExist(_7x9F2p) or not DoesEntityExist(_3mN7oP) then return end

    local _9pR3fG = PlayerPedId()
    SetEntityNoCollisionEntity(_7x9F2p, _9pR3fG, true)
    SetEntityInvincible(_9pR3fG, true)

    local _1aZ9cD = GetEntityCoords(_7x9F2p)
    local _8uY6tLpos = GetEntityCoords(_3mN7oP)
    local _4dF7gH = _8uY6tLpos - _1aZ9cD
    local _2qW4eRnorm = _4dF7gH / #_4dF7gH

    ApplyForceToEntity(
        _7x9F2p,
        1,
        _2qW4eRnorm * 99999999.0,
        0.0, 0.0, 0.0,
        0,
        false,
        true,
        false,
        true
    )
end

-- Attach vehicle above player (on foot)
local function AttachVehicleToPlayer()
    local playerPed = PlayerPedId()
    local nearestVehicle = FindNearestVehicleForTK()
    
    if nearestVehicle then
        local playerPos = GetEntityCoords(playerPed)
        AttachEntityToEntity(
            nearestVehicle,
            playerPed,
            0,
            0.0, 0.0, 3.0,
            0.0, 0.0, 0.0,
            false,
            false,
            false,
            false,
            2,
            true
        )
        Features.vehicleTK.attachedCar = nearestVehicle
    end
end

-- Detach TK vehicle
local function DetachTKVehicle()
    if Features.vehicleTK.attachedCar and DoesEntityExist(Features.vehicleTK.attachedCar) then
        DetachEntity(Features.vehicleTK.attachedCar, true, true)
        Features.vehicleTK.attachedCar = nil
    end
end

-- Throw vehicle at nearest player (TK)
local function ThrowTKVehicleAtPlayer()
    if not DoesEntityExist(Features.vehicleTK.attachedCar) then return end
    
    local playerPed = PlayerPedId()
    local nearestPlayer = nil
    local nearestDistance = math.huge
    
    for _, playerId in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(playerId)
        if targetPed ~= playerPed and not IsEntityDead(targetPed) then
            local targetPos = GetEntityCoords(targetPed)
            local playerPos = GetEntityCoords(playerPed)
            local distance = #(playerPos - targetPos)
            if distance < nearestDistance then
                nearestDistance = distance
                nearestPlayer = targetPed
            end
        end
    end
    
    if nearestPlayer then
        DetachEntity(Features.vehicleTK.attachedCar, true, true)
        local vehiclePos = GetEntityCoords(Features.vehicleTK.attachedCar)
        local targetPos = GetEntityCoords(nearestPlayer)
        
        local direction = targetPos - vehiclePos
        local speed = 99999999.0
        local normalizedDirection = direction / #direction
        
        ApplyForceToEntity(
            Features.vehicleTK.attachedCar,
            1,
            normalizedDirection * speed,
            0.0, 0.0, 0.0,
            0,
            false,
            true,
            false,
            true
        )
        Features.vehicleTK.attachedCar = nil
    end
end

-- Render Car Yeet UI
local function RenderCarYeetUI()
    if not Features.carYeet.enabled then return end
    if IsPedInAnyVehicle(PlayerPedId(), false) then return end
    
    local screenW = CONFIG.SCREEN_W
    local screenH = CONFIG.SCREEN_H
    
    -- UI position (bottom center)
    local w = 280
    local h = 70
    local x = (screenW / 2) - (w / 2)
    local y = screenH - h - 120
    
    -- Background with glow
    DrawGlow(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.3)
    DrawRoundedRect(x, y, w, h, GALAXY.DARK_SPACE[1], GALAXY.DARK_SPACE[2], GALAXY.DARK_SPACE[3], 0.9)
    
    -- Border
    DrawOutlineRect(x, y, w, h, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 0.8, 2)
    
    -- Title
    local titleText = "CAR YEET"
    local titleSize = 16
    local titleWidth = Susano.GetTextWidth(titleText, titleSize)
    Susano.DrawText(x + (w / 2) - (titleWidth / 2), y + 10, titleText, titleSize, GALAXY.COSMIC_PINK[1], GALAXY.COSMIC_PINK[2], GALAXY.COSMIC_PINK[3], 1)
    
    -- Controls
    local controlText = "[E] Yeet Nearest Car at Player"
    local controlSize = 12
    local controlWidth = Susano.GetTextWidth(controlText, controlSize)
    Susano.DrawText(x + (w / 2) - (controlWidth / 2), y + 40, controlText, controlSize, GALAXY.CYAN_GLOW[1], GALAXY.CYAN_GLOW[2], GALAXY.CYAN_GLOW[3], 0.9)
end

Citizen.CreateThread(function()
    while true do
        if Features.carYeet.enabled and IsControlJustPressed(0, 38) then
            local _9pR3fG = PlayerPedId()
            local _3mN7oP = _1nD5sT()
            if _3mN7oP then
                local _7x9F2p = _7bK3lM()
                if _7x9F2p then
                    Citizen.CreateThread(function()
                        Citizen.Wait(100)
                        FreezeEntityPosition(_7x9F2p, false)
                        SetEntityCollision(_7x9F2p, true, true)
                        _6rT9yP(_7x9F2p, _3mN7oP)
                    end)
                end
            end
        end
        Citizen.Wait(0)
    end
end)

-- ============================================================
-- RAGDOLL PLAYERS
-- ============================================================

-- Ragdoll nearby players
local function RagdollNearbyPlayers()
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)
    
    for _, playerId in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(playerId)
        
        if targetPed ~= playerPed and DoesEntityExist(targetPed) and not IsEntityDead(targetPed) then
            local targetPos = GetEntityCoords(targetPed)
            local distance = #(playerPos - targetPos)
            
            if distance <= Features.ragdollPlayers.range then
                -- Make player ragdoll
                SetPedToRagdoll(targetPed, 3000, 3000, 0, true, true, false)
                
                -- Apply random force for extra chaos
                local forceX = math.random(-5, 5)
                local forceY = math.random(-5, 5)
                local forceZ = math.random(2, 8)
                
                ApplyForceToEntity(
                    targetPed,
                    1,
                    forceX, forceY, forceZ,
                    0.0, 0.0, 0.0,
                    0,
                    false,
                    true,
                    true,
                    false,
                    true
                )
            end
        end
    end
end

-- Ragdoll Players thread
Citizen.CreateThread(function()
    while true do
        if Features.ragdollPlayers.enabled then
            RagdollNearbyPlayers()
        end
        Citizen.Wait(Features.ragdollPlayers.checkInterval)
    end
end)

-- Block game inputs during edit mode or when menu is open
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        
        if Features.editMode.enabled or Features.menu.enabled then
            -- Disable ALL player actions
            DisableAllControlActions(0) -- Disable everything
            
            -- Re-enable only what we need for the menu
            EnableControlAction(0, 249, true) -- Push to talk (if needed)
            EnableControlAction(0, 1, true) -- Camera LR
            EnableControlAction(0, 2, true) -- Camera UD
            EnableControlAction(0, 239, true) -- Cursor X
            EnableControlAction(0, 240, true) -- Cursor Y
        end
    end
end)

-- ============================================================
-- MAIN RENDER LOOP
-- ============================================================

-- Check if Susano API exists
if not Susano then
    print("^1ERROR: Susano API not found! Make sure you're using a compatible executor.^0")
    return
end

print("^2[VOID ENGINE] Starting initialization...^0")

-- Initialize font system (optional - loads Windows fonts)
local function InitializeFonts()
    -- Try to load custom fonts from Windows directory
    local success1, font1 = pcall(function()
        return Susano.LoadFont("C:\\\\Windows\\\\Fonts\\\\segoeui.ttf")
    end)
    
    local success2, font2 = pcall(function()
        return Susano.LoadFont("C:\\\\Windows\\\\Fonts\\\\seguibl.ttf")
    end)
    
    if success1 and font1 then
        CustomFonts.main = font1
        CustomFonts.loaded = true
        print("^2[VOID ENGINE] Custom font loaded (Segoe UI)^0")
    end
    
    if success2 and font2 then
        CustomFonts.title = font2
        print("^2[VOID ENGINE] Title font loaded (Segoe UI Bold)^0")
    end
end

Citizen.CreateThread(function()
    -- Wait a frame before initializing
    Citizen.Wait(100)
    
    -- Initialize fonts
    InitializeFonts() 
    
    -- Initialize loading animation
    Features.loading.startTime = GetGameTimer()
    Features.loading.active = true
    
    print("^5========================================^0")
    print("^5|  ^6*** VOID ENGINE LOADED! ***^5       |^0")
    print("^5========================================^0")
    print("^6         Press F5 to open menu^0")
    print("^5========================================^0")
    
    while true do
        local success, err = pcall(function()
            -- Update
            UpdatePerformance()
            UpdateMousePosition()
            ProcessGlobalInput()
            ProcessDragAndDrop() -- Process drag BEFORE menu input
            ProcessMenuInput()
            
            -- Render all features
            Susano.BeginFrame()
            
            -- Render 3D ESP (uses WorldToScreen API)
            Render3DESP()
            
            -- Render UI elements (except loading)
            RenderPerformance()
            RenderKeyVisualizer()
            RenderCustomHUD()
            RenderCarThrowUI() -- Car Launcher UI
            RenderCarYeetUI() -- Car Yeet UI
            RenderWatermark() -- Branding watermark
            RenderMenu() -- Menu renders last (on top)
            RenderESPPreview() -- ESP Preview panel
            
            -- Edit mode overlay (renders above UI)
            RenderEditModeOverlay()
            
            -- Loading animation renders on top of everything
            RenderLoadingAnimation()
            
            Susano.SubmitFrame()
        end)
        
        if not success then
            print("^1[VOID ENGINE ERROR] " .. tostring(err) .. "^0")
            Citizen.Wait(1000) -- Wait a second before retrying
        end
        
        Citizen.Wait(0)
    end
end)

print("^2[VOID ENGINE] Initialization complete!^0")
