extends Area3D


func _ready() -> void:
	body_entered.connect(checkFinish)
	
	
func checkFinish(body):
	print(" body entered ", body)
	
	if body.is_in_group("finish"):
		print("body ", body)
		#set_deferred("monitoring", false)
		Actions.finishLap.emit(owner.track)
