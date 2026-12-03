import csv, sys, statistics
ref_pfad, ordner = sys.argv[1], sys.argv[2]
ref = {}
for r in csv.DictReader(open(ref_pfad, encoding="utf-8")):
    ref.setdefault(r["symbol"], []).append(r)
aus = []
def P(s=""): aus.append(s)
for sym in ("USTEC", "US500"):
    rows = list(csv.reader(open(f"{ordner}/US_MR_{sym}_IC.csv", encoding="cp1252"), delimiter=";"))
    kopf, rows = rows[0], rows[1:]
    tag = {}
    trades, offen = [], None
    for z in rows:
        d = dict(zip(kopf, z)); dat = d["server_time"][:10].replace(".", "-")
        tag[dat] = d
        if d["action"] == "ENTRY": offen = d
        elif d["action"] == "EXIT" and offen:
            ein, ausf = float(offen["fill_price"]), float(d["fill_price"])
            trades.append({"ein": offen["server_time"][:10].replace(".", "-"), "aus": dat, "ibs_e": offen["ibs"], "ibs_a": d["ibs"],
                           "pct": (ausf - ein) / ein * 100, "held": d["held_days"]})
            offen = None
    rf = [r for r in ref[sym]]
    tset = {(t["ein"], t["aus"]) for t in trades}
    rset = {(r["entry_date"], r["exit_date"]) for r in rf}
    ein_t = {t["ein"] for t in trades}; ein_r = {r["entry_date"] for r in rf}
    voll = len(tset & rset)
    P(f"## {sym}")
    P()
    P(f"- Referenz: {len(rf)} Trades, Tester: {len(trades)} Trades (+ offen: {'ja, seit ' + offen['server_time'][:10] if offen else 'nein'})")
    P(f"- Einstieg UND Ausstieg identisch: {voll}/{len(rf)} = {voll/len(rf)*100:.1f} %")
    P(f"- nur Einstieg identisch: {len(ein_t & ein_r)}/{len(rf)} = {len(ein_t & ein_r)/len(rf)*100:.1f} %")
    if trades:
        w = [t["pct"] for t in trades]
        P(f"- Tester-Kennzahlen: Treffer {sum(1 for x in w if x > 0)}/{len(w)} = {sum(1 for x in w if x > 0)/len(w)*100:.0f} %, "
          f"Ø brutto {statistics.mean(w):+.3f} % je Trade, Summe {sum(w):+.2f} %, Ø Haltetage {statistics.mean(int(t['held']) for t in trades):.2f}")
    skips = sorted(k for k, v in tag.items() if v["action"].startswith("SKIP"))
    P(f"- übersprungene Tage (keine volle Sitzung): {', '.join(skips) if skips else 'keine'}")
    P()
    P("| Art | Referenz ein → aus | Tester ein → aus | Beleg (Tester-Log) |")
    P("|---|---|---|---|")
    for r in rf:
        k = (r["entry_date"], r["exit_date"])
        if k in tset: continue
        t = next((t for t in trades if t["ein"] == r["entry_date"]), None)
        if t:
            d = tag.get(r["exit_date"], {})
            P(f"| Ausstieg anders | {k[0]} → {k[1]} (IBS aus {r['exit_ibs']}) | {t['ein']} → {t['aus']} (IBS aus {t['ibs_a']}) | am Ref.-Ausstiegstag: {d.get('action','–')} IBS {d.get('ibs','–')}, Kurs {d.get('last_bid','–')} vs Vortageshoch {d.get('prev_high','–')} |")
        else:
            d = tag.get(r["entry_date"], {})
            P(f"| fehlt im Tester | {k[0]} → {k[1]} (IBS ein {r['entry_ibs']}) | – | {r['entry_date']}: {d.get('action','keine Zeile')} IBS {d.get('ibs','–')} |")
    for t in trades:
        if (t["ein"], t["aus"]) in rset or t["ein"] in ein_r: continue
        d = tag.get(t["ein"], {})
        P(f"| zusätzlich im Tester | – | {t['ein']} → {t['aus']} (IBS ein {t['ibs_e']}) | Ref. kennt keinen Einstieg; Tester-IBS {d.get('ibs')} |")
    P()
open(ordner + "/abgleich_out.md", "w", encoding="utf-8").write("\n".join(aus))
