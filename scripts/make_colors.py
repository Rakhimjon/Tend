#!/usr/bin/env python3
#
#  make_colors.py
#  Tend
#
#  Created by Rakhim Abdullayev on 01.12.2026.
#
#  Regenerates Tend/Core/DesignSystem/Colors.xcassets and the AccentColor set.
#  Edit the PALETTE table, then run: python3 scripts/make_colors.py
#
import json, os, sys

ROOT = os.path.join(os.path.dirname(__file__), "..", "Tend")
# name: (light hex, dark hex)
PALETTE = {
    "AppBackground": ("F6F7F9", "0E0F12"),
    "AppSurface":    ("FFFFFF", "1A1C21"),
    "AppTrack":      ("DDE1E8", "393D46"),
    # Launch screen + splash. Same in both modes so the hand-off never flashes.
    "SplashBackground": ("3A6FF8", "3A6FF8"),
    "HabitBlue":     ("3A6FF8", "6B95FF"),
    "HabitIndigo":   ("5B5BD6", "8C8CF2"),
    "HabitTeal":     ("1F9E9A", "4CC7C2"),
    "HabitSage":     ("5E9A6E", "84C194"),
    "HabitPlum":     ("9A5BB8", "C28BDC"),
    "HabitRose":     ("D0607A", "E88AA0"),
    "HabitSand":     ("B08A4E", "D2AE73"),
    "HabitSlate":    ("5F6B7A", "9AA5B3"),
}
ACCENT = ("3A6FF8", "6B95FF")

def comps(h):
    return {"red": f"0x{h[0:2]}", "green": f"0x{h[2:4]}", "blue": f"0x{h[4:6]}", "alpha": "1.000"}

def colorset(path, light, dark):
    os.makedirs(path, exist_ok=True)
    data = {"colors": [
        {"idiom": "universal", "color": {"color-space": "srgb", "components": comps(light)}},
        {"idiom": "universal", "appearances": [{"appearance": "luminosity", "value": "dark"}],
         "color": {"color-space": "srgb", "components": comps(dark)}},
    ], "info": {"author": "xcode", "version": 1}}
    with open(os.path.join(path, "Contents.json"), "w") as f:
        json.dump(data, f, indent=2)

info = {"info": {"author": "xcode", "version": 1}}
catalog = os.path.join(ROOT, "Core/DesignSystem/Colors.xcassets")
os.makedirs(catalog, exist_ok=True)
json.dump(info, open(os.path.join(catalog, "Contents.json"), "w"), indent=2)
for name, (l, d) in PALETTE.items():
    colorset(os.path.join(catalog, f"{name}.colorset"), l, d)
assets = os.path.join(ROOT, "Resources/Assets.xcassets")
os.makedirs(assets, exist_ok=True)
json.dump(info, open(os.path.join(assets, "Contents.json"), "w"), indent=2)
colorset(os.path.join(assets, "AccentColor.colorset"), *ACCENT)
print("colors written")
