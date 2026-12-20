# Plus One Hour — app (M1 prototipo)

Orologio a 25 ore che scorre in 24 ore reali. Solo la home con il quadrante, due stili, conversione del tempo testata.

## Avvio
```bash
flutter pub get
flutter run          # su emulatore o dispositivo
flutter test         # test unitari e widget
```

## Struttura
- `lib/core/fictional_time.dart` — conversione reale ↔ fittizio (aritmetica intera su microsecondi)
- `lib/clock/clock_skins.dart` — quattro stili: `night` (Notturno), `paper` (Carta), `neon` (Neon), `minimal` (Minimal)
- `lib/settings/` — scelta dello stile con anteprime (`skins_screen.dart`) e salvataggio (`skin_store.dart`)
- `lib/ui/skin_scope.dart` — lo stile corrente è disponibile a tutte le schermate e le ridisegna al cambio
- `lib/clock/clock_painter.dart` — disegno del quadrante a 25 tacche
- `lib/screens/home_screen.dart` — home; un tocco sul quadrante cambia stile; dock in basso porta a to-do, calendario, pianificatore e stili; un tocco sul quadrante cambia stile
- `lib/todo/` — modello, archiviazione (SharedPreferences, JSON) e schermata della to-do list (M2)
- `lib/calendar/` — eventi, ricorrenze (nessuna, giornaliera, settimanale), archiviazione, vista giornaliera a 25 ore con striscia settimanale e linea dell'ora attuale, editor (M3)
- `lib/ui/number_stepper.dart` — selettore ore/minuti condiviso
- `lib/timer/` — pianificatore (M4): attività con durata fittizia, un timer alla volta, pausa/ripresa, completamento, promemoria di fine tramite notifica locale (`local_reminder_service.dart`)
- `test/fictional_time_test.dart` — test sulla conversione
- `test/home_screen_test.dart` — widget test + golden dei due stili (`test/goldens/`)
- `test/todo_store_test.dart`, `test/todo_screen_test.dart` — to-do (M2)

## Stato
- `flutter test`: 70 test passati (M1–M5).
- `flutter analyze`: nessun errore. Restano 13 avvisi `deprecated_member_use` su `package:flutter/material.dart`, dal SDK 3.50.3 usato per la verifica.
- Android e iOS: cartelle generate con `flutter create`, non compilate né eseguite su dispositivo. Serve un emulatore per la verifica sul dispositivo.
- Golden: generati con font di test (Ahem), quindi i numerali appaiono come riquadri. Sul dispositivo usano il font di sistema.

## Fuori da M1
Pubblicazione sugli store: non ancora. Servono account sviluppatore, firma, icona e nome definitivo.

## Notifiche (da verificare su dispositivo)
- Android: il permesso `POST_NOTIFICATIONS` è in `AndroidManifest.xml`; la desugaring è in `build.gradle.kts`. Non compilato qui: serve l'Android SDK.
- iOS: il permesso viene chiesto all'avvio. Non compilato qui: serve Xcode.
- Le notifiche usano `inexactAllowWhileIdle`: possono arrivare con qualche minuto di ritardo, non esattamente all'istante.

## Scostamenti dal design
- Il dock resta sempre visibile: nel design doveva nascondersi con un tocco. Il tocco sul quadrante è già usato per cambiare stile.
- M2 e M3 usano SharedPreferences (JSON) invece di Drift. Il calendario filtra in memoria: con poche centinaia di eventi basta; Drift resta l'opzione se cresce.
- Gli eventi sono ancorati all'ora reale della prima occorrenza (come da design), ma inseriti e mostrati in ore fittizie. Modificare una ricorrenza cambia tutta la serie.
- Non c'è una data di fine per le ricorrenze, né la modifica di una singola occorrenza: rimandate.
