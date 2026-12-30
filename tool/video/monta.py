#!/usr/bin/env python3
"""Mette i titoli accanto alle riprese vere, con i caratteri dell'app.

Le scene: {"clip", "da", "a", "titolo": [righe], "nota", "velocita"}; una scena
senza "clip" è un cartello con la mascotte. Uscita 1920 × 1080, 30 al secondo.
"""
import html, os, re, subprocess, tempfile, textwrap

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MASCOT = re.search(r'<g id="mascot">.*?</g>', open(f"{ROOT}/assets/brand/totum-mascot.svg").read(), re.S)[0]
INK, MUTED, LIME, PAPER = "#F3F4F2", "#A9AFA8", "#C6F91F", "#161616"
PH, PW, PX, PY = 1000, 450, 1230, 40


def run(*args, **more):
    subprocess.run(args, check=True, **more)


def draw(work, name, body):
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080">{body}</svg>'
    open(f"{work}/{name}.svg", "w").write(svg)
    open(f"{work}/fonts.conf", "w").write(
        f"<fontconfig><dir>{ROOT}/assets/google_fonts</dir><cachedir>{work}/cache</cachedir></fontconfig>")
    run("rsvg-convert", f"{work}/{name}.svg", "-o", f"{work}/{name}.png",
        env={**os.environ, "PANGOCAIRO_BACKEND": "fc", "FONTCONFIG_FILE": f"{work}/fonts.conf"})
    return f"{work}/{name}.png"


def text(x, y, size, value, fill=INK, weight=700, spacing=0):
    return (f'<text x="{x}" y="{y}" font-family="Geist" font-size="{size}" font-weight="{weight}" '
            f'letter-spacing="{spacing}" fill="{fill}">{html.escape(value)}</text>')


def side(scene):
    lines, note = scene["titolo"], textwrap.wrap(scene.get("nota", ""), 44)
    y = 540 - (len(lines) * 88 + len(note) * 46) // 2 + 60
    body = f'<rect width="1920" height="1080" fill="{PAPER}"/><g transform="translate(110 70) scale(0.62)">{MASCOT}</g>'
    body += text(170, 108, 40, "totum", spacing=-1)
    for n, line in enumerate(lines):
        body += text(110, y + n * 88, 76, line, spacing=-2.4)
    for n, line in enumerate(note):
        body += text(112, y + len(lines) * 88 + n * 46, 33, line, MUTED, 500)
    return body


def card(scene):
    body = f'<rect width="1920" height="1080" fill="{PAPER}"/><g transform="translate(260 340) scale(6.6)">{MASCOT}</g>'
    body += text(800, 470, 170, "totum", spacing=-6)
    for n, line in enumerate(scene["titolo"]):
        body += text(808, 590 + n * 74, 58, line, weight=500, spacing=-1)
    if scene.get("nota"):
        body += text(808, 610 + len(scene["titolo"]) * 74, 34, scene["nota"], MUTED, 500)
    return body


def build(scenes, out, fade=0.0):
    with tempfile.TemporaryDirectory() as work:
        draw(work, "mask", f'<rect width="1920" height="1080" fill="black"/><rect width="{PW}" height="{PH}" rx="42" fill="white"/>')
        parts, enc = [], ["-r", "30", "-c:v", "libx264", "-preset", "medium", "-crf", "16", "-pix_fmt", "yuv420p"]
        for n, scene in enumerate(scenes):
            part = f"{work}/{n:02}.mp4"
            back = draw(work, f"s{n}", side(scene) if "clip" in scene else card(scene))
            if "clip" in scene:
                speed = scene.get("velocita", 1)
                last = (scene["a"] - scene["da"]) / speed
                graph = (f"[1:v]trim={scene['da']}:{scene['a']},setpts=(PTS-STARTPTS)/{speed},fps=30,tpad=stop_mode=clone:stop_duration=5,"
                         f"scale={PW}:{PH},format=rgba[p];[2:v]crop={PW}:{PH}:0:0,format=gray[m];[p][m]alphamerge[r];"
                         f"[0:v][r]overlay={PX}:{PY}")
                extra = ["-i", scene["clip"], "-loop", "1", "-i", f"{work}/mask.png"]
            else:
                last, graph, extra = scene["durata"], "[0:v]null", []
            if fade:
                graph += f",fade=in:0:d={fade}:color=0x161616,fade=out:st={last - fade}:d={fade}:color=0x161616"
            run("ffmpeg", "-v", "error", "-y", "-loop", "1", "-r", "30", "-i", back, *extra,
                "-filter_complex", graph, "-t", f"{last:.3f}", *enc, part)
            parts.append(part)
        open(f"{work}/list", "w").write("".join(f"file '{p}'\n" for p in parts))
        run("ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", f"{work}/list",
            "-c", "copy", "-movflags", "+faststart", out)
