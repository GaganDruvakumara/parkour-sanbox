extends pressurePlate

var activationWeight: float = 20.0

func getState():
	print(getBodiesOnPlate())
	return false
