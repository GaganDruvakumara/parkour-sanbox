extends Node3D

@onready var blades: Node3D = $blades
@onready var airflow: Area3D = $airflow
@onready var airflowCollision: CollisionShape3D = $airflow/CollisionShape3D

var speed: float = 10
var strength: float = 5.0
var playerStrengthMultiplier: float = 500
var on: bool = true


func _ready() -> void:
	airflow.body_exited.connect(bodyExited)
	setRange(5)

func _physics_process(delta: float) -> void:
	var fanRotation: float = blades.rotation.z
	fanRotation -= speed * delta
	if fanRotation <= -360:
		fanRotation += 360
	blades.rotation.z = fanRotation
	
	var bodies: Array[Node3D] = airflow.get_overlapping_bodies()
	if bodies:
		for body in bodies:
			if body is RigidBody3D:
				body.apply_force(Vector3(0,0,1) * strength)
			elif body is CharacterBody3D:
				body.forceApplied = Vector3(0,0,1) * strength * playerStrengthMultiplier

func setRange(fanRange: float):
	airflowCollision.shape.size.z = fanRange
	airflowCollision.position.z = fanRange / 2
	
func bodyExited(body: Node3D):
	if body is CharacterBody3D:
		body.forceApplied = Vector3(0,0,0)
