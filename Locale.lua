local _, ns = ...

-- UI strings in English and German. The language follows the game client
-- (German client -> German, every other locale -> English) unless the player
-- picks one on the options page. On-screen strings are written out in full
-- (no abbreviations) and must fit the window (see tests/test_layout.lua).

local enUS = {
  OPT_SECTION_DK = "Death Knight helpers",
  OPT_CROSS_BARS = "Warning cross location",
  OPT_CROSS_BARS_TIP = "Show one cross per spell. Automatic prefers a visible addon button and falls back to Blizzard. Changes apply outside combat.",
  CROSS_AUTO = "Automatic",
  CROSS_NATIVE = "Blizzard bars only",
  CROSS_ADDON = "Addon bars only",
  OPT_DK_SOUL_REAPER = "Soul Reaper button cross",
  OPT_DK_SOUL_REAPER_TIP = "Shows a red cross for 7 seconds after Dark Transformation and during the last 7 seconds before its next cooldown ends.",
  OPT_DK_PUTREFY = "Putrefy button cross",
  OPT_DK_PUTREFY_TIP = "Shows a red cross in the last 15 seconds before Dark Transformation when at most one Putrefy charge remains. Unreadable charges keep the warning.",
  OPT_DK_HORSE = "Mute Riders of the Apocalypse horse sounds",
  OPT_DK_HORSE_TIP = "Mutes the three established horse summon sounds.",
  OPT_DK_GHOUL = "Show missing-ghoul reminder",
  OPT_DK_GHOUL_TIP = "Shows a movable warning when your Unholy ghoul is missing. Drag it to save its position.",
  VIP_DK_GHOUL_REMINDER_TEXT = "SUMMON GHOUL",

  -- signal row
  SIGNAL_IDLE = "not ready",
  SIGNAL_NO_PLAGUES = "no plagues",
  SIGNAL_CHARGING = "charging ...",
  SIGNAL_NOW = "NOW", -- big word on the highlighted band, the reason next to it
  SIGNAL_NOW_DT_ENDING = "Transformation ends",
  SIGNAL_NOW_SOUL_REAPER = "Soul Reaper ends",
  SIGNAL_NOW_DT_READY = "Transformation ready",
  SIGNAL_NOW_PLAGUES_EXPIRING = "plagues ending",
  SIGNAL_STOPPED = "error: type /ibt",
  -- table rows (label left, value right)
  ROW_ENEMIES = "Enemies",
  ROW_PER_TARGET = "Per target",
  ESTIMATE_OFF = "estimate off",
  BAR_DT = "Dark Transformation",
  BAR_VP = "Virulent Plague",
  BAR_DP = "Dread Plague",
  ROW_SOUL_REAPER = "Soul Reaper",
  ROW_SOUL_REAPER_BONUS = "Soul Reaper +20%",
  ROW_DT_CD = "Next Transformation",
  ROW_ERUPTS = "Erupts",
  ROW_REAL = "Actual (estimated)",
  ROW_PREDICTED = "Predicted",
  SECONDS_FMT = "%d s", -- whole seconds, like the game's own aura timers
  VALUE_READY = "ready",
  VALUE_LOCKED = "locked",
  -- chat (/ibt)
  DIAG_FMT = "%s  |  Calibration %s  |  Log %s  |  Window: %s",
  MODE_ESTIMATE = "estimate",
  MODE_TIMING = "timing only",
  CALIB_NEW = "new",
  ERROR_FMT = "error (%dx) in %s: %s",
  ERROR_SITE_OFF = "%s is switched off until the next /reload",
  DROPPED_FMT = " (+%d)",
  SOUND_ON = "voice cue on",
  SOUND_OFF = "voice cue off",
  SELFTEST_FMT = "self-test done, tooltip %s/%s",
  SELFTEST_NOLOG = "the log is off - /ibt log on to record it",
  HELP = "/ibt options  ·  /ibt combat on|off  ·  /ibt ready on|off  ·  /ibt log on|off  ·  /ibt sound  ·  /ibt test  ·  /ibt reset",
  LOG_ON = "log on (new session; written on /reload or logout)",
  LOG_OFF = "log off",
  COMBAT_ONLY_ON = "window only in combat",
  COMBAT_ONLY_OFF = "window always visible",
  READY_ONLY_ON = "window only while Blightfall is ready",
  READY_ONLY_OFF = "window also shown while Blightfall is not ready",
  STATE_OFF = "off",
  WINDOW_COMBAT_ONLY = "combat only",
  WINDOW_ALWAYS = "always",
  WINDOW_READY_ONLY_SUFFIX = ", only when Blightfall is ready",
  OPTIONS_UNAVAILABLE = "the options page is not available in this client",
  INACTIVE_NO_TALENT = "inactive: Blightfall is not talented (switches on by itself when you talent it)",
  -- sounds and channels
  SOUND_GOGO = "Voice: Go! Go!",
  SOUND_RAID_WARNING = "Raid warning",
  SOUND_READY_CHECK = "Ready check",
  SOUND_ALARM = "Alarm clock",
  SOUND_BOSS_WHISPER = "Boss whisper",
  CHANNEL_MASTER = "Master",
  CHANNEL_SFX = "Effects",
  CHANNEL_DIALOG = "Dialog",
  CHANNEL_AMBIENCE = "Ambience",
  CHANNEL_MUSIC = "Music",
  -- options page
  OPT_SECTION_GENERAL = "General",
  OPT_REDUCE_WORK = "Reduce work in combat",
  OPT_REDUCE_WORK_TIP = "Use cached spell descriptions and defer meter reads until after combat. Estimates may miss temporary buffs. Takes effect on the next pull.",
  OPT_LANGUAGE = "Language",
  OPT_LANGUAGE_TIP = "Language of the window and the chat messages. The options page itself switches after the next /reload.",
  OPT_LANGUAGE_NOTE = "The window switches at once; this options page needs a /reload to switch language.",
  LANGUAGE_AUTO = "Automatic (game language)",
  OPT_SECTION_SOUND = "Voice cue",
  OPT_SOUND_ENABLED = "Play cue on NOW",
  OPT_SOUND_ENABLED_TIP = "Plays the cue once when the signal switches to NOW.",
  OPT_SOUND_CHOICE = "Sound",
  OPT_SOUND_CHOICE_TIP = "The voice cue, a built-in game sound, or a sound from an installed shared-media sound pack.",
  OPT_SOUND_CHOICE_NOTE = "Own sounds: put the .ogg/.mp3 into a SharedMedia addon (e.g. Interface\\AddOns\\SharedMedia_MyMedia\\sound\\) and register it there. New files need a game restart.",
  OPT_SOUND_CHANNEL = "Sound channel",
  OPT_SOUND_CHANNEL_TIP = "Its volume follows this channel's slider in the game's sound settings. Default: Master.",
  OPT_SOUND_TEST = "Test",
  OPT_SOUND_TEST_BUTTON = "Play sound",
  OPT_SOUND_TEST_TIP = "Plays the selected sound on the selected channel.",
  OPT_SECTION_WINDOW = "Window",
  OPT_COMBAT_ONLY = "Show only in combat",
  OPT_COMBAT_ONLY_TIP = "Hides the window out of combat.",
  OPT_READY_ONLY = "Show only when Blightfall is ready",
  OPT_READY_ONLY_TIP = "Shows the window from Dark Transformation until you cast Blightfall and hides it the rest of the time. Can be combined with \"Show only in combat\".",
  OPT_LOCKED = "Lock window",
  OPT_LOCKED_TIP = "The window can no longer be dragged and lets mouse clicks pass through.",
  OPT_BORDER = "Show border",
  OPT_BORDER_TIP = "Thin border around the window.",
  OPT_SCALE = "Size",
  OPT_SCALE_TIP = "Scales the whole window.",
  OPT_TRANSPARENCY = "Background transparency",
  OPT_TRANSPARENCY_TIP = "0% = solid background, 100% = no background. Above 50% the text gets an outline so it stays readable.",
  OPT_RESET_POSITION = "Position",
  OPT_RESET_POSITION_BUTTON = "Reset",
  OPT_RESET_POSITION_TIP = "Moves the window back below the screen centre.",
  OPT_SECTION_LOG = "Log",
  OPT_LOG = "Record log",
  OPT_LOG_TIP = "Writes a local session log (SavedVariables) for checking the estimate. Off by default.",
}

