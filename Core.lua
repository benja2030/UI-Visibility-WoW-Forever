-- UI Visibility: core
-- Shared settings, texts, helpers, options window, help window, update loop
-- and slash commands. Each part of the interface is a module in its own file.

local ADDON_NAME, ns = ...

ns.PREFIX = "|cff33ff99UI Visibility:|r "
ns.ICON = "Interface\\AddOns\\UIVisibility\\Media\\Icon"
ns.TICK = 0.05      -- fast update interval (seconds), shared by all modules
ns.SLOW_TICK = 5    -- slow update interval (seconds)

ns.moduleList = {}
ns.moduleByKey = {}

function ns.RegisterModule(mod)
    ns.moduleList[#ns.moduleList + 1] = mod
    ns.moduleByKey[mod.key] = mod
end

---------------------------------------------------------------------------
-- Texts
---------------------------------------------------------------------------
ns.LOCALES = { en = {}, es = {} }
ns.L = ns.LOCALES.en

function ns.AddLocale(lang, strings)
    for k, v in pairs(strings) do ns.LOCALES[lang][k] = v end
end

-- Modules read texts through this table, so they always get the current
-- language even though they load before the settings.
ns.Lproxy = setmetatable({}, {
    __index = function(_, k) return ns.L[k] or ns.LOCALES.en[k] or k end,
})
local L = ns.Lproxy

ns.AddLocale("en", {
    loaded = "active. Type /uiv to open the options.",
    oldAddon = "|cffff8800%s is also enabled.|r UI Visibility already includes it, so disable it in the AddOns list to avoid conflicts.",
    enabled = "Enabled",
    subtitle = "Controls when parts of the interface are visible.",
    languageLabel = "Language:",
    langReload = "language changed. Type /reload to apply it.",
    langPopup = "The language changes after reloading the interface. Reload now?",
    reloadNow = "Reload",
    later = "Later",
    help = "Help",
    tab_general = "General",
    generalTitle = "General options",
    nav_parts = "Interface parts", nav_more = "More",
    moduleToggle_tip = "Turns this module on or off. While it's off, the addon leaves this part of the interface as the game shows it.",
    sec_combat = "Combat",
    desc_actionbars = "Action bars 1 to 8, and the stance, pet, possess and totem bars.",
    desc_xp = "Shows the XP bar on hover and after gaining XP.",
    desc_unitframes = "Player, target, party, raid, boss and other unit frames, and the Personal Resource Display.",
    desc_prd = "The health and resource bars under your character.",
    desc_interface = "Chat, quest trackers, buffs, bags, menu, messages, the experience bar and more.",
    desc_minimap = "The minimap itself, its border, and the texts and buttons around it.",
    desc_names = "Name under the cursor, and names above heads.",
    sec_appearance = "Appearance",
    sec_language = "Language and help",
    sec_profile = "Settings for this character",
    prof_char = "Character: %s",
    prof_accountWide = "Use account-wide settings",
    prof_accountWide_tip = "On: this character shares its settings with every character that has this on. "
        .. "Off: it keeps its own, starting as a copy of the account-wide ones (which stay as they are). The interface reloads.",
    prof_copy = "Copy settings from",
    prof_copy_tip = "Replaces this character's settings with a copy of the ones you pick. This character then uses its own settings. The interface reloads.",
    prof_choose = "Choose...",
    prof_account = "Account-wide settings",
    prof_noneOther = "No other character has its own settings yet",
    prof_note = "Both reload the interface.",
    prof_toOwn = "Give this character its own settings? It starts with a copy of the account-wide ones. The interface reloads.",
    prof_toAccount = "Use the account-wide settings on this character? Its own settings are kept in case you come back. The interface reloads.",
    prof_copyAsk = "Copy the settings of %s to this character? Its current settings are replaced. The interface reloads.",
    fadeSmooth = "Fade smoothness",
    fadeNote = "0 is instant.",
    hoverDelay = "Delay after hover",
    hoverDelay_tip = "How long an element stays visible after the mouse leaves it, before it starts fading out. Hover groups can have their own.",
    seconds = "%.1f s",
    instant = "Instant",
    shown = "Shown", hidden = "Hidden", hover = "On hover",
    notFound = "not found",
    st_off = "turned off. Turn it on at the top of its page (/uiv).",
    helpTitle = "UI Visibility - Help",
    helpText = "If UI Visibility stops loading after a WoW: Forever update:\n\n"
        .. "1. At character select, open the AddOns list.\n\n"
        .. "2. If the addon says |cffffd100Out of date|r, check |cffffd100Load out of date AddOns|r at the top of the list. That's all.\n\n"
        .. "3. If it says |cffffd100Incompatible|r, enter the game and type the command below in chat. It prints a number.\n\n"
        .. "4. Open |cffffd100UIVisibility.toc|r (in Interface\\AddOns\\UIVisibility) with Notepad and replace the number in the first line:\n"
        .. "     ## Interface: (the number)\n\n"
        .. "5. Save the file and restart the game.",
    helpCopy = "Click the box and press Ctrl+C to copy the command.",
    helpFooter = "If the addon doesn't load you can't open this window, so these steps are also in README.txt inside the addon folder.",
    commands = "commands: /uiv, /uiv prd, /uiv xp, /uiv bars, /uiv actionbars, /uiv unitframes, /uiv interface, /uiv minimap, /uiv names, /uiv groups, /uiv regen, /uiv options, /uiv help, /uiv status, /uiv perf, /uiv togglenames",
    perf_none = "nothing measured yet. Try again in a few seconds.",
    perf_head = "%d updates in %.0f s (%.1f a second). Time per update, average and longest:",
    perf_line = "  %s: %.3f ms, longest %.2f ms%s",
    perf_total = "Total: %.3f ms per update, %.1f ms per second. Counting again from now.",
    st_offShort = "off",
})
ns.AddLocale("es", {
    loaded = "activo. Escribe /uiv para abrir las opciones.",
    oldAddon = "|cffff8800%s también está activado.|r UI Visibility ya lo incluye, así que desactívalo en la lista de AddOns para evitar conflictos.",
    enabled = "Activado",
    subtitle = "Controla cuándo se ven las partes de la interfaz.",
    languageLabel = "Idioma:",
    langReload = "idioma cambiado. Escribe /reload para aplicarlo.",
    langPopup = "El idioma cambia al recargar la interfaz. ¿Recargar ahora?",
    reloadNow = "Recargar",
    later = "Más tarde",
    help = "Ayuda",
    tab_general = "General",
    generalTitle = "Opciones generales",
    nav_parts = "Partes de la interfaz", nav_more = "Más",
    moduleToggle_tip = "Activa o desactiva este módulo. Mientras está desactivado, el addon deja esta parte de la interfaz como la muestra el juego.",
    sec_combat = "Combate",
    desc_actionbars = "Barras de acción 1 a 8, y las barras de posturas, mascota, posesión y tótems.",
    desc_xp = "Muestra la barra de XP con el mouse y al ganar XP.",
    desc_unitframes = "Marcos del jugador, objetivo, grupo, banda, jefes y otros, y el Personal Resource Display.",
    desc_prd = "Las barras de vida y recurso bajo tu personaje.",
    desc_interface = "Chat, misiones, beneficios, bolsas, menú, mensajes, la barra de experiencia y más.",
    desc_minimap = "El minimapa, su borde, y los textos y botones a su alrededor.",
    desc_names = "Nombre bajo el cursor y nombres sobre la cabeza.",
    sec_appearance = "Apariencia",
    sec_language = "Idioma y ayuda",
    sec_profile = "Configuración de este personaje",
    prof_char = "Personaje: %s",
    prof_accountWide = "Usar la configuración de la cuenta",
    prof_accountWide_tip = "Activado: este personaje comparte su configuración con todos los personajes que lo tengan activado. "
        .. "Desactivado: tiene la suya propia, que empieza como copia de la de la cuenta (que queda igual). La interfaz se recarga.",
    prof_copy = "Copiar configuración de",
    prof_copy_tip = "Reemplaza la configuración de este personaje por una copia de la que elijas. El personaje pasa a usar su configuración propia. La interfaz se recarga.",
    prof_choose = "Elegir...",
    prof_account = "Configuración de la cuenta",
    prof_noneOther = "Ningún otro personaje tiene configuración propia todavía",
    prof_note = "Ambos recargan la interfaz.",
    prof_toOwn = "¿Dar a este personaje su propia configuración? Empieza con una copia de la de la cuenta. La interfaz se recarga.",
    prof_toAccount = "¿Usar la configuración de la cuenta en este personaje? Su configuración propia se guarda por si vuelves. La interfaz se recarga.",
    prof_copyAsk = "¿Copiar la configuración de %s a este personaje? Su configuración actual se reemplaza. La interfaz se recarga.",
    fadeSmooth = "Suavidad del fundido",
    fadeNote = "0 es instantáneo.",
    hoverDelay = "Espera tras apuntar",
    hoverDelay_tip = "Cuánto sigue visible un elemento después de quitarle el mouse, antes de empezar a desvanecerse. Los grupos pueden tener la suya.",
    seconds = "%.1f s",
    instant = "Instantáneo",
    shown = "Visible", hidden = "Oculta", hover = "Con el mouse",
    notFound = "no encontrado",
    st_off = "desactivado. Actívalo arriba en su página (/uiv).",
    helpTitle = "UI Visibility - Ayuda",
    helpText = "Si UI Visibility deja de cargar después de una actualización de WoW: Forever:\n\n"
        .. "1. En la selección de personaje, abre la lista de AddOns.\n\n"
        .. "2. Si el addon dice |cffffd100Out of date|r, marca |cffffd100Load out of date AddOns|r arriba de la lista. Con eso basta.\n\n"
        .. "3. Si dice |cffffd100Incompatible|r, entra al juego y escribe en el chat el comando de abajo. Te mostrará un número.\n\n"
        .. "4. Abre |cffffd100UIVisibility.toc|r (en Interface\\AddOns\\UIVisibility) con el Bloc de notas y reemplaza el número de la primera línea:\n"
        .. "     ## Interface: (el número)\n\n"
        .. "5. Guarda el archivo y reinicia el juego.",
    helpCopy = "Haz clic en el recuadro y presiona Ctrl+C para copiar el comando.",
    helpFooter = "Si el addon no carga no podrás abrir esta ventana, así que estos pasos también están en README.txt dentro de la carpeta del addon.",
    commands = "comandos: /uiv, /uiv prd, /uiv xp, /uiv bars, /uiv actionbars, /uiv unitframes, /uiv interface, /uiv minimap, /uiv names, /uiv grupos, /uiv regen, /uiv opciones, /uiv ayuda, /uiv estado, /uiv perf, /uiv togglenames",
    perf_none = "todavía no hay nada medido. Inténtalo en unos segundos.",
    perf_head = "%d actualizaciones en %.0f s (%.1f por segundo). Tiempo por actualización, promedio y máximo:",
    perf_line = "  %s: %.3f ms, máximo %.2f ms%s",
    perf_total = "Total: %.3f ms por actualización, %.1f ms por segundo. Se vuelve a contar desde ahora.",
    st_offShort = "desactivado",
})

function ns.Print(msg) print(ns.PREFIX .. msg) end

---------------------------------------------------------------------------
-- Helpers shared by the modules
---------------------------------------------------------------------------
function ns.IsEditMode()
    return EditModeManagerFrame and EditModeManagerFrame.IsEditModeActive
        and EditModeManagerFrame:IsEditModeActive() and true or false
end

-- Finds an object by path, for example "MinimapCluster.Tracking".
function ns.Resolve(path)
    local obj = _G
    for part in path:gmatch("[^%.]+") do
        if type(obj) ~= "table" then return nil end
        obj = obj[part]
    end
    if type(obj) == "table" and obj.GetAlpha then return obj end
    return nil
end

-- Whether another addon is loaded (for options that need it).
function ns.IsAddOnLoaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) and true or false end
    return IsAddOnLoaded and IsAddOnLoaded(name) and true or false
