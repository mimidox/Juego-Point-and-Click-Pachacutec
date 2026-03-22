extends Area2D

@onready var grial_sprite: Sprite2D = $GrialSprite
@onready var anim_player: AnimationPlayer = $AnimationPlayer

# Referencias al panel de diálogo
@onready var dialogo_panel = $"../HUD/DialogoPanel"
@onready var nombre_npc: Label = $"../HUD/DialogoPanel/Fondo/Contenido/NombreNPC"
@onready var texto_dialogo: Label = $"../HUD/DialogoPanel/Fondo/Contenido/TextoDialogo"
@onready var boton_continuar: Button = $"../HUD/DialogoPanel/BotonContinuar"

var tex_normal = preload("res://assets/images/sprites/objects/grial_off.tres")
var tex_brillo  = preload("res://assets/images/sprites/objects/grial_on.tres")
var fue_activado: bool = false

var dialogos = [
	{"npc": "Illa Teqse", "texto": "Tu padre vio la luz, pero no el código. Cusi Yupanqui, el tiempo es un quipu de hilos cuánticos que se desata."},
	{"npc": "Illa Teqse", "texto": "Los Chancas son la entropía. Tú eres el procesador que traerá el Pachakuti."},
	{"npc": "Cusi Yupanqui", "texto": "Mis manos solo conocen el cayado del pastor. Mi padre me ha borrado de la historia."},
	{"npc": "Illa Teqse", "texto": "Tus manos portarán la frecuencia de los Illa Teqse. Toma el Grial. Sincroniza la tierra."}
]
var dialogo_actual: int = 0

func _ready() -> void:
	anim_player.play("flotar")
	boton_continuar.pressed.connect(_on_continuar_presionado)
	_crear_boton_saltar()

func _crear_boton_saltar() -> void:
	var canvas_saltar = CanvasLayer.new()
	canvas_saltar.layer = 99
	canvas_saltar.name = "CanvasBotonSaltar"
	get_tree().current_scene.add_child.call_deferred(canvas_saltar)
	
	var boton = Button.new()
	boton.text = "»"
	boton.size = Vector2(35, 35)
	boton.position = Vector2(1100, 600)
	boton.modulate = Color(1, 1, 1, 0.3)
	canvas_saltar.add_child(boton)
	
	boton.mouse_entered.connect(func(): boton.modulate = Color(1, 1, 1, 0.9))
	boton.mouse_exited.connect(func(): boton.modulate = Color(1, 1, 1, 0.3))
	boton.pressed.connect(func():
		dialogo_panel.visible = false
		fue_activado = true
		canvas_saltar.queue_free()
		if not GameManager.tiene_objeto("grial_de_la_vida"):
			_activar_zona_lago()
	)

func _on_mouse_entered() -> void:
	if not fue_activado:
		grial_sprite.texture = tex_brillo
		anim_player.play("brillar")
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func _on_mouse_exited() -> void:
	if not fue_activado:
		grial_sprite.texture = tex_normal
		anim_player.play("flotar")
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _on_input_event(_viewport, event, _shape_idx) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if not fue_activado:
				_activar_grial()

func _activar_grial() -> void:
	fue_activado = true
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	anim_player.play("activar")
	await anim_player.animation_finished
	_mostrar_dialogo()

func _mostrar_dialogo() -> void:
	dialogo_actual = 0
	dialogo_panel.visible = true
	_actualizar_linea()

func _actualizar_linea() -> void:
	var linea = dialogos[dialogo_actual]
	nombre_npc.text = linea["npc"]
	texto_dialogo.text = linea["texto"]
	if linea["npc"] == "Illa Teqse":
		nombre_npc.add_theme_color_override("font_color", Color(1.0, 0.87, 0.4))
	else:
		nombre_npc.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))

func _on_continuar_presionado() -> void:
	dialogo_actual += 1
	if dialogo_actual < dialogos.size():
		_actualizar_linea()
	else:
		dialogo_panel.visible = false
		_mostrar_hint_lago()

func _mostrar_hint_lago() -> void:
	dialogos = [
		{"npc": "Illa Teqse", "texto": "El lago guarda los símbolos del cielo. Toca el agua y encontrarás lo que buscas."}
	]
	dialogo_actual = 0
	dialogo_panel.visible = true
	_actualizar_linea()
	boton_continuar.pressed.disconnect(_on_continuar_presionado)
	boton_continuar.pressed.connect(_on_hint_confirmado)

func _on_hint_confirmado() -> void:
	dialogo_panel.visible = false
	boton_continuar.pressed.disconnect(_on_hint_confirmado)
	_activar_zona_lago()

func _activar_zona_lago() -> void:
	var zona = Area2D.new()
	zona.name = "ZonaLago"
	zona.input_pickable = true
	zona.position = Vector2(576, 430)
	
	var col = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(800, 150)
	col.shape = shape
	zona.add_child(col)
	
	var hint = Label.new()
	hint.text = "[ Tocar el lago ]"
	hint.position = Vector2(-80, -20)
	hint.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0, 0.8))
	zona.add_child(hint)
	
	get_tree().current_scene.add_child(zona)
	
	zona.input_event.connect(func(_viewport, event, _shape):
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				zona.queue_free()
				_iniciar_puzzle()
	)

func _iniciar_puzzle() -> void:
	var puzzle_scene = load("res://scenes/act1/puzzle_lunar.tscn")
	if puzzle_scene == null:
		print("ERROR: No se encontró puzzle_lunar.tscn")
		return
	var puzzle = puzzle_scene.instantiate()
	get_tree().current_scene.add_child(puzzle)
	puzzle.tree_exited.connect(_on_puzzle_completado)
	print("=== PUZZLE LUNAR CARGADO ===")

func _on_puzzle_completado() -> void:
	_mostrar_dialogo_final()

func _mostrar_dialogo_final() -> void:
	dialogos = [
		{"npc": "Illa Teqse", "texto": "Los símbolos del agua han hablado. El Grial te reconoce, Cusi Yupanqui."},
		{"npc": "Illa Teqse", "texto": "Toma el Grial. El Pachakuti comienza ahora. Ve al Qosqo."}
	]
	dialogo_actual = 0
	dialogo_panel.visible = true
	_actualizar_linea()
	boton_continuar.pressed.disconnect(_on_continuar_presionado)
	boton_continuar.pressed.connect(_on_continuar_final)

func _on_continuar_final() -> void:
	dialogo_actual += 1
	if dialogo_actual < dialogos.size():
		_actualizar_linea()
	else:
		dialogo_panel.visible = false
		_iniciar_transicion()

func _iniciar_transicion() -> void:
	if not GameManager.tiene_objeto("grial_de_la_vida"):
		print("❌ Puzzle no completado aún")
		return
	
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0)
	overlay.size = Vector2(1152, 648)
	overlay.z_index = 100
	get_tree().current_scene.add_child(overlay)
	
	var tween = create_tween()
	tween.tween_property(overlay, "color:a", 1.0, 1.5)
	await tween.finished
	get_tree().change_scene_to_file("res://scenes/act2/acto2.tscn")
