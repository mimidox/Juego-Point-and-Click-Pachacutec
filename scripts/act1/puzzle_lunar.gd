extends Node2D

signal puzzle_completado

@onready var contador_label: Label = $UI/Contador
@onready var timer_label: Label = $UI/Timer
@onready var sonido: AudioStreamPlayer2D = $SonidoDescubrir

var orden_correcto = ["luna", "sol", "serpiente", "condor", "cruz"]
var todos_simbolos = ["luna", "sol", "serpiente", "condor", "cruz",
					  "falso1", "falso2", "falso3"]

var texturas = {}
var nodos_simbolos = []
var seleccionados = []
var tiempo_restante = 90.0
var activo = true

func _ready() -> void:
	_cargar_texturas()
	_crear_simbolos()
	_actualizar_contador()
	_crear_boton_salir()

func _cargar_texturas() -> void:
	var ruta = "res://assets/images/sprites/objects/"
	texturas = {
		"luna":      load(ruta + "simbolo_luna.tres"),
		"sol":       load(ruta + "simbolo_sol.tres"),
		"serpiente": load(ruta + "simbolo_serpiente.tres"),
		"condor":    load(ruta + "simbolo_condor.tres"),
		"cruz":      load(ruta + "simbolo_cruz.tres"),
		"falso1":    load(ruta + "simbolo_falso1.tres"),
		"falso2":    load(ruta + "simbolo_falso2.tres"),
		"falso3":    load(ruta + "simbolo_falso3.tres")
	}

func _crear_boton_salir() -> void:
	var canvas = CanvasLayer.new()
	canvas.layer = 50
	add_child(canvas)
	
	var boton = Button.new()
	boton.text = "← Salir"
	boton.position = Vector2(20, 20)
	boton.size = Vector2(100, 40)
	boton.pressed.connect(_salir_puzzle)
	canvas.add_child(boton)

func _salir_puzzle() -> void:
	queue_free()

func _crear_simbolos() -> void:
	var posiciones = [
		Vector2(150, 300), Vector2(350, 220), Vector2(550, 350),
		Vector2(750, 240), Vector2(950, 310), Vector2(250, 430),
		Vector2(500, 460), Vector2(800, 420)
	]
	
	# Mezclar para que no salgan siempre igual
	todos_simbolos.shuffle()
	
	for i in range(todos_simbolos.size()):
		var nombre = todos_simbolos[i]
		var simbolo = _crear_nodo_simbolo(nombre, posiciones[i])
		nodos_simbolos.append({
			"nodo": simbolo,
			"nombre": nombre,
			"vel_x": randf_range(-60, 60),  # velocidad horizontal
			"vel_y": randf_range(-30, 30),  # velocidad vertical
			"seleccionado": false
		})

func _crear_nodo_simbolo(nombre: String, pos: Vector2) -> Node2D:
	var contenedor = Node2D.new()
	contenedor.position = pos
	add_child(contenedor)
	
	var sprite = Sprite2D.new()
	sprite.texture = texturas[nombre]
	sprite.scale = Vector2(0.8, 0.8)
	
	if nombre.begins_with("falso"):
		sprite.modulate = Color(1, 1, 1, 0.5)
	else:
		sprite.modulate = Color(1, 1, 1, 0.9)
	
	contenedor.add_child(sprite)
	return contenedor

func _process(delta: float) -> void:
	if not activo:
		return
	
	# Timer
	tiempo_restante -= delta
	timer_label.text = "⏱ " + str(int(tiempo_restante))
	if tiempo_restante <= 0:
		_tiempo_agotado()
		return
	
	# Mover símbolos — más rápido y más distancia
	for item in nodos_simbolos:
		if item["seleccionado"]:
			continue
		var nodo = item["nodo"]
		
		nodo.position.x += item["vel_x"] * delta
		nodo.position.y += item["vel_y"] * delta
		
		# Rebotar en los bordes
		if nodo.position.x < 60 or nodo.position.x > 1090:
			item["vel_x"] *= -1
		if nodo.position.y < 180 or nodo.position.y > 520:
			item["vel_y"] *= -1
		
		nodo.position.x = clamp(nodo.position.x, 60, 1090)
		nodo.position.y = clamp(nodo.position.y, 180, 520)

