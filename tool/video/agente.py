#!/usr/bin/env python3
"""L'agente finto dei video: quattro lavori inventati, collegati al motore vero.

Un processo per prodotto (primo argomento). Accanto al programma legge
`lingua` (en o it), da cui prende i testi di «Prova senza computer», e
`comandi`, una riga per volta: `chiedi` fa domandare il permesso di pubblicare.
"""
import hashlib, json, os, struct, sys, threading, time

PRODUCT = sys.argv[1]
SURFACE = {"codex": "app-server"}.get(PRODUCT, "cli")
HOME = os.path.dirname(os.path.realpath(sys.argv[0]))
LANG = open(f"{HOME}/lingua").read().strip()
T = json.load(open(f"{HOME}/app_{LANG}.arb"))
CAPS = ["discoverSessions", "readStatus", "receiveApproval", "decideApproval",
        "receiveInput", "reply", "answerQuestion", "instruct", "startTask", "sessionTexts"]
if PRODUCT == "claude-code":  # come nella prima versione per Mac: si risponde e basta
    CAPS = [c for c in CAPS if c not in ("instruct", "startTask")]
ABLE = [c for c in CAPS if c not in ("discoverSessions", "startTask", "sessionTexts")]
COMMAND = "npm run deploy"
NEW = {  # il lavoro affidato durante la ripresa: titolo e risposta
    "en": ("Add the Christmas opening hours", "Done: the Christmas hours are on the home page, in a small banner."),
    "it": ("Aggiungere gli orari di Natale", "Fatto: gli orari di Natale sono nella pagina iniziale, in una piccola striscia."),
}[LANG]
STEPS = [("edit", "reminders_test.dart"), ("execute", "npm test"), ("read", "reminders.dart")]
now = lambda: int(time.time() * 1000)
lock, state_lock, count = threading.Lock(), threading.RLock(), 0


def send(kind, /, **body):
    global count
    with lock:
        count += 1
        document = json.dumps({"surface": "adapter", "version": {"major": 1, "minor": 0},
                               "id": f"video-{count}", "type": kind, **body}).encode()
        sys.stdout.buffer.write(struct.pack(">I", len(document)) + document)
        sys.stdout.buffer.flush()


def receive():
    head = sys.stdin.buffer.read(4)
    if len(head) < 4:
        os._exit(0)
    return json.loads(sys.stdin.buffer.read(struct.unpack(">I", head)[0]))


class Job:
    def __init__(self, id, project, title, state, ago, said):
        self.id, self.project, self.title, self.state = id, project, title, state
        self.project_id = f"proj.{project}"
        self.revision, self.attached, self.request, self.activity = 0, False, None, None
        self.questions, self.at = None, now() - ago * 60000
        self.said = [{"id": f"{id}.{n}", "from": who, "text": text, "atUnixMs": now() - back * 60000}
                     for n, (who, text, back) in enumerate(said)]
        self.replied = self.at if state == "completed" else None

    def declared(self):
        return {"sessionId": self.id, "projectId": self.project_id, "runtimeId": f"rt.{PRODUCT}",
                "mode": "observed", "state": self.state,
                "conversation": {"conversationId": f"conv.{self.id}"},
                "execution": {"executionId": f"exec.{self.id}"}, "declaredCapabilities": ABLE}

    def say(self, who, text):
        self.said.append({"id": f"{self.id}.{len(self.said)}", "from": who, "text": text, "atUnixMs": now()})
        self.at = now()

    def push(self):
        if not self.attached:
            return
        self.revision += 1
        send("sessionEvent", sessionId=self.id, revision=self.revision,
             event={"kind": "updated", "state": self.state})
        self.text()

    def text(self):
        if not self.attached:
            return
        last = next((m["text"] for m in reversed(self.said) if m["from"] == "agent"), None)
        body = {"title": self.title, "activeAtUnixMs": self.at, "hasConversation": True}
        if last: body["lastMessage"] = last
        if self.activity: body["activity"] = self.activity
        if self.replied: body["repliedAtUnixMs"] = self.replied
        if self.questions: body.update(questions=self.questions, questionRequestId=self.request)
        send("sessionText", sessionId=self.id, **body)

    def ask(self, kind, description, **more):
        self.state, self.activity = ("approval" if kind == "approval" else "input"), None
        self.request = f"req.{self.id}.{self.revision + 1}"
        self.push()
        send("requestRaised", sessionId=self.id, sessionRevision=self.revision, requestId=self.request,
             kind=kind, action={"description": description,
                                "digest": hashlib.sha256(description.encode()).hexdigest()}, **more)

    def work(self, seconds, steps, done):
        """Lavora davvero per qualche secondo, poi risponde."""
        def run():
            for kind, target in steps:
                with state_lock:
                    self.state, self.at, self.replied = "working", now(), None
                    self.activity = {"kind": kind, "target": target, "startedAtUnixMs": now()}
                    if kind == "execute": self.activity["program"] = target.split()[0]
                    self.push()
                time.sleep(seconds / len(steps))
            with state_lock:
                self.say("agent", done)
                self.state, self.activity, self.replied = "completed", None, now()
                self.push()
        threading.Thread(target=run, daemon=True).start()


def deploy():
    return Job("deploy", "bakery-website", T["demoDeployTitle"], "working", 1,
               [("person", T["demoDeployAsk"], 6), ("agent", T["demoDeploySaid"], 1)])


