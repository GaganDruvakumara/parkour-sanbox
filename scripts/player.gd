extends CharacterBody3D

@onready var head: Node3D = $head
@onready var interactRay: RayCast3D = $head/Camera3D/RayCast3D
@onready var interactLabel: Label = $"../HUD/interactText"


const JUMP_VELOCITY: float = 4.5
const sensConstant: float = -0.02
const holdingRayStrength: float = 2
const holdingRayRange: float = 2.0
var speed: float = 5.0
var sens: float = 0.25 * sensConstant
var pitch: float = 0
var holding: RigidBody3D = null


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("moveLeft", "moveRight", "moveForward", "moveBack")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed*.25)
		velocity.z = move_toward(velocity.z, 0, speed*.25)
		
	if interactRay.is_colliding() && !holding && interactRay.get_collider() is RigidBody3D:
		interactLabel.text = "Press E to interact with " + interactRay.get_collider().name
	else:
		interactLabel.text = ""
		
	if holding:
		var headDir: Vector3 = -global_transform.basis.z.normalized()
		var targetPos: Vector3 = head.global_position + headDir * holdingRayRange
		holding.linear_velocity = (targetPos - holding.global_position) * holdingRayStrength
	
	move_and_slide()
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event.is_action_pressed("leftClick"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("sprint"):
		speed = 10.0
	if event.is_action_released("sprint"):
		speed = 5.0
		
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var relative = event.relative
		pitch += relative.y * sens
		pitch = clamp(pitch, -1.5, 1.5)
		head.rotation.x = pitch
		rotate_y(relative.x * sens)
	if event.is_action_pressed("interact"):
		var obj = interactRay.get_collider()
		if(!holding && obj is RigidBody3D):
			if interactRay.is_colliding():
				holding = obj
				print("Now holding " + str(obj.name))
		else:
			holding = null
			print("not holding")
		
