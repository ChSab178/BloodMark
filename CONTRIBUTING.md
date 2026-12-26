# Contributing

Read AGENTS.md and BUILD.md first. Keep edits in Blood with the pinned pkg/ui stack. Base work on the current development branch. Keep native differences in the platform adapters and the runner. Add regression cases for every change to saving, Unicode movement, theme resolution, event routing and session restore. Native tests must use disposable files.

Run scripts/offline.sh test, check and release separately. Exercise both reference themes and each changed interaction in a native window. Include the host, exact steps and results, including failures. For performance work, follow BENCHMARKS.md. Never check in build directories, user sessions, private documents or machine settings. Workflows use read-only permissions and standard runners on public repositories. Do not publish or sign releases as part of a test.
