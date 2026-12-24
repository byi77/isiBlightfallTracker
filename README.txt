isiBlightfallTracker
====================

Current version: 0.7.13 (2026-12-24).

Unholy Death Knight helper for Blightfall (German client: "Seuchensturz").
Shows the expected Blightfall damage, tells you when to press it, and keeps
a local log so the estimate can be checked against what really happened.

The tracker only switches on while you play Unholy with the Blightfall
talent. On a build without Blightfall it stays off (no window, no cue) and
comes back by itself when you talent it again. The Death Knight helpers
(options page) work independently of this.

World of Warcraft Retail 12.1.7 (Midnight; TOC interface 120107). Works in the open world, dungeons,
Mythic+ keystones and raids.


1. What Blightfall does
-----------------------
Dark Transformation puts Blightfall on its button. Blightfall consumes your
plagues (Virulent Plague on every enemy, Dread Plague on one enemy) within
40 yards and deals 100 % of their REMAINING damage at once (200 % until
the hotfix of 2026-10-07).

It does not store damage. You "charge" it by extending your plagues:
Death Coil and Epidemic (and their Forbidden Knowledge versions Necrotic
Coil and Graveyard) add 1 s, Putrefy with Blightburst and Vampiric Strike
with Infliction of Sorrow add 3 s. Without extensions the value
drops with every plague tick. Blightfall stays on the button until you use
it, even after Dark Transformation has ended.

When to press it (current guides and simulations): shortly before the
first of these runs out:
  - Dark Transformation (also extended by 1 s per Death Coil / Epidemic,
    Necrotic Coil / Graveyard),
  - the Soul Reaper debuff (+20 % to Blightfall's damage; up to 3 enemies
    or a boss encounter, Reaping talented),
  - a damage trinket effect.


2. The window
-------------
  [icon]                     ~1.27M   expected Blightfall damage (big number)
  NOW        Transformation ends      signal (filled band in a NOW state)
  Enemies                         12
  Per target                   ~115k
  Dark Transformation            3 s  + bar  time left
  Virulent Plague              15 s  + bar  real time left on your target
  Dread Plague                 15 s  + bar  (modelled without an enemy target)
  Next Transformation           29 s  or "Soul Reaper +20%  4 s" while
                                      the Soul Reaper debuff runs
  --------------------------------
  Erupts                      ~4.25M  plague erupt damage of the last fight
  Actual (estimated)           ~410k  last fight: Blightfall per press
  Predicted                    ~390k  last fight: average prediction at press

The number is grey until Blightfall is available and white once you can
press it. In a "NOW" state the signal row turns into a filled band with a
big "NOW" and the reason, and the frame pulses. The short voice cue
("Go! Go!") only plays for the end of Dark Transformation (see below);
"plagues expiring" and "DT ready soon" show "NOW" without sound.

Soul Reaper expiry only triggers this signal when Dark Transformation also
has at most 3 seconds left (including extensions). Dark Transformation can
trigger on its own in its final 3 seconds or after it ends. The first "NOW"
reason stays latched, except that the DT-end warning overrides an earlier
plague warning. The voice cue is reserved for the final 3 seconds of DT
(including extensions), even if both plagues already expired. It plays at
most once per DT phase: re-applying plagues or extending DT after the cue
does not repeat it. Casting Blightfall consumes the window; only a new Dark
Transformation resets the voice cue. A DT phase that ended out of combat
does not play the cue at the next pull.
When Soul Reaper and DT both have at most 3 seconds left, the eligible Soul
Reaper signal uses that same cue; DT expiry cannot announce a second one.

Putrefy with Blightburst re-applies plagues that are not ticking (both
plagues on your target) and extends the ones that are by 3 s. Guides
follow Blightfall with Putrefy, so the plague rows fill up again right
after Blightfall.

