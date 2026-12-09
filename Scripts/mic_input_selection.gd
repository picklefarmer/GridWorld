extends VBoxContainer

var startToggle : bool = false
var micArray : Array = []
var micOptionpath = "res://Scenes/mic_button.tscn"
@onready var micOptionButton : PackedScene = load(micOptionpath)
@onready var tutorial: CheckButton = $Tutorial/CheckButton
@onready var menu_button: MenuButton = $MenuButton
var MenuOptionHover : bool = false
func _ready():
	loadSave()
	$HSlider.value_changed.connect(updateMinimum)
	$HSlider2.value_changed.connect(difficultyUpdate)
	$HSlider3.value_changed.connect(volumeMain)
	var resetSave := menu_button.get_popup()
	resetSave.id_pressed.connect(saveReset)
	tutorial.toggled.connect(tutorialUpdate)
	for i in AudioServer.get_input_device_list():
		createButton(i)
		
func saveReset(value:int):	
	MenuOptionHover = true
	if !value:
		print("Delete Save")
		SaveManager.deleteSave()
		SaveManager.data._init()
		SaveManager.loadCfg()
		Global.initPB()
		loadSave()
	MenuOptionHover = false
		
func loadSave():
	if SaveManager.data.minimum:
		updateMinimum(SaveManager.data.minimum)
		$HSlider.value = SaveManager.data.minimum
	if SaveManager.data.difficulty:
		difficultyUpdate(SaveManager.data.difficulty)
		$HSlider2.value = SaveManager.data.difficulty
	if SaveManager.data.volume:
		volumeMain(SaveManager.data.volume)
		$HSlider3.value = SaveManager.data.volume
	if SaveManager.data.mic:
		assignMic(SaveManager.data.mic)
	if SaveManager.data.get("tutorial") != null:
		tutorialUpdate(SaveManager.data.tutorial)
		
		
			
func _process(delta: float) -> void:
	#if !$"../../../Lore/StatScreen".isActive and Input.is_action_just_pressed("startButton"):
	if !Global.statScreen and !MenuOptionHover and Input.is_action_just_pressed("startButton"):
		startToggle = !startToggle
		$"../..".visible = startToggle
		
		Global.startMenu = startToggle
		
		if startToggle:
			
			grab_focus()
			var defaultMic : OptionButton = get_child(9) 
			defaultMic.grab_focus()
		else:
			release_focus()
func volumeMain(value:float):
	$Volume.text = "Volume: " + str(int(value*10))
	AudioServer.set_bus_volume_linear(0,value)
	SaveManager.data.volume = value
	SaveManager.save_game()
	
func difficultyUpdate(value:int):	
	$Difficulty.text = "Difficulty: " + str(value)
	Global.difficulty = value
	SaveManager.data.difficulty = value
	SaveManager.save_game()
	Actions.difficulty.emit(value)
	
func updateMinimum(value:float):
	$Label.text = "Mic Sensitivity: " + str(value)
	
	#if $"../../../".get_child_count() == 4:
		#$"../../../".get_child(3).get_node("Track 2 streamer").minimum = value
	$HSlider.value = value
	Global.minimum = value
	Actions.updateMin.emit(value)
	SaveManager.data.minimum = value
	SaveManager.save_game()
			
func createButton(device:String):
	
	var button : OptionButton = micOptionButton.instantiate()
	button.text = device
	button.pressed.connect(assignMic.bind(device))
	add_child(button)
	
	#micArray.append(button)
	
func assignMic(device:String):
	#print(device)
	$MicSelect.text = "Mic Select: " + device
	SaveManager.data.mic = device
	SaveManager.save_game()
	AudioServer.set_input_device(device)
	#startToggle = !startToggle
	#$"../..".visible = startToggle
	#Global.startMenu = startToggle
	release_focus()

func tutorialUpdate(value:bool):
	print(value, " tutorial toggle")
	Global.tutorial = value
	tutorial.button_pressed = value
	SaveManager.data.tutorial = value
	SaveManager.save_game()
	
