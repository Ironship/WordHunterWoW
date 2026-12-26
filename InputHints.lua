local Addon = WordHunterWoW_Addon
local unpack = unpack or table.unpack
local PREFIX = "WORDHUNTERWOW_"
local actions = {
  READER = "Toggle quest reader", QUESTS = "Toggle quest library",
  WORDS = "Toggle word list", STATS = "Toggle statistics",
  PLAY = "Play / stop Spoken quest audio", PLAY_EN = "Play / stop English Spoken audio", COPY = "Copy quest text",
  READING = "Toggle reading mode", SETTINGS = "Open settings",
  PREVIOUS = "Previous word", NEXT = "Next word", SAVE = "Save word", CLOSE = "Close window",
}
Addon.ReaderPadKeys = {
  PLAY = "PADLSTICK",
  PLAY_EN = function()
    if WordHunterWoW_Voice and WordHunterWoW_Voice.Replay
        and Addon.GetQuestAudioEnabled and Addon.GetQuestAudioEnabled() then
      return nil
    end
    return "PADLTRIGGER"
  end,
  STATS = "PADRSTICK",
  WORDS = "PAD3",
  COPY = "PADBACK",
}
BINDING_HEADER_WORDHUNTERWOW = "WordHunterWoW"
for action, label in pairs(actions) do _G["BINDING_NAME_" .. PREFIX .. action] = label end
BINDING_HEADER_WORDHUNTERVOICE = "QuestWordHunter Voice"
BINDING_NAME_WORDHUNTERVOICE_PAUSE = "Pause / resume voice"
BINDING_NAME_WORDHUNTERVOICE_REPLAY = "Replay passage"
BINDING_NAME_WORDHUNTERVOICE_STOP = "Stop voice"

-- Forever has a Gamepad Mode of its own, apart from controller support being
-- on: the game's interface switches with it, and the hints here go with it.
-- A client without that mode answers yes and leaves it to the checks below.
local function gamePadInterface()
  local style = C_InputInterfaceStyle and C_InputInterfaceStyle.GetCurrentStyle
  local kinds = Enum and Enum.InputDeviceInterfaceType
  if type(style) ~= "function" or not (kinds and kinds.Gamepad) then return true end
  return style() == kinds.Gamepad
end

function Addon.GamePadHintsEnabled()
  if not (Addon.GetGamePadEnabled and Addon.GetGamePadEnabled()) then return false end
  if not gamePadInterface() then return false end
  if C_GamePad and C_GamePad.IsEnabled then return C_GamePad.IsEnabled() end
  if GetCVarBool then return GetCVarBool("GamePadEnable") end
  return false
end

local function padKey(key)
  if type(key) ~= "string" then return false end
  if IsBindingForGamePad then return IsBindingForGamePad(key) end
  return key:match("^PAD[%w]+$") ~= nil or key:match("%-PAD[%w]+$") ~= nil
end

function Addon.InputKeyText(key)
  if Addon.GamePadUI and padKey(key) then return Addon.GamePadUI.Key(key) end
  local text = GetBindingText and GetBindingText(key, 1)
  if type(text) == "string" and text ~= "" then return text end
  return _G["KEY_" .. key] or key
end

function Addon.SideTabShortcut(button, action, pad)
  local icon = button.Icon or (button.GetNormalTexture and button:GetNormalTexture()) or button
  -- Keep the label above the tab art and off the quest list's scrollbar.
  local hint = (button.wordHunterClickTarget or button):CreateFontString(nil, "OVERLAY", "GameFontNormal")
  hint:SetPoint("LEFT", icon, "RIGHT", 2, 0)
  hint:SetJustifyH("LEFT")
  hint:SetShadowColor(0, 0, 0, 1)
  hint:SetShadowOffset(1, -1)
  Addon.ButtonShortcut(button, action)
  Addon.WatchInputHints(button, function()
    local cursor = Addon.GamePadUI and Addon.GamePadUI.ConsolePortActive()
    hint:SetText(Addon.ShortcutHint(action, nil, not cursor and pad or nil))
  end)
end

local function chord(key)
  if IsShiftKeyDown and IsShiftKeyDown() then key = "SHIFT-" .. key end
  if IsControlKeyDown and IsControlKeyDown() then key = "CTRL-" .. key end
  if IsAltKeyDown and IsAltKeyDown() then key = "ALT-" .. key end
  return key
end

