-- UI Visibility: Personal Resource Display module
--   In combat: full opacity and bar text.
--   Out of combat while health/resource is changing: partial opacity.
--   Out of combat with full bars: hidden.
--
-- Whether you're regenerating comes from Regen.lua, shared with every
-- element that has "Regenerating" ticked in Show when. Its settings (what
-- counts, timing) are in the General page.
--
-- "Also show when" and "Also hide when" (optional, nothing ticked by
-- default): the same conditions as the other modules' Show when (mouse over
-- it, mounted, with a target...), each list with its own opacity. They're
-- applied on top of the rules above:
--   * While any Also show when condition is true, the display uses at least
--     that opacity (it can only become more visible).
--   * While any Also hide when condition is true, the display uses at most
--     that opacity (it can only become less visible). Hide wins over show.
-- The bar text still follows its own option. The display can also be part
-- of a hover group.
--
-- Performance: the display is updated on regeneration changes. The fast tick
-- only checks one time value, to hide the display when a regeneration window
-- ends, plus the condition lists if any condition is ticked or the display
-- is in a hover group.

local ADDON_NAME, ns = ...
local L = ns.Lproxy

local FRAME_NAME = "PersonalResourceDisplayFrame"
local BLIZZ_ADDON = "Blizzard_PersonalResourceDisplay"

ns.AddLocale("en", {
    tab_prd = "Resources",
    prd_title = "Personal Resource Display",
    prd_secOpacity = "Opacity",
    prd_opacityNote = "In combat, while regenerating, and with full bars.",
    prd_secText = "Bar text",
    prd_textCombat = "Only in combat",
    prd_textCombat_tip = "Hides the health and resource numbers out of combat. Turn on Show Bar Text in Edit Mode for the numbers to show at all.",
    prd_inCombat = "In combat", prd_regen = "Regenerating", prd_full = "Full bars",
    prd_st_disabled = "disabled", prd_st_combat = "combat", prd_st_regen = "regenerating", prd_st_idle = "idle",
    prd_status = "Personal Resource Display: %s (%d%%) | reason: %s | resource: %s",
    prd_secConditions = "Conditions",
    prd_conditionsNote = "Extra rules on top of the ones above. Show can only raise the opacity, hide can only lower it (even in combat). Hide wins.",
    prd_showWhen = "Also show when",
    prd_hideWhen = "Also hide when",
    prd_alphaShowMenu = "Opacity when shown: %d%%",
    prd_alphaHideMenu = "Opacity when hidden: %d%%",
    prd_st_showWhen = "also show when: %s | now: %s",
    prd_st_hideWhen = "also hide when: %s | now: %s",
    prd_st_hiding = "hiding",
})
ns.AddLocale("es", {
    tab_prd = "Recursos",
    prd_title = "Personal Resource Display",
    prd_secOpacity = "Opacidad",
    prd_opacityNote = "En combate, mientras regeneras y con las barras llenas.",
    prd_secText = "Texto de las barras",
    prd_textCombat = "Solo en combate",
    prd_textCombat_tip = "Oculta los números de vida y recurso fuera de combate. Activa Show Bar Text en el Modo Edición para que los números se muestren.",
    prd_inCombat = "En combate", prd_regen = "Regenerando", prd_full = "Barras llenas",
    prd_st_disabled = "desactivado", prd_st_combat = "combate", prd_st_regen = "regenerando", prd_st_idle = "en reposo",
    prd_status = "Personal Resource Display: %s (%d%%) | motivo: %s | recurso: %s",
    prd_secConditions = "Condiciones",
    prd_conditionsNote = "Reglas extra sobre las de arriba. Mostrar solo sube la opacidad, ocultar solo la baja (incluso en combate). Gana ocultar.",
    prd_showWhen = "Mostrar también cuando",
    prd_hideWhen = "Ocultar también cuando",
    prd_alphaShowMenu = "Opacidad al mostrarse: %d%%",
    prd_alphaHideMenu = "Opacidad al ocultarse: %d%%",
    prd_st_showWhen = "mostrar también cuando: %s | ahora: %s",
    prd_st_hideWhen = "ocultar también cuando: %s | ahora: %s",
    prd_st_hiding = "ocultando",
})

local mod = {
    key = "prd", titleKey = "prd_title", tabKey = "tab_prd",
    defaults = {
        enabled = true,
        alphaCombat = 100,
        alphaRegen = 50,
        alphaIdle = 0,
        textCombatOnly = true,
        showWhen = {},   -- condition key -> true (Also show when)
        alphaShow = 100,
        hideWhen = {},   -- condition key -> true (Also hide when)
        alphaHide = 0,
    },
}
ns.RegisterModule(mod)

