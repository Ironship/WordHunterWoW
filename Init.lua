local Addon = WordHunterWoW_Addon
local LABELS = Addon.LABELS
local addonName = ...

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_LOGOUT")
events:RegisterEvent("QUEST_DETAIL")
events:RegisterEvent("QUEST_PROGRESS")
events:RegisterEvent("QUEST_COMPLETE")
events:RegisterEvent("QUEST_FINISHED")
events:RegisterEvent("QUEST_ACCEPTED")
events:RegisterEvent("QUEST_TURNED_IN")
events:RegisterEvent("QUEST_LOG_UPDATE")
-- Legacy query completion is optional: Forever rejects this event and an
-- unconditional registration aborts this file before /whw can initialize. The
-- same is true of the item-text event, which is how a readable item says its
-- page is ready to be read, and neither name is worth losing the whole slash
-- command tree over on a client that has not heard of it.
local eventUtils = C_EventUtils
local function registerOptional(frame, name)
  if type(eventUtils) ~= "table" or type(eventUtils.IsEventValid) ~= "function"
      or eventUtils.IsEventValid(name) then
    pcall(frame.RegisterEvent, frame, name)
  end
end
registerOptional(events, "QUEST_QUERY_COMPLETE")
registerOptional(events, "ITEM_TEXT_READY")
registerOptional(events, "QUEST_GREETING")
events:RegisterEvent("GOSSIP_SHOW")
events:RegisterEvent("GOSSIP_CLOSED")

-- Log updates may arrive in bursts; redraw only a visible library, once the
-- burst has settled, rather than rebuilding a large database every frame.
local browserTimer
local function refreshCatalogSoon()
  if not (Addon.questsFrame and Addon.questsFrame:IsShown()) then return end
  if browserTimer then browserTimer:Cancel() end
  browserTimer = C_Timer.NewTimer(0.2, function()
    browserTimer = nil
    if Addon.refreshQuestBrowser then Addon.refreshQuestBrowser() end
  end)
end