end

-- Some frames answer with "secret" values that addons can't test (for
-- example parts of the target frame). This tells if a value is one of them.
function ns.IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v)
end

local function EffectiveScale(obj)
    if obj.GetEffectiveScale then return obj:GetEffectiveScale() end
    local parent = obj:GetParent()
    return parent and parent:GetEffectiveScale() or 1
end

-- True if the cursor is inside the object's rectangle on screen. Calculated
-- directly because the game's MouseIsOver fails in Forever.
function ns.IsCursorOver(obj)
    local visible = obj:IsVisible()
    if ns.IsSecret(visible) or not visible then return false end
    local left, bottom, width, height = obj:GetRect()
    if ns.IsSecret(left) or ns.IsSecret(bottom) or ns.IsSecret(width) or ns.IsSecret(height) then
        return false
    end
    if not left then return false end
    local x, y = GetCursorPosition()
    local scale = EffectiveScale(obj)
    x, y = x / scale, y / scale
    return x >= left and x <= left + width and y >= bottom and y <= bottom + height
end

-- Fade duration in seconds, from the "Fade smoothness" setting (0 to 10):
-- 0 is instant, each step adds 0.1 seconds.
function ns.FadeTime()
    local steps = ns.settings and ns.settings.fadeSmoothness or 2
    return steps * 0.1
end

-- How long an element stays shown after the mouse leaves it, in seconds,
-- from the "Delay after hover" setting (tenths of a second, 0 to 5 s).
ns.HOVER_DELAY_MAX = 50
function ns.HoverDelay()
    local tenths = ns.settings and ns.settings.hoverDelay or 5
    return tenths / 10
end

-- The delay for one element ("module.element"). Hover groups replace it
-- with their own when they have one; until they load, the general one.
function ns.HoverDelayFor(id)
    if ns.GroupHoverDelay then
        local d = ns.GroupHoverDelay(id)
        if d then return d end
    end
    return ns.HoverDelay()
end

-- Moves an object's opacity one step toward the target. Returns true while
-- the fade is still in progress.
function ns.Fade(obj, target)
    local current = obj:GetAlpha()
    if ns.IsSecret(current) then
        obj:SetAlpha(target) -- can't read it, so set it directly
        return false
    end
    local diff = target - current
    if math.abs(diff) < 0.001 then return false end
    local fadeTime = ns.FadeTime()
    if fadeTime <= 0 then
        obj:SetAlpha(target)
        return false
    end
    local step = ns.TICK / fadeTime
    if diff > step then diff = step elseif diff < -step then diff = -step end
    obj:SetAlpha(current + diff)
    return true
end

---------------------------------------------------------------------------
-- Option widgets shared by the modules
---------------------------------------------------------------------------
-- Shows an explanation when the mouse is over a label (a FontString).
-- Options shared by every control (checkbox, stepper, slider, dropdown):
--   opts.x: where the label starts (indented under the option it depends on).
--   opts.enabledIf: function; while it returns false the control is greyed
--   out and can't be used.
local function LabelColor(fs, on)
    if on then fs:SetTextColor(1, 1, 1) else fs:SetTextColor(0.5, 0.5, 0.5) end
end

local function IsOn(opts)
    return not (opts and opts.enabledIf) or (opts.enabledIf() and true or false)
end

---------------------------------------------------------------------------
-- Option rows
---------------------------------------------------------------------------
-- Every option is a row: its name on the left, its control (checkbox,
-- dropdown, slider, - / + buttons) in one column at ns.CONTROL_X, so the eye
-- goes straight down. An option that depends on the one above is indented,
-- with a thin tree line to it (level 1, or 2 under that). Checkbox grids
-- (opts.grid) keep the checkbox-then-name layout.
ns.CONTROL_X = 300
local LABEL_X = 20
local INDENT_STEP = 18

-- Level of a row: opts.level, or from the old opts.x positions (40 = 1, 64 = 2).
local function RowLevel(opts)
    if opts and opts.level then return opts.level end
    local x = opts and opts.x
    if not x or x <= 24 then return 0 end
    if x <= 52 then return 1 end
    return 2
end

-- The name of a row, cut to fit before the control column. Returns the font
-- string and where it starts.
function ns.RowLabel(parent, label, y, opts)
    local level = RowLevel(opts)
    local x = LABEL_X + level * INDENT_STEP
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    fs:SetPoint("TOPLEFT", x, y)
    fs:SetWidth(ns.CONTROL_X - 12 - x)
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(false)
    fs:SetText(label)
    if level > 0 then
        -- Tree line: down from the row above, then across to this name.
        local lineX = x - INDENT_STEP + 5
        local down = parent:CreateTexture(nil, "ARTWORK")
        down:SetColorTexture(0.6, 0.6, 0.6, 0.5)
        down:SetSize(1, 26)
        down:SetPoint("TOPLEFT", lineX, y + 19)
        local across = parent:CreateTexture(nil, "ARTWORK")
        across:SetColorTexture(0.6, 0.6, 0.6, 0.5)
        across:SetSize(INDENT_STEP - 8, 1)
        across:SetPoint("TOPLEFT", lineX, y - 7)
    end
    return fs, x
end

