extends AnimatableBody3D

signal interacted

func interact():
	interacted.emit()
