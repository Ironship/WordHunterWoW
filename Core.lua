local Addon = WordHunterWoW_Addon or {}
WordHunterWoW_Addon = Addon

Addon.COLORS = {
  text = { 0.93, 0.94, 0.96 },
  muted = { 0.76, 0.80, 0.86 },
  new = { 0.35, 0.68, 1.00 },
  learning = { 1.00, 0.66, 0.18 },
  known = { 0.30, 0.88, 0.48 },
  -- The dullest of the four, and deliberately so, but it landed on exactly
  -- 4.50:1 once the status colours became a text colour the player can pick.
  -- Sitting on the floor means the next palette tweak breaks it.
  ignored = { 0.62, 0.66, 0.73 },
  neutral = { 0.45, 0.55, 0.70 },
  -- A missing translation is a note, not a red vocabulary highlight.
  caveat = { 0.76, 0.80, 0.86 },
  enHighlight = { 0.80, 0.91, 1.00 },
  enWordHighlight = { 1.00, 0.66, 0.61 },
  enHighlightBackground = { 0.18, 0.27, 0.36, 0.55 },
}

-- The same meanings again, for the one surface here whose text is dark on
-- light: the native reader, which is painted with the game's own quest
-- parchment. The palette above is light on dark and measures 1.06:1 on that
-- parchment -- the status figures in the progress line were not faint, they
-- were invisible, and the screenshot of that is what wrote this table.
--
-- Where the numbers come from. The parchment is Blizzard's
-- QuestDetailsBackgrounds atlas at tint 1, which cannot be sampled outside the
-- client, so it was measured off a screenshot of the Reader at 100%: #ca9761
-- in the shadowed part of the texture, #e8b976 in the middle of it, #f7c986
-- where it is brightest. Every row below clears the 4.5:1 floor the rest of
-- the suite uses against the darkest of those three, so it clears it
-- everywhere the texture is lighter -- and the darkest one is where the
-- English sentence's own wash sits, which is the tightest case in the addon.
--
-- The hues are the dark palette's, kept and taken darker, so "blue is New" and
-- "green is Known" still read across the two. Darkening costs the luminance
-- difference between the four, which is the honest trade: on a light surface
-- the hue carries the identity. tests/readability.test.lua holds every row
-- here at the same floor, on the same measured parchment.
Addon.COLORS_ON_LIGHT = {
  -- The body ink, and what every other line of reader text is drawn in. This
  -- exact triple is ReaderInk's answer below; it is written here once so the
  -- status colours can be held to "no lighter than the body text", which is
  -- the one calibration this surface has that is not invented.
  text = { 0.25, 0.16, 0.08 },
  muted = { 0.25, 0.20, 0.14 },
  new = { 0.10, 0.20, 0.38 },
  learning = { 0.38, 0.12, 0.01 },
  known = { 0.06, 0.24, 0.09 },
  ignored = { 0.22, 0.21, 0.20 },
  neutral = { 0.17, 0.21, 0.28 },
  caveat = { 0.25, 0.20, 0.13 },
  -- The English sentence is the same ink as the German body, and the word
  -- that lights up is a deeper rust of it. These two are the only colours in
  -- this table drawn over the sentence wash rather than on the bare
  -- parchment, so they are held to the floor there and not here.
  enHighlight = { 0.25, 0.16, 0.08 },
  enWordHighlight = { 0.36, 0.08, 0.02 },
  enHighlightBackground = { 0.55, 0.36, 0.10, 0.16 },
}

-- Which palette a surface draws with. `light` is what Addon.UsesLightSurface
-- answers; anything else is the dark themes.
function Addon.PaletteFor(light)
  return light and Addon.COLORS_ON_LIGHT or Addon.COLORS
end

Addon.STATUS_LABELS = {
  new = "New",
  learning = "Learning",
  known = "Known",
  ignored = "Ignored",
}

Addon.SUPPORTED_LOCALES = {
  enUS = "English (US)",
  enGB = "English (GB)",
  deDE = "German",
  frFR = "French",
  esES = "Spanish (EU)",
  esMX = "Spanish (MX)",
  itIT = "Italian",
  ptBR = "Portuguese (BR)",
}
Addon.SUPPORTED_LOCALE_LIST = { "enUS", "enGB", "deDE", "frFR", "esES", "esMX", "itIT", "ptBR" }
Addon.WH_LANGUAGE_MAP = {
  enUS = "en",
  enGB = "en",
  deDE = "de",
  frFR = "fr",
  esES = "es",
  esMX = "es",
  itIT = "it",
  ptBR = "pt",
}

Addon.LABELS = {
  meaning = "Meaning / translation",
  note = "Note",
  -- Beside the word in the editor when it is one half of a split verb: the
  -- verb, its particle, the word they make together, and that word's meaning.
  splitVerb = "%s … %s = %s: %s",
  splitVerbBare = "%s … %s = %s",
  copyWord = "Copy word",
  copyQuest = "Copy quest",
  copyHint = "Press Ctrl+C to copy",
  save = "Save",
  cancel = "Cancel",
  prevWord = "< Previous",
  nextWord = "Next >",
  status = "Status",
  empty = "Open a quest to mark words.",
  german = "For %s quest text, set the WoW text language to %s.",
  -- The per-quest progress line. Assembled from parts so the three figures
  -- can each carry the colour its words are drawn in.
  progressWords = "%d words",
  progressKnown = "%d%% known",
  progressLearning = "%d%% learning",
  progressNew = "%d%% new",
  progressNothing = "no words to score",
  readyForKnown = "Ready for Known",
  -- Reading mode. The label says what it does rather than naming it, because
  -- "reading mode" alone reads as a synonym for the addon itself.
  readingLabel = "Reading mode — a large centred panel with the game dimmed behind it",
  readingOn = "reading mode on  (/whw read to leave)",
  readingOff = "reading mode off",
  listTitle = "WORD LIST",
  questsTitle = "QUESTS",
  questsWordsHint = "Pick a quest to see its words.",
  questsWordsInQuest = "Words in this quest",
  questsNoText = "No quest text yet — open the quest in the log.",
  questsEnNote = "(English text from the quest database.)",
  questsLogTip = "Open the quest browser.",
  search = "Search",
  all = "All",
  hideIgnored = "Hide Ignored",
  wordsButton = "Words",
  statsButton = "Stats",
  statsTitle = "STATISTICS",
  statsSummary = "%d words",
  added7 = "Added (7 days)",
  added30 = "Added (30 days)",
  mostEncountered = "Most encountered",
  settingsTitle = "WordHunterWoW Settings",
  backgroundLabel = "Background style",
  wordMarkingLabel = "Marking for words you have met",
  opacityLabel = "Frame opacity",
  -- Two headings rather than one run of sliders, and each says what its numbers
  -- measure. Addon.SIZE_GROUPS carries the reasoning.
  textGroupLabel = "Text size",
  textGroupNote = "Shown as the size the letters end up. The window keeps whatever size you dragged it to — only the text in it grows.",
  windowGroupLabel = "Window size",
  windowGroupNote = "Shown as a percentage of the whole window — border, buttons and text together. Not the same measurement as a text size above, and the two are not meant to match.",
  textScaleLabel = "Quest panel text",
  enPanelScaleLabel = "English text",
  enPanelScaleNote = "Sizes the English wherever it is shown: the column inside the quest panel, and the separate English window when that column is switched off.",
  editorScaleLabel = "Word editor window",
  listScaleLabel = "Word list window",
  statsScaleLabel = "Statistics window",
  languageLabel = "Target (learned and in game) language",
  resetDictionary = "Reset to dictionary",
  resetAllText = "Reset meanings and notes",
  resetAllTextDone = "%d words changed: %d meanings and %d notes reset. Statuses unchanged.",
  resetAllTextBody = "This resets every saved meaning and note for the current target language to its built-in dictionary version. Words without a dictionary entry will have their saved meaning and note cleared.\n\nWord statuses (New, Learning, Known and Ignored) and encounter history are kept. The last reset can be undone in Settings > Data (or /whw undo).",
  resetAllStatuses = "Reset word statuses",
  resetAllTextImpact = "Right now: %d words would change; %d of them are your own words (no dictionary entry) and would lose the meaning and note you wrote.",
  resetAllStatusesImpact = "Right now: %d word statuses would change.",
  resetAllStatusesDone = "%d word statuses reset.",
  resetAllStatusesBody = "This resets every saved word status for the current target language to its built-in dictionary status, or New when the word is not in the dictionary.\n\nMeanings, notes and encounter history are kept. The last reset can be undone in Settings > Data (or /whw undo).",
  resetDictionaryUnavailable = "The dictionary for this language is not available. Nothing was reset.",
  lockMeaningEditing = "Lock editing of meanings and notes",
  confirmAction = "Reset",
  confirmCancel = "Cancel",
  -- Shown before the reset happens. Someone checking whether they still have
  -- their own edit needs to see what the dictionary would put back, not find
  -- out afterwards.
  resetConfirmBody = "This replaces what you have written with the dictionary's own version.\n\n"
    .. "|cff8ab4f8Meaning|r\n%s\n\n|cff8ab4f8Note|r\n%s",
  resetNothing = "|cff888888(empty)|r",
  harvestExport = "Export collected text",
  -- Stands in for copyHint in the export box, and says the one thing copyHint
  -- cannot: where the block is supposed to go. Everywhere else the copy box is
  -- opened -- a word, a quest -- the player already knows what they wanted it
  -- for. Here they pressed a button labelled "export" and got a wall of text,
  -- and nothing else in the addon or its description names a destination.
  harvestExportHint = "Ctrl+C copies the block — paste it in a CurseForge comment or a Discord message.",
  harvestExportEmpty = "Nothing has been collected yet.\n\n"
    .. "Switch on the box above and read a few quests, then come back.",
  integratedLabel = "Integrated quest window",
  harvestLabel = "Collect quest and NPC text for the dictionary project",
  gamepadLabel = "Controller — the pad drives the panel while it is open",
  gamepadNote = "Needs the game's own controller support (Options > Controls). "
    .. "The reader and word editor show the current controls using the client's controller labels. "
    .. "The sticks are never taken.",
  harvestNote = "Off by default. Records objectives, progress and hand-in text plus NPC dialogue you actually see — the passages Blizzard's quest API does not publish. Stored locally; %d passages and %d words no dictionary covers. Turning it off keeps what was collected until you export or /whw harvest clear.",
  -- The recall check. Off by default like the harvest box: it changes what a
  -- click does, and nobody who has not read about it should find their
  -- meanings hidden behind a question.
  recallLabel = "Ask for a 1–5 rating when a word in Learning for over a day is opened",
  -- Both counts are filled in, because both are settable now. The sentence
  -- used to spell "five" out in words, which stopped being true the moment the
  -- slider below it moved -- and a note that contradicts the control directly
  -- above it is worse than no note.
  difficultNote = "%d difficult words so far — %d or more ratings with an average below 3.",
  difficultMinLabel = "Call a word difficult after",
  -- The unit is in the caption rather than beside the number, so the figure
  -- the slider shows reads as a sentence: "after 20 ratings".
  difficultMinValue = "%d ratings",
  readyAfterLabel = "Offer Ready for Known after",
  -- The fourteen days is named because it is the half a reader cannot see. Set
  -- this to two and the label still will not appear on a word met yesterday,
  -- and nothing on screen would say why.
  readyAfterValue = "%d quests (and 14 days learning)",
  difficultExport = "Export difficult words",
  -- Like harvestExportHint: says where the block goes and what the columns
  -- are, because a wall of tab-separated text explains neither.
  difficultExportHint = "Ctrl+C copies the list — one word per line, tab-separated: word, meaning, note, example sentences, average, ratings. Paste it into a flashcard app.",
  difficultExportEmpty = "No difficult words yet.\n\n"
    .. "A word counts as difficult after %d or more ratings with an average below 3. Switch on the rating box above and keep reading quests.",
  difficultWords = "Difficult words",
  recallPrompt = "Before you read it — how well did you know this word?",
  recallScale = "1 = no idea  •  5 = knew it at once  •  or press 1–5",
  recallLater = "Not now",
  recallSoFar = "Rated %d times so far, average %.1f",
  recallHistory = "Recall %.1f (%d)",
  englishHeader = "English",
  enOfferOnly = "[Blizzard publishes no English text for this part of a quest. Showing the quest's opening text instead.]",
  -- Classic quest records carry a title and an objective and no opening text at
  -- all. Without this the objective sits alone under a paragraph of German and
  -- reads as a translation that was cut short.
  enNoOffer = "[No English opening text exists for this quest. Showing its objective.]",
}

Addon.BACKGROUNDS = {
  native = {
    name = "Native (Blizzard)",
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    edgeSize = 32, tile = true, tileSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
    bgColor = { 1, 1, 1, 1 }, readingColor = { .10, .08, .06 },
  },
  tooltip = {
    name = "Tooltip (Classic Dark)",
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 16,
    tile = true,
    tileSize = 16,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
    bgColor = { 0.04, 0.06, 0.10, 0.94 },
    readingColor = { 0.04, 0.06, 0.10 },
  },
  dialog = {
    name = "Dialog (Parchment)",
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    edgeSize = 32,
    tile = true,
    tileSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 },
    bgColor = { 1, 1, 1, 1 },
    readingColor = { 0.10, 0.08, 0.06 },
  },
  solid = {
    name = "Solid Dark",
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12,
    tile = false,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
    bgColor = { 0.06, 0.07, 0.09, 0.96 },
    readingColor = { 0.06, 0.07, 0.09 },
  },
  midnight = {
    name = "Midnight (Modern)",
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = "Interface\\Buttons\\WHITE8X8",
    edgeSize = 1,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
    bgColor = { 0.08, 0.09, 0.13, 0.97 },
    readingColor = { 0.08, 0.09, 0.13 },
    borderColor = { 0.22, 0.24, 0.34, 0.95 },
  },
}

Addon.BACKGROUND_ORDER = { "native", "tooltip", "dialog", "solid", "midnight" }

-- What the panel wears before the player has chosen anything: the parchment the
-- game's own quest dialog is drawn on.
--
-- One answer for both games now, where there used to be two. The split existed
-- because Classic's whole interface is the old tooltip frame and the midnight
-- style looked bolted on beside it -- a real problem, answered by matching the
-- tooltip on one game and not on the other. Parchment answers it on both:
-- UI-DialogBox-Background is the frame a quest giver's text appears on in every
-- version of the game, so a panel of German quest text in the same skin reads
-- as part of the quest on Classic and on Retail alike.
--
-- It is also the only style here whose text is dark on light. That is not a
-- side effect to live with, it is most of the point for an addon somebody reads
-- paragraphs in, and the style already carries its own readingColor so nothing
-- else has to know.
--
-- This is one function because it is needed in three places -- here, where the
-- database seeds its defaults, and in the version 10 migration -- and they must
-- not drift apart. They did once: the read side learned about Classic while the
-- write side kept stamping "midnight" on first run, which made that branch
-- unreachable.
--
-- A stored choice still wins everywhere. Changing this moves what a fresh
-- install opens on; it does not reach a profile that already has a style in it,
-- deliberate or stamped.
function Addon.DefaultBackgroundStyle()
  return "dialog"
end

function Addon.GetBackgroundStyle()
  local key = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.background
  if key and Addon.BACKGROUNDS[key] then return key end
  return Addon.DefaultBackgroundStyle()
end

function Addon.GetOpacity()
  local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.opacity
  if type(v) == "number" and v >= 0 and v <= 1.0 then return v end
  return 1.0
end

-- Text size, as a multiple of the game's own font.
--
-- The addon draws its own text rather than using Blizzard font objects
-- directly, so the game's UI scale never reaches it and there was nothing the
-- player could do about text that was simply too small.
--
-- One number per surface rather than one for all of them, because the surfaces
-- cannot take the same treatment. The quest panel lays its words out itself and
-- can grow its rows to match. The editor and the word list are built on frames
-- with fixed heights, so their text has less room before it collides. And the
-- English panel is a separate addon with its own window. One slider would have
-- to be set for the tightest of them.
--
-- Bounded at both ends: below the floor the words stop being clickable targets,
-- and above the ceiling a long quest no longer fits a window that can be
-- dragged onto the screen.
local TEXT_SCALE_MIN, TEXT_SCALE_MAX = 0.8, 2.0
Addon.TEXT_SCALE_MIN, Addon.TEXT_SCALE_MAX = TEXT_SCALE_MIN, TEXT_SCALE_MAX

local function scaleGetter(key)
  return function()
    local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings[key]
    if type(v) == "number" and v >= TEXT_SCALE_MIN and v <= TEXT_SCALE_MAX then return v end
    return 1.0
  end
end

-- The settings window, when it is open, redrawn after a setting changes from
-- anywhere -- a slash command as much as its own controls -- so its controls
-- and its preview never show a value that is no longer true. A closed window
-- catches up when it is shown.
function Addon.RefreshSettingsWindow()
  local window = Addon.settingsPanel
  if window and window.IsShown and window:IsShown() and window.refresh then window.refresh() end
end

local function scaleSetter(key, after)
  return function(value)
    value = tonumber(value) or 1.0
    if value < TEXT_SCALE_MIN then value = TEXT_SCALE_MIN end
    if value > TEXT_SCALE_MAX then value = TEXT_SCALE_MAX end
    if WordHunterWoWDB and WordHunterWoWDB.settings then
      WordHunterWoWDB.settings[key] = value
    end
    if after then after() end
    Addon.RefreshSettingsWindow()
    return value
  end
end

Addon.TEXT_SCALE_KEYS = {
  "textScale", "enPanelTextScale", "editorScale", "listScale", "statsScale",
}