events:SetScript("OnEvent", function(_, event, a1, a2)
  if event == "ADDON_LOADED" then
    local loadedAddon = a1
    if loadedAddon == addonName then
      -- What the saved variables held the instant this addon was told it had
      -- loaded, recorded before anything here has had a chance to touch them.
      --
      -- On the Forever client words marked in one session are gone after a
      -- reload, and the file on disk is provably correct at the moment it is
      -- written: seven entries, the right keys, status "known". Feeding that
      -- same file through this addon's real load path outside the game keeps
      -- all seven. So the question is no longer what the code does with the
      -- table -- it is whether the table is there at all when the code runs,
      -- and that is a thing only the client can answer. /whw diag reads it back.
      Addon.loadSnapshot = {
        dbType = type(WordHunterWoWDB),
        words = 0,
        locales = {},
        version = type(WordHunterWoWDB) == "table" and WordHunterWoWDB.version or nil,
      }
      if type(WordHunterWoWDB) == "table" and type(WordHunterWoWDB.wordsByLocale) == "table" then
        for locale, words in pairs(WordHunterWoWDB.wordsByLocale) do
          local n = 0
          if type(words) == "table" then for _ in pairs(words) do n = n + 1 end end
          Addon.loadSnapshot.locales[locale] = n
          Addon.loadSnapshot.words = Addon.loadSnapshot.words + n
        end
      end
      Addon.initializeDatabase()
      -- Before any window is built, so the first thing drawn is in the colours chosen.
      Addon.ApplyPalette()
      Addon.createPanel()
      Addon.createEditor()
      Addon.hookQuestUi()
      if Addon.hookBookUi then Addon.hookBookUi() end
      if Addon.CreateSettingsPanel then Addon.CreateSettingsPanel() end
      local target = Addon.GetTargetLocale()
      local client = Addon.TextLocale()
      if client ~= target then
        local name = Addon.SUPPORTED_LOCALES[target] or target
        print(string.format("|cff66ccffWordHunterWoW:|r " .. LABELS.german, name, name))
      end
    elseif loadedAddon == "Blizzard_UIPanels_Game" or loadedAddon == "Blizzard_WorldMap"
        or loadedAddon == "Blizzard_QuestLog" or loadedAddon == "Blizzard_GossipUI"
        or loadedAddon == "Blizzard_QuestUI" then
      -- Classic's quest log is a load-on-demand addon of its own, so the names
      -- worth hooking may not exist until the player first opens it.
      Addon.hookQuestUi()
      if Addon.hookBookUi then Addon.hookBookUi() end
    end
  elseif event == "PLAYER_LOGIN" then
    -- The season only answers reliably once the player is in the world, and
    -- Classic's quest log may have loaded since ADDON_LOADED.
    Addon.Compat.Refresh()
    -- The dictionary of the language being learned is read here, behind the
    -- loading screen, rather than by the first word looked up in a quest.
    if Addon.EnsureDictionary then Addon.EnsureDictionary(Addon.GetTargetLocale()) end
    Addon.hookQuestUi()
    if Addon.hookBookUi then Addon.hookBookUi() end
    -- Remembered now, while the client is sure to answer it, so the collector
    -- still has it at a later moment that answers nothing or a secret value.
    if Addon.PlayerName then Addon.PlayerName() end
    -- History syncs here too: the bulk completion answer is per-character and
    -- only worth asking once the player is in the world.
    if Addon.SyncCharacterQuestHistoryIfNeeded then Addon.SyncCharacterQuestHistoryIfNeeded() end
  elseif event == "PLAYER_ENTERING_WORLD" then
    -- Its own branch: the last one below treats any event it is handed as a
    -- quest window opening.
    if Addon.PlayerName then Addon.PlayerName() end
    if Addon.SyncCharacterQuestHistoryIfNeeded then Addon.SyncCharacterQuestHistoryIfNeeded() end
  elseif event == "PLAYER_LOGOUT" then
    if Addon.SyncCharacterQuestHistoryIfNeeded then Addon.SyncCharacterQuestHistoryIfNeeded() end
  elseif event == "GOSSIP_SHOW" or event == "QUEST_GREETING" then
    Addon.AttachNpcReaderButton()
    Addon.lastPassage = "gossip"
    if event == "GOSSIP_SHOW" and Addon.HarvestGossip then Addon.HarvestGossip() end
    if Addon.readGossip then Addon.readGossip() end
  elseif event == "ITEM_TEXT_READY" then
    -- A journal, a letter, a page in a book: the client has the page and the
    -- panel can have the words. Hooked here as well as on the frames, because
    -- the frame may be showing before its text is in.
    if Addon.hookBookUi then Addon.hookBookUi() end
    if Addon.readBook then Addon.readBook() end
  elseif event == "GOSSIP_CLOSED" then
    if Addon.lastQuest and Addon.lastQuest.passage == "gossip" then
      if Addon.panel then Addon.panel:Hide() end
      if Addon.editor then Addon.editor:Hide() end
    end
  elseif event == "QUEST_FINISHED" then
    Addon.lastPassage = "offer"
    if not Addon.lastQuest or not Addon.lastQuest.catalog then
      if Addon.panel then Addon.panel:Hide() end
      if Addon.editor then Addon.editor:Hide() end
    end
  elseif event == "QUEST_ACCEPTED" then
    -- Modern clients hand one questId; older clients hand (logIndex, questId).
    -- Never reinterpret a modern questId as a row number in the current log.
    if Addon.RecordCharacterQuest then
      local id = tonumber(a2) or tonumber(a1)
      if id and Addon.CaptureNativeQuestOffer then Addon.CaptureNativeQuestOffer(id) end
      Addon.RecordCharacterQuest(id, "accepted")
    end
    refreshCatalogSoon()
  elseif event == "QUEST_TURNED_IN" then
    -- QUEST_TURNED_IN hands (questId, xp, money). Same rule: record, no read.
    if Addon.RecordCharacterQuest then
      Addon.RecordCharacterQuest(tonumber(a1), "completed")
    end
    refreshCatalogSoon()
  elseif event == "QUEST_LOG_UPDATE" or event == "QUEST_QUERY_COMPLETE" then
    -- Log notifications are frequent; sync the full history when it is read.
    if event == "QUEST_LOG_UPDATE" and Addon.InvalidateCharacterQuestHistory then
      Addon.InvalidateCharacterQuestHistory()
    elseif Addon.SyncCharacterQuestHistory then
      Addon.SyncCharacterQuestHistory()
    end
    refreshCatalogSoon()
  else
    Addon.AttachNpcReaderButton()
    if event == "QUEST_DETAIL" and Addon.CaptureNativeQuestOffer then Addon.CaptureNativeQuestOffer() end
    if event == "QUEST_PROGRESS" then
      Addon.lastPassage = "progress"
    elseif event == "QUEST_COMPLETE" then
      Addon.lastPassage = "reward"
    else
      Addon.lastPassage = "offer"
    end
    C_Timer.After(0, Addon.readCurrentQuest)
  end
end)

