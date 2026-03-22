extends CanvasLayer

@onready var sync_label: Label = $TopBar/TopContenido/SyncLabel
@onready var sync_bar: ProgressBar = $TopBar/TopContenido/SyncBar
@onready var slot_grial: TextureRect = $TopBar/TopContenido/Inventario/SlotGrial
@onready var slot_macana: TextureRect = $TopBar/TopContenido/Inventario/SlotMacana
@onready var slot_quipu: TextureRect = $TopBar/TopContenido/Inventario/SlotQuipu
@onready var scene_label: Label = $BottomBar/BottomContenido/Fila1/SceneLabel
@onready var npc_label: Label = $BottomBar/BottomContenido/Fila1/NPCLabel
@onready var objetivo_label: Label = $BottomBar/BottomContenido/ObjetivoLabel

var colores_sync = {
	0:   Color(0.7, 0.7, 0.7),
	25:  Color(1.0, 0.9, 0.3),
	50:  Color(1.0, 0.6, 0.1),
	75:  Color(1.0, 0.8, 0.0),
	100: Color(1.0, 0.7, 0.0)
}

func _ready() -> void:
	actualizar_sync(0)
	ocultar_npc()

func actualizar_sync(valor: int) -> void:
	sync_bar.value = valor
	sync_label.text = "Sync: " + str(valor) + "%"
	var color = colores_sync[0]
	if valor >= 100:
		color = colores_sync[100]
	elif valor >= 75:
		color = colores_sync[75]
	elif valor >= 50:
		color = colores_sync[50]
	elif valor >= 25:
		color = colores_sync[25]
	sync_label.add_theme_color_override("font_color", color)

func actualizar_inventario() -> void:
	if GameManager.tiene_objeto("grial_de_la_vida"):
		slot_grial.modulate.a = 1.0
	if GameManager.tiene_objeto("macana"):
		slot_macana.modulate.a = 1.0
	if GameManager.tiene_objeto("quipu"):
		slot_quipu.modulate.a = 1.0

func set_escena(texto: String) -> void:
	scene_label.text = texto

func set_objetivo(texto: String) -> void:
	objetivo_label.text = "Objetivo: " + texto

func mostrar_npc(nombre: String) -> void:
	npc_label.text = "Hablando con: " + nombre
	npc_label.visible = true

func ocultar_npc() -> void:
	npc_label.visible = false
