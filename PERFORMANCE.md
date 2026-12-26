# Performance evidence

Fedora 45 x86-64, Linux 7.3.10, Core i5-8265U, 4 cores / 8 threads, 7.4 GiB usable RAM. Blood 0.0.23 release mode, Clang 23. Native local runs, separate from GitHub. [Baseline](verification/before.json), [initial optimization](verification/after.json), [intermediate suite](verification/final.json), [line cache](verification/incremental.json) and [method](BENCHMARKS.md).

## Source and preview

Times in ms. The synchronous columns include full preview rebuilding. Deferred source excludes it. Preview p95 excludes scheduling, layout, host text shaping and GPU work.

| Lines | Before median / p95 | Final median / p95 | Deferred source p95 | Preview flush p95 | Load median | Process peak KiB |
|---|---|---|---|---|---|---|
| 100 | 0.092 / 0.175 | 0.031 / 0.048 | 0.002 | 0.036 | 0.112 | 6,668 |
| 1,000 | 0.904 / 1.244 | 0.276 / 0.480 | 0.008 | 0.322 | 1.079 | 8,072 |
| 10,000 | 9.120 / 13.215 | 3.083 / 4.252 | 0.111 | 3.571 | 10.933 | 22,852 |
| 10,000 mixed | 2.601 / 2.812 | 1.392 / 1.839 | 0.033 | 1.446 | 2.922 | 11,196 |
| 100,000 | 108.790 / 129.693 | 44.807 / 48.467 | 0.645 | 34.990 | 131.525 | 169,604 |

The [original native test](verification/baseline.txt) measured 59.35 ms load and 45.69 ms edit once, with different compilation settings. At 10,000 lines the release baseline spent a median 6.11 ms counting words, 2.78 ms generating preview blocks, 0.032 ms copying text and 0.018 ms on mutation with undo history. Component timings run separately. The editor now recounts only affected lines, including multiline edits and history replay. This preserves Blood's bounded native history. The latest 10,000-line middle and end inserts took 3.15 and 3.27 ms median. Undo and redo fell from 9.68 and 9.70 ms in the intermediate suite to 3.25 and 3.21 ms. The tradeoff was a rise in first-insert median from 2.70 to 3.08 ms and load from 9.56 to 10.93 ms. Visible row construction and syntax took 0.093 ms median. A separate [ASCII fast path experiment](verification/experiment-ascii.json) slowed counting on the mixed-script line workload and was reverted.

The synchronous 100,000-line path misses 30 ms. For documents of at least 64 KiB the UI schedules the latest full preview 55 ms after editing and skips stale work. A 10 MB document took 361.8 ms to load, 142.7 ms per synchronous edit and 119.1 ms for a preview flush, all medians over 2 trials. Process peak was 381,200 KiB. A flush can still pause the UI. Parsing and block construction are measured together. The unbounded single-paragraph and undo workloads need further work. The multi-gigabyte stress profile was not executed on this memory-constrained host.

## Desktop measurements

[Native X11 session](verification/desktop.txt), [scaling runs](verification/scaling.txt), [package launches](verification/package-tests.txt). Xvfb and Mesa lavapipe, no physical GPU. The timer starts before exec and stops when xdotool observes a mapped window, with up to roughly 50 ms polling delay. In six warm scale runs the median was 169 ms, range 168–170 ms. These were separate processes and disposable homes.

A [20-run empty window test](verification/lifecycle.json) used 10 ms polling plus command overhead. Median warm launch was 183.66 ms and p95 was 217.63 ms. Enter on Quit to process exit took 19.77 ms median and 25.80 ms p95. An [initial run with xdotool --sync](verification/lifecycle-sync.json) measured 527.90 ms median to detection. The detection method materially affects results. True cold startup and first interactive frame remain unmeasured.

In the [100-event input test](verification/latency.json), source pixel changes took 18.46 ms median and 20.31 ms p95 from synthetic input. Preview changes took 18.37 and 20.38 ms respectively. The 16.7 ms typing target was missed. This measures the first change inside two X11 regions and includes observation overhead. It cannot isolate a GPU or physical display.

Median empty RSS was 171,294 KiB. A 1122 × 701 split fixture reported 178,968 KiB RSS, 146,382 KiB PSS and 131,032 KiB private clean plus dirty. CPU delta was 0 ticks over 10 idle seconds at 100 ticks/s. Peak RSS through resize to 3840 × 2160 and interaction was 203,024 KiB. A separate 10,000-line mixed graphical run reported 181,200 KiB RSS. Empty, ordinary and 10k RSS targets were missed. Measurements include software graphics and font resources. Further profiling must distinguish driver allocations from editor buffers before assigning a cause. VRAM, physical presentation latency, sustained frame rate, battery draw and hardware acceleration remain unmeasured. [Stress log](verification/stress.txt) covers a short interaction loop only.

The 100-cycle scripted mode, theme, find, edit, undo and resize run started at 176,740 KiB RSS and sampled 180,564 KiB at every tenth cycle from 10 through 100. The fixture still matched its original bytes at exit. This does not establish long-duration leak freedom.

## Hosted stress run

[Ubuntu CI run](https://github.com/ChSab178/BloodMark/actions/runs/51947543410) on a 4-vCPU EPYC 9V74 VM, 16,367,500 KiB RAM. [Host log](verification/hosted-stress.txt) and [measurements](verification/hosted-stress.json). One sample per size from the intermediate implementation before the final line cache. These are feasibility checks with the native model only. Do not compare them directly to the laptop runs.

| Input | Model load ms | Source ms | Synchronous edit ms | Flush ms | Peak KiB |
|---|---:|---:|---:|---:|---:|
| 1,000,000 lines / 35 MB | 941 | 16.77 | 453 | 434 | 1,057,780 |
| 50 MB | 1,381 | 33.13 | 695 | 670 | 1,411,852 |
| 99,999,999 bytes | 2,721 | 65.69 | 1,383 | 1,298 | 2,731,856 |

UTF-8 boundary rounding removed one byte from the 100 MB case. All finished. The measurements rule out a low-memory or consistently interactive large-file claim. The next optimization should target whole-paragraph preview reconstruction, suffix movement and retained copies. Measure each change against the same datasets.
