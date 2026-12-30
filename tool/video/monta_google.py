#!/usr/bin/env python3
"""monta_google.py <cartella>: la ripresa intera, a velocità vera, con i titoli."""
import json, os, sys
from monta import build

folder = sys.argv[1]
at = dict(json.load(open(f"{folder}/google.json")))
steps = [
    ("apre", ["1. Pair the phone", "with a computer"], "The user starts pairing from inside the app."),
    ("codice", ["1. Pair the phone", "with a computer"], "The computer shows an address and a six-digit code. The user types them."),
    ("verifica", ["1. Pair the phone", "with a computer"], "Both screens show the same code. The user confirms on the computer."),
    ("confermato", ["2. The phone", "is connected"], "The connected device service starts. The app lists the agents working on that computer."),
    ("sfondo", ["3. The app goes", "to the background"], "The service keeps the connection open. The persistent notification says so."),
    ("chiede", ["4. An agent needs", "a decision"], "The request arrives from the computer over the open connection, and the user is alerted."),
    ("richiesta", ["5. The user", "answers"], "The answer goes back to the computer, and the agent resumes. Android hides the fingerprint prompt from recordings, so the screen turns black for a moment."),
    ("fatto", ["6. The agent", "has finished"], "Its result arrives on the phone."),
    ("ancora", ["7. The computer", "is disconnected"], "The user unpairs the phone. The service stops and the notification goes away."),
]
ends = [at[name] for name, *_ in steps[1:]] + [at["fine"]]
build([{"clip": f"{folder}/google.mp4", "da": at[name], "a": end, "titolo": title, "nota": note}
       for (name, title, note), end in zip(steps, ends)], f"{folder}/totum-servizio-google.mp4")
