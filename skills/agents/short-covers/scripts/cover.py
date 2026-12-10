#!/usr/bin/env python3
"""Pixel-art cover for a vertical short, in the AI Addict style.

  cover.py make  --title T --line L --bg "violet #7C5CFF" --look "..." --face me.jpg --icon app.png --out DIR [--variants 2]
  cover.py edit  --from DIR/x.png --change "the subtitle becomes near-black #141414 with no glow" --out DIR/x-fix.png
  cover.py sheet DIR/*.png --out sheet.jpg
  cover.py final DIR/x.png --out /path/name-cover.jpg

Needs OPENROUTER_API_KEY (e.g. from Doppler) and ffmpeg.
"""
import argparse, base64, json, mimetypes, os, subprocess, sys, urllib.error, urllib.request
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
STYLE_REF = os.path.join(HERE, "..", "assets", "style-ref.jpg")
MODEL = "openai/gpt-image-2.5-sunburst"

MAKE = """Vertical 9:16 short-video cover. Copy the style and layout of image 1 exactly, but use the person from image 2 and the app icon from image 3.

Layout like image 1:
- Background: one flat solid color, {bg}, with a few chunky pixel-art square clusters in a slightly darker and slightly lighter shade of that color in the corners and edges, exactly like image 1.
- At the top: the title "{title}" in the same chunky blocky pixel-art display font as image 1, very large, {title_color}, centered, on one line.
- Directly under it: the line "{line}" in a small monospaced font, {line_color}, centered, like image 1.
- Just above the title, centered and small: the app icon from image 3, exactly as given. Leave a small empty margin above the icon.
- Bottom half: the man from image 2, real photo, same face, same glasses, same hair, his real proportions, not retouched, framed from the chest up, centered, filling the bottom of the frame, like image 1. {look} Natural lighting that matches the background, sharp, realistic, not plastic.

No other text, no logos, no badges, no borders, no extra elements."""

EDIT = """Edit image 1. Keep everything identical: the person, face, glasses, expression, outfit, background, icon, title, layout, positions and sizes.
Change only this: {change}
No other changes."""


def generate(prompt, out, images):
    refs = [{"type": "image_url", "image_url": {"url": f"data:{mimetypes.guess_type(p)[0] or 'image/png'};base64,"
                                                + base64.b64encode(open(p, "rb").read()).decode()}} for p in images]
    body = {"model": MODEL, "prompt": prompt, "aspect_ratio": "9:16", "resolution": "2K", "output_format": "png",
            "quality": "high", "input_references": refs}
    req = urllib.request.Request("https://openrouter.ai/api/v1/images", data=json.dumps(body).encode(),
                                 headers={"Authorization": "Bearer " + os.environ["OPENROUTER_API_KEY"], "Content-Type": "application/json"})
    try:
        r = json.loads(urllib.request.urlopen(req, timeout=900).read())
    except urllib.error.HTTPError as e:
        return f"{out}: HTTP {e.code} {e.read().decode(errors='replace')[:400]}"
    d = (r.get("data") or [{}])[0]
    if d.get("b64_json"):
        data = base64.b64decode(d["b64_json"])
    elif d.get("url", "").startswith("data:"):
        data = base64.b64decode(d["url"].split(",", 1)[1])
    elif d.get("url"):
        data = urllib.request.urlopen(d["url"]).read()
    else:
        return f"{out}: unknown response {json.dumps(r)[:400]}"
    open(out, "wb").write(data)
    return f"saved {out} cost {(r.get('usage') or {}).get('cost')}"


def sheet(paths, out):
    n = len(paths)
    scale = "".join(f"[{i}]scale=360:640[v{i}];" for i in range(n))
    stack = "".join(f"[v{i}]" for i in range(n)) + (f"hstack={n}" if n > 1 else "null")
    subprocess.run(["ffmpeg", "-v", "error", "-y", *sum((["-i", p] for p in paths), []),
                    "-filter_complex", scale + stack, out], check=True)
    print("sheet", out)


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("make")
    m.add_argument("--title", required=True); m.add_argument("--line", required=True)
    m.add_argument("--bg", required=True, help='colour name and hex, e.g. "warm sunny yellow #FFD23F"')
    m.add_argument("--title-color", default="white", help='"white" on dark or saturated backgrounds, "near-black #141414" on light ones')
    m.add_argument("--line-color", default="in a bright contrasting color with a soft glow",
                   help='how the subtitle is coloured; on yellow or white use "in near-black #141414, no glow"')
    m.add_argument("--look", required=True, help="outfit and expression, one or two sentences")
    m.add_argument("--face", required=True); m.add_argument("--icon", required=True)
    m.add_argument("--ref", default=STYLE_REF); m.add_argument("--out", required=True)
    m.add_argument("--name", default="cover"); m.add_argument("--variants", type=int, default=2)
    e = sub.add_parser("edit")
    e.add_argument("--from", dest="src", required=True); e.add_argument("--change", required=True); e.add_argument("--out", required=True)
    s = sub.add_parser("sheet"); s.add_argument("paths", nargs="+"); s.add_argument("--out", required=True)
    f = sub.add_parser("final"); f.add_argument("src"); f.add_argument("--out", required=True)
    a = ap.parse_args()

    if a.cmd in ("make", "edit") and not os.environ.get("OPENROUTER_API_KEY"):
        sys.exit("OPENROUTER_API_KEY is not set: export it from Doppler first")

    if a.cmd == "make":
        os.makedirs(a.out, exist_ok=True)
        prompt = MAKE.format(bg=a.bg, title=a.title, title_color=a.title_color, line=a.line, line_color=a.line_color, look=a.look)
        open(os.path.join(a.out, f"{a.name}-prompt.txt"), "w").write(prompt)
        outs = [os.path.join(a.out, f"{a.name}-{chr(97 + i)}.png") for i in range(a.variants)]
        with ThreadPoolExecutor(a.variants) as pool:
            for msg in pool.map(lambda o: generate(prompt, o, [a.ref, a.face, a.icon]), outs):
                print(msg)
        done = [o for o in outs if os.path.exists(o)]
        if done:
            sheet(done, os.path.join(a.out, f"{a.name}-sheet.jpg"))
    elif a.cmd == "edit":
        print(generate(EDIT.format(change=a.change), a.out, [a.src]))
    elif a.cmd == "sheet":
        sheet(a.paths, a.out)
    elif a.cmd == "final":
        # The model returns 864x1536; platforms want 1080x1920.
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", a.src, "-vf", "scale=1080:1920:flags=lanczos", "-q:v", "2", a.out], check=True)
        print("final", a.out)


if __name__ == "__main__":
    main()