function Addon.ShortcutAction(key)
  local binding = GetBindingAction and GetBindingAction(chord(key), true)
  local action = type(binding) == "string" and binding:match("^WORDHUNTERWOW_(.+)$")
  return actions[action] and action or nil
end

local function click(button)
  local handler = button and button:GetScript("OnClick")
  if handler then handler(button) end
end

function Addon.RunShortcut(action)
  local editor = Addon.editor
  if action == "SAVE" then
    if editor and editor:IsShown() then click(editor.save) end
  elseif action == "PREVIOUS" or action == "NEXT" then
    if editor and editor:IsShown() and Addon.OpenNeighbourWord then
      Addon.OpenNeighbourWord(action == "PREVIOUS" and -1 or 1)
    end
  elseif action == "CLOSE" then Addon.CloseAll()
  elseif action == "READER" then Addon.ToggleReader()
  elseif action == "QUESTS" then Addon.toggleQuestBrowser()
  elseif action == "WORDS" then
    if Addon.listFrame and Addon.listFrame:IsShown() then Addon.listFrame:Hide()
    else Addon.toggleWordList() end
  elseif action == "STATS" then
    if Addon.statsFrame and Addon.statsFrame:IsShown() then Addon.statsFrame:Hide()
    else Addon.toggleStats() end
  elseif action == "READING" then Addon.ToggleReadingMode()
  elseif action == "SETTINGS" then Addon.OpenSettings()
  elseif action == "PLAY" or action == "PLAY_EN" or action == "COPY" then
    local panel = Addon.panel
    local key = action == "PLAY" and "questAudioButton"
      or action == "PLAY_EN" and "enAudioButton"
      or "copyQuestButton"
    local button = panel and panel[key]
    if panel and panel:IsShown() and button and button:IsShown() then click(button) end
  end
end

function Addon.HandleShortcutKey(key)
  if InCombatLockdown and InCombatLockdown() then return false end
  if GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus() then return false end
  local action = Addon.ShortcutAction(key)
  if not action then return false end
  Addon.RunShortcut(action)
  return true
end

-- Frame-local pad controls take priority over ordinary game bindings. Only an
-- explicit WordHunter binding replaces one of those controls.
local function addBindingValues(add, ...)
  for i = 1, select("#", ...) do
    add(select(i, ...))
  end
end

function Addon.ShortcutHint(action, keyboard, pad)
  local usingPad = Addon.GamePadHintsEnabled()
  if type(pad) == "function" then pad = pad() end
  local keys, seen = {}, {}
  local function add(key)
    if not key or seen[key] or padKey(key) ~= usingPad then return end
    seen[key] = true
    keys[#keys + 1] = Addon.InputKeyText(key)
  end
  local typing = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
  if action and GetBindingKey and (usingPad or not typing) then
    addBindingValues(add, GetBindingKey(PREFIX .. action))
  end
  if not usingPad and action == "SAVE" and Addon.editor and typing == Addon.editor.translation then
    add("ENTER")
  end
  local fallback = usingPad and pad or keyboard
  if usingPad and Addon.GamePadUI and Addon.GamePadUI.ConsolePortActive() then fallback = nil end
  if fallback then
    local bound = Addon.ShortcutAction(fallback)
    if not bound or bound == action then
      if usingPad or fallback == "ESCAPE" or (not (InCombatLockdown and InCombatLockdown())
          and not (GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus())) then add(fallback) end
    end
  end
  return table.concat(keys, " / ")
end

local watchers = setmetatable({}, { __mode = "k" })
local watcherHooked = setmetatable({}, { __mode = "k" })
local syncWatcherDriver
local activeRefreshGroups

local function hasAncestor(frame, ancestor)
  local cur = frame
  while cur do
    if cur == ancestor then return true end
    cur = type(cur.GetParent) == "function" and cur:GetParent() or nil
  end
  return false
end

local function isFrameVisible(frame, hidingFrame)
  if not frame then return false end
  if hidingFrame and hasAncestor(frame, hidingFrame) then return false end
  if type(frame.IsVisible) == "function" then
    return frame:IsVisible() and true or false
  end
  local cur = frame
  while cur do
    if type(cur.IsShown) == "function" and not cur:IsShown() then return false end
    cur = type(cur.GetParent) == "function" and cur:GetParent() or nil
  end
  return true
end

local function runFrameWatchers(frame)
  local list = watchers[frame]
  if not list then return end
  for i = 1, #list do list[i]() end
end

local function onWatcherShow(self)
  if syncWatcherDriver then syncWatcherDriver() end
  runFrameWatchers(self)
end

local function onWatcherHide(self)
  if syncWatcherDriver then syncWatcherDriver(self) end
end

function Addon.WatchInputHints(frame, refresh)
  local list = watchers[frame]
  if not list then
    list = {}
    watchers[frame] = list
  end
  list[#list + 1] = refresh
  if not watcherHooked[frame] then
    watcherHooked[frame] = true
    frame:HookScript("OnShow", onWatcherShow)
    frame:HookScript("OnHide", onWatcherHide)
  end
  refresh()
  if syncWatcherDriver then syncWatcherDriver() end
end

local function refreshWatchers(visibleOnly)
  local prevGroups = activeRefreshGroups
  local seenGroups = {}
  activeRefreshGroups = seenGroups
  for frame, list in pairs(watchers) do
    if not visibleOnly or isFrameVisible(frame) then
      for i = 1, #list do list[i]() end
    end
  end
  activeRefreshGroups = prevGroups
end

function Addon.RefreshInputHints()
  refreshWatchers(false)
end

function Addon.WindowInputHint(frame)
  local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  hint:SetTextColor(unpack(Addon.COLORS.muted))
  -- Clear of the native frame's bottom rim, which covers the lowest few pixels.
  hint:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 12, 8)
  hint:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -12, 8)
  hint:SetJustifyH("LEFT")
  hint:SetWordWrap(true)
  Addon.WatchInputHints(frame, function()
    hint:SetText(Addon.GamePadHintsEnabled() and Addon.GamePadUI and Addon.GamePadUI.Hint() or "")
  end)
  return hint
