# ARCHITECTURE.md — BROKEN CITY

Stato: aggiornato allo STEP 01 (fondamenta tecniche). Il codice è stato scritto ma **non ancora eseguito in Godot** (vedi TESTING.md).

## Vincoli (dal Master Prompt)
- Godot 4.x stabile, GDScript tipizzato, 1 unità = 1 m, single player desktop.
- Scene + componenti + Resources + segnali + macchine a stati. Niente script monolitici.
- Data-driven; singleton solo se giustificati; impostazioni centralizzate.
- Gestione esplicita di ciclo di vita, ID persistenti, collision layer, registrazione eventi.
- Da progettare fin dall'inizio: LOD di simulazione, caricamento a settori, oggetti ripetuti ottimizzati.
- Non duplicare né riscrivere sistemi funzionanti senza motivo documentato.

## Versione del motore
Target dichiarato in `project.godot`: **Godot 4.3** (`config/features`). Funziona con 4.3 e successive; la versione effettivamente installata dall'utente va **confermata** e poi congelata qui: `Versione installata: da registrare`.

## Struttura cartelle
```
project.godot
core/            fondamenta condivise (nessuna logica di gameplay)
  events/          events.gd            -> autoload Events
  game_state/      game_states.gd, game_state.gd -> autoload GameState
  ids/             entity_id.gd, persistent_id.gd, entity_registry.gd -> autoload EntityRegistry
  input/           input_actions.gd, input_bindings.gd -> autoload InputBindings
  physics/         collision_layers.gd
  contracts/       damage_info.gd, damageable.gd, interactable.gd, drivable.gd, crime_event.gd
world/           World.tscn (scena principale), world.gd, test/ (TestArena)
player/ vehicles/ npc/ combat/ police/ missions/ ui/ audio/ save/   (solo README: step futuri)
tools/debug/     overlay diagnostico e camera libera
data/ assets/    Resources di configurazione, asset
tests/           run_foundation_tests.gd
```

## Autoload (4, non aumentare senza motivazione)
| Nome | Script | Responsabilità | Dipende da |
|---|---|---|---|
| Events | core/events/events.gd | bus eventi tipizzato + log circolare (40 righe) | GameStates, DamageInfo, CrimeEvent (solo tipi) |
| EntityRegistry | core/ids/entity_registry.gd | mappa ID -> nodo, anti-duplicati, query per kind | EntityId, Events |
| GameState | core/game_state/game_state.gd | stato corrente, transizioni valide, pausa dell'albero | GameStates, Events, InputActions |
| InputBindings | core/input/input_bindings.gd | registra la Input Map all'avvio | InputActions |

Motivazione: eventi, registro ID e stato di gioco devono essere raggiungibili da ogni sistema e vivere per tutta la sessione. Tutto il resto è componente o scena.

## Flusso di avvio
`World.tscn` (main scene) → `world.gd` `_ready`: `GameState` BOOT → LOADING → (1 frame) → PLAYING. Il nodo `Level` contiene `TestArena`, che genera terreno e ostacoli e registra gli ID. `DebugFreeCamera` (camera corrente) e `DebugOverlay` sono figli di World.

## Stati di gioco (`GameStates`, `GameState`)
Stati: BOOT, LOADING, MAIN_MENU, PLAYING, PAUSED, CUTSCENE, GAME_OVER.

| Da | Verso consentiti |
|---|---|
| BOOT | LOADING, MAIN_MENU |
| LOADING | MAIN_MENU, PLAYING |
| MAIN_MENU | LOADING |
| PLAYING | PAUSED, CUTSCENE, GAME_OVER, LOADING, MAIN_MENU |
| PAUSED | PLAYING, CUTSCENE, MAIN_MENU |
| CUTSCENE | PLAYING, PAUSED |
| GAME_OVER | LOADING, MAIN_MENU |

API: `request_state(target) -> bool`, `toggle_pause() -> bool`, `is_playing()`, `is_paused()`, variabili `current`/`previous`. `SceneTree.paused` è true solo in PAUSED. Il tasto `pause` è gestito da `GameState` stesso (processo sempre attivo).

## Eventi (`Events`)
Si pubblica solo con `Events.publish_*` (registra nel log e poi emette). Non per dati per-frame.
| Segnale | Parametri | Produttore previsto |
|---|---|---|
| game_state_changed | previous, current | GameState |
| entity_registered / entity_unregistered | entity_id (, entity) | EntityRegistry |
| interaction_performed | actor_id, target_id, interaction_id | Interactable |
| damage_applied | DamageInfo, applied_amount | Damageable |
| vehicle_entered / vehicle_exited | vehicle_id, actor_id, seat_index | Drivable |
| crime_committed | CrimeEvent | sistemi di combattimento/furto/guida (futuri) |

