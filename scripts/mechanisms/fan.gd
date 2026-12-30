extends Node3D

@onready var blades: Node3D = $blades

var speed: float = 10
var on: bool = true


func _physics_process(delta: float) -> void:
	var fanRotation: float = blades.rotation.z
	fanRotation -= speed * delta
	if fanRotation <= -360:
		fanRotation += 360
	blades.rotation.z = fanRotation