end

-- A button's caption and its shortcut line are one block, and the block is
-- centred in the button whatever the button's height turns out to be. That is
-- what lets a row of buttons share one height: the tallest sets it, and a button
-- with no shortcut -- Save, on a keyboard -- is simply a caption in the middle
-- of the same box rather than a short button beside tall ones.
--
-- Measuring and placing are separate because the height a group settles on is
-- only known once every member has been measured.
local function measureShortcut(button, scale, baseHeight)
  scale = scale or rawget(button, "shortcutScale") or 1
  baseHeight = baseHeight or rawget(button, "shortcutBaseHeight") or Addon.RoleButtonHeight()
  local hint = rawget(button, "shortcutHint")
  if not hint then return baseHeight, 0, "", scale end
  button.shortcutScale, button.shortcutBaseHeight = scale, baseHeight
  local keys = button.shortcutText()
  hint:SetText(keys)
  Addon.ApplyFontRole(hint, "label", scale)
  hint:ClearAllPoints()
  hint:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 4 * scale, 3 * scale)
  hint:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -4 * scale, 3 * scale)
  hint:SetHeight(0)
  local hintHeight = math.max(14, (hint:GetStringHeight() or Addon.RoleSize("label", scale)) + 2 * scale)
  hint:SetHeight(hintHeight)
  local height = math.max(baseHeight, keys ~= "" and (Addon.RoleSize("body", scale) + hintHeight + 12 * scale) or 0)
  return height, hintHeight, keys, scale
end

local function placeShortcut(button, height, hintHeight, keys, scale)
  button:SetHeight(height)
  local hint = rawget(button, "shortcutHint")
  if not hint then return end
  local label = button:GetFontString()
  local lit = keys ~= ""
  -- Room above and below the block. At the button's own natural height this is
  -- the 6 pixels the height formula leaves; in a taller row it is more.
  local rest = lit and (height - Addon.RoleSize("body", scale) - hintHeight) / 2 or 3 * scale
  hint:ClearAllPoints()
  hint:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 4 * scale, rest)
  hint:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -4 * scale, rest)
  if label then
    label:ClearAllPoints()
    label:SetPoint("CENTER", button, "CENTER", 0, lit and hintHeight / 2 or 0)
  end
end

-- `rowHeight` is the height the row the button is in has settled on; the
-- button is made at least that tall. A button that belongs to a group (see
-- GroupButtonShortcuts) works the row height out for itself.
local groupHintHeights, groupKeys, groupScales = {}, {}, {}

