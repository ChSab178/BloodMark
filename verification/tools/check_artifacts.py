"""Inspect downloaded Native workflow artifacts without launching their code."""
import json
from pathlib import Path
import plistlib
import struct
import sys
import tarfile
import zipfile


def check(condition, message):
    if not condition:
        raise SystemExit(message)


def resources(names, base):
    for path in sorted(Path("assets").rglob("*")) + sorted(Path("licenses").rglob("*")):
        if path.is_file():
            check(base + path.as_posix() in names, f"Missing {path}")


def windows_arch(data):
    check(data[:2] == b"MZ", "Bad MZ header")
    header = struct.unpack_from("<I", data, 60)[0]
    check(data[header:header + 4] == b"PE\0\0", "Bad PE header")
    return struct.unpack_from("<H", data, header + 4)[0]


root = Path(sys.argv[1])
for target in ("ubuntu-24.04", "ubuntu-24.04-arm", "windows-2025", "macos-26"):
    job = root / ("Native-" + target)
    build = job / "build"
    log = (build / "tests.log").read_text(encoding="utf-8-sig")
    check("failed=0 skipped=0 refused=0" in log and "passed=0 " not in log, "Test failure")
    print(target, next(line for line in log.splitlines() if "passed=" in line))
    if target.startswith("ubuntu"):
        arm = target.endswith("-arm")
        prefix = "linux-aarch64/" if arm else "linux-x86_64/"
        with tarfile.open(build / "linux.tar.gz") as archive:
            resources(archive.getnames(), prefix)
            for name in ["bloodmark", "lib/libwgpu_native.so"]:
                handle = archive.extractfile(prefix + name)
                header = handle.read(20)
                check(header.startswith(b"\x7fELF\x02\x01"), "Expected 64-bit little endian ELF")
                check(int.from_bytes(header[18:20], "little") == (183 if arm else 62), "Wrong ELF architecture")
                print(name, archive.getmember(prefix + name).size, "bytes")
        check((job/"verification/screenshots/smoke.png").read_bytes().startswith(b"\x89PNG"), "No screenshot")
        check(len(json.loads((job/"verification/ci.json").read_text())["cases"]) > 0, "Empty benchmark")
    elif target == "windows-2025":
        with zipfile.ZipFile(build/"Bloodmark-windows-x86_64.zip") as archive:
            check(archive.testzip() is None, "Corrupt Windows archive")
            resources(archive.namelist(), "")
            exe = archive.read("bloodmark.exe")
            check(windows_arch(exe) == 0x8664, "Wrong Windows machine")
            print("bloodmark.exe", len(exe), "bytes")
        windows_arch((build/"Bloodmark-setup-x64.exe").read_bytes())
        check("Windows top-level window detected" in log, "No window")
    else:
        with zipfile.ZipFile(build/"Bloodmark-macOS-arm64.zip") as archive:
            check(archive.testzip() is None, "Corrupt Apple archive")
            prefix = "Bloodmark.app/Contents/"
            resources(archive.namelist(), prefix + "Resources/")
            plist = plistlib.loads(archive.read(prefix+"Info.plist"))
            check(plist["CFBundleExecutable"] == "bloodmark", "Bad executable path")
            check(prefix+"Resources/"+plist["CFBundleIconFile"] in archive.namelist(), "Missing icon")
            exe = archive.read(prefix+"MacOS/bloodmark")
            check(struct.unpack_from("<II",exe) == (0xfeedfacf,0x100000c), "Expected arm64 Mach-O")
            print("Mach-O", len(exe), "bytes")
        check("is VALID" in log and "still running after six seconds" in log, "Missing DMG or process check")
print("Four native artifacts checked")