## Identificatori persistenti
- Formato (`EntityId.is_valid`): `^[a-z0-9][a-z0-9_.\-]{0,95}$`.
- **Statici** (oggetti del mondo): scelti a mano o da dati, stabili tra sessioni (es. `arena_ground`).
- **Dinamici** (spawn): `EntityId.generate(kind)` → `kind-` + 16 cifre esadecimali.
- Componente `PersistentId` (figlio dell'entità): registra in `_enter_tree`, rimuove in `_exit_tree`; `PersistentId.id_of(node)` per leggere l'ID.
- Ciclo di vita: spawn → registrato; uscita dall'albero → deregistrato. **Aperto** (STEP salvataggi/streaming): distinguere "scaricata da settore" da "distrutta"; l'ID di un'entità scaricata deve restare riservato.

## Collision layer (`CollisionLayers` + `[layer_names]` in project.godot)
| N | Bit | Nome | Uso |
|---|---|---|---|
| 1 | 1<<0 | terrain | terreno, strade |
| 2 | 1<<1 | world_static | edifici, arredo fisso |
| 3 | 1<<2 | world_dynamic | oggetti fisici mobili |
| 4 | 1<<3 | player | giocatore |
| 5 | 1<<4 | npc | NPC |
| 6 | 1<<5 | vehicle | veicoli |
| 7 | 1<<6 | animal | animali |
| 8 | 1<<7 | projectile | proiettili |
| 9 | 1<<8 | interactable | aree/raggi di interazione |
| 10 | 1<<9 | trigger | zone di innesco |
| 11 | 1<<10 | sensor | vista/udito IA |
| 12 | 1<<11 | camera_occluder | ciò che oscura la camera |

Maschere predefinite: `MASK_SOLID_WORLD`, `MASK_PLAYER_MOVEMENT`, `MASK_NPC_MOVEMENT`, `MASK_ANIMAL_MOVEMENT`, `MASK_VEHICLE`, `MASK_PROJECTILE`, `MASK_DYNAMIC_PROP`, `MASK_INTERACTION_QUERY`, `MASK_LINE_OF_SIGHT`, `MASK_CAMERA_OCCLUSION`, `MASK_TRIGGER_DETECTS`. Si imposta con `CollisionLayers.apply(body, layers, mask)`. Regola: i corpi statici hanno maschera 0; chi si muove dichiara cosa "vede".

## Input Map (`InputActions`)
Unica fonte dei nomi e dei binding (tasti fisici, mouse, gamepad). Registrata a runtime da `InputBindings`; il futuro menu controlli rimapperà usando la stessa tabella. Elenco in GAME_DESIGN.md.

## Contratti (`core/contracts/`) — solo interfacce
| Classe | Tipo | Ruolo | Implementazione futura |
|---|---|---|---|
| Interactable | componente Node | `can_interact` → `interact` → segnale + evento | rilevamento e prompt (player/ui); specializzazioni (porte, negozi) |
| DamageInfo | dato (RefCounted) | importo, tipo, sorgente/bersaglio, punto, impulso | creato da combat/vehicles |
| Damageable | componente Node | `apply_damage`, `_resolve_damage`, `_is_alive`, segnali damaged/died | salute e morte (combat) |
| Drivable | componente Node | posti, occupanti, `enter_seat`/`exit_seat`, evento | guida, fisica veicolo (vehicles) |
| CrimeEvent | dato (RefCounted) | tipo, gravità 1–5, autore, vittima, posizione, testimoni | produttori: combat/vehicles; consumatori: police/reputazione |

I contratti non contengono logica di gameplay (niente salute, niente guida, niente polizia).

## Strumenti di debug (`tools/debug/`)
- `DebugOverlay` (F3): FPS, tempi CPU, draw call, nodi/oggetti/memoria, corpi fisici attivi, stato di gioco, entità registrate, camera, versione/renderer/GPU, ultimi eventi. F2: normale/wireframe/unshaded/overdraw.
- `DebugFreeCamera`: camera di ispezione (non è il controller del giocatore).

## Simulazione a LOD, settori, oggetti ripetuti (previsione)
Non implementati nello STEP 01; predisposizioni: `Level` come contenitore dei settori, ID persistenti stabili per scaricare/ricaricare entità, `EntityRegistry` interrogabile per kind. Da progettare negli step dedicati (MultiMesh per oggetti ripetuti, livelli di simulazione NPC/traffico).

## Registro decisioni
| ID | Decisione | Motivazione | Alternative scartate |
|---|---|---|---|
| ADR-001 | Input Map registrata via codice (`InputActions`) invece che in project.godot | fonte unica, rebinding futuro, nessuna serializzazione manuale fragile | sezione `[input]` di project.godot |
| ADR-002 | Test arena generata proceduralmente con ID statici | geometria parametrica, layer applicati da una sola funzione | scena `.tscn` scritta a mano |
| ADR-003 | Eventi con `publish_*` che registrano e poi emettono | log eventi garantito per il debug | emissione diretta dei segnali |
| ADR-004 | 4 autoload soltanto | evitare singleton inutili | un autoload per sistema |
| ADR-005 | Contratti come classi base con template method | niente interfacce native in GDScript; comportamento minimo condiviso | duck typing senza classe |
| ADR-006 | Rampe con bordo basso a livello del terreno | nessun gradino all'imbocco, test pulito del controller | rampe appoggiate sopra il terreno |