Drag the window with the left mouse button. Size, background
transparency, border, lock, sound, channel and language are set in the
options page (see section 5). A size change keeps the left edge of the
window in place; the window grows to the right and down. Above 50 %
background transparency all text gets an outline so it stays readable
over the game world.


3. Which numbers you can trust, and which are estimates
--------------------------------------------------------
RELIABLE (taken directly from the game or from your own casts):
  - Blightfall ready / not ready        your own Dark Transformation cast
  - Dark Transformation bar             15 s from your cast, +1 s per Death
                                        Coil or Epidemic while it runs
  - Soul Reaper time                    8 s from your Soul Reaper cast
  - The "NOW" signal timing             rules above, from your own casts
  - Enemies                             enemies in combat with a VISIBLE
                                        nameplate (turn on enemy nameplates).
                                        LIMITED on training dummies: the game
                                        counts only one dummy nameplate, so a
                                        multi-target dummy test shows 1 enemy
                                        and a too low all-target value. Judge
                                        multi-target in dungeon pulls.
  - Erupts (after combat)               Blizzard damage meter, exact
  - Virulent Plague / Dread Plague      real time left of YOUR plagues on
    (with an enemy target)              your target, shown by the game's
                                        own aura display

APPROXIMATE:
  - Next Transformation                 assumes the base 45 s cooldown;
                                        cooldown reductions are not tracked

ESTIMATED (shown with "~"):
  - The big number and "Per target"
  - Virulent Plague / Dread Plague without an enemy target (modelled
    from your casts)
  - Actual (estimated) and Predicted


