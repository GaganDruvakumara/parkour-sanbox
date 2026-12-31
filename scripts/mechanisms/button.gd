extends Node3D
class_name button

@onready var buttonBody: AnimatableBody3D = $buttonNode/button

var speed: float = 1.5
var toggleable: bool = true
var delayTicks: int = 20
var elapsedTicks: int = 0 
var pressed:bool = false

func _ready() -> void:
	buttonBody.interacted.connect(press)

func _physics_process(delta: float) -> void:
	var buttonPos: float = buttonBody.position.y
	if !toggleable && pressed && buttonPos <= 0.2200001:
		elapsedTicks += 1
		if elapsedTicks >= delayTicks:
			elapsedTicks = 0
			pressed = false
			
	if pressed:
		buttonPos = move_toward(buttonPos, 0.22, delta * speed)
	else:
		buttonPos = move_toward(buttonPos, 0.28, delta * speed)
	buttonBody.position.y = buttonPos

func press():
	if toggleable:
		pressed = !pressed
	else:
		pressed = true
