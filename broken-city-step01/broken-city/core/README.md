# core/
Fondamenta condivise, senza logica di gameplay.
- `events/` bus eventi globale (autoload `Events`)
- `game_state/` stati e transizioni (autoload `GameState`)
- `ids/` identificatori persistenti e registro (autoload `EntityRegistry`)
- `input/` Input Map centralizzata (autoload `InputBindings`)
- `physics/` collision layer
- `contracts/` interfacce dei sistemi futuri (interazione, danno, veicoli, crimine)
