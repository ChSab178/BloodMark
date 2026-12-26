"""Xvfb-only fixture timing. Compare two small pixel regions, never store images."""
import ctypes as c
import json
import math
import os
import statistics
import sys
import time

if not os.environ.get("BLOODMARK_PRIVATE_XVFB") or os.environ["XAUTHORITY"] != os.environ["HOME"]+"/auth":
    raise SystemExit("Use scripts/virtual-display.sh latency on its private display")

x = c.CDLL("libX11.so.6")
xt = c.CDLL("libXtst.so.6")
display_type, ul, ui, i = c.c_void_p, c.c_ulong, c.c_uint, c.c_int
x.XOpenDisplay.restype = display_type
x.XOpenDisplay.argtypes = [c.c_char_p]
d = x.XOpenDisplay(None)
w = int(sys.argv[1])
if not d:
    raise SystemExit("No X display")

class Image(c.Structure):
    _fields_ = [("width",i),("height",i),("xoffset",i),("format",i),("data",c.c_void_p),
                ("byteorder",i),("unit",i),("bitorder",i),("pad",i),("depth",i),("stride",i)]

x.XGetImage.argtypes = [display_type,ul,i,i,ui,ui,ul,i]
x.XGetImage.restype = c.POINTER(Image)
x.XDestroyImage.argtypes = [c.POINTER(Image)]
x.XKeysymToKeycode.argtypes = [display_type,ul]
x.XKeysymToKeycode.restype = c.c_ubyte
x.XFlush.argtypes = [display_type]
xt.XTestFakeKeyEvent.argtypes = [display_type,ui,i,ul]
x.XCloseDisplay.argtypes = [display_type]

def pixels(bounds):
    im = x.XGetImage(d,w,*bounds,ul(-1),2)
    if not im:
        raise RuntimeError("Could not read fixture pixels")
    try:
        return c.string_at(im.contents.data, im.contents.stride * im.contents.height)
    finally:
        x.XDestroyImage(im)

areas = {"source":(590,485,58,29),"preview":(863,502,221,43)}
samples = {"source":[],"preview":[]}
codes = [x.XKeysymToKeycode(d,sym) for sym in (ord("m"),0xff08)]
for iteration in range(100):
    time.sleep(.10)
    old = {name:pixels(bounds) for name,bounds in areas.items()}
    key = codes[iteration%2]
    t = time.perf_counter_ns()
    for state in (1,0):
        xt.XTestFakeKeyEvent(d,key,state,0)
    x.XFlush(d)
    while old:
        for name in list(old):
            if pixels(areas[name]) != old[name]:
                samples[name].append((time.perf_counter_ns()-t)/1e6)
                del old[name]
        if time.perf_counter_ns()-t > 1000000000:
            raise RuntimeError(f"No visible change in {list(old)} on sample {iteration}")
        if old:
            time.sleep(.0005)
x.XCloseDisplay(d)
report = {}
for name,values in samples.items():
    ordered = sorted(values)
    report[name] = dict(n=len(values),median=statistics.median(values),p95=ordered[94],p99=ordered[98],maximum=max(values),ms=values)
    print(name,report[name]["median"],report[name]["p95"])
with open("verification/latency.json","w") as stream:
    json.dump(report,stream,indent=2)