function Addon.LayoutButtonShortcut(button, scale, baseHeight, rowHeight)
  local group = rawget(button, "shortcutGroup")
  if group and rowHeight == nil then
    if activeRefreshGroups and scale == nil and baseHeight == nil then
      if activeRefreshGroups[group] then return rawget(group, "lastHeight") or 0 end
      activeRefreshGroups[group] = true
    end
    local tallest = 0
    for index, member in ipairs(group) do
      local height, hintHeight, keys, memberScale = measureShortcut(member, scale, baseHeight)
      groupHintHeights[index] = hintHeight
      groupKeys[index] = keys
      groupScales[index] = memberScale
      if height > tallest then tallest = height end
    end
    for index, member in ipairs(group) do
      placeShortcut(member, tallest, groupHintHeights[index], groupKeys[index], groupScales[index])
      groupHintHeights[index], groupKeys[index], groupScales[index] = nil, nil, nil
    end
    group.lastHeight = tallest
    return tallest
  end
  local height, hintHeight, keys, usedScale = measureShortcut(button, scale, baseHeight)
  if not rawget(button, "shortcutHint") then return height end
  height = math.max(height, rowHeight or 0)
  placeShortcut(button, height, hintHeight, keys, usedScale)
  return height
end

-- Buttons that sit in one row and so have to be one height. Each one still
-- re-lays the whole row when its own hint changes, which is cheap and keeps the
-- row from ever being taller than the hints it actually shows.
function Addon.GroupButtonShortcuts(buttons)
  for _, button in ipairs(buttons) do button.shortcutGroup = buttons end
  Addon.LayoutButtonShortcut(buttons[1])
end

function Addon.ButtonShortcut(button, action, keyboard, pad, inline)
  local hint
  if inline then
    hint = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    hint:SetWordWrap(false)
    hint:SetMaxLines(1)
    button.shortcutHint = hint
    local enabled = not button.IsEnabled or button:IsEnabled()
    if enabled then hint:SetTextColor(0.80, 0.75, 0.64) else hint:SetTextColor(0.50, 0.50, 0.50) end
    if hint.SetAlpha then hint:SetAlpha(enabled and 1 or 0.55) end
  end
  local function text() return Addon.ShortcutHint(action, keyboard, pad) end
  button.shortcutText = text
  if hint then
    Addon.WatchInputHints(button, function()
      Addon.LayoutButtonShortcut(button)
    end)
  end
  button:HookScript("OnEnter", function(self)
    if not GameTooltip then return end
    if GameTooltip:GetOwner() ~= self then
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:SetText(actions[action] or "Controls")
    end
    local keys = text()
    GameTooltip:AddLine(keys ~= "" and keys or (NOT_BOUND or "Not bound"), 1, .82, 0, true)
    GameTooltip:Show()
  end)
  button:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
end

local PAD_MOVE_KEYS = { "PADDLEFT", "PADDRIGHT", "PADDUP", "PADDDOWN" }

