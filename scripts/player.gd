extends CharacterBody3D

@onready var head: Node3D = $head
@onready var interactRay: RayCast3D = $head/Camera3D/RayCast3D
@onready var interactLabel: Label = $"../HUD/interactText"


const JUMP_VELOCITY: float = 4.5
const sensConstant: float = -0.02
const holdingRayStrength: float = 2
const holdingRayRange: float = 2.0
const maxChargeTime: float = 2
const chargeStrengthConst: float = 10
var speed: float = 5.0
var sens: float = 0.25 * sensConstant
var pitch: float = 0
var charging: bool = false
var chargeTime: float = 0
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
		interactLabel.text = "Press [E] to interact with " + interactRay.get_collider().name
	else:
		interactLabel.text = ""
		
	if holding:
		var targetPos: Vector3 = head.to_global(Vector3(0,0,-holdingRayRange))
		holding.linear_velocity = (targetPos - holding.global_position) * holdingRayStrength
		
	if charging:
		chargeTime += delta
		chargeTime = clamp(chargeTime, 0, maxChargeTime)
	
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
		pitch = clamp(pitch, deg_to_rad(-90), deg_to_rad(90))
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
	
	if event.is_action_pressed("throw") && holding:
		charging = true
	if event.is_action_released("throw") && holding:
		charging = false
		var chargeStrength: float = (chargeTime/maxChargeTime) * chargeStrengthConst
		holding.apply_central_impulse(-head.global_transform.basis.z.normalized() * chargeStrength)
		holding = null
		
