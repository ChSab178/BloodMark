# Performance evidence

Fedora 45 x86-64, Linux 7.3.10, Core i5-8265U, 4 cores / 8 threads, 7.4 GiB usable RAM. Blood 0.0.23 release mode, Clang 23. Native local runs, separate from GitHub. [Baseline](verification/before.json), [initial optimization](verification/after.json), [expanded suite](verification/final.json) and [method](BENCHMARKS.md).

## Source and preview

Times in ms. The synchronous columns include full preview rebuilding. Deferred source excludes it. Preview p95 excludes scheduling, layout, host text shaping and GPU work.

| Lines | Before median / p95 | Final median / p95 | Deferred source p95 | Preview flush p95 | Load median | Process peak KiB |
|---|---|---|---|---|---|---|
| 100 | 0.092 / 0.175 | 0.027 / 0.046 | 0.002 | 0.040 | 0.095 | 6,936 |
| 1,000 | 0.904 / 1.244 | 0.264 / 0.305 | 0.006 | 0.310 | 0.929 | 8,252 |
| 10,000 | 9.120 / 13.215 | 2.697 / 3.408 | 0.088 | 3.519 | 9.562 | 23,056 |
| 10,000 mixed | 2.601 / 2.812 | 1.275 / 1.462 | 0.048 | 1.449 | 2.628 | 10,524 |
| 100,000 | 108.790 / 129.693 | 35.307 / 39.257 | 0.594 | 39.292 | 115.480 | 156,292 |

The [original native test](verification/baseline.txt) measured 59.35 ms load and 45.69 ms edit once, with different compilation settings. At 10,000 lines the release baseline spent a median 6.11 ms counting words, 2.78 ms generating preview blocks, 0.032 ms copying text and 0.018 ms on mutation with undo history. Component timings run separately. The editor now recounts affected lines and adjusts later offsets on ordinary inserts. This preserves Blood's bounded native history. The latest 10,000-line middle and end inserts took 2.72 and 2.63 ms median. Undo and redo remain expensive at 9.68 and 9.70 ms. Visible row construction and syntax took 0.080 ms median.

The synchronous 100,000-line path misses 30 ms. For documents of at least 64 KiB the UI schedules the latest full preview 55 ms after editing and skips stale work. A 10 MB document took 365.7 ms to load, 126.4 ms per synchronous edit and 115.9 ms for a preview flush, all medians over two trials. Process peak was 396,144 KiB. A flush can still pause the UI. Parsing and block construction are measured together. The unbounded single-paragraph and undo workloads need further work. The multi-gigabyte stress profile was not executed on this memory-constrained host.

## Desktop measurements

[Native X11 session](verification/desktop.txt), [scaling runs](verification/scaling.txt), [package launches](verification/package-tests.txt). Xvfb and Mesa lavapipe, no physical GPU. The timer starts before exec and stops when xdotool observes a mapped window, with up to roughly 50 ms polling delay. In six warm scale runs the median was 168.5 ms, range 168–224 ms. These were separate processes and disposable homes. True cold startup, first interactive frame and shutdown were not isolated.

A 1122 × 701 split fixture reported 176,368 KiB RSS, 145,069 KiB PSS and 130,224 KiB private clean plus dirty. CPU delta was 0 ticks over 10 idle seconds at 100 ticks/s. Peak RSS through resize to 3840 × 2160 and interaction was 203,420 KiB. A separate 10,000-line mixed graphical run reported 181,520 KiB RSS. Ordinary and 10k RSS targets were missed. Measurements include software graphics and font resources. Further profiling must distinguish driver allocations from editor buffers before assigning a cause. Empty startup RSS, VRAM, presentation latency, sustained frame rate, battery draw and hardware acceleration remain unmeasured. [Stress log](verification/stress.txt) covers a short interaction loop only.

The 100-cycle scripted mode, theme, find, edit, undo and resize run started at 176,740 KiB RSS and sampled 180,564 KiB at every tenth cycle from 10 through 100. The fixture still matched its original bytes at exit. This does not establish long-duration leak freedom.
