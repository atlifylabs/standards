"""Check the final Android stroke weights independently of web SVG weights."""
import math
import runpy
import xml.etree.ElementTree as ET
from pathlib import Path

brand = runpy.run_path(str(Path(__file__).resolve().parents[1] / "sync-brand.py"))
ns = "{http://schemas.android.com/apk/res/android}"
for name in brand["LAUNCHERS"]:
    svg = (brand["MARKS"] / f"{name}.svg").read_text()
    day = brand["launcher"](svg)
    night = brand["launcher"](svg, dark=True)
    assert day.replace("#FFFFFF", "@paper").replace("#000000", "#FFFFFF").replace("@paper", "#000000") == night
    root = ET.fromstring(day)
    assert root.get(ns + "viewportWidth") == root.get(ns + "viewportHeight") == "108"
    frame, symbol = root
    assert frame.get(ns + "strokeWidth") == "3.33"
    assert frame.get(ns + "strokeColor") == "#000000" and frame.get(ns + "fillColor") == "#FFFFFF"
    assert frame.get(ns + "pathData").startswith("M25.67,1.665H82.33")
    assert len(symbol) == len(ET.fromstring(svg)) - 1 > 0
    scale = float(symbol.get(ns + "scaleX"))
    assert scale == float(symbol.get(ns + "scaleY"))
    for axis in "XY":
        assert math.isclose(float(symbol.get(ns + "translate" + axis)) + 32 * scale, 54, abs_tol=0.0001)
    for path in symbol:
        if path.get(ns + "strokeColor"):
            assert math.isclose(float(path.get(ns + "strokeWidth")) * scale, 3.33, abs_tol=0.0001)
        else:
            assert path.get(ns + "fillColor") == "#000000"
    print(f"{name} · frame, symbol weight and night resources OK")
