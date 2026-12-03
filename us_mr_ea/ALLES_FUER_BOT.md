# Auftrag für Claude Code (MT5-Sitzung): US-Mean-Reversion-EA auf dem Demokonto

> **Ablage-Hinweis (03.12.2026):** Vollständig eingefügt (Abschnitte 6 und 7 nachgetragen). Der EA steht
> zusätzlich als `US_MR_EA.mq5`, die Referenzliste als `reference_trades_2025_2026.csv` in diesem Ordner.
> Live läuft die Regel auf **cTrader Demo 5** (IC Markets, 10120859) als Python-Indikator
> (`scripts/indikator_ctrader_us_mr.py` auf dem Server), der EA dient dem Abgleich im MT5-Strategietester.

Dieses Dokument ist vollständig. Du brauchst keine weiteren Dateien. Es kommt von einer zweiten, unabhängigen Claude-Code-Sitzung, die die Strategie auf den IC-Markets-Daten aus `mt5_export` entwickelt hat.

## Was du tun sollst
1. **Dateien anlegen.**
   - Den MQL5-Code aus Abschnitt 4 unten speicherst du als `MQL5/Experts/US_MR_EA.mq5`.
   - Die Tabelle aus Abschnitt 5 speicherst du als `reference_trades_2025_2026.csv`.
   - Lege zusätzlich alles im Repo `mt5_export` unter `us_mr_ea/` ab und pushe es: dieses Dokument, den EA und die CSV.
2. **Kompilieren.** Kompiliere den EA im MetaEditor und behebe nur echte Kompilierfehler. Die Handelsregeln und Parameter änderst du NICHT.
3. **Strategietester.**
   - Symbole: USTEC und US500
   - Zeitrahmen: M1
   - Modus: „Every tick based on real ticks“
   - Zeitraum: 01.01.2025 bis heute
   - Größe: 0,1 Lot
4. **Abgleich mit dem Backtest.**
   - Vergleiche die Tester-Trades mit der Referenzliste aus Abschnitt 5, je Symbol nach Einstiegs- und Ausstiegsdatum.
   - Ziel: mindestens 90 % Übereinstimmung.
   - Liste jede Abweichung mit Datum und Grund auf (z. B. Halbtag, fehlende Bars, IBS knapp an der Schwelle).
5. **Demokonto.** Nur wenn Schritt 4 passt, startest du den EA auf dem DEMOKONTO:
   - je ein Chart mit USTEC (Magic 551955) und US500 (Magic 551956)
   - Das Terminal muss um 22:55 Serverzeit (= 15:55 New York) laufen.
6. **Wöchentliche Kontrolle.** Werte `MQL5/Files/US_MR_USTEC.csv` und `US_MR_US500.csv` aus. Vergleiche sie mit den Sollwerten aus Abschnitt 3. Die Abbruchkriterien stehen in Abschnitt 6.
7. **Berichte.** Melde dich nach Schritt 4 und danach jede Woche kurz mit:
   - Anzahl Trades
   - Trefferquote
   - Ø Rendite je Trade
   - Abweichungen zum Backtest

**Wichtig:**
- Kein Echtgeld.
- Keine Optimierung der Parameter.
- Ziel ist ein ehrlicher Forward-Test der unveränderten Regeln über 6–12 Monate.

---

# Übergabe: US-Mean-Reversion-EA für das Demokonto (IC Markets, MT5)

Dieses Dokument ist für eine Claude-Code-Sitzung mit Zugriff auf MetaTrader 5.
Es enthält: die exakten Regeln, den Expert Advisor (Quellcode), eine Referenzliste der
Backtest-Trades zur Prüfung und den Plan für den Vorwärtstest. Bitte die Regeln NICHT
verändern oder optimieren – Ziel ist, die Backtest-Berechnungen 1:1 live zu prüfen.

## 1. Auftrag

1. `US_MR_EA.mq5` (unten) in MetaEditor anlegen und kompilieren; Kompilierfehler beheben,
   ohne die Handelslogik zu ändern.
2. Im Strategietester (Modell "1 Minute OHLC" oder "Jeder Tick basierend auf echten Ticks")
   auf USTEC und US500 von 01.01.2025 bis heute laufen lassen.
