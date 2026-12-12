extends Control
var count : int = 3
@export var racewayNames: Array[String]


func _ready() -> void:
	Actions.updateBPM.connect(setBpm)
	$RacewayName.text = racewayNames[Global.globalRacewayIndex]
	countdownBegin()
	
	
func setBpm(value:float):
	$Timer.wait_time = 60.0 / value
	
func countdownBegin():
	Global.countdown = true
	$Timer.timeout.connect(updateLabel)
	
	
func updateLabel():
	if count > 0:
		$Label.text = str(count)
		count -= 1
	else:
		$Timer.stop()
		Actions.countdown.emit()
		Global.countdown = false
		queue_free()