JOBS = {}
def cast():
    if PRODUCT == "claude-code":
        tests = Job("tests", "garden-notes", T["demoTestsTitle"], "working", 0,
                    [("person", T["demoTestsAsk"], 4), ("agent", T["demoTestsSaid"], 3)])
        jobs = [deploy(), tests]
    else:
        photos = Job("photos", "bakery-website", T["demoPhotosTitle"], "completed", 12,
                     [("person", T["demoPhotosAsk"], 25), ("agent", T["demoPhotosDone"], 12)])
        jobs = [photos]
        if not os.path.exists(f"{HOME}/senza-domanda"):
            search = Job("search", "recipe-app", T["demoSearchTitle"], "input", 3,
                         [("person", T["demoSearchAsk"], 9)])
            search.questions = [{"text": T["demoSearchQuestion"], "multiSelect": False, "freeAnswer": True,
                                 "options": [{"label": T["demoSearchYes"]}, {"label": T["demoSearchNo"]}]}]
            jobs.append(search)
    JOBS.update({job.id: job for job in jobs})


def started(m):
    """Nasce il lavoro affidato dal telefono, nel progetto scelto da lì."""
    project = os.path.basename(m["cwd"])
    job = Job(f"nuovo{len(JOBS)}", project, NEW[0], "working", 0, [("person", m["prompt"], 0)])
    job.project_id = m["projectId"]
    JOBS[job.id] = job
    send("operationAccepted", operationId=m["operationId"])
    send("sessionStartResult", operationId=m["operationId"], outcome={"outcome": "started"},
         session={**job.declared(), "mode": "managed"})
    job.work(9, [("read", "index.html"), ("edit", "index.html")], NEW[1])


def live():
    """Chi lavora passa a fare altro, e si ascoltano i comandi della ripresa."""
    turn, seen = 0, 0
    while True:
        time.sleep(0.25)
        turn += 1
        with state_lock:
            if turn % 28 == 1 and "tests" in JOBS:
                kind, target = STEPS[(turn // 28) % 3]
                job = JOBS["tests"]
                job.at = now()
                job.activity = {"kind": kind, "target": target, "startedAtUnixMs": now()}
                job.text()
            if turn == 1 and "deploy" in JOBS:
                JOBS["deploy"].activity = {"kind": "edit", "target": "contact.html", "startedAtUnixMs": now()}
                JOBS["deploy"].text()
            try:
                lines = open(f"{HOME}/comandi").read().split()
            except FileNotFoundError:
                lines = []
            for line in lines[seen:]:
                if line == "chiedi" and "deploy" in JOBS:
                    JOBS["deploy"].ask("approval", COMMAND, explanation=T["demoDeployWhy"], reportedRisk="medium")
            seen = len(lines)


def operate(job, op):
    kind, request = op["kind"], op.get("requestId")
    if request:
        send("requestResolved", sessionId=job.id, requestId=request, resolution="applied")
        job.request = job.questions = None
    if job.id == "deploy" and kind.startswith("approve"):
        job.work(4, [("execute", COMMAND)], T["demoDeployDone"])
    elif job.id == "deploy" and kind == "reject":
        job.work(2, [("read", "contact.html")], T["demoDeployRefused"])
    elif job.id == "search":
        text = op.get("text") or next(iter(a for x in op.get("answers", []) for a in ([x.get("text")] + x.get("labels", x.get("selected", []))) if isinstance(a, str)), None)
        if text: job.say("person", text)
        job.work(6, [("edit", "search.dart"), ("execute", "flutter test")], T["demoSearchDone"])
    else:
        if op.get("text"): job.say("person", op["text"])
        job.work(4, [("read", "README.md")], T["demoReply"])


def main():
    cast()
    send("adapterHello", adapterInstanceId=f"video.{PRODUCT}", productId=PRODUCT, technicalSurfaceId=SURFACE,
         adapterVersion="0.1.0", supportedProtocol={"min": {"major": 1, "minor": 0}, "max": {"major": 1, "minor": 0}},
         declaredCapabilities=CAPS)
    threading.Thread(target=live, daemon=True).start()
    while True:
        m = receive()
        kind = m["type"]
        with state_lock:
            if kind == "error":
                raise RuntimeError(m)
            if kind == "ping":
                send("pong", nonce=m["nonce"])
            elif kind == "shutdown":
                os._exit(0)
            elif kind == "discover":
                names = sorted({(job.project_id, job.project) for job in JOBS.values()})
                send("discoveryResult", discoveryId=m["discoveryId"],
                     runtimes=[{"runtimeId": f"rt.{PRODUCT}", "productId": PRODUCT, "technicalSurfaceId": SURFACE,
                                "runtimeVersion": "0.1.0", "state": "available", "declaredCapabilities": [c for c in CAPS if c != "sessionTexts"]}],
                     projects=[{"projectId": id, "label": name} for id, name in names],
                     sessions=[job.declared() for job in JOBS.values()])
            elif kind == "attach":
                job = JOBS[m["sessionId"]]
                job.attached = True
                if job.questions and not job.request:
                    job.ask("input", job.questions[0]["text"], reportedRisk="low")
                    job.text()
                else:
                    job.push()
            elif kind == "sessionStart":
                started(m)
            elif kind == "conversationQuery":
                job = JOBS.get(m["sessionId"])
                page = {"page": {"messages": job.said}} if job else {}
                send("conversationAnswer", readId=m["readId"], sessionId=m["sessionId"], **page)
            elif kind == "operation":
                with open(f"{HOME}/agente.log", "a") as log:
                    log.write(json.dumps({"job": m["sessionId"], **m["operation"]}) + "\n")
                send("operationAccepted", operationId=m["operationId"])
                send("operationResult", operationId=m["operationId"], outcome={"outcome": "succeeded"})
                operate(JOBS[m["sessionId"]], m["operation"])


try:
    main()
except BaseException as error:
    with open(f"{HOME}/agente.err", "a") as log:
        log.write(f"{PRODUCT}: {error!r}\n")
    raise
