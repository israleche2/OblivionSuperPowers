-- [[ SERVICIOS ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera
local mouse = player:GetMouse()

-- [[ SISTEMA DE TRADUCCIONES (i18n) ]]
local translations = {
    en = {
        Powers = "Powers", Movement = "MOVEMENT", Visuals = "VISUALS", Utilities = "UTILITIES",
        Actions = "ACTIONS", Waypoints = "WAYPOINTS", Appearance = "APPEARANCE", System = "SYSTEM",
        Flight = "Flight", FlightSpeed = "Flight Speed", Noclip = "Noclip", InfJump = "Infinite Jump",
        ClickTP = "Click Teleport", Speed = "Speed", JumpPower = "Jump Power", Dash = "Dash",
        AntiGravity = "Anti-Gravity", SafeWalk = "Safe Walk", FlightMode = "Flight Mode",
        JumpMode = "Jump Mode", WASD = "WASD (Minecraft)", Mouse = "Mouse Follow",
        ModeA = "Mode A (JumpRequest)", ModeB = "Mode B (Velocity)", ESP = "ESP",
        ESP_Rays = "Show Rays", ESP_Color = "ESP Color", Tracer_Color = "Tracer Color",
        FullGamma = "Full Bright", XRay = "X-Ray", FOV = "Field of View", FreeCam = "Free Cam",
        Zoom = "Zoom", Nametags = "Enhanced Nametags", AimAssist = "Aim Assist",
        AntiFall = "Anti-Fall Damage", LunarGravity = "Lunar Gravity", NoMomentum = "No Momentum",
        ForceThird = "Force Third Person", ForceFirst = "Force First Person",
        SpawnPlatform = "Spawn Platform", ClearPlatforms = "Clear Platforms",
        ResetChar = "Reset Character", Suicide = "Suicide", OpenTP = "Open Teleport Menu",
        OpenWaypoints = "Open Waypoints", SavePos = "Save Current Position",
        Opacity = "Menu Opacity", Scale = "Menu Scale", Color = "Menu Color",
        ResetAll = "Reset All Settings", KillScript = "⚠️ Kill Script", Language = "Language",
        Teleport = "Teleport", Close = "Close", TP = "TP", Settings = "Settings",
        Saved = "Saved", Loaded = "Loaded", TP_Player = "TP to Player"
    },
    es = {
        Powers = "Poderes", Movement = "MOVIMIENTO", Visuals = "VISUALES", Utilities = "UTILIDADES",
        Actions = "ACCIONES", Waypoints = "WAYPOINTS", Appearance = "APARIENCIA", System = "SISTEMA",
        Flight = "Vuelo", FlightSpeed = "Velocidad de Vuelo", Noclip = "Noclip", InfJump = "Saltos Infinitos",
        ClickTP = "Click Teleport", Speed = "Velocidad", JumpPower = "Fuerza de Salto", Dash = "Dash",
        AntiGravity = "Anti-Gravedad", SafeWalk = "Caminata Segura", FlightMode = "Modo de Vuelo",
        JumpMode = "Modo de Salto", WASD = "WASD (Minecraft)", Mouse = "Seguir Mouse",
        ModeA = "Modo A (JumpRequest)", ModeB = "Modo B (Velocidad)", ESP = "ESP",
        ESP_Rays = "Mostrar Rayos", ESP_Color = "Color ESP", Tracer_Color = "Color Rayos",
        FullGamma = "Full Gamma", XRay = "Rayos X", FOV = "Campo de Visión", FreeCam = "Cámara Libre",
        Zoom = "Zoom", Nametags = "Nametags Mejorado", AimAssist = "Aim Assist",
        AntiFall = "Anti-Daño de Caída", LunarGravity = "Gravedad Lunar", NoMomentum = "Sin Momentum",
        ForceThird = "Forzar Tercera Persona", ForceFirst = "Forzar Primera Persona",
        SpawnPlatform = "Crear Plataforma", ClearPlatforms = "Limpiar Plataformas",
        ResetChar = "Resetear Personaje", Suicide = "Suicidio", OpenTP = "Abrir Teletransporte",
        OpenWaypoints = "Abrir Waypoints", SavePos = "Guardar Posición Actual",
        Opacity = "Opacidad del Menú", Scale = "Escala del Menú", Color = "Color del Menú",
        ResetAll = "Restablecer Todo", KillScript = "⚠️ Terminar Script", Language = "Idioma",
        Teleport = "Teletransporte", Close = "Cerrar", TP = "TP", Settings = "Configuración",
        Saved = "Guardado", Loaded = "Cargado", TP_Player = "TP a Jugador"
    }
}

local currentLang = "en"
local function T(key) return translations[currentLang][key] or translations.en[key] or key end

-- [[ SISTEMA DE SONIDOS ]]
local sounds = {
    Click = "rbxassetid://607858364", ToggleOn = "rbxassetid://607858364",
    ToggleOff = "rbxassetid://607858364", Open = "rbxassetid://607858364"
}
local function playSound(id, vol)
    vol = vol or 0.3
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = id; s.Volume = vol; s.Parent = SoundService; s:Play()
        s.Ended:Connect(function() s:Destroy() end)
    end)
end

-- [[ CONFIGURACIÓN ]]
local configFile = "OblivionV8_Config.json"
local config = {
    lang = "en",
    keybinds = {},
    sliders = { Velocidad = 16, JumpPower = 50, FOV = 70, FlightSpeed = 50, MenuOpacity = 95, MenuScale = 100, Zoom = 70, AimFOV = 30 },
    windowPos = {
        Main = {X=0.5, Y=0.5, XOff=-275, YOff=-225},
        TP = {X=0.5, Y=0.5, XOff=280, YOff=-225},
        Config = {X=0.5, Y=0.5, XOff=-200, YOff=-200},
        Waypoints = {X=0.5, Y=0.5, XOff=-280, YOff=-225}
    },
    windowSize = { Main = {W=520, H=500}, TP = {W=360, H=450}, Config = {W=400, H=450}, Waypoints = {W=340, H=400} },
    hue = 0.6,
    subConfigs = {
        ESP_Rays = false,
        ESP_Color = {1, 0, 0},
        Tracer_Color = {0, 1, 1},
        FlightMode = "WASD",
        JumpMode = "A",
        AimSmooth = 0.3
    },
    waypoints = {}
}

local function saveConfig() pcall(function() writefile(configFile, HttpService:JSONEncode(config)) end) end
local function loadConfig()
    pcall(function()
        if isfile(configFile) then
            local data = HttpService:JSONDecode(readfile(configFile))
            for k, v in pairs(data) do
                if type(v) == "table" and type(config[k]) == "table" then
                    for k2, v2 in pairs(v) do config[k][k2] = v2 end
                else
                    config[k] = v
                end
            end
        end
    end)
end
loadConfig()
currentLang = config.lang or "en"

-- [[ VARIABLES GLOBALES ]]
local currentAccent = Color3.fromHSV(config.hue, 0.8, 0.9)
local theme = {
    bg = Color3.fromRGB(20, 20, 25), sidebar = Color3.fromRGB(25, 25, 32),
    card = Color3.fromRGB(30, 30, 38), text = Color3.fromRGB(240, 240, 245),
    subtext = Color3.fromRGB(160, 160, 170), toggleOff = Color3.fromRGB(50, 50, 60)
}
local powerConnections = {}
local toggleObjects = {}
local keybinds = {}
local listeningBind = nil
local scriptCreatedParts = {}
local expandedMenus = {}
local noclipOriginals = {}
local allUIElements = {}

local function registerUI(elem) table.insert(allUIElements, elem) end

local function updateThemeColor(hue)
    config.hue = hue
    currentAccent = Color3.fromHSV(hue, 0.8, 0.9)
    for _, elem in ipairs(allUIElements) do
        if elem.type == "text" and elem.obj and elem.obj.Parent then
            pcall(function() TweenService:Create(elem.obj, TweenInfo.new(0.2), {TextColor3 = currentAccent}):Play() end)
        elseif elem.type == "bg" and elem.obj and elem.obj.Parent then
            pcall(function() TweenService:Create(elem.obj, TweenInfo.new(0.2), {BackgroundColor3 = currentAccent}):Play() end)
        elseif elem.type == "fill" and elem.obj and elem.obj.Parent then
            pcall(function() TweenService:Create(elem.obj, TweenInfo.new(0.2), {BackgroundColor3 = currentAccent}):Play() end)
        end
    end
    saveConfig()
end

local function applyOpacity()
    local opacity = math.max(10, config.sliders.MenuOpacity) / 100
    local trans = 1 - opacity
    for _, elem in ipairs(allUIElements) do
        if elem.type == "bgTrans" and elem.obj and elem.obj.Parent then
            pcall(function() elem.obj.BackgroundTransparency = trans end)
        end
    end
end

-- [[ INTERFAZ BASE ]]
local screenGui = Instance.new("ScreenGui", player.PlayerGui)
screenGui.Name = "OblivionV8"
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.ResetOnSpawn = false

-- UIScale para escalar TODO proporcionalmente
local uiScale = Instance.new("UIScale", screenGui)
uiScale.Scale = config.sliders.MenuScale / 100

local function makeDraggable(frame, topBar, key)
    local dragging, dragStart, startPos
    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = frame.Position
        end
    end)
    topBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            config.windowPos[key] = {X = frame.Position.X.Scale, Y = frame.Position.Y.Scale, XOff = frame.Position.X.Offset, YOff = frame.Position.Y.Offset}
            saveConfig()
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

