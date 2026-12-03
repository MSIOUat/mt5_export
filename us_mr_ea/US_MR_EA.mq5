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
