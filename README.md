# QuestWordHunter

WoW quests are full of the language you actually want to learn — but they fly by. You accept, scan for the objective, and the words are gone.

QuestWordHunter keeps the quest on screen as clickable text. See a word you don't know? Click it, add a meaning, mark it **Learning**. Next time it turns up in another quest it is already coloured. After a while you have a real vocabulary list built from the game, not from a textbook.

> **Current release:** 1.22.8 (stable). Version 1.22.9 is in development in this repository — see *What changed in 1.22.9* below.

<img width="2560" height="1440" alt="Quest text with clickable words" src="https://github.com/user-attachments/assets/6f25b0fe-5a62-46ef-b700-5cd7f0e87d78" />

<img width="2560" height="1440" alt="Statistics of learned words" src="https://github.com/user-attachments/assets/75fcae0e-e5f8-4db7-9eb9-fdd002bcec7a" />

## What you get

Controller support includes the map and quest-log side tabs: X / Square opens the selected quest's reader and Y / Triangle opens the library. In the library, LB/RB changes tabs and LT/RT changes pages; the D-pad selects controls, A / Cross activates them and B / Circle returns. Lists and settings use the same selection outline, and left/right adjusts a selected slider. The English panel scrolls with up/down or LB/RB. With the voice engine loaded, the reader's triggers replay and pause/resume speech. Explicit WordHunter bindings take priority. ConsolePort uses its own interface cursor and configured button hints; addon windows and side tabs are registered through its public API.

- Quest text you can click instead of retyping into a notes app
- Colours and underlines for **New**, **Learning**, **Known** and **Ignored**, so you see progress in the paragraph itself — keep both or pick one
- A meaning, a personal note, and the sentence the word came from
- Previous / Next in the word editor, on the row with Cancel and Save (also the arrow keys when no box has focus, and LB/RB on a controller), so a quest can be read word by word without the mouse
- An optional **recall check**: a word you have been learning for a day asks how well you knew it, 1 to 5, before it shows its meaning. Words that keep scoring low are **difficult**, and you can export them for a flashcard app
- A word list and a four-tab statistics window (Overview, Growth, Forecast, Recall) — `/whw words`, `/whw stats`
- A quiet **Ready for Known** hint after five different quests and two weeks. It never promotes anything by itself
- Separate lists per language, so German and French don't mix
- Windows you can move, resize and theme — `/whw settings`
- A **controller** works too: the D-pad moves between words; the reader and editor show which buttons open, save, close or switch reading mode. Needs the game's own controller support; the full map is under Settings
- **Bulk resets you can undo** — resetting meanings or statuses first keeps a copy of what it overwrites, and `/whw undo` (or **Settings → Data → Undo last reset**) brings it back

Buttons stay in English. Quest text stays in the language you set in WoW.

Assign shortcuts under Options → Key Bindings → AddOns → WordHunterWoW. The reader's footer and the word editor show the current bindings and update when you change them. With controller support enabled in both WoW and the addon, hints use the client's controller button labels, including its selected Xbox/PlayStation glyphs. Explicit WordHunterWoW controller bindings override the panel's default controls. Unassigned keyboard actions have no invented default. The editor's arrow keys and recall ratings 1–5 work locally outside combat; arrows move the text caret while typing. Enter saves from the translation field, and Escape closes the windows.

## Quest library

Open `/whw quests`, or click the **WordHunterWoW book side tab** beside the Quest Log.
The library follows your learning language from Settings. The reader displays
English alongside that language when both texts are available. Words and recall
ratings are saved separately for each language.
The **German Dictionary** includes German and English Classic quest texts,
plus native Forever cache records; no separate quest-data addon is needed.
Text actually seen in your client takes
precedence, and offers are archived immediately so you can study them after a
fast party has completed the quest.
No quest needs to be selected. The library opens on **My quests**, containing
this character's current and completed quests. **Show only current quests in
quest log** hides the completed-only entries. The **All in game quests** tab
contains all quest records stored for this game client. Both tabs display English
and learning-language titles, with search in either language or by ID and pagination.
Same-title variants are collapsed into one entry. Click **variants >** to choose
another ID; its full dialogue remains independently readable. A current quest
is preferred when opening a collapsed group. The footer separates entries from
quest IDs, because the game's completion flags include multiple versions of a
quest and are not a count of distinct stories or reading sessions.
The three tabs attach to the right edge of the library: characters for **My quests**,
a book for **All in game quests**, and a quill for **Words**.
All WordHunter side-tab icons use 24 px inside their native tab frames.
**Words** shows vocabulary in the same window, with its own
search and status filters; clicking a word opens the normal editor.
The database is a text catalog, not a promise that every quest is currently
available from an NPC.