func _input(event: InputEvent) -> void:
	if not activo:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_verificar_clic(event.position)

func _verificar_clic(pos: Vector2) -> void:
	for item in nodos_simbolos:
		if item["seleccionado"]:
			continue
		var nodo = item["nodo"]
		if pos.distance_to(nodo.global_position) < 50:
			_seleccionar_simbolo(item)
			break

func _seleccionar_simbolo(item: Dictionary) -> void:
	var indice_esperado = seleccionados.size()
	var nombre_esperado = orden_correcto[indice_esperado]
	
	# Verificar si es el correcto EN ORDEN
	if item["nombre"] == nombre_esperado:
		item["seleccionado"] = true
		seleccionados.append(item["nombre"])
		_cambiar_color_nodo(item["nodo"], Color(1.0, 0.9, 0.2))
		
		if sonido.stream != null:
			sonido.play()
		
		_actualizar_contador()
		
		if seleccionados.size() == orden_correcto.size():
			await get_tree().create_timer(0.3).timeout
			_mostrar_resultado(true)
	else:
		# Orden incorrecto → reset
		_error_orden()

func _error_orden() -> void:
	# Flash rojo
	for item in nodos_simbolos:
		if item["seleccionado"]:
			_cambiar_color_nodo(item["nodo"], Color(1.0, 0.2, 0.2))
	
	await get_tree().create_timer(0.8).timeout
	
	# Reset todo
	seleccionados.clear()
	for item in nodos_simbolos:
		item["seleccionado"] = false
		var nombre = item["nombre"]
		if nombre.begins_with("falso"):
			_cambiar_color_nodo(item["nodo"], Color(1, 1, 1, 0.5))
		else:
			_cambiar_color_nodo(item["nodo"], Color(1, 1, 1, 0.9))
	_actualizar_contador()
func _verificar_resultado() -> void:
	# Verificar si los 5 seleccionados son exactamente los correctos
	# (en cualquier orden)
	var seleccion_set = seleccionados.duplicate()
	var correcto_set = orden_correcto.duplicate()
	seleccion_set.sort()
	correcto_set.sort()
	
	if seleccion_set == correcto_set:
		_mostrar_resultado(true)
	else:
		_mostrar_resultado(false)

func _mostrar_resultado(correcto: bool) -> void:
	if correcto:
		# Todos verdes
		for item in nodos_simbolos:
			if orden_correcto.has(item["nombre"]):
				_cambiar_color_nodo(item["nodo"], Color(0.2, 1.0, 0.4))
		await get_tree().create_timer(1.0).timeout
		_puzzle_completado()
	else:
		# Todos rojos
		for item in nodos_simbolos:
			if item["seleccionado"]:
				_cambiar_color_nodo(item["nodo"], Color(1.0, 0.2, 0.2))
		await get_tree().create_timer(1.0).timeout
		_reiniciar()

func _cambiar_color_nodo(nodo: Node2D, color: Color) -> void:
	for hijo in nodo.get_children():
		if hijo is Sprite2D:
			hijo.modulate = color

func _actualizar_contador() -> void:
	contador_label.text = str(seleccionados.size()) + " / " + str(orden_correcto.size())

func _tiempo_agotado() -> void:
	activo = false
	print("⏱ TIEMPO AGOTADO")
	await get_tree().create_timer(1.0).timeout
	_reiniciar()

func _reiniciar() -> void:
	seleccionados.clear()
	tiempo_restante = 90.0
	activo = true
	for item in nodos_simbolos:
		item["seleccionado"] = false
		var nombre = item["nombre"]
		if nombre.begins_with("falso"):
			_cambiar_color_nodo(item["nodo"], Color(1, 1, 1, 0.5))
		else:
			_cambiar_color_nodo(item["nodo"], Color(1, 1, 1, 0.9))
	_actualizar_contador()

func _puzzle_completado() -> void:
	activo = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	# Dar recompensa
	_dar_recompensa()
	print("=== PUZZLE LUNAR COMPLETADO ===")
	await get_tree().create_timer(0.5).timeout
	queue_free()


func _dar_recompensa() -> void:
	GameManager.agregar_objeto("grial_de_la_vida")
	GameManager.puzzle_completado("puzzle_lunar")
	print("🎁 Grial de la Vida agregado al inventario")
