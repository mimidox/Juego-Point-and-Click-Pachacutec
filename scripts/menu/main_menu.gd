extends Node2D

@onready var boton_jugar: Button = $UI/Botones/BotonJugar
@onready var boton_config: Button = $UI/Botones/BotonConfig
@onready var boton_salir: Button = $UI/Botones/BotonSalir

func _ready() -> void:
	boton_jugar.pressed.connect(_on_jugar)
	boton_config.pressed.connect(_on_config)
	boton_salir.pressed.connect(_on_salir)

func _on_jugar() -> void:
	get_tree().change_scene_to_file("res://scenes/menu/capitulos.tscn")

func _on_config() -> void:
	print("=== CONFIGURACIÓN — próximamente ===")

func _on_salir() -> void:
	get_tree().quit()
