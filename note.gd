extends Area2D

signal missed

var lane := 0
var speed := 300.0 #pixels per second, set by midi_main.gd
var miss_y := 640.0 #past this point note counts as mist wow, mist like water


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.y += speed * delta
	if position.y > miss_y:
		missed.emit()
		queue_free()