local function makeResizable(frame, key, minW, minH)
    local handle = Instance.new("TextButton", frame)
    handle.Size = UDim2.new(0, 20, 0, 20)
    handle.Position = UDim2.new(1, -20, 1, -20)
    handle.BackgroundTransparency = 1
    handle.Text = "⋱"
    handle.TextColor3 = theme.subtext
    handle.Font = Enum.Font.GothamBold
    handle.TextSize = 16
    handle.ZIndex = 10
    local resizing, resizeStart, startSize
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = true; resizeStart = input.Position; startSize = frame.AbsoluteSize
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - resizeStart
            frame.Size = UDim2.new(0, math.max(minW, startSize.X + delta.X), 0, math.max(minH, startSize.Y + delta.Y))
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 and resizing then
            resizing = false
            config.windowSize[key] = {W = frame.AbsoluteSize.X, H = frame.AbsoluteSize.Y}
            saveConfig()
        end
    end)
end

-- [[ GENERADORES DE UI ]]
local function addSection(parent, title, order)
    local lbl = Instance.new("TextLabel", parent)
    lbl.Size = UDim2.new(1, -10, 0, 24)
    lbl.BackgroundTransparency = 1
    lbl.Text = "  " .. title
    lbl.TextColor3 = currentAccent
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.LayoutOrder = order
    registerUI({type = "text", obj = lbl})
    return lbl
end

local function addToggle(parent, name, defaultState, callback, order, hasSubmenu)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -10, 0, 44)
    btn.BackgroundColor3 = theme.card
    btn.BorderSizePixel = 0
    btn.LayoutOrder = order
    btn.Text = ""
    btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    registerUI({type = "bgTrans", obj = btn})

    local lbl = Instance.new("TextLabel", btn)
    lbl.Size = UDim2.new(1, hasSubmenu and -190 or -150, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = theme.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Active = false

    local bindBtn = Instance.new("TextButton", btn)
    bindBtn.Size = UDim2.new(0, 55, 0, 26)
    bindBtn.Position = UDim2.new(1, -135, 0.5, -13)
    bindBtn.BackgroundColor3 = theme.sidebar
    bindBtn.Text = config.keybinds[name] or "[ None ]"
    bindBtn.TextColor3 = theme.subtext
    bindBtn.Font = Enum.Font.GothamBold
    bindBtn.TextSize = 11
    bindBtn.ZIndex = 5
    Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 5)

    local toggleBg = Instance.new("Frame", btn)
    toggleBg.Size = UDim2.new(0, 44, 0, 22)
    toggleBg.Position = UDim2.new(1, -55, 0.5, -11)
    toggleBg.BackgroundColor3 = theme.toggleOff
    toggleBg.ZIndex = 4
    Instance.new("UICorner", toggleBg).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame", toggleBg)
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = Color3.new(1,1,1)
    knob.ZIndex = 5
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local state = defaultState
    local obj = {frame = btn}
    function obj:GetState() return state end
    function obj:SetState(new)
        if state == new then return end
        state = new
        local info = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        if state then
            TweenService:Create(toggleBg, info, {BackgroundColor3 = currentAccent}):Play()
            TweenService:Create(knob, info, {Position = UDim2.new(1, -20, 0.5, -9)}):Play()
            playSound(sounds.ToggleOn, 0.3)
        else
            TweenService:Create(toggleBg, info, {BackgroundColor3 = theme.toggleOff}):Play()
            TweenService:Create(knob, info, {Position = UDim2.new(0, 2, 0.5, -9)}):Play()
            playSound(sounds.ToggleOff, 0.3)
        end
        callback(state)
    end

    btn.MouseButton1Click:Connect(function() obj:SetState(not state) end)
    btn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(40,40,50)}):Play() end end)
    btn.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = theme.card}):Play() end end)

    bindBtn.MouseButton1Click:Connect(function()
        if listeningBind then return end
        listeningBind = name
        bindBtn.Text = "[ ... ]"
    end)

    keybinds[name] = { Toggle = function() obj:SetState(not state) end, BindBtn = bindBtn, KeyCode = config.keybinds[name] and Enum.KeyCode[config.keybinds[name]] or nil }
    toggleObjects[name] = obj

    if state then toggleBg.BackgroundColor3 = currentAccent; knob.Position = UDim2.new(1, -20, 0.5, -9) end

    if hasSubmenu then
        local subBtn = Instance.new("TextButton", btn)
        subBtn.Size = UDim2.new(0, 26, 0, 26)
        subBtn.Position = UDim2.new(1, -175, 0.5, -13)
        subBtn.BackgroundColor3 = theme.sidebar
        subBtn.Text = "⚙️"
        subBtn.TextSize = 13
        subBtn.ZIndex = 5
        Instance.new("UICorner", subBtn).CornerRadius = UDim.new(0, 5)
        subBtn.MouseButton1Click:Connect(function()
            playSound(sounds.Click, 0.4)
            if expandedMenus[name] then
                TweenService:Create(expandedMenus[name], TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(1, -30, 0, 0)}):Play()
                task.wait(0.3); expandedMenus[name]:Destroy(); expandedMenus[name] = nil
            else
                local sub = Instance.new("Frame", parent)
                sub.Size = UDim2.new(1, -30, 0, 0)
                sub.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
                sub.BorderSizePixel = 0
                sub.LayoutOrder = order + 0.5
                sub.ClipsDescendants = true
                Instance.new("UICorner", sub).CornerRadius = UDim.new(0, 6)
                local subLayout = Instance.new("UIListLayout", sub)
                subLayout.Padding = UDim.new(0, 4)
                local pad = Instance.new("UIPadding", sub)
                pad.PaddingTop = UDim.new(0, 8)
                pad.PaddingBottom = UDim.new(0, 8)
                pad.PaddingLeft = UDim.new(0, 8)
                pad.PaddingRight = UDim.new(0, 8)
                expandedMenus[name] = sub
                TweenService:Create(sub, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(1, -30, 0, 140)}):Play()
                hasSubmenu(sub)
            end
        end)
    end
    return obj
end

local function addSlider(parent, name, min, max, default, callback, order)
    local val = config.sliders[name] or default
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -10, 0, 52)
    frame.BackgroundColor3 = theme.card
    frame.BorderSizePixel = 0
    frame.LayoutOrder = order
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    registerUI({type = "bgTrans", obj = frame})

    local lbl = Instance.new("TextLabel", frame)
    lbl.Size = UDim2.new(1, -60, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = theme.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Active = false

    local valLbl = Instance.new("TextLabel", frame)
    valLbl.Size = UDim2.new(0, 50, 0, 20)
    valLbl.Position = UDim2.new(1, -60, 0, 6)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(val)
    valLbl.TextColor3 = currentAccent
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 14
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    registerUI({type = "text", obj = valLbl})
    valLbl.Active = false

    local bg = Instance.new("Frame", frame)
    bg.Size = UDim2.new(1, -24, 0, 6)
    bg.Position = UDim2.new(0, 12, 1, -16)
    bg.BackgroundColor3 = theme.toggleOff
    Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame", bg)
    fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = currentAccent
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    registerUI({type = "fill", obj = fill})

    local btn = Instance.new("TextButton", bg)
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""

    local dragging = false
    local function update(input)
        local rel = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * rel)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        valLbl.Text = tostring(v)
        config.sliders[name] = v
        callback(v)
    end

    btn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true; update(input) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then dragging = false; saveConfig() end end)
    UserInputService.InputChanged:Connect(function(input) if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end end)
    callback(val)
end

