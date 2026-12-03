extends Control


@export var joyArray : Array[Texture2D] = []
@onready var joystick: TextureRect = $container/joystick
@onready var timer: Timer = $container/Timer
@onready var label: Label = $container/Label
@export var checkBool : String = "preview"
@export var condition : bool = true
var tutorialToggle : bool = true


var joyInt: int = 0

@export var anchor_preset: Control.LayoutPreset = Control.PRESET_BOTTOM_RIGHT
@onready var container: VBoxContainer = $container

func _ready() -> void:
	if !Global.tutorial or (!checkBool == "preview" and Global.globalRacewayIndex < 2):
		container.visible = false
		timer.stop()
		return
	timer.timeout.connect(animate)
	container.set_anchors_and_offsets_preset(anchor_preset,0,16)

func animate():
	if !Global.tutorial or (!checkBool == "preview" and Global.globalRacewayIndex < 2 ):
		container.visible = false
		timer.stop()
		return		
		
	#if checkBool == "statScreen" and !statScreen:
		#return
	if Global.get(checkBool) == condition and tutorialToggle:
		joystick.texture = joyArray[joyInt]
		joyInt = (joyInt+1)%joyArray.size()
	else:
		container.visible = !container.visible
		timer.stop()

	
	
func _process(delta: float) -> void:
	if (Input.is_action_just_pressed("stickL") or Input.is_action_just_pressed("stickR") or Input.is_action_just_pressed("stickU")or Input.is_action_just_pressed("stickD")) and tutorialToggle:
		tutorialToggle = false
		


	
