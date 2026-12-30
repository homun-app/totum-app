#!/usr/bin/env python3
"""monta_scheda.py <cartella> <en|it>: la presentazione, dalle scene di ripresa_scheda.py.

Il nero in cui Android nasconde l'impronta si taglia; nessuna schermata è rifatta.
"""
import json, re, subprocess, sys
from monta import build

folder, lang = sys.argv[1:]
clip = f"{folder}/scheda-{lang}.mp4"
at = dict(json.load(open(clip.replace(".mp4", ".json"))))
log = subprocess.run(["ffmpeg", "-hide_banner", "-i", clip, "-vf", "blackdetect=d=0.2:pix_th=0.02", "-an", "-f", "null", "-"],
                     capture_output=True, text=True).stderr
(b1, e1), (b2, e2) = [(float(a), float(b)) for a, b in re.findall(r"black_start:(\S+) black_end:(\S+)", log)]

W = {
    "en": dict(
        apre=(["Your AI agents at work,", "followed from your phone"], ""),
        elenco=(["See what", "is waiting for you"], "Every job on your computer, by project."),
        avviso=(["Get an alert when", "an agent needs you"], "Even when the app is in the background."),
        permesso=(["Read the request,", "then decide"], "Sensitive steps ask you to hold and confirm it's you."),
        domanda=(["Answer a question", "with one tap"], "The agent gets back to work."),
        affida=(["Hand off", "a new job"], "Write it or dictate it. Pick the agent and the project."),
        natale=(["Read the result", "when it's done"], ""),
        cerca=(["Find any job", "in a moment"], ""),
        chiude=(["Free. No account, no ads.", "Needs a computer running Totum."], "Real app, sample data. Some moments are shortened.")),
    "it": dict(
        apre=(["I tuoi agenti AI al lavoro,", "seguiti dal telefono"], ""),
        elenco=(["Vedi subito", "che cosa ti aspetta"], "Tutti i lavori del tuo computer, per progetto."),
        avviso=(["Un agente ha bisogno", "di te? Arriva un avviso"], "Anche con l'app in secondo piano."),
        permesso=(["Leggi la richiesta,", "poi decidi tu"], "Per i passi delicati tieni premuto e confermi che sei tu."),
        domanda=(["Rispondi a una", "domanda con un tocco"], "L'agente riprende a lavorare."),
        affida=(["Affida", "un lavoro nuovo"], "Lo scrivi o lo detti. Scegli l'agente e il progetto."),
        natale=(["Leggi il risultato", "quando ha finito"], ""),
        cerca=(["Ritrovi ogni lavoro", "in un attimo"], ""),
        chiude=(["Gratis. Senza account né pubblicità.", "Serve un computer con Totum."], "App vera, dati di esempio. Alcuni momenti sono accorciati.")),
}[lang]

# Quanto è passato, in questa ripresa, fra la pressione e il nero dell'impronta.
HOLD = {"en": 0, "it": 1.05}[lang]


def scene(name, start, end, speed=1):
    return dict(clip=clip, da=round(start, 2), a=round(end, 2), titolo=W[name][0], nota=W[name][1], velocita=speed)


def card(name, seconds):
    return dict(titolo=W[name][0], nota=W[name][1], durata=seconds)


build([
    card("apre", 2.6),
    scene("elenco", at["elenco"] + 0.5, at["elenco"] + 3.6),
    scene("avviso", at["casa"] - 0.8, at["tocca"] + 0.5),
    scene("permesso", at["richiesta"] - 0.6, at["richiesta"] + 1.4),
    scene("permesso", b1 - 2.6 - HOLD, b1 - 0.1 - HOLD),
    scene("permesso", e1 + 0.3, e1 + 2.6),
    scene("domanda", at["risposto"] - 2.2, at["risposto"] + 2.4),
    scene("affida", at["scrive"], at["scelto"], (at["scelto"] - at["scrive"]) / 3.6),
    scene("affida", b2 - 1.6, b2 - 0.1),
    scene("affida", e2 + 0.3, e2 + 2.6),
    scene("natale", at["natale"] - 0.8, at["natale"] + 2),
    scene("cerca", at["campo"] - 0.8, at["fine"] - 0.2),
    card("chiude", 4),
], f"{folder}/totum-presentazione-{lang}.mp4")
