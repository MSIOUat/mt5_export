# Abgleich US_MR_EA im MT5-Strategietester gegen die 105 Referenz-Trades (03.12.2026)

**Ergebnis: USTEC 52/53 = 98,1 % identisch (Einstieg UND Ausstieg), US500 52/52 = 100 %. Ziel ≥ 90 % erreicht.**
Alle 105 Einstiegsdaten stimmen (100 %). Die einzige Abweichung ist eine Zählfrage bei der 10-Tage-Grenze (siehe unten).

## Wie getestet wurde

- **EA:** `US_MR_EA.mq5` unverändert (Logik, Parameter und Code 1:1). Kompiliert mit MetaEditor des Prüfstands: 0 Fehler, 0 Warnungen. Es wurde kein Auswertungscode ergänzt: Die Zahlen stammen aus dem eigenen CSV-Protokoll des EA (`MQL5/Files/US_MR_<Symbol>.csv` im Tester-Agenten), Kopie in `tester/`.
- **Prüfstand:** Server, Terminal 12 (Backtest-Terminal, Konto FTMO-Demo, Anmeldung ungültig, der Tester rechnet aus dem lokalen Speicher). Es wurde kein handelndes Terminal angefasst.
- **Daten:** Terminal 12 hängt an FTMO, die Referenz an IC Markets. Deshalb wurden die **IC-Markets-M1-Bars aus diesem Repo** (`USTEC_M1_2024–2026`, `US500_M1_2024–2026`, Geldkurs, Spread je Bar) als eigene Symbole `USTEC_IC` / `US500_IC` angelegt (`tester/US_MR_Import.mq5`). Die Zeit wurde von UTC in Serverzeit umgerechnet, also New York + 7 h, mit Sommerzeit (`tester/umwandeln.py`). Spezifikation nach `specs.csv`: 2 Stellen, Kontrakt 1, Mindestgröße 0,1, Swap wie IC.
- **Lauf:** M1, **Modell „1 minute OHLC“** (Model=1). Echte Ticks gibt es für ein eigenes Symbol nicht, und die IC-Ticks fehlen im Repo. Der Zeitraum geht vom 01.01.2025 bis zum 03.12.2026, letzter Entscheidungstag ist der 02.12.2026. 0,1 Lot, Magic 551955 / 551956, Einstellungen `tester/test_*.ini`.
- **Abgleich:** `tester/abgleich.py`, je Symbol nach Einstiegs- und Ausstiegsdatum (Entscheidung 22:55 Server = 15:55 NY, gleiches Datum).

## USTEC

- Referenz: 53 Trades, Tester: 54 Trades (+ offen: nein)
- Einstieg UND Ausstieg identisch: 52/53 = 98.1 %
- nur Einstieg identisch: 53/53 = 100.0 %
- Tester-Kennzahlen: Treffer 32/54 = 59 %, Ø brutto +0.522 % je Trade, Summe +28.19 %, Ø Haltetage 2.28
- übersprungene Tage (keine volle Sitzung): keine

| Art | Referenz ein → aus | Tester ein → aus | Beleg (Tester-Log) |
|---|---|---|---|
| Ausstieg anders | 2026-03-12 → 2026-03-27 (IBS aus 0.101) | 2026-03-12 → 2026-03-26 (IBS aus 0.005) | am Ref.-Ausstiegstag: ENTRY IBS 0.101, Kurs 23122.10 vs Vortageshoch 24032.80 |
| zusätzlich im Tester | – | 2026-03-27 → 2026-03-31 (IBS ein 0.101) | Ref. kennt keinen Einstieg; Tester-IBS 0.101 |

## US500

- Referenz: 52 Trades, Tester: 52 Trades (+ offen: nein)
- Einstieg UND Ausstieg identisch: 52/52 = 100.0 %
- nur Einstieg identisch: 52/52 = 100.0 %
- Tester-Kennzahlen: Treffer 33/52 = 63 %, Ø brutto +0.314 % je Trade, Summe +16.31 %, Ø Haltetage 2.27
- übersprungene Tage (keine volle Sitzung): keine