Click a quest to open its description and objectives in the normal reader. The
arrow side tab at its bottom-right edge returns to the library. Reading a catalog entry does not select it in
Blizzard's log or mark it completed.

The footer's **Offer / Progress / Completion** button cycles through stored quest
passages.
Quests with only dialogue open on their first available passage; words remain
clickable in the selected language. Imported dialogue has no audio until a
matching recording is provided.

Matching MultiLanguage quest sources supplement missing text, including German
text for completed quests, without replacing native observations. Items, spells
and NPC records are excluded from the quest library; their tooltip addons remain
separate. Imported quest text carries a source notice and can differ from the
current game. A title-only record opens for learning with an explicit note that
quest dialogue is missing. An unverified source field is not used as an objective.

The reader uses native quest-log text, a localized database when installed, or your
locally collected text. With **English Quest Panel** installed, English database
text is the fallback. If your target language is not English, this fallback is
clearly marked **read only**: it cannot add English words to your target-language
vocabulary or request a clip from a different-language voice pack. A German
dictionary includes the Classic/Forever quest corpus; some passages are missing. Audio
is available only where an installed pack has the corresponding passage.

Native descriptions and objectives read from an NPC or safely from the quest log,
plus the progress or completion dialogue actually displayed by an NPC,
are kept locally for reopening after completion, even when optional corpus
harvesting is off. Missing fields can be filled from the matching local database
without replacing native text. Previously completed quests need a saved native
text or a matching database passage; the completion list alone cannot recreate
their missing descriptions.

Completion history is stored per character. There is no upload. After updating
the addon, use `/reload` to load the new files.

## What changed in 1.22.9 (in development)

**Spoken quest highlighting.** When Spoken is reading a quest aloud, the word currently being spoken is highlighted in the quest panel. Toggle it under **Settings → Quest panel**.

**NPC greetings open in the Reader.** The panel now handles `QUEST_GREETING` and multiple greeting lines, so talking to an NPC shows its greeting text like any other quest passage.

**The word editor saves faster.** Double-clicking a status button saves immediately, and **Save** is disabled (greyed out, with a dimmed hint) when there are no unsaved changes. The recall rating row no longer overlaps **Copy word** — the editor's default and minimum height is now 450 px.

**The Data tab (replacing Collecting).** **Settings → Data** now groups **Reset words**, **Difficult words** and **Collected text**. The resets and the difficult-words export moved here from the Learning tab (`/whw settings data` opens it; `collecting` still works). Bulk resets keep one copy of what they overwrite: the confirmation says how many words would change right now and how many of those are your own (no dictionary entry), and **Undo last reset** / `/whw undo` restores the copy. **Escape** on a confirmation or a copy box closes that box only; with none open it still closes every window.

**Quest history is not walked at every loading screen.** Your completed-quest history is synced the first time and after a quest log update, instead of on every `PLAYER_ENTERING_WORLD` and logout.

**Polished along the way.** Saving a word keeps its exact position in the current quest, so the next shoulder-button press continues to the following word, including repeats. Quest-list tooltips open to the left of their entry while the WordHunter book tabs or the Spoken map panel are visible, keeping the right-side controls clear. Reader footer shortcuts sit inside Play/Stop, Stats, Words and Copy quest (left-stick click plays/stops audio, right-stick click opens Stats, X opens Words, View/Back opens Copy quest; all rebindable, explicit WordHunter bindings win). Action buttons use Blizzard's red 128RedButton style, and the editor's bottom rows stretch with the window at one height.

## What changed in 1.22

**A new statistics window.** Four tabs — Overview, Growth, Forecast and Recall —
with figure tiles, your Known words over time and a 30-day pace projection, a
forecast of the words that are ready for Known, and your recall ratings.

**One look for every window.** The windows share the game's own stone and
parchment pieces (with a flat fallback on a client that lacks them), and each of
the five background styles has its own set. There is a natural and a vivid
colour palette, and you can change any of the five text and status colours in
**Settings → Appearance**.

**The other languages' dictionaries load only when needed.** The French, Spanish,
Italian and Portuguese packs take 24 to 54 MiB each and were all read at login.
Now only the pack for the language you are learning is. They need 1.22.6 or
newer, and they run on Retail, Classic Era and WoW Forever.

**Shortcut hints on buttons and side tabs.** They follow keyboard and controller
changes, and on Forever they show only in Gamepad Mode. On a controller they are
drawn from the same icon set the game's own prompts use, so an Xbox pad shows
A, B, X and Y instead of 1 to 4.

**Quest audio and word audio can be switched off separately.** **Settings → Quest
panel** has **Enable quest audio** and **Enable word audio**, both on by default.
Turn quest audio off if another add-on, such as Spoken, reads your quests: the
narrator window and the Play buttons go away. Word audio, the voice that says a
German word when you click it, keeps working. The word switch needs the updated
German voice engine (2.0.9) and the word voice pack.

