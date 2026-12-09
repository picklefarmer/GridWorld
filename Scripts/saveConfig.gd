class_name SaveData

extends Resource

@export var difficulty : int = 6
@export var volume : float = 0.6
@export var mic : String = "Default"
@export var tutorial : bool = true
@export var PB: Array[Array]
@export var minimum : float = 0.05


func _init() -> void:
	
	for i in PB:
		i.clear()
	PB = [[],[],[],[],[],[],[],[],[],[],[]]
