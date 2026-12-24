# WoW 12.2.0: Stand und offene Arbeit

Branch `patch-12.2.0`, abgezweigt von `main` bei 0.7.14. Stand 2026-12-24, Vergleich 12.1.7 (71586) gegen
12.2.0 vom xPTR (71601, Interface `120200`): Blizzards UI-Quellen (`Gethe/wow-ui-source`, `live` und `ptr2`) und
Zauberdaten (wago.tools). **Nichts im Spiel getestet.** Laut Planung Patch Anfang Februar 2027, Saisonstart Mitte
Februar 2027. Diese Datei entfaellt, wenn 12.2.0 erledigt ist.

## Erledigt in diesem Branch

Neuer Unheilig-Set-Bonus, 2 Teile (Zauber 1322191, Item-Set 2116): Geisselstoss verlaengert Seelenernter um 1,5 s,
hoechstens 6-mal (8 s werden bis zu 17 s). Restzeit und +20 % in der Schaetzung folgen dem jetzt. Erkannt wird das
Set an den Item-IDs 281773, 281774, 281775, 281776, 281778; ohne Set aendert sich nichts.

Das Blightfall-Signal kommt dadurch nicht spaeter: es verlangt ohnehin, dass Dunkle Verwandlung hoechstens noch 3 s
laeuft. Ohne die Aenderung waere nur der genannte Grund ("Soul Reaper ends") manchmal falsch gewesen.

## Geprueft, nach Datenlage unkritisch

- Keine genutzte dokumentierte Funktion und kein Event faellt weg.
- Damage Meter: `totalAmount` ist fuer `AbbreviateNumbers` freigegeben (`Format`).
- Aura-Container: alle genutzten Methoden vorhanden.
- 25 Zauber verglichen: Dauer, Abklingzeit und bestehende Effekte gleich. Dread Plague verliert nur im Tooltip den
  Satz zur Explosion. Seelenernter-Debuff 1241521 hat sechs neue Effekte (#8 bis #13), Effekt #3 (+20 %) bleibt.
- Set-Bonus 4 Teile (1322192): eigener Schadenseffekt 1326339, nicht Teil der Seuchen.

## Offen

- [ ] Testserver, 2 Teile: Seelenernter verbraucht Ghul-Stapel und wirkt dafuer Putrefy mit 50 %. Meldet der Client
      dafuer `UNIT_SPELLCAST_SUCCEEDED` und mit welcher ID (1247378, 1277016, 390220)? Verlaengert das die Seuchen um
      je 3 s (Blightburst) und legt sie neu an? Das Kampflog des Addons zeigt die IDs. Kaeme 1247378, zaehlte das
      Modell jeden Einschlag schon jetzt als volles Putrefy.
- [ ] Testserver: Verlaengert auch Vampirstoss (433895, 434422) Seelenernter? Der Text nennt nur Geisselstoss.
      Wenn ja, `SET_12_2_EXTENDERS` in `Model.lua` ergaenzen.
- [ ] Neue Zauber-ID 1301896 "Necrotic Coil": meldet der Client sie als Cast? Dann in `Model.lua` nachtragen.
- [ ] `main` in den Branch holen, Set-Werte und Zauberdaten gegen den dann aktuellen Build neu vergleichen.
- [ ] TOC `120200`, README, CurseForge-Text, Changelog und Version erst zum Patch-Tag und nur auf ausdruecklichen
      Auftrag.
