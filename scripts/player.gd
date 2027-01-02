extends CharacterBody3D

@onready var head: Node3D = $head
@onready var interactRay: RayCast3D = $head/Camera3D/RayCast3D
@onready var interactLabel: Label = $"../HUD/interactText"
@onready var chargeBar: ProgressBar = $"../HUD/ProgressBar"
@onready var controlsLabel: Label = $"../HUD/controlsLabel"
@onready var playerCollision: CollisionShape3D = $CollisionShape3D
@onready var playerMesh: MeshInstance3D = $MeshInstance3D


const jumpVel: float = 4.5
const sensConstant: float = -0.02
const holdingRayStrength: float = 10
const maxChargeTime: float = 0.75
const chargeStrengthConst: float = 15
const heightCrouch: float = 1.4
const heightStand: float = 1.8
const mass: int = 65
var speed: float = 5.0
var sens: float = 0.25 * sensConstant
var pitch: float = 0
var charging: bool = false
var chargeTime: float = 0
var heldObject: RigidBody3D = null
var holdingRayRange: float = 2.0
var forceApplied: Vector3 = Vector3(0,0,0)


func setPlayerHeight(height: float):
	playerCollision.shape.height = height
	playerCollision.position.y = height / 2
	playerMesh.mesh.height = height
	playerMesh.position.y = height / 2
	head.position.y = height - 0.3


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jumpVel

	if Input.is_action_pressed("sprint"):
		speed = 8
	else:
		speed = 5.0
	
	var newHeight: float = 1.8
	if Input.is_action_pressed("crouch"):
		newHeight = move_toward(playerCollision.shape.height, heightCrouch, 0.1)
	else:
		newHeight = move_toward(playerCollision.shape.height, heightStand, 0.1)
	setPlayerHeight(newHeight)
	
	var input_dir := Input.get_vector("moveLeft", "moveRight", "moveForward", "moveBack")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed*.1)
		velocity.z = move_toward(velocity.z, 0, speed*.1)
		
	if interactRay.is_colliding() && !heldObject:
		var obj = interactRay.get_collider()
		if obj.is_in_group("interactable"):
			interactLabel.text = "Press [E] to interact with " + interactRay.get_collider().name
		elif obj.is_in_group("holdable"):
			interactLabel.text = "Press [E] to hold " + interactRay.get_collider().name
	else:
		interactLabel.text = ""
	if heldObject:
		interactLabel.text = "Hold [F] to throw " + heldObject.name
		
	if heldObject:
		var targetPos: Vector3 = head.to_global(Vector3(0,0,-holdingRayRange))
		var targetDist: Vector3 = (targetPos - heldObject.global_position) * holdingRayStrength
		var dampening: Vector3 = -heldObject.linear_velocity * targetDist * 0.5
		var gravityComp: Vector3 = -heldObject.get_gravity()
		heldObject.apply_force(targetDist + dampening + gravityComp)
		
	if charging:
		chargeTime += delta
		chargeTime = clamp(chargeTime, 0, maxChargeTime)
	elif chargeBar.value:
		chargeTime = move_toward(chargeTime, 0, 0.08)
	chargeBar.value = (chargeTime / maxChargeTime) * 100
	chargeBar.visible = (chargeTime / maxChargeTime) > 0
	
	var acceleration: Vector3 = forceApplied / mass
	velocity += acceleration * delta

	$"../World/door".open = $"../World/buttonPedastol".pressed || $"../World/pressurePlateWeighted".pressed
	move_and_slide()
		
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("leftClick"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var relative = event.relative
		pitch += relative.y * sens
		pitch = clamp(pitch, deg_to_rad(-90), deg_to_rad(90))
		head.rotation.x = pitch
		rotate_y(relative.x * sens)
	if event.is_action_pressed("interact"):
		var obj = interactRay.get_collider()
		if obj:
			if obj.is_in_group("interactable"):
				obj.interact()
			elif(!heldObject && obj.is_in_group("holdable")):
				if interactRay.is_colliding():
					heldObject = obj
					print("Now holding " + str(obj.name))
		else:
			heldObject = null
			charging = false
	
	if event.is_action("throw") && heldObject:
		charging = event.is_pressed()
		if !charging:
			var chargeStrength: float = (chargeTime/maxChargeTime) * chargeStrengthConst
			heldObject.apply_central_impulse(-head.global_transform.basis.z.normalized() * chargeStrength)
			heldObject = null
		
	if event.is_action_pressed("scrollDown"):
		holdingRayRange -= 0.1
		holdingRayRange = clamp(holdingRayRange, 1, 5)
	if event.is_action_pressed("scrollUp"):
		holdingRayRange += 0.1
		holdingRayRange = clamp(holdingRayRange, 1, 5)
	if event.is_action_pressed("showControls"):
		controlsLabel.visible = !controlsLabel.visible
