extends Node3D

@export var PlayableCharacters : Array[PackedScene] = []
var runSpeed : float = 1.0

var player : Node3D
var loadedPlayers : Array = []
var playerInd : int = 9

func _ready() -> void:
	#for character in PlayableCharacters:
		#loadedPlayers.append(character.instantiate())
	
	player = get_child(0)
	playerInd = Global.globalPlayerIndex
	
	startingCharacter()
	
	#playerInd = get_tree().root.get_node("Main").playerIndex 
	
	
func _process(delta: float) -> void:
	if !Global.startMenu:
		if Input.is_action_just_pressed("playerLeft"):
			swap(-1)
		if Input.is_action_just_pressed("playerRight"):
			swap(1)

func startingCharacter():
	var playerInstantiated = PlayableCharacters[Global.globalPlayerIndex].instantiate()
	
	self.add_child(playerInstantiated)
	var newPlayer = get_child(1)
	playerInstantiated.set("active",true)
	
	Actions.syncLip.emit()
	
	newPlayer.track = 1
	newPlayer.minimum = Global.minimum
	newPlayer.runSpeed = player.runSpeed
	newPlayer.transform = player.transform
	if Global.globalPlayerIndex != Global.carryCharacter:
		Global.playerName = newPlayer.name
	
	player.queue_free()
	player = newPlayer
	

	
func swap(direction:int):
	var tempInd : int = posmod(playerInd+direction, PlayableCharacters.size())
	var playerInstantiated = PlayableCharacters[tempInd].instantiate()
	self.add_child(playerInstantiated)
	var newPlayer:Node3D = get_child(1)
	playerInstantiated.set("active",true)
	Actions.syncLip.emit()
	
	newPlayer.track = 1
	newPlayer.minimum = Global.minimum
	newPlayer.runSpeed = player.runSpeed
	newPlayer.transform = player.transform
	Global.loadedPlayers[0] = newPlayer.name
	Actions.updatePreview.emit()
	player.queue_free()
	player = newPlayer
	
	
	
	playerInd = tempInd
	Global.globalPlayerIndex =  tempInd
	
