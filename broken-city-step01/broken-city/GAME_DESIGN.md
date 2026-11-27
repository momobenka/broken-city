# GAME_DESIGN.md — BROKEN CITY

Stato: bozza derivata dal Master Prompt, aggiornata allo STEP 01. Verrà estesa step dopo step.

## Pitch
Open world sandbox 3D in terza persona, single player, desktop. Città originale esplorabile a piedi e in veicolo, con criminalità, polizia, NPC con routine, economia e missioni narrative. Ispirato per libertà e profondità ai grandi open world, ma originale in ambientazione, personaggi, asset, interfaccia e contenuti.

## Stile
Stylized low-poly 3D premium, palette per quartiere, materiali PBR stilizzati, illuminazione atmosferica e cinematografica, ombre dinamiche. Nessun marchio reale. Scala: 1 unità = 1 metro.

## Mondo (iniziale ~2 × 2 km, espandibile)
| Quartiere | Contenuti |
|---|---|
| Downtown | grattacieli, hotel, municipio, negozi, piazze |
| Financial District | banche, uffici, edifici sorvegliati |
| Westwood | ville, garage, giardini, piscine |
| Industrial District | fabbriche, magazzini, officine, gang |
| Central Park | lago, prati, sentieri, animali, attività |
| Green Hills | colline, boschi, strade panoramiche |

Palette, landmark e identità visiva per quartiere: da definire.

## Sistemi (stato)
| Sistema | Stato |
|---|---|
| Fondamenta (eventi, stati, ID, input, layer, debug) | STEP 01: implementate, da verificare in Godot |
| Contratti iniziali (interazione, danno, veicoli, crimine) | STEP 01: definiti (solo interfacce) |
| Controller personaggio, camera, animazioni | non iniziato |
| Interazione universale (rilevamento + UI) | non iniziato |
| Veicoli, traffico, semafori | non iniziato |
| NPC, animali, routine, testimoni | non iniziato |
| Combattimento, armi, salute, inventario | non iniziato |
| Criminalità e polizia (5 livelli) | non iniziato |
| Meteo, giorno/notte | non iniziato |
| Interni, economia, proprietà, garage | non iniziato |
| Missioni, gang, reputazione, eventi dinamici | non iniziato |
| HUD, minimappa, menu, impostazioni | non iniziato |
| Salvataggi persistenti | non iniziato (ID persistenti pronti) |
| Audio e musica | non iniziato |

## Controlli predefiniti (da `InputActions`)
| Azione | Tastiera/mouse | Gamepad |
|---|---|---|
| Muovi | WASD / frecce | stick sinistro |
| Guarda | mouse | stick destro |
| Salta | Spazio | A |
| Corri | Shift | click stick sinistro |
| Abbassati | C | click stick destro |
| Interagisci | E | Y |
| Attacca / Mira | tasto sinistro / destro | RT / LT |
| Ricarica | R | X |
| Arma successiva / precedente | rotella su / giù | RB / LB |
| Veicolo: accelera, frena, sterza | W/S/A/D | RT, LT, stick sinistro |
| Veicolo: freno a mano, clacson | Spazio, H | A, click stick sinistro |
| Cambia camera | V | click stick destro |
| Pausa | Esc | Start |
| Mappa / Inventario | M / I | Back / croce su |
| Debug: overlay / modalità render | F3 / F2 | — |

Nella scena attuale (solo strumenti di debug): WASD muovi, Spazio/C su-giù, Shift veloce, tasto destro + mouse per guardare, rotella per la velocità.

## Banco di prova (scena di test)
Per validare il futuro controller: gradini da 0,18 m (e ripidi da 0,25 m), cordolo 0,15 m, blocchi 0,3/0,5/1,0 m, rampe 15°/30°/45°, varchi da 0,9 m e 2,0 m, slalom di pilastri, casse e barili fisici, marcatori di distanza ogni 10 m.

## Roadmap a 16 step
Il contenuto di ciascuno step viene fornito dall'utente con il relativo prompt; non è stato assunto nulla oltre allo STEP 01.

| Step | Titolo | Stato |
|---|---|---|
| 01 | Fondamenta tecniche | implementato, da verificare in Godot |
| 02–16 | da definire | non iniziato |

## Decisioni di design
Nessuna decisione di gameplay registrata finora. Annotare qui ogni decisione con data e motivazione.
