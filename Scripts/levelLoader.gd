extends Node3D

@export var minimum : float = 0.05
@export var startingTrack : PackedScene
@export var Raceways : Array[PackedScene] = []
@export var Vitamen: Array[PackedScene]= []
@onready var countdown : PackedScene = preload("res://Scenes/countdown.tscn")
@onready var endScreen : PackedScene = preload("res://Scenes/end_screen.tscn")
@onready var flythroughScene : PackedScene = preload("res://Scenes/flythrough.tscn")
var flythroughInstantiated : Node3D
var _Vitamen : Array
var loadedPlayers : Array = []
var raceWayInd : int = 0
var currentRaceway:Node3D
var intro = true
var initialTrack :bool = true
var flythroughToggle : bool = false
var oldWorldEnvironment : WorldEnvironment
#var charactersRandomized : bool = true
#var playerIndex : int = 0

func _ready() -> void:
	minimum = Global.minimum
	Actions.resetMic.connect(resetMicFunc)
	Actions.changeLevel.connect(swap)
	Actions.endGame.connect(endGame)
	startingTrack = Raceways[0]
	Global.globalRacewaySize = Raceways.size()
	_Vitamen = Vitamen.duplicate()
	
	
	
func _process(delta: float) -> void:
	#if !Global.preview and Global.gameStart and !Global.startMenu and !$Lore/StatScreen.isActive and !Global.countdown and !Global.revolveCamera:

	if !Global.preview and Global.gameStart and !Global.startMenu and !Global.statScreen and !Global.countdown and !Global.revolveCamera:
		if Input.is_action_just_pressed("trackLeft"):
			
			swap(1)
			Actions.startStat.emit()
		
		if Input.is_action_just_pressed("trackRight"):
			swap(-1)
			Actions.startStat.emit()
	#if $Lore/StatScreen.isActive:	
	if Global.statScreen:
		if Input.is_action_just_pressed("previewTrack"):
			if Global.globalRacewayIndex +1 < Raceways.size():
				
				flythrough()
			
		

	
func resetMicFunc():
	#print(currentRaceway.get_node("Microphone"))
	#currentRaceway.get_node("Microphone").stop()
	#currentRaceway.get_node("Microphone").play()
	#print("resetMicFunc")
	#
	#print(currentRaceway.get_node("Microphone"),"raceway instance")
	currentRaceway.get_node("Microphone").stop()
	await get_tree().create_timer(0.15).timeout
	currentRaceway.get_node("Microphone").play()
	#print(currentRaceway.get_node("Microphone").playing,"raceway instance")

func startGame():
	var countdownBegin = countdown.instantiate()
	Vitamen.erase(Vitamen[Global.globalPlayerIndex])
	add_child(startingTrack.instantiate())
	currentRaceway = get_child(3)
	currentRaceway.pauseMusic()
	assignRandomCharacters(currentRaceway)
	
	
	
	Global.loadedPlayers.insert(0,Global.playerName)
	Actions.updatePreview.emit()
	Actions.resetColors.emit()
	add_child(countdownBegin)
	await Actions.countdown
	#charactersRandomized = false
	#resetPlayerPosition(currentRaceway)
	#charactersRandomized = true
	currentRaceway.playMusic()
	Actions.resetMic.emit()
	Actions.timerStart.emit()
	
	
func endGame():
	
	currentRaceway.queue_free()
	add_child(endScreen.instantiate())
	
	
	
	
	
	
func assignRandomCharacters(raceway:Node3D):
	Global.loadedPlayers.clear()
	var trackIdx :int = 2
	for v in getTracks(raceway):
		createCharacter(v,trackIdx)
		trackIdx = trackIdx + 1
	Vitamen = _Vitamen.duplicate()
	
func getTracks(raceway:Node3D):
	#currentRaceway = get_child(2)
	#var includePlayer : int = 1
	#if charactersRandomized:
		#includePlayer = 2
	var base = raceway.get_node("Path3D2")
	var tracks : Array =[]
	for i in range(2,5):
		print(i ,"idx of track ")
		tracks.append( base.get_node("track"+str(i)))
	return tracks
		
