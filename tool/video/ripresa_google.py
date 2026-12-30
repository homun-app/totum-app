#!/usr/bin/env python3
"""Una ripresa sola, senza stacchi, del servizio in primo piano per Google.

  ripresa_google.py <cartella>   scrive google.mp4 e google.json (i tempi)
Il telefono ha l'app appena installata, il dito 1 registrato e motore.sh acceso.
"""
import json, os, re, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from regia import ADB, adb, admin, alerted, ask, confirm, find, screen, tap

out, marks = sys.argv[1], []
def mark(name):
    marks.append((name, round(time.time() - start, 2)))
    print(marks[-1], flush=True)
def wait(text, tries=20):
    for _ in range(tries):
        if any(text.lower() in label.lower() for label, _, _ in screen()):
            return
        time.sleep(0.3)
    raise SystemExit(f"non arriva «{text}»")
def type_(text):
    for char in text:
        adb("shell", "input", "text", char)

adb("shell", "settings put system show_touches 1; input keyevent 3; cmd statusbar collapse; rm -f /sdcard/g.mp4")
time.sleep(2)
recorder = subprocess.Popen([*ADB, "shell", "screenrecord --bit-rate 12000000 --time-limit 175 /sdcard/g.mp4"])
time.sleep(1.5)
start = time.time() - 1.2
try:
    mark("apre")
    adb("shell", "am", "start", "-n", "app.homun.totum/app.totum.totum_flutter.MainActivity")
    wait("Pair a computer"); mark("benvenuto"); time.sleep(1)
    tap("Pair a computer"); wait("Enter the short code")
    opened = admin("openPairing")
    port = opened["manual"][0].rsplit(":", 1)[1]
    tap("Enter the short code"); wait("Computer address"); mark("codice")
    tap("Computer address"); time.sleep(0.8); type_(f"10.0.2.2:{port}")
    adb("shell", "input", "tap", "540", "690"); time.sleep(0.5); type_(opened["shortCode"]); time.sleep(0.6)
    adb("shell", "input", "keyevent", "4"); time.sleep(0.6)
    tap("Start pairing"); wait("Verification code"); mark("verifica"); time.sleep(2.5)
    print(confirm()["accepted"]); mark("confermato")
    wait("Allow Totum"); tap("Allow"); wait("garden-notes"); mark("lavori"); time.sleep(3)
    adb("shell", "input", "keyevent", "3"); mark("sfondo"); time.sleep(1.5)
    adb("shell", "cmd", "statusbar", "expand-notifications"); wait("connected to the computer"); mark("fissa"); time.sleep(3.5)
    adb("shell", "cmd", "statusbar", "collapse"); time.sleep(1.5)
    mark("chiede"); ask(); alerted(); time.sleep(1.6)
    adb("shell", "input", "tap", "500", "170"); mark("avviso")
    wait("Asks permission for this"); mark("richiesta"); time.sleep(2.5)
    tap("Approve"); wait("Explicit confirmation"); tap("Explicit confirmation", 1500); mark("tieni"); time.sleep(2)
    adb("emu", "finger", "touch", "1"); time.sleep(0.5); adb("emu", "finger", "remove"); mark("impronta")
    wait("new hours are online", 40); mark("fatto"); time.sleep(3)
    adb("shell", "input", "keyevent", "3"); time.sleep(1.2)
    adb("shell", "cmd", "statusbar", "expand-notifications"); wait("connected to the computer"); mark("ancora"); time.sleep(1.5)
    for item in admin("listControllers")["controllers"]:
        admin("revokeController", controllerId=item["controllerId"])
    mark("scollegato"); time.sleep(5); mark("fine")
    print([label for label, _, _ in screen()][:12])
finally:
    adb("shell", "pkill -INT screenrecord; true"); recorder.wait(20); time.sleep(1)
    adb("pull", "/sdcard/g.mp4", f"{out}/google.mp4")
    json.dump(marks, open(f"{out}/google.json", "w"))