-- Three numbers that together say where a word went: what the client handed
-- over at load, what the table holds now, and what the addon can reach
-- through the locale it is actually using. A word that is on disk, absent at
-- load and absent now was never given to the addon; one present at load and
-- absent now was dropped in this session; one present in the table but not
-- through GetWordsTable is filed under a locale nobody is reading.
--
-- A function rather than a branch of the slash command, because the settings
-- window has a button for it as well.
function Addon.PrintDiagnostics()
  local snap = Addon.loadSnapshot
  local live, byLocale = 0, {}
  if type(WordHunterWoWDB) == "table" and type(WordHunterWoWDB.wordsByLocale) == "table" then
    for locale, words in pairs(WordHunterWoWDB.wordsByLocale) do
      local n = 0
      if type(words) == "table" then for _ in pairs(words) do n = n + 1 end end
      byLocale[#byLocale + 1] = locale .. "=" .. n
      live = live + n
    end
  end
  local reachable = 0
  for _ in pairs(Addon.GetWordsTable()) do reachable = reachable + 1 end
  print("|cff59aefaWordHunterWoW diag:|r")
  print(string.format("  at load:    %s, %d words%s",
    snap and snap.dbType or "(never fired)",
    snap and snap.words or 0,
    snap and snap.version and (", db v" .. tostring(snap.version)) or ""))
  print(string.format("  now:        %d words  [%s]", live,
    table.concat(byLocale, " ")))
  print(string.format("  reachable:  %d  via locale %s",
    reachable, tostring(Addon.GetTargetLocale())))
  print(string.format("  game:       %s", tostring(Addon.Compat and Addon.Compat.GameFlavor())))
  -- Where the flavour comes from, because on the Forever client it answered
  -- "retail" with this file's own fix installed. The manifest reader is the
  -- half that can fail quietly: a client with neither C_AddOns nor the global
  -- returns nothing, and a name that is not the folder's returns nothing
  -- either, and both look identical from outside.
  local reader = (type(C_AddOns) == "table" and C_AddOns.GetAddOnMetadata and "C_AddOns")
    or (type(GetAddOnMetadata) == "function" and "global") or "NONE"
  local get = (type(C_AddOns) == "table" and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
  local iface, title
  if type(get) == "function" then
    local ok1, v1 = pcall(get, addonName, "Interface")
    local ok2, v2 = pcall(get, addonName, "Title")
    iface = ok1 and tostring(v1) or ("pcall failed: " .. tostring(v1))
    title = ok2 and tostring(v2) or "?"
  end
  print(string.format("  manifest:   reader=%s  name=%s", reader, tostring(addonName)))
  print(string.format("              Interface=%s  Title=%s", tostring(iface), tostring(title)))
  -- The second return is the build string and the fourth is the interface
  -- number. This took the fourth into a variable named `build`, so the
  -- diagnostic in the one function whose job is telling clients apart printed
  -- the interface number labelled as the build and threw the build away.
  local version, build, _, interface = GetBuildInfo and GetBuildInfo()
  print(string.format("              GetBuildInfo=%s (build %s, interface %s)  PROJECT_ID=%s",
    tostring(version), tostring(build), tostring(interface), tostring(WOW_PROJECT_ID)))
  -- What the client answers for the player's own name right now, because on
  -- the Forever client the name got past both harvest guards and nobody knows
  -- what UnitName gave them. A secret value is described, never printed or
  -- compared: touching one is what the check is there to avoid.
  local raw, rawType, secret, shown = nil, "no UnitName", "n/a", "-"
  if type(UnitName) == "function" then
    local ok, value = pcall(UnitName, "player")
    if not ok then
      rawType = "error: " .. tostring(value)
    else
      raw = value
      rawType = type(raw)
      if type(issecretvalue) ~= "function" then
        secret = "no issecretvalue"
      else
        secret = Addon.IsSecretValue and Addon.IsSecretValue(raw) and "yes" or "no"
      end
      if secret ~= "yes" and rawType == "string" then shown = "\"" .. raw .. "\"" end
    end
  end
  local cached = Addon.CachedPlayerName and Addon.CachedPlayerName()
  print(string.format("  name:       UnitName type=%s secret=%s value=%s  cached=%s",
    rawType, secret, shown, cached and ("\"" .. cached .. "\"") or "none"))
  -- Settings window menu state, to debug dropdown visibility issues.
  local menu = Addon.settingsMenu
  local window = Addon.settingsPanel
  if menu or window then
    local menuState = menu and ("shown=" .. (menu:IsShown() and "yes" or "no") .. " strata=" .. menu:GetFrameStrata() .. " level=" .. menu:GetFrameLevel()) or "none"
    local windowState = window and ("shown=" .. (window:IsShown() and "yes" or "no") .. " strata=" .. window:GetFrameStrata() .. " level=" .. window:GetFrameLevel()) or "none"
    print(string.format("  settings:   menu=<%s>  window=<%s>", menuState, windowState))
  end
end

SLASH_WORDHUNTERWOW1 = "/whw"
SlashCmdList.WORDHUNTERWOW = function(message)
  local raw = strtrim(tostring(message or ""))
  local command = strlower(raw)
  if command == "reload" or command == "export" then
    Addon.rebuildExport()
    Addon.flushExport()
    print("|cff66ccffWordHunterWoW:|r /reload writes the import file to SavedVariables.")
  elseif command:match("^harvest") then
    local arg = strtrim(command:match("^%S+%s*(.*)$") or "")
    if arg == "on" or arg == "off" then
      Addon.SetHarvestEnabled(arg == "on")
      print("|cff66ccffWordHunterWoW:|r Text collection " .. arg .. ".")
    elseif arg == "clear" then
      Addon.ClearHarvest()
      print("|cff66ccffWordHunterWoW:|r Collected text cleared.")
    elseif arg == "export" then
      Addon.rebuildHarvestExport()
      local blob = WordHunterWoWCorpusExport
      if Addon.showCopyText and type(blob) == "string" and blob ~= "" then
        Addon.showCopyText(Addon.LABELS.harvestExport, blob, Addon.LABELS.harvestExportHint)
      else
        print("|cff66ccffWordHunterWoW:|r Nothing to copy.")
      end
    else
      print(string.format("|cff66ccffWordHunterWoW:|r Text collection %s, %d passages and %d unglossed words for %s.  •  /whw harvest <on|off|export|clear>",
        Addon.GetHarvestEnabled() and "on" or "off", Addon.HarvestCount() - Addon.HarvestWordCount(),
        Addon.HarvestWordCount(), Addon.GetTargetLocale()))
    end
  elseif command:match("^difficult") then
    local arg = strtrim(command:match("^%S+%s*(.*)$") or "")
    if arg == "export" then
      local text = Addon.BuildDifficultExport and Addon.BuildDifficultExport() or ""
      if Addon.showCopyText and type(text) == "string" and text ~= "" then
        Addon.showCopyText(Addon.LABELS.difficultExport, text, Addon.LABELS.difficultExportHint)
      else
        print("|cff66ccffWordHunterWoW:|r Nothing to copy.")
      end
    else
      print(string.format("|cff66ccffWordHunterWoW:|r Recall check %s, %d difficult words for %s.  •  /whw difficult export  •  /whw recall <on|off>",
        Addon.GetRecallCheck and Addon.GetRecallCheck() and "on" or "off",
        Addon.CountDifficult and Addon.CountDifficult() or 0, Addon.GetTargetLocale()))
    end
  elseif command:match("^recall") then
    local arg = strtrim(command:match("^%S+%s*(.*)$") or "")
    if (arg == "on" or arg == "off") and Addon.SetRecallCheck then
      Addon.SetRecallCheck(arg == "on")
      print("|cff66ccffWordHunterWoW:|r Recall check " .. arg .. ".")
    else
      print(string.format("|cff66ccffWordHunterWoW:|r Recall check %s.  •  /whw recall <on|off>",
        Addon.GetRecallCheck and Addon.GetRecallCheck() and "on" or "off"))
    end
  elseif command == "reset" or command == "resetlayout" then
    -- A way back from a window dragged off the screen or shrunk to nothing.
    -- Without one the only remedy is deleting the saved file, which takes the
    -- player's whole word list with it.
    Addon.ResetLayout()
  elseif command == "undo" then
    local restored, kind = Addon.UndoLastReset()
    if restored then
      print("|cff66ccffWordHunterWoW:|r " .. string.format(kind == "status" and Addon.LABELS.undoDoneStatus or Addon.LABELS.undoDoneText, restored))
    else
      print("|cff66ccffWordHunterWoW:|r " .. Addon.LABELS.undoNothing)
    end
  elseif command == "words" then
    Addon.toggleWordList()
  elseif command == "stats" then
    Addon.toggleStats()
  elseif command == "quests" then
    Addon.toggleQuestBrowser()
  elseif command == "diag" then
    Addon.PrintDiagnostics()
  -- Reading mode has a slash command as well as a settings box because it is
  -- the one setting here somebody turns on and off inside a single session:
  -- read a quest, take the quest, go back to playing. A trip through the
  -- options panel for that is a trip nobody makes twice.
  elseif command == "read" or command == "reading" then
    if Addon.ToggleReadingMode then
      local on = Addon.ToggleReadingMode()
      if print then
        print("|cff59aefaWordHunterWoW:|r " ..
          (on and Addon.LABELS.readingOn or Addon.LABELS.readingOff))
      end
    end
  elseif command == "settings" or command == "config" or command == "options" then
    if Addon.OpenSettings then Addon.OpenSettings() end
  -- Straight to one tab: /whw settings learning, or any prefix that names only
  -- one tab, the way /whw lang takes a prefix.
  elseif command:match("^settings%s+") or command:match("^config%s+") or command:match("^options%s+") then
    local arg = strtrim(command:match("^%S+%s+(.+)$") or "")
    if not (Addon.OpenSettings and Addon.OpenSettings(arg)) then
      print("|cff66ccffWordHunterWoW:|r /whw settings <"
        .. table.concat(Addon.SettingsTabNames and Addon.SettingsTabNames() or {}, "|") .. ">")
    end
  elseif command:match("^bg%s*$") or command:match("^bg%s+") then
    local key = strlower(strtrim(command:match("^%S+%s+(.+)$") or ""))
    -- Bare /whw bg matched only "^bg%s+", so it fell through to the toggle
    -- chain at the bottom of this function and hid whichever window was open
    -- instead of saying what the command wants. The usage line also named the
    -- styles by hand and was missing Native once that landed; it is generated
    -- from BACKGROUND_ORDER now, so the next style cannot be left out of it.
    if Addon.BACKGROUNDS[key] then
      Addon.SetBackgroundStyle(key)
      print("|cff66ccffWordHunterWoW:|r Background: " .. Addon.BACKGROUNDS[key].name)
    else
      print("|cff66ccffWordHunterWoW:|r /whw bg <" .. table.concat(Addon.BACKGROUND_ORDER or {}, "|")
        .. ">    /whw settings")
    end
  elseif command:match("^opacity%s*") or command:match("^alpha%s*") then
    local valStr = strtrim(command:match("^%S+%s*(.*)$") or "")
    if valStr == "" then
      print(string.format("|cff66ccffWordHunterWoW:|r Opacity: %d%%  •  /whw opacity <0-100>", math.floor(Addon.GetOpacity() * 100 + 0.5)))
    else
      local val = tonumber(valStr)
      if val and val > 1 and val <= 100 then val = val / 100 end
      if val and val >= 0 and val <= 1.0 then
        Addon.SetOpacity(val)
        print(string.format("|cff66ccffWordHunterWoW:|r Opacity: %d%%", math.floor(val * 100 + 0.5)))
      else
        print("|cff66ccffWordHunterWoW:|r /whw opacity <0-100>  •  e.g. /whw opacity 85")
      end
    end
  elseif command:match("^lang") then
    local arg = strtrim(command:match("^%S+%s*(.*)$") or "")
    if arg == "" then
      local cur = Addon.GetTargetLocale()
      print(string.format("|cff66ccffWordHunterWoW:|r Language: %s (%s)  •  /whw lang <%s>", Addon.SUPPORTED_LOCALES[cur] or cur, cur, table.concat(Addon.SUPPORTED_LOCALE_LIST, "|")))
    else
      local norm = strlower(strtrim(arg))
      local found
      for _, loc in ipairs(Addon.SUPPORTED_LOCALE_LIST) do
        if strlower(loc) == norm then found = loc; break end
      end
      if not found then
        local matches = {}
        for _, loc in ipairs(Addon.SUPPORTED_LOCALE_LIST) do
          if strlower(loc):sub(1, #norm) == norm then matches[#matches + 1] = loc end
        end
        -- "es" matches esES and esMX; only a unique prefix is safe to guess.
        if #matches == 1 then found = matches[1] end
      end
      if found and Addon.SUPPORTED_LOCALES[found] then
        Addon.SetTargetLocale(found)
        print(string.format("|cff66ccffWordHunterWoW:|r Language: %s (%s)", Addon.SUPPORTED_LOCALES[found], found))
      else
        print("|cff66ccffWordHunterWoW:|r /whw lang <" .. table.concat(Addon.SUPPORTED_LOCALE_LIST, "|") .. ">")
      end
    end
  elseif Addon.listFrame and Addon.listFrame:IsShown() then
    Addon.listFrame:Hide()
  elseif Addon.statsFrame and Addon.statsFrame:IsShown() then
    Addon.statsFrame:Hide()
  elseif Addon.panel and Addon.panel:IsShown() then
    Addon.panel:Hide()
    if Addon.editor then Addon.editor:Hide() end
  elseif Addon.panel then
    if Addon.lastQuest then Addon.refreshPanel() else print("|cff66ccffWordHunterWoW:|r " .. LABELS.empty) end
    Addon.panel:Show()
  end
end
