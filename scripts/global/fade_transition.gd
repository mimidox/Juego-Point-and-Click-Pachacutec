extends CanvasLayer

@onready var overlay: ColorRect = $Overlay
@onready var anim: AnimationPlayer = $AnimationPlayer

# Señal que avisa cuando el fade terminó
signal transicion_completa

func fade_out_y_cambiar(ruta_escena: String) -> void:
	anim.play("fade_out")
	await anim.animation_finished
	get_tree().change_scene_to_file(ruta_escena)

func fade_in() -> void:
	anim.play("fade_in")
	await anim.animation_finished
	emit_signal("transicion_completa")