3. Die erzeugten Trades mit der Referenzliste (Abschnitt 5) vergleichen. Akzeptanz:
   mindestens 90 % der Einstiegs- und Ausstiegsdaten identisch. Abweichungen einzeln erklären
   (typisch: IBS knapp an der Schwelle 0,20 / 0,70, weil der Backtest Mittelkurse statt Bid nutzte).
4. Danach EA auf dem Demokonto starten: je ein Chart USTEC und US500 (Zeitrahmen egal, z. B. M1),
   unterschiedliche Magic Numbers (z. B. 551955 und 551956). AutoTrading an, Rechner/VPS muss
   um 22:55 Serverzeit laufen.
5. Wöchentlich die CSV-Protokolle (MQL5/Files/US_MR_<Symbol>.csv) auswerten (Abschnitt 6).

## 2. Regeln (exakt)

| Element | Definition |
|---|---|
| Märkte | USTEC (US100) – Hauptsystem; US500 – Zweitsystem. Je Symbol unabhängig. |
| Sitzung | Kassa-Sitzung New York ab 09:30 bis zur Entscheidung (letzter M1-Bar 15:54). |
| Entscheidungszeit | 15:55 New York = **22:55 Serverzeit** (Server = New York + 7 h, ganzjährig). |
| IBS | (letzter Kurs − Sitzungstief) / (Sitzungshoch − Sitzungstief); 0,5 falls Hoch = Tief. |
| Einstieg | keine Position und IBS < 0,20 → Kauf (long) zum Marktpreis um 22:55. |
| Ausstieg | IBS > 0,70 **oder** letzter Kurs > Sitzungshoch (bis 15:54) des vorigen vollen Handelstags **oder** 10 Handelstage gehalten. |
| Nur long | Keine Short-Trades. |
| Halbtage/Feiertage | Kein voller Handelstag (US-Kassa schließt 13:00, z. B. nach Thanksgiving, Heiligabend) → an diesem Tag keine Entscheidung; zählt nicht als Haltetag. |
| Positionsgröße | Fest, z. B. 0,1 Lot (für den Test egal; Ergebnis in % auswerten). |

## 3. Erwartete Werte (Backtest April 2017 – Dezember 2026, IC-Markets-CFD, inkl. Spread und Swap)

| | USTEC | US500 |
|---|---|---|
| Trades pro Jahr | ~34 (≈ 3 pro Monat) | ~33 |
| Trefferquote | 68 % | 68 % |
| Ø Bruttoertrag je Trade | +0,52 % | +0,33 % |
| Ø Haltedauer | 2,1 Handelstage | 2,2 Handelstage |
| Zeit im Markt | 28 % | 28 % |
| Ertrag p.a. (1x, netto) | 15,3 % | 8,2 % |
| Sharpe | 1,07 | 0,76 |
| Max. Drawdown | −16,6 % | −16,1 % |
| Schwächstes Jahr | 2024: −1,0 % | – |

Kosten im Backtest: halber Spread je Seite (USTEC ~0,8 bp, US500 ~0,5 bp) + Swap long
(aktuell ca. 11 % p.a., freitags dreifach). Wichtig: Der Effekt hängt am Zeitpunkt; bei
Entscheidung um 15:45 NY sinkt das Sharpe auf 0,95, um 15:00 auf 0,52.

## 4. Expert Advisor (Quellcode)