local function addButton(parent, name, callback, order, withBind)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -10, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    btn.Text = name
    btn.TextColor3 = theme.text
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.LayoutOrder = order
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    registerUI({type = "bgTrans", obj = btn})
    
    local lbl = Instance.new("TextLabel", btn)
    lbl.Size = UDim2.new(1, withBind and -80 or -10, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = theme.text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Active = false
    
    btn.MouseButton1Click:Connect(function() playSound(sounds.Click, 0.4); callback() end)
    btn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = currentAccent}):Play() end end)
    btn.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement then TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(45,45,55)}):Play() end end)
    
    if withBind then
        local bindBtn = Instance.new("TextButton", btn)
        bindBtn.Size = UDim2.new(0, 55, 0, 26)
        bindBtn.Position = UDim2.new(1, -65, 0.5, -13)
        bindBtn.BackgroundColor3 = theme.sidebar
        bindBtn.Text = config.keybinds[name] or "[ None ]"
        bindBtn.TextColor3 = theme.subtext
        bindBtn.Font = Enum.Font.GothamBold
        bindBtn.TextSize = 11
        bindBtn.ZIndex = 5
        Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 5)
        bindBtn.MouseButton1Click:Connect(function()
            if listeningBind then return end
            listeningBind = name
            bindBtn.Text = "[ ... ]"
        end)
        keybinds[name] = { Toggle = callback, BindBtn = bindBtn, KeyCode = config.keybinds[name] and Enum.KeyCode[config.keybinds[name]] or nil }
    end
end

local function addDropdown(parent, name, options, defaultVal, callback, order)
    local frame = Instance.new("Frame", parent)
    frame.Size = UDim2.new(1, -10, 0, 44)
    frame.BackgroundColor3 = theme.card
    frame.BorderSizePixel = 0
    frame.LayoutOrder = order
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    registerUI({type = "bgTrans", obj = frame})

    local lbl = Instance.new("TextLabel", frame)
    lbl.Size = UDim2.new(1, -150, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.TextColor3 = theme.text
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Active = false

    local currentVal = defaultVal
    local dropBtn = Instance.new("TextButton", frame)
    dropBtn.Size = UDim2.new(0, 120, 0, 28)
    dropBtn.Position = UDim2.new(1, -130, 0.5, -14)
    dropBtn.BackgroundColor3 = theme.sidebar
    dropBtn.Text = currentVal
    dropBtn.TextColor3 = theme.text
    dropBtn.Font = Enum.Font.GothamBold
    dropBtn.TextSize = 12
    dropBtn.ZIndex = 5
    Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 5)

    dropBtn.MouseButton1Click:Connect(function()
        local idx = table.find(options, currentVal) or 1
        local nextIdx = idx % #options + 1
        currentVal = options[nextIdx]
        dropBtn.Text = currentVal
        callback(currentVal)
        saveConfig()
    end)
end

-- [[ LÓGICA DE PODERES ]]
local function setConn(name, conn)
    if powerConnections[name] then powerConnections[name]:Disconnect() end
    powerConnections[name] = conn
end

-- Vuelo (con variantes)
local bv, bg
local function toggleFlight(state)
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end
    local char = player.Character
    local hum = char and char:FindFirstChild("Humanoid")
    if hum then hum.PlatformStand = false end
    if state then
        task.spawn(function()
            if not char then char = player.CharacterAdded:Wait() end
            local hrp = char:WaitForChild("HumanoidRootPart")
            local hum = char:WaitForChild("Humanoid")
            bv = Instance.new("BodyVelocity", hrp); bv.MaxForce = Vector3.new(1,1,1)*math.huge
            bg = Instance.new("BodyGyro", hrp); bg.MaxTorque = Vector3.new(1,1,1)*math.huge; bg.P = 10000
            setConn("Flight", RunService.RenderStepped:Connect(function()
                if not bv or not bv.Parent then return end
                local speed = config.sliders.FlightSpeed or 50
                local mode = config.subConfigs.FlightMode or "WASD"
                if mode == "WASD" then
                    local cam = Workspace.CurrentCamera
                    local dir = Vector3.zero
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end
                    if dir.Magnitude > 0 then dir = dir.Unit end
                    bv.Velocity = dir * speed
                    bg.CFrame = cam.CFrame
                else -- Mouse Follow
                    local target = mouse.Hit.Position
                    local dir = (target - hrp.Position).Unit
                    bv.Velocity = dir * speed
                    bg.CFrame = CFrame.new(hrp.Position, target)
                end
                hum.PlatformStand = true
            end))
        end)
    else setConn("Flight", nil) end
end

-- Noclip (guarda originales)
local function toggleNoclip(state)
    if state then
        local char = player.Character
        if char then
            for _, part in char:GetDescendants() do
                if part:IsA("BasePart") then
                    noclipOriginals[part] = part.CanCollide
                    part.CanCollide = false
                end
            end
        end
        setConn("Noclip", RunService.Stepped:Connect(function()
            local c = player.Character
            if c then
                for _, part in c:GetDescendants() do
                    if part:IsA("BasePart") then
                        if noclipOriginals[part] == nil then noclipOriginals[part] = part.CanCollide end
                        part.CanCollide = false
                    end
                end
            end
        end))
    else
        setConn("Noclip", nil)
        for part, orig in pairs(noclipOriginals) do
            if part and part.Parent then part.CanCollide = orig end
        end
        table.clear(noclipOriginals)
    end
end

-- Saltos Infinitos (variantes)
local function toggleInfJump(state)
    if state then
        local mode = config.subConfigs.JumpMode or "A"
        if mode == "A" then
            setConn("InfJump", UserInputService.JumpRequest:Connect(function()
                if player.Character and player.Character:FindFirstChild("Humanoid") then
                    player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end))
        else
            setConn("InfJump", RunService.RenderStepped:Connect(function()
                local char = player.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local hum = char.Humanoid
                    if hum.FloorMaterial == Enum.Material.Air then
                        char.HumanoidRootPart.Velocity = Vector3.new(char.HumanoidRootPart.Velocity.X, 50, char.HumanoidRootPart.Velocity.Z)
                    end
                end
            end))
        end
    else setConn("InfJump", nil) end
end

-- Rayos X
local xrayData = {}
local function toggleXray(state)
    local isChar = function(o) return o.Parent and o.Parent:FindFirstChild("Humanoid") end
    if state then
        for _, obj in Workspace:GetDescendants() do
            if obj:IsA("BasePart") and not isChar(obj) and obj.Transparency < 1 then
                xrayData[obj] = obj.Transparency; obj.Transparency = 0.8
            end
        end
        setConn("XRay", Workspace.DescendantAdded:Connect(function(obj)
            if obj:IsA("BasePart") and not isChar(obj) and obj.Transparency < 1 then
                xrayData[obj] = obj.Transparency; obj.Transparency = 0.8
            end
        end))
    else
        setConn("XRay", nil)
        for part, trans in pairs(xrayData) do if part and part.Parent then part.Transparency = trans end end
        table.clear(xrayData)
    end
end

-- Full Gamma
local origLight = {}
local function toggleFullbright(state)
    if state then
        origLight = {Brightness=Lighting.Brightness, Ambient=Lighting.Ambient, OutdoorAmbient=Lighting.OutdoorAmbient, ClockTime=Lighting.ClockTime, FogEnd=Lighting.FogEnd, GlobalShadows=Lighting.GlobalShadows}
        Lighting.Brightness=3; Lighting.Ambient=Color3.new(1,1,1); Lighting.OutdoorAmbient=Color3.new(1,1,1); Lighting.ClockTime=14; Lighting.FogEnd=100000; Lighting.GlobalShadows=false
    else for p,v in pairs(origLight) do Lighting[p]=v end end
end

-- ESP con colores
local espObjs = {}
local espTracers = {}
local function updateTracers()
    for _, b in pairs(espTracers) do if b then b:Destroy() end end
    table.clear(espTracers)
    if config.subConfigs.ESP_Rays and toggleObjects["ESP"] and toggleObjects["ESP"]:GetState() then
        local my = player.Character
        if my and my:FindFirstChild("HumanoidRootPart") then
            for plr, hl in pairs(espObjs) do
                if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local a0 = my.HumanoidRootPart:FindFirstChild("ESP_A0") or Instance.new("Attachment", my.HumanoidRootPart)
                    a0.Name = "ESP_A0"
                    local a1 = plr.Character.HumanoidRootPart:FindFirstChild("ESP_A1_"..plr.Name) or Instance.new("Attachment", plr.Character.HumanoidRootPart)
                    a1.Name = "ESP_A1_"..plr.Name
                    local beam = Instance.new("Beam")
                    beam.Attachment0=a0; beam.Attachment1=a1
                    beam.Color = ColorSequence.new(Color3.new(unpack(config.subConfigs.Tracer_Color)))
                    beam.Width0=0.1; beam.Width1=0.1
                    beam.Parent = my.HumanoidRootPart
                    espTracers[plr] = beam
                end
            end
        end
    end
end

