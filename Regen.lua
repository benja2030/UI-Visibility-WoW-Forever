-- UI Visibility: regeneration detection
-- Tells whether the player is regenerating out of combat: health or a
-- tracked resource isn't full (or rage hasn't drained to 0). Shared by the
-- Personal Resource Display and by every element that has "Regenerating"
-- ticked in Show when.
--
-- Forever hides current health and power values from addons (secret values),
-- so three methods are tried in order:
--   1. values: exact, when the game gives them.
--   2. bar fill: the size of the Personal Resource Display's bars on screen,
--      while that display is shown.
--   3. activity: while regenerating, the game fires health and power events;
--      when the bars are full (or rage reaches 0), they stop. The wait time
--      adapts to the rhythm of the regeneration ticks.
--
-- Its settings (what counts, and the timing of method 3) are in the General
-- page. It's a module without a page of its own and can't be turned off.

local ADDON_NAME, ns = ...
local L = ns.Lproxy

ns.AddLocale("en", {
    rg_title = "Regeneration",
    sec_regen = "Regeneration",
    rg_note = "Used by the Personal Resource Display, and by any element with \"Regenerating\" ticked in Show when.",
    rg_health = "Health",
    mana = "Mana", rage = "Rage", energy = "Energy", other = "Other resources",
    rage_tip = "Rage drains to zero out of combat, so it counts while it's draining.",
    other_tip = "Runic power, focus and other resources.",
    rg_counts = "Counts as regenerating",
    rg_maxDelay = "Initial wait",
    rg_maxDelay_tip = "How long to wait after the last change before it stops counting as regenerating, until the addon learns how often you regenerate.",
    rg_margin = "Margin",
    rg_margin_tip = "Extra time after the expected next regeneration tick. Raise it if things hide while you're still regenerating; lower it if they take too long to hide.",
    rg_st_combat = "in combat", rg_st_regen = "regenerating", rg_st_idle = "not regenerating",
    rg_r_dead = "dead", rg_r_partial = "bars not full", rg_r_full = "bars full",
    rg_r_health = "health changing", rg_r_power = "%s changing", rg_r_none = "no changes",
    rg_status = "Regeneration: %s (%s) | detection: %s | resource: %s",
    rg_debug = "health: last event %.1fs ago, counts %.1fs more | resource: last event %.1fs ago, counts %.1fs more",
    rg_method = "detection: %s | health rhythm: %s (+%.1fs learned) | resource rhythm: %s (+%.1fs learned)",
    rg_m_values = "exact (values)", rg_m_bars = "exact (bar fill)", rg_m_activity = "activity",
    rg_unknown = "unknown",
})
ns.AddLocale("es", {
    rg_title = "Regeneración",
    sec_regen = "Regeneración",
    rg_note = "La usan el Personal Resource Display y cualquier elemento con \"Regenerando\" marcado en Mostrar cuando.",
    rg_health = "Vida",
    mana = "Maná", rage = "Rabia", energy = "Energía", other = "Otros recursos",
    rage_tip = "La rabia baja a cero fuera de combate, así que cuenta mientras baja.",
    other_tip = "Poder rúnico, enfoque y otros recursos.",
    rg_counts = "Cuenta como regeneración",
    rg_maxDelay = "Espera inicial",
    rg_maxDelay_tip = "Cuánto esperar tras el último cambio antes de dejar de contar como regeneración, hasta que el addon aprenda cada cuánto regeneras.",
    rg_margin = "Margen",
    rg_margin_tip = "Tiempo extra después del siguiente pulso de regeneración esperado. Súbelo si las cosas se ocultan mientras aún regeneras; bájalo si tardan demasiado en ocultarse.",
    rg_st_combat = "en combate", rg_st_regen = "regenerando", rg_st_idle = "sin regenerar",
    rg_r_dead = "muerto", rg_r_partial = "barras incompletas", rg_r_full = "barras llenas",
    rg_r_health = "vida cambiando", rg_r_power = "%s cambiando", rg_r_none = "sin cambios",
    rg_status = "Regeneración: %s (%s) | detección: %s | recurso: %s",
    rg_debug = "vida: último evento hace %.1fs, cuenta %.1fs más | recurso: último evento hace %.1fs, cuenta %.1fs más",
    rg_method = "detección: %s | ritmo de vida: %s (+%.1fs aprendido) | ritmo de recurso: %s (+%.1fs aprendido)",
    rg_m_values = "exacta (valores)", rg_m_bars = "exacta (relleno de barra)", rg_m_activity = "actividad",
    rg_unknown = "desconocido",
})

