"""Developer check. Requires jsonschema 4, outside the desktop runtime."""
import json
from pathlib import Path
from jsonschema import Draft202012Validator


def luminance(rgb):
    channels = [int(rgb[at:at+2], 16)/255 for at in (1,3,5)]
    linear = [v/12.92 if v <= .04045 else ((v+.055)/1.055)**2.4 for v in channels]
    return sum(weight*v for weight, v in zip([.2126, .7152, .0722], linear))


def ratio(a, b):
    dark, light = sorted((luminance(a), luminance(b)))
    return (light+.05)/(dark+.05)


schema = json.loads(Path("bloodmark-theme.schema.json").read_text())
Draft202012Validator.check_schema(schema)
validator = Draft202012Validator(schema)
files = sorted(Path("assets/themes").glob("*.bloodtheme.json"))
assert len(files) == 11
seen = set()
for path in files + sorted(Path("examples").glob("*.bloodtheme.json")):
    data = json.loads(path.read_text(encoding="utf8"))
    validator.validate(data)
    assert data["id"] not in seen
    seen.add(data["id"])
    if path not in files:
        print(data["id"], "schema valid")
        continue
    palette = data["colors"]
    bg = palette["window.background"]
    fg = palette["window.foreground"]
    ratios = {
        "body": ratio(fg, bg),
        "muted": ratio(palette["text.muted"], bg),
        "sidebar": ratio(fg,palette["sidebar.background"]),
        "selection":ratio(fg,palette["editor.selectionBackground"]),
        "syntax":min(ratio(color,bg) for color in data["syntax"].values()),
    }
    print(data["id"], "schema valid", *(f"{k}={v:.2f}" for k,v in ratios.items()))
    assert min(ratios.values()) >= 4.5