local function toggleESP(state)
    local add = function(plr)
        if plr ~= player and plr.Character and not espObjs[plr] then
            local hl = Instance.new("Highlight", plr.Character)
            hl.FillColor = Color3.new(unpack(config.subConfigs.ESP_Color))
            hl.OutlineColor = Color3.new(1,1,1)
            hl.DepthMode = Enum.HighlightDepthMode.Occluded
            espObjs[plr] = hl
            updateTracers()
        end
    end
    if state then
        for _, p in Players:GetPlayers() do add(p) end
        setConn("ESP", Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() task.wait(1) add(p) end) end))
    else
        setConn("ESP", nil)
        for p, h in pairs(espObjs) do if h and h.Parent then h:Destroy() end end
        table.clear(espObjs)
        updateTracers()
    end
end

-- Click TP
local function toggleClickTP(state)
    if state then
        setConn("ClickTP", UserInputService.InputBegan:Connect(function(input, proc)
            if proc then return end
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                local c = player.Character
                if c and c:FindFirstChild("HumanoidRootPart") then
                    c.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0,3,0))
                end
            end
        end))
    else setConn("ClickTP", nil) end
end

-- Dash
local dashCooldown = false
local function performDash()
    if dashCooldown then return end
    dashCooldown = true
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    local cam = Workspace.CurrentCamera
    local dir = cam.CFrame.LookVector
    dir = Vector3.new(dir.X, 0, dir.Z).Unit
    hrp.Velocity = dir * 150
    task.wait(1.5)
    dashCooldown = false
end

-- Anti-Gravity (caminar en el aire)
local function toggleAntiGravity(state)
    if state then
        setConn("AntiGrav", RunService.RenderStepped:Connect(function()
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hum = char.Humanoid
                local hrp = char.HumanoidRootPart
                if hrp.Velocity.Y < 0 then
                    hrp.Velocity = Vector3.new(hrp.Velocity.X, 0, hrp.Velocity.Z)
                end
            end
        end))
    else setConn("AntiGrav", nil) end
end

-- Safe Walk
local function toggleSafeWalk(state)
    if state then
        setConn("SafeWalk", RunService.RenderStepped:Connect(function()
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local hrp = char.HumanoidRootPart
            local rayOrigin = hrp.Position
            local rayDirection = Vector3.new(0, -5, 0)
            local rayParams = RaycastParams.new()
            rayParams.FilterDescendantsInstances = {char}
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            local result = Workspace:Raycast(rayOrigin, rayDirection, rayParams)
            if not result then
                hrp.Velocity = Vector3.new(0, hrp.Velocity.Y, 0)
            end
        end))
    else setConn("SafeWalk", nil) end
end

-- Free Cam
local freecamConn
local function toggleFreeCam(state)
    if state then
        camera.CameraType = Enum.CameraType.Scriptable
        setConn("FreeCam", RunService.RenderStepped:Connect(function()
            local camCF = camera.CFrame
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0,1,0) end
            if dir.Magnitude > 0 then camera.CFrame = camCF + dir.Unit * 2 end
        end))
    else
        setConn("FreeCam", nil)
        camera.CameraType = Enum.CameraType.Custom
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            camera.CameraSubject = player.Character.Humanoid
        end
    end
end

-- Nametags mejorados
local nametagObjs = {}
local function toggleNametags(state)
    if state then
        local addTag = function(plr)
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") and not nametagObjs[plr] then
                local bb = Instance.new("BillboardGui", plr.Character.Head)
                bb.Size = UDim2.new(0, 200, 0, 50)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.AlwaysOnTop = true
                local frame = Instance.new("Frame", bb)
                frame.Size = UDim2.new(1, 0, 1, 0)
                frame.BackgroundColor3 = Color3.new(0,0,0)
                frame.BackgroundTransparency = 0.5
                Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
                local nameLbl = Instance.new("TextLabel", frame)
                nameLbl.Size = UDim2.new(1, 0, 0.5, 0)
                nameLbl.BackgroundTransparency = 1
                nameLbl.Text = plr.Name
                nameLbl.TextColor3 = currentAccent
                nameLbl.Font = Enum.Font.GothamBold
                nameLbl.TextSize = 16
                local infoLbl = Instance.new("TextLabel", frame)
                infoLbl.Size = UDim2.new(1, 0, 0.5, 0)
                infoLbl.Position = UDim2.new(0, 0, 0.5, 0)
                infoLbl.BackgroundTransparency = 1
                infoLbl.TextColor3 = Color3.new(1,1,1)
                infoLbl.Font = Enum.Font.Gotham
                infoLbl.TextSize = 12
                nametagObjs[plr] = {bb = bb, infoLbl = infoLbl}
            end
        end
        for _, plr in Players:GetPlayers() do addTag(plr) end
        setConn("Nametags", RunService.RenderStepped:Connect(function()
            for plr, data in pairs(nametagObjs) do
                if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    local dist = (plr.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
                    local hp = plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health or 0
                    data.infoLbl.Text = string.format("HP: %d | Dist: %.0fm", hp, dist)
                end
            end
        end))
        setConn("NametagsJoin", Players.PlayerAdded:Connect(function(plr) plr.CharacterAdded:Connect(function() task.wait(1) addTag(plr) end) end))
    else
        setConn("Nametags", nil)
        setConn("NametagsJoin", nil)
        for plr, data in pairs(nametagObjs) do if data.bb then data.bb:Destroy() end end
        table.clear(nametagObjs)
    end
end

-- Aim Assist
local function toggleAimAssist(state)
    if state then
        setConn("AimAssist", RunService.RenderStepped:Connect(function()
            local myChar = player.Character
            if not myChar or not myChar:FindFirstChild("HumanoidRootPart") then return end
            local closest = nil
            local closestDist = math.huge
            local aimFOV = config.sliders.AimFOV or 30
            for _, plr in Players:GetPlayers() do
                if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") then
                    local headPos = plr.Character.Head.Position
                    local screenPos, onScreen = camera:WorldToViewportPoint(headPos)
                    if onScreen then
                        local dx = screenPos.X - camera.ViewportSize.X/2
                        local dy = screenPos.Y - camera.ViewportSize.Y/2
                        local dist = math.sqrt(dx*dx + dy*dy)
                        if dist < aimFOV and dist < closestDist then
                            closestDist = dist
                            closest = plr
                        end
                    end
                end
            end
            if closest then
                local headPos = closest.Character.Head.Position
                local currentCF = camera.CFrame
                local targetCF = CFrame.lookAt(currentCF.Position, headPos)
                local smooth = config.subConfigs.AimSmooth or 0.3
                camera.CFrame = currentCF:Lerp(targetCF, smooth)
            end
        end))
    else setConn("AimAssist", nil) end
end

-- Anti Fall Damage (client-side attempt)
local function toggleAntiFall(state)
    if state then
        setConn("AntiFall", RunService.RenderStepped:Connect(function()
            local char = player.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local hrp = char.HumanoidRootPart
            if hrp.Velocity.Y < -100 then
                -- Raycast para detectar suelo cercano
                local ray = Workspace:Raycast(hrp.Position, Vector3.new(0, -10, 0), RaycastParams.new())
                if ray then
                    hrp.Velocity = Vector3.new(hrp.Velocity.X, -50, hrp.Velocity.Z)
                end
            end
        end))
    else setConn("AntiFall", nil) end
end

-- Lunar Gravity
local function toggleLunarGravity(state)
    Workspace.Gravity = state and 10 or 196.2
end

-- No Momentum
local function toggleNoMomentum(state)
    if state then
        setConn("NoMomentum", RunService.Stepped:Connect(function()
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hum = char.Humanoid
                if hum.MoveDirection.Magnitude == 0 then
                    local v = char.HumanoidRootPart.Velocity
                    char.HumanoidRootPart.Velocity = Vector3.new(0, v.Y, 0)
                end
            end
        end))
    else setConn("NoMomentum", nil) end
end

-- Zoom
local function setZoom(val)
    config.sliders.Zoom = val
    camera.FieldOfView = val
    saveConfig()
end

-- Force Camera Modes
local function toggleForceThird(state)
    if state then
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMaxZoomDistance = 500
        player.CameraMinZoomDistance = 5
    else
        player.CameraMode = Enum.CameraMode.Classic
    end
end

local function toggleForceFirst(state)
    if state then
        player.CameraMode = Enum.CameraMode.LockFirstPerson
    else
        player.CameraMode = Enum.CameraMode.Classic
    end
end

-- Acciones
local function spawnPlat()
    local c = player.Character
    if not c or not c:FindFirstChild("HumanoidRootPart") then return end
    local p = Instance.new("Part")
    p.Size = Vector3.new(12,1,12)
    p.CFrame = c.HumanoidRootPart.CFrame * CFrame.new(0,-4,0)
    p.Anchored = true; p.Transparency = 0.5; p.Material = Enum.Material.Neon; p.Color = currentAccent
    p.Parent = Workspace
    table.insert(scriptCreatedParts, p)
end

local function clearPlats() for _, p in ipairs(scriptCreatedParts) do pcall(function() p:Destroy() end) end; table.clear(scriptCreatedParts) end
local function resetChar() player:LoadCharacter() end
local function killChar() local h = player.Character and player.Character:FindFirstChild("Humanoid"); if h then h.Health = 0 end end

local function setSpeed(v) if player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.WalkSpeed = v end end
local function setJump(v) if player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.JumpPower = v end end
local function setFOV(v) camera.FieldOfView = v end

-- [[ MENÚ PRINCIPAL ]]
local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, config.windowSize.Main.W, 0, config.windowSize.Main.H)
mainFrame.Position = UDim2.new(config.windowPos.Main.X, config.windowPos.Main.XOff, config.windowPos.Main.Y, config.windowPos.Main.YOff)
mainFrame.BackgroundColor3 = theme.bg
mainFrame.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.ZIndex = 5
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
local mStroke = Instance.new("UIStroke", mainFrame); mStroke.Color = Color3.fromRGB(40,40,50); mStroke.Thickness = 1.5
registerUI({type = "bgTrans", obj = mainFrame})

