extends Label

onready var gear_label = self

# Called when the node enters the scene tree for the first time.
func _ready():
	gear_label.text = "Upgrade Gears: " + str(ModGlobals.get_gears())

func _process(delta):
	gear_label.text = "Upgrade Gears: " + str(ModGlobals.get_gears())