-- The four jobs a piece of text does in this addon, and the one size each of
-- them is. They exist because the surfaces did not agree with each other: the
-- same kind of word was 12 in the quest panel, 10 in a word list row and the
-- player's own chat-window size in the editor's boxes. That gap is there at
-- 100%, so no slider could ever close it -- a multiplier lands on whatever
-- base it is given, and the bases disagreed.
--
-- Sizes, not font objects. A Blizzard font object carries colour as well as
-- size -- the Normal family is gold, Highlight is white, DisableSmall is grey
-- -- so re-basing strings onto one shared object would silently recolour a
-- dozen headings and labels, and nothing in the suite checks those colours.
-- SetFont on top of the object a string already has moves the size and leaves
-- the colour where it was, which is the move chromeFont has always made in the
-- quest panel.
--
-- heading and label keep the sizes the surfaces already agreed on, so nothing
-- on those two roles moves for anybody who has already chosen a size. Only
-- body had three values, and it is the only one that moves. meta shares
-- label's size and is named apart because what separates the two is colour.
--
-- Read off the client, never written down: each role names the Blizzard font
-- object it has always been drawn from, and takes that object's size. A player
-- who has turned the game's own font up keeps that, because the settings have
-- always been a multiple of what the client draws with rather than a
-- replacement for it. If a client has no such object, the role falls back to a
-- ratio of the quest panel's own body font -- one anchor for the whole set --
-- and only then to the number below. What the roles change is that there are
-- four anchors where there were nine.
Addon.TEXT_ROLE_RATIO = {
  heading = 4 / 3,  -- 16 against a stock body of 12: the window's own name
  body    = 1,      -- 12: text that is read rather than glanced at
  label   = 5 / 6,  -- 10: the caption above a field
  meta    = 5 / 6,  -- 10: the muted line beside it
}

Addon.FONT_ROLES = {
  heading = { object = "GameFontNormalLarge", size = 16 },
  body    = { object = "GameFontHighlight",   size = 12 },
  label   = { object = "GameFontNormalSmall", size = 10 },
  meta    = { object = "GameFontNormalSmall", size = 10 },
}

local function fontObjectSize(name)
  local object = _G[name]
  if type(object) == "table" and object.GetFont then
    local _, size = object:GetFont()
    if type(size) == "number" and size > 0 then return size end
  end
end

function Addon.RoleSize(role, scale)
  local spec = Addon.FONT_ROLES[role]
  if not spec then return end
  local size = fontObjectSize(spec.object)
  if not size then
    local anchor = fontObjectSize("GameFontHighlight")
    size = anchor and anchor * (Addon.TEXT_ROLE_RATIO[role] or 1) or spec.size
  end
  return size * (tonumber(scale) or 1)
end

-- `scale` is the surface's own multiplier where the frame does not already
-- carry one -- the quest panel, which sizes its letters rather than its window.
-- A window that is SetScale'd whole passes nothing, because the frame does the
-- multiplying for everything inside it.
function Addon.ApplyFontRole(fs, role, scale)
  local size = Addon.RoleSize(role, scale)
  if not size or not fs or not fs.GetFont or not fs.SetFont then return end
  local path, _, flags = fs:GetFont()
  if not path then return end
  fs:SetFont(path, size, flags)
  return size
end

-- One height for every button this addon draws. The complaint named button
-- sizes before it named letters, and it was right to: the editor's status
-- buttons stood 26 high, the word list's filters 22, save and cancel 30 and
-- the reset 24 -- four heights for two widgets, every one of them wrong at
-- 100% and none of them reachable by any slider. Widths are left alone: a
-- button is as wide as the word on it.
--
-- Off the body role rather than typed, for the same reason the roles are: 26
-- is what the quest panel's chrome has always used against a stock 12, so a
-- client drawing bigger gets buttons to match its letters.
--
-- Not applied to the button this addon hangs in Blizzard's own quest log. That
-- one is a guest in someone else's window and should match its host, not us.
function Addon.RoleButtonHeight(scale)
  return math.floor(Addon.RoleSize("body", scale) * 13 / 6 + 0.5)  -- 26 at 12
end

-- Every window this addon owns that is scaled whole, and the key that sizes it.
-- Which slider a key gets is SIZE_GROUPS below; this is only what to reach for
-- once one has moved.
Addon.SCALED_WINDOWS = {
  { key = "enPanelTextScale", frame = function() return Addon.enPanel end },
  { key = "editorScale",      frame = function() return Addon.editor end },
  { key = "listScale",        frame = function() return Addon.listFrame end },
  -- The quest browser rides the word-list size: it is the same kind of
  -- window (two list panes, same roles), and a second slider for it would
  -- be a new setting answering a layout question.
  { key = "listScale",        frame = function() return Addon.questsFrame end },
  { key = "statsScale",       frame = function() return Addon.statsFrame end },
}

-- The two families of size setting, and the only place that knows which key is
-- in which. The settings panel draws every size slider from this.
--
-- It is split because the word editor came up visibly bigger than the quest
-- panel with both sliders reading the same number. Both halves of that are
-- real, and neither is a fault in the scaling:
--
--   * The window. A font size leaves the frame the size the player dragged it
--     to; SetScale multiplies the frame as well. So the editor grew and the
--     panel did not, and that is deliberate -- the panel is sized to sit beside
--     the game's own quest window, and the point of it is how much text fits.
--
--   * The letters. The surfaces draw from different Blizzard font objects: the
--     quest words are GameFontHighlight at 12, the editor's boxes are the chat
--     font and the word above them is 16, the list rows are 10. That gap is
--     already there at 100% and survives any change of mechanism, so making
--     every window scale the same way would not have closed it.
--
-- What was actually wrong was this panel: five sliders in one column, every one
-- of them reading 80-200%, invite a comparison no arrangement of the code can
-- honour. So they are two groups under headings that say what each one grows,
-- and the text sizes are given as the point size the letters end up at.
-- Different units is the part that stops the comparison; a heading alone still
-- leaves two numbers side by side for the eye to match up.
--
-- The stored values are untouched -- the same keys, still 0.8 to 2.0 -- so
-- nobody who has already chosen a size finds their windows have moved.
Addon.SIZE_GROUPS = {
  {
    heading = "textGroupLabel", note = "textGroupNote", unit = "points",
    entries = {
      { key = "textScale",        label = "textScaleLabel" },
      -- The one setting with two faces, so it is the one that gets a note. With
      -- the integrated layout on, which is the default, it sizes the English
      -- column inside the quest panel and no window moves; with it off, the
      -- separate English window is scaled whole.
      { key = "enPanelTextScale", label = "enPanelScaleLabel", note = "enPanelScaleNote" },
    },
  },
  {
    heading = "windowGroupLabel", note = "windowGroupNote", unit = "percent",
    entries = {
      { key = "editorScale", label = "editorScaleLabel" },
      { key = "listScale",   label = "listScaleLabel" },
      { key = "statsScale",  label = "statsScaleLabel" },
    },
  },
}

-- What a font at this multiple ends up as, taken from the font object the quest
-- panel actually draws its words with -- so the figure under the slider is the
-- number the panel passes to SetFont, and a player who has changed the game's
-- font size sees their own scale rather than a stock one.
function Addon.TextScalePoints(scale)
  -- The body role is anchored to that same font object, so this is the figure
  -- the panel passes to SetFont -- and now also the figure the editor boxes and
  -- the word list rows end up at, which is the point of the roles.
  return math.floor((Addon.RoleSize("body", scale) or 12) + 0.5)
end

-- The figure under a size slider, in the unit its group is measured in. Here
-- rather than in the settings panel so a test can check the two families really
-- do read differently without building the panel.
--
-- floor, not %d: rounding is the point, and %d truncating a float is a Lua 5.1
-- courtesy the game happens to extend and 5.4 refuses outright, which kept the
-- settings file out of the tests entirely.
function Addon.FormatSizeValue(unit, scale)
  if unit == "points" then
    return string.format("%dpt", Addon.TextScalePoints(scale))
  end
  return string.format("%d%%", math.floor((tonumber(scale) or 1) * 100 + 0.5))
end

-- The clickable quest words, in both columns of the panel. This one is a font
-- size rather than a window scale: the panel lays its words out itself, so it
-- can give them more room without the window growing, and the point of that
-- window is how much text fits in it.
Addon.GetTextScale = scaleGetter("textScale")
Addon.SetTextScale = scaleSetter("textScale", function()
  -- Redraw at once: a size you cannot see until the next quest is a size you
  -- cannot choose.
  if Addon.refreshPanel and Addon.panel and Addon.panel:IsShown() then
    Addon.refreshPanel()
  end
end)

-- The other windows are scaled whole, with SetScale. It takes everything inside
-- with it -- the labels, the buttons, the meaning and note boxes, the list rows
-- and the space between them -- which is both simpler and safer than resizing
-- font strings one at a time and then fixing every layout that assumed the old
-- height. An earlier attempt did it the other way and missed the meaning field
-- outright.
function Addon.ApplyWindowScale(which)
  for _, w in ipairs(Addon.SCALED_WINDOWS) do
    if not which or which == w.key then
      local frame = w.frame()
      -- The English panel belongs to the other addon and scales itself, so ask
      -- it rather than reaching into its frame.
      if w.key == "enPanelTextScale" and frame and frame.ApplyTextScale then
        frame.ApplyTextScale()
      elseif frame and frame.SetScale then
        local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings[w.key]
        if type(v) ~= "number" or v < TEXT_SCALE_MIN or v > TEXT_SCALE_MAX then v = 1.0 end
        frame:SetScale(v)
      end
      -- With the integrated layout on, this setting also draws the English
      -- column inside the quest panel, and that column is laid out by this
      -- addon rather than by the English window -- so nothing above has told it
      -- anything. Without this the column and its heading kept their old size
      -- until the next quest was read, which is a slider you drag and watch
      -- half the panel answer.
      if w.key == "enPanelTextScale" and Addon.refreshPanel
        and Addon.panel and Addon.panel:IsShown() then
        Addon.refreshPanel()
      end
    end
  end
end

for _, w in ipairs(Addon.SCALED_WINDOWS) do
  local key = w.key
  Addon["Get" .. key:sub(1, 1):upper() .. key:sub(2)] = scaleGetter(key)
  Addon["Set" .. key:sub(1, 1):upper() .. key:sub(2)] = scaleSetter(key, function()
    Addon.ApplyWindowScale(key)
  end)
end

-- How a word the player has already met is marked in the quest text. Both ways
-- are defensible and neither is right for everyone: the underline alone keeps
-- every letter the same colour, which reads like ordinary prose but is easy to
-- miss at a glance, while the status colour is unmissable and turns the
-- paragraph into four colours. So it is a choice rather than a decision.
--
-- Every status colour clears 4.5:1 on all four backgrounds -- the themes all
-- put text on an opaque dark surface now -- which is what makes the coloured
-- option offerable at all. tests/readability.test.lua holds that.
Addon.WORD_MARKING_ORDER = { "both", "underline", "color" }
Addon.WORD_MARKINGS = {
  both      = { name = "Underline and text colour" },
  underline = { name = "Underline only" },
  color     = { name = "Text colour only" },
}

function Addon.GetWordMarking()
  local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.wordMarking
  if Addon.WORD_MARKINGS[v] then return v end
  return "both"
end

function Addon.SetWordMarking(value)
  if not Addon.WORD_MARKINGS[value] then return end
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  WordHunterWoWDB.settings.wordMarking = value
  if Addon.refreshPanel and Addon.panel and Addon.panel:IsShown() then Addon.refreshPanel() end
  Addon.RefreshSettingsWindow()
end

-- The command buttons (Save, Next, Stats, Copy quest...): the game's own red
-- buttons, which is what they are unless the player asks for them to be drawn in
-- the background style's materials instead (Kit.PaintAction).
Addon.BUTTON_STYLE_ORDER = { "blizzard", "match" }
Addon.BUTTON_STYLES = {
  blizzard = { name = "Blizzard (red)" },
  match    = { name = "Match the background style" },
}

function Addon.GetButtonStyle()
  local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.buttonStyle
  if Addon.BUTTON_STYLES[v] then return v end
  return "blizzard"
end

function Addon.SetButtonStyle(value)
  if not Addon.BUTTON_STYLES[value] then return end
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  WordHunterWoWDB.settings.buttonStyle = value
  if Addon.Kit then Addon.Kit.Refresh() end
  Addon.RefreshSettingsWindow()
end

-- The colours a status is drawn in, and the one body text is drawn in.
--
-- There are two sets to choose from and any of the five can be changed one by
-- one. "Natural" is the default: a status colour that is saturated and a little
-- dark, which is what the bar in the statistics window looks like and is much
-- easier on the eye over a whole paragraph than the same colours at full
-- brightness. "Vivid" is the brighter set this addon used to have.
--
-- The colours live in Addon.COLORS, which every file holds a reference to, so a
-- change is written into those tables rather than replacing them. The
-- parchment's dark inks (Addon.COLORS_ON_LIGHT) are measured against the
-- parchment and are not part of this.
Addon.COLOR_KEYS = { "text", "new", "learning", "known", "ignored" }
Addon.PALETTE_ORDER = { "natural", "vivid" }
Addon.PALETTES = {
  natural = { name = "Natural (muted)",
    text = { 0.90, 0.89, 0.84 }, new = { 0.21, 0.56, 1.00 }, learning = { 1.00, 0.54, 0.08 },
    known = { 0.16, 0.82, 0.33 }, ignored = { 0.49, 0.54, 0.63 } },
  vivid = { name = "Vivid",
    text = { 0.93, 0.94, 0.96 }, new = { 0.35, 0.68, 1.00 }, learning = { 1.00, 0.66, 0.18 },
    known = { 0.30, 0.88, 0.48 }, ignored = { 0.62, 0.66, 0.73 } },
}

local function colorSettings()
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  return WordHunterWoWDB.settings
end

local function validColor(c)
  if type(c) ~= "table" then return nil end
  for index = 1, 3 do
    if type(c[index]) ~= "number" or c[index] < 0 or c[index] > 1 then return nil end
  end
  return c
end

function Addon.GetPalette()
  local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.palette
  if Addon.PALETTES[v] then return v end
  return "natural"
end

-- True when any of the five has been changed from its set.
function Addon.HasCustomColors()
  local custom = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.colors
  if type(custom) ~= "table" then return false end
  for _, key in ipairs(Addon.COLOR_KEYS) do
    if validColor(custom[key]) then return true end
  end
  return false
end

-- Writes the chosen set, and whatever has been changed on top of it, into the
-- colour tables. Called when the saved settings have loaded and after every
-- change; it draws nothing itself (see Addon.RefreshPalette).
function Addon.ApplyPalette()
  local settings = WordHunterWoWDB and WordHunterWoWDB.settings
  local custom = type(settings) == "table" and type(settings.colors) == "table" and settings.colors or {}
  local base = Addon.PALETTES[Addon.GetPalette()]
  for _, key in ipairs(Addon.COLOR_KEYS) do
    local c = validColor(custom[key]) or base[key]
    local target = Addon.COLORS[key]
    target[1], target[2], target[3] = c[1], c[2], c[3]
  end
end

-- Every window that draws a status colour, drawn again.
function Addon.RefreshPalette()
  Addon.ApplyPalette()
  if Addon.Kit then Addon.Kit.Refresh() end
  if Addon.RefreshStatsTheme then Addon.RefreshStatsTheme() end
  if Addon.refreshWordList then Addon.refreshWordList() end
  if Addon.refreshPanel and Addon.panel and Addon.panel:IsShown() then Addon.refreshPanel() end
  if Addon.refreshQuestBrowser then Addon.refreshQuestBrowser() end
  Addon.RefreshSettingsWindow()
end

-- Choosing a set puts every change away: the set is what the player asked for.
function Addon.SetPalette(value)
  if not Addon.PALETTES[value] then return end
  local settings = colorSettings()
  settings.palette = value
  settings.colors = nil
  Addon.RefreshPalette()
end

function Addon.SetCustomColor(key, r, g, b)
  local valid = false
  for _, name in ipairs(Addon.COLOR_KEYS) do if name == key then valid = true end end
  if not valid or not validColor({ r, g, b }) then return end
  local settings = colorSettings()
  if type(settings.colors) ~= "table" then settings.colors = {} end
  settings.colors[key] = { r, g, b }
  Addon.RefreshPalette()
end

-- A one-pixel rule under twenty-four point letters is a smudge, and the quest
-- text size goes to 200%. The mark has to grow with the text it belongs to, or
-- turning the text up makes the words harder to read rather than easier.
function Addon.UnderlineThickness(scale)
  scale = tonumber(scale) or 1
  return math.max(2, math.floor(scale * 2 + 0.5))
end

function Addon.GetIntegratedLayout()
  local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.integratedLayout
  if v == nil then return true end
  return v and true or false
end

function Addon.SetIntegratedLayout(value)
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  WordHunterWoWDB.settings.integratedLayout = not not value
  if Addon.ApplyIntegratedLayout then Addon.ApplyIntegratedLayout() end
  if Addon.OnIntegratedLayoutChanged then Addon.OnIntegratedLayoutChanged(Addon.GetIntegratedLayout()) end
  Addon.RefreshSettingsWindow()
end

function Addon.SetOpacity(value)
  value = tonumber(value)
  if not value then return end
  value = math.max(0, math.min(1.0, value))
  value = math.floor(value * 20 + 0.5) / 20
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  WordHunterWoWDB.settings.opacity = value
  Addon.RefreshAllBackdrops()
  if Addon.settingsPanel and Addon.settingsPanel:IsShown() and Addon.settingsPanel.refresh then
    Addon.settingsPanel.refresh()
  end
end

-- The language the quest text is shown in, which is the language a player is
-- here to learn. Usually that is the client's own locale, but the game can show
-- its text in another one (the textLocale CVar), and the Forever beta with
-- German text answered GetLocale() with enUS: a fresh profile there started out
-- learning English over German quests, and no word on screen was coloured.
-- The textLocale CVar alone, when the game names one this addon supports; nil
-- otherwise. Kept apart from TextLocale because only a named text language is
-- grounds for correcting a stored one -- GetLocale() is what was wrong.
function Addon.NamedTextLocale()
  local get = (C_CVar and C_CVar.GetCVar) or GetCVar
  local text = get and get("textLocale")
  if type(text) == "string" and Addon.SUPPORTED_LOCALES[text] then return text end
  return nil
end

function Addon.TextLocale()
  local text = Addon.NamedTextLocale()
  if text then return text end
  return GetLocale and GetLocale() or "enUS"
end

function Addon.GetTargetLocale()
  local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.targetLocale
  if v and Addon.SUPPORTED_LOCALES[v] then return v end
  local client = Addon.TextLocale()
  if Addon.SUPPORTED_LOCALES[client] then return client end
  -- German for a client this addon has no dictionary for, which is what
  -- initializeDatabase writes into the settings for the same case. The two used
  -- to disagree: this returned the client's own locale -- ruRU, koKR -- and the
  -- comment here argued that German must not be assumed for a player who never
  -- chose it.
  --
  -- The argument does not survive contact with what happens next. Once
  -- initializeDatabase has run, the settings hold deDE anyway, so the
  -- disagreement only ever showed in the window before it -- and what it did
  -- there was worse than the thing it was avoiding: GetWordsTable builds
  -- wordsByLocale[locale] on demand, so returning ruRU quietly created a word
  -- table for a language with no dictionary behind it and left it in the saved
  -- variables for good.
  --
  -- A German dictionary over Korean quest text highlights nothing, because no
  -- German word is in it. It is useless, not harmful, and the player can pick a
  -- language in the settings. A junk locale table on disk is neither.
  return "deDE"
