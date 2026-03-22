extends Node2D

@onready var flecha_izq: Button = $HUD/FlechaIzquierda
@onready var flecha_der: Button = $HUD/FlechaDerecha

func _ready() -> void:
	flecha_izq.pressed.connect(func(): _navegar("orilla"))
	flecha_der.pressed.connect(func(): _navegar("rocas"))
	
	# HUD Global — solo si existe
	var hud_global = get_node_or_null("HUDGlobal")
	if hud_global:
		GameManager.registrar_hud(hud_global)
		hud_global.set_escena("Act 1: Susurpuquio")
		hud_global.set_objetivo("Encuentra los símbolos en el lago")
	else:
		print("⚠ HUDGlobal no encontrado — agrégalo en susurpuquio.tscn")

func _navegar(destino: String) -> void:
	get_tree().change_scene_to_file("res://scenes/act1/" + destino + ".tscn")