local topBar = Instance.new("Frame", mainFrame)
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = theme.sidebar
topBar.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)
registerUI({type = "bgTrans", obj = topBar})

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(0, 150, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Oblivion V8"
title.TextColor3 = theme.text
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left

local cfgBtn = Instance.new("TextButton", topBar)
cfgBtn.Size = UDim2.new(0, 28, 0, 28)
cfgBtn.Position = UDim2.new(1, -70, 0.5, -14)
cfgBtn.BackgroundTransparency = 1
cfgBtn.Text = "⚙️"
cfgBtn.TextSize = 18
cfgBtn.ZIndex = 6

local closeBtn = Instance.new("TextButton", topBar)
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -35, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeBtn.Text = "X"
closeBtn.TextColor3 = theme.text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(1, 0)
closeBtn.ZIndex = 6

makeDraggable(mainFrame, topBar, "Main")
makeResizable(mainFrame, "Main", 400, 300)

local content = Instance.new("ScrollingFrame", mainFrame)
content.Size = UDim2.new(1, -10, 1, -50)
content.Position = UDim2.new(0, 5, 0, 45)
content.BackgroundTransparency = 1
content.ScrollBarThickness = 4
content.ScrollBarImageColor3 = currentAccent
registerUI({type = "fill", obj = content, prop = "ScrollBarImageColor3"})
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
local layout = Instance.new("UIListLayout", content)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)

-- [[ MENÚ DE TELETRANSPORTE ]]
local tpMenu = Instance.new("Frame", screenGui)
tpMenu.Size = UDim2.new(0, config.windowSize.TP.W, 0, config.windowSize.TP.H)
tpMenu.Position = UDim2.new(config.windowPos.TP.X, config.windowPos.TP.XOff, config.windowPos.TP.Y, config.windowPos.TP.YOff)
tpMenu.BackgroundColor3 = theme.bg
tpMenu.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
tpMenu.BorderSizePixel = 0
tpMenu.Visible = false
tpMenu.ZIndex = 10
Instance.new("UICorner", tpMenu).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", tpMenu).Color = currentAccent
registerUI({type = "bgTrans", obj = tpMenu})

local tpTop = Instance.new("Frame", tpMenu)
tpTop.Size = UDim2.new(1, 0, 0, 40)
tpTop.BackgroundColor3 = theme.sidebar
tpTop.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
Instance.new("UICorner", tpTop).CornerRadius = UDim.new(0, 10)
registerUI({type = "bgTrans", obj = tpTop})

local tpTitle = Instance.new("TextLabel", tpTop)
tpTitle.Size = UDim2.new(1, 0, 1, 0)
tpTitle.BackgroundTransparency = 1
tpTitle.Text = T("Teleport")
tpTitle.TextColor3 = theme.text
tpTitle.Font = Enum.Font.GothamBold
tpTitle.TextSize = 16

local tpClose = Instance.new("TextButton", tpTop)
tpClose.Size = UDim2.new(0, 28, 0, 28)
tpClose.Position = UDim2.new(1, -35, 0.5, -14)
tpClose.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
tpClose.Text = "X"
tpClose.TextColor3 = theme.text
tpClose.Font = Enum.Font.GothamBold
tpClose.ZIndex = 11
Instance.new("UICorner", tpClose).CornerRadius = UDim.new(1, 0)

local tpList = Instance.new("ScrollingFrame", tpMenu)
tpList.Size = UDim2.new(1, -20, 1, -60)
tpList.Position = UDim2.new(0, 10, 0, 50)
tpList.BackgroundTransparency = 1
tpList.ScrollBarThickness = 2
tpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
local tpLayout = Instance.new("UIListLayout", tpList)
tpLayout.Padding = UDim.new(0, 5)

makeDraggable(tpMenu, tpTop, "TP")
makeResizable(tpMenu, "TP", 300, 300)

local function updateTPList()
    for _, c in pairs(tpList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local card = Instance.new("Frame", tpList)
            card.Size = UDim2.new(1, 0, 0, 55)
            card.BackgroundColor3 = theme.card
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
            registerUI({type = "bgTrans", obj = card})
            
            local ok, thumb = pcall(function()
                return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
            end)
            local av = Instance.new("ImageLabel", card)
            av.Size = UDim2.new(0, 36, 0, 36)
            av.Position = UDim2.new(0, 8, 0.5, -18)
            av.BackgroundTransparency = 1
            av.Image = ok and thumb or ""
            Instance.new("UICorner", av).CornerRadius = UDim.new(1, 0)
            
            local nm = Instance.new("TextLabel", card)
            nm.Size = UDim2.new(1, -130, 1, 0)
            nm.Position = UDim2.new(0, 52, 0, 0)
            nm.BackgroundTransparency = 1
            nm.Text = plr.DisplayName or plr.Name
            nm.TextColor3 = theme.text
            nm.Font = Enum.Font.GothamMedium
            nm.TextSize = 14
            nm.TextXAlignment = Enum.TextXAlignment.Left
            
            local tpB = Instance.new("TextButton", card)
            tpB.Size = UDim2.new(0, 70, 0, 28)
            tpB.Position = UDim2.new(1, -80, 0.5, -14)
            tpB.BackgroundColor3 = currentAccent
            tpB.Text = T("TP")
            tpB.TextColor3 = theme.text
            tpB.Font = Enum.Font.GothamBold
            tpB.TextSize = 12
            Instance.new("UICorner", tpB).CornerRadius = UDim.new(0, 5)
            registerUI({type = "bg", obj = tpB})
            
            tpB.MouseButton1Click:Connect(function()
                local my = player.Character
                local tg = plr.Character
                if my and my:FindFirstChild("HumanoidRootPart") and tg and tg:FindFirstChild("HumanoidRootPart") then
                    my.HumanoidRootPart.CFrame = tg.HumanoidRootPart.CFrame + Vector3.new(0,0,5)
                    tpMenu.Visible = false
                end
            end)
        end
    end
end

local function openTPMenu()
    tpMenu.Visible = true
    tpMenu.BackgroundTransparency = 1
    TweenService:Create(tpMenu, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
    }):Play()
    updateTPList()
end

