extends Node3D
var tween : Tween

@onready var characters : Array = [
	$GrapeMan,
	$Orangeman,
	$Bananaman,
	$Strawberry,
	$Blueberryman,
	$Pearman,
	$Cherryman,
	$Lemonman,
	$Appleman,
	$Peachman,
	$Watermelonman,
	$Starfruitman,
	$PineappleMan,
	$MangoMan,
	$CoconutMan,
	$Limeman
	]

func _ready() -> void:
	if Global.carryCharacter != 9:
		centerCamera()
	$Camera3D/AreaLight3D.light_energy = 0.0
	tween = create_tween()
	tween.tween_property($Camera3D/AreaLight3D,"light_energy", 3.669,0.5)
	
	
func _process(delta: float) -> void:
	if $"../Lore".introDone and !Global.gameStart and !Global.startMenu:
		if Input.is_action_just_pressed("trackLeft") or Input.is_action_just_pressed("stickL"):
			switchCharacter(-1)
		if Input.is_action_just_pressed("trackRight")or Input.is_action_just_pressed("stickR"):
			switchCharacter(1)
		
func switchCharacter(direction:int):
	
	Actions.characterSelectInput.emit()
	
	for character in characters:
		character.active = false
		character.track = 2
	
	Global.globalPlayerIndex = posmod(Global.globalPlayerIndex+direction, characters.size())
	characters[Global.globalPlayerIndex].active = true
	characters[Global.globalPlayerIndex].track = 1
	Actions.syncLip.emit()
	
	$Camera3D/AreaLight3D.light_energy = 0.0
	centerCamera()
	$"../Lore".charSelect = true
	
func centerCamera():
	if tween and tween.is_valid():
		tween.kill()
	tween = create_tween()

	
	var cameraTarget : Node3D = characters[Global.globalPlayerIndex]
	
	tween.tween_property($Camera3D,"global_position:x",cameraTarget.global_position.x,0.5)
	tween.tween_property($Camera3D/AreaLight3D,"light_energy", 3.669,0.5)
	