func createCharacter(track:PathFollow3D,trackIdx:int):
	var rnd_idx = randi() % Vitamen.size()
	var oldOpp : Node3D = track.get_child(0)
	var opponent : Node3D = Vitamen[rnd_idx].instantiate()
	Vitamen.erase(Vitamen[rnd_idx])
	
	Global.loadedPlayers.append(opponent.name)
	
	opponent.transform = oldOpp.transform
	opponent.minimum = oldOpp.minimum
	opponent.runSpeed = oldOpp.runSpeed
	opponent.track = trackIdx
	track.add_child(opponent)
	track.move_child(opponent,1)
	oldOpp.queue_free()

func resetPlayerPosition(raceway):
	for player in getTracks(raceway):
		player.progress_ratio = raceway.startingOffset
		
func swap(direction:int):
	
	if Global.isFinished[0]:
		Actions.previewOff.emit()
		await Actions.startStat
	
	var countdownBegin = countdown.instantiate()
	
	
	
	#raceWayInd = posmod(raceWayInd+direction, Raceways.size())
	#Global.globalRacewayIndex = raceWayInd
	currentRaceway = get_child(3)
	##print(raceWayInd)
	#var racewayInstance = Raceways[raceWayInd].instantiate()
	#
	
	
	
	#self.add_child(racewayInstance)
	#Actions.pauseProcess.emit()
	#racewayInstance.pauseMusic()
	Actions.timerStop.emit()
	currentRaceway.pauseMusic()
	
	$Lore/StatScreen.visible = true
	#$Lore/StatScreen.isActive = true
	Global.statScreen = true
	$Lore/StatScreen/Complete.play()
	
	Actions.winnerOrder.emit(Global.winners.duplicate())
	Actions.timeDisplay.emit(Global.winnerTime.duplicate())
	Actions.updateStanding.emit(Global.winners.duplicate())
	
	
	Actions.syncLip.emit()



	
	await Actions.statComplete
	if is_instance_valid(flythroughInstantiated):
		print("bug blasted")
		await flythroughInstantiated.tree_exited
	if direction == 0:
		Actions.endGame.emit()
		return
	racewayChange(direction)
	add_child(countdownBegin)
	await Actions.countdown
	
	
	resetIsFinished()
	Actions.playProcess.emit()
	Actions.resetColors.emit()
	currentRaceway.playMusic()
	Actions.timerStart.emit()
	
	#resetMicFunc()
	
	
func flythrough():
	if !flythroughToggle:
		oldWorldEnvironment = currentRaceway.get_node("WorldEnvironment")
		currentRaceway.remove_child(oldWorldEnvironment)
		$Lore/StatScreen/Complete.stop()
		Global.preview = true
		Actions.previewOff.emit()
		$Lore/StatScreen.visible = false
		currentRaceway.visible = false
		Actions.toggleWinLabel.emit()
		flythroughInstantiated = flythroughScene.instantiate()
		add_child(flythroughInstantiated)
		Actions.pauseProcess.emit()
		flythroughToggle = true
	else:
		Global.preview = false
		$Lore/StatScreen.visible = true
		if is_instance_valid(flythroughInstantiated):
			flythroughInstantiated.queue_free()
		currentRaceway.visible = true
		Actions.playProcess.emit()
		Actions.previewOn.emit()
		Actions.toggleWinLabel.emit()
		currentRaceway.main.make_current()
		currentRaceway.add_child(oldWorldEnvironment)
		flythroughToggle = false
		
		
func resetIsFinished():
	var count = 0
	for i in Global.isFinished:
		Global.isFinished[count] = false
		count += 1
	Global.revolveCamera = false
		
	
func racewayChange(direction:int):
	raceWayInd = posmod(raceWayInd+direction, Raceways.size())
	Global.globalRacewayIndex = raceWayInd
	currentRaceway = get_child(3)
	#print(raceWayInd)
	var racewayInstance = Raceways[raceWayInd].instantiate()
	self.add_child(racewayInstance)
	Actions.pauseProcess.emit()
	racewayInstance.pauseMusic()
	currentRaceway.queue_free()
	
	currentRaceway = racewayInstance
	Vitamen.erase(Vitamen[Global.globalPlayerIndex])
	assignRandomCharacters(currentRaceway)
	Global.loadedPlayers.insert(0,Global.playerName)
	Actions.updatePreview.emit()
	
	Global.winners.clear()
	Global.winnerTime.clear()