| Art | Referenz ein → aus | Tester ein → aus | Beleg (Tester-Log) |
|---|---|---|---|

## Die eine Abweichung: Zählung der 10 Handelstage (USTEC, Trade vom 12.03.2026)

| Tag | Tester-Log | Haltetage (EA) |
|---|---|---|
| 12.03. | ENTRY, IBS 0,089 | 0 |
| 13.03.–25.03. | HOLD (IBS 0,023–0,671, Kurs nie über dem Vortageshoch) | 1 … 9 |
| **26.03.** | **EXIT, IBS 0,005, 10 Haltetage erreicht** | **10** |
| 27.03. | ENTRY, IBS 0,101 (neuer Trade bis 31.03.) | 0 |

Der EA zählt den Entscheidungstag mit. Am 10. vollen Handelstag nach dem Einstieg greift `held >= InpMaxDays`. Der Backtest schließt erst am 27.03., also am 11. Handelstag, und trägt trotzdem `days = 10` ein. Er zählt den laufenden Tag also nicht mit. Dadurch fehlt im Backtest auch der neue Einstieg vom 27.03.: Am Ausstiegstag gibt es dort keinen Wiedereinstieg.

- Das betrifft nur Trades, die an die 10-Tage-Grenze laufen. 2025–2026 war es genau einer von 105.
- Die Regel wurde nicht geändert. **Zu klären ist, welche Zählung gilt** (EA: Ausstieg am 10. Tag, Backtest: am 11. Tag). Die Live-Umsetzung muss dieselbe Zählung nehmen wie der Backtest, den sie prüfen soll.

## Weitere Befunde

- **Halbtage und Feiertage:** An allen 23 US-Feier- und Halbtagen schreibt der EA im Tester **keine Zeile**, auch kein `SKIP_no_full_session`. Betroffen sind unter anderem 09.01.2025, 03.07., 28.11., 24.12.2025 und 27.11.2026. Grund: Nach Kassaschluss um 13:00 NY kommt um 22:55 kein Kurs mehr, und im Tester ruft weder ein Tick noch der Timer `Decide()` in dieser Minute auf. Die Entscheidung entfällt damit wie vorgesehen. Live (Timer alle 5 s) sollte an solchen Tagen eine SKIP-Zeile erscheinen. Ob das so ist, bleibt live zu prüfen.
- **Kennzahlen aus dem Tester** (Bruttoertrag aus Ausführungskursen, Kauf zum Brief, Verkauf zum Geld):
  - USTEC: 54 Trades, 59 % Treffer, Ø +0,52 %. Referenz für 2025–2026: 53 Trades, 58 %, Ø +0,45 %.
  - US500: 52 Trades, 63 % Treffer, Ø +0,31 %. Referenz: 52 Trades, 63 %, Ø +0,32 %.
  - Die Trefferquoten liegen in beiden Jahren unter den 68 % aus dem Gesamt-Backtest 2017–2026. Das ist für 2 Jahre normale Streuung, gehört aber in die Beobachtung.
- **Kontostand im Tester nicht verwenden:** Bei den eigenen Symbolen rechnet der Tester den Gewinn nicht richtig um (US500 endet auf genau 100.000,00 USD, USTEC auf 99.858,25). Ausgewertet wurde deshalb nur über die Kurse im EA-Protokoll, in Prozent.

## Ungeprüft

- Kein Lauf mit „Every tick based on real ticks“, weil echte IC-Ticks fehlen. Für eine Entscheidung je Tag auf M1-Schlusskursen ist das ohne Einfluss auf die Signale. Slippage und Spread-Spitzen um 22:55 lassen sich damit aber nicht messen.
- Swap- und Dollar-Ergebnisse sind wegen der Gewinnumrechnung (siehe oben) nicht geprüft.
- Der Lauf deckt nur 2025–2026 ab, nicht 2017–2024.