tpClose.MouseButton1Click:Connect(function()
    TweenService:Create(tpMenu, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
    task.wait(0.2)
    tpMenu.Visible = false
end)

-- [[ MENÚ WAYPOINTS ]]
local wpMenu = Instance.new("Frame", screenGui)
wpMenu.Size = UDim2.new(0, config.windowSize.Waypoints.W, 0, config.windowSize.Waypoints.H)
wpMenu.Position = UDim2.new(config.windowPos.Waypoints.X, config.windowPos.Waypoints.XOff, config.windowPos.Waypoints.Y, config.windowPos.Waypoints.YOff)
wpMenu.BackgroundColor3 = theme.bg
wpMenu.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
wpMenu.BorderSizePixel = 0
wpMenu.Visible = false
wpMenu.ZIndex = 10
Instance.new("UICorner", wpMenu).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", wpMenu).Color = currentAccent
registerUI({type = "bgTrans", obj = wpMenu})

local wpTop = Instance.new("Frame", wpMenu)
wpTop.Size = UDim2.new(1, 0, 0, 40)
wpTop.BackgroundColor3 = theme.sidebar
wpTop.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
Instance.new("UICorner", wpTop).CornerRadius = UDim.new(0, 10)
registerUI({type = "bgTrans", obj = wpTop})

local wpTitle = Instance.new("TextLabel", wpTop)
wpTitle.Size = UDim2.new(1, 0, 1, 0)
wpTitle.BackgroundTransparency = 1
wpTitle.Text = T("Waypoints")
wpTitle.TextColor3 = theme.text
wpTitle.Font = Enum.Font.GothamBold
wpTitle.TextSize = 16

local wpClose = Instance.new("TextButton", wpTop)
wpClose.Size = UDim2.new(0, 28, 0, 28)
wpClose.Position = UDim2.new(1, -35, 0.5, -14)
wpClose.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
wpClose.Text = "X"
wpClose.TextColor3 = theme.text
wpClose.Font = Enum.Font.GothamBold
wpClose.ZIndex = 11
Instance.new("UICorner", wpClose).CornerRadius = UDim.new(1, 0)

local wpList = Instance.new("ScrollingFrame", wpMenu)
wpList.Size = UDim2.new(1, -20, 1, -60)
wpList.Position = UDim2.new(0, 10, 0, 50)
wpList.BackgroundTransparency = 1
wpList.ScrollBarThickness = 2
wpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
local wpLayout = Instance.new("UIListLayout", wpList)
wpLayout.Padding = UDim.new(0, 5)

makeDraggable(wpMenu, wpTop, "Waypoints")
makeResizable(wpMenu, "Waypoints", 280, 300)

local function updateWPList()
    for _, c in pairs(wpList:GetChildren()) do if c:IsA("Frame") then c:Destroy() end end
    -- Save button
    local saveCard = Instance.new("Frame", wpList)
    saveCard.Size = UDim2.new(1, 0, 0, 45)
    saveCard.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    Instance.new("UICorner", saveCard).CornerRadius = UDim.new(0, 8)
    local saveBtn = Instance.new("TextButton", saveCard)
    saveBtn.Size = UDim2.new(1, 0, 1, 0)
    saveBtn.BackgroundTransparency = 1
    saveBtn.Text = "+ " .. T("SavePos")
    saveBtn.TextColor3 = theme.text
    saveBtn.Font = Enum.Font.GothamBold
    saveBtn.TextSize = 14
    saveBtn.MouseButton1Click:Connect(function()
        local c = player.Character
        if c and c:FindFirstChild("HumanoidRootPart") then
            local p = c.HumanoidRootPart.Position
            table.insert(config.waypoints, {name="WP_"..(#config.waypoints+1), pos={p.X, p.Y, p.Z}})
            saveConfig()
            updateWPList()
        end
    end)
    
    for i, wp in ipairs(config.waypoints) do
        local card = Instance.new("Frame", wpList)
        card.Size = UDim2.new(1, 0, 0, 45)
        card.BackgroundColor3 = theme.card
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)
        registerUI({type = "bgTrans", obj = card})
        
        local nm = Instance.new("TextLabel", card)
        nm.Size = UDim2.new(1, -140, 1, 0)
        nm.Position = UDim2.new(0, 10, 0, 0)
        nm.BackgroundTransparency = 1
        nm.Text = wp.name
        nm.TextColor3 = theme.text
        nm.Font = Enum.Font.GothamMedium
        nm.TextSize = 13
        nm.TextXAlignment = Enum.TextXAlignment.Left
        
        local tpB = Instance.new("TextButton", card)
        tpB.Size = UDim2.new(0, 55, 0, 28)
        tpB.Position = UDim2.new(1, -125, 0.5, -14)
        tpB.BackgroundColor3 = currentAccent
        tpB.Text = T("TP")
        tpB.TextColor3 = theme.text
        tpB.Font = Enum.Font.GothamBold
        tpB.TextSize = 11
        Instance.new("UICorner", tpB).CornerRadius = UDim.new(0, 5)
        registerUI({type = "bg", obj = tpB})
        tpB.MouseButton1Click:Connect(function()
            local c = player.Character
            if c and c:FindFirstChild("HumanoidRootPart") then
                c.HumanoidRootPart.CFrame = CFrame.new(wp.pos[1], wp.pos[2], wp.pos[3])
            end
        end)
        
        local delB = Instance.new("TextButton", card)
        delB.Size = UDim2.new(0, 55, 0, 28)
        delB.Position = UDim2.new(1, -65, 0.5, -14)
        delB.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        delB.Text = "DEL"
        delB.TextColor3 = theme.text
        delB.Font = Enum.Font.GothamBold
        delB.TextSize = 11
        Instance.new("UICorner", delB).CornerRadius = UDim.new(0, 5)
        delB.MouseButton1Click:Connect(function()
            table.remove(config.waypoints, i)
            saveConfig()
            updateWPList()
        end)
    end
end

local function openWPMenu()
    wpMenu.Visible = true
    wpMenu.BackgroundTransparency = 1
    TweenService:Create(wpMenu, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
    }):Play()
    updateWPList()
end

wpClose.MouseButton1Click:Connect(function()
    TweenService:Create(wpMenu, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
    task.wait(0.2)
    wpMenu.Visible = false
end)

-- [[ CONSTRUCCIÓN DEL MENÚ PRINCIPAL ]]
local o = 0
addSection(content, T("Movement"), o); o+=1
addToggle(content, T("Flight"), false, toggleFlight, o, function(sub)
    local lbl = Instance.new("TextLabel", sub)
    lbl.Size = UDim2.new(1, -20, 0, 20); lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = T("FlightMode"); lbl.TextColor3 = theme.text
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local modeBtn = Instance.new("TextButton", sub)
    modeBtn.Size = UDim2.new(1, -20, 0, 28); modeBtn.Position = UDim2.new(0, 10, 0, 24)
    modeBtn.BackgroundColor3 = theme.sidebar
    modeBtn.Text = config.subConfigs.FlightMode == "WASD" and T("WASD") or T("Mouse")
    modeBtn.TextColor3 = theme.text; modeBtn.Font = Enum.Font.GothamBold; modeBtn.TextSize = 12
    Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 5)
    modeBtn.MouseButton1Click:Connect(function()
        config.subConfigs.FlightMode = config.subConfigs.FlightMode == "WASD" and "Mouse" or "WASD"
        modeBtn.Text = config.subConfigs.FlightMode == "WASD" and T("WASD") or T("Mouse")
        saveConfig()
    end)
    
    local lbl2 = Instance.new("TextLabel", sub)
    lbl2.Size = UDim2.new(1, -20, 0, 20); lbl2.Position = UDim2.new(0, 10, 0, 60)
    lbl2.BackgroundTransparency = 1; lbl2.Text = T("FlightSpeed"); lbl2.TextColor3 = theme.text
    lbl2.Font = Enum.Font.GothamBold; lbl2.TextSize = 12
    lbl2.TextXAlignment = Enum.TextXAlignment.Left
    
    local sBg = Instance.new("Frame", sub)
    sBg.Size = UDim2.new(1, -20, 0, 6); sBg.Position = UDim2.new(0, 10, 0, 85)
    sBg.BackgroundColor3 = theme.toggleOff
    Instance.new("UICorner", sBg).CornerRadius = UDim.new(1, 0)
    local sFill = Instance.new("Frame", sBg)
    local curSpeed = config.sliders.FlightSpeed or 50
    sFill.Size = UDim2.new((curSpeed - 10) / 290, 0, 1, 0)
    sFill.BackgroundColor3 = currentAccent
    Instance.new("UICorner", sFill).CornerRadius = UDim.new(1, 0)
    local sBtn = Instance.new("TextButton", sBg)
    sBtn.Size = UDim2.new(1, 0, 1, 0); sBtn.BackgroundTransparency = 1; sBtn.Text = ""
    local dragS = false
    local function updateS(input)
        local rel = math.clamp((input.Position.X - sBg.AbsolutePosition.X) / sBg.AbsoluteSize.X, 0, 1)
        local v = math.floor(10 + 290 * rel)
        sFill.Size = UDim2.new(rel, 0, 1, 0)
        config.sliders.FlightSpeed = v
    end
    sBtn.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragS = true; updateS(input) end end)
    UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 and dragS then dragS = false; saveConfig() end end)
    UserInputService.InputChanged:Connect(function(input) if dragS and input.UserInputType == Enum.UserInputType.MouseMovement then updateS(input) end end)
end)
o+=1; addSlider(content, T("FlightSpeed"), 10, 300, 50, function(v) config.sliders.FlightSpeed=v; saveConfig() end, o)
o+=1; addToggle(content, T("Noclip"), false, toggleNoclip, o)
o+=1; addToggle(content, T("InfJump"), false, toggleInfJump, o, function(sub)
    local lbl = Instance.new("TextLabel", sub)
    lbl.Size = UDim2.new(1, -20, 0, 20); lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = T("JumpMode"); lbl.TextColor3 = theme.text
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    
    local modeBtn = Instance.new("TextButton", sub)
    modeBtn.Size = UDim2.new(1, -20, 0, 28); modeBtn.Position = UDim2.new(0, 10, 0, 24)
    modeBtn.BackgroundColor3 = theme.sidebar
    modeBtn.Text = config.subConfigs.JumpMode == "A" and T("ModeA") or T("ModeB")
    modeBtn.TextColor3 = theme.text; modeBtn.Font = Enum.Font.GothamBold; modeBtn.TextSize = 12
    Instance.new("UICorner", modeBtn).CornerRadius = UDim.new(0, 5)
    modeBtn.MouseButton1Click:Connect(function()
        config.subConfigs.JumpMode = config.subConfigs.JumpMode == "A" and "B" or "A"
        modeBtn.Text = config.subConfigs.JumpMode == "A" and T("ModeA") or T("ModeB")
        saveConfig()
    end)
end)
o+=1; addToggle(content, T("ClickTP"), false, toggleClickTP, o)
o+=1; addToggle(content, T("AntiGravity"), false, toggleAntiGravity, o)
o+=1; addToggle(content, T("SafeWalk"), false, toggleSafeWalk, o)
o+=1; addButton(content, T("Dash"), performDash, o, true)
o+=1; addSlider(content, T("Speed"), 16, 500, 16, setSpeed, o)
o+=1; addSlider(content, T("JumpPower"), 50, 500, 50, setJump, o)

