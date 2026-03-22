extends Node

var inventario: Array = []
var puzzles_completados: Array = []
var sync_actual: int = 0

# Referencia al HUD
var hud = null


func agregar_objeto(objeto: String) -> void:
	if not inventario.has(objeto):
		inventario.append(objeto)
		print("🎒 Inventario: ", inventario)
		if hud:
			hud.actualizar_inventario()

func puzzle_completado(puzzle_id: String) -> void:
	if not puzzles_completados.has(puzzle_id):
		puzzles_completados.append(puzzle_id)
		# Subir sync +25 por puzzle
		sync_actual = min(sync_actual + 25, 100)
		if hud:
			hud.actualizar_sync(sync_actual)

func tiene_objeto(objeto: String) -> bool:
	return inventario.has(objeto)

func registrar_hud(nodo_hud) -> void:
	hud = nodo_hud
	
	
