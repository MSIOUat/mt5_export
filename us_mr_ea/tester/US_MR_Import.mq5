//+------------------------------------------------------------------+
//| US_MR_Import.mq5 - IC-Markets-M1 (mt5_export, Serverzeit NY+7)   |
//| als Custom Symbols USTEC_IC / US500_IC in Terminal 12 anlegen.    |
//| Nur fuer den Tester-Abgleich des US_MR_EA (03.12.2026).          |
//+------------------------------------------------------------------+
#property script_show_inputs

bool Anlegen(string name, string datei, int swapMode, double swapLong, double swapShort)
{
   if(!SymbolInfoInteger(name, SYMBOL_CUSTOM))
   {
      if(!CustomSymbolCreate(name, "USMR"))
      { PrintFormat("USMR_IMPORT %s CustomSymbolCreate Fehler %d", name, GetLastError()); return false; }
   }
   CustomSymbolSetInteger(name, SYMBOL_DIGITS, 2);
   CustomSymbolSetDouble(name, SYMBOL_POINT, 0.01);
   CustomSymbolSetDouble(name, SYMBOL_TRADE_TICK_SIZE, 0.01);
   CustomSymbolSetDouble(name, SYMBOL_TRADE_TICK_VALUE, 0.01);
   CustomSymbolSetDouble(name, SYMBOL_TRADE_CONTRACT_SIZE, 1.0);
   CustomSymbolSetDouble(name, SYMBOL_VOLUME_MIN, 0.1);
   CustomSymbolSetDouble(name, SYMBOL_VOLUME_STEP, 0.1);
   CustomSymbolSetDouble(name, SYMBOL_VOLUME_MAX, 250.0);
   CustomSymbolSetString(name, SYMBOL_CURRENCY_BASE, "USD");
   CustomSymbolSetString(name, SYMBOL_CURRENCY_PROFIT, "USD");
   CustomSymbolSetString(name, SYMBOL_CURRENCY_MARGIN, "USD");
   CustomSymbolSetInteger(name, SYMBOL_TRADE_CALC_MODE, SYMBOL_CALC_MODE_CFD);
   CustomSymbolSetInteger(name, SYMBOL_TRADE_MODE, SYMBOL_TRADE_MODE_FULL);
   CustomSymbolSetInteger(name, SYMBOL_TRADE_EXEMODE, SYMBOL_TRADE_EXECUTION_MARKET);
   CustomSymbolSetInteger(name, SYMBOL_FILLING_MODE, SYMBOL_FILLING_IOC);
   CustomSymbolSetInteger(name, SYMBOL_SPREAD_FLOAT, true);
   CustomSymbolSetInteger(name, SYMBOL_SWAP_MODE, swapMode);
   CustomSymbolSetDouble(name, SYMBOL_SWAP_LONG, swapLong);
   CustomSymbolSetDouble(name, SYMBOL_SWAP_SHORT, swapShort);
   CustomSymbolSetInteger(name, SYMBOL_SWAP_ROLLOVER3DAYS, FRIDAY);
   for(int d = MONDAY; d <= FRIDAY; d++)
   {
      CustomSymbolSetSessionQuote(name, (ENUM_DAY_OF_WEEK)d, 0, 0, 86400);
      CustomSymbolSetSessionTrade(name, (ENUM_DAY_OF_WEEK)d, 0, 0, 86400);
   }
   CustomSymbolSetSessionQuote(name, SUNDAY, 0, 0, 86400);
   CustomSymbolSetSessionTrade(name, SUNDAY, 0, 0, 86400);

   int f = FileOpen(datei, FILE_READ|FILE_TXT|FILE_ANSI|FILE_COMMON);
   if(f == INVALID_HANDLE) { PrintFormat("USMR_IMPORT %s Datei %s fehlt (%d)", name, datei, GetLastError()); return false; }
   MqlRates buf[];
   ArrayResize(buf, 50000);
   int n = 0, gesamt = 0;
   string teile[];
   while(!FileIsEnding(f))
   {
      string z = FileReadString(f);
      if(StringSplit(z, ';', teile) < 7) continue;
      buf[n].time = (datetime)StringToInteger(teile[0]);
      buf[n].open = StringToDouble(teile[1]);
      buf[n].high = StringToDouble(teile[2]);
      buf[n].low  = StringToDouble(teile[3]);
      buf[n].close= StringToDouble(teile[4]);
      buf[n].tick_volume = StringToInteger(teile[5]);
      buf[n].spread = (int)StringToInteger(teile[6]);
      buf[n].real_volume = 0;
      n++;
      if(n == 50000)
      {
         int r = CustomRatesUpdate(name, buf, n);
         if(r < 0) PrintFormat("USMR_IMPORT %s CustomRatesUpdate Fehler %d", name, GetLastError());
         gesamt += n; n = 0;
      }
   }
   if(n > 0) { ArrayResize(buf, n); CustomRatesUpdate(name, buf, n); gesamt += n; }
   FileClose(f);
   SymbolSelect(name, true);
   MqlRates r1[];
   int k = CopyRates(name, PERIOD_M1, D'2025.01.02 16:30', D'2025.01.02 22:54', r1);
   PrintFormat("USMR_IMPORT %s fertig: %d Zeilen, Probe 2025.01.02 Kassa-Bars=%d", name, gesamt, k);
   return true;
}

void OnStart()
{
   Anlegen("USTEC_IC", "USTEC_IC.txt", 3, -7.498, -0.787);
   Anlegen("US500_IC", "US500_IC.txt", 2, -2.02, -0.212);
   Print("USMR_IMPORT ENDE");
   TerminalClose(0);
}
