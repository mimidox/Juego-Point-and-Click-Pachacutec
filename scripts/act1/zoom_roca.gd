extends Node2D

# Orden correcto siempre es el mismo (azul→amarillo→verde→rojo→blanco)
var orden_correcto = ["azul", "amarillo", "verde", "rojo", "blanco"]

var simbolos_data = [
	{"nombre": "azul",     "tres": "dibujo2.tres", "color": Color(0.4, 0.6, 1.0)},
	{"nombre": "amarillo", "tres": "dibujo1.tres", "color": Color(1.0, 0.85, 0.2)},
	{"nombre": "verde",    "tres": "dibujo3.tres", "color": Color(0.2, 0.9, 0.4)},
	{"nombre": "rojo",     "tres": "dibujo4.tres", "color": Color(1.0, 0.25, 0.2)},
	{"nombre": "blanco",   "tres": "dibujo5.tres", "color": Color(1.0, 1.0, 1.0)}
]
var area_roca = {
	"x_min": 280, "x_max": 850,  # ← ancho de la roca
	"y_min": 200, "y_max": 480   # ← alto de la roca
}


var nodos_simbolos = []
var seleccionados = []
var lineas = []
var puzzle_activo = true

func _ready() -> void:
	$ZoomRoca/BotonCerrar.pressed.connect(_cerrar)
	_crear_simbolos()
	modulate.a = 0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.4)

func _crear_simbolos() -> void:
	var ruta = "res://assets/images/sprites/objects/"
	
	var indices = range(5)
	indices.shuffle()
	
	var posiciones = _generar_posiciones_sin_solapar(5, 100)
	
	for i in range(5):
		var data = simbolos_data[indices[i]]
		var pos = posiciones[i]
		
		var contenedor = Node2D.new()
		contenedor.position = pos
		$ZoomRoca.add_child(contenedor)
		
		# Solo la imagen — sin marco ni borde
		var sprite = Sprite2D.new()
		var tex_path = ruta + data["tres"]
		if ResourceLoader.exists(tex_path):
			sprite.texture = load(tex_path)
			print("✅ Cargado: ", tex_path)
		else:
			print("❌ No encontrado: ", tex_path)
		sprite.scale = Vector2(0.6, 0.6)
		contenedor.add_child(sprite)
		
		nodos_simbolos.append({
			"nodo": contenedor,
			"nombre": data["nombre"],
			"color": data["color"],
			"seleccionado": false
		})

func _generar_posiciones_sin_solapar(cantidad: int, distancia_min: float) -> Array:
	var posiciones = []
	var intentos_max = 100
	
	while posiciones.size() < cantidad:
		var intentos = 0
		var pos_valida = false
		
		while not pos_valida and intentos < intentos_max:
			# Posición random dentro del área de la roca
			var x = randf_range(area_roca["x_min"], area_roca["x_max"])
			var y = randf_range(area_roca["y_min"], area_roca["y_max"])
			var nueva_pos = Vector2(x, y)
			
			# Verificar que no solape con otras
			pos_valida = true
			for pos_existente in posiciones:
				if nueva_pos.distance_to(pos_existente) < distancia_min:
					pos_valida = false
					break
			
			if pos_valida:
				posiciones.append(nueva_pos)
			intentos += 1
		
		# Si no encontró posición válida, forzar una
		if not pos_valida:
			var x = randf_range(area_roca["x_min"], area_roca["x_max"])
			var y = randf_range(area_roca["y_min"], area_roca["y_max"])
			posiciones.append(Vector2(x, y))
	
	return posiciones

func _input(event: InputEvent) -> void:
	if not puzzle_activo:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_verificar_clic(get_local_mouse_position())

func _verificar_clic(pos: Vector2) -> void:
	for item in nodos_simbolos:
		if item["seleccionado"]:
			continue
		if pos.distance_to(item["nodo"].position) < 50:
			_seleccionar_simbolo(item)
			break