function Addon.PanelShortcutText()
  local parts = {}
  local function add(label, action, keyboard, pad)
    local keys = Addon.ShortcutHint(action, keyboard, pad)
    if keys ~= "" then parts[#parts + 1] = keys .. ": " .. label end
  end
  if Addon.GamePadUI and Addon.GamePadUI.ConsolePortActive() then
    parts[#parts + 1] = Addon.GamePadUI.Hint()
  elseif Addon.GamePadHintsEnabled() then
    local movement = {}
    for _, key in ipairs(PAD_MOVE_KEYS) do
      local text = Addon.ShortcutHint(nil, nil, key)
      if text ~= "" then movement[#movement + 1] = text end
    end
    if #movement > 0 then parts[#parts + 1] = table.concat(movement, "/") .. ": move" end
    add("open word", nil, nil, "PAD1")
    add("scroll up", nil, nil, "PADLSHOULDER")
    add("scroll down", nil, nil, "PADRSHOULDER")
    if WordHunterWoW_VoiceTogglePause then
      add("pause / resume voice", nil, nil, "PADRTRIGGER")
      add("replay voice", nil, nil, "PADLTRIGGER")
    end
  end
  add("close", "CLOSE", "ESCAPE", "PAD2")
  add("words", "WORDS", nil, "PAD3")
  add("stats", "STATS")
  add("reading mode", "READING", nil, "PAD4")
  return table.concat(parts, "  ·  ")
end

function Addon.ControllerHelpText()
  if not Addon.GamePadHintsEnabled() then
    return "Controller hints show while the switch above is on and the game's controller support "
      .. "(Gamepad Mode) is on in Options > Controls."
  end
  local key = function(button) return Addon.ShortcutHint(nil, nil, button) end
  return "Needs the game's own controller support (Options > Controls).\n"
    .. "Reader — " .. Addon.PanelShortcutText() .. "\n"
    .. "Editor — " .. key("PADDLEFT") .. "/" .. key("PADDRIGHT") .. ": status or rating; "
    .. Addon.ShortcutHint("SAVE", nil, "PAD1") .. ": save; "
    .. Addon.ShortcutHint("CLOSE", nil, "PAD2") .. ": close; "
    .. Addon.ShortcutHint("PREVIOUS", nil, "PADLSHOULDER") .. "/"
    .. Addon.ShortcutHint("NEXT", nil, "PADRSHOULDER") .. ": previous/next word.\n"
    .. "Recall — " .. key("PAD1") .. ": rate; " .. key("PAD2") .. ": later."
end

function Addon.PanelInputHintHeight(panel)
  if not panel then return 0 end
  local hint = rawget(panel, "inputHint")
  if not hint then return 0 end
  local text = Addon.PanelShortcutText()
  hint:SetText(text)
  hint:SetWidth(math.max(1, panel:GetWidth() - 36))
  hint:SetHeight(0)
  local height = text ~= "" and math.ceil(hint:GetStringHeight()) + 6 or 0
  hint:SetHeight(height)
  return height
end

local events = CreateFrame("Frame")
Addon.inputHintsEvents = events
for _, event in ipairs({ "PLAYER_LOGIN", "UPDATE_BINDINGS", "CVAR_UPDATE",
    "GAME_PAD_ACTIVE_CHANGED", "GAME_PAD_CONFIGS_CHANGED", "GAME_PAD_CONNECTED",
    "GAME_PAD_DISCONNECTED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" }) do
  -- Older clients do not know the controller events.
  pcall(events.RegisterEvent, events, event)
end

local activeDriver = false
local pollWait, pollLast = 0, nil

local function hasVisibleWatcher(hidingFrame)
  for frame in pairs(watchers) do
    if isFrameVisible(frame, hidingFrame) then return true end
  end
  return false
end

local function onInputStyleUpdate(_, elapsed)
  pollWait = pollWait + (elapsed or 0)
  if pollWait < 0.5 then return end
  pollWait = 0
  local now = Addon.GamePadHintsEnabled()
  if pollLast ~= nil and now ~= pollLast then refreshWatchers(true) end
  pollLast = now
end

-- Only watch high-frequency modifier changes and poll Gamepad Mode while at
-- least one watched WordHunter frame is actually visible on screen. Hidden
-- frames refresh themselves via their OnShow hook the moment they open.
syncWatcherDriver = function(hidingFrame)
  local want = hasVisibleWatcher(hidingFrame)
  if want == activeDriver then return end
  activeDriver = want
  local canPoll = C_InputInterfaceStyle and type(C_InputInterfaceStyle.GetCurrentStyle) == "function"
  if want then
    pcall(events.RegisterEvent, events, "MODIFIER_STATE_CHANGED")
    if canPoll then
      pollWait = 0
      pollLast = Addon.GamePadHintsEnabled()
      events:SetScript("OnUpdate", onInputStyleUpdate)
    end
  else
    pcall(events.UnregisterEvent, events, "MODIFIER_STATE_CHANGED")
    events:SetScript("OnUpdate", nil)
    pollWait, pollLast = 0, nil
  end
end

events:SetScript("OnEvent", function(_, event, name)
  if event == "CVAR_UPDATE" and type(name) == "string" and not name:lower():match("^gamepad") then return end
  if not activeDriver and not hasVisibleWatcher() then return end
  refreshWatchers(true)
end)

-- The icon set the game draws its prompts from changes under an open window --
-- another pad, a switch to the mouse and back -- and the hints are drawn from it.
local iconSets = rawget(_G, "InputDeviceIconSetManager")
if type(iconSets) == "table" and type(iconSets.RegisterActiveInputDeviceIconSetUpdatedCallback) == "function" then
  pcall(iconSets.RegisterActiveInputDeviceIconSetUpdatedCallback, iconSets,
    function()
      if activeDriver or hasVisibleWatcher() then refreshWatchers(true) end
    end, Addon)
end

syncWatcherDriver()
