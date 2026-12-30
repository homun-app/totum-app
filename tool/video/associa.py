#!/usr/bin/env python3
"""Associa da capo il telefono simulato, fuori dalle riprese. Lingua: en o it."""
import json, os, re, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from regia import adb, admin, confirm, screen, tap
lang = sys.argv[1]
T = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), f"../../lib/l10n/app_{lang}.arb")))
def wait(text):
    for _ in range(30):
        if any(text.lower() in label.lower() for label, _, _ in screen()): return
        time.sleep(0.3)
    raise SystemExit(f"non arriva «{text}»")
adb("shell", "cmd statusbar collapse; pm clear app.homun.totum; pm grant app.homun.totum android.permission.POST_NOTIFICATIONS; pm grant app.homun.totum android.permission.RECORD_AUDIO")
adb("shell", f"cmd locale set-app-locales app.homun.totum --user 0 --locales {dict(en='en-US', it='it-IT')[lang]}")
time.sleep(1)
adb("shell", "am", "start", "-W", "-n", "app.homun.totum/app.totum.totum_flutter.MainActivity")
for _ in range(20):  # all'avvio può chiedere l'impronta
    if any(T["demoTry"] == label for label, _, _ in screen()): break
    adb("emu", "finger", "touch", "1"); time.sleep(0.5); adb("emu", "finger", "remove"); time.sleep(1)
labels = [label for label, _, _ in screen()]
tap(labels[labels.index(T["demoTry"]) - 1]); wait(T["pairingEnterShortCode"])
opened = admin("openPairing")
tap(T["pairingEnterShortCode"]); wait(T["pairingAddressLabel"]); tap(T["pairingAddressLabel"]); time.sleep(1)
adb("shell", "input", "text", "10.0.2.2:" + opened["manual"][0].rsplit(":", 1)[1])
adb("shell", "input", "tap", "540", "690"); time.sleep(1)
adb("shell", "input", "text", opened["shortCode"]); time.sleep(1)
adb("shell", "input", "keyevent", "4"); time.sleep(1)
tap(T["pairingStart"]); wait(T["pairingVerificationCode"]); print(confirm()["accepted"]); time.sleep(6)
print([label for label, _, _ in screen()])
