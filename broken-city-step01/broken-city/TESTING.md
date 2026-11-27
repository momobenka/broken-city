# TESTING.md — BROKEN CITY

## Regole
- Prima di chiudere uno step: sintassi/caricamento, avvio del progetto (se possibile), test funzionali, regressioni.
- Distinguere sempre **eseguito** da **non eseguito**; mai dichiarare verificato ciò che non è stato provato.

## Come eseguire i test (da fare in locale)
Dalla cartella del progetto, con Godot 4.x nel PATH:
```
godot --headless --path . --import
godot --headless --path . -s res://tests/run_foundation_tests.gd
```
Esito atteso: righe `[TEST] PASS ...` e infine `[TEST] RISULTATO: N superati, 0 falliti` (codice di uscita 0).
Sono attesi un WARNING (transizione BOOT -> PAUSED non consentita) e un ERROR a log (id non valido rifiutato): fanno parte dei test.

Avvio smoke: `godot --path .` (o F5 nell'editor) e verificare le voci T-01…T-10 qui sotto.

## Test automatici scritti (tests/run_foundation_tests.gd) — NON ESEGUITI
Input Map registrata · layer distinti e allineati a project.godot · validità ID · registrazione/duplicati/rimozione · stati e pausa · log eventi · Interactable · Damageable (+evento) · Drivable · CrimeEvent · caricamento di World.tscn (stato PLAYING, terreno e oggetti registrati, camera attiva).

## Checklist manuale — NON ESEGUITA
| ID | Verifica | Esito |
|---|---|---|
| T-01 | Il progetto si apre in Godot senza errori nel pannello Output | non eseguito |
| T-02 | F5 avvia World.tscn e mostra la scena 3D (terreno a griglia, edifici, cielo) | non eseguito |
| T-03 | Nessun errore/warning di parsing GDScript all'avvio | non eseguito |
| T-04 | Le ombre dinamiche del sole sono visibili | non eseguito |
| T-05 | WASD, Spazio/C, Shift e tasto destro+mouse muovono la camera libera | non eseguito |
| T-06 | F3 mostra/nasconde l'overlay; FPS, stato PLAYING, entità registrate (> 20), eventi recenti | non eseguito |
| T-07 | F2 cicla normale/wireframe/unshaded/overdraw | non eseguito |
| T-08 | Esc mette in pausa (stato PAUSED, camera ferma) e riprende | non eseguito |
| T-09 | Le casse/barili fisici restano fermi all'avvio | non eseguito |
| T-10 | Le rampe iniziano a livello del terreno (nessun gradino all'imbocco) | non eseguito |

## Controlli statici — ESEGUITI (2026-11-27)
Script Python locale sul codice consegnato:
- 19 file `.gd`, 14 riferimenti `res://`: tutti esistenti.
- Indentazione solo a tab; ogni `func` ha tipo di ritorno; nessun `:=` su `.get(`; nessuna `var`/`for` senza tipo; parentesi bilanciate; `class_name` unici; autoload esistenti e senza conflitti di nome.
- Esito: nessun problema rilevato. **Limite**: non è un parser GDScript; non garantisce l'assenza di errori di parsing o di runtime.

## Registro esecuzioni
| Data | Step | Test | Esito | Eseguito? |
|---|---|---|---|---|
| 2026-11-27 | 01 | Controlli statici | superati | sì |
| 2026-11-27 | 01 | Avvio in Godot | — | NO (Godot assente nell'ambiente di Claude) |
| 2026-11-27 | 01 | tests/run_foundation_tests.gd | — | NO |
| 2026-11-27 | 01 | Checklist manuale T-01…T-10 | — | NO |

## Regressioni note
Nessuna rilevata (nessun sistema precedente da cui regredire).
