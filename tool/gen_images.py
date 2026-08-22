"""Generates the landing page's ambient artwork via the Gemini image API.

    python tool/gen_images.py

These are atmosphere only. The hero centrepiece is a live DOM recreation of the
real KeySense interface — for a developer tool, showing the actual product beats
an illustration of one, and generated art in that slot is what makes a landing
page look synthetic.

The key is read from GEMINI_API_KEY, falling back to the value in .mcp.json so
it lives in exactly one place.
"""

from __future__ import annotations

import base64
import json
import os
import pathlib
import urllib.error
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "site" / "public" / "img"
MODEL = "gemini-2.5-flash-image"


def api_key() -> str:
    key = os.environ.get("GEMINI_API_KEY")
    if key:
        return key
    cfg = ROOT / ".mcp.json"
    if cfg.exists():
        data = json.loads(cfg.read_text(encoding="utf-8"))
        env = data["mcpServers"]["nano-banana"]["env"]
        return env["GEMINI_API_KEY"]
    raise SystemExit("No GEMINI_API_KEY found.")


# A shared style clause keeps the set coherent. Without it each image drifts
# into a different look and the page stops feeling like one thing.
STYLE = (
    "Dark editorial abstract render on near-black #0F1115. Restrained palette: "
    "deep indigo #2E4180, periwinkle #6C7FF0, soft violet #A78BFA, one sparing "
    "warm amber #F2A65A accent. Fine grain, subtle depth of field, generous "
    "negative space. Physically plausible light. No text, no letters, no "
    "numbers, no logos, no user interface, no keyboards, no hands, no people. "
    "Not glossy, not neon, not a stock-photo look, no lens flare."
)

IMAGES = {
    "hero-ambient": (
        "An extremely subtle abstract field of soft light suggesting scattered "
        "data points settling into a faint horizontal band, most of the frame "
        "empty near-black, light concentrated in a soft bloom in the lower "
        "third, like a long-exposure photograph of distant signal. "
        "Composition must leave the centre and upper area almost completely "
        "dark and empty so foreground content sits on top of it. " + STYLE
    ),
    "privacy-ambient": (
        "A dark abstract composition of a solid opaque volume in the "
        "foreground with faint light passing around but not through it, "
        "suggesting something contained and sealed without depicting a lock or "
        "a shield. Quiet, still, mostly empty frame. " + STYLE
    ),
    "og-card": (
        "A wide cinematic abstract banner: a faint horizontal gradient band of "
        "indigo and violet light across a near-black field, softly diffused, "
        "with the lower two thirds almost entirely empty dark space. "
        "Balanced for use as a social preview background. " + STYLE
    ),
}


def generate(name: str, prompt: str, key: str) -> None:
    url = (
        f"https://generativelanguage.googleapis.com/v1beta/models/"
        f"{MODEL}:generateContent?key={key}"
    )
    body = json.dumps(
        {
            "contents": [{"parts": [{"text": prompt}]}],
            "generationConfig": {"responseModalities": ["IMAGE"]},
        }
    ).encode()

    req = urllib.request.Request(
        url, data=body, headers={"Content-Type": "application/json"}
    )
    try:
        with urllib.request.urlopen(req, timeout=180) as r:
            data = json.load(r)
    except urllib.error.HTTPError as e:
        raise SystemExit(f"{name}: HTTP {e.code} {e.read().decode()[:400]}")

    for part in data["candidates"][0]["content"]["parts"]:
        inline = part.get("inlineData") or part.get("inline_data")
        if not inline:
            continue
        OUT.mkdir(parents=True, exist_ok=True)
        target = OUT / f"{name}.png"
        target.write_bytes(base64.b64decode(inline["data"]))
        kb = target.stat().st_size // 1024
        print(f"  wrote {target.relative_to(ROOT)}  ({kb} KB)")
        return

    raise SystemExit(f"{name}: no image in response")


def main() -> None:
    key = api_key()
    print(f"Generating {len(IMAGES)} images with {MODEL}\n")
    for name, prompt in IMAGES.items():
        print(f"- {name}")
        generate(name, prompt, key)
    print("\nDone.")


if __name__ == "__main__":
    main()
