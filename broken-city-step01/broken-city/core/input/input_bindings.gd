extends Node
## Autoload "InputBindings": registra la Input Map centralizzata all'avvio.
## Nessuna altra responsabilità (vedi `InputActions`).


func _init() -> void:
	InputActions.register_all()
