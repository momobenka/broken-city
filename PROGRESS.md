# PROGRESS.md — BROKEN CITY

## Stato generale
- Fase: STEP 01 implementato (codice scritto), **non ancora verificato in Godot**.
- Step corrente: 01 chiuso lato sviluppo; in attesa di verifica dell'utente.
- Progetto Godot: `project.godot` presente (target 4.3), scena principale `res://world/World.tscn`.

## Avanzamento step
| Step | Descrizione | Implementato | Verificato |
|---|---|---|---|
| 00 | Documentazione iniziale | sì | n/a |
| 01 | Fondamenta tecniche | sì | solo controlli statici; avvio in Godot e test headless NON eseguiti |
| 02–16 | da definire | no | — |

## Criteri di completamento STEP 01
| Criterio | Stato |
|---|---|
| Progetto Godot configurato e avviabile | scritto; avvio non verificato |
| Struttura cartelle (player, world, vehicles, npc, combat, police, missions, ui, audio, save) | fatto |
| Scena principale World | fatta; non verificata |
| Scena di test (terreno, luci, ostacoli) | fatta; non verificata |
| Input Map centralizzata | fatta; non verificata |
| Gestione stati di gioco | fatta; test scritto, non eseguito |
| Sistema di eventi | fatto; test scritto, non eseguito |
| ID persistenti | fatti; test scritto, non eseguito |
| Collision layer documentate | fatto (codice, project.godot, ARCHITECTURE.md) |
| Contratti interazione/danno/veicoli/crimine | definiti; test scritto, non eseguito |
| Debug FPS e diagnostica | fatto; non verificato |
| Git: .gitignore (+ .gitattributes, .editorconfig) | fatto (l'init del repo e il push spettano all'utente) |
| Documentazione e test registrati | fatto |
