extends Node3D

@onready var buttonBody: AnimatableBody3D = $buttonNode/buttonBody

var speed: float = 2.0
var pressed:bool = false

func _physics_process(delta: float) -> void:
	var buttonPos: float = buttonBody.position.y
	if pressed:
		buttonPos = move_toward(buttonPos, 0.22, delta * speed)
	else:
		buttonPos = move_toward(buttonPos, 0.28, delta * speed)
	buttonBody.position.y = buttonPos
