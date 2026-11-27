# ARCHITECTURE.md — BROKEN CITY

Stato: **principi vincolanti** dal Master Prompt + **proposte** (marcate) da confermare nello STEP 01. Nessun codice esiste ancora.

## Vincoli
- Godot 4.x stabile, versione fissata alla prima inizializzazione e registrata qui. Versione: _da registrare_.
- GDScript tipizzato; 1 unità = 1 m.
- Scene + componenti + Resources + segnali + macchine a stati.
- Nessuno script monolitico; responsabilità e dipendenze documentate per ogni sistema.
- Data-driven; singleton solo se giustificati; impostazioni centralizzate.
- Gestire esplicitamente: ciclo di vita entità, ID persistenti, collision layer, registro eventi.
- Progettare da subito: LOD di simulazione, caricamento a settori, istanziazione ottimizzata di oggetti ripetuti.
- Non duplicare né riscrivere sistemi funzionanti senza motivazione documentata.

## Struttura cartelle (PROPOSTA)
```
res://
  core/        # servizi base, event bus, ID persistenti, settings
  world/       # settori, streaming, ciclo giorno/notte, meteo
  entities/    # player, npc, animali, veicoli (scene + componenti)
  components/  # componenti riutilizzabili (health, interactable, ...)
  systems/     # traffico, polizia, criminalità, economia, missioni
  ui/          # HUD, minimappa, menu
  data/        # Resources di configurazione
  assets/      # modelli, materiali, audio originali
  tests/
```

## Collision layer (PROPOSTA, da fissare nello STEP 01)
Mondo statico, terreno, player, NPC, veicoli, proiettili, trigger/interazione, navigazione. Assegnazione definitiva e nomi nelle Project Settings, documentati qui.

## Registro sistemi
| Sistema | Responsabilità | Dipende da | Interfaccia | Stato |
|---|---|---|---|---|
| — | — | — | — | nessun sistema implementato |

## Registro eventi/segnali
_Vuoto._

## Registro decisioni (ADR)
_Vuoto._ Formato: data — decisione — motivazione — alternative scartate.
