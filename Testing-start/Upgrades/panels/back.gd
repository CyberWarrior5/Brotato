extends Button

func _ready():
	connect("pressed", self, "_on_back_pressed")

func _on_back_pressed():
	owner.queue_free()

