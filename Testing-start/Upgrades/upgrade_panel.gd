extends Control

onready var display_container = self
func _ready():
	pass

func set_weapon_data(weapon_data):
	var weapon_id = weapon_data.my_id # returns weapon_stick_1 
	var parts = weapon_id.split("_")
	# Ensure this matches exactly: res://mods-unpacked/Testing-start/Upgrades/panels/stick/stick_upgrade.tscn
	var panel_path = "res://mods-unpacked/Testing-start/Upgrades/panels/" + parts[1] + "/" + parts[1] + "_upgrade.tscn"

	print("DEBUG: Looking for panel at: ", panel_path)

	var file = File.new()
	if file.file_exists(panel_path):
		print("DEBUG: File found! Proceeding to instance.")

		for child in get_children():
			# Only remove the actual weapon panels
			if child.name.find("upgrade") != -1:
				child.queue_free()
			
		var panel_scene = load(panel_path).instance()
		panel_scene.rect_min_size = Vector2(0, 0)
		display_container.add_child(panel_scene)

		panel_scene.set_anchors_and_margins_preset(Control.PRESET_WIDE)
		print("DEBUG: Panel added successfully.")
	else:
		print("ERROR: File NOT found at: ", panel_path)
		
		
func _input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().set_input_as_handled()

		owner.queue_free()
