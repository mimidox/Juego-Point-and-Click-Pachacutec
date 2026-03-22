extends Node2D

@onready var flecha_izq: Button = $HUD/FlechaIzquierda
@onready var flecha_der: Button = $HUD/FlechaDerecha
@onready var simbolo1: Area2D = $Simbolo1
@onready var simbolo2: Area2D = $Simbolo2
@onready var simbolo3: Area2D = $Simbolo3

func _ready() -> void:
	flecha_izq.pressed.connect(func(): _navegar("rocas"))
	
	# Hover para los 3 símbolos
	for simbolo in [simbolo1, simbolo2, simbolo3]:
		simbolo.mouse_entered.connect(func(): _hover_simbolo(simbolo, true))
		simbolo.mouse_exited.connect(func(): _hover_simbolo(simbolo, false))
		_set_alpha(simbolo, 0.15)

func _hover_simbolo(simbolo: Area2D, encima: bool) -> void:
	if encima:
		_set_alpha(simbolo, 1.0)
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	else:
		_set_alpha(simbolo, 0.15)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _set_alpha(simbolo: Area2D, alpha: float) -> void:
	var sprite = simbolo.get_node_or_null("Sprite")
	if sprite:
		sprite.modulate.a = alpha

func _navegar(destino: String) -> void:
	get_tree().change_scene_to_file("res://scenes/act1/" + destino + ".tscn")
