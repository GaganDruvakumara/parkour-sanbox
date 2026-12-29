extends Node3D

@onready var slider: AnimatableBody3D = $doorSlider
@onready var sliderMesh: MeshInstance3D = $doorSlider/MeshInstance3D
@onready var sliderCollision: CollisionShape3D = $doorSlider/CollisionShape3D

const doorSpeed: float = 5
var open: bool = false
var isStatic: bool = false


func setHeight(height: float):
	height = clamp(height, 0, 2.8)
	slider.position.y = height
	
	sliderMesh.mesh.size.y = 2.9 - height
	sliderMesh.position.y = sliderMesh.mesh.size.y / 2
	
	sliderCollision.shape.size.y = 2.8 - height
	sliderCollision.position.y = sliderCollision.shape.size.y / 2

func _ready() -> void:
	setHeight(0)


func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	if !isStatic:
		var height: float = slider.position.y
		if open:
			height = move_toward(height, 2.8, delta * doorSpeed)
		else:
			height = move_toward(height, 0, delta * doorSpeed)
		if slider.position.y != height:
			setHeight(height)

func setOpenState(state):
	if state:
		open = true
	else:
		open = false
		
