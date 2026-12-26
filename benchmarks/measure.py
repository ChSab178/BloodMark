"""Aggregate the native Blood harness. No file data is collected."""
import argparse, collections, json, math, pathlib, platform, statistics, subprocess, tempfile
parser = argparse.ArgumentParser()
parser.add_argument("name")
parser.add_argument("--stress",action="store_true")
parser.add_argument("--quick",action="store_true")
args = parser.parse_args()
datasets = [(100,101,"plain"), (1000,31,"plain"),(10000,25,"plain"),(10000,20,"mixed"),(100000,20,"plain")]
datasets += [(size, 5 if size<1000000 else 2, "bytes") for size in (10000,100000,1000000,10000000)]
if args.quick: datasets = datasets[:3]
if args.stress: datasets = [(1000000,1,"plain"),(50000000,1,"bytes"),(100000000,1,"bytes")]
report = dict(os=platform.platform(), compiler="Blood 0.0.23 release", cases=[])
for n, repeats, kind in datasets:
    with tempfile.NamedTemporaryFile() as time:
        run = subprocess.run(["/usr/bin/time","-o",time.name,"-f","%M","build/benchmark",str(n),str(repeats),kind],text=True,capture_output=True,check=True)
        rss = int(time.read())
    results = collections.defaultdict(list)
    for row in run.stdout.splitlines():
        op, ns, alloc = row.split(",")
        if op=="bytes": size=int(ns)
        else: results[op].append((int(ns)/1e6,int(alloc)))
    assert len(results["load"])==repeats and results["atomic_write"]
    case = dict(kind=kind, size_bytes=size, lines=n if kind!="bytes" else None, peak_kib=rss, ops={})
    for op, samples in results.items():
        values=sorted(x for x,_ in samples)
        m=len(samples)
        case["ops"][op]=dict(n=m, median=statistics.median(values), maximum=max(values),
            p95=values[math.ceil(m*.95)-1] if m>=20 else None, p99=values[math.ceil(m*.99)-1] if m>=100 else None,
            allocations=statistics.median(x for _,x in samples),ms=[x for x,_ in samples])
    report["cases"].append(case)
    print(kind,n,rss,"edit median",case["ops"]["first"]["median"],flush=True)
    pathlib.Path("verification",args.name+".json").write_text(json.dumps(report,indent=1)+"\n")