function ns.AttachTooltip(parent, fontString, title, tip)
    if not tip then return end
    local hover = CreateFrame("Frame", nil, parent)
    hover:SetAllPoints(fontString)
    hover:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(tip, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

-- A checkbox with a label. Optional "opts":
--   x        horizontal position (default 16; use 32 or more to indent an
--            option that depends on the one above, or ~210 for a second column)
--   width    label width, so it doesn't run into a second column
--   tooltip  explanation shown when the mouse is over the option
--   enabledIf function; while it returns false the option is grayed out
function ns.CreateCheck(parent, label, y, getter, setter, opts)
    opts = ns.ModuleRule(opts)
    if not opts.grid then
        -- Row: name on the left, checkbox in the control column. The whole row is clickable.
        local text, labelX = ns.RowLabel(parent, label, y, opts)
        local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
        cb:SetPoint("TOPLEFT", ns.CONTROL_X - 4, y + 6)
        cb:SetSize(26, 26)
        cb:SetHitRectInsets(-(ns.CONTROL_X - 4 - labelX), 0, 0, 0)
        cb:SetScript("OnClick", function(self) setter(self:GetChecked() and true or false) end)
        cb:SetScript("OnEnter", function(self)
            if not opts.tooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(label, 1, 0.82, 0)
            GameTooltip:AddLine(opts.tooltip, 1, 1, 1, true)
            GameTooltip:Show()
        end)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return function()
            cb:SetChecked(getter())
            local on = IsOn(opts)
            cb:SetEnabled(on)
            LabelColor(text, on)
        end
    end
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", opts.x or 16, y)
    cb:SetSize(26, 26)
    local text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    text:SetJustifyH("LEFT")
    if opts.width then
        text:SetWidth(opts.width)
        text:SetWordWrap(false)
    end
    text:SetText(label)
    cb:SetScript("OnClick", function(self)
        setter(self:GetChecked() and true or false)
    end)
    if opts.tooltip then
        local function show(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(label, 1, 0.82, 0)
            GameTooltip:AddLine(opts.tooltip, 1, 1, 1, true)
            GameTooltip:Show()
        end
        cb:SetScript("OnEnter", show)
        cb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        -- The label is part of the option too.
        cb:SetHitRectInsets(0, -(opts.width or text:GetStringWidth()) - 4, 0, 0)
    end
    return function()
        cb:SetChecked(getter())
        if opts.enabledIf then
            local on = opts.enabledIf() and true or false
            cb:SetEnabled(on)
            if on then text:SetTextColor(1, 1, 1) else text:SetTextColor(0.5, 0.5, 0.5) end
        end
    end
end

-- A small heading inside a section (gray, so it reads below a section title).
function ns.CreateHeader(parent, text, y)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    fs:SetPoint("TOPLEFT", 18, y)
    fs:SetText(text)
end

-- Page header: the page's icon, its name in gold and a one-line description,
-- over a dark band with a gold line under it that fades to the right. A
-- module's page also has the module's on/off switch on the right
-- (opts.mod); opts.onToggle runs after it's clicked. Takes 60 pixels from
-- the top of "parent". Returns a refresh function for the switch.
--   opts: icon (texture path, cropped like a spell icon), desc, mod, onToggle
function ns.CreatePageHeader(parent, title, opts)
    opts = opts or {}
    local band = parent:CreateTexture(nil, "BACKGROUND")
    band:SetPoint("TOPLEFT", 2, -2)
    band:SetPoint("TOPRIGHT", -2, -2)
    band:SetHeight(52)
    band:SetColorTexture(0, 0, 0, 0.45)

    local icon = parent:CreateTexture(nil, "ARTWORK")
    icon:SetSize(36, 36)
    icon:SetPoint("LEFT", band, "LEFT", 10, 0)
    icon:SetTexture(opts.icon or ns.ICON)
    if opts.icon then icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end
    -- A thin dark frame around the icon, like the game's spell icons.
    local iconBorder = parent:CreateTexture(nil, "BORDER")
    iconBorder:SetPoint("TOPLEFT", icon, "TOPLEFT", -1, 1)
    iconBorder:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 1, -1)
    iconBorder:SetColorTexture(0, 0, 0, 0.9)

    local name = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    name:SetPoint("TOPLEFT", icon, "TOPRIGHT", 10, -1)
    name:SetJustifyH("LEFT")
    name:SetWordWrap(false)
    name:SetText(title)

    local desc = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    desc:SetPoint("TOPLEFT", name, "BOTTOMLEFT", 0, -5)
    desc:SetJustifyH("LEFT")
    desc:SetWordWrap(false)
    desc:SetTextColor(0.75, 0.75, 0.75)
    desc:SetText(opts.desc or "")

    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetPoint("TOPLEFT", band, "BOTTOMLEFT", 0, 0)
    line:SetPoint("TOPRIGHT", band, "BOTTOMRIGHT", 0, 0)
    line:SetHeight(1)
    line:SetColorTexture(1, 1, 1, 1)
    local ok = pcall(line.SetGradient, line, "HORIZONTAL",
        CreateColor(1, 0.82, 0, 0.9), CreateColor(1, 0.82, 0, 0))
    if not ok then line:SetColorTexture(1, 0.82, 0, 0.5) end

    local mod = opts.mod
    if not mod then
        name:SetPoint("RIGHT", band, "RIGHT", -10, 0)
        desc:SetPoint("RIGHT", band, "RIGHT", -10, 0)
        return function() end
    end

    -- The module's switch: "Enabled" and a checkbox, both clickable.
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetSize(28, 28)
    check:SetPoint("RIGHT", band, "RIGHT", -8, 0)
    local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("RIGHT", check, "LEFT", -2, 1)
    label:SetText(L.enabled)
    check:SetHitRectInsets(-(math.ceil(label:GetStringWidth()) + 4), 0, 0, 0)
    name:SetPoint("RIGHT", label, "LEFT", -12, 0)
    desc:SetPoint("RIGHT", label, "LEFT", -12, 0)

    local function Refresh()
        local on = mod.db.enabled and true or false
        check:SetChecked(on)
        if on then label:SetTextColor(1, 0.82, 0) else label:SetTextColor(0.5, 0.5, 0.5) end
        icon:SetDesaturated(not on)
    end
    check:SetScript("OnClick", function(self)
        mod.SetEnabled(self:GetChecked() and true or false)
        Refresh()
        if opts.onToggle then opts.onToggle() end
    end)
    check:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(title, 1, 0.82, 0)
        GameTooltip:AddLine(L.moduleToggle_tip, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    check:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return Refresh
end

-- A section title: gold, over a line that fades to the right. Takes about
-- 30 pixels.
function ns.CreateSection(parent, text, y)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", 16, y - 2)
    fs:SetText(text)
    local line = parent:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 1, 1, 1)
    line:SetHeight(1)
    line:SetPoint("TOPLEFT", 16, y - 19)
    line:SetPoint("RIGHT", parent, "RIGHT", -16, 0)
    local ok = pcall(line.SetGradient, line, "HORIZONTAL",
        CreateColor(1, 0.82, 0, 0.35), CreateColor(1, 0.82, 0, 0.03))
    if not ok then line:SetColorTexture(1, 0.82, 0, 0.15) end
end

-- Space between a note and the row below it. The same everywhere; enough for
-- a dropdown, which sits a little higher than its label.
ns.NOTE_GAP = 20

-- A gray explanation. Returns its height, so the next option can go right
-- below it however many lines it takes (then subtract ns.NOTE_GAP).
function ns.CreateNote(parent, text, y, width)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    fs:SetPoint("TOPLEFT", 18, y)
    fs:SetWidth(width or 380)
    fs:SetJustifyH("LEFT")
    fs:SetText(text)
    return math.ceil(fs:GetStringHeight())
end

-- Icon of each module, shown in the page list and the page headers.
local MODULE_ICONS = {
    actionbars = "Interface\\Icons\\Ability_DualWield",
    xp         = "Interface\\Icons\\INV_Scroll_03",
    unitframes = "Interface\\Icons\\INV_Misc_GroupNeedMore",
    prd        = "Interface\\Icons\\Spell_Holy_Renew",
    interface  = "Interface\\Icons\\INV_Misc_Bag_08",
    minimap    = "Interface\\Icons\\INV_Misc_Map_01",
    names      = "Interface\\Icons\\Spell_Holy_MindVision",
    groups     = "Interface\\Icons\\INV_Misc_Spyglass_03",
}

-- Description of a module, or nil.
function ns.ModuleDescription(mod)
    local key = "desc_" .. mod.key
    local text = L[key]
    if text ~= key then return text end
end

-- While a module's page is built (ns.buildingModule), every option on it is
-- greyed out when that module is off, except the module's own Enabled
-- checkbox (opts.master). Returns opts with that rule added.
function ns.ModuleRule(opts)
    opts = opts or {}
    local mod = ns.buildingModule
    if mod and not opts.master and not opts.moduleRule then
        local inner = opts.enabledIf
        opts.enabledIf = function() return mod.db.enabled and (not inner or inner()) end
        opts.moduleRule = true
    end
    return opts
end

function ns.CreateStepper(parent, label, y, getter, setter, minV, maxV, step, suffix, opts)
    opts = ns.ModuleRule(opts)
    local text = ns.RowLabel(parent, label, y, opts)
    ns.AttachTooltip(parent, text, label, opts and opts.tooltip)

    -- - [value] + starting at the control column.
    local value = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    value:SetPoint("TOPLEFT", ns.CONTROL_X + 26, y)
    value:SetJustifyH("CENTER")
    value:SetWidth(44)

    -- "suffix" can be text added after the number, or a function that
    -- formats the whole value.
    local minus, plus
    local function Refresh()
        if type(suffix) == "function" then
            value:SetText(suffix(getter()))
        else
            value:SetText(getter() .. suffix)
        end
        local on = IsOn(opts)
        minus:SetEnabled(on)
        plus:SetEnabled(on)
        LabelColor(text, on)
        LabelColor(value, on)
    end

    minus = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    minus:SetSize(24, 20)
    minus:SetPoint("RIGHT", value, "LEFT", -2, 0)
    minus:SetText("-")
    minus:SetScript("OnClick", function()
        setter(math.max(minV, getter() - step)); Refresh()
    end)

    plus = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    plus:SetSize(24, 20)
    plus:SetPoint("LEFT", value, "RIGHT", 2, 0)
    plus:SetText("+")
    plus:SetScript("OnClick", function()
        setter(math.min(maxV, getter() + step)); Refresh()
    end)
    return Refresh
end

-- A slider from minV to maxV in steps of 1. Uses the game's current slider
-- (MinimalSliderWithSteppersTemplate); if this client doesn't have it,
-- falls back to the - / + stepper. "format" turns a value into its label.
function ns.CreateSlider(parent, label, y, getter, setter, minV, maxV, format, opts)
    opts = ns.ModuleRule(opts)
    local ok, refresh = pcall(function()
        local slider = CreateFrame("Frame", nil, parent, "MinimalSliderWithSteppersTemplate")
        slider:SetPoint("TOPLEFT", ns.CONTROL_X - 6, y + 6)
        slider:SetWidth(200)
        local formatters = {
            [MinimalSliderWithSteppersMixin.Label.Right] =
                CreateMinimalSliderFormatter(MinimalSliderWithSteppersMixin.Label.Right, format),
        }
        slider:Init(getter(), minV, maxV, maxV - minV, formatters)
        slider:RegisterCallback(MinimalSliderWithSteppersMixin.Event.OnValueChanged, function(_, value)
            setter(math.floor(value + 0.5))
        end, slider)

        local text = ns.RowLabel(parent, label, y, opts)
        ns.AttachTooltip(parent, text, label, opts and opts.tooltip)
        return function()
            slider:SetValue(getter())
            local on = IsOn(opts)
            if slider.SetEnabled then pcall(slider.SetEnabled, slider, on) end
            LabelColor(text, on)
            -- The value next to the slider greys out with it.
            local value = slider.RightText or (slider.Label and slider.Label.Right)
            if value and value.SetTextColor then LabelColor(value, on) end
        end
    end)
    if ok then return refresh end
    return ns.CreateStepper(parent, label, y, getter, setter, minV, maxV, 1, "", opts)
end

-- A label with a dropdown menu to pick one of a list of values. "values" are
-- keys translated with L. Uses the game's current dropdown
-- (WowStyle1DropdownTemplate), or the older UIDropDownMenu if this client
-- doesn't have it.
local optionDropdownCount = 0

function ns.CreateDropdown(parent, label, y, values, getter, setter, opts)
    opts = ns.ModuleRule(opts)
    local text = ns.RowLabel(parent, label, y, opts)
    ns.AttachTooltip(parent, text, label, opts and opts.tooltip)

    local ok, dropdown = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    if ok and dropdown and dropdown.SetupMenu then
        dropdown:SetWidth(170)
        dropdown:SetPoint("TOPLEFT", ns.CONTROL_X, y + 6)
        dropdown:SetupMenu(function(_, root)
            for _, value in ipairs(values) do
                root:CreateRadio(L[value],
                    function() return getter() == value end,
                    function() setter(value) end)
            end
        end)
        return function()
            dropdown:GenerateMenu()
            local on = IsOn(opts)
            dropdown:SetEnabled(on)
            LabelColor(text, on)
        end
    end

    optionDropdownCount = optionDropdownCount + 1
    local legacy = CreateFrame("Frame", "UIVisibilityOptionDropdown" .. optionDropdownCount, parent, "UIDropDownMenuTemplate")
    legacy:SetPoint("TOPLEFT", ns.CONTROL_X - 16, y + 8)
    UIDropDownMenu_SetWidth(legacy, 160)
    UIDropDownMenu_Initialize(legacy, function()
        for _, value in ipairs(values) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = L[value]
            info.checked = getter() == value
            info.func = function()
                setter(value)
                UIDropDownMenu_SetText(legacy, L[value])
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    return function()
        UIDropDownMenu_SetText(legacy, L[getter()])
        local on = IsOn(opts)
        if on then UIDropDownMenu_EnableDropDown(legacy) else UIDropDownMenu_DisableDropDown(legacy) end
        LabelColor(text, on)
    end
end

-- A label with a button that cycles through a list of values.
function ns.CreateCycle(parent, label, y, values, getter, setter)
    local text = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint("TOPLEFT", 18, y)
    text:SetText(label)

    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(130, 22)
    button:SetPoint("TOPLEFT", 196, y + 4)

    local function Refresh() button:SetText(L[getter()]) end
    button:SetScript("OnClick", function()
        local current, nextIndex = getter(), 1
        for i, v in ipairs(values) do
            if v == current then nextIndex = (i % #values) + 1 end
        end
        setter(values[nextIndex])
        Refresh()
    end)
    return Refresh
end

---------------------------------------------------------------------------
-- Settings
---------------------------------------------------------------------------
local function ApplyDefaults(target, defaults)
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            if type(target[k]) ~= "table" then target[k] = {} end
            ApplyDefaults(target[k], v)
        elseif target[k] == nil then
            target[k] = v
        end
    end
end

-- Settings per character
-- UIVisibilityDB holds everything, account-wide:
--   language, lastTab: always shared.
--   modules, fadeSmoothness, blockClicks: the account-wide settings.
--   chars["Name - Realm"] = { own = true/false, settings = { modules, fadeSmoothness, blockClicks } }:
--     a character with own = true uses its "settings" instead of the account-wide
--     ones. Turning own off keeps them, in case it's turned on again.
-- ns.settings is the table in use (UIVisibilityDB itself, or a character's).
-- Modules read their settings at load, so switching needs a reload.
local function DeepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do copy[k] = DeepCopy(v) end
    return copy
end
ns.DeepCopy = DeepCopy

local function RealmName()
    for _, get in ipairs({ GetRealmName, GetNormalizedRealmName }) do
        local ok, realm = pcall(get)
        if ok and type(realm) == "string" and not ns.IsSecret(realm) and realm ~= "" then return realm end
    end
    return nil
end

-- "Name - Realm", or "Name - ?" if the realm isn't known. Also returns the
-- name and whether the realm is known.
local function CharKey()
    local name = UnitName("player")
    if type(name) ~= "string" or ns.IsSecret(name) or name == "" then return nil end
    local realm = RealmName()
    return name .. " - " .. (realm or "?"), name, realm ~= nil
end

-- What the options show: the realm only when it's known.
local function CharDisplayName()
    return ns.charKey and (ns.charKey:gsub(" %- %?$", "")) or "?"
end

-- Points every module at a settings table ("settings.modules").
-- "No clicks on invisible elements in combat" used to be in each module;
-- now it's one setting, off if it was off in any module.
local function BindSettings(settings)
    if settings.blockClicks == nil then
        settings.blockClicks = true
        for _, m in pairs(settings.modules) do
            if type(m) == "table" and m.blockClicks == false then settings.blockClicks = false end
        end
    end
    if settings.hoverDelay == nil then settings.hoverDelay = UIVisibilityDB.hoverDelay or 5 end
    for _, mod in ipairs(ns.moduleList) do
        settings.modules[mod.key] = settings.modules[mod.key] or {}
        ApplyDefaults(settings.modules[mod.key], mod.defaults)
        mod.db = settings.modules[mod.key]
    end
    ns.settings = settings
end

-- Picks this character's settings. The realm can be missing when the addon
-- loads, so until login ("final") nothing is decided without it: the
-- account-wide settings stay in use and no "Name - ?" entry is made.
-- Older versions saved such entries; they're moved to the real name, or
-- dropped if they only held own = false (the real entry already exists).
local function SelectCharacter(final)
    local db = UIVisibilityDB
    local key, name, realmKnown = CharKey()
    if not key or (not realmKnown and not final) then return end
    if realmKnown then
        local oldKey = name .. " - ?"
        local old = db.chars[oldKey]
        if old then
            if db.chars[key] == nil then db.chars[key] = old end
            if db.chars[key] == old or not old.own then db.chars[oldKey] = nil end
        end
    end
    local char = db.chars[key] or { own = false }
    db.chars[key] = char
    ns.charKey = key

    local settings = db
    if char.own then
        char.settings = char.settings or {}
        settings = char.settings
        if settings.fadeSmoothness == nil then settings.fadeSmoothness = db.fadeSmoothness end
        settings.modules = settings.modules or {}
    end
    BindSettings(settings)
end

local function InitDB()
    UIVisibilityDB = UIVisibilityDB or {}
    local db = UIVisibilityDB
    if db.language == nil then db.language = "en" end
    if db.lastTab == nil then db.lastTab = "general" end
    if db.fadeSmoothness == nil then db.fadeSmoothness = 2 end
    db.modules = db.modules or {}
    db.chars = db.chars or {}

    ns.db = db
    BindSettings(db)
    SelectCharacter(false)
    ns.L = ns.LOCALES[db.language] or ns.LOCALES.en
end

-- A copy of some settings ("account" or a character key), ready to become
-- this character's. Modules can fix values that belong to this session
-- (mod.OnCopy, like Names' hidden-names state).
local function CopyOf(source)
    local db = UIVisibilityDB
    local from
    if source == "account" then
        from = { modules = db.modules, fadeSmoothness = db.fadeSmoothness, blockClicks = db.blockClicks,
            hoverDelay = db.hoverDelay }
    else
        local char = db.chars[source]
        from = char and char.settings
    end
    if not from then return nil end
    local copy = DeepCopy({ modules = from.modules or {}, fadeSmoothness = from.fadeSmoothness,
        blockClicks = from.blockClicks, hoverDelay = from.hoverDelay })
    for _, mod in ipairs(ns.moduleList) do
        if mod.OnCopy and copy.modules[mod.key] then mod.OnCopy(copy.modules[mod.key], mod.db) end
    end
    return copy
end

-- Characters (other than this one) that have their own settings, sorted.
local function OtherCharacters()
    local list = {}
    for key, char in pairs(UIVisibilityDB.chars or {}) do
        if key ~= ns.charKey and char.own and char.settings then list[#list + 1] = key end
    end
    table.sort(list)
    return list
end

local function UsesOwn()
    local char = ns.charKey and UIVisibilityDB.chars[ns.charKey]
    return char and char.own or false
end

local function ConfirmReload(text, onAccept, onCancel)
    StaticPopupDialogs["UIVISIBILITY_PROFILE"] = {
        text = text,
        button1 = L.reloadNow,
        button2 = CANCEL or L.later,
        OnAccept = onAccept,
        OnCancel = onCancel,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
    StaticPopup_Show("UIVISIBILITY_PROFILE")
end

local function SetOwnSettings(own, onCancel)
    if not ns.charKey or own == UsesOwn() then return end
    ConfirmReload(own and L.prof_toOwn or L.prof_toAccount, function()
        local char = UIVisibilityDB.chars[ns.charKey]
        if own and not char.settings then char.settings = CopyOf("account") end
        char.own = own
        ReloadUI()
    end, onCancel)
end

local function CopySettingsFrom(source)
    if not ns.charKey then return end
    local name = source == "account" and L.prof_account or (source:gsub(" %- %?$", ""))
    ConfirmReload(string.format(L.prof_copyAsk, name), function()
        local copy = CopyOf(source)
        if not copy then return end
        local char = UIVisibilityDB.chars[ns.charKey]
        char.settings = copy
        char.own = true
        ReloadUI()
    end)
end

-- "Copy settings from": a menu of sources, not a choice that stays shown.
local copyDropdownCount = 0
local function CreateCopyDropdown(parent, y)
    local text = ns.RowLabel(parent, L.prof_copy, y)
    ns.AttachTooltip(parent, text, L.prof_copy, L.prof_copy_tip)

    local function Sources()
        local list = {}
        if UsesOwn() then list[1] = "account" end
        for _, key in ipairs(OtherCharacters()) do list[#list + 1] = key end
        return list
    end
    local function Name(source) return source == "account" and L.prof_account or (source:gsub(" %- %?$", "")) end

    local ok, dropdown = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    if ok and dropdown and dropdown.SetupMenu then
        dropdown:SetWidth(170)
        dropdown:SetPoint("TOPLEFT", ns.CONTROL_X, y + 6)
        if dropdown.SetDefaultText then pcall(dropdown.SetDefaultText, dropdown, L.prof_choose) end
        dropdown:SetupMenu(function(_, root)
            local sources = Sources()
            if #sources == 0 then
                root:CreateTitle(L.prof_noneOther)
                return
            end
            for _, source in ipairs(sources) do
                root:CreateButton(Name(source), function() CopySettingsFrom(source) end)
            end
            if #OtherCharacters() == 0 then root:CreateTitle(L.prof_noneOther) end
        end)
        return function()
            dropdown:GenerateMenu()
            if dropdown.Text and not dropdown.SetDefaultText then dropdown.Text:SetText(L.prof_choose) end
            dropdown:SetEnabled(ns.charKey ~= nil)
        end
    end

    copyDropdownCount = copyDropdownCount + 1
    local legacy = CreateFrame("Frame", "UIVisibilityCopyDropdown" .. copyDropdownCount, parent, "UIDropDownMenuTemplate")
    legacy:SetPoint("TOPLEFT", ns.CONTROL_X - 16, y + 8)
    UIDropDownMenu_SetWidth(legacy, 160)
    UIDropDownMenu_Initialize(legacy, function()
        local sources = Sources()
        for _, source in ipairs(sources) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = Name(source)
            info.notCheckable = true
            info.func = function() CopySettingsFrom(source) end
            UIDropDownMenu_AddButton(info)
        end
        if #OtherCharacters() == 0 then
            local info = UIDropDownMenu_CreateInfo()
            info.text = L.prof_noneOther
            info.notCheckable = true
            info.disabled = true
            UIDropDownMenu_AddButton(info)
        end
    end)
    return function() UIDropDownMenu_SetText(legacy, L.prof_choose) end
end

---------------------------------------------------------------------------
-- Help window
---------------------------------------------------------------------------
local HELP_COMMAND = "/dump select(4, GetBuildInfo())"
local helpFrame

function ns.ShowHelp()
    if not helpFrame then
        helpFrame = CreateFrame("Frame", "UIVisibilityHelp", UIParent, "BasicFrameTemplateWithInset")
        helpFrame:SetWidth(400)
        helpFrame:SetPoint("CENTER")
        helpFrame:SetFrameStrata("FULLSCREEN_DIALOG")
        helpFrame:SetMovable(true)
        helpFrame:EnableMouse(true)
        helpFrame:RegisterForDrag("LeftButton")
        helpFrame:SetScript("OnDragStart", helpFrame.StartMoving)
        helpFrame:SetScript("OnDragStop", helpFrame.StopMovingOrSizing)
        tinsert(UISpecialFrames, "UIVisibilityHelp")

        local title = helpFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        title:SetPoint("TOP", 0, -6)
        title:SetText(L.helpTitle)

        local text = helpFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        text:SetPoint("TOPLEFT", 18, -36)
        text:SetWidth(364)
        text:SetJustifyH("LEFT")
        text:SetText(L.helpText)

        local box = CreateFrame("EditBox", nil, helpFrame, "InputBoxTemplate")
        box:SetSize(300, 24)
        box:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 6, -14)
        box:SetAutoFocus(false)
        box:SetText(HELP_COMMAND)
        box:SetCursorPosition(0)
        box:SetScript("OnTextChanged", function(self, userInput)
            if userInput then self:SetText(HELP_COMMAND); self:HighlightText() end
        end)
        box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
        box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

        local copy = helpFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        copy:SetPoint("TOPLEFT", box, "BOTTOMLEFT", -6, -6)
        copy:SetWidth(364)
        copy:SetJustifyH("LEFT")
        copy:SetText(L.helpCopy)

        local footer = helpFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        footer:SetPoint("TOPLEFT", copy, "BOTTOMLEFT", 0, -16)
        footer:SetWidth(364)
        footer:SetJustifyH("LEFT")
        footer:SetText(L.helpFooter)

        helpFrame:SetHeight(36 + text:GetStringHeight() + 14 + 24 + 6
            + copy:GetStringHeight() + 16 + footer:GetStringHeight() + 24)
    end
    helpFrame:Show()
end

-- Language dropdown and Help button, used at the bottom of the option pages.
-- Each language is listed in its own language, so it's easy to find.
local LANGUAGES = {
    { key = "en", name = "English" },
    { key = "es", name = "Español" },
}

local function LanguageName(key)
    for _, lang in ipairs(LANGUAGES) do
        if lang.key == key then return lang.name end
    end
    return key
end

-- Texts are built when a window is created, so a new language needs a
-- reload. The popup offers to do it right away.
local function AskReload()
    StaticPopupDialogs["UIVISIBILITY_RELOAD"] = {
        text = ns.LOCALES[ns.db.language].langPopup,
        button1 = ns.LOCALES[ns.db.language].reloadNow,
        button2 = ns.LOCALES[ns.db.language].later,
        OnAccept = function() ReloadUI() end,
        OnCancel = function() ns.Print(ns.LOCALES[ns.db.language].langReload) end,
        timeout = 0,
        whileDead = true,
        hideOnEscape = true,
        preferredIndex = 3,
    }
    StaticPopup_Show("UIVISIBILITY_RELOAD")
end

local function SetLanguage(key)
    if ns.db.language == key then return end
    ns.db.language = key
    AskReload()
end

local dropdownCount = 0

-- Uses the game's current dropdown (WowStyle1DropdownTemplate). If this
-- client doesn't have it, falls back to the older UIDropDownMenu.
local function CreateLanguageDropdown(parent, label)
    local ok, dropdown = pcall(CreateFrame, "DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    if ok and dropdown and dropdown.SetupMenu then
        dropdown:SetWidth(120)
        dropdown:SetPoint("LEFT", label, "RIGHT", 8, 0)
        dropdown:SetupMenu(function(_, root)
            for _, lang in ipairs(LANGUAGES) do
                root:CreateRadio(lang.name,
                    function() return ns.db.language == lang.key end,
                    function() SetLanguage(lang.key) end)
            end
        end)
        return
    end

    dropdownCount = dropdownCount + 1
    local legacy = CreateFrame("Frame", "UIVisibilityLanguageDropdown" .. dropdownCount, parent, "UIDropDownMenuTemplate")
    legacy:SetPoint("LEFT", label, "RIGHT", -8, -2)
    UIDropDownMenu_SetWidth(legacy, 110)
    UIDropDownMenu_SetText(legacy, LanguageName(ns.db.language))
    UIDropDownMenu_Initialize(legacy, function()
        for _, lang in ipairs(LANGUAGES) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = lang.name
            info.checked = ns.db.language == lang.key
            info.func = function()
                UIDropDownMenu_SetText(legacy, lang.name)
                SetLanguage(lang.key)
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
end

local function CreateBottomButtons(parent, anchorPoint, x, y)
    -- A row like the others: name on the left, dropdown in the control column.
    ns.RowLabel(parent, (L.languageLabel:gsub(":%s*$", "")), y)
    local anchor = CreateFrame("Frame", nil, parent)
    anchor:SetSize(1, 13)
    anchor:SetPoint("TOPLEFT", ns.CONTROL_X - 9, y)
    CreateLanguageDropdown(parent, anchor)

    local helpButton = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    helpButton:SetSize(86, 24)
    helpButton:SetPoint("LEFT", anchor, "RIGHT", 130, 0)
    helpButton:SetText(L.help)
    helpButton:SetScript("OnClick", ns.ShowHelp)
end

-- Scrolling area for option pages. Returns the frame to build the options
-- into. Its height is measured from the options it holds (FitContent), so
-- the scroll bar only scrolls as far as needed. Works with the mouse wheel.
local function CreateScrollArea(parent, top)
    local ok, scroll = pcall(CreateFrame, "ScrollFrame", nil, parent, "ScrollFrameTemplate")
    if not ok or not scroll then
        scroll = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    end
    scroll:SetPoint("TOPLEFT", 0, top)
    scroll:SetPoint("BOTTOMRIGHT", -28, 6)
    scroll:EnableMouseWheel(true)

    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(400, 1)
    scroll:SetScrollChild(content)
    scroll:HookScript("OnSizeChanged", function(self, width)
        if width and width > 0 then content:SetWidth(width) end
    end)
    return content
end

-- Sets the content's height to reach the lowest option inside it. Options
-- are placed from the top with fixed offsets, so their offsets and heights
-- give the total without waiting for the game to lay them out.
local function FitContent(content)
    local lowest = 0
    local function measure(obj)
        for i = 1, obj:GetNumPoints() do
            local point, relativeTo, _, _, y = obj:GetPoint(i)
            if (relativeTo == content or relativeTo == nil) and point and point:find("^TOP") and y then
                local height = obj.GetStringHeight and obj:GetStringHeight() or obj:GetHeight()
                local bottom = y - (height or 0)
                if bottom < lowest then lowest = bottom end
            end
        end
    end
    for _, child in ipairs({ content:GetChildren() }) do measure(child) end
    for _, region in ipairs({ content:GetRegions() }) do measure(region) end
    content:SetHeight(-lowest + 16)
end

-- General page: fade smoothness, combat clicks, regeneration, settings for
-- this character, language and help. Modules are turned on and off at the
-- top of their own page.
local function BuildGeneral(parent, y)
    local refreshers = {}
    local function add(r) refreshers[#refreshers + 1] = r end

    ns.CreateSection(parent, L.sec_appearance, y)
    y = y - 38
    add(ns.CreateSlider(parent, L.fadeSmooth, y,
        function() return ns.settings.fadeSmoothness end,
        function(v) ns.settings.fadeSmoothness = v end,
        0, 10,
        function(v)
            v = math.floor(v + 0.5)
            if v == 0 then return L.instant end
            return tostring(v)
        end,
        { tooltip = L.fadeNote }))
    y = y - 34
    add(ns.CreateSlider(parent, L.hoverDelay, y,
        function() return ns.settings.hoverDelay end,
        function(v) ns.settings.hoverDelay = v end,
        0, ns.HOVER_DELAY_MAX,
        function(v) return string.format(L.seconds, math.floor(v + 0.5) / 10) end,
        { tooltip = L.hoverDelay_tip }))
    y = y - 40

    -- Shared by every module with Show when elements.
    ns.CreateSection(parent, L.sec_combat, y)
    y = y - 34
    add(ns.CreateCheck(parent, L.blockClicks, y,
        function() return ns.settings.blockClicks end,
        function(v)
            ns.settings.blockClicks = v
            for _, m in ipairs(ns.elementModules) do m.MarkDirty() end
        end,
        { tooltip = L.blockClicks_tip }))
    y = y - 44

    ns.CreateSection(parent, L.sec_regen, y)
    y = y - 32
    y = ns.Regen.BuildOptions(parent, y, add)
    y = y - 16

    -- Settings for this character
    ns.CreateSection(parent, L.sec_profile, y)
    y = y - 32
    local who = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    who:SetPoint("TOPLEFT", 20, y)
    who:SetText(string.format(L.prof_char, CharDisplayName()))
    y = y - 24
    local accountCheck
    accountCheck = ns.CreateCheck(parent, L.prof_accountWide, y,
        function() return not UsesOwn() end,
        function(v)
            SetOwnSettings(not v, function() accountCheck() end)
            accountCheck()
        end,
        { tooltip = L.prof_accountWide_tip, enabledIf = function() return ns.charKey ~= nil end })
    add(accountCheck)
    y = y - 32
    add(CreateCopyDropdown(parent, y))
    y = y - 44

    ns.CreateSection(parent, L.sec_language, y)
    y = y - 42
    CreateBottomButtons(parent, "TOPLEFT", 20, y)
    return function() for _, r in ipairs(refreshers) do r() end end
end

---------------------------------------------------------------------------
-- Pages
---------------------------------------------------------------------------
-- Pages are listed on the left of the window under a few headings. Each
-- page is a module; some also hold other modules below their own options
-- ("also"), each with its own header and switch, laid out as on a page of
-- its own. A module not listed here gets a page under the last heading; a
-- module with noPage (Regeneration) has its settings in the General page.
local NAV_LAYOUT = {
    { entries = { "general" } },
    { heading = "nav_parts", entries = {
        "actionbars",
        { key = "unitframes", also = { "prd" } },
        { key = "interface", also = { "xp" } },
        "minimap",
    } },
    { heading = "nav_more", entries = { "names", "groups" } },
}

-- Pages of older versions: opens the page that has that module now.
local OLD_PAGES = {
    pg_bars = "actionbars", bars = "actionbars", pg_frames = "unitframes", pg_interface = "interface",
    pg_minimap = "minimap", pg_names = "names", pg_groups = "groups", pg_prd = "unitframes",
}

local navSections, pageKeys, alsoOf, hostOf

local function GetNav()
    if navSections then return navSections end
    navSections, pageKeys, alsoOf, hostOf = {}, {}, {}, {}
    local used = {}
    local function entry(item)
        local key = type(item) == "table" and item.key or item
        used[key] = true
        if key == "general" then
            pageKeys.general = true
            return { key = "general", label = L.tab_general, title = L.generalTitle }
        end
        local mod = ns.moduleByKey[key]
        if not mod or mod.noPage then return nil end
        pageKeys[key] = true
        alsoOf[key] = {}
        for _, otherKey in ipairs(type(item) == "table" and item.also or {}) do
            local other = ns.moduleByKey[otherKey]
            if other then
                used[otherKey] = true
                hostOf[otherKey] = key
                table.insert(alsoOf[key], other)
            end
        end
        return { key = key, label = L[mod.tabKey or mod.titleKey], title = L[mod.titleKey],
            icon = MODULE_ICONS[key], mod = mod }
    end
    for _, section in ipairs(NAV_LAYOUT) do
        local entries = {}
        for _, item in ipairs(section.entries) do
            local e = entry(item)
            if e then entries[#entries + 1] = e end
        end
        if #entries > 0 then navSections[#navSections + 1] = { heading = section.heading, entries = entries } end
    end
    for _, mod in ipairs(ns.moduleList) do
        if not used[mod.key] then
            local e = entry(mod.key)
            if e then table.insert(navSections[#navSections].entries, e) end
        end
    end
    return navSections
end

-- Turns a module key (or an old page key) into the key of its page.
local function PageKeyFor(key)
    GetNav()
    key = OLD_PAGES[key] or key
    if key and hostOf[key] then key = hostOf[key] end
    if key and pageKeys[key] then return key end
    return "general"
end

-- One module's header and options. "parent" holds them from "y"; the
-- header's switch calls onToggle. Returns a refresh function.
local function BuildModuleBlock(mod, parent, y, onToggle)
    local block = CreateFrame("Frame", nil, parent)
    block:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, y)
    block:SetPoint("RIGHT", parent, "RIGHT", 0, 0)
    block:SetHeight(1)
    local headerRefresh = ns.CreatePageHeader(block, L[mod.titleKey], {
        icon = MODULE_ICONS[mod.key], desc = ns.ModuleDescription(mod), mod = mod, onToggle = onToggle,
    })
    ns.buildingModule = mod
    local refresh = mod.BuildOptions(block, -66)
    ns.buildingModule = nil
    FitContent(block)
    return function()
        headerRefresh()
        refresh()
    end
end

-- Builds a page into "frame": header, then its options in a scrolling area,
-- then the other modules it holds. "afterToggle" runs after a module's
-- switch is clicked. Returns a refresh function.
local function BuildPane(key, frame, afterToggle)
    GetNav()
    local mod = ns.moduleByKey[key]
    local content, full
    local refreshers = {}
    local function toggled()
        full()
        if afterToggle then afterToggle() end
    end
    if key == "general" or not mod then
        refreshers[1] = ns.CreatePageHeader(frame, L.generalTitle, { desc = L.subtitle })
        content = CreateScrollArea(frame, -62)
        refreshers[2] = BuildGeneral(content, -6)
    else
        refreshers[1] = ns.CreatePageHeader(frame, L[mod.titleKey], {
            icon = MODULE_ICONS[key], desc = ns.ModuleDescription(mod), mod = mod, onToggle = toggled,
        })
        content = CreateScrollArea(frame, -62)
        ns.buildingModule = mod
        refreshers[2] = mod.BuildOptions(content, -6)
        ns.buildingModule = nil
        for _, other in ipairs(alsoOf[key] or {}) do
            FitContent(content)
            refreshers[#refreshers + 1] = BuildModuleBlock(other, content, -content:GetHeight() - 8, toggled)
        end
    end
    FitContent(content)
    full = function()
        for _, r in ipairs(refreshers) do r() end
        FitContent(content)
    end
    return full
end

---------------------------------------------------------------------------
-- Floating options window (/uiv): pages listed on the left
---------------------------------------------------------------------------
local window
local navButtons, panes, paneRefresh = {}, {}, {}
local WINDOW_WIDTH, WINDOW_HEIGHT = 740, 600
local NAV_WIDTH = 176

local SelectTab

-- Colors of the list: the open page in gold with a mark on its left,
-- modules that are off in grey.
local function RefreshNav()
    for key, b in pairs(navButtons) do
        local selected = key == ns.db.lastTab
        b.selected:SetShown(selected)
        b.mark:SetShown(selected)
        local mod = ns.moduleByKey[key]
        local off = mod and not mod.db.enabled or false
        if selected then
            b.text:SetTextColor(1, 0.82, 0)
        elseif off then
            b.text:SetTextColor(0.5, 0.5, 0.5)
        else
            b.text:SetTextColor(1, 1, 1)
        end
        b.icon:SetDesaturated(off)
        b.icon:SetAlpha(off and 0.6 or 1)
    end
end

local function CreateNavButton(parent, entry, y)
    local b = CreateFrame("Button", nil, parent)
    b:SetPoint("TOPLEFT", 4, y)
    b:SetPoint("RIGHT", parent, "RIGHT", -4, 0)
    b:SetHeight(24)

    b.selected = b:CreateTexture(nil, "BACKGROUND")
    b.selected:SetAllPoints()
    b.selected:SetColorTexture(1, 0.82, 0, 0.14)
    b.mark = b:CreateTexture(nil, "ARTWORK")
    b.mark:SetPoint("TOPLEFT")
    b.mark:SetPoint("BOTTOMLEFT")
    b.mark:SetWidth(2)
    b.mark:SetColorTexture(1, 0.82, 0, 0.9)
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(18, 18)
    b.icon:SetPoint("LEFT", 8, 0)
    b.icon:SetTexture(entry.icon or ns.ICON)
    if entry.icon then b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) end

    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    b.text:SetPoint("LEFT", b.icon, "RIGHT", 7, 0)
    b.text:SetPoint("RIGHT", -4, 0)
    b.text:SetJustifyH("LEFT")
    b.text:SetWordWrap(false)
    b.text:SetText(entry.label)

    b:SetScript("OnClick", function() SelectTab(entry.key) end)
    return b
end

function SelectTab(key)
    key = PageKeyFor(key)
    ns.db.lastTab = key
    for k, pane in pairs(panes) do pane:SetShown(k == key) end
    if not panes[key] then
        -- Built the first time it's opened. Later, showing it refreshes it.
        local pane = CreateFrame("Frame", nil, window)
        pane:SetPoint("TOPLEFT", NAV_WIDTH + 16, -28)
        pane:SetPoint("BOTTOMRIGHT", -8, 8)
        paneRefresh[key] = BuildPane(key, pane, RefreshNav)
        pane:SetScript("OnShow", function() paneRefresh[key]() end)
        panes[key] = pane
        paneRefresh[key]()
    end
    RefreshNav()
end

local function AddonVersion()
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    if not get then return nil end
    local ok, v = pcall(get, ADDON_NAME, "Version")
    if ok and type(v) == "string" then return v end
end

local function CreateWindow()
    -- The game's window with a round portrait, or a plain one if this client
    -- doesn't have it.
    local ok, frame = pcall(CreateFrame, "Frame", "UIVisibilityWindow", UIParent, "PortraitFrameTemplate")
    local hasPortrait = ok and frame ~= nil
    if not hasPortrait then
        frame = CreateFrame("Frame", "UIVisibilityWindow", UIParent, "BasicFrameTemplateWithInset")
    end
    window = frame
    window:SetSize(WINDOW_WIDTH, WINDOW_HEIGHT)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetToplevel(true)
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    window:Hide()
    tinsert(UISpecialFrames, "UIVisibilityWindow")

    local titled = false
    if hasPortrait then
        if window.SetTitle then titled = pcall(window.SetTitle, window, "UI Visibility") end
        local portraitSet = false
        if window.SetPortraitToAsset then portraitSet = pcall(window.SetPortraitToAsset, window, ns.ICON) end
        if not portraitSet then
            local p = window.PortraitContainer and window.PortraitContainer.portrait or window.portrait
            if p then pcall(p.SetTexture, p, ns.ICON) end
        end
    end
    if not titled then
        local title = window:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        title:SetPoint("TOP", 0, -6)
        title:SetText("UI Visibility")
    end

    -- Version, in the corner next to the portrait.
    local version = AddonVersion()
    if version then
        local v = window:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        v:SetPoint("TOPLEFT", hasPortrait and 64 or 16, -40)
        v:SetText("v" .. version)
    end

    -- Page list: a darker column with a faint gold edge.
    local nav = CreateFrame("Frame", nil, window)
    nav:SetPoint("TOPLEFT", 8, -62)
    nav:SetPoint("BOTTOMLEFT", 8, 8)
    nav:SetWidth(NAV_WIDTH)
    local navBg = nav:CreateTexture(nil, "BACKGROUND")
    navBg:SetAllPoints()
    navBg:SetColorTexture(0, 0, 0, 0.4)
    local edge = nav:CreateTexture(nil, "ARTWORK")
    edge:SetPoint("TOPRIGHT")
    edge:SetPoint("BOTTOMRIGHT")
    edge:SetWidth(1)
    edge:SetColorTexture(1, 0.82, 0, 0.25)

    local y = -6
    for i, section in ipairs(GetNav()) do
        if section.heading then
            if i > 1 then y = y - 8 end
            local heading = nav:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            heading:SetPoint("TOPLEFT", 10, y)
            heading:SetText(L[section.heading])
            y = y - 16
        end
        for _, entry in ipairs(section.entries) do
            navButtons[entry.key] = CreateNavButton(nav, entry, y)
            y = y - 24
        end
    end
end

-- Opens the window on a page. "key" can be a page, a module or "general".
function ns.OpenWindow(key)
    if not window then CreateWindow() end
    window:Show()
    SelectTab(key or ns.db.lastTab)
end

-- Called by the game when UI Visibility is clicked in the minimap's addon
-- button (declared in the .toc with AddonCompartmentFunc).
function UIVisibility_OnAddonCompartmentClick()
    if window and window:IsShown() then
        window:Hide()
    else
        ns.OpenWindow()
    end
end

---------------------------------------------------------------------------
-- Pages in the game's Options > AddOns
---------------------------------------------------------------------------
-- The General page, with one sub-page per page of the window.
local function RegisterSettings()
    if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then
        return
    end

    local main = CreateFrame("Frame")
    main:Hide()
    local mainRefresh = BuildPane("general", main)
    main:SetScript("OnShow", mainRefresh)
    ns.settingsCategory = Settings.RegisterCanvasLayoutCategory(main, "UI Visibility")

    if Settings.RegisterCanvasLayoutSubcategory then
        for _, section in ipairs(GetNav()) do
            for _, entry in ipairs(section.entries) do
                if entry.key ~= "general" then
                    local page = CreateFrame("Frame")
                    page:Hide()
                    local refresh = BuildPane(entry.key, page)
                    page:SetScript("OnShow", refresh)
                    Settings.RegisterCanvasLayoutSubcategory(ns.settingsCategory, page, entry.title)
                end
            end
        end
    end

    Settings.RegisterAddOnCategory(ns.settingsCategory)
end

local function OpenSettings()
    if ns.settingsCategory and Settings.OpenToCategory then
        local ok = pcall(Settings.OpenToCategory, ns.settingsCategory:GetID())
        if ok then return end
    end
    ns.OpenWindow()
end

---------------------------------------------------------------------------
-- Shared update loop
---------------------------------------------------------------------------
local lastEditMode = false

-- Time each module takes on the fast tick, for /uiv perf.
-- perf[key] = { ms = total milliseconds, max = longest tick }; since = when it started counting.
local perf, perfSince, perfTicks = {}, GetTime(), 0

local function Tick()
    local editMode = ns.IsEditMode()
    local editChanged = editMode ~= lastEditMode
    lastEditMode = editMode
    local now = GetTime()
    local clock = debugprofilestop
    perfTicks = perfTicks + 1
    for _, mod in ipairs(ns.moduleList) do
        if editChanged and mod.MarkDirty then mod.MarkDirty() end
        if mod.OnTick then
            local t0 = clock and clock()
            mod.OnTick(now)
            if t0 then
                local ms = clock() - t0
                local p = perf[mod.key] or { ms = 0, max = 0 }
                perf[mod.key] = p
                p.ms = p.ms + ms
                if ms > p.max then p.max = ms end
            end
        end
    end
end

-- /uiv perf: average and longest time per tick for each module since the
-- last /uiv perf (or the login), then starts counting again.
local function PrintPerf()
    local seconds = GetTime() - perfSince
    if perfTicks == 0 or seconds <= 0 then ns.Print(L.perf_none) return end
    ns.Print(string.format(L.perf_head, perfTicks, seconds, perfTicks / seconds))
    local total = 0
    for _, mod in ipairs(ns.moduleList) do
        local p = perf[mod.key]
        if p then
            total = total + p.ms
            ns.Print(string.format(L.perf_line, L[mod.titleKey], p.ms / perfTicks, p.max,
                mod.db.enabled and "" or (" (" .. L.st_offShort .. ")")))
        end
    end
    ns.Print(string.format(L.perf_total, total / perfTicks, total / seconds))
    perf, perfSince, perfTicks = {}, GetTime(), 0
end

local function SlowTick()
    for _, mod in ipairs(ns.moduleList) do
        if mod.OnSlowTick then mod.OnSlowTick() end
    end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local OLD_ADDONS = { "PRDVisibility", "XPBarVisibility", "ClassBarsVisibility", "MinimapElementsVisibility" }

local function IsLoaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) end
    return IsAddOnLoaded and IsAddOnLoaded(name)
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON_NAME then
            InitDB()
        elseif ns.db then
            for _, mod in ipairs(ns.moduleList) do
                if mod.OnAddonLoaded then mod.OnAddonLoaded(arg1) end
            end
        end
    elseif event == "PLAYER_LOGIN" then
        if not ns.db then InitDB() end
        SelectCharacter(true) -- before the modules' OnLogin, which use their settings
        for _, mod in ipairs(ns.moduleList) do
            if mod.OnLogin then mod.OnLogin() end
        end
        RegisterSettings()
        C_Timer.NewTicker(ns.TICK, Tick)
        C_Timer.NewTicker(ns.SLOW_TICK, SlowTick)
        ns.Print(L.loaded)
        for _, name in ipairs(OLD_ADDONS) do
            if IsLoaded(name) then ns.Print(string.format(L.oldAddon, name)) end
        end
    end
end)

---------------------------------------------------------------------------
-- Slash commands (English and Spanish)
---------------------------------------------------------------------------
local TAB_ALIASES = {
    prd = "prd", resource = "prd", recursos = "prd",
    xp = "xp", exp = "xp",
    bars = "actionbars", barras = "actionbars", -- the class bars are in Action bars now
    minimap = "minimap", minimapa = "minimap",
    actionbars = "actionbars", ab = "actionbars",
    unitframes = "unitframes", frames = "unitframes", uf = "unitframes",
    interface = "interface", interfaz = "interface",
    names = "names", nombres = "names",
    groups = "groups", grupos = "groups",
    regen = "regen", regeneration = "regen", regeneracion = "regen",
    general = "general",
}

-- A turned off module says so, instead of listing settings that don't apply.
local function PrintModuleStatus(mod)
    if not mod.db.enabled then
        ns.Print(L[mod.titleKey] .. ": " .. L.st_off)
    elseif mod.PrintStatus then
        mod.PrintStatus()
    end
end

local function PrintAllStatus()
    for _, mod in ipairs(ns.moduleList) do PrintModuleStatus(mod) end
end

-- Handles "cmd arg" for one module: its own commands first, then status.
local function ModuleCommand(mod, cmd, arg)
    if cmd == "" then ns.OpenWindow(mod.key); return end
    if cmd == "status" or cmd == "estado" then
        PrintModuleStatus(mod)
        return
    end
    if mod.Command and mod.Command(cmd, arg) then return end
    ns.Print(L.commands)
end

local function Parse(msg)
    msg = (msg or ""):match("^%s*(.-)%s*$")
    local cmd, arg = msg:match("^(%S*)%s*(.-)$")
    return cmd:lower(), arg
end

SLASH_UIVISIBILITY1 = "/uiv"
SlashCmdList.UIVISIBILITY = function(msg)
    local cmd, arg = Parse(msg)
    if cmd == "" then
        ns.OpenWindow()
    elseif TAB_ALIASES[cmd] == "general" then
        ns.OpenWindow("general")
    elseif TAB_ALIASES[cmd] then
        local sub, subArg = Parse(arg)
        ModuleCommand(ns.moduleByKey[TAB_ALIASES[cmd]], sub, subArg)
    elseif cmd == "options" or cmd == "opciones" then
        OpenSettings()
    elseif cmd == "help" or cmd == "ayuda" then
        ns.ShowHelp()
    elseif cmd == "status" or cmd == "estado" then
        PrintAllStatus()
    elseif cmd == "perf" then
        PrintPerf()
    else
        for _, mod in ipairs(ns.moduleList) do
            if mod.Command and mod.Command(cmd, arg) then return end
        end
        ns.Print(L.commands)
    end
end

-- The old addons' commands still work and go to their module.
local function Alias(slashName, command, moduleKey)
    _G["SLASH_" .. slashName .. "1"] = command
    SlashCmdList[slashName] = function(msg)
        local cmd, arg = Parse(msg)
        if cmd == "options" or cmd == "opciones" then OpenSettings(); return end
        if cmd == "help" or cmd == "ayuda" then ns.ShowHelp(); return end
        ModuleCommand(ns.moduleByKey[moduleKey], cmd, arg)
    end
end
Alias("UIVISIBILITY_PRD", "/prdv", "prd")
Alias("UIVISIBILITY_XP", "/xpbv", "xp")
Alias("UIVISIBILITY_BARS", "/cbv", "actionbars")
Alias("UIVISIBILITY_MINIMAP", "/mev", "minimap")