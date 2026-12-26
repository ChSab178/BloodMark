# Repeatable measurements

From the project root with Blood 0.0.23, Clang, Python 3 and GNU time installed, run the following commands. Keep the machine otherwise idle, use a consistent power profile, and record hardware and compiler configuration alongside new measurements. Supply a fresh report name.

```sh
benchmarks/run.sh local
benchmarks/run.sh quick --quick
# Use only on machines with enough memory for multi-gigabyte working sets
benchmarks/run.sh stress-large --stress
scripts/virtual-display.sh stress
scripts/virtual-display.sh latency
python3 verification/tools/lifecycle.py
SCREEN=3840x2160 scripts/virtual-display.sh suite
```

The script compiles the native benchmark entry point in an isolated offline Blood workspace. Python collects samples from the executable, computes median and nearest-rank percentiles, and writes verification/NAME.json. Times are milliseconds from std.perf.now_ns. Allocation deltas count calls as reported by Blood. Peak KiB comes from GNU time for the whole subprocess, including the generator and retained benchmark data. Each dataset runs in its own process. First sample includes initial allocations. No page cache eviction is attempted. Tests with fewer than 20 or 100 samples omit p95 or p99 respectively. Maximum and raw values are retained.

The plain dataset repeats English emphasis and Urdu, 35 bytes per line including LF. Mixed exercises headings, lists, a table, fences, combining text and multilingual lines. Byte datasets truncate at a UTF-8 boundary. The default set spans 100 through 100,000 lines and 10,000 through 10,000,000 bytes. Stress selects one million lines, 50 MB and 100 MB, with one iteration per case. Avoid extrapolating percentiles from stress mode.

Load includes normalization and model creation from memory. The first, middle and last operations measure consecutive single-character inserts through synchronous preview replacement. Undo and redo use that same path. source_first times source processing with deferred preview, followed by a separate flush. The 20-character burst defers preview. Visible rows and syntax cover up to 36 rows at 450 points. The workspace microbenchmark scans one temporary file with the production size cap. At 10 MB it measures skipping the file. The theme batch resolves 100 minimal in-memory palettes. The atomic write microbenchmark excludes the conflict check for a named file. None of these model timings measure a presented frame.

See [performance](PERFORMANCE.md) for startup and idle sampling, boundaries and misses.

To isolate the high-memory profile from the development laptop, use `gh workflow run native.yml --ref development/native-editor -f stress=true -f full=false` under the public-repository conditions in BUILD.md. The Ubuntu job uploads verification/ci.json and the host description in build/tests.log.

The desktop tools use a release build and a private virtual display. See TESTING.md for dependencies. The lifecycle script requires xvfb-run, xdotool and a working Vulkan driver. It uses 20 fresh temporary homes, starts a new process per sample and checks for a visible window every 10 ms plus process overhead. It samples RSS 600 ms after focus. The shutdown clock starts before xdotool invokes Enter on the selected Quit command and ends after process exit. The startup clock excludes X server provisioning. This measures warm OS caches and empty editor sessions.

The latency mode sends 100 alternating letter and Backspace events through XTest with a 100 ms gap. It uses XGetImage to detect the first pixel difference in each of two rectangles inside the test window. The sample includes synthetic input, application logic, the virtual desktop pipeline and observation overhead. Polling sleeps 0.5 ms between checks. A changed pixel is a proxy for a visible update. Hardware input, compositor scanout, GPU upload timing and monitor latency are outside this test.