local deDE = {
  OPT_SECTION_DK = "Todesritter-Hilfen",
  OPT_CROSS_BARS = "Position der Warnkreuze",
  OPT_CROSS_BARS_TIP = "Ein Kreuz pro Zauber. Automatisch bevorzugt sichtbare Addon-Tasten und nutzt sonst Blizzard-Tasten. Änderungen gelten außerhalb des Kampfes.",
  CROSS_AUTO = "Automatisch",
  CROSS_NATIVE = "Nur Blizzard-Leisten",
  CROSS_ADDON = "Nur Addon-Leisten",
  OPT_DK_SOUL_REAPER = "Kreuz auf Seelenernter",
  OPT_DK_SOUL_REAPER_TIP = "Zeigt ein rotes Kreuz für 7 Sekunden nach Dunkler Verwandlung und in den letzten 7 Sekunden vor ihrer nächsten Bereitschaft.",
  OPT_DK_PUTREFY = "Kreuz auf Putrefy",
  OPT_DK_PUTREFY_TIP = "Zeigt ein rotes Kreuz in den letzten 15 Sekunden vor Dunkler Verwandlung, wenn höchstens eine Putrefy-Ladung übrig ist. Bei unlesbaren Ladungen bleibt die Warnung.",
  OPT_DK_HORSE = "Pferdeklänge der Reiter der Apokalypse stummschalten",
  OPT_DK_HORSE_TIP = "Schaltet die drei bisherigen Pferde-Beschwörungsklänge stumm.",
  OPT_DK_GHOUL = "Warnung bei fehlendem Ghoul",
  OPT_DK_GHOUL_TIP = "Zeigt eine verschiebbare Warnung, wenn dein Unheilig-Ghoul fehlt. Die Position wird beim Verschieben gespeichert.",
  VIP_DK_GHOUL_REMINDER_TEXT = "GHOUL BESCHWÖREN",

  -- signal row
  SIGNAL_IDLE = "nicht bereit",
  SIGNAL_NO_PLAGUES = "keine Seuchen",
  SIGNAL_CHARGING = "laden ...",
  SIGNAL_NOW = "JETZT", -- big word on the highlighted band, the reason next to it
  SIGNAL_NOW_DT_ENDING = "Verwandlung endet",
  SIGNAL_NOW_SOUL_REAPER = "Seelenernter endet",
  SIGNAL_NOW_DT_READY = "Verwandlung bereit",
  SIGNAL_NOW_PLAGUES_EXPIRING = "Seuchen enden",
  SIGNAL_STOPPED = "Fehler: /ibt eingeben",
  -- table rows (label left, value right)
  ROW_ENEMIES = "Gegner",
  ROW_PER_TARGET = "Pro Ziel",
  ESTIMATE_OFF = "Schätzung aus",
  BAR_DT = "Dunkle Verwandlung",
  BAR_VP = "Virulente Seuche",
  BAR_DP = "Schreckensseuche",
  ROW_SOUL_REAPER = "Seelenernter",
  ROW_SOUL_REAPER_BONUS = "Seelenernter +20%",
  ROW_DT_CD = "Nächste Verwandlung",
  ROW_ERUPTS = "Ausbrüche",
  ROW_REAL = "Ist (geschätzt)",
  ROW_PREDICTED = "Vorhersage",
  SECONDS_FMT = "%d s", -- whole seconds, like the game's own aura timers
  VALUE_READY = "bereit",
  VALUE_LOCKED = "gesperrt",
  -- chat (/ibt)
  DIAG_FMT = "%s  |  Kalibrierung %s  |  Log %s  |  Fenster: %s",
  MODE_ESTIMATE = "Schätzung",
  MODE_TIMING = "nur Timing",
  CALIB_NEW = "neu",
  ERROR_FMT = "Fehler (%dx) in %s: %s",
  ERROR_SITE_OFF = "%s ist bis zum nächsten /reload abgeschaltet",
  DROPPED_FMT = " (+%d)",
  SOUND_ON = "Ansage an",
  SOUND_OFF = "Ansage aus",
  SELFTEST_FMT = "Selbsttest erledigt, Tooltip %s/%s",
  SELFTEST_NOLOG = "das Log ist aus - mit /ibt log on aufzeichnen",
  HELP = "/ibt optionen  ·  /ibt combat an|aus  ·  /ibt bereit an|aus  ·  /ibt log an|aus  ·  /ibt sound  ·  /ibt test  ·  /ibt reset",
  LOG_ON = "Log an (neue Sitzung; gespeichert bei /reload oder Logout)",
  LOG_OFF = "Log aus",
  COMBAT_ONLY_ON = "Fenster nur im Kampf",
  COMBAT_ONLY_OFF = "Fenster immer sichtbar",
  READY_ONLY_ON = "Fenster nur, wenn Seuchensturz bereit ist",
  READY_ONLY_OFF = "Fenster auch, wenn Seuchensturz nicht bereit ist",
  STATE_OFF = "aus",
  WINDOW_COMBAT_ONLY = "nur Kampf",
  WINDOW_ALWAYS = "immer",
  WINDOW_READY_ONLY_SUFFIX = ", nur wenn Seuchensturz bereit",
  OPTIONS_UNAVAILABLE = "die Einstellungsseite ist in diesem Client nicht verfügbar",
  INACTIVE_NO_TALENT = "inaktiv: Seuchensturz ist nicht geskillt (schaltet sich von selbst ein, sobald du es skillst)",
  -- sounds and channels
  SOUND_GOGO = "Sprache: Go! Go!",
  SOUND_RAID_WARNING = "Schlachtzugswarnung",
  SOUND_READY_CHECK = "Bereitschaftscheck",
  SOUND_ALARM = "Wecker",
  SOUND_BOSS_WHISPER = "Boss-Flüstern",
  CHANNEL_MASTER = "Master",
  CHANNEL_SFX = "Effekte",
  CHANNEL_DIALOG = "Dialog",
  CHANNEL_AMBIENCE = "Umgebung",
  CHANNEL_MUSIC = "Musik",
  -- options page
  OPT_SECTION_GENERAL = "Allgemein",
  OPT_REDUCE_WORK = "Weniger Abfragen im Kampf",
  OPT_REDUCE_WORK_TIP = "Nutzt gespeicherte Zaubertexte und liest die Schadensanzeige erst nach dem Kampf. Temporäre Verstärkungen können fehlen. Gilt ab dem nächsten Kampf.",
  OPT_LANGUAGE = "Sprache",
  OPT_LANGUAGE_TIP = "Sprache des Fensters und der Chatmeldungen. Die Einstellungsseite selbst wechselt nach dem nächsten /reload.",
  OPT_LANGUAGE_NOTE = "Das Fenster wechselt sofort; diese Einstellungsseite braucht für den Sprachwechsel ein /reload.",
  LANGUAGE_AUTO = "Automatisch (Spielsprache)",
  OPT_SECTION_SOUND = "Ansage",
  OPT_SOUND_ENABLED = "Ansage bei JETZT",
  OPT_SOUND_ENABLED_TIP = "Spielt die Ansage einmal, wenn das Signal auf JETZT springt.",
  OPT_SOUND_CHOICE = "Sound",
  OPT_SOUND_CHOICE_TIP = "Die Sprachansage, ein eingebauter Spielsound oder ein Sound aus einem installierten Shared-Media-Soundpaket.",
  OPT_SOUND_CHOICE_NOTE = "Eigene Sounds: .ogg/.mp3 in ein SharedMedia-Addon legen (z. B. Interface\\AddOns\\SharedMedia_MyMedia\\sound\\) und dort registrieren. Neue Dateien brauchen einen Spielneustart.",
  OPT_SOUND_CHANNEL = "Soundkanal",
  OPT_SOUND_CHANNEL_TIP = "Die Lautstärke folgt dem Regler dieses Kanals in den Toneinstellungen des Spiels. Standard: Master.",
  OPT_SOUND_TEST = "Test",
  OPT_SOUND_TEST_BUTTON = "Abspielen",
  OPT_SOUND_TEST_TIP = "Spielt den gewählten Sound auf dem gewählten Kanal.",
  OPT_SECTION_WINDOW = "Fenster",
  OPT_COMBAT_ONLY = "Nur im Kampf anzeigen",
  OPT_COMBAT_ONLY_TIP = "Blendet das Fenster außerhalb des Kampfes aus.",
  OPT_READY_ONLY = "Nur zeigen, wenn Seuchensturz bereit",
  OPT_READY_ONLY_TIP = "Zeigt das Fenster ab Dunkle Verwandlung, bis du Seuchensturz wirkst, und blendet es sonst aus. Kombinierbar mit „Nur im Kampf anzeigen“.",
  OPT_LOCKED = "Fenster sperren",
  OPT_LOCKED_TIP = "Das Fenster lässt sich nicht mehr verschieben und Mausklicks gehen hindurch.",
  OPT_BORDER = "Rahmen anzeigen",
  OPT_BORDER_TIP = "Dünner Rahmen um das Fenster.",
  OPT_SCALE = "Größe",
  OPT_SCALE_TIP = "Skaliert das ganze Fenster.",
  OPT_TRANSPARENCY = "Hintergrund-Transparenz",
  OPT_TRANSPARENCY_TIP = "0% = voller Hintergrund, 100% = kein Hintergrund. Ab 50% bekommt die Schrift eine Kontur, damit sie lesbar bleibt.",
  OPT_RESET_POSITION = "Position",
  OPT_RESET_POSITION_BUTTON = "Zurücksetzen",
  OPT_RESET_POSITION_TIP = "Setzt das Fenster wieder unter die Bildschirmmitte.",
  OPT_SECTION_LOG = "Log",
  OPT_LOG = "Log aufzeichnen",
  OPT_LOG_TIP = "Schreibt ein lokales Sitzungslog (SavedVariables), um die Schätzung zu prüfen. Standardmäßig aus.",
}

