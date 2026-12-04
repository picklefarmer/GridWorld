extends SpringBoneSimulator3D


#@onready var audio_stream_player : AudioStreamPlayer = $"../AudioStreamPlayer"

var record_bus_index : int
#var record_effect: AudioEffectRecord
var spectrum_analyzer: AudioEffectSpectrumAnalyzerInstance
@export var bone_name: String = "Bone"
var bone_idx: int

@export var MIN_DB: int = 82
@export var minimum = 0.05
@export var multiplier : float = 0.25
@export var deltav : float = 1.0
@export var stride : float = 1.0
@export var isLeg : bool = false
@export var bus : String = "recording"
@export var track : int = 1
var dance : bool = false
#@export var runSpeed : float = 0.074

var runSpeed : float = 1.0
var skeleton : Skeleton3D
var canMove : bool = true
func _ready() -> void:
	
	dance = owner.dance
	if owner.track:
		track = owner.track
		bus = "track"+str(owner.track)
	else:
		Actions.updateMin.connect(updateMinimum)
	#process_mode = Node.PROCESS_MODE_ALWAYS
	Actions.syncLip.connect(rebus)
	skeleton = get_parent() as Skeleton3D
	bone_idx = skeleton.find_bone(bone_name)
	minimum = owner.minimum
	runSpeed = owner.runSpeed
	
	if !owner.active:
		record_bus_index = AudioServer.get_bus_index(bus)
		spectrum_analyzer = AudioServer.get_bus_effect_instance(record_bus_index,0)
	
	

func _physics_process(delta: float) -> void:
	
	
	var volume_mag = spectrum_analyzer.get_magnitude_for_frequency_range(350.0,3000.0,AudioEffectSpectrumAnalyzerInstance.MAGNITUDE_AVERAGE).length()
	volume_mag = clamp((MIN_DB + linear_to_db(volume_mag))/MIN_DB,0,1)
	if track == 1 and isLeg and canMove:
		
		Actions.updateVol.emit(volume_mag)
	
	if volume_mag > minimum:
		if canMove:
			
			if !dance:
				stride *= -1.0
			var global_force_vector : Vector3 = Vector3(0,0,volume_mag *multiplier*stride)
			var path3dVector : Vector3 = owner.get_parent().global_transform.basis * global_force_vector
			var skeleton: Skeleton3D = get_parent() as Skeleton3D
			var rotVector : Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose(bone_idx)
			var localForce : Vector3 = rotVector.basis.inverse() * path3dVector
			external_force = localForce
			#alreadyUp = volume_mag
			if isLeg : 
				if track == 1:
					
					Actions.floatMic.emit(volume_mag*50*runSpeed,delta)
				else:
					Actions.goForward.emit((volume_mag*50)*runSpeed,track)
			canMove = false
	else:
		canMove = true
		external_force = Vector3(0,0,0)
		

func updateMinimum(value:float):
	minimum = value
		
func rebus():
	if owner.active:
		track = 1
		#print("rebus")
		bus = "recording"
		record_bus_index = AudioServer.get_bus_index("recording")
		spectrum_analyzer = AudioServer.get_bus_effect_instance(record_bus_index,0) as AudioEffectSpectrumAnalyzerInstance
	elif !Global.gameStart:
		track = 2
		bus =  "track2"
		record_bus_index = AudioServer.get_bus_index(bus)
		spectrum_analyzer = AudioServer.get_bus_effect_instance(record_bus_index,0)
		#print(track,spectrum_analyzer)
