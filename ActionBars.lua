-- UI Visibility: action bars module
-- Action Bars 1 to 8 and the class bars (Stance, Pet, Possess and Totem),
-- using the element engine. Names match Edit Mode: Action Bar 1 is
-- MainActionBar, 2 is MultiBarBottomLeft, and so on.
--
-- These are protected bars: addons can't change their buttons' mouse in
-- combat. Opacity can change at any time; a mouse change made in combat is
-- applied when combat ends.
--
-- The class bars had a module of their own (key "bars") in older versions.
-- Its settings are moved here once, at login; a class bar whose module was
-- off starts as Shown, which is what it looked like.

local ADDON_NAME, ns = ...
local L = ns.Lproxy
local mod

ns.AddLocale("en", {
    tab_actionbars = "Action bars",
    ab_title = "Action bars",
    ab_bar = "Action bar %d",
    ab_classBars = "Class bars",
    bars_stance = "Stance bar", bars_pet = "Pet bar", bars_possess = "Possess bar", bars_totem = "Totem bar",
    ab_note = "Keybinds always work. Changes made in combat apply when it ends.",
    ab_keepButtons = "Hide glows too (needs Glowing Bars)",
    ab_keepButtons_tip = "Glowing Bars makes glowing buttons show even on hidden bars. On: they hide and show with their bar, glow included, on the action bars and the class bars. "
        .. "Bars set to Shown aren't affected. Glowing Bars is available on CurseForge; without it, this option is greyed out.",
})
ns.AddLocale("es", {
    tab_actionbars = "Barras acción",
    ab_title = "Barras de acción",
    ab_bar = "Barra de acción %d",
    ab_classBars = "Barras de clase",
    bars_stance = "Barra de posturas", bars_pet = "Barra de mascota", bars_possess = "Barra de posesión", bars_totem = "Barra de tótems",
    ab_note = "Los atajos siempre funcionan. Los cambios en combate se aplican al terminar.",
    ab_keepButtons = "Ocultar brillos (necesita Glowing Bars)",
    ab_keepButtons_tip = "Glowing Bars hace que los botones que brillan se vean incluso en barras ocultas. Activado: se ocultan y muestran con su barra, brillo incluido, en las barras de acción y las de clase. "
        .. "Las barras en Visible no se ven afectadas. Glowing Bars está disponible en CurseForge; sin él, esta opción aparece en gris.",
})

-- Each bar, its frame and the name its buttons start with.
local BARS = {
    { frame = "MainActionBar",       buttons = "ActionButton" },
    { frame = "MultiBarBottomLeft",  buttons = "MultiBarBottomLeftButton" },
    { frame = "MultiBarBottomRight", buttons = "MultiBarBottomRightButton" },
    { frame = "MultiBarRight",       buttons = "MultiBarRightButton" },
    { frame = "MultiBarLeft",        buttons = "MultiBarLeftButton" },
    { frame = "MultiBar5",           buttons = "MultiBar5Button" },
    { frame = "MultiBar6",           buttons = "MultiBar6Button" },
    { frame = "MultiBar7",           buttons = "MultiBar7Button" },
}
local CLASS_BARS = {
    { key = "stance",  label = "bars_stance",  frame = "StanceBar",               buttons = "StanceButton" },
    { key = "pet",     label = "bars_pet",     frame = "PetActionBar",            buttons = "PetActionButton" },
    { key = "possess", label = "bars_possess", frame = "PossessActionBar",        buttons = "PossessButton" },
    { key = "totem",   label = "bars_totem",   frame = "MultiCastActionBarFrame", buttons = "MultiCastActionButton" },
}