end

function Addon.SetTargetLocale(locale)
  if not Addon.SUPPORTED_LOCALES[locale] then return end
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  WordHunterWoWDB.settings.targetLocale = locale
  -- Only a language the player picked is ever marked, so the load-time
  -- correction below still reaches the one an old default wrote.
  WordHunterWoWDB.settings.targetLocaleChosen = true
  Addon.EnsureDictionary(locale)
  Addon.GetWordsTable()
  Addon.rebuildExport()
  if Addon.settingsPanel and Addon.settingsPanel.refresh then
    Addon.settingsPanel.refresh()
  end
  if Addon.refreshWordList then Addon.refreshWordList() end
  if Addon.statsFrame and Addon.statsFrame:IsShown() then Addon.statsFrame:Hide() end
  -- Close the editor's old-language context too; its frozen locale still keeps
  -- any delayed save or rating in the correct language bucket.
  if Addon.editor and Addon.editor:IsShown() then Addon.editor:Hide() end
  if Addon.SetCatalogLocale then Addon.SetCatalogLocale(locale) end
  if Addon.panel and Addon.panel:IsShown() and Addon.lastQuest
      and not (Addon.SetCatalogLocale and Addon.lastQuest.catalog) then Addon.refreshPanel() end
end

function Addon.GetWordsTable(locale)
  locale = locale or Addon.GetTargetLocale()
  if not Addon.SUPPORTED_LOCALES[locale] then return {} end
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.wordsByLocale) ~= "table" then WordHunterWoWDB.wordsByLocale = {} end
  if type(WordHunterWoWDB.wordsByLocale[locale]) ~= "table" then WordHunterWoWDB.wordsByLocale[locale] = {} end
  -- Deliberately not aliased onto WordHunterWoWDB.words any more. In memory that
  -- was one table under two names; on disk the saved-variables writer does not
  -- preserve identity, so every word -- and its whole encounter set -- was
  -- written out twice. Nothing has read that key since the pre-v8 migration,
  -- which cannot run again.
  return WordHunterWoWDB.wordsByLocale[locale]
end

function Addon.GetMeaningEditingLocked()
  return WordHunterWoWDB and WordHunterWoWDB.settings
    and WordHunterWoWDB.settings.lockMeaningEditing == true or false
end

function Addon.SetMeaningEditingLocked(value)
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  local wasLocked = Addon.GetMeaningEditingLocked()
  WordHunterWoWDB.settings.lockMeaningEditing = not not value
  if value and not wasLocked and Addon.selected and Addon.editor then
    if Addon.editor.translation then
      Addon.editor.translation:SetText(Addon.selected.translationText or "")
    end
    if Addon.editor.note then
      Addon.editor.note:SetText(Addon.selected.noteText or "")
    end
  end
  if Addon.RefreshMeaningEditingLock then Addon.RefreshMeaningEditingLock() end
end

local function refreshResetWordData()
  if Addon.editor and Addon.editor:IsShown() then Addon.editor:Hide() end
  Addon.rebuildExport()
  if Addon.refreshWordList then Addon.refreshWordList() end
  if Addon.panel and Addon.panel:IsShown() and Addon.lastQuest and Addon.refreshPanel then
    Addon.refreshPanel(true)
  end
end

local function ensureResetDictionary(locale)
  local providers = Addon.DictionaryProviders[locale]
  local order = Addon.DictionaryProviderOrder[locale]
  if type(providers) ~= "table" or type(order) ~= "table" or #order == 0 then
    Addon.EnsureDictionary(locale)
    providers = Addon.DictionaryProviders[locale]
    order = Addon.DictionaryProviderOrder[locale]
  end
  return type(providers) == "table" and type(order) == "table" and #order > 0
end

-- One copy of what the last bulk reset overwrote, so it can be undone. Only the words the reset really changes are kept,
-- and each reset replaces the copy of the one before. kind: "text" (meanings and notes) or "status".
local function startBackup(kind, locale)
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  local backup = { kind = kind, locale = locale, at = time(), count = 0, entries = {} }
  WordHunterWoWDB.resetBackup = backup
  return backup
end

-- The last reset that can still be undone: kind, how many words, when, locale. Nil when there is none.
function Addon.GetResetBackup()
  local backup = type(WordHunterWoWDB) == "table" and WordHunterWoWDB.resetBackup
  if type(backup) ~= "table" or type(backup.entries) ~= "table" or (backup.count or 0) <= 0 then return nil end
  return backup.kind, backup.count, backup.at, backup.locale
end

-- Counts what ResetAllMeaningsAndNotes would do without doing it: the words that change and, of those, the player's own
-- (no dictionary entry) that would lose a meaning or a note they wrote. Nil while the dictionary is not available.
function Addon.PreviewResetAllMeaningsAndNotes()
  local locale = Addon.GetTargetLocale()
  if not ensureResetDictionary(locale) then return nil end
  local changed, own = 0, 0
  for key, entry in pairs(Addon.GetWordsTable(locale)) do
    if type(entry) == "table" and not entry.encounterOnly then
      local dictionary = Addon.GetDictionaryEntry(key, locale)
      local translation = dictionary and dictionary.translation or ""
      local note = dictionary and dictionary.note or ""
      if (entry.translation or "") ~= translation or (entry.note or "") ~= note then
        changed = changed + 1
        if not dictionary and ((entry.translation or "") ~= "" or (entry.note or "") ~= "") then own = own + 1 end
      end
    end
  end
  return changed, own
end

function Addon.PreviewResetAllWordStatuses()
  local locale = Addon.GetTargetLocale()
  if not ensureResetDictionary(locale) then return nil end
  local changed = 0
  for key, entry in pairs(Addon.GetWordsTable(locale)) do
    if type(entry) == "table" and not entry.encounterOnly then
      local dictionary = Addon.GetDictionaryEntry(key, locale)
      if Addon.EffectiveStatus(entry) ~= Addon.EffectiveStatus(dictionary) then changed = changed + 1 end
    end
  end
  return changed
end

function Addon.ResetAllMeaningsAndNotes()
  local locale = Addon.GetTargetLocale()
  if not ensureResetDictionary(locale) then return nil end
  local words = Addon.GetWordsTable(locale)
  local backup = startBackup("text", locale)
  local changed, meaningsChanged, notesChanged = 0, 0, 0
  for key, entry in pairs(words) do
    if type(entry) == "table" and not entry.encounterOnly then
      local dictionary = Addon.GetDictionaryEntry(key, locale)
      local translation = dictionary and dictionary.translation or ""
      local note = dictionary and dictionary.note or ""
      local meaningChanged = (entry.translation or "") ~= translation
      local noteChanged = (entry.note or "") ~= note
      if meaningChanged then meaningsChanged = meaningsChanged + 1 end
      if noteChanged then notesChanged = notesChanged + 1 end
      if meaningChanged or noteChanged then
        changed = changed + 1
      end
      if meaningChanged or noteChanged then
        backup.entries[key] = { t = entry.translation, n = entry.note, u = entry.noteUpdatedAt }
        backup.count = backup.count + 1
      end
      entry.translation = translation
      entry.note = note
      entry.noteUpdatedAt = 0
    end
  end
  refreshResetWordData()
  return changed, meaningsChanged, notesChanged
end

function Addon.ResetAllWordStatuses()
  local locale = Addon.GetTargetLocale()
  if not ensureResetDictionary(locale) then return nil end
  local words = Addon.GetWordsTable(locale)
  local backup = startBackup("status", locale)
  local changed, now = 0, time()
  for key, entry in pairs(words) do
    if type(entry) == "table" and not entry.encounterOnly then
      local dictionary = Addon.GetDictionaryEntry(key, locale)
      local status = Addon.EffectiveStatus(dictionary)
      if Addon.EffectiveStatus(entry) ~= status then
        backup.entries[key] = { s = entry.status, c = entry.statusChangedAt }
        backup.count = backup.count + 1
        entry.status = status
        entry.statusChangedAt = now
        changed = changed + 1
      end
    end
  end
  refreshResetWordData()
  return changed
end

-- Puts back what the last bulk reset overwrote. Returns how many words were restored and which reset it was, or nil
-- when there is nothing to undo. A word deleted since the reset stays deleted.
function Addon.UndoLastReset()
  local backup = type(WordHunterWoWDB) == "table" and WordHunterWoWDB.resetBackup
  if type(backup) ~= "table" or type(backup.entries) ~= "table" or (backup.count or 0) <= 0 then return nil end
  local words = Addon.GetWordsTable(backup.locale)
  local restored = 0
  for key, saved in pairs(backup.entries) do
    local entry = words[key]
    if type(entry) == "table" then
      if backup.kind == "text" then
        entry.translation, entry.note, entry.noteUpdatedAt = saved.t, saved.n, saved.u
      else
        entry.status, entry.statusChangedAt = saved.s, saved.c
      end
      restored = restored + 1
    end
  end
  local kind = backup.kind
  WordHunterWoWDB.resetBackup = nil
  refreshResetWordData()
  return restored, kind
end

Addon.DictionaryProviders = Addon.DictionaryProviders or {}
Addon.DictionaryProviderOrder = Addon.DictionaryProviderOrder or {}

