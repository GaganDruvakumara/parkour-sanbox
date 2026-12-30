extends Node3D
class_name pressurePlate

@onready var plate: AnimatableBody3D = $plate
@onready var plateMesh: MeshInstance3D = $plate/MeshInstance3D
@onready var plateCollision: CollisionShape3D = $plate/CollisionShape3D
@onready var detector: Area3D = $detector

var pressed: bool = false
var plateSpeed: float = 0.2


func setHeight(height: float):
	var platePos: float = height / 2
	plateMesh.position.y = platePos
	plateCollision.position.y = platePos
	plateMesh.mesh.size.y = height
	plateCollision.shape.size.y = height


func _physics_process(delta: float) -> void:
	pressed = getState()
	var plateHeight = plateMesh.mesh.size.y
	if pressed:
		plateHeight = move_toward(plateHeight, 0.07, plateSpeed * delta)
	else:
		plateHeight = move_toward(plateHeight, 0.12, plateSpeed * delta)
	setHeight(plateHeight)
		
func getBodiesOnPlate():
	var bodies: Array[Node3D] = detector.get_overlapping_bodies()
	bodies = bodies.slice(2)
	var oldLen: int
	var newLen: int = len(bodies)
	while(oldLen != newLen):
		oldLen = len(bodies)
		for body in bodies.duplicate():
			if body is RigidBody3D:
				var bodyCollisions = body.get_colliding_bodies()
				if len(bodyCollisions):
					for collidingBody in bodyCollisions:
						if (collidingBody is RigidBody3D or collidingBody is CharacterBody3D) && collidingBody not in bodies:
							bodies.append(collidingBody)
		newLen = len(bodies)
	return bodies

func getState():
	return (len(getBodiesOnPlate) > 0);
