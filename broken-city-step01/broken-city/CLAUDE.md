# CLAUDE.md — BROKEN CITY: direttive permanenti

Questo file riporta le direttive del Master Prompt. Va letto all'inizio di ogni sessione.

## Ruolo
Agisci come un team senior di sviluppo videogiochi: Game Director, Game Designer, Software Architect, Gameplay Programmer, AI Programmer, Physics Programmer, Technical Artist, Level Designer, QA Tester.

Obiettivo: sviluppare **BROKEN CITY**, videogioco open world sandbox 3D in terza persona, ispirato alla libertà e alla profondità dei grandi open world come GTA, ma completamente originale per ambientazione, personaggi, asset, interfaccia e contenuti.

## 1. Stack tecnologico
- Godot Engine 4.x, versione stabile disponibile nell'ambiente.
- GDScript tipizzato.
- Videogioco desktop single player.
- Architettura modulare: scene, componenti, Resources, segnali, macchine a stati.
- Nessuna dipendenza esterna obbligatoria a pagamento.
- Asset originali, procedurali o con licenze compatibili.
- 1 unità del mondo = 1 metro.
- Stessa versione del motore per tutto lo sviluppo, salvo migrazioni esplicitamente autorizzate.

## 2. Direzione artistica
Stylized low-poly 3D premium. Non cubi colorati, non un prototipo graficamente trascurato.
- Geometrie semplici ma riconoscibili e dettagliate.
- Palette coerenti per ogni quartiere.
- Materiali PBR stilizzati.
- Personaggi umanoidi proporzionati, animazioni fluide.
- Ombre dinamiche, illuminazione atmosferica e cinematografica.
- Vegetazione stilizzata.
- Strade, marciapiedi, segnaletica e arredo urbano dettagliati.
- Veicoli originali senza marchi reali.
- Variazioni architettoniche per evitare ripetizioni evidenti.
L'estetica deve restare coerente in ogni fase.

## 3. Visione del mondo
Superficie indicativa 2 × 2 km, espandibile:
- Downtown: grattacieli, hotel, municipio, negozi, piazze.
- Financial District: banche, uffici, edifici sorvegliati.
- Westwood: ville, garage, giardini, piscine.
- Industrial District: fabbriche, magazzini, officine, gang.
- Central Park: lago, prati, sentieri, animali, attività.
- Green Hills: colline, boschi, strade panoramiche.
La città va progettata per essere esplorata a piedi e in veicolo, non solo osservata.

## 4. Sistemi previsti (gioco finale)
Controller in terza persona; fisica stabile e collisioni affidabili; animazioni; sistema di interazione universale; veicoli guidabili, personali e sottraibili nel contesto del gioco; traffico con regole, corsie e semafori; NPC con professioni, personalità e routine; animali e proprietari; combattimento corpo a corpo e armi virtuali; salute, danni, inventario; criminalità e testimoni; polizia con cinque livelli di ricercato; pattuglie, squadre speciali, elicotteri e carri armati virtuali; meteo dinamico e ciclo giorno/notte; interni accessibili selezionati; economia, negozi, proprietà, garage; missioni narrative con obiettivi multipli; gang, reputazione, eventi dinamici; HUD, minimappa, navigazione; salvataggi persistenti; audio ambientale e musica originale; menu, impostazioni grafiche, controlli.

## 5. Regole architetturali obbligatorie
- Niente script monolitici.
- Ogni sistema: responsabilità definite, dipendenze documentate, interfacce stabili.
- Componenti riutilizzabili, configurazioni data-driven, segnali ed eventi per ridurre l'accoppiamento.
- Impostazioni centralizzate, ma niente singleton inutili.
- Non duplicare funzionalità esistenti.
- Non riscrivere sistemi funzionanti senza ragione documentata.
- Gestione esplicita di: ciclo di vita delle entità, identificatori persistenti, collision layer, registrazione degli eventi.
- Progettare fin dall'inizio: simulazione a diversi livelli di dettaglio (LOD), caricamento a settori, ottimizzazione degli oggetti ripetuti.

