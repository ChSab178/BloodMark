"""Measure startup and graceful quit using a disposable X11 desktop and home."""
import json
import os
from pathlib import Path
import statistics
import subprocess as sp
import sys
import tempfile
import time


def xdo(*args):
    return sp.check_output(["xdotool", *args], timeout=5, text=True).strip()


def sample(binary, home):
    env = dict(os.environ, HOME=home, XDG_RUNTIME_DIR=home)
    for key in ("XDG_CONFIG_HOME", "XDG_STATE_HOME", "XDG_CACHE_HOME", "XDG_DATA_HOME",
                "WAYLAND_DISPLAY", "DBUS_SESSION_BUS_ADDRESS", "BLOODMARK_ASSETS"):
        env.pop(key, None)
    start = time.perf_counter_ns()
    app = sp.Popen([binary], env=env)
    try:
        # Keep window detection cadence explicit to bound observation delay.
        while True:
            hit = sp.run(["xdotool", "search", "--onlyvisible", "--name", "Bloodmark"],
                         text=True, capture_output=True, timeout=3)
            if hit.returncode == 0 and hit.stdout.strip():
                window = hit.stdout.splitlines()[0]
                break
            if app.poll() is not None or time.perf_counter_ns()-start > 5_000_000_000:
                raise RuntimeError("No visible window before timeout")
            time.sleep(.01)
        mapped = (time.perf_counter_ns()-start)/1e6
        xdo("windowfocus", window)
        time.sleep(.6)
        stats = Path(f"/proc/{app.pid}/smaps_rollup").read_text()
        rss = int(next(line.split()[1] for line in stats.splitlines() if line.startswith("Rss:")))
        xdo("key", "ctrl+shift+p")
        time.sleep(.15)
        xdo("type", "--delay", "35", "quit")
        time.sleep(.1)
        start = time.perf_counter_ns()
        xdo("key", "--delay", "0", "Return")
        code = app.wait(timeout=5)
        stopped = (time.perf_counter_ns()-start)/1e6
        if code != 0:
            raise RuntimeError(f"Quit exited with code {code}")
        return mapped, rss, stopped
    finally:
        if app.poll() is None:
            app.terminate()
            app.wait(timeout=5)


def main():
    if sys.argv[1:] != ["--isolated"] or os.environ.get("BLOODMARK_BENCH_DISPLAY") != "xvfb":
        # Do not inject keys into the login session.
        sp.run(["xvfb-run", "-a", "-s", "-screen 0 1920x1080x24 -nolisten tcp",
                sys.executable, __file__, "--isolated"], check=True,
               env=dict(os.environ, BLOODMARK_BENCH_DISPLAY="xvfb"))
        return
    samples = []
    for _ in range(20):
        with tempfile.TemporaryDirectory() as home:
            samples.append(sample(f"build/linux-{os.uname().machine}/bloodmark", home))
    report = {}
    for name, values in zip(["mapped_ms", "rss_kib", "quit_ms"], zip(*samples)):
        report[name] = dict(median=statistics.median(values), p95=sorted(values)[18],
                            maximum=max(values), samples=values)
        print(name, report[name]["median"], report[name]["p95"])
    Path("verification/lifecycle.json").write_text(json.dumps(report, indent=2)+"\n")


if __name__ == "__main__":
    main()
