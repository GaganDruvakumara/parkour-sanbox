extends pressurePlate

var activationWeight: float = 2.0

func getWeightOnPlate():
	var bodies: Array[Node3D] = getBodiesOnPlate()
	#print(bodies)
	var weight: float = 0.0
	for body in bodies:
		if body is RigidBody3D:
			weight += body.mass
		elif body is CharacterBody3D:
			weight += body.weight
	return weight
			

func getState():
	if getWeightOnPlate() >= activationWeight:
		return true
	return false