local elements, modes = {}, {}
for i, bar in ipairs(BARS) do
    -- Each label is built from "Action bar %d" in the current language.
    ns.AddLocale("en", { ["ab_bar" .. i] = string.format(ns.LOCALES.en.ab_bar, i) })
    ns.AddLocale("es", { ["ab_bar" .. i] = string.format(ns.LOCALES.es.ab_bar, i) })
    elements[#elements + 1] = { key = "bar" .. i, label = "ab_bar" .. i, frame = bar.frame, buttons = bar.buttons }
    modes["bar" .. i] = "shown"
end
for i, bar in ipairs(CLASS_BARS) do
    elements[#elements + 1] = { key = bar.key, label = bar.label, frame = bar.frame, buttons = bar.buttons,
        header = i == 1 and "ab_classBars" or nil }
    modes[bar.key] = "shown"
end

mod = ns.NewElementsModule({
    key = "actionbars", titleKey = "ab_title", tabKey = "tab_actionbars",
    noteKey = "ab_note",
    elements = elements,
    defaults = { enabled = true, modes = modes, keepButtons = true },
    extraOptions = function(parent, y, add, changed, isOn)
        add(ns.CreateCheck(parent, L.ab_keepButtons, y,
            function() return mod.db.keepButtons end,
            function(v) mod.db.keepButtons = v; changed() end,
            { tooltip = L.ab_keepButtons_tip, width = 400,
              enabledIf = function() return isOn() and ns.IsAddOnLoaded("GlowingBars") end }))
        return y - 28
    end,
})

---------------------------------------------------------------------------
-- Settings of the old Class bars module
---------------------------------------------------------------------------
local function MigrateClassBars()
    local old = ns.settings and ns.settings.modules and ns.settings.modules.bars
    if type(old) ~= "table" or old.merged then return end
    old.merged = true
    local db = mod.db
    for _, bar in ipairs(CLASS_BARS) do
        local key = bar.key
        if old.enabled ~= false and type(old.modes) == "table" and old.modes[key] then
            db.modes[key] = old.modes[key]
        else
            db.modes[key] = "shown"
        end
        for _, field in ipairs({ "conditions", "alphaOn", "alphaOff", "alphaRegen" }) do
            if type(old[field]) == "table" and old[field][key] ~= nil then
                db[field][key] = ns.DeepCopy(old[field][key])
            end
        end
    end
end

local engineLogin = mod.OnLogin
function mod.OnLogin()
    MigrateClassBars()
    engineLogin()
end

---------------------------------------------------------------------------
-- Buttons that ignore their bar's opacity
---------------------------------------------------------------------------
-- Glowing Bars (and similar addons) call SetIgnoreParentAlpha(true) on
-- glowing buttons so they show at full opacity whatever their bar's. On a
-- bar UI Visibility hides or fades, that makes the button and its glow pop
-- out. Each button of a controlled bar is hooked: when it's told to ignore
-- its bar, it's set back right away (Glowing Bars only sets it once per
-- glow, so they don't fight). A check every second covers buttons that
-- already ignored their bar before it became controlled, and buttons whose
-- state the game doesn't report. /uiv actionbars glow shows what's going on.
local buttonBar = {} -- button -> element key of its bar
local hooked = {}

local function Controlled(key)
    local db = mod.db
    return db and db.enabled and db.keepButtons and db.modes[key] ~= "shown" and not ns.IsEditMode() or false
end

-- true, false, or nil when the game doesn't say.
local function Ignoring(button)
    if not button.IsIgnoringParentAlpha then return nil end
    local ok, v = pcall(button.IsIgnoringParentAlpha, button)
    if not ok or ns.IsSecret(v) then return nil end
    return v == true
end

local function Follow(button)
    local key = buttonBar[button]
    if key and Controlled(key) and Ignoring(button) ~= false then
        pcall(button.SetIgnoreParentAlpha, button, false)
    end
end

-- The buttons of a bar: its children, plus the standard button names (in
-- case they sit inside another frame of the bar).
local function BarButtons(bar, element)
    local list, seen = {}, {}
    local function addButton(b)
        if b and not seen[b] and b.SetIgnoreParentAlpha then
            seen[b] = true
            list[#list + 1] = b
        end
    end
    for _, child in ipairs({ bar:GetChildren() }) do addButton(child) end
    for i = 1, 12 do addButton(_G[element.buttons .. i]) end
    return list
end

local function TrackBar(bar, element)
    for _, button in ipairs(BarButtons(bar, element)) do
        buttonBar[button] = element.key
        if not hooked[button] then
            hooked[button] = true
            hooksecurefunc(button, "SetIgnoreParentAlpha", function(self, ignore)
                if ignore then Follow(self) end
            end)
        end
        Follow(button)
    end
end

-- /uiv actionbars glow: what each bar and its buttons are doing.
local function PrintGlow()
    for _, element in ipairs(elements) do
        local bar = ns.Resolve(element.frame)
        if not bar then
            ns.Print(L[element.label] .. ": " .. L.notFound)
        else
            local buttons = BarButtons(bar, element)
            local standing = {}
            for _, b in ipairs(buttons) do
                if Ignoring(b) ~= false then
                    local ok, eff = pcall(b.GetEffectiveAlpha, b)
                    standing[#standing + 1] = string.format("%s (%s, %s)", b:GetName() or "?",
                        Ignoring(b) == nil and "?" or "ignoring",
                        ok and not ns.IsSecret(eff) and string.format("%.2f", eff) or "?")
                end
            end
            local hookedCount = 0
            for _, b in ipairs(buttons) do
                if hooked[b] then hookedCount = hookedCount + 1 end
            end
            local okA, alpha = pcall(bar.GetAlpha, bar)
            ns.Print(string.format("%s: mode %s, controlled %s, bar alpha %s, %d buttons, %d hooked, ignoring: %s",
                L[element.label], tostring(mod.db.modes[element.key]), tostring(Controlled(element.key)),
                okA and not ns.IsSecret(alpha) and string.format("%.2f", alpha) or "?",
                #buttons, hookedCount, #standing > 0 and table.concat(standing, ", ") or "none"))
        end
    end
end

function mod.Command(cmd)
    if cmd == "glow" then PrintGlow(); return true end
end

local nextCheck = 0
local engineTick = mod.OnTick
function mod.OnTick(now)
    engineTick(now)
    if now < nextCheck then return end
    nextCheck = now + 1
    for _, element in ipairs(elements) do
        local bar = ns.Resolve(element.frame)
        if bar and bar.GetChildren then TrackBar(bar, element) end
    end
end
