extends Node2D

@onready var flecha_der: Button = $HUD/FlechaDerecha
@onready var zona_roca: Area2D = $ZonaRoca

func _ready() -> void:
	flecha_der.pressed.connect(func(): _navegar("laguna"))
	zona_roca.input_event.connect(_on_roca_click)
	zona_roca.mouse_entered.connect(func(): 
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND))
	zona_roca.mouse_exited.connect(func(): 
		Input.set_default_cursor_shape(Input.CURSOR_ARROW))

func _on_roca_click(_viewport, event, _shape) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_abrir_zoom_roca()

func _abrir_zoom_roca() -> void:
	var zoom = preload("res://scenes/act1/zoom_roca.tscn").instantiate()
	add_child(zoom)

func _navegar(destino: String) -> void:
	get_tree().change_scene_to_file("res://scenes/act1/" + destino + ".tscn")
