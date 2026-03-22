extends Node
@onready var simbolo1: Sprite2D = $GrialSprite

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mouse_entered() -> void:
	if not fue_activado:
		simbolo1.texture = tex_brillo
		anim_player.play("")
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
