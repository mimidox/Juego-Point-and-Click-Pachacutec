extends Node2D

@onready var flecha_izq: Button = $HUD/FlechaIzquierda
@onready var flecha_der: Button = $HUD/FlechaDerecha
@onready var simbolo1: Area2D = $Simbolo1
@onready var simbolo2: Area2D = $Simbolo2

func _ready() -> void:
	flecha_izq.pressed.connect(func(): _navegar("laguna"))
	flecha_der.pressed.connect(func(): _navegar("cueva"))
	
	# Conectar hover de símbolos
	simbolo1.mouse_entered.connect(func(): _hover_simbolo(simbolo1, true))
	simbolo1.mouse_exited.connect(func(): _hover_simbolo(simbolo1, false))
	simbolo2.mouse_entered.connect(func(): _hover_simbolo(simbolo2, true))
	simbolo2.mouse_exited.connect(func(): _hover_simbolo(simbolo2, false))
	
	# Iniciar con transparencia baja
	_set_alpha(simbolo1, 0.15)
	_set_alpha(simbolo2, 0.15)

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
