extends Node2D

# Pantallas disponibles
enum Pantalla {ORILLA, ROCAS, CUEVA, LAGUNA}

var pantalla_actual = Pantalla.ORILLA
var pantallas = {
	Pantalla.ORILLA: "res://scenes/act1/orilla.tscn",
	Pantalla.ROCAS: "res://scenes/act1/rocas.tscn",
	Pantalla.CUEVA: "res://scenes/act1/cueva.tscn",
	Pantalla.LAGUNA: "res://scenes/act1/laguna.tscn"
}

var nodo_pantalla_actual = null

func _ready() -> void:
	cargar_pantalla(Pantalla.ORILLA)

func cargar_pantalla(pantalla: Pantalla) -> void:
	# Eliminar pantalla anterior
	if nodo_pantalla_actual != null:
		nodo_pantalla_actual.queue_free()
	
	# Cargar nueva pantalla
	var escena = load(pantallas[pantalla])
	nodo_pantalla_actual = escena.instantiate()
	add_child(nodo_pantalla_actual)
	pantalla_actual = pantalla
	
	# Conectar señales de navegación
	if nodo_pantalla_actual.has_signal("ir_a"):
		nodo_pantalla_actual.ir_a.connect(_on_ir_a)

func _on_ir_a(destino: String) -> void:
	match destino:
		"rocas":    cargar_pantalla(Pantalla.ROCAS)
		"cueva":    cargar_pantalla(Pantalla.CUEVA)
		"laguna":   cargar_pantalla(Pantalla.LAGUNA)
		"orilla":   cargar_pantalla(Pantalla.ORILLA)