local mod = {
    key = "regen", titleKey = "rg_title",
    noPage = true, -- settings live in the General page
    defaults = {
        enabled = true, -- always on; there's no switch for it
        health = true,
        power = { mana = true, rage = true, energy = true, other = true },
        maxDelay = 6,
        margin = 3, -- tenths of a second added after the expected next pulse
    },
}
ns.RegisterModule(mod)

local Regen = {}
ns.Regen = Regen

local POWER_KEYS = { [0] = "mana", [1] = "rage", [3] = "energy" }
local DECAY_POWER = { [1] = true, [6] = true } -- resources that drop to 0 at rest
local MANA_PAUSE = 5.5 -- mana stops regenerating for a few seconds after casting

local track = {
    health = { last = 0, untilTime = 0, intervals = {}, learned = 0 },
    power  = { last = 0, untilTime = 0, intervals = {}, learned = 0 },
}
local lastMethod = "rg_m_activity"
local lastReason = "-"
local listeners = {}

-- The answer is kept until something changes (an event) or time moves on.
local cacheTime, cacheState = -1, nil

local function IsSecret(v)
    return issecretvalue and issecretvalue(v)
end

local function PowerKey()
    return POWER_KEYS[UnitPowerType("player")] or "other"
end
Regen.PowerKey = PowerKey

