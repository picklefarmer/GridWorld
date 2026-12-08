extends Control



@export var direction : CompressedTexture2D
@onready var offButton : CompressedTexture2D = preload("res://Images/empty button.png")
@onready var button : TextureRect = $Container/Direction
@export var checkBool : String = ""
@export var condition : bool = true
@export var anchor_preset: Control.LayoutPreset = Control.PRESET_BOTTOM_RIGHT
@onready var container: VBoxContainer = $Container
@onready var label: Label = $Container/Label
@export var labelText: String = ""
@export var confirmTutorial : String = "confirm"
var blink : bool = false
var statScreen : bool = false
@export var previewScreen = false
var tutorialToggle : bool = true

func _ready() -> void:
	if !Global.tutorial  or (!Global.tutorialCamera and confirmTutorial == "SwapCamera") :
		container.visible = false
		return
	$Timer.timeout.connect(toggle)
	Actions.startStat.connect(checkStatVisible)
	#Actions.statComplete.connect(checkStatVisible)
	container.set_anchors_and_offsets_preset(anchor_preset,0,16)
	label.text = labelText


func _process(delta: float) -> void:
	if owner and (checkBool == "statScreen"):
		
		await owner.ready
	
	if Input.is_action_just_pressed(confirmTutorial) and tutorialToggle:
		if confirmTutorial == "SwapCamera":
			Global.tutorialCamera = false
		print(confirmTutorial,tutorialToggle, "confirm Toggle")
		tutorialToggle = false
		
func checkStatVisible():
	statScreen = !statScreen
	#$Timer.start()
	
func toggle():
	if !Global.tutorial :
		container.visible = false
		$Timer.stop()
		return		
		
	#if condition == true and checkBool == "statScreen" and !statScreen:
		#
		#return
		
	if Global.get(checkBool) == condition and tutorialToggle:
		
		if blink:
			button.texture = direction
		else:
			button.texture = offButton
			
		blink = !blink
	else:
		print(" else statement")
		container.visible = false
		$Timer.stop()
