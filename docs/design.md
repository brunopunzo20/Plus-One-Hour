# Plus One Hour — Documento di design

## 1. Intento
Persone con poco tempo che vogliono sentire di averne di più, senza promesse false. L'app cambia la scala con cui si misura il tempo: un giorno ha 25 ore fittizie che scorrono in 24 reali. Un'ora fittizia dura 57,6 minuti reali. Il guadagno è di pianificazione, non di tempo reale.

## 2. Obiettivi
- Un orologio a 25 ore come protagonista assoluto dell'app.
- Pianificare con le ore fittizie (task, calendario, timer).
- Personalizzare l'aspetto dell'orologio.
- Essere semplice, veloce e funzionare offline.

## 3. Non-obiettivi (v1)
- Account, cloud sync, social.
- Integrazione con Google Calendar o altri calendari (possibile in v2).
- Monetizzazione.

## 4. Anti-obiettivi
- Dichiarare che l'app "fa guadagnare tempo reale".
- Mostrare l'ora fittizia senza indicare quella reale: nelle attività che coinvolgono altre persone serve sempre l'ora reale di riferimento.

## 5. Conversione del tempo
- `fittizio = reale × 25 / 24`
- Un giorno fittizio = 25 ore (slot 0–24). Lo slot 24 è l'"ora +1".
- Tutti gli eventi sono salvati in **istanti reali** (UTC). Vengono mostrati convertiti in ora fittizia.
- Una durata fittizia di 60 minuti diventa 57:36 reali. Gli allarmi e le notifiche usano sempre il tempo reale.

## 6. Home — l'orologio è il protagonista
Solo l'orologio a 25 ore, a schermo intero.
- **Quadrante:** 25 tacche (una per ora fittizia), numeri ogni 6 ore. La tacca 24 è evidenziata in oro: è l'"ora +1".
- **Anello di luce:** mostra quanto del giorno fittizio è trascorso.
- **Lancette:** ora (lunga, lenta), minuti, secondi (sottile, dorata e luminosa).
- **Lettura digitale:** `HH:MM:SS` fittizio, sotto l'ora reale in piccolo.
- **Badge "ULTIMA ORA"** quando sei nello slot 24.
- **Stile:** sfondo notturno con stelle leggere, colori caldi (oro e braci) sull'ora +1. Tutto a 60 fps.
- Navigazione: un dock minimale (lista, home, calendario, timer) che si nasconde con un tocco. Il dock è l'unico elemento sopra l'orologio.

## 7. Sezioni
| Sezione | Contenuto |
|---|---|
| **To-do** | Attività con priorità, scadenza in ore fittizie, completamento con animazione. |
| **Calendario** | Vista giorno/settimana, eventi con colore, ricorrenza e promemoria. Orari in ore fittizie. |
| **Timer / Pianificatore** | Scegli un'attività con durata fittizia (es. 60 min) → l'app mostra 57:36 reali e avvia il timer al ritmo 24/25. Notifica a fine. |
| **Stili orologio** | Varie grafiche selezionabili (quadrante notturno, minimal, cartaceo, neon, ecc.). Scelta salvata in locale. |

## 8. Tecnologia (scelta mia)
- **Flutter (Dart)**: un solo codice per iOS e Android, rendering del quadrante con `CustomPainter` e animazioni fluide a 60 fps. È la scelta più adatta a un orologio grafico personalizzato.
- **Stato:** Riverpod.
- **Archiviazione locale:** Drift (SQLite). Nessun backend in v1.
- **Notifiche:** `flutter_local_notifications`, in tempo reale.
- **Test:** unit test per la conversione del tempo (il punto più delicato) e widget test per il quadrante.

Il motivo del "no backend" è che l'app funziona offline e non ha account: meno da mantenere per una prima versione.

## 9. Modello dati (sintesi)
- `Task(id, title, priority, dueRealUtc, done)`
- `Event(id, title, startRealUtc, endRealUtc, colorHex, recurrenceRule?)`
- `TimerSession(id, title, fictionalMinutes, startRealUtc, realDurationSec)`
- `ClockSkin(id, name, params)`
- `Settings(selectedSkinId, notificationsOn)`

## 10. Milestone
1. **M1 — Orologio 25 ore:** home, quadrante, lancette, conversione tempo, stili base. Unit test sulla conversione.
2. **M2 — To-do list.**
3. **M3 — Calendario** con eventi e ricorrenze, in ore fittizie.
4. **M4 — Timer/Pianificatore** con durata reale calcolata e notifica.
5. **M5 — Stili aggiuntivi, rifinitura, pubblicazione** sugli store.

## 11. Mie scelte (da verificare)
- Il quadrante ha tacche e numeri, non solo lancette: serve a leggere la scala a 25 ore a colpo d'occhio.
- La tacca "+1" è sempre visibile, ma il badge compare solo nello slot 24.
- Il timer mostra sempre entrambe le durate (fittizia e reale), così la differenza resta chiara.
- Il progetto parte senza account né backend.

## 12. Cosa resta da decidere (dopo la v1)
- Nome e icona dello store.
- Lingua: italiano per primo, poi inglese.
- Modello di monetizzazione.