4. Why some numbers can only be estimated
-----------------------------------------
Since patch 12.0 Blizzard hides most combat data from addons ("secret
values"). In combat, and always inside Mythic+ and raid encounters, an
addon may not read:
  - the auras on enemies (so not the remaining time or tick damage of
    your plagues),
  - your own stats (attack power, versatility, mastery),
  - the damage meter values and spell IDs,
and the combat log is no longer available to addons at all.

So the addon cannot simply read "how much is left on your plagues". It
rebuilds that from what it may see:
  - your own casts (Outbreak, Scourge Strike, Vampiric Strike, Death Coil,
    Epidemic, Putrefy, Soul Reaper, Dark Transformation, Blightfall),
  - the live tooltip of your plagues, which the game still computes with
    your current stats and talents,
  - a correction factor the addon learns after single-target fights by
    comparing its expectation with the damage meter (which is readable
    again after combat).

"Actual (estimated)" is an estimate too: Blightfall has no damage meter line of
its own. Its damage is counted together with the erupts of Scourge
Strike, Vampiric Strike and Putrefy (Blightburst: 35 % of the next
3 s of each plague). The addon subtracts a calculated share for those.
That works reasonably on a single target; in large
pulls other erupt sources hit many targets and the value becomes
unreliable.

"Enemies" is an upper bound for the multi-target value: which enemies
actually carry Virulent Plague is hidden in combat.


5. Options and commands (optional - nothing needs to be typed)
---------------------------------------------------------------
Options page: Esc > Options > AddOns > isiBlightfallTracker (or /ibt options)
  General         language: automatic (game language), English, Deutsch, 简体中文
  DK helpers      Soul Reaper cross (7 s after DT and 7 s before next DT),
                  Putrefy cross (15 s before DT; bank at most one charge),
                  mute Riders of the Apocalypse horse sounds,
                  movable warning when your Unholy ghoul is missing.
                  Existing isiLive choices and ghoul position are imported
                  once when isiLive is loaded; all four helpers are disabled
                  in isiLive. On a fresh install these options default to off.
  Warning crosses One visible button per spell. Automatic prefers an addon
                  bar (Bartender4, ElvUI, Dominos, YUI or EllesmereUI).
                  You can also restrict warnings to Blizzard or addon bars.
                  Buttons are prepared outside combat. After a mid-fight
                  reload the crosses return when combat ends.
  Reduce work     Optional, off by default. From the next pull, use cached
                  spell descriptions and read the meter after combat.
                  Temporary buffs may be missed. A reload during a fight
                  can leave the estimate unavailable until combat ends.
  Voice cue       on/off, sound, sound channel, "Play sound" test button
    Sound:        the voice "Go! Go!" (default), built-in game sounds
                  (raid warning, ready check, alarm clock, boss whisper),
                  or any sound of an installed shared-media sound pack
                  Own sounds: put the .ogg/.mp3 into a SharedMedia addon
                  (e.g. Interface\AddOns\SharedMedia_MyMedia\sound\)
                  and register it there; new files need a game restart.
                  The options page shows this note under the sound list.
    Channel:      Master (default), Effects, Dialog, Ambience, Music -
                  the cue follows that channel's volume slider
  Window          show only in combat, show only when Blightfall is
                  ready (from Dark Transformation until you cast it),
                  lock, border, size, background transparency,
                  reset position
  Log             record a local log (default: off)

Commands:
  /ibt                 mode, calibration, log and window setting, last errors
  /ibt options         open the options page
  /ibt combat on|off   show the window only in combat (default: off)
  /ibt ready on|off    show the window only while Blightfall is ready
                       (default: off; German alias: /ibt bereit an|aus)
  /ibt log on|off      record the log (default: off)
  /ibt sound           voice cue on/off (plays it once when switched on)
  /ibt test            run a self-test (written to the log if it is on)
  /ibt reset           reset the window position
  German aliases: "an" / "aus" instead of "on" / "off".


6. Self-test and log
--------------------
The log is OFF by default. Switch it on with /ibt log on if you want to
check the estimate or report a problem. When on, the addon checks what the
game allows right now (at login, at every combat start, keystone start and
boss pull) and writes a log:
casts, estimates, signals and the damage meter result after each fight.
Values the game hides are never stored. The log stays on your computer in
  WTF\Account\<account>\SavedVariables\isiBlightfallTracker.lua
(last 10 sessions). It is written on /reload or logout.


7. Languages
------------
The window follows the game client by default (English fallback). Choose
English, Deutsch or 简体中文 in the options to override it. Window and chat
text switch immediately. Reload the UI to update the options page.
Damage estimates use English, German or Simplified Chinese spell descriptions
regardless of the UI setting. Unsupported text leaves the timing signal active.
Enable the optional 万 format under Window to display 105,000 as 10.5万.
Values below 10,000 stay unscaled. Restricted values keep the game format.

简体中文
在 /ibt options 中选择简体中文，或使用国服客户端的自动选项。
在“窗口”中可勾选“伤害数字用「万」显示”。带 ~ 的数字为估算值。
原作者 mematiWoW · ty666 汉化与适配 · 免费分享，请勿二次倒卖。


8. Safety
---------
Built for the 12.x addon restrictions: no combat log, no protected
actions, all hidden values are only passed to the display or skipped.
Every handler runs behind an error guard: a failing part is logged and
switched off instead of showing Lua errors. The window then says "error:
type /ibt", and /ibt lists the last errors, also with the log off.
The real plague time uses the game's own aura display. It is set up out
of combat only (after a /reload in combat: when combat ends); the addon
configures it once and never touches it again, because the game locks it
while auras are hidden (combat, Mythic+). If it cannot be set up, the
plague rows show the modelled time.


-----------------------------------------------------------------------
Deutsch - Kurzfassung
-----------------------------------------------------------------------
Zeigt den erwarteten Schaden von Seuchensturz, sagt mit Signal und
Ansage "Go! Go!", wann du zünden sollst, und protokolliert alles lokal.
Aktiv nur als Unheilig mit dem Talent Seuchensturz; ohne das Talent bleibt
der Tracker aus und schaltet sich beim Zurückskillen von selbst wieder ein.

Zündsignal: kurz vor Ende der Dunklen Verwandlung, kurz vor Ende des
Seelenernter-Debuffs (mit Talent "Reaping"; bei bis zu 3 Gegnern oder in
jedem Bosskampf, auch mit Adds; nur wenn DT ebenfalls höchstens 3 Sekunden
Restzeit hat, inklusive Verlängerungen), oder bevor die Seuchen auslaufen.

Die Ansage ist für die letzten 3 Sekunden von DT reserviert, inklusive
Verlängerungen, auch wenn beide Seuchen vorher ausgelaufen sind. Das DT-Ende
hat Vorrang vor einer früheren Seuchenwarnung. Pro DT-Phase ertönt die Ansage
höchstens einmal, auch nach neu gesetzten Seuchen oder einer nachträglichen
DT-Verlängerung. Nur eine neue Dunkle Verwandlung setzt die Ansage zurück.
Bei "JETZT" wird die Signalzeile zu einem hellen Balken mit dem Grund daneben.
Seuchenwarnung und "DT bald bereit" zeigen "JETZT" ohne Ansage. Endet eine
DT-Phase außerhalb des Kampfes, kommt beim nächsten Pull keine Ansage.
Seelenernter zählt nur, wenn Seelenernter und DT beide höchstens 3 Sekunden
Restzeit haben; seine Ansage teilt dieselbe Sperre mit dem DT-Ende.
Putrefy (mit Blightburst) setzt fehlende Seuchen neu
und verlängert laufende um 3 s. Seuchensturz verbraucht das
Fenster; eine neue Dunkle Verwandlung startet ein neues.

Verlässlich: Bereitschaft, DT-Balken (15 s + 1 s je Todesmantel/Epidemie),
Seelenernter-Zeit, Zündsignal, Gegnerzahl (sichtbare Namensplaketten),
Ausbrüche nach dem Kampf. Ungefähr: Nächste Verwandlung.
Virulente Seuche / Schreckensseuche: echte Restzeit auf deinem Ziel (ohne
feindliches Ziel aus deinen Zaubern gerechnet).
Geschätzt (mit "~"): große Zahl, Pro Ziel, Ist (geschätzt), Vorhersage.

Warum: Seit Patch 12.0 verbirgt Blizzard Kampfdaten vor Addons (Gegner-
Auren, eigene Werte, Damage Meter, Kampflog). Das Addon rechnet deshalb
aus deinen eigenen Zaubern, dem Live-Tooltip deiner Seuchen und einem
selbst gelernten Korrekturfaktor. Seuchensturz hat im Damage Meter keine
eigene Zeile, daher ist auch "Ist" nur gerechnet - im Einzelziel brauchbar,
in großen Packs nicht.

Einstellungen: Esc > Optionen > AddOns > isiBlightfallTracker (oder
/ibt optionen): Sprache (automatisch, English, Deutsch, 简体中文), Ansage an/aus, Sound (Sprache, Spielsounds oder Sounds aus
einem Shared-Media-Soundpaket; eigene Sounds in ein SharedMedia-Addon
legen und dort registrieren, Hinweis unter der Soundauswahl), Soundkanal (Standard Master), Testsound;
Fenster nur im Kampf, nur wenn Seuchensturz bereit (ab Dunkler
Verwandlung bis zum Zünden), sperren, Rahmen, Größe, Hintergrund-
Transparenz, Position zurücksetzen; Log (Standard aus). Beim Ändern der
Größe bleibt der linke Rand stehen. Ab 50 % Transparenz bekommt die
Schrift eine Kontur.
Befehle: /ibt combat an|aus, /ibt bereit an|aus, /ibt log an|aus,
/ibt sound, /ibt test, /ibt reset. /ibt allein zeigt den Status und die
letzten Fehler, auch bei ausgeschaltetem Log.

Seuchensturz verursacht seit dem Hotfix vom 2026-10-07 100 % des
restlichen Seuchenschadens (vorher 200 %); die Schätzung ist angepasst.