**The word list and the statistics window no longer go through the whole
dictionary.** With the German dictionary the word list read all 143,000 entries
on every refresh and every pause in typing, about half a second for a search.
The first time you open the list after a login or `/reload`, the addon now
prepares an index in the background (about three seconds, a few milliseconds a
frame); until it is ready the list works as before, afterwards a search takes a
few hundredths of a second. The index keeps about 12 MB of memory.

**Logging in and reading a quest with a new word are lighter.** The saved text
of your words (`WordHunterWoWExport`) was rebuilt at every login and each time a
quest recorded a new word, about a tenth of a second each. It is now built once,
when you log out.

**The recall check's controller hints** sit on a row of their own, so with the
icons they no longer wrap onto the 1 to 5 buttons.

**Reading.** The word colours stay readable on the parchment, readable items such
as a journal, a letter or a book page open in the same reader as an NPC's
conversation, German quest sentences highlight better and show split-verb hints,
and with English Quest Panel the English sentence is picked by the words that
link the two even when the sentence counts differ.

**Dictionary words** can be reset to the pack's meaning from the word window.

## What changed in 1.21

The library has **My quests**, **All in game quests** and **Words** book side tabs, bilingual titles,
and a current-log checkbox. Completed quests use matching German source text
when available, opening the same learning reader as native quests. Returning to
the library preserves its tab, search and page. Items, spells and NPCs no longer
appear among quests.

## What changed in 1.20

**The settings have a window of their own.** `/whw settings` opens it: seven
tabs, a live preview of the quest panel that changes as you move a control, and
a **Reset this tab** button on each tab. It opens in combat too, and
`/whw settings learning` goes straight to a tab. Options → AddOns has a button
that opens the same window. Your settings are unchanged, except one: **Frame
opacity** now fades the background behind the text as well, so it starts at
100% again.

## What changed in 1.18

**A Learning word can ask before it tells.** Switch on the recall check in
`/whw settings` and a word that has been Learning for a day no longer opens
with its meaning filled in. It shows the sentence it sits in and five buttons,
1 to 5 -- no idea, to knew it at once -- and the meaning only after you have
answered, or pressed **Show meaning** to look without answering. The number
keys work too. Each word is asked at most once a day, and only when clicked in
a quest: the word list shows the meaning beside the word already, so it never
asks. The verdict is written the moment you give it; Cancel does not lose it.
Off by default, because it changes what a click does.

**Difficult words, and a way to get them out.** Five or more ratings with an
average below 3 make a word difficult. The settings page counts them and has
an **Export difficult words** button that puts them in a box you copy out of,
one word per line, tab-separated: word, meaning, note, the example sentences,
the recent average and the number of ratings. Paste it into Anki or any
flashcard program that reads a tab-separated file. `/whw difficult` says how
many there are and `/whw difficult export` opens the same box.

**The sentences come along.** Up to five example sentences are kept for every
word you mark Learning: the one it was marked in, and the ones it was met or
rated in later. They go into the export beside the word.

The ratings and sentences are stored beside your word list, not in it, so the
file the desktop Word Hunter imports is unchanged.

## Reader controls in 1.20.7

The **WordHunterWoW - Reader** book tab opens and closes Reader. In the quest
log it sits below **QUESTS**; NPC quest and dialogue windows have their own
Reader tab. Reader stays closed until clicked by default.

In `/whw settings`, **Quest panel** has separate switches for opening Reader
automatically from the quest log or when talking to NPCs. **Automatically read
quests when Reader opens** controls narration separately; when off, the narrator
appears ready and waits for Play. A closed Reader does not summon the narrator.

## What changed in 1.17

**The quest log no longer opens the panel by itself.** On a live realm the quest
log is a pane of the world map, and the panel opened over the very row you had
clicked — so reading a quest's objectives, or abandoning it, meant closing the
panel first. There is a **Word Hunter** button on the log now, and the panel
waits for it. A quest giver's window is unchanged: its text is the reason that
window opened. If you liked the old behaviour, `/whw settings` has a switch for
it, off by default.

**The size sliders are two groups instead of one list.** Text sizes read as the
point size the letters end up at; window sizes read as a percentage of the whole
window. They are different measurements and always were — a font size leaves the
window where you dragged it, and a window size grows the border and buttons too
— so showing both as "80–200%" invited a comparison that could never hold. Your
stored sizes are unchanged; a window you had at 1.2 now says 120%.

## Commands

`/whw` with nothing after it closes whichever window is open — the word list first, then the statistics, then the quest panel — and opens the quest panel when none of them is.