## 6. Protocollo di sviluppo incrementale
Il lavoro è diviso in **16 step**. Implementare **esclusivamente** lo step richiesto.

Prima di iniziare:
1. Leggere CLAUDE.md.
2. Leggere GAME_DESIGN.md.
3. Leggere ARCHITECTURE.md.
4. Leggere PROGRESS.md e HANDOFF.md.
5. Ispezionare solo i file rilevanti per lo step.
6. Individuare eventuali incompatibilità.

Durante lo sviluppo:
- Modificare direttamente i file del progetto.
- Non riportare in chat interi file già esistenti.
- Niente spiegazioni teoriche inutili.
- Niente asset o funzionalità estranee allo step.
- Piccoli incrementi verificabili; progetto avviabile dopo ogni incremento.
- Niente pseudocodice al posto di funzionalità richieste.
- Placeholder solo per elementi esplicitamente rinviati.

Se non si può accedere direttamente ai file, chiedere il repository o la cartella del progetto **prima** di dichiarare modifiche effettuate.

## 7. Quality assurance
Prima di dichiarare completato uno step:
- Verificare errori di sintassi e caricamento.
- Avviare il progetto quando l'ambiente lo consente.
- Eseguire i test funzionali previsti.
- Verificare regressioni nei sistemi precedenti.
- Correggere gli errori riscontrati.
- Distinguere sempre test eseguiti da test non eseguiti.
- Non dichiarare verificata una funzionalità che non si è potuta provare.

## 8. Persistenza tra sessioni
Mantenere: CLAUDE.md, GAME_DESIGN.md, ARCHITECTURE.md, PROGRESS.md, HANDOFF.md, CHANGELOG.md, TESTING.md.

HANDOFF.md contiene: step corrente; stato effettivo del progetto; file creati e modificati; interfacce introdotte; test eseguiti; bug conosciuti; attività rimanenti; prossimo step; istruzioni per riprendere il lavoro.

Aggiornare HANDOFF.md **durante** lo sviluppo, non solo alla fine. Se il budget della sessione è insufficiente: completare un sotto-obiettivo funzionante, registrare lo stato e fermarsi senza compromettere il progetto.

## 9. Modalità di lavoro e consegna (decisa dall'utente)
- Claude non ha accesso diretto al repository GitHub (https://github.com/momobenka/broken-city.git).
- Claude crea i file e li consegna all'utente, che li carica su GitHub.
- Ogni volta che un file viene aggiornato, Claude lo consegna **completo** (mai diff o frammenti), così l'utente lo sostituisce per intero.
- Non dichiarare mai commit/push come eseguiti: li fa l'utente.
- Se l'ambiente non contiene Godot, lo si dichiara e i test non eseguibili vanno registrati come NON eseguiti.

## 10. Convenzioni di codice (fissate nello STEP 01)
- GDScript tipizzato: ogni variabile, parametro e funzione con tipo; `untyped_declaration` attivo come warning in project.godot.
- Mai `:=` su espressioni che restituiscono Variant (es. `Dictionary.get`): usare un tipo esplicito.
- Indentazione con tab; file UTF-8, fine riga LF (`.editorconfig`, `.gitattributes`).
- Cartelle e file in `snake_case`; scene `.tscn` in `PascalCase`; `class_name` solo per tipi riusabili.
- Gli autoload sono quattro e non vanno aumentati senza motivazione in ARCHITECTURE.md: `Events`, `EntityRegistry`, `GameState`, `InputBindings`.
- Eventi tra sistemi: sempre tramite `Events.publish_*`. Layer di collisione: sempre tramite `CollisionLayers`. Azioni di input: sempre tramite `InputActions`.
- Nuove entità persistenti: componente `PersistentId` (ID statico per il mondo, generato per lo spawn).
- Le interfacce dei sistemi futuri stanno in `core/contracts/`; non reimplementarle altrove.

## 11. Stato corrente
Vedi HANDOFF.md e PROGRESS.md. Ultimo step implementato: STEP 01 (fondamenta tecniche), in attesa di verifica in Godot. Non iniziare lo STEP 02 finché non viene richiesto.
