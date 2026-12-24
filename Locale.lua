local _, ns = ...

-- Follow the client (English fallback) unless the player picks a language
-- on the options page. On-screen strings must fit the window (tests/test_layout.lua).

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
  OPT_DAMAGE_IN_WAN = "Show damage in units of 10,000 (万)",
  OPT_DAMAGE_IN_WAN_TIP = "105,000 becomes 10.5万. Values below 10,000 stay unscaled. Restricted numbers keep the game format.",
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
  OPT_DAMAGE_IN_WAN = "Schaden in Einheiten von 10.000 (万)",
  OPT_DAMAGE_IN_WAN_TIP = "105.000 wird als 10.5万 angezeigt. Unter 10.000 bleibt die Zahl unverändert. Geschützte Werte behalten das Spielformat.",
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

local zhCN = {
  OPT_SECTION_DK = "死亡骑士辅助",
  OPT_DK_SOUL_REAPER = "灵魂收割按键警示",
  OPT_DK_SOUL_REAPER_TIP = "黑暗突变施放后 7 秒内及下次冷却结束前 7 秒内，显示红叉提醒暂缓使用灵魂收割。",
  OPT_DK_PUTREFY = "腐化按键警示",
  OPT_DK_PUTREFY_TIP = "下次黑暗突变前 15 秒内，若腐化最多剩一层充能，则显示红叉。充能不可读时保留警示。",
  OPT_DK_HORSE = "静音天启骑士战马音效",
  OPT_DK_HORSE_TIP = "静音三种战马召唤音效。",
  OPT_DK_GHOUL = "缺少食尸鬼时提醒",
  OPT_DK_GHOUL_TIP = "邪恶食尸鬼缺失时显示可拖动提醒，拖动后保存位置。",
  VIP_DK_GHOUL_REMINDER_TEXT = "召唤食尸鬼",

  -- signal row
  SIGNAL_IDLE = "尚未就绪",
  SIGNAL_NO_PLAGUES = "没有疫病",
  SIGNAL_CHARGING = "积累疫病中…",
  SIGNAL_NOW = "吞病",
  SIGNAL_NOW_DT_ENDING = "黑暗突变将结束",
  SIGNAL_NOW_SOUL_REAPER = "灵魂收割将结束",
  SIGNAL_NOW_DT_READY = "黑暗突变将就绪",
  SIGNAL_NOW_PLAGUES_EXPIRING = "疫病将结束",
  SIGNAL_STOPPED = "出错，请输入 /ibt",
  -- table rows (label left, value right)
  ROW_ENEMIES = "可见敌人数",
  ROW_PER_TARGET = "单体估算",
  ESTIMATE_OFF = "估算不可用",
  BAR_DT = "黑暗突变",
  BAR_VP = "恶性病变",
  BAR_DP = "恐惧瘟疫",
  ROW_SOUL_REAPER = "灵魂收割",
  ROW_SOUL_REAPER_BONUS = "灵魂收割 +20%",
  ROW_DT_CD = "下次黑暗突变",
  ROW_ERUPTS = "疫病爆发",
  ROW_REAL = "战后推算",
  ROW_PREDICTED = "预测均值",
  SECONDS_FMT = "%d 秒",
  VALUE_READY = "已就绪",
  VALUE_LOCKED = "受限",
  -- chat (/ibt)
  DIAG_FMT = "%s  |  校准 %s  |  日志 %s  |  窗口：%s",
  MODE_ESTIMATE = "伤害估算",
  MODE_TIMING = "仅计时",
  CALIB_NEW = "尚未学习",
  ERROR_FMT = "错误（%d 次）发生在 %s，详情为 %s",
  ERROR_SITE_OFF = "%s 已停用，输入 /reload 后恢复",
  DROPPED_FMT = "（另有 %d 条）",
  SOUND_ON = "语音提示已开启",
  SOUND_OFF = "语音提示已关闭",
  SELFTEST_FMT = "自检完成，疫病说明解析结果为 %s / %s",
  SELFTEST_NOLOG = "日志未开启，输入 /ibt log on 开始记录",
  HELP = "/ibt options  ·  /ibt combat on|off  ·  /ibt ready on|off  ·  /ibt log on|off  ·  /ibt sound  ·  /ibt test  ·  /ibt reset",
  LOG_ON = "日志已开启（新会话，/reload 或退出角色时保存）",
  LOG_OFF = "日志已关闭",
  COMBAT_ONLY_ON = "仅在战斗中显示窗口",
  COMBAT_ONLY_OFF = "始终显示窗口",
  READY_ONLY_ON = "仅在吞病就绪期间显示窗口",
  READY_ONLY_OFF = "吞病未就绪时也显示窗口",
  STATE_OFF = "关闭",
  WINDOW_COMBAT_ONLY = "仅战斗中",
  WINDOW_ALWAYS = "始终显示",
  WINDOW_READY_ONLY_SUFFIX = "，仅吞病就绪时",
  OPTIONS_UNAVAILABLE = "当前客户端无法打开选项页",
  INACTIVE_NO_TALENT = "未启用：尚未选择吞病天赋，选中后自动启用",
  -- sounds and channels
  SOUND_GOGO = "原版语音：Go! Go!",
  SOUND_RAID_WARNING = "团队警报",
  SOUND_READY_CHECK = "就位确认",
  SOUND_ALARM = "闹钟",
  SOUND_BOSS_WHISPER = "首领密语",
  CHANNEL_MASTER = "主音量",
  CHANNEL_SFX = "音效",
  CHANNEL_DIALOG = "对话",
  CHANNEL_AMBIENCE = "环境",
  CHANNEL_MUSIC = "音乐",
  -- options page
  OPT_SECTION_GENERAL = "常规",
  OPT_LANGUAGE = "界面语言",
  OPT_LANGUAGE_TIP = "切换窗口和聊天提示语言。技能说明始终使用客户端语言。",
  OPT_LANGUAGE_NOTE = "窗口语言立即切换，选项页需 /reload。带 ~ 的伤害为估算值。",
  LANGUAGE_AUTO = "自动（跟随客户端）",
  OPT_SECTION_SOUND = "语音提示",
  OPT_SOUND_ENABLED = "出现吞病提示时播放声音",
  OPT_SOUND_ENABLED_TIP = "灵魂收割或黑暗突变即将结束时，每轮黑暗突变最多播放一次。",
  OPT_SOUND_CHOICE = "提示声音",
  OPT_SOUND_CHOICE_TIP = "选择内置语音、游戏音效或已安装的共享媒体音效。",
  OPT_SOUND_CHOICE_NOTE = "自定义声音请将 .ogg 或 .mp3 文件放入 SharedMedia 插件的 sound 目录并注册，添加后重启游戏。",
  OPT_SOUND_CHANNEL = "播放声道",
  OPT_SOUND_CHANNEL_TIP = "音量跟随游戏设置中的对应声道，默认使用主音量。",
  OPT_SOUND_TEST = "测试",
  OPT_SOUND_TEST_BUTTON = "播放声音",
  OPT_SOUND_TEST_TIP = "通过选定声道播放选定声音。",
  OPT_SECTION_WINDOW = "窗口",
  OPT_DAMAGE_IN_WAN = "伤害数字用「万」显示",
  OPT_DAMAGE_IN_WAN_TIP = "105000 显示为 10.5万，9999 仍显示为 9999。受限数值沿用游戏格式。",
  OPT_COMBAT_ONLY = "仅在战斗中显示",
  OPT_COMBAT_ONLY_TIP = "离开战斗后隐藏窗口。",
  OPT_READY_ONLY = "仅在吞病就绪时显示",
  OPT_READY_ONLY_TIP = "从黑暗突变施放后显示，直到施放吞病，可与“仅在战斗中显示”同时启用。",
  OPT_LOCKED = "锁定窗口",
  OPT_LOCKED_TIP = "禁止拖动窗口，鼠标点击可穿透。",
  OPT_BORDER = "显示边框",
  OPT_BORDER_TIP = "显示窗口细边框。",
  OPT_SCALE = "窗口大小",
  OPT_SCALE_TIP = "按比例缩放整个窗口。",
  OPT_TRANSPARENCY = "背景透明度",
  OPT_TRANSPARENCY_TIP = "0% 为不透明，100% 为无背景，超过 50% 时文字增加描边。",
  OPT_RESET_POSITION = "窗口位置",
  OPT_RESET_POSITION_BUTTON = "重置位置",
  OPT_RESET_POSITION_TIP = "将窗口移回屏幕中央下方。",
  OPT_SECTION_LOG = "本地日志",
  OPT_LOG = "记录日志",
  OPT_LOG_TIP = "将公开可读的诊断记录保存在本机 SavedVariables 中，默认关闭。",
}

ns.LOCALE_TABLES = { enUS = enUS, deDE = deDE, zhCN = zhCN }
-- Choices of the language setting; "auto" follows the game client.
ns.LANGUAGES = { "auto", "enUS", "deDE", "zhCN" }

local active = enUS

-- Use a supported language as chosen, anything else resolves from the client locale.
local function Resolve(choice)
  if ns.LOCALE_TABLES[choice] then
    return choice
  end
  local client = GetLocale and GetLocale() or "enUS"
  return ns.LOCALE_TABLES[client] and client or "enUS"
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

-- Activates a language choice; returns the tag.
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

-- Chinese glyphs need the font Blizzard ships for them. It draws smaller than
-- Friz Quadrata, so small texts get 2 px more (Blizzard does the same).
-- hasWan: a damage amount that may end in the Chinese unit.
local CHINESE_FONT = "Fonts\\ARKai_T.ttf"
function ns.FontFor(path, size, hasWan)
  local chinese = active == zhCN or (hasWan and ns.Settings.Get("damageInWan"))
  if chinese or path:lower():find("arkai", 1, true) then
    return chinese and CHINESE_FONT or path, size <= 16 and size + 2 or size
  end
  return path, size
end

ns.SetLanguage("auto")
