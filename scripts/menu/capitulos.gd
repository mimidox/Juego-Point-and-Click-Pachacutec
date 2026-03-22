extends Node2D

@onready var boton_cap1: Button = $UI/Tarjetas/Tarjeta1/Contenido1/BotonCap1
@onready var boton_volver: Button = $UI/BotonVolver

func _ready() -> void:
	boton_cap1.pressed.connect(_on_cap1)
	boton_volver.pressed.connect(_on_volver)

func _on_cap1() -> void:
	get_tree().change_scene_to_file("res://scenes/act1/laguna.tscn")

func _on_volver() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