ns.LOCALE_TABLES = { enUS = enUS, deDE = deDE }
-- Choices of the language setting; "auto" follows the game client.
ns.LANGUAGES = { "auto", "enUS", "deDE" }

local active = enUS

-- "enUS"/"deDE" as chosen, anything else resolves from the client locale.
local function Resolve(choice)
  if ns.LOCALE_TABLES[choice] then
    return choice
  end
  local client = GetLocale and GetLocale() or "enUS"
  return client == "deDE" and "deDE" or "enUS"
end

-- ns.L is a view of the active table, so a language switch reaches every
-- L.KEY lookup without a reload. A key missing in a translation falls back to
-- English: a nil text would raise and switch the display off.
ns.L = setmetatable({}, {
  __index = function(_, key)
    local text = active[key]
    if text == nil then
      text = enUS[key]
    end
    return text
  end,
})

-- Activates a language choice ("auto", "enUS", "deDE"); returns the tag.
function ns.SetLanguage(choice)
  local tag = Resolve(choice)
  active = ns.LOCALE_TABLES[tag]
  ns.languageTag = tag
  return tag
end

-- The zhCN table is provided by the independent localization change.
local zh = ns.LOCALE_TABLES.zhCN
if zh then
  zh.OPT_CROSS_BARS = "红叉显示位置"
  zh.OPT_CROSS_BARS_TIP = "每个技能只标一个按钮。自动优先选可见的第三方按钮，找不到时用原生按钮。脱战生效。"
  zh.CROSS_AUTO = "自动"
  zh.CROSS_NATIVE = "仅原生动作条"
  zh.CROSS_ADDON = "仅第三方动作条"
  zh.OPT_REDUCE_WORK = "减少战斗中查询"
  zh.OPT_REDUCE_WORK_TIP = "下次进战起复用技能说明，脱战后再读取伤害统计。估算可能无法反映临时增益。"
end

ns.SetLanguage("auto")
