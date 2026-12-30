#!/usr/bin/env python3
"""Un agente finto per tool/e2e/polso.sh: parla con il motore come un adapter.

Cinque lavori, uno per ogni risposta che si può dare dal polso, e i testi delle
schede riscritti di continuo. Ciò che gli arriva finisce in TOTUM_AGENTE_LOG.
"""
import json, os, struct, sys, threading, time

DIGEST = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
CAPS = ["discoverSessions", "readStatus", "receiveApproval", "decideApproval",
        "receiveInput", "reply", "answerQuestion", "instruct", "sessionTexts"]
JOBS = {  # sessione: (stato, azioni, richiesta, tipo)
    "si": ("approval", ["receiveApproval", "decideApproval"], "req.si", "approval"),
    "no": ("approval", ["receiveApproval", "decideApproval"], "req.no", "approval"),
    "scegli": ("input", ["receiveInput", "reply", "answerQuestion"], "req.scegli", "input"),
    "rispondi": ("input", ["receiveInput", "reply"], "req.rispondi", "input"),
    "istruisci": ("completed", ["instruct"], None, None),
}
QUESTION = [{"text": "Quale libreria uso?", "multiSelect": False, "freeAnswer": True,
             "options": [{"label": "date-fns"}, {"label": "Luxon"}]}]
HOME = os.path.dirname(os.path.realpath(sys.argv[0]))
LOG = f"{HOME}/agente.log"
PROJECT = f"{HOME}/negozio"  # leggere qui dentro è l'unico rischio basso (AD-077)
lock, attached, closed, count = threading.Lock(), set(), set(), 0


def send(kind, /, **body):
    global count
    with lock:
        count += 1
        document = json.dumps({"surface": "adapter", "version": {"major": 1, "minor": 0},
                               "id": f"agente-{count}", "type": kind, **body}).encode()
        sys.stdout.buffer.write(struct.pack(">I", len(document)) + document)
        sys.stdout.buffer.flush()


def receive():
    head = sys.stdin.buffer.read(4)
    if len(head) < 4:
        sys.exit(0)
    return json.loads(sys.stdin.buffer.read(struct.unpack(">I", head)[0]))


def text(job, turn):
    asks = job == "scegli" and job not in closed
    send("sessionText", sessionId=job, title=f"Lavoro {job}",
         lastMessage=f"Riscritto {turn}", activeAtUnixMs=int(time.time() * 1000),
         **({"questions": QUESTION, "questionRequestId": "req.scegli"} if asks else {}))


def rewrite():
    turn = 0
    while True:
        time.sleep(0.3)
        turn += 1
        for job in list(attached):
            text(job, turn)
        # Per silenzio_e2e_test.dart: un lavoro finito chiede qualcosa.
        if attached and os.path.exists(f"{HOME}/chiedi"):
            os.remove(f"{HOME}/chiedi")
            send("sessionEvent", sessionId="istruisci", revision=2, event={"kind": "updated", "state": "input"})


def main():
    hello = {"adapterInstanceId": "agente.uno", "productId": "claude-code",
             "technicalSurfaceId": "cli", "adapterVersion": "0.1.0",
             "supportedProtocol": {"min": {"major": 1, "minor": 0}, "max": {"major": 1, "minor": 0}},
             "declaredCapabilities": CAPS}
    send("adapterHello", **hello)
    threading.Thread(target=rewrite, daemon=True).start()
    while True:
        m = receive()
        kind = m["type"]
        if kind == "error":
            raise RuntimeError(m)
        if kind == "ping":
            send("pong", nonce=m["nonce"])
        elif kind == "shutdown":
            return
        elif kind == "discover":
            send("discoveryResult", discoveryId=m["discoveryId"],
                 runtimes=[{"runtimeId": "rt.uno", "productId": "claude-code",
                            "technicalSurfaceId": "cli", "runtimeVersion": "0.1.0",
                            "state": "available", "declaredCapabilities": CAPS[:-1]}],
                 projects=[{"projectId": "proj.uno", "label": "negozio"}],
                 sessions=[{"sessionId": job, "projectId": "proj.uno", "runtimeId": "rt.uno",
                            "mode": "observed", "state": "working" if kind_ == "approval" else state,
                            "conversation": {"conversationId": f"conv.{job}"},
                            "execution": {"executionId": f"exec.{job}"},
                            "declaredCapabilities": ["readStatus", *acts]}
                           for job, (state, acts, _, kind_) in JOBS.items()])
        elif kind == "attach":
            job = m["sessionId"]
            state, _, request, what = JOBS[job]
            send("sessionEvent", sessionId=job, revision=1, event={"kind": "updated", "state": state})
            if request:
                send("requestRaised", sessionId=job, sessionRevision=1, requestId=request, kind=what,
                     action={"description": f"Read {PROJECT}/note.txt", "digest": DIGEST},
                     **({"readAccess": {"tool": "Read", "root": PROJECT, "path": f"{PROJECT}/note.txt"}} if what == "approval" else {}))
            text(job, 0)
            attached.add(job)
        elif kind == "operation":
            with open(LOG, "a") as log:
                log.write(json.dumps({"job": m["sessionId"], **m["operation"]}) + "\n")
            send("operationAccepted", operationId=m["operationId"])
            closed.add(m["sessionId"])
            if m["operation"].get("requestId"):
                send("requestResolved", sessionId=m["sessionId"],
                     requestId=m["operation"]["requestId"], resolution="applied")
            send("operationResult", operationId=m["operationId"], outcome={"outcome": "succeeded"})


try:
    main()
except BaseException as error:
    with open(LOG + ".err", "a") as log:
        log.write(f"{error!r}\n")
    raise
