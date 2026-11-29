-- UI Visibility: interface module
-- Chat, social button, quest tracker, Questie tracker, buffs, debuffs, bags,
-- micro menu, queue status, reputation bar, durability figure, zone
-- announcements and error messages, using the element engine. Parts some
-- game versions don't have are left out of the options.
--
-- Zone announcements and error messages show and fade by themselves; the
-- addon only sets how visible they can be (Hidden to never see them).
--
-- The chat counts as one element made of several frames: every chat window
-- and its tab, the tab dock and the chat buttons. Hovering any of them shows
-- all of them, and the chat is always shown while you type a message.

local ADDON_NAME, ns = ...

ns.AddLocale("en", {
    tab_interface = "Interface",
    if_title = "Interface",
    if_chat = "Chat", if_social = "Social button", if_quests = "Quest tracker",
    if_questie = "Questie tracker",
    if_buffs = "Buffs", if_debuffs = "Debuffs", if_bags = "Bags", if_micro = "Main menu",
    if_queue = "Queue status", if_rep = "Reputation bar", if_durability = "Durability figure",
    if_zonetext = "Zone announcements", if_errors = "Error messages",
    if_note = "The chat always shows while you type.",
})
ns.AddLocale("es", {
    tab_interface = "Interfaz",
    if_title = "Interfaz",
    if_chat = "Chat", if_social = "Botón social", if_quests = "Misiones",
    if_questie = "Rastreador de Questie",
    if_buffs = "Beneficios", if_debuffs = "Perjuicios", if_bags = "Bolsas", if_micro = "Menú principal",
    if_queue = "Estado de cola", if_rep = "Barra de reputación", if_durability = "Figura de durabilidad",
    if_zonetext = "Anuncios de zona", if_errors = "Mensajes de error",
    if_note = "El chat siempre se muestra mientras escribes.",
})

local function FindChat()
    local list = {}
    for i = 1, (NUM_CHAT_WINDOWS or 10) do
        ns.AddFrame(list, _G["ChatFrame" .. i])
        ns.AddFrame(list, _G["ChatFrame" .. i .. "Tab"])
        ns.AddFrame(list, _G["ChatFrame" .. i .. "ButtonFrame"])
    end
    ns.AddFrame(list, GeneralDockManager)
    ns.AddFrame(list, ChatFrameMenuButton)
    ns.AddFrame(list, ChatFrameChannelButton)
    ns.AddFrame(list, TextToSpeechButtonFrame)
    return list
end

-- Questie's quest tracker. Questie_BaseFrame holds the whole tracker; if a
-- Questie version doesn't have it, the quest list itself (TrackedQuests) is
-- used. Questie can create it after login, so it's looked up again on the
-- slow tick like every other element.
local function FindQuestie()
    local list = {}
    if Questie_BaseFrame then
        ns.AddFrame(list, Questie_BaseFrame)
    else
        ns.AddFrame(list, TrackedQuests)
    end
    return list
end

-- True while a chat input box is open.
local function IsTyping()
    local editBox = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
    return editBox ~= nil and editBox:IsShown()
end

ns.NewElementsModule({
    key = "interface", titleKey = "if_title", tabKey = "tab_interface",
    noteKey = "if_note",
    elements = {
        { key = "chat",    label = "if_chat",    find = FindChat, forceShow = IsTyping, multi = true },
        { key = "social",  label = "if_social",  frame = "QuickJoinToastButton" },
        { key = "quests",  label = "if_quests",  frame = "ObjectiveTrackerFrame" },
        { key = "questie", label = "if_questie", find = FindQuestie, requires = "Questie" },
        { key = "buffs",   label = "if_buffs",   frame = "BuffFrame" },
        { key = "debuffs", label = "if_debuffs", frame = "DebuffFrame" },
        { key = "bags",    label = "if_bags",    frame = "BagsBar" },
        { key = "micro",   label = "if_micro",   frame = "MicroMenuContainer" },
        { key = "queue",   label = "if_queue",   frames = { "QueueStatusButton", "MiniMapLFGFrame" }, optional = true },
        { key = "rep",     label = "if_rep",     frames = { "SecondaryStatusTrackingBarContainer", "ReputationWatchBar" }, optional = true },
        { key = "durability", label = "if_durability", frame = "DurabilityFrame", optional = true },
        { key = "zonetext", label = "if_zonetext", frames = { "ZoneTextFrame", "SubZoneTextFrame" }, optional = true, multi = true },
        { key = "errors",  label = "if_errors",  frame = "UIErrorsFrame", optional = true },
    },
    defaults = {
        enabled = true,
        modes = {
            chat = "shown", social = "shown", quests = "shown", questie = "shown", buffs = "shown",
            debuffs = "shown", bags = "shown", micro = "shown",
            queue = "shown", rep = "shown", durability = "shown", zonetext = "shown", errors = "shown",
        },
    },
})