o+=1; addSection(content, T("Visuals"), o)
o+=1; addToggle(content, T("ESP"), false, toggleESP, o, function(sub)
    local l1 = Instance.new("TextLabel", sub)
    l1.Size = UDim2.new(1, -20, 0, 22); l1.Position = UDim2.new(0, 10, 0, 0)
    l1.BackgroundTransparency = 1; l1.Text = T("ESP_Color"); l1.TextColor3 = theme.text
    l1.Font = Enum.Font.GothamBold; l1.TextSize = 12
    l1.TextXAlignment = Enum.TextXAlignment.Left
    
    local c1 = Instance.new("Frame", sub)
    c1.Size = UDim2.new(0, 30, 0, 18); c1.Position = UDim2.new(1, -40, 0, 2)
    c1.BackgroundColor3 = Color3.new(unpack(config.subConfigs.ESP_Color))
    Instance.new("UICorner", c1).CornerRadius = UDim.new(0, 4)
    
    local l2 = Instance.new("TextLabel", sub)
    l2.Size = UDim2.new(1, -20, 0, 22); l2.Position = UDim2.new(0, 10, 0, 26)
    l2.BackgroundTransparency = 1; l2.Text = T("Tracer_Color"); l2.TextColor3 = theme.text
    l2.Font = Enum.Font.GothamBold; l2.TextSize = 12
    l2.TextXAlignment = Enum.TextXAlignment.Left
    
    local c2 = Instance.new("Frame", sub)
    c2.Size = UDim2.new(0, 30, 0, 18); c2.Position = UDim2.new(1, -40, 0, 28)
    c2.BackgroundColor3 = Color3.new(unpack(config.subConfigs.Tracer_Color))
    Instance.new("UICorner", c2).CornerRadius = UDim.new(0, 4)
    
    local tBtn = Instance.new("TextButton", sub)
    tBtn.Size = UDim2.new(1, -20, 0, 28); tBtn.Position = UDim2.new(0, 10, 0, 54)
    tBtn.BackgroundColor3 = theme.sidebar
    tBtn.Text = T("ESP_Rays") .. ": " .. (config.subConfigs.ESP_Rays and "ON" or "OFF")
    tBtn.TextColor3 = theme.text; tBtn.Font = Enum.Font.GothamBold; tBtn.TextSize = 12
    Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 5)
    tBtn.MouseButton1Click:Connect(function()
        config.subConfigs.ESP_Rayos = not config.subConfigs.ESP_Rayos
        config.subConfigs.ESP_Rays = config.subConfigs.ESP_Rayos
        tBtn.Text = T("ESP_Rays") .. ": " .. (config.subConfigs.ESP_Rays and "ON" or "OFF")
        saveConfig(); updateTracers()
    end)
    
    local presetBtn = Instance.new("TextButton", sub)
    presetBtn.Size = UDim2.new(1, -20, 0, 28); presetBtn.Position = UDim2.new(0, 10, 0, 88)
    presetBtn.BackgroundColor3 = theme.sidebar
    presetBtn.Text = "Presets: Red/Cyan/Green/Purple"
    presetBtn.TextColor3 = theme.text; presetBtn.Font = Enum.Font.GothamBold; presetBtn.TextSize = 11
    Instance.new("UICorner", presetBtn).CornerRadius = UDim.new(0, 5)
    local presets = {
        {{1,0,0}, {0,1,1}}, {{0,1,0}, {1,0,1}}, {{0,0.5,1}, {1,1,0}}, {{1,0.5,0}, {0,1,0.5}}
    }
    local pIdx = 1
    presetBtn.MouseButton1Click:Connect(function()
        pIdx = pIdx % #presets + 1
        config.subConfigs.ESP_Color = presets[pIdx][1]
        config.subConfigs.Tracer_Color = presets[pIdx][2]
        c1.BackgroundColor3 = Color3.new(unpack(presets[pIdx][1]))
        c2.BackgroundColor3 = Color3.new(unpack(presets[pIdx][2]))
        saveConfig()
        if toggleObjects["ESP"]:GetState() then
            toggleESP(false); toggleESP(true)
        end
        updateTracers()
    end)
end)
o+=1; addToggle(content, T("FullGamma"), false, toggleFullbright, o)
o+=1; addToggle(content, T("XRay"), false, toggleXray, o)
o+=1; addToggle(content, T("FreeCam"), false, toggleFreeCam, o)
o+=1; addToggle(content, T("Nametags"), false, toggleNametags, o)
o+=1; addSlider(content, T("FOV"), 70, 120, 70, setFOV, o)
o+=1; addSlider(content, T("Zoom"), 30, 120, 70, setZoom, o)

o+=1; addSection(content, T("Utilities"), o)
o+=1; addToggle(content, T("AimAssist"), false, toggleAimAssist, o)
o+=1; addToggle(content, T("AntiFall"), false, toggleAntiFall, o)
o+=1; addToggle(content, T("LunarGravity"), false, toggleLunarGravity, o)
o+=1; addToggle(content, T("NoMomentum"), false, toggleNoMomentum, o)
o+=1; addToggle(content, T("ForceThird"), false, toggleForceThird, o)
o+=1; addToggle(content, T("ForceFirst"), false, toggleForceFirst, o)
o+=1; addSlider(content, "Aim Smoothness", 5, 100, 30, function(v) config.subConfigs.AimSmooth = v/100; saveConfig() end, o)
o+=1; addSlider(content, "Aim FOV Radius", 10, 200, 30, function(v) config.sliders.AimFOV = v; saveConfig() end, o)

o+=1; addSection(content, T("Actions"), o)
o+=1; addButton(content, T("SpawnPlatform"), spawnPlat, o, true)
o+=1; addButton(content, T("ClearPlatforms"), clearPlats, o, true)
o+=1; addButton(content, T("ResetChar"), resetChar, o, true)
o+=1; addButton(content, T("Suicide"), killChar, o, true)
o+=1; addButton(content, T("OpenTP"), openTPMenu, o, true)
o+=1; addButton(content, T("OpenWaypoints"), openWPMenu, o, true)

-- [[ MENÚ CONFIGURACIÓN ]]
local cfgMenu = Instance.new("Frame", screenGui)
cfgMenu.Size = UDim2.new(0, config.windowSize.Config.W, 0, config.windowSize.Config.H)
cfgMenu.Position = UDim2.new(config.windowPos.Config.X, config.windowPos.Config.XOff, config.windowPos.Config.Y, config.windowPos.Config.YOff)
cfgMenu.BackgroundColor3 = theme.bg
cfgMenu.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
cfgMenu.BorderSizePixel = 0
cfgMenu.Visible = false
cfgMenu.ZIndex = 10
Instance.new("UICorner", cfgMenu).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", cfgMenu).Color = currentAccent
registerUI({type = "bgTrans", obj = cfgMenu})

local cfgTop = Instance.new("Frame", cfgMenu)
cfgTop.Size = UDim2.new(1, 0, 0, 40)
cfgTop.BackgroundColor3 = theme.sidebar
cfgTop.BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
Instance.new("UICorner", cfgTop).CornerRadius = UDim.new(0, 10)
registerUI({type = "bgTrans", obj = cfgTop})

local cfgTitle = Instance.new("TextLabel", cfgTop)
cfgTitle.Size = UDim2.new(1, 0, 1, 0)
cfgTitle.BackgroundTransparency = 1
cfgTitle.Text = T("Settings")
cfgTitle.TextColor3 = theme.text
cfgTitle.Font = Enum.Font.GothamBold
cfgTitle.TextSize = 16

