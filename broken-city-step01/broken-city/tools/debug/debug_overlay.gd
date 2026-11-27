extends CanvasLayer
## Overlay diagnostico (F3 mostra/nasconde, F2 cambia modalità di rendering).
##
## Mostra FPS, tempi, statistiche di rendering, stato di gioco, entità
## registrate, informazioni della camera attiva ed eventi recenti.
## Strumento di sviluppo: non contiene logica di gioco.

const RENDER_MODES: Array[int] = [
	Viewport.DEBUG_DRAW_DISABLED,
	Viewport.DEBUG_DRAW_WIREFRAME,
	Viewport.DEBUG_DRAW_UNSHADED,
	Viewport.DEBUG_DRAW_OVERDRAW,
]
const RENDER_MODE_NAMES: Array[String] = ["normale", "wireframe", "unshaded", "overdraw"]

@export var refresh_interval: float = 0.25

var _panel: PanelContainer
var _label: Label
var _elapsed: float = 0.0
var _render_mode_index: int = 0


func _init() -> void:
	# Deve essere attivo prima della creazione delle mesh per poter usare il wireframe.
	if OS.is_debug_build():
		RenderingServer.set_debug_generate_wireframes(true)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.position = Vector2(8.0, 8.0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.6)
	style.set_content_margin_all(8.0)
	style.set_corner_radius_all(4)
	_panel.add_theme_stylebox_override(&"panel", style)
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var font := SystemFont.new()
	font.font_names = PackedStringArray(["Consolas", "Menlo", "DejaVu Sans Mono", "monospace"])
	_label.add_theme_font_override(&"font", font)
	_label.add_theme_font_size_override(&"font_size", 14)
	_label.add_theme_color_override(&"font_color", Color(0.9, 1.0, 0.9))
	_panel.add_child(_label)
	add_child(_panel)
	_refresh()


func _process(delta: float) -> void:
	if not _panel.visible:
		return
	_elapsed += delta
	if _elapsed >= refresh_interval:
		_elapsed = 0.0
		_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(InputActions.DEBUG_TOGGLE_OVERLAY):
		_panel.visible = not _panel.visible
		if _panel.visible:
			_refresh()
	elif event.is_action_pressed(InputActions.DEBUG_CYCLE_RENDER_MODE):
		_render_mode_index = (_render_mode_index + 1) % RENDER_MODES.size()
		get_viewport().debug_draw = RENDER_MODES[_render_mode_index] as Viewport.DebugDraw
		_refresh()


func _refresh() -> void:
	var fps: int = int(Engine.get_frames_per_second())
	var frame_ms: float = 1000.0 / maxf(float(fps), 1.0)
	var version: Dictionary = Engine.get_version_info()
	var renderer: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "forward_plus"))
	var lines: PackedStringArray = []
	lines.append("BROKEN CITY · DEBUG   [F3] mostra/nascondi   [F2] render: %s" % RENDER_MODE_NAMES[_render_mode_index])
	lines.append("FPS %d (%.1f ms)   fisica %d Hz" % [fps, frame_ms, Engine.physics_ticks_per_second])
	lines.append("Stato: %s (precedente: %s)" % [GameStates.name_of(GameState.current), GameStates.name_of(GameState.previous)])
	lines.append("CPU process %.2f ms   physics %.2f ms" % [Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	lines.append("Render: %d draw call, %d oggetti, %d primitive" % [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))])
	lines.append("Nodi %d   oggetti %d   memoria statica %.1f MB   corpi fisici attivi %d" % [int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT)), Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, int(Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS))])
	lines.append("Entità registrate: %d" % EntityRegistry.count())
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null and camera.has_method(&"get_debug_info"):
		lines.append(str(camera.call(&"get_debug_info")))
	lines.append("Godot %s.%s.%s %s | %s | %s" % [version.get("major", 0), version.get("minor", 0), version.get("patch", 0), version.get("status", ""), renderer, RenderingServer.get_video_adapter_name()])
	lines.append("")
	lines.append("WASD muovi · Spazio/C su-giù · Shift veloce · tasto destro+mouse guarda · rotella velocità · Esc pausa")
	lines.append("Eventi recenti:")
	for event_line: String in Events.get_recent(6):
		lines.append("  " + event_line)
	_label.text = "\n".join(lines)
