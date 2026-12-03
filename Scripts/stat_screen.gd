extends VBoxContainer

var isActive: bool = false
var loadedPlayers : Array = []
var placing : Array[Color] = [Color(17.131, 15.793, 0.0, 0.847),Color(0.735, 0.735, 0.728, 0.765),Color(0.804, 0.296, 0.194, 0.863),Color(1.141, 0.582, 1.421, 0.749)]
func _ready() -> void:
	Actions.winnerOrder.connect(displayWinners)
	Actions.timeDisplay.connect(displayTime)
	Actions.timeDisplay.connect(createTimes)
	Actions.timeDisplay.connect(createPB)
	Actions.difficulty.connect(setDifficulty)
	setDifficulty(Global.difficulty)

func _process(delta: float) -> void:
	#if isActive and !Global.preview and Input.is_action_just_pressed("confirm"):
	if Global.statScreen and !Global.preview and Input.is_action_just_pressed("confirm"):
		$Complete.stop()
		Actions.statComplete.emit()
		
		#isActive = false
		Global.statScreen = false
		visible = false
		#owner.get_child(3).playMusic()
		
		
func setDifficulty(value:int):
	$DurationPanel/DurationContainer/Duration.text = "Difficulty: " + str(value) 
func displayTime(winnerTimes:Array):
	print(Global.time , "Timer")
	$TimePanel/TimeContainer/Time.text = "Time : " + Global.time
func createPB(winnerTime:Array):
	print("PB ",Global.PB[Global.difficulty-1][Global.globalRacewayIndex])
	if Global.PB[Global.difficulty-1][Global.globalRacewayIndex]:
		$DurationPanel/DurationContainer/PB.text = "Personal Best: " + str(Global.PB[Global.difficulty-1][Global.globalRacewayIndex])
func createTimes(winnerTimes:Array):
	clearTimes()
	for time in winnerTimes:
		var label : Label = Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.text = str(time)
		$PositionPanel/HBoxContainer/Times.add_child(label)
	
func displayWinners(winnerOrder:Array):
	clearWinner()
	var count : int = 0
	for player in winnerOrder:
		
		var label : Label = Label.new()
		label.add_theme_color_override("font_color",placing[count])
		
		
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.text = Global.loadedPlayers[player-1]
		$PositionPanel/HBoxContainer/Position/PositionLeaders.add_child(label)
		
		count += 1
	
			

		
func clearTimes():
	for child in $PositionPanel/HBoxContainer/Times.get_children():
		child.queue_free()
func clearWinner():
	for child in $PositionPanel/HBoxContainer/Position/PositionLeaders.get_children():
		child.queue_free()
	
		