local cfgClose = Instance.new("TextButton", cfgTop)
cfgClose.Size = UDim2.new(0, 28, 0, 28)
cfgClose.Position = UDim2.new(1, -35, 0.5, -14)
cfgClose.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
cfgClose.Text = "X"
cfgClose.TextColor3 = theme.text
cfgClose.Font = Enum.Font.GothamBold
cfgClose.ZIndex = 11
Instance.new("UICorner", cfgClose).CornerRadius = UDim.new(1, 0)

local cfgContent = Instance.new("ScrollingFrame", cfgMenu)
cfgContent.Size = UDim2.new(1, -10, 1, -50)
cfgContent.Position = UDim2.new(0, 5, 0, 45)
cfgContent.BackgroundTransparency = 1
cfgContent.ScrollBarThickness = 4
cfgContent.ScrollBarImageColor3 = currentAccent
registerUI({type = "fill", obj = cfgContent})
cfgContent.AutomaticCanvasSize = Enum.AutomaticSize.Y
local cfgLayout = Instance.new("UIListLayout", cfgContent)
cfgLayout.SortOrder = Enum.SortOrder.LayoutOrder
cfgLayout.Padding = UDim.new(0, 6)

makeDraggable(cfgMenu, cfgTop, "Config")
makeResizable(cfgMenu, "Config", 350, 350)

cfgClose.MouseButton1Click:Connect(function()
    TweenService:Create(cfgMenu, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
    task.wait(0.2)
    cfgMenu.Visible = false
end)

local co = 0
addSection(cfgContent, T("Language"), co); co+=1
addDropdown(cfgContent, T("Language"), {"English", "Español"}, currentLang == "en" and "English" or "Español", function(val)
    currentLang = val == "English" and "en" or "es"
    config.lang = currentLang
    saveConfig()
    -- Nota: Para aplicar completamente el cambio de idioma se debería reiniciar el script
    print("Language set to: " .. currentLang .. ". Restart script to fully apply.")
end, co)

co+=1; addSection(cfgContent, T("Appearance"), co)
co+=1; addSlider(cfgContent, T("Opacity"), 10, 100, 95, function(v)
    config.sliders.MenuOpacity = v
    applyOpacity()
    saveConfig()
end, co)
co+=1; addSlider(cfgContent, T("Scale"), 70, 150, 100, function(v)
    uiScale.Scale = v / 100
    config.sliders.MenuScale = v
    saveConfig()
end, co)

co+=1; addSection(cfgContent, T("Color"), co)
co+=1
local hueBar = Instance.new("Frame", cfgContent)
hueBar.Size = UDim2.new(1, -10, 0, 28)
hueBar.BackgroundColor3 = Color3.new(1,1,1)
hueBar.LayoutOrder = co
Instance.new("UICorner", hueBar).CornerRadius = UDim.new(1, 0)
local grad = Instance.new("UIGradient", hueBar)
local cols = {}
for i=0, 10 do table.insert(cols, ColorSequenceKeypoint.new(i/10, Color3.fromHSV(i/10, 0.8, 0.9))) end
grad.Color = ColorSequence.new(cols)

local hKnob = Instance.new("Frame", hueBar)
hKnob.Size = UDim2.new(0, 18, 0, 18)
hKnob.Position = UDim2.new(config.hue, -9, 0.5, -9)
hKnob.BackgroundColor3 = Color3.new(1,1,1)
Instance.new("UICorner", hKnob).CornerRadius = UDim.new(1, 0)
local ks = Instance.new("UIStroke", hKnob); ks.Color = Color3.new(0,0,0); ks.Thickness = 2

local dragH = false
hueBar.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragH = true; updH(input) end end)
UserInputService.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then dragH = false end end)
UserInputService.InputChanged:Connect(function(input) if dragH and input.UserInputType == Enum.UserInputType.MouseMovement then updH(input) end end)
function updH(input)
    local rel = math.clamp((input.Position.X - hueBar.AbsolutePosition.X) / hueBar.AbsoluteSize.X, 0, 1)
    hKnob.Position = UDim2.new(rel, -9, 0.5, -9)
    updateThemeColor(rel)
end

co+=1; addSection(cfgContent, T("System"), co)
co+=1; addButton(cfgContent, T("ResetAll"), function()
    config = {
        lang = "en", keybinds={},
        sliders={Velocidad=16,JumpPower=50,FOV=70,FlightSpeed=50,MenuOpacity=95,MenuScale=100,Zoom=70,AimFOV=30},
        windowPos={Main={X=0.5,Y=0.5,XOff=-275,YOff=-225},TP={X=0.5,Y=0.5,XOff=280,YOff=-225},Config={X=0.5,Y=0.5,XOff=-200,YOff=-200},Waypoints={X=0.5,Y=0.5,XOff=-280,YOff=-225}},
        windowSize={Main={W=520,H=500},TP={W=360,H=450},Config={W=400,H=450},Waypoints={W=340,H=400}},
        hue=0.6,
        subConfigs={ESP_Rays=false,ESP_Color={1,0,0},Tracer_Color={0,1,1},FlightMode="WASD",JumpMode="A",AimSmooth=0.3},
        waypoints={}
    }
    saveConfig()
    cfgMenu.Visible = false; mainFrame.Visible = false; tpMenu.Visible = false; wpMenu.Visible = false
end, co)
co+=1; addButton(cfgContent, T("KillScript"), function()
    for _, c in pairs(powerConnections) do pcall(function() c:Disconnect() end) end
    for _, o in pairs(toggleObjects) do pcall(function() if o:GetState() then o:SetState(false) end end) end
    clearPlats()
    screenGui:Destroy()
end, co)

-- [[ HOTKEYS ]]
UserInputService.InputBegan:Connect(function(input, proc)
    if proc then return end
    if listeningBind then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            local n = listeningBind; listeningBind = nil
            keybinds[n].BindBtn.Text = "[ "..input.KeyCode.Name.." ]"
            keybinds[n].KeyCode = input.KeyCode
            config.keybinds[n] = input.KeyCode.Name
            saveConfig()
        elseif input.KeyCode == Enum.KeyCode.Backspace then
            local n = listeningBind; listeningBind = nil
            keybinds[n].BindBtn.Text = "[ None ]"
            keybinds[n].KeyCode = nil
            config.keybinds[n] = nil
            saveConfig()
        end
    else
        if input.UserInputType == Enum.UserInputType.Keyboard then
            for n, d in pairs(keybinds) do
                if d.KeyCode and input.KeyCode == d.KeyCode then d.Toggle() end
            end
        end
    end
end)

-- [[ APERTURA/CIERRE MENÚ PRINCIPAL ]]
local menuOpen = false
local toggleBtn = Instance.new("TextButton", screenGui)
toggleBtn.Size = UDim2.new(0, 85, 0, 34)
toggleBtn.Position = UDim2.new(0, 10, 1, -44)
toggleBtn.Text = T("Powers")
toggleBtn.BackgroundColor3 = currentAccent
toggleBtn.TextColor3 = theme.text
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 14
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)
registerUI({type = "bg", obj = toggleBtn})

local function toggleMenu()
    menuOpen = not menuOpen
    playSound(sounds.Open, 0.4)
    if menuOpen then
        mainFrame.Visible = true
        mainFrame.BackgroundTransparency = 1
        TweenService:Create(mainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
        }):Play()
    else
        local t = TweenService:Create(mainFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1})
        t:Play()
        t.Completed:Connect(function() if not menuOpen then mainFrame.Visible = false end end)
    end
end

toggleBtn.MouseButton1Click:Connect(toggleMenu)
closeBtn.MouseButton1Click:Connect(toggleMenu)
cfgBtn.MouseButton1Click:Connect(function() 
    cfgMenu.Visible = not cfgMenu.Visible
    if cfgMenu.Visible then
        cfgMenu.BackgroundTransparency = 1
        TweenService:Create(cfgMenu, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundTransparency = 1 - (math.max(10, config.sliders.MenuOpacity)/100)
        }):Play()
    end
end)
UserInputService.InputBegan:Connect(function(input, proc) if not proc and input.KeyCode == Enum.KeyCode.RightShift then toggleMenu() end end)

-- Manejo de muerte
local function onCharAdded(char)
    local hum = char:WaitForChild("Humanoid")
    hum.Died:Connect(function()
        for n, o in pairs(toggleObjects) do if o:GetState() then o:SetState(false) end end
    end)
end
if player.Character then onCharAdded(player.Character) end
player.CharacterAdded:Connect(onCharAdded)

-- Aplicar configuraciones iniciales
applyOpacity()
if config.sliders.Zoom then camera.FieldOfView = config.sliders.Zoom end

print("✅ Oblivion V8 Ultimate loaded. Default: English. Press RightShift to open.")
