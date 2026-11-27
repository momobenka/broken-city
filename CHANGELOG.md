# CHANGELOG — BROKEN CITY

Formato: Keep a Changelog. Date AAAA-MM-GG.

## [Non rilasciato]
### Aggiunto — STEP 01 (2026-11-27)
- Progetto Godot (target 4.3): `project.godot`, scena principale `World.tscn`, nomi dei layer di collisione.
- Autoload: `Events` (bus eventi + log), `EntityRegistry`, `GameState` (macchina a stati con transizioni valide e pausa), `InputBindings`.
- ID persistenti: `EntityId`, `PersistentId`.
- Input Map centralizzata `InputActions` (tastiera, mouse, gamepad).
- `CollisionLayers`: 12 layer e maschere predefinite.
- Contratti: `Interactable`, `Damageable`, `DamageInfo`, `Drivable`, `CrimeEvent`.
- Scena di test `TestArena` (terreno a griglia 4 m, luce, ambiente, edifici, gradini, rampe, pilastri, oggetti fisici, marcatori di distanza).
- Strumenti di debug: overlay diagnostico (F3, F2) e camera libera.
- Test headless `tests/run_foundation_tests.gd`.
- Cartelle per player, world, vehicles, npc, combat, police, missions, ui, audio, save (con README).
- `.gitignore`, `.gitattributes`, `.editorconfig`, `README.md`.

### Modificato
- `CLAUDE.md`: sezione 9 sostituita (modalità di consegna), aggiunte sezioni 10 (convenzioni) e 11 (stato).
- `GAME_DESIGN.md`, `ARCHITECTURE.md`, `PROGRESS.md`, `HANDOFF.md`, `TESTING.md` aggiornati.

### Aggiunto — STEP 00 (2026-11-27)
- Documentazione iniziale.
