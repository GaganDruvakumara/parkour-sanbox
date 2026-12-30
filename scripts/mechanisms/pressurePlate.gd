extends Node3D

@onready var plate: AnimatableBody3D = $plate
@onready var plateMesh: MeshInstance3D = $plate/MeshInstance3D
@onready var plateCollision: CollisionShape3D = $plate/CollisionShape3D
@onready var detector: Area3D = $detector

var pressed: bool = false
var plateSpeed: float = 0.1


func setHeight(height: float):
	var platePos: float = height / 2
	plateMesh.position.y = platePos
	plateCollision.position.y = platePos
	plateMesh.mesh.size.y = height
	plateCollision.shape.size.y = height

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	pressed = len(detector.get_overlapping_bodies()) > 2
	var plateHeight = plateMesh.mesh.size.y
	if pressed:
		plateHeight = move_toward(plateHeight, 0.07, plateSpeed * delta)
	else:
		plateHeight = move_toward(plateHeight, 0.12, plateSpeed * delta)
	setHeight(plateHeight)
		

func getState():
	return pressed;