| Command | What it does |
|---|---|
| `/whw words` · `/whw stats` · `/whw quests` | Open the word list, the statistics window or the quest library |
| `/whw settings [tab]` | Open Settings, optionally straight to a tab (e.g. `appearance`, `panel`, `learning`, `data`, `controller`) |
| `/whw lang [locale]` | Show or set the target language (`enUS`, `deDE`, `frFR`, `esES`/`esMX`, `itIT`, `ptBR`); a unique prefix works |
| `/whw read` | Toggle reading mode |
| `/whw bg <style>` | Set the background style (`native`, `tooltip`, `dialog`, `solid`, `midnight`) |
| `/whw opacity <0-100>` | Show or set frame opacity |
| `/whw recall on\|off` · `/whw difficult [export]` | Turn the recall check on/off; count difficult words or export them |
| `/whw harvest on\|off\|export\|clear` | Control collected quest/NPC text (see *Helping fill the gaps*) |
| `/whw undo` | Undo the last bulk reset of meanings or statuses |
| `/whw reset` | Put every window back in its starting position |
| `/whw diag` | Print diagnostics (settings window state and more) for bug reports |
| `/whw reload` · `/whw export` | Rebuild the Word Hunter import file in SavedVariables (also done at logout) |

## Install

Unzip into `_retail_\Interface\AddOns\`, `_classic_era_\Interface\AddOns\` or
`_forever_\Interface\AddOns\` — the download carries a build for each, then:

1. Set WoW's language and the addon's **Target language** to the same thing — `/whw lang`
2. Open a quest or NPC dialogue, then click the **WordHunterWoW - Reader** book tab
3. Click a word, give it a meaning, save

`/whw` closes whichever of the addon's windows is open — the word list first,
then the statistics, then the quest panel — and opens the quest panel when none
of them is.

## Add a dictionary

You don't have to define every word yourself. A dictionary pack fills them in for you:

| | |
|---|---|
| [German](https://github.com/Ironship/WordHunterWoW-Dictionary-DE) | 122,058 entries — a 73,863-word hand-checked core read against its quest sentences, plus additions from the expanded public corpus (filtered machine glosses; not every entry individually reviewed) |
| [French](https://github.com/Ironship/WordHunterWoW-Dictionary-FR) | 73,447 words, machine-translated and then read through and corrected by hand (proper names excepted) |
| [Spanish](https://github.com/Ironship/WordHunterWoW-Dictionary-ES) · [Italian](https://github.com/Ironship/WordHunterWoW-Dictionary-IT) · [Portuguese](https://github.com/Ironship/WordHunterWoW-Dictionary-PTBR) | Spanish 77,845 words (EU) / 76,911 (LatAm) · Italian 80,143 · Portuguese 63,990 — machine-translated, not hand-checked |

The French, Spanish, Italian and Portuguese packs load on demand: QuestWordHunter reads the one for the language you are learning at login, or when you pick it in the settings, so the others cost no memory (each is 24 to 54 MiB once loaded). A pack needs QuestWordHunter 1.22.6 or newer for that — an older one never loads it. The German dictionary also hosts the voice engine and loads with the game.

Want the English quest text side by side? That is [English Quest Panel](https://github.com/Ironship/WordHunterWoW-ENPanel). With it installed, pointing at a German word lights up the English sentence that says the same thing, and picks out the English word itself.

## Helping fill the gaps

Blizzard publishes a quest's title and opening text and nothing else — no objectives, no progress line, no hand-in line, no NPC chatter. Words that live only in those places never make it into a dictionary.

Your game client has them. **Collect quest and NPC text** in `/whw settings` records the passages you actually read, so they can go into the next dictionary release.

It is **off by default**, everything stays on your machine, and nothing is uploaded. Turning it on writes to your own saved data and you decide whether to share it.

```
/whw harvest            what has been collected
/whw harvest on|off     turn it on or off
/whw harvest export     open it in a box you can copy out of
/whw harvest clear      throw it away
```

The recall check has the same shape:

```
/whw recall on|off      ask how well you knew a Learning word before showing its meaning
/whw difficult          how many words are difficult
/whw difficult export   open them in a box you can copy into a flashcard app
```

Supported languages: English, German, French, Spanish, Italian, Portuguese (Brazil). Retail 12.1.x, Classic Era 1.15.9 (interface 11509) and WoW Forever / Camelot (interface 16001) — one download per client flavour carries the matching `.toc`.

Everything stays on your machine. No uploads.

The settings window's layout is adapted from [DoesItDie](https://github.com/Ironship/DoesItDie) by Joe Greive (MIT).

MIT licence, see [LICENSE](LICENSE). Issues: [github.com/Ironship/WordHunterWoW](https://github.com/Ironship/WordHunterWoW)