```mql5
//+------------------------------------------------------------------+
//| US_MR_EA.mq5  –  US-Index Mean Reversion (IBS), Entscheidung 15:55 New York
//| Version 2 (neustartfest, Halbtage werden uebersprungen)
//|
//| Regeln (identisch zum Backtest):
//|   Sitzung  = Kassa-Sitzung ab 09:30 NY bis Entscheidung 15:55 NY (letzter Bar 15:54)
//|   IBS      = (Kurs - Sitzungstief) / (Sitzungshoch - Sitzungstief)   (0.5 falls Hoch = Tief)
//|   Einstieg = keine Position und IBS < InpEntry                     -> Kauf
//|   Ausstieg = Position offen und (IBS > InpExit
//|                                  ODER Kurs > Sitzungshoch des vorigen Handelstags
//|                                  ODER Haltedauer >= InpMaxDays Handelstage) -> Verkauf
//| Serverzeit IC Markets = New York + 7 h -> 09:30 NY = 16:30 Server, 15:55 NY = 22:55 Server.
//| Ein EA je Symbol (USTEC, US500 ...), jeweils eigene Magic Number.
//| Ungetestet kompiliert: zuerst kompilieren, Strategietester, dann Demo.
//+------------------------------------------------------------------+
#property strict
#include <Trade/Trade.mqh>

input double InpLots      = 0.1;    // Positionsgroesse (Lots)
input double InpEntry     = 0.20;   // IBS Einstieg <
input double InpExit      = 0.70;   // IBS Ausstieg >
input int    InpMaxDays   = 10;     // max. Haltedauer in Handelstagen
input int    InpOpenHour  = 16;     // Kassa-Eroeffnung Serverzeit (16:30 = 09:30 NY)
input int    InpOpenMin   = 30;
input int    InpDecHour   = 22;     // Entscheidung Serverzeit (22:55 = 15:55 NY)
input int    InpDecMin    = 55;
input int    InpMinBars   = 300;    // Mindestzahl M1-Bars in der Sitzung (voll = 385)
input long   InpMagic     = 551955;
input bool   InpLogCsv    = true;   // Protokoll in MQL5/Files/US_MR_<Symbol>.csv

CTrade   trade;
datetime lastDecisionDay = 0;

// Sitzungswerte fuer einen Server-Kalendertag (dayStart = 00:00 Server)
bool SessionStats(datetime dayStart, double &hi, double &lo, double &last, int &nbars)
{
   datetime from = dayStart + InpOpenHour*3600 + InpOpenMin*60;
   datetime dec  = dayStart + InpDecHour*3600 + InpDecMin*60;
   MqlRates r[];
   ArraySetAsSeries(r, false);
   nbars = CopyRates(_Symbol, PERIOD_M1, from, dec - 60, r);
   if(nbars < InpMinBars) return false;
   // letzter Bar muss in den 3 Minuten vor der Entscheidung liegen (Halbtage/Feiertage aussortieren)
   if(r[nbars-1].time < dec - 4*60) return false;
   hi = -DBL_MAX; lo = DBL_MAX;
   for(int i = 0; i < nbars; i++) { hi = MathMax(hi, r[i].high); lo = MathMin(lo, r[i].low); }
   last = r[nbars-1].close;
   return true;
}

// Sitzungshoch des letzten VOLLEN Handelstags vor dayStart (bis zu 10 Tage zurueck)
bool PrevSessionHigh(datetime dayStart, double &prevHi)
{
   for(int k = 1; k <= 10; k++)
   {
      datetime d = dayStart - k*86400;
      MqlDateTime t; TimeToStruct(d, t);
      if(t.day_of_week == 0 || t.day_of_week == 6) continue;
      double h, l, c; int n;
      if(SessionStats(d, h, l, c, n)) { prevHi = h; return true; }
   }
   return false;
}

// Anzahl voller Handelstage seit Einstieg (Einstiegstag = 0)
int HeldDays(datetime openTime, datetime dayStart)
{
   int n = 0;
   for(datetime d = dayStart; d > openTime - 86400 && n < 40; d -= 86400)
   {
      if(d <= openTime) break;
      MqlDateTime t; TimeToStruct(d, t);
      if(t.day_of_week == 0 || t.day_of_week == 6) continue;
      double h, l, c; int nb;
      if(SessionStats(d, h, l, c, nb)) n++;
   }
   return n;
}

bool GetPosition(ulong &ticket, datetime &openTime)
{
   for(int i = PositionsTotal()-1; i >= 0; i--)
   {
      ulong tk = PositionGetTicket(i);
      if(PositionGetString(POSITION_SYMBOL) == _Symbol && PositionGetInteger(POSITION_MAGIC) == InpMagic)
      { ticket = tk; openTime = (datetime)PositionGetInteger(POSITION_TIME); return true; }
   }
   return false;
}

void LogRow(string action, double ibs, double hi, double lo, double last, double prevHi, int held, double fill)
{
   if(!InpLogCsv) return;
   string fn = "US_MR_" + _Symbol + ".csv";
   int f = FileOpen(fn, FILE_READ|FILE_WRITE|FILE_CSV|FILE_ANSI|FILE_SHARE_READ, ';');
   if(f == INVALID_HANDLE) return;
   if(FileSize(f) == 0)
      FileWrite(f, "server_time","symbol","action","ibs","sess_high","sess_low","last_bid","prev_high","held_days","spread_points","bid","ask","fill_price");
   FileSeek(f, 0, SEEK_END);
   FileWrite(f, TimeToString(TimeCurrent(), TIME_DATE|TIME_SECONDS), _Symbol, action,
             DoubleToString(ibs,3), DoubleToString(hi,2), DoubleToString(lo,2), DoubleToString(last,2),
             DoubleToString(prevHi,2), held, (int)SymbolInfoInteger(_Symbol, SYMBOL_SPREAD),
             DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_BID),2), DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_ASK),2),
             DoubleToString(fill,2));
   FileClose(f);
}

int OnInit() { trade.SetExpertMagicNumber(InpMagic); EventSetTimer(5); return INIT_SUCCEEDED; }
void OnDeinit(const int reason) { EventKillTimer(); }
void OnTick()  { Decide(); }
void OnTimer() { Decide(); }

void Decide()
{
   datetime now = TimeCurrent();
   MqlDateTime t; TimeToStruct(now, t);
   if(t.day_of_week == 0 || t.day_of_week == 6) return;
   if(t.hour != InpDecHour || t.min != InpDecMin) return;
   datetime dayStart = now - (t.hour*3600 + t.min*60 + t.sec);
   if(dayStart == lastDecisionDay) return;
   lastDecisionDay = dayStart;

   double hi, lo, last; int nb;
   if(!SessionStats(dayStart, hi, lo, last, nb)) { LogRow("SKIP_no_full_session", -1, 0, 0, 0, 0, 0, 0); return; }
   double ibs = (hi > lo) ? (last - lo) / (hi - lo) : 0.5;
   double prevHi = 0; bool havePrev = PrevSessionHigh(dayStart, prevHi);

   ulong tk; datetime ot;
   if(GetPosition(tk, ot))
   {
      int held = HeldDays(ot, dayStart);
      bool exitSig = (ibs > InpExit) || (havePrev && last > prevHi) || (held >= InpMaxDays);
      if(exitSig)
      {
         if(trade.PositionClose(tk)) LogRow("EXIT", ibs, hi, lo, last, prevHi, held, trade.ResultPrice());
         else LogRow("EXIT_FAILED", ibs, hi, lo, last, prevHi, held, 0);
      }
      else LogRow("HOLD", ibs, hi, lo, last, prevHi, held, 0);
   }
   else if(ibs < InpEntry)
   {
      if(trade.Buy(InpLots, _Symbol)) LogRow("ENTRY", ibs, hi, lo, last, prevHi, 0, trade.ResultPrice());
      else LogRow("ENTRY_FAILED", ibs, hi, lo, last, prevHi, 0, 0);
   }
   else LogRow("FLAT", ibs, hi, lo, last, prevHi, 0, 0);
}
```