-- For hover groups: the display counts as one element.
local HOVER_ID = "prd.display"
mod.elements = { { key = "display", id = HOVER_ID, label = "prd_title" } }

local prd
local applying = false
local lastReason = "-"
local dirty = true
local nextCheck = math.huge
local targetAlpha  -- opacity the display is fading toward (from the rules above)
local currentState = "disabled"
local hoverUntil = 0

-- Returns "disabled", "combat", "regen" or "idle".
local function GetState()
    local db = mod.db
    if not db.enabled then lastReason = L.prd_st_disabled; return "disabled" end
    if ns.IsEditMode() then lastReason = L.st_edit; return "disabled" end
    local state, reason = ns.Regen.State()
    lastReason = reason
    return state
end

local function TargetAlpha(state)
    local db = mod.db
    if state == "combat" then return db.alphaCombat / 100 end
    if state == "regen" then return db.alphaRegen / 100 end
    if state == "idle" then return db.alphaIdle / 100 end
    return 1
end

-- Bar texts: every text inside the display except the Edit Mode box. The
-- list is rebuilt on the slow tick, not on every update.
local barTexts = {}
local textAlpha

local function RefreshTexts()
    if not prd then return end
    wipe(barTexts)
    local function collect(frame)
        for _, region in ipairs({ frame:GetRegions() }) do
            if region:GetObjectType() == "FontString" then
                barTexts[#barTexts + 1] = region
            end
        end
        for _, child in ipairs({ frame:GetChildren() }) do
            if child ~= prd.Selection then collect(child) end
        end
    end
    collect(prd)
    textAlpha = nil -- apply again to the new list
end

local function ApplyText(state)
    local alpha = 1
    if state ~= "disabled" and state ~= "combat" and mod.db.textCombatOnly then alpha = 0 end
    if alpha == textAlpha then return end
    for _, fs in ipairs(barTexts) do fs:SetAlpha(alpha) end
    textAlpha = alpha
end

local function Apply()
    if not prd then return end
    local state = GetState()
    currentState = state
    targetAlpha = TargetAlpha(state) -- the fast tick fades toward it
    ApplyText(state)
    nextCheck = ns.Regen.NextCheck(GetTime())
    dirty = false
end

function mod.MarkDirty() dirty = true end

---------------------------------------------------------------------------
-- Also show when / Also hide when
---------------------------------------------------------------------------
local function InGroup()
    return ns.IsGroupTrigger and ns.IsGroupTrigger(HOVER_ID) or false
end

local function AnyTicked(conds)
    for _, on in pairs(conds) do
        if on then return true end
    end
    return false
end

-- Mouse over the display, kept for a moment after it leaves. Also tells
-- hover groups.
local function UpdateHover(now)
    local db = mod.db
    if (db.showWhen.hover or db.hideWhen.hover or InGroup()) and ns.IsCursorOver(prd) then
        hoverUntil = now + ns.HoverDelayFor(HOVER_ID)
        ns.elementHoverAt[HOVER_ID] = now
    end
end

-- True if any ticked condition of the list is true now. In the show list,
-- "mouse over it" also counts a hover group showing the display.
local function Met(conds, now, useGroups)
    for _, cond in ipairs(ns.CONDITIONS) do
        if conds[cond.key] then
            if cond.test then
                if ns.ConditionTrue(cond, now) then return true end
            elseif now < hoverUntil
                or (useGroups and ns.GroupShows and ns.GroupShows(HOVER_ID, now)) then
                return true
            end
        end
    end
    return false
end

-- Opacity after the condition lists, from the opacity of the rules above.
local function WithConditions(alpha, now)
    local db = mod.db
    local show, hide = AnyTicked(db.showWhen), AnyTicked(db.hideWhen)
    if not (show or hide or InGroup()) then return alpha end
    UpdateHover(now)
    if show and Met(db.showWhen, now, true) then alpha = math.max(alpha, db.alphaShow / 100) end
    if hide and Met(db.hideWhen, now, false) then alpha = math.min(alpha, db.alphaHide / 100) end
    return alpha
end

function mod.OnTick(now)
    if not prd then return end
    if dirty or now >= nextCheck then Apply() end
    if targetAlpha then
        local goal = targetAlpha
        if currentState ~= "disabled" then goal = WithConditions(goal, now) end
        applying = true
        ns.Fade(prd, goal)
        applying = false
    end
end

function mod.OnSlowTick()
    if prd and mod.db.enabled then
        RefreshTexts()
        dirty = true
    end
end

function mod.SetEnabled(v)
    mod.db.enabled = v
    dirty = true -- when disabled, GetState returns "disabled", which restores everything
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:SetScript("OnEvent", function() RefreshTexts(); dirty = true end)

local function Attach()
    if prd then return true end
    prd = _G[FRAME_NAME]
    if not prd then return false end

    hooksecurefunc(prd, "SetAlpha", function()
        if not applying then dirty = true end
    end)
    prd:HookScript("OnShow", function() dirty = true end)
    RefreshTexts()
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    dirty = true
    return true
end

-- Health and power changes, combat start and end.
ns.Regen.OnChange(function() dirty = true end)

function mod.OnAddonLoaded(name)
    if name == BLIZZ_ADDON then Attach() end
end

function mod.OnLogin()
    Attach()
    -- Listed after the other modules in the Hover groups tab.
    if ns.elementModules then table.insert(ns.elementModules, mod) end
end

---------------------------------------------------------------------------
-- Options, status and commands
---------------------------------------------------------------------------
function mod.BuildOptions(parent, y)
    local refreshers = {}
    local function add(r) refreshers[#refreshers + 1] = r end
    local function set(fn) return function(v) fn(v); dirty = true end end
    local db = function() return mod.db end

    ns.CreateSection(parent, L.prd_secOpacity, y)
    y = y - 32
    for _, item in ipairs({
        { "prd_inCombat", "alphaCombat" }, { "prd_regen", "alphaRegen" }, { "prd_full", "alphaIdle" },
    }) do
        add(ns.CreateStepper(parent, L[item[1]], y,
            function() return db()[item[2]] end, set(function(v) db()[item[2]] = v end), 0, 100, 10, "%"))
        y = y - 28
    end
    y = y - 16

    ns.CreateSection(parent, L.prd_secConditions, y)
    y = y - 36
    for _, list in ipairs({
        { "showWhen", "alphaShow", L.prd_showWhen, L.prd_alphaShowMenu, { 100, 90, 80, 70, 60, 50, 40, 30, 20, 10 } },
        { "hideWhen", "alphaHide", L.prd_hideWhen, L.prd_alphaHideMenu, { 0, 10, 20, 30, 40, 50, 60, 70, 80, 90 } },
    }) do
        local condKey, alphaKey = list[1], list[2]
        add(ns.CreateConditionDropdown(parent, list[3], y, {
            has = function(c) return db()[condKey][c] or false end,
            toggle = function(c)
                local conds = db()[condKey]
                conds[c] = not conds[c] or nil
                dirty = true
            end,
            alpha = function() return db()[alphaKey] end,
            setAlpha = function(v) db()[alphaKey] = v; dirty = true end,
            alphaValues = list[5],
            alphaLabel = list[4],
            tooltip = L.prd_conditionsNote,
            skip = "regen", -- the display already has its own Regenerating opacity
        }))
        y = y - 34
    end
    y = y - 12

    ns.CreateSection(parent, L.prd_secText, y)
    y = y - 34
    add(ns.CreateCheck(parent, L.prd_textCombat, y,
        function() return db().textCombatOnly end, set(function(v) db().textCombatOnly = v end),
        { tooltip = L.prd_textCombat_tip }))

    return function() for _, r in ipairs(refreshers) do r() end end
end

local STATE_KEYS = { disabled = "prd_st_disabled", combat = "prd_st_combat", regen = "prd_st_regen", idle = "prd_st_idle" }

function mod.PrintStatus()
    if not prd then
        ns.Print(L.prd_title .. ": " .. L.notFound)
        return
    end
    local state = GetState()
    ns.Print(string.format(L.prd_status, L[STATE_KEYS[state]],
        math.floor(TargetAlpha(state) * 100 + 0.5), lastReason, L[ns.Regen.PowerKey()]))
    local now = GetTime()
    UpdateHover(now)
    for _, list in ipairs({
        { mod.db.showWhen, mod.db.alphaShow, L.prd_st_showWhen, L.st_showing, true },
        { mod.db.hideWhen, mod.db.alphaHide, L.prd_st_hideWhen, L.prd_st_hiding, false },
    }) do
        local names = {}
        for _, cond in ipairs(ns.CONDITIONS) do
            if list[1][cond.key] then names[#names + 1] = L["cond_" .. cond.key .. "_s"] end
        end
        if #names > 0 then
            local met = state ~= "disabled" and Met(list[1], now, list[5])
            ns.Print(string.format(list[3], table.concat(names, ", "),
                (met and list[4] or L.st_waiting) .. " (" .. list[2] .. "%)"))
        end
    end
end

-- /uiv prd debug: how regeneration is being detected.
function mod.Command(cmd)
    if cmd == "debug" then ns.Regen.PrintDebug(); return true end
    return false
end
