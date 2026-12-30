#!/usr/bin/env python3
"""Le scene per il video di presentazione, dall'app vera già associata.

  ripresa_scheda.py <cartella> <en|it>   scrive scheda-<lingua>.mp4 e .json
"""
import json, os, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from regia import ADB, adb, alerted, ask, screen, tap

out, lang = sys.argv[1], sys.argv[2]
T = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), f"../../lib/l10n/app_{lang}.arb")))
JOB, LOOK, DONE = {
    "en": ("Add our Christmas hours to the home page.", "photo", "Christmas hours are on"),
    "it": ("Aggiungi gli orari di Natale alla pagina iniziale.", "foto", "orari di Natale sono"),
}[lang]
marks = []
def mark(name):
    marks.append((name, round(time.time() - start, 2))); print(marks[-1], flush=True)
def wait(text, tries=30):
    for _ in range(tries):
        if any(text.lower() in label.lower() for label, _, _ in screen()): return
        time.sleep(0.2)
    raise SystemExit(f"non arriva «{text}»: {[l for l, _, _ in screen()]}")
def key(code): adb("shell", "input", "keyevent", str(code))
def finger():
    for _ in range(4):  # la richiesta di Android può tardare; a vuoto non fa nulla
        time.sleep(0.9); adb("emu", "finger", "touch", "1"); time.sleep(0.4); adb("emu", "finger", "remove")
def type_(text):
    for word in text.replace(" ", " \0").split("\0"):
        adb("shell", f"input text '{word.replace(' ', '%s')}'")

adb("shell", "settings put system show_touches 1; cmd statusbar collapse; rm -f /sdcard/s.mp4")
wait(T["searchWorks"])
recorder = subprocess.Popen([*ADB, "shell", "screenrecord --bit-rate 12000000 --time-limit 175 /sdcard/s.mp4"])
time.sleep(1.5); start = time.time() - 1.2
try:
    mark("elenco"); time.sleep(3.5)
    key(3); time.sleep(1.5); mark("casa"); ask(); alerted(); time.sleep(1.6)
    adb("shell", "input", "tap", "500", "170"); mark("tocca")
    wait(T["wantsPermission"]); mark("richiesta"); time.sleep(2)
    tap(T["actionApprove"]); wait(T["semanticExplicitConfirmFor"].split("{")[0]); mark("conferma")
    tap(T["semanticExplicitConfirmFor"].split("{")[0], 1500); finger(); mark("impronta")
    wait(T["demoDeployDone"][:20]); mark("pubblicato"); time.sleep(2.5)
    key(4); wait(T["demoSearchYes"]); mark("domanda"); time.sleep(1.5)
    tap(T["demoSearchYes"]); mark("risposto"); time.sleep(5)
    if not any(T["actionHandOff"] == l for l, _, _ in screen()): key(4); time.sleep(1)
    tap(T["actionHandOff"]); wait(T["handOffTitle"]); mark("affida"); time.sleep(0.5)
    adb("shell", "input", "tap", "540", "420"); time.sleep(1); mark("scrive"); type_(JOB); time.sleep(0.5); key(4); time.sleep(0.8)
    tap("bakery-website"); mark("scelto"); time.sleep(1.2)
    tap(T["handOffTo"].replace("{agent}", "Codex")); finger(); mark("affidato")
    wait(DONE, 60); mark("natale"); time.sleep(2.5)
    key(4); wait(T["searchWorks"]); mark("cerca"); tap(T["searchWorks"]); time.sleep(1.2); mark("campo"); type_(LOOK); time.sleep(3); mark("fine")
    print([l for l, _, _ in screen()])
finally:
    adb("shell", "pkill -INT screenrecord; true"); recorder.wait(20); time.sleep(1)
    adb("pull", "/sdcard/s.mp4", f"{out}/scheda-{lang}.mp4")
    json.dump(marks, open(f"{out}/scheda-{lang}.json", "w"))