func _seleccionar_simbolo(item: Dictionary) -> void:
	var indice = seleccionados.size()
	var nombre_esperado = orden_correcto[indice]
	
	if item["nombre"] == nombre_esperado:
		# Correcto
		item["seleccionado"] = true
		seleccionados.append(item["nombre"])
		_resaltar_nodo(item, true)
		
		# Dibujar línea desde el anterior
		if seleccionados.size() > 1:
			var anterior = _buscar_nodo(orden_correcto[indice - 1])
			_dibujar_linea(
				anterior["nodo"].position,
				item["nodo"].position,
				item["color"]
			)
		
		if seleccionados.size() == orden_correcto.size():
			puzzle_activo = false
			await get_tree().create_timer(0.5).timeout
			_puzzle_completado()
	else:
		_flash_error()

func _buscar_nodo(nombre: String) -> Dictionary:
	for item in nodos_simbolos:
		if item["nombre"] == nombre:
			return item
	return {}

func _resaltar_nodo(item: Dictionary, correcto: bool) -> void:
	var sprite = item["nodo"].get_child(0)
	if sprite is Sprite2D:
		if correcto:
			sprite.modulate = item["color"]
		else:
			sprite.modulate = Color(1, 0.2, 0.2)

func _resaltar_nodo_reset(item: Dictionary) -> void:
	var sprite = item["nodo"].get_child(0)
	if sprite is Sprite2D:
		sprite.modulate = Color(1, 1, 1, 1)
		
func _dibujar_linea(desde: Vector2, hasta: Vector2, color: Color) -> void:
	var linea = Line2D.new()
	linea.add_point(desde)
	linea.add_point(hasta)
	linea.width = 3.0
	linea.default_color = color
	$ZoomRoca.add_child(linea)
	lineas.append(linea)

func _flash_error() -> void:
	var overlay = ColorRect.new()
	overlay.color = Color(1, 0, 0, 0.3)
	overlay.size = Vector2(1152, 648)
	overlay.position = Vector2(-576, -324)
	$ZoomRoca.add_child(overlay)
	
	var tween = create_tween()
	tween.tween_property(overlay, "color:a", 0.0, 0.4)
	await tween.finished
	overlay.queue_free()
	
	# Reset
	seleccionados.clear()
	for item in nodos_simbolos:
		item["seleccionado"] = false
		_resaltar_nodo_reset(item)
	for linea in lineas:
		linea.queue_free()
	lineas.clear()


func _puzzle_completado() -> void:
	print("=== PUZZLE ROCA COMPLETADO ===")
	GameManager.puzzle_completado("puzzle_roca")
	_lanzar_luces()

func _lanzar_luces() -> void:
	var colores = [
		Color(0.4, 0.6, 1.0),
		Color(1.0, 0.85, 0.2),
		Color(0.2, 0.9, 0.4),
		Color(1.0, 0.25, 0.2),
		Color(1.0, 1.0, 1.0)
	]
	
	var canvas_luces = CanvasLayer.new()
	canvas_luces.layer = 100
	get_tree().current_scene.add_child(canvas_luces)
	
	var inicio_x = 326.0
	var separacion = 100.0
	var y_inicio = 500.0
	
	for i in range(5):
		# Luz principal
		var luz = ColorRect.new()
		luz.size = Vector2(60, 60)
		luz.color = colores[i]
		luz.position = Vector2(inicio_x + i * separacion, y_inicio)
		canvas_luces.add_child(luz)
		
		# Estela de luz (más pequeña y transparente)
		var estela = ColorRect.new()
		estela.size = Vector2(20, 80)
		estela.color = Color(colores[i].r, colores[i].g, colores[i].b, 0.3)
		estela.position = Vector2(inicio_x + i * separacion + 20, y_inicio + 40)
		canvas_luces.add_child(estela)
		
		var tween = create_tween()
		tween.set_parallel(true)
		tween.tween_property(luz, "position:y", -150.0, 2.5).set_delay(i * 0.15)
		tween.tween_property(luz, "modulate:a", 0.0, 2.5).set_delay(i * 0.15)
		tween.tween_property(estela, "position:y", -100.0, 2.5).set_delay(i * 0.15)
		tween.tween_property(estela, "modulate:a", 0.0, 2.5).set_delay(i * 0.15)
	
	await get_tree().create_timer(7.0).timeout
	canvas_luces.queue_free()
	_cerrar()

func _cerrar() -> void:
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	await tween.finished
	queue_free()