-- The word dictionaries for the other languages ship as load-on-demand add-ons:
-- each is a 24 to 54 MiB table in memory, and a player learning one language was
-- carrying every one of them installed. German is not listed because the German
-- dictionary is also the voice engine's host and loads with the game.
--
-- Asked for in three places, so a language is never answered "no entry" just
-- because its dictionary has not been read yet: at login for the language being
-- learned, when the player picks another, and -- as the last resort -- by the
-- first lookup that finds none.
Addon.DICTIONARY_ADDONS = {
  esES = "WordHunterWoW-Dictionary-ES", esMX = "WordHunterWoW-Dictionary-ES",
  frFR = "WordHunterWoW-Dictionary-FR", itIT = "WordHunterWoW-Dictionary-IT",
  ptBR = "WordHunterWoW-Dictionary-PTBR",
}
-- True when the language has a dictionary registered. The language packs
-- load with the game -- their manifests carry no LoadOnDemand -- and register
-- themselves on the way in, so there is nothing to load here. Loading one at
-- runtime instead, from a tooltip/quest handler or from a timer (whose
-- callback is still this addon's code making the protected call), trips the
-- client's dangerous-scripts consent on current clients, and accepting that
-- consent then fails with ADDON_ACTION_FORBIDDEN blamed on the pack being
-- loaded. A pack that is not installed or not enabled simply never registers,
-- and lookups miss it exactly as they did before it was asked for.
function Addon.EnsureDictionary(locale)
  return Addon.DictionaryProviders[locale] ~= nil
end

function Addon.RegisterDictionaryProvider(locale, providerId, entries)
  if not Addon.SUPPORTED_LOCALES[locale] or type(providerId) ~= "string" or type(entries) ~= "table" then return false end
  if type(Addon.DictionaryProviders[locale]) ~= "table" then Addon.DictionaryProviders[locale] = {} end
  if type(Addon.DictionaryProviderOrder[locale]) ~= "table" then Addon.DictionaryProviderOrder[locale] = {} end
  if not Addon.DictionaryProviders[locale][providerId] then
    Addon.DictionaryProviderOrder[locale][#Addon.DictionaryProviderOrder[locale] + 1] = providerId
  end
  Addon.DictionaryProviders[locale][providerId] = entries
  if Addon.dictionaryLoading then return true end
  if Addon.refreshWordList then Addon.refreshWordList() end
  if Addon.panel and Addon.panel:IsShown() and Addon.lastQuest and Addon.refreshPanel then Addon.refreshPanel() end
  return true
end

function Addon.GetDictionaryEntry(key, locale)
  locale = locale or Addon.GetTargetLocale()
  if not Addon.DictionaryProviders[locale] then Addon.EnsureDictionary(locale) end
  local providers = Addon.DictionaryProviders[locale]
  local order = Addon.DictionaryProviderOrder[locale]
  if not providers or not order then return nil end
  for i = #order, 1, -1 do
    local providerId = order[i]
    local entry = providers[providerId] and providers[providerId][key]
    if entry then return entry, providerId end
  end
end

-- What the player owns in a word entry whoever wrote the wording.
--
-- An entry carrying only these fields is what the editor leaves behind when a
-- word is saved unchanged: the meaning and the status came from the pack, so an
-- overlay holding them would freeze that wording against later pack updates --
-- but the record of having met the word is the player's own, and there is
-- nothing about it to unfreeze. Both walkers below put the pack's wording back
-- for such an entry and lay these fields on top of it.
Addon.ENCOUNTER_FIELDS = { "encounterCount", "encounteredQuests",
  "firstSeenAt", "lastSeenAt", "statusChangedAt" }

local function carriesEncounters(entry)
  return type(entry) == "table" and entry.encounterOnly or nil
end
-- The word list tells the two kinds of entry apart itself (WordList.lua), without a walk through ForEachEffectiveWord.
Addon.CarriesEncounters = carriesEncounters

function Addon.GetEffectiveWord(key, locale)
  local user = Addon.GetWordsTable(locale)[key]
  if user and not carriesEncounters(user) then return user, false end
  local dict, providerId = Addon.GetDictionaryEntry(key, locale)
  -- Nothing knows this word but the player's own record of having met it.
  if not dict then return user, false end
  local entry = {
    word = dict.word or key,
    status = (dict.status == "ignored" or dict.status == "known" or dict.status == "learning" or dict.status == "new") and dict.status or "new",
    translation = dict.translation or "",
    note = dict.note or "",
    dictionaryProvider = providerId,
    builtInDictionary = true,
  }
  if user then
    for _, field in ipairs(Addon.ENCOUNTER_FIELDS) do
      if user[field] ~= nil then entry[field] = user[field] end
    end
  end
  return entry, true
end

local VALID_STATUS = { new = true, learning = true, known = true, ignored = true }

-- Colour escape for a status, taken from the same table the word buttons use so
-- the figure in the progress line always matches the words it counts.
--
-- `light` is the surface: true for the parchment reader, anything else for the
-- dark themes. It is optional and defaults to the dark palette, which is what
-- every caller that has no surface to ask used to get. A status colour is a
-- different triple on the two -- see Addon.COLORS_ON_LIGHT for why -- so a
-- caller that knows it is drawing on the parchment and does not pass this is
-- the bug the table above was written to end.
function Addon.ColorHex(status, light)
  local c = Addon.PaletteFor(light)[status] or Addon.COLORS.neutral
  -- %x needs whole numbers, and the colour table holds fractions.
  return string.format("|cff%02x%02x%02x",
    math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5))
end

-- How much of this quest the player has already dealt with, as three shares of
-- the words in it.
--
-- Counts distinct words, not tokens: a quest that says "Zul'Farrak" nine times
-- is one word to learn, and scoring it nine times would make a repetitive quest
-- look better known than a varied one.
--
-- Ignored words are left out of the total entirely. The player has said that
-- word is not worth learning, so counting it either as progress or as work
-- remaining would both be wrong.
--
-- Percentages are rounded so they still add to 100. Rounding each independently
-- gives 33/33/33 on an even split, and a progress line that does not add up
-- reads as a bug even when every figure in it is right.
function Addon.ProgressShares(counts)
  local known = counts and counts.known or 0
  local learning = counts and counts.learning or 0
  local new = counts and counts.new or 0
  local total = known + learning + new
  if total <= 0 then return nil end
  local parts = {
    { key = "known", n = known },
    { key = "learning", n = learning },
    { key = "new", n = new },
  }
  local out, floored = {}, 0
  for _, part in ipairs(parts) do
    local exact = part.n * 100 / total
    part.whole = math.floor(exact)
    part.rest = exact - part.whole
    floored = floored + part.whole
    out[part.key] = part.whole
  end
  -- Hand the points lost to flooring to the largest remainders, biggest first.
  local order = { parts[1], parts[2], parts[3] }
  table.sort(order, function(a, b)
    if a.rest == b.rest then return a.n > b.n end
    return a.rest > b.rest
  end)
  local leftover = 100 - floored
  local i = 1
  while leftover > 0 do
    local part = order[((i - 1) % #order) + 1]
    out[part.key] = out[part.key] + 1
    leftover = leftover - 1
    i = i + 1
  end
  out.total = total
  return out
end

function Addon.FormatProgress(counts, light)
  local shares = Addon.ProgressShares(counts)
  local L = Addon.LABELS
  if not shares then return L.progressNothing end
  local function tint(status, label, value)
    return Addon.ColorHex(status, light) .. string.format(label, value) .. "|r"
  end
  return table.concat({
    string.format(L.progressWords, shares.total),
    tint("known", L.progressKnown, shares.known),
    tint("learning", L.progressLearning, shares.learning),
    tint("new", L.progressNew, shares.new),
  }, "  ")
end

function Addon.EffectiveStatus(entry)
  local status = entry and entry.status
  if VALID_STATUS[status] then return status end
  return "new"
end

-- The player's own words alone, as ForEachEffectiveWord hands them out after the pack's entries: every entry that is
-- not only a record of having met a pack word, and those records for the words no pack has. A caller that counts
-- nothing else (the statistics) would otherwise walk the whole pack, 140,000 entries for German, to throw it away.
function Addon.ForEachOwnWord(fn, locale)
  locale = locale or Addon.GetTargetLocale()
  if not Addon.DictionaryProviders[locale] then Addon.EnsureDictionary(locale) end
  for key, entry in pairs(Addon.GetWordsTable(locale)) do
    if not carriesEncounters(entry) then
      fn(key, entry, false)
    elseif Addon.GetDictionaryEntry(key, locale) == nil then
      -- No pack has it either: this record of meeting the word is all there is.
      fn(key, entry, false)
    end
  end
end

-- Walks the player's words plus every dictionary entry without building a merged
-- copy first. A locale pack ships ~74k entries, so materialising the merge — as
-- GetEffectiveWords has to — allocates a table per entry every call, and the word
-- list calls it on each keystroke in the search box.
-- The callback gets the entry as stored; read its status through EffectiveStatus.
function Addon.ForEachEffectiveWord(fn, locale)
  locale = locale or Addon.GetTargetLocale()
  if not Addon.DictionaryProviders[locale] then Addon.EnsureDictionary(locale) end
  local providers = Addon.DictionaryProviders[locale] or {}
  local order = Addon.DictionaryProviderOrder[locale] or {}
  local user = Addon.GetWordsTable(locale)
  -- Later providers win, so walk backwards and keep the first hit. With a single
  -- provider — the normal case — no bookkeeping table is needed at all.
  local emitted = (#order > 1) and {} or nil
  for index = #order, 1, -1 do
    local providerId = order[index]
    for key, entry in pairs(providers[providerId] or {}) do
      local own = user[key]
      if (own == nil or carriesEncounters(own)) and (emitted == nil or emitted[key] == nil) then
        if emitted then emitted[key] = true end
        if own then
          -- The player's encounter record laid over the pack's wording. Copied
          -- only for an entry that carries one -- what the editor leaves behind
          -- for a word saved unchanged -- and the walk's whole point is to
          -- allocate nothing for the tens of thousands that do not.
          local merged = {}
          for field, value in pairs(entry) do merged[field] = value end
          for _, field in ipairs(Addon.ENCOUNTER_FIELDS) do
            if own[field] ~= nil then merged[field] = own[field] end
          end
          fn(key, merged, true, providerId)
        else
          fn(key, entry, true, providerId)
        end
      end
    end
  end
  Addon.ForEachOwnWord(fn, locale)
end

function Addon.GetEffectiveWords()
  local result = {}
  Addon.ForEachEffectiveWord(function(key, entry, isDictionary, providerId)
    if isDictionary then
      result[key] = {
        word = entry.word or key,
        status = Addon.EffectiveStatus(entry),
        translation = entry.translation or "",
        note = entry.note or "",
        dictionaryProvider = providerId,
        builtInDictionary = true,
      }
    else
      result[key] = entry
    end
  end)
  return result
end

function Addon.ApplyBackground(frame, alphaOverride)
  if not frame or not frame.SetBackdrop then return end
  -- Windows you type into are deliberately opaque, whatever the opacity slider
  -- says: reading your own note through the quest text behind it is not a
  -- feature. Remembered on the frame, because the repaint that runs when the
  -- slider moves has no idea who asked for what and used to discard it.
  if alphaOverride then
    frame.whwOpaque = alphaOverride
  else
    alphaOverride = frame.whwOpaque
  end
  if Addon.PaintNativeWindow and Addon.PaintNativeWindow(frame, alphaOverride or Addon.GetOpacity()) then return end
  local style = Addon.BACKGROUNDS[Addon.GetBackgroundStyle()] or Addon.BACKGROUNDS.midnight
  frame:SetBackdrop({
    bgFile = style.bgFile,
    edgeFile = style.edgeFile,
    edgeSize = style.edgeSize,
    tile = style.tile,
    tileSize = style.tileSize,
    insets = style.insets,
  })
  local c = style.bgColor
  local alpha = alphaOverride or Addon.GetOpacity()
  -- The centre is drawn by the reading surface below, which covers exactly the
  -- same inset rectangle. Were the backdrop's own centre left at the same alpha
  -- underneath, the two would stack -- a 50% slider giving a 75% panel, with
  -- the parchment bleeding through the dark -- so the centre is left empty and
  -- the surface alone carries the opacity.
  frame:SetBackdropColor(c[1], c[2], c[3], 0)
  if style.borderColor then
    local b = style.borderColor
    frame:SetBackdropBorderColor(b[1], b[2], b[3], alpha)
  end
  -- Keep the skin and its opacity on the frame, but never let scenery or a
  -- bright texture compete with letters. BACKGROUND sublevel 1 is above the
  -- backdrop center and below text on both Retail and Classic.
  -- It takes the opacity the slider sets (or the frame's override), and is the
  -- only fill, so what the player sees through the panel is what the slider says.
  if not frame.whwReadingBackground then
    frame.whwReadingBackground = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
  end
  local surface = frame.whwReadingBackground
  if type(surface.SetAlpha) == 'function' then surface:SetAlpha(1) end
  if type(surface.SetVertexColor) == 'function' then surface:SetVertexColor(1,1,1,1) end
  local inset = style.insets or {}
  surface:ClearAllPoints()
  surface:SetPoint("TOPLEFT", frame, "TOPLEFT", inset.left or 0, -(inset.top or 0))
  surface:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -(inset.right or 0), inset.bottom or 0)
  local reading = style.readingColor or Addon.BACKGROUNDS.midnight.readingColor
  surface:SetColorTexture(reading[1], reading[2], reading[3], alpha)
  frame:SetToplevel(true)
end

function Addon.SetBackgroundStyle(key)
  if not Addon.BACKGROUNDS[key] then return end
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  WordHunterWoWDB.settings.background = key
  Addon.RefreshAllBackdrops()
  Addon.RefreshSettingsWindow()
end

function Addon.RefreshAllBackdrops()
  -- pairs, not ipairs: most of these are created the first time they are opened,
  -- so the list has holes. ipairs stops at the first one, and the English panel
  -- sits behind three lazily-created windows -- it never got its backdrop.
  for _, f in pairs({ Addon.panel, Addon.editor, Addon.listFrame, Addon.statsFrame, Addon.copyDialog, Addon.confirmDialog, Addon.enPanel, Addon.questsFrame, Addon.settingsPanel, Addon.settingsPanel and Addon.settingsPanel.preview }) do
    if f and f.SetBackdrop then
      -- Editor, copy dialog, and confirm dialog are work windows that should stay
      -- opaque regardless of the opacity slider. Pass alphaOverride=1 to keep them at 100%.
      if f == Addon.editor or f == Addon.copyDialog or f == Addon.confirmDialog then
        Addon.ApplyBackground(f, 1)
      else
        Addon.ApplyBackground(f)
      end
    end
  end
  -- Fields, drop-downs and toggles in every window, then the statistics window,
  -- which draws charts and cards of its own in the style's colours.
  if Addon.Kit then Addon.Kit.Refresh() end
  if Addon.RefreshStatsTheme then Addon.RefreshStatsTheme() end
end

function Addon.trim(value)
  return strtrim(tostring(value or ""))
end

local function stripMark(value, mark)
  while value:sub(1, #mark) == mark do value = value:sub(#mark + 1) end
  while value:sub(-#mark) == mark do value = value:sub(1, -#mark - 1) end
  return value
end

-- U+2026, the single-character ellipsis, by its three bytes: Lua patterns are
-- byte-oriented and this cannot be written as a character class safely -- a
-- class holding it would exclude any other character sharing its first byte,
-- which is every dash and both curly quotes.
local ELLIPSIS = "\226\128\166"

-- One run of non-space characters, split where an ellipsis joins two words.
--
-- "befinden...es" is two words with a pause between them, and the walk handed it
-- on as one: the reader marked it as a single word, the editor opened on it, and
-- no dictionary can have an entry for it. An ellipsis is never part of a word,
-- in German or in English, and it is written both as a single character and as
-- three dots.
--
-- Only an ellipsis *between* two words splits. One at the end of a word --
-- "Wartet..." -- is punctuation that word already wears, and the layout keeps
-- it as one button: punctuation inside a token must not shift the index of
-- every button after it, which is what english-sentence.test.lua holds. One at
-- the start is the same case mirrored.
--
-- A single dot is deliberately left alone. It is the thousands separator
-- ("10.000") and the inside of an abbreviation ("z.B.", "R.C.V.K"), and
-- splitting on it would turn those into pieces of nothing. Two or more dots is
-- only ever an ellipsis.
local function splitWords(chunk, tokens)
  local at = 1
  while at <= #chunk do
    local charStart, charEnd = chunk:find(ELLIPSIS, at, true)
    local dotsStart, dotsEnd = chunk:find("%.%.+", at)
    local start, stop
    if charStart and (not dotsStart or charStart <= dotsStart) then
      start, stop = charStart, charEnd
    elseif dotsStart then
      start, stop = dotsStart, dotsEnd
    else
      break
    end
    if not (start > 1 and stop < #chunk) then break end
    -- The ellipsis is kept as it was written: text that uses the character goes
    -- on showing the character, not three dots.
    if start > at then tokens[#tokens + 1] = chunk:sub(at, start - 1) end
    tokens[#tokens + 1] = chunk:sub(start, stop)
    at = stop + 1
  end
  if at <= #chunk then tokens[#tokens + 1] = chunk:sub(at) end
end

-- Quest text arrives with its paragraphs in it. Both columns of the panel have
-- to walk it the same way -- line by line, then word by word -- or the German
-- and the English stop lining up with each other, which is the whole point of
-- showing them side by side. Returned as a list of lines, each a list of words,
-- so the walk can be checked on its own rather than only through the layout.
function Addon.TextLines(text)
  local body = tostring(text or "")
  -- A trailing break ends the last line rather than starting an empty one
  -- after it, which would leave a gap hanging under the text.
  if body:sub(-1) ~= "\n" then body = body .. "\n" end
  local lines = {}
  for line in body:gmatch("([^\n]*)\n") do
    local tokens = {}
    for chunk in line:gmatch("%S+") do splitWords(chunk, tokens) end
    lines[#lines + 1] = tokens
  end
  return lines
end

-- Paragraph boundaries are a stronger alignment hint than sentence counts.
function Addon.SplitParagraphs(text)
  local paras = {}
  local buf = {}
  local body = tostring(text or "")
  if body:sub(-1) ~= "\n" then body = body .. "\n" end
  for line in body:gmatch("([^\n]*)\n") do
    if Addon.trim(line) == "" then
      if #buf > 0 then
        paras[#paras + 1] = table.concat(buf, "\n")
        buf = {}
      end
    else
      buf[#buf + 1] = line
    end
  end
  if #buf > 0 then paras[#paras + 1] = table.concat(buf, "\n") end
  return paras
end

local ABBREVIATIONS = { ["dr."] = true, ["mr."] = true, ["mrs."] = true,
  ["ms."] = true, ["z.b."] = true, ["d.h."] = true, ["bzw."] = true,
  ["e.g."] = true, ["i.e."] = true }
local SENTENCE_END_QUOTES = { "“", "”", "’", "»" }

local splitSentCache, splitSentCount = {}, 0
local splitParaCache, splitParaCount = {}, 0

local function splitParagraphsCached(text)
  text = tostring(text or "")
  local cached = splitParaCache[text]
  if cached then return cached end
  local paras = Addon.SplitParagraphs(text)
  if splitParaCount >= 32 then splitParaCache, splitParaCount = {}, 0 end
  splitParaCache[text] = paras
  splitParaCount = splitParaCount + 1
  return paras
end

local function splitSentencesCached(text)
  text = tostring(text or "")
  local cached = splitSentCache[text]
  if cached then return cached[1], cached[2] end
  local out, spans = Addon.SplitSentences(text)
  if splitSentCount >= 64 then splitSentCache, splitSentCount = {}, 0 end
  splitSentCache[text] = { out, spans }
  splitSentCount = splitSentCount + 1
  return out, spans
end

function Addon.SplitSentences(text)
  text = tostring(text or "")
  local out, spans = {}, {}
  local first, last
  local function finish()
    if not first then return end
    out[#out + 1] = text:sub(first, last)
    spans[#spans + 1] = { start = first, finish = last }
    first, last = nil, nil
  end
  -- Walk the very same tokens as the UI. Splitting inside 3.5 or counting a
  -- closing quote as an extra token used to shift every button after it.
  for start, token, after in text:gmatch("()(%S+)()") do
    if last and text:sub(last + 1, start - 1):find("[\r\n]") then finish() end
    first, last = first or start, after - 1
    local ending = token:gsub('["\'>%)%]]+$', '')
    local b1, b2 = ending:byte(1), ending:byte(#ending)
    if b1 == 194 or b1 == 226 or (b2 and b2 >= 128) then
      for i = 1, #SENTENCE_END_QUOTES do ending = stripMark(ending, SENTENCE_END_QUOTES[i]) end
    end
    if (ending:find("[.!?]$") or ending:sub(-3) == "…")
      and not ABBREVIATIONS[Addon.utf8Lower(ending)] then finish() end
  end
  finish()
  return out, spans
end

-- One index per layout token, in the same order TextLines walks them. The click
-- handler needs the sentence that token actually sits in -- searching the text
-- for the word hits the first repeat instead.
function Addon.TokenSentenceIndexes(text)
  local indexes = {}
  local _, spans = splitSentencesCached(text)
  local si = 1
  for start in tostring(text or ""):gmatch("()%S+") do
    while spans[si] and start > spans[si].finish do si = si + 1 end
    indexes[#indexes + 1] = si
  end
  return indexes
end

function Addon.SentenceContaining(text, word)
  local needle = Addon.wordKey(word)
  if needle == "" then return nil, nil end
  local sentences = splitSentencesCached(text)
  for i, sentence in ipairs(sentences) do
    for token in sentence:gmatch("%S+") do
      if Addon.wordKey(token) == needle then return i, sentence end
    end
  end
  return nil, nil
end

local function uniqueGlossHit(enSentences, word, locale)
  local hit
  for i, sentence in ipairs(enSentences) do
    if next(Addon.MatchEnglishTokenIndexes(sentence, word, nil, locale)) then
      if hit then return nil end
      hit = i
    end
  end
  return hit
end

local function mapSentenceIndex(deIndex, deCount, enCount)
  -- ponytail: proportional fallback cannot align free translations; replace
  -- with reviewed per-quest spans if exact alignment data becomes available.
  if deCount == enCount then return deIndex end
  local mapped = math.floor((deIndex - 1) / math.max(1, deCount) * enCount) + 1
  return math.min(enCount, math.max(1, mapped))
end

local function locateSentence(paras, globalIndex)
  local seen = 0
  for p, para in ipairs(paras) do
    local n = #splitSentencesCached(para)
    if globalIndex <= seen + n then
      return p, globalIndex - seen
    end
    seen = seen + n
  end
  local last = #paras
  if last == 0 then return 1, 1 end
  return last, math.max(1, #splitSentencesCached(paras[last]))
end

local function matchInPair(deText, enText, word, deIndex, locale)
  local deSentences = splitSentencesCached(deText)
  local enSentences = splitSentencesCached(enText)
  if #enSentences == 0 then return nil, nil end
  deIndex = math.min(#deSentences, math.max(1, deIndex or 1))
  if #deSentences == #enSentences then
    return deIndex, enSentences[deIndex]
  end
  -- A translator sometimes splits one German sentence into two English ones.
  -- Position cannot tell which half was meant; the gloss can, but only inside
  -- this pair -- never by searching the whole quest for the word.
  if #deSentences == 1 and #enSentences > 1 then
    local hit = uniqueGlossHit(enSentences, word, locale)
    if hit then return hit, enSentences[hit] end
  end
  local mapped = mapSentenceIndex(deIndex, math.max(1, #deSentences), #enSentences)
  -- Counts differ, so position is a guess: "mines ... the Fargodeep mine ..."
  -- is three English sentences against two German ones and the proportional
  -- pick lands the second German sentence on the middle English one. Settle it
  -- by how many of the German sentence's words find a partner in each English
  -- sentence; the proportional pick only breaks ties.
  local deSentence = deSentences[deIndex]
  if deSentence and Addon.AlignSentence and #enSentences > 1 then
    local best, bestScore, bestDistance
    for j, enSentence in ipairs(enSentences) do
      local links = Addon.AlignSentence(deSentence, enSentence, locale)
      local score = 0
      for _ in pairs(links) do score = score + 1 end
      local distance = math.abs(j - mapped)
      if score > 0 and (not best or score > bestScore
        or (score == bestScore and distance < bestDistance)) then
        best, bestScore, bestDistance = j, score, distance
      end
    end
    if best then return best, enSentences[best] end
  end
  return mapped, enSentences[mapped]
end

function Addon.MatchEnglishSentence(deText, enText, word, deSentenceIndex, locale)
  deText, enText = tostring(deText or ""), tostring(enText or "")
  word = tostring(word or "")
  if enText == "" or Addon.trim(deText) == "" then return nil, nil end
  if not deSentenceIndex then
    -- Without an index the word is the only way in: it is what says which
    -- German sentence is meant.
    if Addon.wordKey(word) == "" then return nil, nil end
    deSentenceIndex = select(1, Addon.SentenceContaining(deText, word))
    if not deSentenceIndex then return nil, nil end
  end
  -- With an index the word is only a refinement, so it may be absent. The
  -- voiceover asks this way: it knows the sentence it is reading and there is
  -- no word being clicked.
  local deParas = splitParagraphsCached(deText)
  local enParas = splitParagraphsCached(enText)
  local deSentences = splitSentencesCached(deText)
  local enSentences = splitSentencesCached(enText)
  if #enSentences == 0 then return nil, nil end
  deSentenceIndex = math.min(math.max(1, deSentenceIndex), math.max(1, #deSentences))
  if #deParas == #enParas and #deParas > 0 then
    local pIndex, localIndex = locateSentence(deParas, deSentenceIndex)
    local mappedLocal, localSentence = matchInPair(deParas[pIndex], enParas[pIndex], word, localIndex, locale)
    if localSentence then
      local seen = 0
      for i = 1, pIndex - 1 do
        seen = seen + #splitSentencesCached(enParas[i])
      end
      local gi = seen + (mappedLocal or 1)
      if enSentences[gi] then return gi, enSentences[gi] end
      return gi, localSentence
    end
  end
  if #deSentences == #enSentences then
    return deSentenceIndex, enSentences[deSentenceIndex]
  end
  local mapped = mapSentenceIndex(deSentenceIndex, #deSentences, #enSentences)
  return mapped, enSentences[mapped]
end

function Addon.FlattenTokens(text)
  local tokens = {}
  for _, line in ipairs(Addon.TextLines(text)) do
    for _, token in ipairs(line) do
      tokens[#tokens + 1] = token
    end
  end
  return tokens
end

-- English words are compared by their stem, so a gloss saying "finds" lights
-- "findings", "reported" lights "report" and "goes" lights "Go". The stem is
-- Porter's (1980), after a short list of irregular forms no suffix rule can
-- reach: "found" is "find", "went" is "go". Both sides of every comparison go
-- through it, so what it has to be is consistent rather than linguistically
-- right -- and it has to stay identical to the copy in the tool that builds
-- the alignment lexicons, whose English side is stored as these stems.
local EN_IRREGULAR = {}
for base, forms in ([[go=went,gone,goes,going be=am,is,are,was,were,been,being have=has,had,having
do=does,did,done,doing find=found see=saw,seen bring=brought fight=fought slay=slain,slew tell=told
take=took,taken give=gave,given come=came make=made send=sent hold=held keep=kept lose=lost lead=led
speak=spoke,spoken think=thought seek=sought buy=bought catch=caught teach=taught build=built
know=knew,known begin=began,begun fall=fell,fallen stand=stood run=ran write=wrote,written eat=ate,eaten
draw=drew,drawn fly=flew,flown grow=grew,grown throw=threw,thrown choose=chose,chosen break=broke,broken
steal=stole,stolen freeze=froze,frozen hide=hid,hidden feed=fed meet=met pay=paid say=said hear=heard
feel=felt deal=dealt mean=meant lie=lying,lay,lain,lies,lied die=dying,dies,died tie=tying,ties,tied
man=men woman=women child=children foot=feet tooth=teeth mouse=mice goose=geese dwarf=dwarves elf=elves
wolf=wolves thief=thieves knife=knives half=halves win=won strike=struck swear=swore,sworn tear=tore,torn
wear=wore,worn ride=rode,ridden shoot=shot sell=sold stick=stuck hang=hung dig=dug flee=fled bleed=bled
bind=bound wake=woke,woken awake=awoke,awoken forget=forgot,forgotten forgive=forgave,forgiven
understand=understood withdraw=withdrew,withdrawn overcome=overcame undertake=undertook,undertaken
foresee=foresaw,foreseen mistake=mistook,mistaken sink=sank,sunk sing=sang,sung swim=swam,swum
drink=drank,drunk shake=shook,shaken forsake=forsook,forsaken weave=wove,woven bend=bent lend=lent
spend=spent creep=crept sleep=slept sweep=swept weep=wept kneel=knelt light=lit become=became
behold=beheld arise=arose,arisen north=northern south=southern east=eastern west=western]]):gmatch("(%a+)=([%a,]+)") do
  for form in forms:gmatch("%a+") do EN_IRREGULAR[form] = base end
end

local function isConsonant(w, i)
  local c = w:byte(i)
  if c == 97 or c == 101 or c == 105 or c == 111 or c == 117 then return false end
  if c == 121 then return i == 1 or not isConsonant(w, i - 1) end
  return true
end

-- Porter's m: how many vowel-consonant runs the first j letters hold.
local function measure(w, j)
  local n, i = 0, 1
  while i <= j and isConsonant(w, i) do i = i + 1 end
  while i <= j do
    while i <= j and not isConsonant(w, i) do i = i + 1 end
    if i > j then break end
    while i <= j and isConsonant(w, i) do i = i + 1 end
    n = n + 1
  end
  return n
end

local function hasVowel(w, j)
  for i = 1, j do
    if not isConsonant(w, i) then return true end
  end
  return false
end

-- Consonant, vowel, consonant ending at letter j, the last not w, x or y.
local function endsCVC(w, j)
  if j < 3 then return false end
  local c = w:byte(j)
  return isConsonant(w, j - 2) and not isConsonant(w, j - 1) and isConsonant(w, j)
    and c ~= 119 and c ~= 120 and c ~= 121
end

local function endsWith(w, suffix)
  return #w >= #suffix and w:sub(-#suffix) == suffix
end

local STEM_STEP2 = { { "ational", "ate" }, { "tional", "tion" }, { "enci", "ence" }, { "anci", "ance" },
  { "izer", "ize" }, { "bli", "ble" }, { "alli", "al" }, { "entli", "ent" }, { "eli", "e" },
  { "ousli", "ous" }, { "ization", "ize" }, { "ation", "ate" }, { "ator", "ate" }, { "alism", "al" },
  { "iveness", "ive" }, { "fulness", "ful" }, { "ousness", "ous" }, { "aliti", "al" },
  { "iviti", "ive" }, { "biliti", "ble" }, { "logi", "log" } }
local STEM_STEP3 = { { "icate", "ic" }, { "ative", "" }, { "alize", "al" }, { "iciti", "ic" },
  { "ical", "ic" }, { "ful", "" }, { "ness", "" } }
local STEM_STEP4 = { { "al" }, { "ance" }, { "ence" }, { "er" }, { "ic" }, { "able" }, { "ible" },
  { "ant" }, { "ement" }, { "ment" }, { "ent" }, { "ion" }, { "ou" }, { "ism" }, { "ate" },
  { "iti" }, { "ous" }, { "ive" }, { "ize" } }

-- The longest listed suffix the word ends with is the one that decides, as in
-- Porter's own code: when its condition fails no shorter one is tried.
local function deciding(w, list)
  local best
  for _, entry in ipairs(list) do
    if endsWith(w, entry[1]) and (not best or #entry[1] > #best[1]) then best = entry end
  end
  return best
end

local function porter(w)
  if #w <= 2 then return w end
  if endsWith(w, "sses") or endsWith(w, "ies") then
    w = w:sub(1, -3)
  elseif not endsWith(w, "ss") and endsWith(w, "s") then
    w = w:sub(1, -2)
  end
  local stripped = false
  if endsWith(w, "eed") then
    if measure(w, #w - 3) > 0 then w = w:sub(1, -2) end
  elseif endsWith(w, "ed") and hasVowel(w, #w - 2) then
    w, stripped = w:sub(1, -3), true
  elseif endsWith(w, "ing") and hasVowel(w, #w - 3) then
    w, stripped = w:sub(1, -4), true
  end
  if stripped then
    if endsWith(w, "at") or endsWith(w, "bl") or endsWith(w, "iz") then
      w = w .. "e"
    elseif #w >= 2 and w:byte(-1) == w:byte(-2) and isConsonant(w, #w) and not w:find("[lsz]$") then
      w = w:sub(1, -2)
    elseif measure(w, #w) == 1 and endsCVC(w, #w) then
      w = w .. "e"
    end
  end
  if endsWith(w, "y") and hasVowel(w, #w - 1) then w = w:sub(1, -2) .. "i" end
  for _, list in ipairs({ STEM_STEP2, STEM_STEP3 }) do
    local entry = deciding(w, list)
    if entry and measure(w, #w - #entry[1]) > 0 then w = w:sub(1, #w - #entry[1]) .. entry[2] end
  end
  local entry = deciding(w, STEM_STEP4)
  if entry then
    local j = #w - #entry[1]
    if measure(w, j) > 1 and (entry[1] ~= "ion" or (j > 0 and w:sub(j, j):find("[st]") ~= nil)) then
      w = w:sub(1, j)
    end
  end
  if endsWith(w, "e") then
    local m = measure(w, #w - 1)
    if m > 1 or (m == 1 and not endsCVC(w, #w - 1)) then w = w:sub(1, -2) end
  end
  if endsWith(w, "ll") and measure(w, #w) > 1 then w = w:sub(1, -2) end
  return w
end

-- Words Porter would fold into an English function word -- use into us, ore
-- into or, one into on -- which a gloss would then find in "help us".
local EN_FIXED = { use = "use", used = "use", uses = "use", using = "use", useful = "useful",
  ore = "ore", ores = "ore", one = "one", ones = "one", willing = "willing", beings = "being",
  herring = "herring" }

local stemCache, stemCacheSize = {}, 0

-- key is a word already through wordKey: lower case, outer punctuation gone.
function Addon.EnglishStem(key)
  key = tostring(key or "")
  local cached = stemCache[key]
  if cached then return cached end
  local stem = key:gsub("'s$", ""):gsub("\226\128\153s$", "")
  if EN_FIXED[stem] then
    stem = EN_FIXED[stem]
  else
    stem = EN_IRREGULAR[stem] or stem
    if stem:find("^[a-z]+$") then stem = porter(stem) end
  end
  if stemCacheSize > 20000 then stemCache, stemCacheSize = {}, 0 end
  stemCache[key], stemCacheSize = stem, stemCacheSize + 1
  return stem
end

-- One typo apart. Only for words long enough that a single letter cannot turn
-- one word into another, and only behind a five-letter shared opening: that is
-- what keeps refuge/refuse and head/heal apart while letting a hand-typed
-- "invaluabel" still find "invaluable".
local function withinOneEdit(a, b)
  if #a < 6 or #b < 6 then return false end
  if math.abs(#a - #b) > 1 then return false end
  if a:sub(1, 5) ~= b:sub(1, 5) then return false end
  local prefix = 0
  while prefix < #a and prefix < #b and a:byte(prefix + 1) == b:byte(prefix + 1) do
    prefix = prefix + 1
  end
  local suffix = 0
  while suffix < #a - prefix and suffix < #b - prefix
    and a:byte(#a - suffix) == b:byte(#b - suffix) do
    suffix = suffix + 1
  end
  return (#a - prefix - suffix) <= 1 and (#b - prefix - suffix) <= 1
end

local function glossKeyMatches(enKey, glossKey, tolerant)
  if enKey == "" or glossKey == "" then return false end
  if enKey == glossKey then return true end
  -- Same stem, never a bare prefix: head is not headmaster, art not artifact,
  -- but "goes" is "Go" and "was" is "is".
  if #glossKey >= 2 and #enKey >= 2 and Addon.EnglishStem(enKey) == Addon.EnglishStem(glossKey) then
    return true
  end
  return tolerant and withinOneEdit(enKey, glossKey) or false
end

-- The words a gloss is made of that say something. A gloss of several words
-- -- "fork in the road", "to the east" -- is matched whole first; when the
-- translator used only part of it, the part that carries the meaning is what
-- may light up, and "the" or "in" never are.
local EN_FUNCTION_WORDS = {}
for word in ([[a an the of to in on at for with by from and or but be am is are was were been being have has
had do does did it its this that these those i you he she we they me him her us them my your his our their
not no so as if then there here what who whom which when where why how will would can could shall should may
might must up out all some any into about over back off than too also very just only own such each other both
either neither one]]):gmatch("%S+") do EN_FUNCTION_WORDS[word] = true end

local function senseWords(sense)
  local words = {}
  for part in tostring(sense):gmatch("%S+") do
    local key = Addon.wordKey(part)
    if key ~= "" then words[#words + 1] = key end
  end
  return words
end

local function addSenses(packed, seen, translation)
  translation = tostring(translation or "")
  if Addon.trim(translation) == "" then return end
  -- "(formal/pl.)" and the like are notes about the gloss, not words to find.
  translation = translation:gsub("%b()", "")
  for sense in translation:gmatch("[^;,/]+") do
    sense = Addon.trim(sense):gsub("^to%s+", "")
    local mark = Addon.utf8Lower(sense)
    if sense ~= "" and not seen[mark] then
      seen[mark] = true
      packed[#packed + 1] = sense
    end
  end
end

-- Alignment lexicons: for a word of the language being learned, the English
-- words translators actually used for it across the game's own quest texts.
-- A dictionary gloss names one or two meanings and a translator picks
-- whichever reads well -- "möchte" is "would like" in the dictionary and
-- "want" in the quest, "Vorbote" is "harbinger" and "herald" -- so a word the
-- gloss does not name used to light nothing at all. Kept apart from the
-- dictionary because it is not a meaning to show anyone: only a list of
-- English stems (EnglishStem) with how often, in percent, each one stood for
-- the word: entries["möchte"] = "want 63 wish 6".
Addon.AlignmentLexicons = Addon.AlignmentLexicons or {}

function Addon.RegisterAlignmentLexicon(locale, providerId, entries)
  if not Addon.SUPPORTED_LOCALES[locale] or type(providerId) ~= "string" or type(entries) ~= "table" then return false end
  if type(Addon.AlignmentLexicons[locale]) ~= "table" then Addon.AlignmentLexicons[locale] = {} end
  Addon.AlignmentLexicons[locale][providerId] = entries
  return true
end

-- Sentence links: for German sentences of the game's own quest texts, the
-- English words a multilingual language model paired with words the glosses and
-- the lexicon leave unlit -- "fabelhafte Schätze" is "great treasures" in that
-- one sentence and in no dictionary. Worked out once, outside the game, for
-- the very sentence pairs MatchEnglishSentence makes; a sentence the pack does
-- not know lights as it always did. entries[SentenceLinkKey(tokens)] =
-- "m n i j i j ...": the sentence's German and English word counts, then
-- German word i -> English token j.
Addon.SentenceLinks = Addon.SentenceLinks or {}

function Addon.RegisterSentenceLinks(locale, providerId, entries)
  if not Addon.SUPPORTED_LOCALES[locale] or type(providerId) ~= "string" or type(entries) ~= "table" then return false end
  if type(Addon.SentenceLinks[locale]) ~= "table" then Addon.SentenceLinks[locale] = {} end
  Addon.SentenceLinks[locale][providerId] = entries
  return true
end

-- The words the key leaves out: the game writes the character's name, class
-- and race where the stored texts say {name}, {class} and {race}.
local cachedClassFn, cachedClassKey
local cachedRaceFn, cachedRaceKey

local function safeUnitWordKey(read)
  if type(read) ~= "function" then return nil end
  local ok, value = pcall(read, "player")
  if ok and type(value) == "string" and value ~= ""
      and not (Addon.IsSecretValue and Addon.IsSecretValue(value)) then
    local key = Addon.wordKey(value)
    if key ~= "" then return key end
  end
  return nil
end

local function characterWords()
  local out = {}
  local name = Addon.PlayerName and Addon.PlayerName()
  if name then out[Addon.wordKey(name)] = true end
  if cachedClassFn ~= UnitClass or not cachedClassKey then
    cachedClassFn = UnitClass
    cachedClassKey = safeUnitWordKey(UnitClass)
  end
  if cachedRaceFn ~= UnitRace or not cachedRaceKey then
    cachedRaceFn = UnitRace
    cachedRaceKey = safeUnitWordKey(UnitRace)
  end
  if cachedClassKey then out[cachedClassKey] = true end
  if cachedRaceKey then out[cachedRaceKey] = true end
  return out
end

-- Two running hashes over the sentence's words, so the key is short. Both stay
-- below 2^53 at every step, where Lua's numbers are still exact, and below 2^31,
-- so %x formats them alike in every client.
function Addon.SentenceLinkKey(tokens)
  local skip = characterWords()
  local h1, h2 = 5381, 7
  for _, token in ipairs(tokens) do
    local key = Addon.wordKey(Addon.cleanWord(token))
    if key ~= "" and not token:find("{", 1, true) and not skip[key] then
      for c = 1, #key do
        local b = key:byte(c)
        h1 = (h1 * 33 + b) % 2147483647
        h2 = (h2 * 131 + b) % 2147483629
      end
      h1 = (h1 * 33 + 32) % 2147483647
      h2 = (h2 * 131 + 32) % 2147483629
    end
  end
  return string.format("%x.%x", h1, h2)
end

local function sentenceLinks(tokens, m, n, locale)
  local registered = Addon.SentenceLinks[locale or Addon.GetTargetLocale()]
  if type(registered) ~= "table" or not next(registered) then return nil end
  local key = Addon.SentenceLinkKey(tokens)
  for _, entries in pairs(registered) do
    local packed = entries[key]
    if type(packed) == "string" then
      local numbers = {}
      for v in packed:gmatch("%d+") do numbers[#numbers + 1] = tonumber(v) end
      -- Same words, same counts: anything else is another sentence after all.
      if numbers[1] == m and numbers[2] == n then
        local out = {}
        for k = 3, #numbers - 1, 2 do out[numbers[k]] = numbers[k + 1] end
        return out
      end
    end
  end
  return nil
end

local function lexiconStems(key, locale)
  local found = {}
  local lexicons = Addon.AlignmentLexicons[locale or Addon.GetTargetLocale()]
  if type(lexicons) ~= "table" then return found end
  for _, entries in pairs(lexicons) do
    local packed = entries[key]
    if type(packed) == "string" then
      for stem, share in packed:gmatch("(%S+)%s+(%d+)") do
        share = tonumber(share) / 100
        if not found[stem] or found[stem] < share then found[stem] = share end
      end
    end
  end
  return found
end

-- Everything that may stand for one word on the English side, strongest first.
-- Every gloss anyone holds for the word counts, not only the one that wins the
-- lookup. GetEffectiveWord answers with the player's own entry whenever they
-- have saved one, which meant that editing the meaning -- rewording it, or
-- adding a single letter -- took the dictionary's wording out of the match and
-- the English word quietly stopped lighting up. An edit may add a way to
-- match; it must never remove one.
local function wordCandidates(deWord, locale)
  local key = Addon.wordKey(deWord)
  local packed, seen = {}, {}
  local own = Addon.GetWordsTable and Addon.GetWordsTable(locale)[key]
  if own then addSenses(packed, seen, own.translation) end
  local dict = Addon.GetDictionaryEntry and Addon.GetDictionaryEntry(key, locale)
  if dict then addSenses(packed, seen, dict.translation) end
  -- A proper noun is spelled the same in both languages and its gloss, when it
  -- has one, is itself: Azshara stays Azshara. Only for a word nobody has
  -- glossed, though: German shares too many spellings with English that mean
  -- something else -- war, will, also, Gift, Kind -- and once the dictionary
  -- has said what one means, its look-alike in the English is a false friend.
  local alike
  if #key >= 3 then
    if #packed == 0 then
      addSenses(packed, seen, deWord)
    elseif not seen[Addon.utf8Lower(Addon.trim(deWord))] then
      -- ...but the look-alike may still be the word: Form is glossed "shape"
      -- and the English says "in the form of". It goes in as the weakest
      -- claim there is, so any real gloss in the sentence takes the English
      -- word first -- and German "Krieg" claims "war" long before German
      -- "war" (was) could.
      alike = key
    end
  end
  local phrases = {}
  for i, sense in ipairs(packed) do
    local words = senseWords(sense)
    if #words > 0 then phrases[#phrases + 1] = { sense = sense, words = words, i = i } end
  end
  table.sort(phrases, function(a, b)
    if #a.words ~= #b.words then return #a.words > #b.words end
    if #a.sense ~= #b.sense then return #a.sense > #b.sense end
    return a.i < b.i
  end)
  return phrases, lexiconStems(key, locale), key, alike
end

local enSideCache, enSideCount = {}, 0

local function englishSide(enSentence)
  local keyStr = tostring(enSentence or "")
  local cached = enSideCache[keyStr]
  if cached then return cached[1], cached[2] end
  local tokens = Addon.FlattenTokens(keyStr)
  local keys, stems = {}, {}
  for i, token in ipairs(tokens) do
    keys[i] = Addon.wordKey(token)
    stems[i] = keys[i] ~= "" and Addon.EnglishStem(keys[i]) or ""
  end
  if enSideCount >= 64 then enSideCache, enSideCount = {}, 0 end
  enSideCache[keyStr] = { keys, stems }
  enSideCount = enSideCount + 1
  return keys, stems
end

-- How strongly position counts. Two words at the same relative place in their
-- sentences keep their whole score; at opposite ends a link keeps about a
-- fifth of it. German puts its verbs last where English does not, so this
-- only decides between rivals -- a gloss match nobody else wants is taken
-- wherever it is.
local DIAGONAL = 1.6
-- A lexicon stem below this, after position, is a guess rather than a link.
local LEXICON_FLOOR = 0.25
-- What a small word gains from sitting next to its neighbour's English.
local NEIGHBOUR = 2

-- Every place the candidates of one word land in the sentence, as
-- { start, len, score }. 1 is the whole of a gloss, 0.8 a gloss one typo away,
-- 0.6 the meaningful word of a longer gloss, 0.5 the same spelling, and a
-- lexicon stem 0.2 to 0.6 by how often translators chose it. Appended to
-- `out` when one is given; `weight` scales the gloss matches.
local function placements(phrases, lexicon, enKeys, enStems, alike, out, weight)
  out, weight = out or {}, weight or 1
  if alike then
    for i = 1, #enKeys do
      if enKeys[i] == alike then out[#out + 1] = { start = i, len = 1, score = 0.5 * weight } end
    end
  end
  for _, phrase in ipairs(phrases) do
    local words = phrase.words
    for i = 1, #enKeys - #words + 1 do
      local exact, near = true, true
      for j, w in ipairs(words) do
        local enKey = enKeys[i + j - 1]
        if not glossKeyMatches(enKey, w, false) then
          exact = false
          if not glossKeyMatches(enKey, w, true) then near = false break end
        end
      end
      if exact then
        out[#out + 1] = { start = i, len = #words, score = (1 + #words / 100) * weight }
      elseif near then
        out[#out + 1] = { start = i, len = #words, score = 0.8 * weight }
      end
    end
    if #words > 1 then
      for _, w in ipairs(words) do
        if not EN_FUNCTION_WORDS[w] and #w >= 3 then
          local stem = Addon.EnglishStem(w)
          for i = 1, #enKeys do
            if enStems[i] == stem then out[#out + 1] = { start = i, len = 1, score = 0.6 * weight } end
          end
        end
      end
    end
  end
  for stem, share in pairs(lexicon) do
    for i = 1, #enKeys do
      if enStems[i] == stem then out[#out + 1] = { start = i, len = 1, score = 0.2 + 0.4 * share } end
    end
  end
  return out
end

local ALONE_BANDS = { { 1, 99 }, { 0.8, 1 }, { 0, 0.8 } }

local function sortInBand(a, b)
  if a.score ~= b.score then return a.score > b.score end
  return a.start < b.start
end

local function sortByStart(a, b) return a.start < b.start end

-- The old way, kept for a caller that has only the word and not the German
-- sentence around it: the occurrence-th place in text order where anything the
-- word may stand for appears. A gloss match first; a near miss only when there
-- is none, and the lexicon only when there is neither.
local function matchWordAlone(enSentence, deWord, occurrence, locale)
  local enKeys, enStems = englishSide(enSentence)
  if #enKeys == 0 then return {} end
  local phrases, lexicon, _, alike = wordCandidates(deWord, locale)
  local found = placements(phrases, lexicon, enKeys, enStems, alike)
  local chosen
  for _, band in ipairs(ALONE_BANDS) do
    local inBand = {}
    for _, hit in ipairs(found) do
      if hit.score >= band[1] and hit.score < band[2] and hit.score >= LEXICON_FLOOR then
        inBand[#inBand + 1] = hit
      end
    end
    table.sort(inBand, sortInBand)
    chosen = {}
    local occupied = {}
    for _, hit in ipairs(inBand) do
      local free = true
      for i = hit.start, hit.start + hit.len - 1 do
        if occupied[i] then free = false end
      end
      if free then
        chosen[#chosen + 1] = hit
        for i = hit.start, hit.start + hit.len - 1 do occupied[i] = true end
      end
    end
    if #chosen > 0 then break end
  end
  table.sort(chosen, sortByStart)
  -- ponytail: occurrence order is only a hint across languages; do not clamp
  -- a missing occurrence to a different word.
  local hit = chosen[occurrence or 1]
  if not hit then return {} end
  local set = {}
  for i = hit.start, hit.start + hit.len - 1 do set[i] = true end
  return set
end

-- Articles, pronouns, prepositions, auxiliaries: every sentence has several
-- and so does its English, and position alone pairs them badly -- "ein
-- Bergbauexperte" is "A mining expert", not the "a" of "take a look" that
-- happens to sit where "ein" sits. They are placed after the words with
-- meaning, beside whichever of their neighbours already has its English.
local SMALL_WORDS = {}
for word in ([[der die das den dem des ein eine einen einem einer eines kein keine keinen keinem keiner
im ins am ans zum zur vom beim aufs in an auf aus bei mit nach von vor zu für über unter durch gegen
ohne um bis seit und oder aber doch denn sondern dass ob wenn als wie weil da damit ich du er sie es wir
ihr mich mir dich dir ihn ihm ihnen uns euch sich man mein meine meinen meinem meiner meines dein deine
deinen deinem deiner sein seine seinen seinem seiner seines ihre ihren ihrem ihrer ihres unser unsere
unseren unserem unserer euer eure euren eurem eurer eures ist sind bin bist seid sei war waren wart hat
habe habt haben hast hatte hatten wird werden wirst werdet wurde wurden worden kann können könnt muss
müssen müsst soll sollen sollt will wollen wollt nicht noch schon nur auch so ja dies diese dieser
diesen diesem dieses]]):gmatch("%S+") do SMALL_WORDS[word] = true end

-- The particles German splits off a verb and sends to the end of the clause.
-- "Kehrt zu Lor'themar zurück" is zurückkehren, return; its first word alone
-- is kehren, sweep, and its last alone is "back". Neither half means what the
-- sentence says, so each half is read as the whole verb.
local SEPARABLE = {}
for word in ([[ab an auf aus bei dar ein fest fort frei her heran herauf heraus herbei herein herüber herum
herunter hervor hin hinab hinauf hinaus hinein hinüber hinunter hinweg hinzu hoch los mit nach nieder vor
voran voraus vorbei vorüber weg weiter wieder zu zurecht zurück zusammen entgegen empor bereit bekannt
kaputt offen fertig heim entlang auseinander teil statt kennen inne]]):gmatch("%S+") do SEPARABLE[word] = true end

-- Never the verb a particle was split from. "die rohe Macht des Chaos aus" is
-- strahlt ... aus, not Macht; "an der Wand an" is not "ander"; "Bitte stattet
-- ihm einen Besuch ab" is stattet ... ab, not Abbitte.
local NOT_A_VERB = {}
for word in ([[der die das den dem des ein eine einen einem einer eines kein keine keinen keinem keiner
ich du er sie es wir ihr mich mir dich dir ihn ihm ihnen uns euch sich man mein meine meinen meinem meiner
meines dein deine deinen deinem deiner sein seine seinen seinem seiner seines ihre ihren ihrem ihrer ihres
unser unsere unseren unserem unserer euer eure euren eurem eurer eures dies diese dieser diesen diesem
dieses im ins am ans zum zur vom beim in an auf aus bei mit nach von vor zu für über unter durch gegen
ohne um bis seit und oder aber doch denn sondern dass ob wenn als wie weil da damit bitte]]):gmatch("%S+") do
  NOT_A_VERB[word] = true
end

local COORDINATORS = { und = true, oder = true, aber = true, sondern = true, denn = true, doch = true }
local CLAUSE_END_QUOTES = { "“", "”", "»", "«" }

local function endsClause(token)
  local bare = token:gsub("[\"'%)%]>]+$", "")
  local b1, b2 = bare:byte(1), bare:byte(#bare)
  if b1 == 194 or b1 == 226 or (b2 and b2 >= 128) then
    for i = 1, #CLAUSE_END_QUOTES do bare = stripMark(bare, CLAUSE_END_QUOTES[i]) end
  end
  return bare:find("[%.,;:!?]$") ~= nil or bare:sub(-3) == ELLIPSIS
end

-- "Spürt die Gnolle auf und tötet sie": a particle also ends its clause where
-- "und", "oder", ... start the next one, which German writes with no comma --
-- unless another particle follows, as in "ab und zu", "auf und ab", "hin und
-- her", which are no verb's halves.
local function beforeCoordinator(tokens, j)
  local nextKey = tokens[j + 1] and Addon.wordKey(tokens[j + 1])
  if not (nextKey and COORDINATORS[nextKey]) then return false end
  local after = tokens[j + 2] and Addon.wordKey(tokens[j + 2])
  return not (after and SEPARABLE[after])
end

-- The second particle of such a pair: "Er geht auf und ab." is not abgehen.
local function closesParticlePair(tokens, j)
  local before = tokens[j - 1] and Addon.wordKey(tokens[j - 1])
  if not (before and COORDINATORS[before]) then return false end
  local first = tokens[j - 2] and Addon.wordKey(tokens[j - 2])
  return (first and SEPARABLE[first]) == true
end

-- Lower case, by the first letter: a capital mid-clause is a noun. ä ö ü are
-- C3 A4, C3 B6, C3 BC; their capitals sit below C3 A0.
local function startsLower(word)
  local a, b = word:byte(1, 2)
  return (a and a >= 97 and a <= 122) or (a == 195 and b and b >= 160) or false
end

-- The dictionary word for particle and verb together: the split form joined
-- up when the dictionary has it ("kehrt" + "zurück" is "zurückkehrt"), or
-- else the particle with the infinitive the verb's own note names -- "hebe",
-- "present tense of heben", with "auf" is aufheben, where the dictionary has
-- no "aufhebe".
local function wholeVerb(particle, key, locale)
  if not Addon.GetDictionaryEntry then return nil end
  if Addon.GetDictionaryEntry(particle .. key, locale) then return particle .. key end
  local entry = Addon.GetDictionaryEntry(key, locale)
  local note = entry and type(entry.note) == "string" and entry.note or ""
  -- Lower-case letters, ä ö ü ß included (C3 A4, C3 B6, C3 BC, C3 9F).
  for lemma in note:gmatch("of ([a-z\195\159\164\182\188]+)") do
    -- Keys write ß as ss: "of reißen" with "auf" is aufreissen.
    lemma = lemma:gsub("\195\159", "ss")
    if lemma:sub(-1) == "n" and Addon.GetDictionaryEntry(particle .. lemma, locale) then
      return particle .. lemma
    end
  end
  return nil
end

-- Adverbs ending in -t that may open a coordinated clause without being its
-- verb: "und nicht ... an", "und jetzt ... los".
local NOT_OWN_VERB = {}
for word in ([[nicht jetzt gut selbst erst zuerst sofort bereits längst meist zumindest fast sonst oft
recht weit leicht bestimmt zuletzt nebst samt bisher]]):gmatch("%S+") do NOT_OWN_VERB[word] = true end

-- "Geht nach Morgenluft und klärt ... auf": the clause after und/oder starts
-- with its own finite verb, so the particle is not borrowed by an earlier
-- one (that made aufgeht). Not when that word stands right before the
-- particle ("sieht verwirrt und verängstigt aus") or is an adverb.
local function ownVerb(tokens, s, j)
  if s + 1 >= j then return false end
  local before = tokens[s - 1] and Addon.wordKey(tokens[s - 1])
  if before ~= "und" and before ~= "oder" then return false end
  local word = Addon.cleanWord(tokens[s])
  local key = Addon.wordKey(word)
  return #key >= 3 and startsLower(word) and key:sub(-1) == "t" and not NOT_A_VERB[key]
    and not SEPARABLE[key] and not NOT_OWN_VERB[key]
end

-- Which tokens of a German sentence are the two halves of one split verb.
-- A particle counts only where German puts it -- last in its clause, written
-- small -- and only when the dictionary knows particle and verb as one word,
-- which is what keeps "Zeigt mir den Weg." and "Was ist los?" from pairing:
-- there is no "wegzeigt" and no "losist". The verb is looked for from the
-- start of the nearest coordinated clause, where German keeps it: "Tötet
-- zwölf und kehrt dann zurück" pairs zurück with kehrt, not with Tötet.
-- Returns token index -> { verb, particle, key } for both halves, and the
-- tokens (FlattenTokens) the indexes count.
function Addon.SeparableVerbPairs(sentence, locale)
  local tokens = Addon.FlattenTokens(sentence)
  local found = {}
  local clauseStart = 1
  for j, token in ipairs(tokens) do
    local word = Addon.cleanWord(token)
    local particle = Addon.wordKey(word)
    if SEPARABLE[particle] and startsLower(word) and j > clauseStart
      and (endsClause(token) or j == #tokens or beforeCoordinator(tokens, j))
      and not closesParticlePair(tokens, j) then
      local starts = { clauseStart }
      for i = clauseStart + 1, j - 1 do
        if COORDINATORS[Addon.wordKey(tokens[i])] then starts[#starts + 1] = i + 1 end
      end
      local pair
      for s = #starts, 1, -1 do
        for i = starts[s], j - 1 do
          local verb = Addon.cleanWord(tokens[i])
          local key = Addon.wordKey(verb)
          local whole = key ~= "" and not NOT_A_VERB[key] and (startsLower(verb) or i == clauseStart)
            and wholeVerb(particle, key, locale)
          if whole then
            pair = { verb = i, particle = j, key = whole }
            break
          end
        end
        if pair then break end
        if s > 1 and ownVerb(tokens, starts[s], j) then break end
      end
      if pair then found[pair.verb], found[pair.particle] = pair, pair end
    end
    if endsClause(token) then clauseStart = j + 1 end
  end
  return found, tokens
end

local function betterClaim(a, sa, b, sb)
  if sa ~= sb then return sa > sb end
  if a.len ~= b.len then return a.len > b.len end
  if a.de ~= b.de then return a.de < b.de end
  return a.start < b.start
end

local function sortFirstClaims(a, b)
  return betterClaim(a, a.score, b, b.score)
end

-- The whole German sentence against the whole English one. Every German word
-- puts in its claims -- the gloss, the near miss, the lexicon -- and the
-- strongest claim anywhere in the sentence is settled first, so an English
-- word goes to the German word that has the best case for it and is then no
-- longer available. Asking about one word alone had each word take the first
-- English word its gloss named: "nach", glossed "to", took the "to" of "Go to
-- the village" two clauses away, and "Übels" ("evil") took the "evil" that
-- translates "das Böse" because the dictionary says "wicked" for that one.
local function alignSentence(deSentence, enSentence, locale)
  local enKeys, enStems = englishSide(enSentence)
  local split, tokens = Addon.SeparableVerbPairs(deSentence, locale)
  local deWords, wordOfToken, tokenOfWord = {}, {}, {}
  for t, token in ipairs(tokens) do
    local word = Addon.cleanWord(token)
    if word ~= "" then
      deWords[#deWords + 1] = word
      wordOfToken[t], tokenOfWord[#deWords] = #deWords, t
    end
  end
  local m, n = #deWords, #enKeys
  local first, second = {}, {}
  local keys, follows, wholeOf = {}, {}, {}
  for i, word in ipairs(deWords) do
    local pair = split[tokenOfWord[i]]
    local phrases, lexicon, key, alike = wordCandidates(word, locale)
    keys[i] = key
    local hits
    if pair and pair.particle == tokenOfWord[i] then
      -- The particle has no English of its own: it lights whatever its verb does.
      follows[i] = wordOfToken[pair.verb]
      hits = {}
    elseif pair then
      -- The verb is read as the whole verb; its own gloss stays in, weaker, in
      -- case the dictionary's one word was a coincidence.
      local whole, wholeLexicon = wordCandidates(pair.key, locale)
      wholeOf[i] = whole
      for stem, share in pairs(lexicon) do
        if not wholeLexicon[stem] or wholeLexicon[stem] < share then wholeLexicon[stem] = share end
      end
      hits = placements(whole, wholeLexicon, enKeys, enStems, nil)
      placements(phrases, {}, enKeys, enStems, alike, hits, 0.75)
    else
      hits = placements(phrases, lexicon, enKeys, enStems, alike)
    end
    local here = (i - 0.5) / m
    for _, hit in ipairs(hits) do
      local from, to = (hit.start - 0.5) / n, (hit.start + hit.len - 1.5) / n
      local distance = here < from and from - here or here > to and here - to or 0
      local score = hit.score * math.exp(-DIAGONAL * distance)
      local small = SMALL_WORDS[key] and not pair
      -- A small word's lexicon claim may still be lifted over the floor by
      -- its neighbour, so it is judged after that, below.
      if hit.score >= 0.5 or score * (small and NEIGHBOUR or 1) >= LEXICON_FLOOR then
        local claim = { de = i, start = hit.start, len = hit.len, score = score, base = hit.score }
        local round = small and second or first
        round[#round + 1] = claim
      end
    end
  end
  -- An English contraction is two words in one: "I've" is "ich" and "habe",
  -- so it may be claimed twice. Not "'s", which is as often a possessive.
  local room = {}
  for j, key in ipairs(enKeys) do
    room[j] = (key:find("'ve$") or key:find("'m$") or key:find("'re$") or key:find("'ll$")
      or key:find("'d$") or key:find("n't$")) and 2 or 1
  end
  local links, taken = {}, {}
  local function free(claim)
    if links[claim.de] then return false end
    for i = claim.start, claim.start + claim.len - 1 do
      if (taken[i] or 0) >= room[i] then return false end
    end
    return true
  end
  local function take(claim)
    links[claim.de] = claim
    for i = claim.start, claim.start + claim.len - 1 do taken[i] = (taken[i] or 0) + 1 end
  end
  table.sort(first, sortFirstClaims)
  for _, claim in ipairs(first) do
    if free(claim) then take(claim) end
  end
  -- The small words one at a time, each time the best case given what is
  -- already placed: "in der Zitadelle" places "der" beside "Citadel" first,
  -- and "in" then finds "der" placed right after it.
  while true do
    local best, bestScore
    for _, claim in ipairs(second) do
      if free(claim) then
        local score = claim.score
        local before, after = links[claim.de - 1], links[claim.de + 1]
        if (after and after.start == claim.start + claim.len)
          or (before and before.start + before.len == claim.start) then
          score = score * NEIGHBOUR
        end
        if (claim.base >= 0.5 or score >= LEXICON_FLOOR)
          and (not best or betterClaim(claim, score, best, bestScore)) then
          best, bestScore = claim, score
        end
      end
    end
    if not best then break end
    take(best)
  end
  -- Last, the sentence links: only for a word still unlit and only onto an
  -- English word nobody holds, so they add to the glosses and never overrule
  -- one. A particle stays with its verb.
  local known = sentenceLinks(tokens, m, n, locale)
  if known then
    for i, j in pairs(known) do
      local claim = { de = i, start = j, len = 1, score = 0, base = 0 }
      if not follows[i] and room[j] and free(claim) then take(claim) end
    end
  end
  -- The particle takes the rest of the whole verb's gloss when the English
  -- split it too -- "bringt die Flaschen zurück" is "bring the bottles back"
  -- -- and otherwise its verb's English. Either half then lights both.
  local partner = {}
  for i, verb in pairs(follows) do
    local link = links[verb]
    if link then
      local rest
      for _, phrase in ipairs(wholeOf[verb] or {}) do
        local stems, covered = {}, false
        for k, w in ipairs(phrase.words) do
          stems[k] = Addon.EnglishStem(w)
          for j = link.start, link.start + link.len - 1 do
            if enStems[j] == stems[k] then covered = true end
          end
        end
        if covered and #stems > 1 then
          for _, stem in ipairs(stems) do
            for j = link.start + link.len, math.min(n, link.start + link.len + 6) do
              if not taken[j] and enStems[j] == stem then rest = { start = j, len = 1 } break end
            end
            if rest then break end
          end
        end
        if rest then break end
      end
      if rest then taken[rest.start] = 1 end
      links[i] = rest or link
      partner[i], partner[verb] = verb, i
    end
  end
  return links, keys, partner
end
-- For the tool that builds sentence links outside the game.
Addon.AlignSentence = alignSentence

-- deSentence is optional and is what makes the answer good: with it the word
-- is placed among all its neighbours (alignSentence); without it -- a caller
-- written before it existed -- the word is matched on its own as it always was.
function Addon.MatchEnglishTokenIndexes(enSentence, deWord, occurrence, locale, deSentence)
  if not tostring(enSentence or ""):find("%S") then return {} end
  if deSentence and Addon.trim(deSentence) ~= "" then
    local links, keys, partner = alignSentence(deSentence, enSentence, locale)
    local want, seen = Addon.wordKey(deWord), 0
    for i, key in ipairs(keys) do
      if key == want then
        seen = seen + 1
        if seen == (occurrence or 1) then
          local set = {}
          local link = links[i]
          if link then
            for j = link.start, link.start + link.len - 1 do set[j] = true end
          end
          local mate = partner[i]
          if mate then
            local mateLink = links[mate]
            if mateLink then
              for j = mateLink.start, mateLink.start + mateLink.len - 1 do set[j] = true end
            end
          end
          return set
        end
      end
    end
    -- The word is not in that sentence (a caller's sentence and word
    -- disagree): fall through to the word on its own.
  end
  return matchWordAlone(enSentence, deWord, occurrence, locale)
end

local CLEAN_MARKS = { "„", "“", "”", "‚", "‘", "’", "«", "»", "…", "–", "—", "¿", "¡" }

function Addon.cleanWord(token)
  local word = Addon.trim(token):gsub("^[%p]+", ""):gsub("[%p]+$", "")
  local b1, b2 = word:byte(1), word:byte(#word)
  if b1 == 194 or b1 == 226 or (b2 and b2 >= 128) then
    for i = 1, #CLEAN_MARKS do
      word = stripMark(word, CLEAN_MARKS[i])
    end
  end
  return Addon.trim(word)
end

-- strlower only knows ASCII, so it leaves À Ä É Ñ Ü and the rest of the accented
-- capitals untouched. Dictionary keys are folded with full Unicode rules, so an
-- unfolded capital never matches and the word also gets its own list entry.
-- Latin-1 Supplement capitals are C3 80..9E and lowercase to the same byte + 0x20;
-- C3 97 in that range is the multiplication sign, not a letter.
local LATIN1_LOWER = {}
for code = 0x80, 0x9E do
  if code ~= 0x97 then
    LATIN1_LOWER["\195" .. string.char(code)] = "\195" .. string.char(code + 0x20)
  end
end

local LATIN_EXTRA_LOWER = {
  ["Œ"] = "œ", ["Ÿ"] = "ÿ", ["Š"] = "š", ["Ž"] = "ž", ["Đ"] = "đ",
}

function Addon.utf8Lower(text)
  text = tostring(text or "")
  if not text:find("[\128-\255]") then return strlower(text) end
  -- wordKey folds these to ss before lowercasing; search/sort go through here
  -- alone, so without this "strasse" never finds Straße.
  if text:find("\225\186\158", 1, true) then text = text:gsub("ẞ", "ss") end
  if text:find("\195\159", 1, true) then text = text:gsub("ß", "ss") end
  if text:find("\195", 1, true) then
    text = text:gsub("\195[\128-\158]", LATIN1_LOWER)
  end
  if text:find("[\196\197]") then
    for upper, lower in pairs(LATIN_EXTRA_LOWER) do
      text = text:gsub(upper, lower)
    end
  end
  return strlower(text)
end

function Addon.wordKey(word)
  return Addon.utf8Lower(Addon.cleanWord(word))
end

local function encode(value)
  -- Parenthesised: gsub also returns a replacement count, and an unparenthesised
  -- call in the last slot of a table constructor would append it as a field.
  return (tostring(value or ""):gsub("([^A-Za-z0-9_.~%-])", function(byte)
    return string.format("%%%02X", string.byte(byte))
  end))
end

function Addon.ensureHeadwordDefaults(entry, now)
  if entry.status == nil then entry.status = "learning" end
  if entry.statusChangedAt == nil then entry.statusChangedAt = entry.updatedAt or now end
  if entry.translation == nil then entry.translation = "" end
  if entry.note == nil then entry.note = "" end
  if entry.noteUpdatedAt == nil then entry.noteUpdatedAt = 0 end
  if entry.encounteredQuests == nil then entry.encounteredQuests = {} end
  if entry.encounterCount == nil then entry.encounterCount = 0 end
  if entry.firstSeenAt == nil then entry.firstSeenAt = entry.updatedAt or now end
end

-- The export is a string for the saved-variables file and nothing in the game reads
-- it, so it only has to be right when the client writes that file, which happens at
-- logout and at /reload. Building it is the dearest thing this addon does (every
-- saved word sorted, five gsub callbacks per word: about 90 ms and 3 MB of garbage
-- for 2,800 words), and it used to run at every login and whenever reading a quest
-- recorded a new encounter. Now rebuildExport only marks it out of date, which is
-- free, and PLAYER_LOGOUT builds it once.
local exportStale = false

function Addon.rebuildExport()
  exportStale = true
end

function Addon.flushExport()
  if not exportStale then return end
  exportStale = false
  local words = Addon.GetWordsTable()
  local keys = {}
  for key in pairs(words) do keys[#keys + 1] = key end
  table.sort(keys)
  local rows = {}
  for _, key in ipairs(keys) do
    local item = words[key]
    rows[#rows + 1] = table.concat({
      encode(item.word),
      item.status or "new",
      tostring(item.statusChangedAt or item.updatedAt or 0),
      tostring(item.updatedAt or 0),
      encode(item.translation),
      encode(item.note),
      tostring(item.noteUpdatedAt or item.updatedAt or 0),
      encode(item.context),
      encode(item.questId),
      encode(item.questTitle),
      tostring(item.firstSeenAt or item.updatedAt or 0),
      tostring(item.lastSeenAt or item.updatedAt or 0),
      tostring(item.encounterCount or 0),
    }, ",")
  end
  WordHunterWoWExport = "WHW3|" .. table.concat(rows, ";")
  local target = Addon.GetTargetLocale()
  WordHunterWoWLanguage = Addon.WH_LANGUAGE_MAP[target] or target
end

-- A frame of its own rather than a line in the handler in Init.lua, so that the
-- export is written whatever else that handler does or fails to do at logout.
if type(CreateFrame) == "function" then
  local exportFlusher = CreateFrame("Frame")
  exportFlusher:RegisterEvent("PLAYER_LOGOUT")
  exportFlusher:SetScript("OnEvent", function() Addon.flushExport() end)
end

function Addon.initializeDatabase()
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  -- Only for the migration below to read; a fresh install does not get one, and
  -- it is dropped once the migration has had its look.
  local legacyWords = type(WordHunterWoWDB.words) == "table" and WordHunterWoWDB.words or nil
  if type(WordHunterWoWDB.wordsByLocale) ~= "table" then WordHunterWoWDB.wordsByLocale = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  if type(WordHunterWoWDB.settings.frames) ~= "table" then WordHunterWoWDB.settings.frames = {} end
  if not Addon.BACKGROUNDS[WordHunterWoWDB.settings.background] then
    WordHunterWoWDB.settings.background = Addon.DefaultBackgroundStyle()
  end
  if type(WordHunterWoWDB.settings.opacity) ~= "number" or WordHunterWoWDB.settings.opacity < 0 or WordHunterWoWDB.settings.opacity > 1.0 then
    WordHunterWoWDB.settings.opacity = 1.0
  end
  for _, key in ipairs(Addon.TEXT_SCALE_KEYS) do
    local v = WordHunterWoWDB.settings[key]
    if type(v) ~= "number" or v < TEXT_SCALE_MIN or v > TEXT_SCALE_MAX then
      WordHunterWoWDB.settings[key] = 1.0
    end
  end
  if WordHunterWoWDB.settings.integratedLayout == nil then
    WordHunterWoWDB.settings.integratedLayout = true
  end
  if not Addon.SUPPORTED_LOCALES[WordHunterWoWDB.settings.targetLocale] then
    local client = Addon.TextLocale()
    if Addon.SUPPORTED_LOCALES[client] then
      WordHunterWoWDB.settings.targetLocale = client
    else
      WordHunterWoWDB.settings.targetLocale = "deDE"
    end
  end
  -- A stored language other than the one the quest text is in cannot work:
  -- every word on screen is looked up in another language's dictionary and none
  -- is found. The previous default wrote exactly that on the Forever beta
  -- (enUS over German text), and a profile keeps what it was given, so it is
  -- put right here rather than left for the player to find /whw lang. Only when
  -- the game names its text language; enUS and enGB, or esES and esMX, count as
  -- the same language and are left alone. A language the player picked in the
  -- Learning tab or with /whw lang is theirs: it stays, and the load message
  -- says which text language it needs.
  local named = Addon.NamedTextLocale()
  local stored = WordHunterWoWDB.settings.targetLocale
  if named and not WordHunterWoWDB.settings.targetLocaleChosen
      and Addon.WH_LANGUAGE_MAP[named] ~= Addon.WH_LANGUAGE_MAP[stored] then
    WordHunterWoWDB.settings.targetLocale = named
  end
  if (WordHunterWoWDB.version or 0) < 8 then
    local hasPartitioned = false
    for _, tbl in pairs(WordHunterWoWDB.wordsByLocale) do
      if next(tbl) ~= nil then hasPartitioned = true; break end
    end
    if not hasPartitioned and legacyWords and next(legacyWords) ~= nil then
      local target = WordHunterWoWDB.settings.targetLocale
      if not WordHunterWoWDB.wordsByLocale[target] then WordHunterWoWDB.wordsByLocale[target] = {} end
      for k, v in pairs(legacyWords) do
        if type(v) == "table" then
          -- Copied by key rather than only when a .word field is present. The
          -- word is the key for every entry this addon writes, so requiring the
          -- field dropped hand-edited rows for no reason -- and then deleted
          -- the source anyway. The entry is moved as it stands so its encounter
          -- record travels with it; only the one missing field is filled in.
          if v.word == nil then v.word = k end
          WordHunterWoWDB.wordsByLocale[target][k] = v
        end
      end
    end
  end
  if (WordHunterWoWDB.version or 0) < 9 then
    local words = WordHunterWoWDB.wordsByLocale.deDE
    if type(words) == "table" then
      local migrations = {}
      for key, entry in pairs(words) do
        local normalized = strlower(tostring(key)):gsub("ẞ", "SS"):gsub("ß", "ss")
        if normalized ~= key then migrations[#migrations + 1] = { key, normalized, entry } end
      end
      for _, migration in ipairs(migrations) do
        local oldKey, newKey, entry = migration[1], migration[2], migration[3]
        local existing = words[newKey]
        -- Merged rather than dropped. Two keys can fold together -- "HUND" and
        -- "hund" -- and this used to keep whichever landed first and throw the
        -- other away with its status, its note and its translation, which is
        -- the player's own work. The version 10 block just below already merges
        -- the same collision, so this one was destroying the data before the
        -- merge that would have saved it ever ran.
        if not existing then
          words[newKey] = entry
        elseif type(existing) == "table" and type(entry) == "table" then
          if (existing.status == nil or existing.status == "new") and entry.status then
            existing.status = entry.status
          end
          if (existing.note == nil or existing.note == "") and entry.note then
            existing.note = entry.note
          end
          if (existing.translation == nil or existing.translation == "") and entry.translation then
            existing.translation = entry.translation
          end
        end
        words[oldKey] = nil
      end
    end
  end
  if (WordHunterWoWDB.version or 0) < 10 then
    -- Keys written before the Unicode fold kept their accented capitals, so
    -- "Überfall" and "überfall" were two entries and only the second matched the
    -- dictionary. Re-key every locale and merge the pairs back together.
    for _, words in pairs(WordHunterWoWDB.wordsByLocale) do
      if type(words) == "table" then
        local migrations = {}
        for key, entry in pairs(words) do
          local normalized = Addon.wordKey(key)
          if normalized ~= "" and normalized ~= key then
            migrations[#migrations + 1] = { key, normalized, entry }
          end
        end
        for _, migration in ipairs(migrations) do
          local oldKey, newKey, entry = migration[1], migration[2], migration[3]
          local existing = words[newKey]
          if not existing then
            words[newKey] = entry
          elseif type(existing) == "table" and type(entry) == "table" then
            -- Keep whichever side the player actually touched.
            if (existing.status == nil or existing.status == "new") and entry.status then
              existing.status = entry.status
            end
            if (existing.note == nil or existing.note == "") and entry.note then
              existing.note = entry.note
            end
            if (existing.translation == nil or existing.translation == "") and entry.translation then
              existing.translation = entry.translation
            end
          end
          words[oldKey] = nil
        end
      end
    end
  end
  if (WordHunterWoWDB.version or 0) < 11 and Addon.Compat and Addon.Compat.IsClassic() then
    -- Earlier builds stamped "midnight" into the settings the first time they
    -- ran, before this addon had a Classic default at all. On a Classic client
    -- that value is the stamp far more often than it is a choice, so clearing
    -- it once lets the Classic default reach the player it was written for --
    -- at the cost of also clearing a midnight somebody on Classic picked on
    -- purpose before 1.20. That trade is accepted and pinned in
    -- tests/background-default.test.lua, which also pins the two things that
    -- make it safe: it happens only below version 11, so a choice made after
    -- the update is never touched again, and it does not run on Retail, where
    -- midnight was both the stamp and a style worth choosing.
    --
    -- (An earlier comment here said the addon had never been released for
    -- Classic, which is not true of this release -- it ships
    -- WordHunterWoW_Vanilla.toc and WordHunterWoW_Camelot.toc -- and
    -- Compat.IsClassic() covers Season of Discovery and Forever as well as
    -- Era. The migration is one-shot and has already run for every profile
    -- still on version 11 or older, so what it says matters less than what it
    -- does.)
    if WordHunterWoWDB.settings.background == "midnight" then
      WordHunterWoWDB.settings.background = Addon.DefaultBackgroundStyle()
    end
  end
  if (WordHunterWoWDB.version or 0) < 12 then
    -- Before 1.20 an opaque reading surface lay under the text whatever the
    -- slider said, so a stored value never meant see-through text. Carried
    -- over, a 30% from then would fade the text background to 30% now.
    WordHunterWoWDB.settings.opacity = 1.0
  end
  Addon.GetWordsTable()
  -- Reset legacy auto-open once; choices made in Settings after this update persist.
  if (WordHunterWoWDB.version or 0) < 13 then
    WordHunterWoWDB.settings.questLogAutoOpen = nil
  end
  WordHunterWoWDB.version = 13
  -- The legacy `words` key was an alias of the active locale's table: one table
  -- in memory, but the saved-variables writer does not preserve identity, so
  -- every word and its whole encounter set was written out twice. Cleared
  -- whether or not the migration above ran, which is the point -- when it did
  -- not run it is because the alias is already carried by wordsByLocale, and
  -- keeping it would put every word back on disk twice. Nothing has read it
  -- since that migration.
  WordHunterWoWDB.words = nil
  Addon.rebuildExport()
end

Addon.LAYOUT_DEFAULTS = {
  npc = {
    panel = { point = "LEFT", relPoint = "LEFT", x = 420, y = 40, w = 720, h = 500 },
    list = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -16, y = -36, w = 420, h = 520 },
    quests = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -16, y = -36, w = 560, h = 460 },
    stats = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -448, y = -36, w = 460, h = 560 },
    editor = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -448, y = -448, w = 430, h = 450 },
    settings = { point = "CENTER", relPoint = "CENTER", x = 0, y = 0, w = 860, h = 580 },
  },
  questlog = {
    panel = { point = "RIGHT", relPoint = "RIGHT", x = -20, y = 40, w = 680, h = 500 },
    list = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -16, y = -36, w = 420, h = 500 },
    quests = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 16, y = -36, w = 560, h = 460 },
    stats = { point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -16, y = 90, w = 460, h = 560 },
    editor = { point = "CENTER", relPoint = "CENTER", x = 180, y = 50, w = 430, h = 450 },
    settings = { point = "CENTER", relPoint = "CENTER", x = 0, y = 0, w = 860, h = 580 },
  },
  -- Reading mode. Centred and much larger, because the point of it is the text.
  --
  -- 980 wide is not "as wide as it fits": a line of prose past about ninety
  -- characters is measurably harder to come back to at the start of, which is
  -- the one thing a learner does constantly. At the panel's own font that
  -- lands near this, and the English column takes half of it when it is on.
  --
  -- The other windows keep sizes close to their ordinary ones and move out of
  -- the middle. They are still reachable -- reading mode dims the game, it does
  -- not take the addon away -- but nothing about reading wants them centred.
  reading = {
    panel = { point = "CENTER", relPoint = "CENTER", x = 0, y = 20, w = 980, h = 660 },
    list = { point = "TOPRIGHT", relPoint = "TOPRIGHT", x = -16, y = -36, w = 420, h = 520 },
    quests = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 16, y = -36, w = 560, h = 460 },
    stats = { point = "TOPLEFT", relPoint = "TOPLEFT", x = 16, y = -36, w = 460, h = 560 },
    editor = { point = "BOTTOMRIGHT", relPoint = "BOTTOMRIGHT", x = -16, y = 16, w = 430, h = 450 },
    -- The settings window is the same in every context: it is opened on
    -- purpose, and centred is where a window opened on purpose belongs.
    settings = { point = "CENTER", relPoint = "CENTER", x = 0, y = 0, w = 860, h = 580 },
  },
}

function Addon.GetLayoutContext()
  -- Reading mode first, because it is a choice and the others are observations.
  -- It is a layout context rather than a size the panel is pushed to, so the
  -- big geometry is remembered under its own key and the panel a player dragged
  -- to the corner of their screen is still there when they come back out. The
  -- alternative -- resizing the existing frame -- walks into the fault
  -- SaveFramePosition already has a name for: the size is stored on the way
  -- past, so every session would hand the player a slightly larger window than
  -- the last one.
  if Addon.GetReadingMode and Addon.GetReadingMode() then return "reading" end
  local Compat = Addon.Compat
  if Compat and Compat.NpcQuestFrameShown and Compat.NpcQuestFrameShown() then return "npc" end
  if Compat and Compat.QuestLogShown and Compat.QuestLogShown() then return "questlog" end
  if QuestFrame and QuestFrame:IsShown() then return "npc" end
  if WorldMapFrame and WorldMapFrame:IsShown() then return "questlog" end
  return "npc"
end

-- Reading mode: the panel large and centred, the game behind it dimmed, and
-- nothing else moved.
--
-- For somebody reading a foreign language rather than scanning an objective.
-- The quest panel's ordinary size is chosen to sit beside the game; a learner
-- reading three paragraphs wants the paragraphs and not the game, and turning
-- the text size up does not give that -- it gives the same narrow column with
-- bigger letters in it, which is worse.
--
-- What it does NOT do is hide the interface. UIParent:Hide() is how this is
-- usually done and it takes every other addon down with it, cannot be undone
-- while a dialog is open, and on Classic leaves the player unable to reach the
-- quest's own accept button. A dimmer behind the panel gets the same attention
-- for none of that. The dimmer sits below the UI so quest windows stay bright
-- and keep their native rendering and input layers.
function Addon.GetReadingMode()
  local v = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.readingMode
  return v and true or false
end

function Addon.SetReadingMode(value)
  if type(WordHunterWoWDB) ~= "table" then WordHunterWoWDB = {} end
  if type(WordHunterWoWDB.settings) ~= "table" then WordHunterWoWDB.settings = {} end
  value = not not value
  if WordHunterWoWDB.settings.readingMode == value then return end
  WordHunterWoWDB.settings.readingMode = value
  -- The context has changed under every window, so each one is put back where
  -- that context remembers it. Only the panel actually moves today; the others
  -- are placed so a later default for them lands without a second code path.
  if Addon.panel then Addon.PlaceFrame(Addon.panel, "panel") end
  if Addon.ApplyReadingDim then Addon.ApplyReadingDim() end
  -- After the move, not before: the words are laid out against the panel's
  -- width, and re-flowing them at the old one would wrap every line twice.
  if Addon.RelayoutPanel then Addon.RelayoutPanel() end
  if Addon.settingsPanel and Addon.settingsPanel.refresh then Addon.settingsPanel.refresh() end
end

function Addon.ToggleReadingMode()
  Addon.SetReadingMode(not Addon.GetReadingMode())
  return Addon.GetReadingMode()
end

-- How dark the game goes behind the panel. Not black: the quest giver, the
-- accept button and the player's own bars stay legible, which is the whole
-- difference between dimming the game and hiding it.
local READING_DIM = 0.55

-- The dimmer itself, made on first use and kept.
--
-- Dim below the UI so the buffered world map keeps its native child layers.
function Addon.ApplyReadingDim()
  -- Both, not just the setting. Reading mode says how a quest should be shown
  -- when there is one; on its own it is not a thing to look at. Dimming the
  -- moment it was switched on -- before the player had spoken to anybody --
  -- darkened the whole game for a panel that was not there, which is what it
  -- did first and is not what "reading mode" means to somebody standing in a
  -- town.
  local on = Addon.GetReadingMode and Addon.GetReadingMode()
    and Addon.panel and Addon.panel:IsShown() and true or false
  local dim = Addon.readingDim
  if not dim then
    if not on then return end
    dim = CreateFrame("Frame", "WordHunterWoWReadingDim", UIParent)
    Addon.readingDim = dim
    dim:SetFrameStrata("BACKGROUND")
    dim:SetFrameLevel(0)
    dim:SetAllPoints(UIParent)
    dim:EnableMouse(false)
    local wash = dim:CreateTexture(nil, "BACKGROUND")
    wash:SetAllPoints(dim)
    if wash.SetColorTexture then
      wash:SetColorTexture(0, 0, 0, READING_DIM)
    else
      -- Classic Era's name for the same call.
      wash:SetTexture(0, 0, 0, READING_DIM)
    end
    dim.wash = wash
  end
  if on then dim:Show() else dim:Hide() end
end

function Addon.LayoutKey(base)
  return tostring(base or "panel") .. ":" .. Addon.GetLayoutContext()
end

function Addon.PlaceFrame(frame, baseKey)
  if not frame then return end
  local def = Addon.LAYOUT_DEFAULTS[Addon.GetLayoutContext()][baseKey]
  if not def then return end
  Addon.RestoreFramePosition(frame, Addon.LayoutKey(baseKey), def.point, def.x, def.y, def.w, def.h)
end

function Addon.SaveFramePosition(frame, key)
  if not frame or not key then return end
  if not WordHunterWoWDB or not WordHunterWoWDB.settings then return end
  if not WordHunterWoWDB.settings.frames then WordHunterWoWDB.settings.frames = {} end
  local point, _, relPoint, x, y = frame:GetPoint(1)
  if not point then return end
  local w, h = frame:GetSize()
  -- Updated in place rather than replaced. The entry also carries whether the
  -- player picked this size by hand, and rebuilding the table dropped that
  -- every time the window was moved.
  local entry = WordHunterWoWDB.settings.frames[key]
  if type(entry) ~= "table" then
    entry = {}
    WordHunterWoWDB.settings.frames[key] = entry
  end
  entry.point, entry.relPoint, entry.x, entry.y = point, relPoint, x, y
  entry.w, entry.h = w, h
end

local ANCHORS = {
  TOPLEFT = true, TOP = true, TOPRIGHT = true, LEFT = true, CENTER = true,
  RIGHT = true, BOTTOMLEFT = true, BOTTOM = true, BOTTOMRIGHT = true,
}

-- Sizes a window can actually be dragged back from. A saved 1x1 is as
-- unrecoverable as a saved 6000x6000.
local MIN_SAVED_SIZE, MAX_SAVED_SIZE = 80, 4000

local function usableFrameData(data)
  if type(data) ~= "table" then return false end
  if not ANCHORS[data.point] then return false end
  if data.relPoint ~= nil and not ANCHORS[data.relPoint] then return false end
  if type(data.x) ~= "number" or type(data.y) ~= "number" then return false end
  if type(data.w) ~= "number" or type(data.h) ~= "number" then return false end
  if data.w < MIN_SAVED_SIZE or data.h < MIN_SAVED_SIZE then return false end
  if data.w > MAX_SAVED_SIZE or data.h > MAX_SAVED_SIZE then return false end
  return true
end

-- Puts every window back where it started. Reachable as /whw reset, because a
-- window dragged off the edge of the screen cannot be dragged back, and neither
-- can one saved at its minimum size on a client with no resize bounds.
function Addon.ResetLayout()
  if WordHunterWoWDB and WordHunterWoWDB.settings then
    WordHunterWoWDB.settings.frames = {}
  end
  for _, entry in pairs({
    { frame = Addon.panel, key = "panel" },
    { frame = Addon.editor, key = "editor" },
    { frame = Addon.listFrame, key = "list" },
    { frame = Addon.statsFrame, key = "stats" },
    { frame = Addon.questsFrame, key = "quests" },
    { frame = Addon.enPanel, key = "enPanel" },
    { frame = Addon.settingsPanel, key = "settings" },
  }) do
    if entry.frame then Addon.PlaceFrame(entry.frame, entry.key) end
  end
  if print then print("|cff59aefaWordHunterWoW:|r window positions and sizes reset") end
end

local function setBoundedSize(frame, width, height)
  local bounds = rawget(frame, "whwResizeBounds")
  if bounds then
    width = math.max(bounds[1], math.min(width, bounds[3] or width))
    height = math.max(bounds[2], math.min(height, bounds[4] or height))
  end
  frame:SetSize(width, height)
end

function Addon.RestoreFramePosition(frame, key, defaultPoint, defaultX, defaultY, defaultW, defaultH)
  local data = WordHunterWoWDB and WordHunterWoWDB.settings and WordHunterWoWDB.settings.frames and WordHunterWoWDB.settings.frames[key]
  -- Checked for shape, not just presence. These values are restored while the
  -- addon is loading, so a bad one does not merely misplace a window: SetPoint
  -- throws, ADDON_LOADED dies with it, and the editor, the quest hooks and the
  -- settings panel are never built. The addon is gone for the session, and the
  -- only recovery would be deleting the saved file -- which takes the player's
  -- whole word list with it.
  if usableFrameData(data) then
    frame:ClearAllPoints()
    frame:SetPoint(data.point, UIParent, data.relPoint or data.point, data.x, data.y)
    setBoundedSize(frame, data.w, data.h)
    return true
  end
  if defaultPoint then
    frame:ClearAllPoints()
    frame:SetPoint(defaultPoint, UIParent, defaultPoint, defaultX or 0, defaultY or 0)
  end
  if defaultW and defaultH then
    setBoundedSize(frame, defaultW, defaultH)
  end
  return false
end

function Addon.MakeResizable(frame, key, minW, minH, maxW, maxH)
  if not frame then return end
  frame.whwResizeBounds = { minW, minH, maxW, maxH }
  frame:SetResizable(true)
  if frame.SetResizeBounds then
    frame:SetResizeBounds(minW, minH, maxW, maxH)
  else
    -- Classic has no SetResizeBounds; it is the one call that replaced these
    -- two. Guarding it without a fallback left the window with no limits at
    -- all there, so it could be dragged down to nothing or out past the screen
    -- and there was no way back short of resetting the layout. That is what
    -- "hard to resize" turns out to mean.
    if frame.SetMinResize then frame:SetMinResize(minW, minH) end
    if frame.SetMaxResize then frame:SetMaxResize(maxW, maxH) end
  end
  -- Bounds also apply to an old saved size, not only to dragging the grip.
  local width, height = frame:GetSize()
  if type(width) == "number" and type(height) == "number" then setBoundedSize(frame, width, height) end
  if not frame.resizeHandle then
    local handle = CreateFrame("Button", nil, frame)
    handle:SetSize(16, 16)
    handle:SetPoint("BOTTOMRIGHT", -4, 4)
    handle:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    handle:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    handle:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    -- Drag scripts, not OnMouseDown/OnMouseUp.
    --
    -- The corner stops when the size hits a bound or the frame reaches the edge
    -- of the screen, while the cursor carries on -- so on most real drags the
    -- cursor ends up somewhere off this 16px grip. OnMouseUp is only delivered
    -- to the button the cursor is actually over, so releasing there never
    -- reached StopMovingOrSizing and the frame was left in sizing mode: it went
    -- on following the cursor with the button up, which is the window growing
    -- and shrinking on its own and dropping clicks. OnDragStop is delivered to
    -- the frame that started the drag wherever the cursor has got to.
    handle:RegisterForDrag("LeftButton")
    local dragging = false
    local function stopSizing()
      frame:StopMovingOrSizing()
      Addon.SaveFramePosition(frame, Addon.LayoutKey(key))
      if not dragging then return end
      dragging = false
      -- The player has chosen a size, so nothing should size this frame for
      -- them again. Recorded when it happens rather than worked out later from
      -- a saved size: every frame has a saved size, including ones only ever
      -- moved, and including the ones the addon sized itself.
      local frames = WordHunterWoWDB and WordHunterWoWDB.settings
        and WordHunterWoWDB.settings.frames
      local saved = frames and frames[Addon.LayoutKey(key)]
      if saved then saved.userSized = true end
    end
    handle:SetScript("OnDragStart", function()
      dragging = true
      frame:StartSizing("BOTTOMRIGHT")
    end)
    handle:SetScript("OnDragStop", stopSizing)
    -- Two backstops, neither redundant. A press with no drag never starts
    -- sizing, but stopping costs nothing. And a frame hidden mid-drag -- Escape,
    -- or the quest window closing under it -- would otherwise still be sizing
    -- when it came back.
    handle:SetScript("OnMouseUp", stopSizing)
    frame:HookScript("OnHide", function() stopSizing() end)
    frame:HookScript("OnSizeChanged", function(self)
      if self:IsShown() then
        Addon.SaveFramePosition(self, Addon.LayoutKey(key))
      end
    end)
    frame.resizeHandle = handle
  end
end

-- Enough to cover the quests a word realistically appears in within one zone,
-- and small enough that a full word list stays a few hundred kilobytes.
local MAX_ENCOUNTERED_QUESTS = 200

local function questEncounterKey(questId, questTitle)
  local id = tostring(questId or "")
  if id ~= "" and id ~= "0" then return "id:" .. id end
  local title = Addon.utf8Lower(Addon.trim(questTitle))
  if title ~= "" then return "title:" .. title end
end

function Addon.recordEncounter(item, questId, questTitle, now)
  item.firstSeenAt = item.firstSeenAt or item.updatedAt or now
  item.lastSeenAt = now
  item.encounterCount = tonumber(item.encounterCount) or 0
  if type(item.encounteredQuests) ~= "table" then item.encounteredQuests = {} end
  local questKey = questEncounterKey(questId, questTitle)
  if questKey and not item.encounteredQuests[questKey] then
    item.encounteredQuests[questKey] = true
    item.encounterCount = item.encounterCount + 1
    -- The set exists only to stop the count double-counting a quest read twice.
    -- It is never exported and never shown. Kept without a bound it grows one
    -- key per quest for every common word, forever, and is re-parsed at every
    -- login -- megabytes of ["id:12345"]=true for a number the player sees as
    -- "seen 40 times". Past the cap the count keeps rising and only the memory
    -- of exactly which quests stops; re-reading an old quest may then add one,
    -- which is a far smaller error than the file it saves.
    local seen = 0
    for _ in pairs(item.encounteredQuests) do seen = seen + 1 end
    if seen > MAX_ENCOUNTERED_QUESTS then
      item.encounteredQuests = { [questKey] = true }
    end
    return true
  end
  return false
end

-- Escape: a confirmation or a copy box is cancelled on its own ("the safe way out should be the easy one") and leaves the
-- window it was opened from; with none of them up, every window of the addon closes as before.
function Addon.CloseTopmost()
  for _, key in ipairs({ "confirmDialog", "copyDialog" }) do
    local frame = Addon[key]
    if frame and frame.IsShown and frame:IsShown() then
      frame:Hide()
      return true
    end
  end
  return Addon.CloseAll()
end

function Addon.CloseAll()
  local closed = false
  for _, key in ipairs({ "panel", "editor", "listFrame", "statsFrame", "questsFrame", "copyDialog", "enPanel", "confirmDialog" }) do
    local frame = Addon[key]
    if frame and frame.IsShown and frame:IsShown() then
      frame:Hide()
      if frame == Addon.editor and frame.ClearFocus then pcall(function() frame:ClearFocus() end) end
      closed = true
    end
  end
  if Addon.settingsPanel and Addon.settingsPanel:IsShown() then
    Addon.settingsPanel:Hide()
    closed = true
  end
  return closed
end

-- SetPropagateKeyboardInput is protected: calling it from an addon while the
-- player is in combat raises ADDON_ACTION_BLOCKED and swallows the keystroke.
-- Taking a quest from an NPC that turns hostile is enough to be in combat with
-- the panel still open.
local function SafePropagate(frame, propagate)
  if InCombatLockdown and InCombatLockdown() then return end
  if frame.SetPropagateKeyboardInput then frame:SetPropagateKeyboardInput(propagate) end
end
-- Shared with the editor's rating cover, which takes keys of its own and has
-- the same combat rule to respect.
Addon.SafePropagate = SafePropagate

-- onKey, optional: a function(frame, key) that answers true when it took the
-- key. Escape is this file's; everything else is offered to onKey first and
-- otherwise let through to the game. The editor's arrow keys come in this way.
function Addon.SetupEscapeClose(frame, onKey)
  if not frame or not frame.GetName then return end
  local name = frame:GetName()
  if name and not tContains(UISpecialFrames, name) then
    tinsert(UISpecialFrames, name)
  end
  frame:EnableKeyboard(true)
  Addon.SafePropagate(frame, true)
  -- A window that takes Escape takes the controller too, and for the same
  -- reason: it is the window in front. Gamepad.lua decides what a press means.
  if Addon.AttachGamePad then Addon.AttachGamePad(frame) end
  frame:HookScript("OnKeyDown", function(self, key)
    if Addon.HandleShortcutKey and Addon.HandleShortcutKey(key) then
      Addon.SafePropagate(self, false)
    elseif key == "ESCAPE" then
      Addon.SafePropagate(self, false)
      Addon.CloseTopmost()
    else
      if onKey and onKey(self, key) then
        Addon.SafePropagate(self, false)
      else
        Addon.SafePropagate(self, true)
      end
    end
  end)
end