Hinweise zum Code:
- Er entscheidet genau einmal pro Tag in der Minute 22:55 Serverzeit (Tick oder 5-Sekunden-Timer).
- Haltedauer und Vortageshoch werden aus Kursdaten und offener Position berechnet → neustartfest.
- Ein Tag gilt als voll, wenn ≥ 300 M1-Bars seit 16:30 vorliegen und der letzte Bar ≤ 4 Min vor 22:55 liegt.
- Protokoll je Entscheidung: Aktion (ENTRY/EXIT/HOLD/FLAT/SKIP), IBS, Hoch, Tief, Kurs, Vortageshoch,
  Haltetage, Spread, Bid/Ask und Ausführungskurs.

## 5. Referenz-Trades aus dem Backtest (2025–2026)

Berechnet auf **Mittelkursen** (Bid + halber Spread) aus dem MT5-Export, Entscheidung 15:55 NY.
Der EA rechnet auf Bid-Kursen; IBS-Werte können daher in der 2.–3. Nachkommastelle abweichen.
Spalten: Symbol, Einstiegsdatum (NY-Datum), Einstiegskurs, IBS am Einstieg, Ausstiegsdatum,
Ausstiegskurs, IBS am Ausstieg, Bruttoertrag %, Haltetage.

```csv
symbol,entry_date,entry_price_mid,entry_ibs,exit_date,exit_price_mid,exit_ibs,gross_pct,days
USTEC,2025-01-07,21120.11,0.147,2025-01-08,21120.51,0.715,0.0,1
USTEC,2025-01-16,21086.17,0.123,2025-01-17,21423.88,0.757,1.6,1
USTEC,2025-01-31,21444.08,0.138,2025-02-03,21289.84,0.78,-0.72,1
USTEC,2025-02-07,21475.79,0.117,2025-02-10,21734.95,0.73,1.21,1
USTEC,2025-02-21,21631.05,0.07,2025-02-28,20823.75,0.995,-3.73,5
USTEC,2025-03-03,20383.45,0.137,2025-03-05,20648.45,0.931,1.3,2
USTEC,2025-03-13,19195.05,0.131,2025-03-14,19703.55,0.985,2.65,1
USTEC,2025-03-26,19920.42,0.186,2025-03-31,19285.68,0.963,-3.19,3
USTEC,2025-04-03,18549.52,0.115,2025-04-09,19193.27,0.98,3.47,4
USTEC,2025-05-21,21093.05,0.183,2025-05-27,21393.4,0.876,1.42,3
USTEC,2025-05-28,21316.8,0.108,2025-05-30,21315.43,0.862,-0.01,2
USTEC,2025-06-05,21546.72,0.194,2025-06-10,21917.68,0.803,1.72,3
USTEC,2025-06-13,21600.85,0.083,2025-06-16,21926.75,0.727,1.51,1
USTEC,2025-06-20,21601.35,0.152,2025-06-23,21856.45,0.958,1.18,1
USTEC,2025-07-15,22914.75,0.075,2025-07-16,22914.55,0.948,-0.0,1
USTEC,2025-07-29,23318.05,0.151,2025-08-04,23172.55,0.957,-0.62,4
USTEC,2025-08-05,23033.55,0.118,2025-08-06,23307.75,0.914,1.19,1
USTEC,2025-08-11,23500.85,0.03,2025-08-12,23837.45,0.975,1.43,1
USTEC,2025-08-19,23360.85,0.049,2025-08-20,23273.45,0.802,-0.37,1
USTEC,2025-08-29,23379.95,0.119,2025-09-02,23233.95,0.978,-0.62,1
USTEC,2025-10-10,24241.55,0.001,2025-10-13,24760.75,0.907,2.14,1
USTEC,2025-10-30,25769.55,0.089,2025-11-05,25654.45,0.751,-0.45,4
USTEC,2025-11-06,25127.85,0.102,2025-11-07,25000.35,0.929,-0.51,1
USTEC,2025-11-13,24941.45,0.077,2025-11-24,24908.35,0.995,-0.13,7
USTEC,2025-12-08,25577.15,0.164,2025-12-09,25661.55,0.773,0.33,1
USTEC,2025-12-12,25182.05,0.162,2025-12-16,25156.75,0.921,-0.1,2
USTEC,2025-12-17,24681.05,0.016,2025-12-19,25343.65,0.919,2.68,2
USTEC,2025-12-30,25477.4,0.126,2026-01-06,25645.85,0.983,0.66,4
USTEC,2026-01-15,25550.35,0.12,2026-01-21,25326.25,0.653,-0.88,3
USTEC,2026-02-05,24522.15,0.182,2026-02-06,25112.95,0.967,2.41,1
USTEC,2026-02-10,25140.95,0.035,2026-02-17,24689.45,0.7,-1.8,4
USTEC,2026-02-23,24663.25,0.141,2026-02-24,25000.65,0.94,1.37,1
USTEC,2026-03-12,24549.65,0.089,2026-03-27,23122.55,0.101,-5.81,10
USTEC,2026-04-21,26443.05,0.135,2026-04-22,26931.35,0.972,1.85,1
USTEC,2026-06-05,29073.15,0.136,2026-06-11,29445.35,0.934,1.28,4
USTEC,2026-06-16,30061.75,0.087,2026-06-18,30433.15,0.915,1.24,2
USTEC,2026-07-01,29852.05,0.111,2026-07-08,29236.35,0.997,-2.06,4
USTEC,2026-07-20,28628.65,0.026,2026-07-21,29166.05,0.917,1.88,1
USTEC,2026-07-24,28111.45,0.141,2026-07-28,27827.55,0.797,-1.01,2
USTEC,2026-07-29,27285.95,0.057,2026-07-30,28092.55,0.855,2.96,1
USTEC,2026-08-05,29588.55,0.055,2026-08-07,29715.45,0.908,0.43,2
USTEC,2026-08-10,29624.45,0.093,2026-08-12,29748.95,0.206,0.42,2
USTEC,2026-08-17,30003.25,0.069,2026-08-25,29211.05,0.495,-2.64,6
USTEC,2026-08-28,29434.25,0.143,2026-08-31,29468.85,0.94,0.12,1
USTEC,2026-09-15,28929.55,0.118,2026-09-17,29465.35,0.874,1.85,2
USTEC,2026-09-30,30454.25,0.196,2026-10-01,30532.95,0.771,0.26,1
USTEC,2026-10-06,31225.35,0.107,2026-10-07,31153.15,0.998,-0.23,1
USTEC,2026-10-14,29968.15,0.182,2026-10-15,29945.75,0.933,-0.07,1
USTEC,2026-10-16,29166.25,0.124,2026-10-21,29848.85,0.771,2.34,3
USTEC,2026-11-02,28034.35,0.091,2026-11-04,28408.1,0.225,1.33,2
USTEC,2026-11-05,26771.25,0.111,2026-11-09,27929.75,0.877,4.33,2
USTEC,2026-11-16,27218.95,0.147,2026-11-18,27135.55,0.733,-0.31,2
USTEC,2026-11-19,26584.55,0.084,2026-11-23,26709.25,0.485,0.47,2
US500,2025-01-06,5968.45,0.174,2025-01-08,5915.45,0.771,-0.89,2
US500,2025-01-24,6095.35,0.17,2025-01-28,6071.05,0.964,-0.4,2
US500,2025-01-31,6039.15,0.104,2025-02-03,6001.85,0.797,-0.62,1
US500,2025-02-07,6029.15,0.123,2025-02-11,6066.25,0.704,0.62,2
US500,2025-02-21,6017.65,0.086,2025-02-28,5936.95,0.995,-1.34,5
US500,2025-03-03,5836.45,0.144,2025-03-05,5847.45,0.892,0.19,2
US500,2025-03-13,5516.65,0.132,2025-03-14,5639.95,0.984,2.24,1
US500,2025-03-28,5580.9,0.105,2025-03-31,5610.95,0.9,0.54,1
US500,2025-04-03,5399.85,0.081,2025-04-09,5460.5,0.958,1.12,4
US500,2025-05-21,5845.85,0.152,2025-05-27,5914.0,0.856,1.17,3
US500,2025-05-28,5885.1,0.083,2025-05-30,5904.58,0.793,0.33,2
US500,2025-06-05,5934.9,0.199,2025-06-06,6004.15,0.704,1.17,1
US500,2025-06-13,5965.52,0.068,2025-06-16,6031.25,0.511,1.1,1
US500,2025-07-15,6251.55,0.02,2025-07-16,6262.95,0.925,0.18,1
US500,2025-07-21,6307.85,0.101,2025-07-22,6311.85,0.861,0.06,1
US500,2025-07-29,6372.05,0.191,2025-08-04,6327.55,0.987,-0.7,4
US500,2025-08-11,6367.75,0.059,2025-08-12,6443.65,0.967,1.19,1
US500,2025-08-19,6403.05,0.053,2025-08-20,6402.95,0.87,-0.0,1
US500,2025-08-25,6449.05,0.086,2025-08-26,6461.15,0.901,0.19,1
US500,2025-08-29,6451.95,0.157,2025-09-02,6412.85,0.981,-0.61,1
US500,2025-10-10,6555.95,0.001,2025-10-13,6658.45,0.763,1.56,1
US500,2025-10-30,6826.95,0.048,2025-11-07,6717.45,0.966,-1.6,6
US500,2025-11-13,6726.35,0.027,2025-11-24,6712.85,0.99,-0.2,7
US500,2025-12-05,6862.95,0.138,2025-12-10,6892.15,0.883,0.43,3
US500,2025-12-17,6726.55,0.019,2025-12-19,6835.15,0.899,1.61,2
US500,2025-12-31,6852.8,0.016,2026-01-05,6899.15,0.262,0.68,2
US500,2026-01-07,6923.85,0.111,2026-01-08,6922.95,0.726,-0.01,1
US500,2026-01-15,6943.95,0.161,2026-01-21,6877.65,0.678,-0.95,3
US500,2026-02-05,6791.55,0.162,2026-02-06,6942.15,0.977,2.22,1
US500,2026-02-10,6944.55,0.027,2026-02-17,6842.15,0.725,-1.47,4
US500,2026-02-23,6827.05,0.067,2026-02-24,6894.65,0.942,0.99,1
US500,2026-03-12,6679.35,0.122,2026-03-23,6594.25,0.33,-1.27,7
US500,2026-03-26,6474.35,0.005,2026-03-31,6523.15,0.878,0.75,3
US500,2026-04-10,6812.55,0.112,2026-04-13,6880.45,0.974,1.0,1
US500,2026-04-21,7061.05,0.125,2026-04-22,7133.85,0.916,1.03,1
US500,2026-05-01,7235.65,0.163,2026-05-05,7260.85,0.62,0.35,2
US500,2026-05-07,7332.85,0.194,2026-05-08,7396.15,0.814,0.86,1
US500,2026-06-08,7402.95,0.149,2026-06-11,7394.65,0.884,-0.11,3
US500,2026-06-16,7521.45,0.185,2026-06-18,7505.75,0.88,-0.21,2
US500,2026-07-13,7517.55,0.19,2026-07-14,7547.45,0.77,0.4,1
US500,2026-07-20,7447.75,0.101,2026-07-21,7508.45,0.845,0.82,1
US500,2026-07-29,7330.95,0.056,2026-07-30,7439.05,0.876,1.47,1
US500,2026-08-10,7748.15,0.186,2026-08-13,7798.65,0.65,0.65,3
US500,2026-08-17,7748.55,0.04,2026-08-25,7678.95,0.811,-0.9,6
US500,2026-08-28,7712.25,0.159,2026-08-31,7690.55,0.892,-0.28,1
US500,2026-09-08,7673.25,0.044,2026-09-11,7659.45,0.384,-0.18,3
US500,2026-09-23,7699.05,0.065,2026-09-24,7709.55,0.819,0.14,1
US500,2026-09-30,7668.25,0.007,2026-10-01,7672.85,0.832,0.06,1
US500,2026-10-16,7655.85,0.194,2026-10-21,7762.35,0.871,1.39,3
US500,2026-11-02,7552.65,0.088,2026-11-04,7687.15,0.549,1.78,2
US500,2026-11-05,7377.85,0.077,2026-11-09,7556.95,0.849,2.43,2
US500,2026-11-16,7416.75,0.142,2026-11-23,7237.95,0.589,-2.41,5
```

