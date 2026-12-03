import gzip, csv, sys, datetime
from zoneinfo import ZoneInfo
NY = ZoneInfo("America/New_York")
src, out = sys.argv[1], sys.argv[2]
n = 0
with open(out, "w", newline="\n") as f:
    for jahr in (2024, 2025, 2026):
        p = f"{src}_M1_{jahr}.csv.gz"
        with gzip.open(p, "rt") as g:
            for r in csv.DictReader(g):
                t = datetime.datetime.fromisoformat(r["time"].replace("Z", "+00:00"))
                if t < datetime.datetime(2024, 11, 1, tzinfo=datetime.timezone.utc):
                    continue
                ny = t.astimezone(NY).replace(tzinfo=None)
                srv = ny + datetime.timedelta(hours=7)
                ep = int((srv - datetime.datetime(1970, 1, 1)).total_seconds())
                f.write(f"{ep};{r['open']};{r['high']};{r['low']};{r['close']};{r['tick_volume']};{r['spread']}\n")
                n += 1
print(out, n)
