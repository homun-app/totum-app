#!/usr/bin/env python3
"""La regia dei video: guida il telefono simulato e il computer di prova.

  regia.py vedi                 i testi sullo schermo, con il punto da toccare
  regia.py tocca <testo>        tocca il primo elemento che contiene il testo
  regia.py apri                 il computer apre l'associazione: indirizzo e codice
  regia.py conferma             il computer accetta il telefono in attesa
  regia.py scollega             il computer revoca il telefono
  regia.py chiedi               l'agente chiede il permesso di pubblicare
"""
import json, os, re, socket, struct, subprocess, sys, time

ADB = [os.path.expanduser("~/Library/Android/sdk/platform-tools/adb"), "-s", os.environ.get("TELEFONO", "emulator-5582")]


def adb(*args, **more):
    return subprocess.run([*ADB, *args], capture_output=True, check=True, **more).stdout


def screen():
    for _ in range(5):
        adb("shell", "rm -f /sdcard/v.xml; uiautomator dump /sdcard/v.xml >/dev/null 2>&1; true")
        xml = adb("shell", "cat /sdcard/v.xml 2>/dev/null; true").decode(errors="replace")
        found = []
        for node in re.findall(r"<node [^>]*>", xml):
            get = lambda key: (re.search(rf'\b{key}="([^"]*)"', node) or [None, ""])[1]
            label = (get("text") or get("content-desc") or get("hint")).replace("&#10;", " / ").replace("&amp;", "&")
            box = [int(n) for n in re.findall(r"-?\d+", get("bounds"))]
            if (label or "EditText" in get("class")) and len(box) == 4:
                found.append((label, box, get("class").split(".")[-1]))
        if found:
            return found
        time.sleep(0.5)
    return []


def find(text):
    items = screen()
    for exact in (True, False):
        for label, box, kind in items:
            if label == text if exact else text.lower() in label.lower():
                return box
    raise SystemExit(f"non vedo «{text}»: {[i[0] for i in items]}")


def tap(text, hold=0):
    a, b, c, d = find(text)
    x, y = str((a + c) // 2), str((b + d) // 2)
    adb("shell", "input", "swipe", x, y, x, y, str(hold)) if hold else adb("shell", "input", "tap", x, y)


def home():
    log = open(os.environ.get("MOTORE", "/Volumes/Esterno/dev-cache/totum-negozi.noindex/video/motore.log")).read()
    return re.search(r"^CASA (.+)$", log, re.M)[1]


def admin(kind, **fields):
    link = socket.socket(socket.AF_UNIX)
    link.settimeout(10)
    link.connect(f"{home()}/Library/Application Support/Totum/admin.sock")
    body = json.dumps({"surface": "admin", "version": {"major": 1, "minor": 0}, "id": f"regia-{time.time_ns()}", "type": kind, **fields}).encode()
    link.sendall(struct.pack(">I", len(body)) + body)
    data = b""
    while len(data) < 4 or len(data) < 4 + struct.unpack(">I", data[:4])[0]:
        piece = link.recv(65536)
        if not piece:
            raise SystemExit(f"il motore ha chiuso senza rispondere a {kind}")
        data += piece
    return json.loads(data[4:])


def confirm():
    for _ in range(60):
        status = admin("pairingStatus")
        if isinstance(status.get("pending"), dict):
            return admin("pairingConfirm", pairingId=status["pairingId"], accepted=True, grants={
                "maxClass": "high", "destinations": ["hub"], "kinds": ["approval", "input"], "actions": ["startSession"]})
        time.sleep(0.5)
    raise SystemExit("nessun telefono in attesa")


def ask():
    with open(f"{home()}/comandi", "a") as out:
        out.write("chiedi\n")


def alerted():
    """Attende che l'avviso della richiesta sia arrivato al telefono."""
    for _ in range(60):
        log = adb("shell", "dumpsys notification --noredact | grep -A60 'pkg=app.homun.totum' | grep -c 'importance=[45]'; true")
        if int(log.split()[0] or 0) > 0:
            return
        time.sleep(0.15)
    raise SystemExit("nessun avviso")


if __name__ == "__main__":
    what, rest = sys.argv[1], " ".join(sys.argv[2:])
    if what == "vedi":
        for label, box, kind in screen():
            print(box, kind, label[:160])
    elif what == "tocca":
        tap(rest)
    elif what == "tieni":
        tap(rest, 1500)
    elif what == "apri":
        reply = admin("openPairing")
        print({key: reply.get(key) for key in ("type", "manual", "shortCode", "expiresAtMs", "code", "detail")})
    elif what == "conferma":
        print(confirm())
    elif what == "scollega":
        for item in admin("listControllers")["controllers"]:
            print(admin("revokeController", controllerId=item["controllerId"]))
    elif what == "chiedi":
        ask()