## 6. Vorwärtstest: Ablauf und Bewertung

- **Dauer:** mindestens 6 Monate, besser 12. Bei ~3 Trades pro Monat und Symbol sind 3 Monate
  (≈ 10 Trades) statistisch fast nicht aussagekräftig.
- **Wöchentlich prüfen:**
  1. Hat der EA an jedem vollen Handelstag um 22:55 eine Zeile geschrieben? (fehlende Tage = Technikproblem)
  2. Slippage: Ausführungskurs vs. Bid/Ask zum Entscheidungszeitpunkt.
  3. Spread um 22:55 (Median USTEC sollte ~2,0 Punkte, US500 ~0,5 Punkte sein).
  4. Swap-Belastung je Nacht laut Kontoauszug vs. erwartet (USTEC ca. 7,5 USD/Lot-Kontrakt pro Nacht, US500 ca. 2,0).
- **Nach 6 Monaten bewerten:** Trefferquote (erwartet ~68 %, bei 20 Trades ist 50–85 % normale Streuung),
  Ø Ertrag je Trade, Abweichung Live vs. gleichzeitiger Backtest-Neuberechnung mit denselben Tagen.
- **Abbruchkriterien:** Drawdown > 20 % des eingesetzten Exposures, oder Ø Ertrag je Trade nach
  25 Trades negativ und deutlich unter Backtest (Ø −0,2 % oder schlechter), oder systematische
  Slippage > 1 bp je Seite.
- **Nicht tun:** Parameter während des Tests anpassen. Erst nach Testende gemeinsam auswerten.

## 7. Bekannte Grenzen

- Backtest-Zeitraum nur 2017–2026 (M1-Daten vorher lückenhaft); 2020 trägt überdurchschnittlich bei.
- Zweite Hälfte 2022–2026 schwächer als 2017–2021 (Portfolio-Sharpe 0,63 vs. 1,23).
- Swap wurde mit dem heutigen Satz für die ganze Periode angesetzt (eher vorsichtig).
- MT5-Bars sind Bid-Kurse; nachts/zu Sitzungsbeginn kann der Spread stark schwanken.