---------------------------------------------------------------------------
-- Activity (method 3)
---------------------------------------------------------------------------
-- Regeneration comes in pulses. The wait after the last pulse is the usual
-- interval between pulses (the median of the last three, so one odd interval
-- doesn't change it) plus a small margin set by the user. The "Initial wait"
-- setting is only used until the rhythm is known.
local RHYTHM_LIMIT = 10   -- intervals longer than this mean regeneration stopped
local DUPLICATE = 0.05    -- events this close together belong to the same pulse
local LEARN_MAX = 1.5     -- most extra wait the addon can learn (seconds)
local LEARN_STEP = 0.1    -- extra added on top of a late pulse's delay
local LEARN_DECAY = 0.97  -- each on-time pulse keeps 97% of the learned wait

local function Rhythm(t)
    local n = #t.intervals
    if n == 0 then return 0 end
    local sorted = {}
    for i, v in ipairs(t.intervals) do sorted[i] = v end
    table.sort(sorted)
    if n % 2 == 1 then return sorted[(n + 1) / 2] end
    return (sorted[n / 2] + sorted[n / 2 + 1]) / 2
end

-- Learning: if a pulse arrives after the wait ran out (so things already hid
-- while still regenerating), the delay is learned and added to the next
-- waits. Pulses that arrive on time slowly shrink what was learned.
local function MarkActivity(t)
    local now = GetTime()
    local interval = now - t.last
    local previousUntil = t.untilTime
    t.last = now
    if interval > RHYTHM_LIMIT then
        wipe(t.intervals) -- a new regeneration started
    elseif interval > DUPLICATE then
        local rhythm = Rhythm(t)
        if rhythm > 0 and now > previousUntil and interval < rhythm * 2
            and not InCombatLockdown() then
            -- Late pulse: it stopped counting too early.
            t.learned = math.min(LEARN_MAX, t.learned + (now - previousUntil) + LEARN_STEP)
        else
            t.learned = t.learned * LEARN_DECAY
        end
        table.insert(t.intervals, interval)
        if #t.intervals > 3 then table.remove(t.intervals, 1) end
    end
    local rhythm = Rhythm(t)
    local timeout
    if rhythm > 0 then
        timeout = math.min(RHYTHM_LIMIT, rhythm * 1.05 + mod.db.margin / 10 + t.learned)
    else
        timeout = mod.db.maxDelay
    end
    t.untilTime = math.max(t.untilTime, now + timeout)
end

---------------------------------------------------------------------------
-- Bar fill (method 2)
---------------------------------------------------------------------------
-- Fraction (0 to 1) of a status bar that is filled, read from the size of its
-- fill on screen. nil if the game keeps that secret too.
local function BarFill(bar)
    if not bar or not bar.GetStatusBarTexture then return nil end
    local ok, fill = pcall(function()
        local texture = bar:GetStatusBarTexture()
        if not texture then return nil end
        local barWidth, fillWidth = bar:GetWidth(), texture:GetWidth()
        if IsSecret(barWidth) or IsSecret(fillWidth) then return nil end
        if barWidth <= 0 then return nil end
        local shown = texture:IsShown()
        if IsSecret(shown) then return nil end
        if not shown then return 0 end
        return fillWidth / barWidth
    end)
    if ok then return fill end
    return nil
end

-- The Personal Resource Display, only while the game shows it (its bars
-- aren't laid out otherwise). Its opacity doesn't matter.
local function Display()
    local prd = rawget(_G, "PersonalResourceDisplayFrame")
    if not prd then return nil end
    local shown = prd:IsShown()
    if IsSecret(shown) or not shown then return nil end
    return prd
end

-- true/false from the bars' fill, nil if not readable.
local function BarCheck()
    local prd = Display()
    if not prd then return nil end
    local db = mod.db
    if db.health then
        local fill = BarFill(prd.HealthBarsContainer and prd.HealthBarsContainer.healthBar)
        if fill == nil then return nil end
        if fill < 0.995 then return true end
    end
    if db.power[PowerKey()] then
        local bar = prd.PowerBar
        if bar and bar:IsShown() then
            local fill = BarFill(bar)
            if fill == nil then return nil end
            if DECAY_POWER[UnitPowerType("player")] then
                if fill > 0.005 then return true end
            elseif fill < 0.995 then
                return true
            end
        end
    end
    return false
end

---------------------------------------------------------------------------
-- Values (method 1)
---------------------------------------------------------------------------
-- true/false if values are readable, nil if they are secret.
local function ExactCheck()
    local db = mod.db
    if db.health then
        local hp, hpMax = UnitHealth("player"), UnitHealthMax("player")
        if IsSecret(hp) or IsSecret(hpMax) then return nil end
        if hp < hpMax then return true end
    end
    if db.power[PowerKey()] then
        local pType = UnitPowerType("player")
        local p, pMax = UnitPower("player", pType), UnitPowerMax("player", pType)
        if IsSecret(p) or IsSecret(pMax) then return nil end
        if pMax > 0 then
            if DECAY_POWER[pType] then
                if p > 0 then return true end
            elseif p < pMax then
                return true
            end
        end
    end
    return false
end

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------
local function InCombat()
    if InCombatLockdown() then return true end
    local ok, v = pcall(UnitAffectingCombat, "player")
    return ok and not IsSecret(v) and v and true or false
end

local function Compute()
    local db = mod.db
    if InCombat() then lastReason = L.rg_st_combat; return "combat" end
    if UnitIsDeadOrGhost("player") then lastReason = L.rg_r_dead; return "idle" end

    local exact = ExactCheck()
    if exact ~= nil then
        lastMethod = "rg_m_values"
    else
        exact = BarCheck()
        if exact ~= nil then lastMethod = "rg_m_bars" end
    end
    if exact ~= nil then
        lastReason = exact and L.rg_r_partial or L.rg_r_full
        return exact and "regen" or "idle"
    end
    lastMethod = "rg_m_activity"

    local now = GetTime()
    if db.health and now < track.health.untilTime then
        lastReason = L.rg_r_health; return "regen"
    end
    if db.power[PowerKey()] and now < track.power.untilTime then
        lastReason = string.format(L.rg_r_power, L[PowerKey()]); return "regen"
    end
    lastReason = L.rg_r_none
    return "idle"
end

-- "combat", "regen" or "idle", and the reason.
function Regen.State()
    if not mod.db then return "idle", "-" end
    local now = GetTime()
    if now ~= cacheTime or not cacheState then
        cacheState = Compute()
        cacheTime = now
    end
    return cacheState, lastReason
end

function Regen.IsRegenerating()
    return (Regen.State()) == "regen"
end

-- Next moment the state can change without an event: the end of a
-- regeneration window. With bar detection the bar can finish filling between
-- events, so it's checked again shortly while not full.
function Regen.NextCheck(now)
    local nextCheck = math.huge
    if lastMethod == "rg_m_bars" and cacheState == "regen" then nextCheck = now + 0.2 end
    for _, t in pairs(track) do
        if t.untilTime > now and t.untilTime < nextCheck then nextCheck = t.untilTime end
    end
    return nextCheck
end

-- fn() is called whenever something that can change the state happens.
function Regen.OnChange(fn)
    listeners[#listeners + 1] = fn
end

local function Changed()
    cacheState = nil
    for _, fn in ipairs(listeners) do fn() end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:SetScript("OnEvent", function(_, event)
    if not mod.db then return end
    local now = GetTime()
    if event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
        MarkActivity(track.health)
    elseif event == "UNIT_POWER_UPDATE" or event == "UNIT_MAXPOWER" then
        MarkActivity(track.power)
    elseif event == "UNIT_DISPLAYPOWER" then
        track.power.last = 0
        MarkActivity(track.power)
    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        if PowerKey() == "mana" then
            track.power.untilTime = math.max(track.power.untilTime, now + MANA_PAUSE)
        end
    elseif event == "PLAYER_REGEN_ENABLED" then
        track.health.untilTime = math.max(track.health.untilTime, now + 2)
        track.power.untilTime = math.max(track.power.untilTime, now + 2)
    end
    Changed()
end)

-- Older versions kept these settings in the Personal Resource Display.
local function Migrate()
    local db = mod.db
    if db.migrated then return end
    db.migrated = true
    local old = ns.settings and ns.settings.modules and ns.settings.modules.prd
    if type(old) ~= "table" then return end
    if old.health ~= nil then db.health = old.health end
    if type(old.power) == "table" then
        for key, v in pairs(old.power) do db.power[key] = v end
    end
    if old.maxDelay then db.maxDelay = old.maxDelay end
    if old.margin then db.margin = old.margin end
end

function mod.OnLogin()
    Migrate()
    events:RegisterEvent("PLAYER_ENTERING_WORLD")
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:RegisterUnitEvent("UNIT_HEALTH", "player")
    events:RegisterUnitEvent("UNIT_MAXHEALTH", "player")
    events:RegisterUnitEvent("UNIT_POWER_UPDATE", "player")
    events:RegisterUnitEvent("UNIT_MAXPOWER", "player")
    events:RegisterUnitEvent("UNIT_DISPLAYPOWER", "player")
    events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
end

function mod.SetEnabled() end -- always on

---------------------------------------------------------------------------
-- Options (shown in the General page), status and debug
---------------------------------------------------------------------------
-- Builds the options into "parent" from "y". "add" collects refreshers.
-- Returns the new y.
function Regen.BuildOptions(parent, y, add)
    local db = function() return mod.db end
    local function set(fn) return function(v) fn(v); Changed() end end

    y = y - ns.CreateNote(parent, L.rg_note, y) - ns.NOTE_GAP + 4
    ns.CreateHeader(parent, L.rg_counts, y)
    y = y - 22
    local items = {
        { "rg_health", function() return db().health end, function(v) db().health = v end },
    }
    for _, key in ipairs({ "mana", "rage", "energy", "other" }) do
        items[#items + 1] = { key,
            function() return db().power[key] end, function(v) db().power[key] = v end }
    end
    for i, item in ipairs(items) do
        local col = (i - 1) % 2
        local tip = L[item[1] .. "_tip"]
        if tip == item[1] .. "_tip" then tip = nil end
        add(ns.CreateCheck(parent, L[item[1]], y, item[2], set(item[3]),
            { x = col == 0 and 16 or 216, width = 160, tooltip = tip, grid = true }))
        if col == 1 or i == #items then y = y - 28 end
    end
    y = y - 8
    add(ns.CreateStepper(parent, L.rg_maxDelay, y,
        function() return db().maxDelay end, function(v) db().maxDelay = v end, 2, 15, 1, " s",
        { tooltip = L.rg_maxDelay_tip }))
    y = y - 28
    -- Stored in tenths so the stepper works with whole numbers.
    add(ns.CreateStepper(parent, L.rg_margin, y,
        function() return db().margin end, function(v) db().margin = v end, 0, 10, 1,
        function(v) return string.format("%.1f s", v / 10) end,
        { tooltip = L.rg_margin_tip }))
    return y - 28
end

local STATE_KEYS = { combat = "rg_st_combat", regen = "rg_st_regen", idle = "rg_st_idle" }

function mod.PrintStatus()
    local state, reason = Regen.State()
    ns.Print(string.format(L.rg_status, L[STATE_KEYS[state]], reason, L[lastMethod], L[PowerKey()]))
end

local function RhythmText(t)
    local rhythm = Rhythm(t)
    if rhythm <= 0 then return L.rg_unknown end
    return string.format("%.1fs", rhythm)
end

function Regen.PrintDebug()
    local now = GetTime()
    cacheState = nil
    Regen.State() -- updates the detection method
    ns.Print(string.format(L.rg_debug,
        now - track.health.last, math.max(0, track.health.untilTime - now),
        now - track.power.last, math.max(0, track.power.untilTime - now)))
    ns.Print(string.format(L.rg_method, L[lastMethod],
        RhythmText(track.health), track.health.learned,
        RhythmText(track.power), track.power.learned))
end

function mod.Command(cmd)
    if cmd == "debug" or cmd == "regen" then Regen.PrintDebug(); return true end
    return false
end
