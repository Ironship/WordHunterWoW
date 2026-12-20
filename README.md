# QuestWordHunter

WoW quests are full of the language you actually want to learn — but they fly by. You accept, scan for the objective, and the words are gone.

QuestWordHunter keeps quests, NPC gossip, greetings, and readable items on screen as clickable text. See a word you don't know? Click it, check or add a meaning, and mark it **Learning**. Next time it turns up in another quest it is already coloured. After a while you have a real vocabulary list built from the game, not from a textbook.

> **Current release:** `1.23.0` (Retail `12.1.0` / `12.1.5` / `12.1.7`, Classic Era `1.15.9` incl. Season of Discovery, and WoW Forever / Camelot `16001`).

<img width="2560" height="1440" alt="Quest text with clickable words" src="https://github.com/user-attachments/assets/6f25b0fe-5a62-46ef-b700-5cd7f0e87d78" />

<img width="2560" height="1440" alt="Statistics of learned words" src="https://github.com/user-attachments/assets/75fcae0e-e5f8-4db7-9eb9-fdd002bcec7a" />

## What you get

- **Clickable quest & dialogue text** — Works with NPC quests, progress/turn-in lines, `QUEST_GREETING` / NPC gossip (with multi-line greeting notices), and readable items such as books, letters, and journals (`ItemTextFrame` / `BookFrame`).
- **Inline progress colours & underlines** — **New**, **Learning**, **Known**, and **Ignored** words stay coloured across every quest; keep both underline and colour, or pick either one. Shows quest progress percentages and sentence-level English matching when [English Quest Panel](https://github.com/Ironship/WordHunterWoW-ENPanel) is installed.
- **Fast word editor** — Save a meaning, personal note (up to 1,000 chars), and source context. Double-click any status button to save immediately; **Save** dims when nothing changed. **Previous / Next** sits on the bottom row (also arrow keys when unfocused, and `LB`/`RB` on a controller). Reset dictionary words back to the pack meaning, copy a word, or enable **Lock editing of meanings and notes** under **Settings → Learning**.
- **Recall check (on by default)** — A **Learning** word you saved at least 24 hours ago opens with its meaning visible and a **1–5 recall rating strip** in place of the status row (`1`–`5` keys / D-pad), plus **Not now** to skip rating. Ratings save immediately (at most once per 20 hours per word, from the quest reader).
- **Configurable Ready-for-Known & Difficult thresholds** — Quietly flags words ready for promotion after **N** different quests (default `5`, slider `1–40`) and 14 days — never auto-promotes. Words with at least **M** ratings (default `5`, slider `3–40`) averaging below `3.0` over the last 10 ratings are marked **difficult** and export as a 6-column TSV (word, meaning, note, example sentences, mean, count) for Anki or other flashcard apps.
- **Word list & 4-tab Statistics** — `/whw words` (with background index so searches stay fast even on large dictionaries, `Hide Ignored`, and mouse-wheel paging) and `/whw stats` (**Overview**, **Growth**, **Forecast**, **Recall**).
- **Separate lists per language** — `enUS`/`enGB`, `deDE`, `frFR`, `esES`/`esMX`, `itIT`, and `ptBR`. Automatically aligns `targetLocale` to your WoW `textLocale` CVar until you pick a language explicitly.
- **Spoken & voice engine integration** — Dedicated **Play / Stop** button for Spoken quest audio (`VoiceOver.Player`), on-demand **Play EN / Stop EN** button for English Spoken audio via [English Panel & Spoken Bridge](https://github.com/Ironship/WordHunterWoW-ENPanel), live word-by-word Spoken caption highlighting with auto-scroll (`spokenWordHighlight`, on by default), separate **Enable quest audio** / **Enable word audio** switches for the German voice engine, and overlap avoidance for Spoken map panels.
- **Unified look & 7-tab Settings** — Standalone movable Settings window (`/whw settings`, also launched from **Options → AddOns**) with live preview, five background styles (`native` light parchment, `tooltip`, `dialog` dark sepia [default], `solid`, `midnight`), opacity slider, natural/vivid palettes plus custom colour pickers, **Button style** (`Blizzard (red)` or `Match`), separate **Text size** (`pt`) and **Window size** (`%`) sliders, and **Reading mode** dimmer.
- **Bulk resets with Undo** — **Settings → Data** groups **Reset words**, **Difficult words**, and **Collected text**. Resetting meanings/notes or statuses previews how many words (and player-owned words) will change, stores a backup, and lets you restore it with **Undo last reset** or `/whw undo`.
- **Full controller & keybind support** — 16 WoW keybindings (**Options → Key Bindings → AddOns**), automatic Xbox/PlayStation glyphs via `InputIconTextureSetUtility` (and Forever Gamepad Mode polling), and seamless **ConsolePort** interface cursor registration.

Buttons stay in English. Quest text stays in the language set in WoW.

## Quest library & native archive

Open `/whw quests`, or click the **WordHunterWoW book side tab** beside the Quest Log (leaves space for neighbour tabs such as Lorever; NPC tabs shift beside `QuestModelScene` when shown).

- **Three right-edge book tabs:** **My quests** (with *Show only current quests in quest log* toggle), **All in game quests**, and **Words** (same fast list/editor inline).
- **Bilingual search & variant collapsing:** Search in English, your learning language, or by quest ID. Same-title variants collapse into one row with expandable **variants >**; opening a collapsed group prefers an active quest in your log.
- **Catalog passage cycling:** Cycle **Offer / Progress / Completion / Source field / Title** in the reader footer without modifying Blizzard's quest log or completion flags. Clicking the bottom-right arrow side tab returns to the library preserving tab, search, and page.
- **Synchronous offer archiving:** Native NPC offers (`QUEST_DETAIL` / `QUEST_ACCEPTED`), progress/turn-in lines, and safe quest-log reads are archived locally (with player name scrubbed to `<name>`) even when optional corpus harvesting is off. Quest-history syncing runs on initial load and after quest-log updates rather than every loading screen.
- **English & MultiLanguage fallbacks:** With [English Quest Panel](https://github.com/Ironship/WordHunterWoW-ENPanel) installed, missing quests fall back to English (marked **read only** for non-English target languages so words aren't mixed across languages). With a German dictionary or MultiLanguage source, matching German Classic/Forever texts fill in missing passages with source notices.

## Controller & keybinds

Assign shortcuts under **Options → Key Bindings → AddOns**:
- **WordHunterWoW** (13 bindings): `Toggle quest reader`, `Toggle quest library`, `Toggle word list`, `Toggle statistics`, `Play / stop Spoken quest audio`, `Play / stop English Spoken audio`, `Copy quest text`, `Toggle reading mode`, `Open settings`, `Previous word`, `Next word`, `Save word`, `Close window`.
- **QuestWordHunter Voice** (3 bindings): `Pause / resume voice`, `Replay passage`, `Stop voice`.

Default controller navigation (disabled while ConsolePort's cursor is active; explicit bindings take priority):
- **Quest Log / NPC (reader closed):** `X` / Square opens Reader · `Y` / Triangle opens Quest Library (Quest Log).
- **Reader:** `D-pad` moves between words · `A` / Cross opens word · `B` / Circle closes · `X` toggles Word List · `Y` toggles Reading Mode · `LB`/`RB` scrolls page · `L3` plays/stops Spoken quest audio · `R3` opens Stats · `View`/`Back` copies quest text · `RT` pauses/resumes voice engine · `LT` replays voice engine (or triggers **Play EN** when voice replay is unavailable or quest audio is off).
- **Editor & Recall:** `Left`/`Right` picks status or rating (`1–5`) · `LB`/`RB` steps Previous/Next word · `A` saves/rates · `B` cancels (`Not now`).
- **Library / Lists / Settings / Stats:** `D-pad` navigates · `Left`/`Right` adjusts sliders · `A` activates · `B` closes dropdown/window · `LB`/`RB` switches tabs · `LT`/`RT` changes pages (Library & Word List).

## Commands

`/whw` with nothing after it closes the topmost open window (Word List → Statistics → Reader/Editor), or opens the Reader when none is open.

| Command | What it does |
|---|---|
| `/whw words` · `/whw stats` · `/whw quests` | Toggle Word List, Statistics, or Quest Library |
| `/whw settings [tab]` (aliases: `config`, `options`) | Toggle Settings, optionally jumping to a tab (`appearance`, `sizes`, `panel`, `learning`, `data`/`collecting`, `controller`, `about`) |
| `/whw lang [locale]` | Show or set target language (`enUS`, `enGB`, `deDE`, `frFR`, `esES`, `esMX`, `itIT`, `ptBR`; unique prefix works) |
| `/whw read` (alias: `reading`) | Toggle reading mode dimmer |
| `/whw bg <style>` | Set background style (`native`, `tooltip`, `dialog`, `solid`, `midnight`) |
| `/whw opacity <0-100>` (alias: `alpha`) | Show or set frame opacity |
| `/whw recall [on\|off]` | Show or toggle the recall check |
| `/whw difficult [export]` | Count difficult words or open 6-column TSV export box |
| `/whw harvest [on\|off\|export\|clear]` | Control optional local corpus collection (`WHC2`) |
| `/whw undo` | Undo the last bulk reset of meanings/notes or statuses |
| `/whw reset` (alias: `resetlayout`) | Reset all window positions and sizes |
| `/whw reload` · `/whw export` | Flush `WordHunterWoWExport` (`WHW3`) immediately for the active target language (also flushed on logout) |
| `/whw diag` | Print client, settings, and addon diagnostics for bug reports |

## Install

Extract into `_retail_\Interface\AddOns\`, `_classic_era_\Interface\AddOns\`, or `_forever_\Interface\AddOns\` (the package ships matching `_Mainline`, `_Vanilla`, and `_Camelot` manifests):

1. Set WoW's text language and QuestWordHunter's **Target language** to match (`/whw lang`).
2. Open a quest or NPC dialogue and click the **WordHunterWoW - Reader** book tab.
3. Click a word, check or enter a meaning, and save.

*Note on desktop Word Hunter export:* `WordHunterWoWExport` uses the `WHW3` format and contains only the **currently active target language**. It is flushed automatically on logout, or immediately with `/whw reload` / `/whw export`.

## Add a dictionary & companion addons

Dictionary packs load with the game (no `LoadOnDemand`, which was removed to avoid Blizzard's dangerous-scripts warning and `ADDON_ACTION_FORBIDDEN`):

| Addon | Details |
|---|---|
| [German](https://github.com/Ironship/WordHunterWoW-Dictionary-DE) | 122,058 entries — 73,863-word hand-checked core plus expanded public corpus glosses; also hosts the German voice engine |
| [French](https://github.com/Ironship/WordHunterWoW-Dictionary-FR) | 73,447 entries, machine-translated then hand-reviewed (proper names excepted) |
| [Spanish](https://github.com/Ironship/WordHunterWoW-Dictionary-ES) · [Italian](https://github.com/Ironship/WordHunterWoW-Dictionary-IT) · [Portuguese](https://github.com/Ironship/WordHunterWoW-Dictionary-PTBR) | Spanish 77,845 (EU) / 76,911 (LatAm) · Italian 80,143 · Portuguese 63,990 — machine-translated |
| [English Quest Panel & Spoken Bridge](https://github.com/Ironship/WordHunterWoW-ENPanel) | Side-by-side English quests & NPC gossip, sentence/word highlighting, spell/NPC tooltips, and on-demand **Play EN** Spoken audio bridge |

## Helping fill the gaps

Blizzard's API omits quest objectives, progress lines, hand-in text, and NPC chatter. **Settings → Data → Collect quest and NPC text** (off by default) saves passages you read locally into `WordHunterWoWCorpus`, scrubbing your character name to `<name>`. Nothing is ever uploaded automatically — export manually with `/whw harvest export`.

## Supported versions & credits

- **Retail:** `12.1.0` / `12.1.5` / `12.1.7` (`120100`, `120105`, `120107`)
- **Classic Era:** `1.15.9` (`11509`), including Season of Discovery
- **WoW Forever / Camelot:** `16001`

Settings window layout adapted from [DoesItDie](https://github.com/Ironship/DoesItDie) by Joe Greive (MIT).

MIT license — see [LICENSE](LICENSE). Issues & source: [github.com/Ironship/WordHunterWoW](https://github.com/Ironship/WordHunterWoW)
