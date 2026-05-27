extends "res://ui/menus/shop/item_popup.gd"

var upgrade_btn: Button

func _ready():
	# Use call_deferred to wait until the scene is fully built
	call_deferred("_setup_upgrade_button")

func _setup_upgrade_button():
	upgrade_btn = Button.new()
	upgrade_btn.text = "UPGRADE"
	upgrade_btn.rect_min_size = Vector2(0, 40)

	# --- ADD THIS TO MATCH COLORS ---
	# We grab the stylebox from the existing button
	var base_button = find_node("DiscardButton", true, false)
	if base_button:
		upgrade_btn.add_stylebox_override("normal", base_button.get_stylebox("normal").duplicate())
		upgrade_btn.add_stylebox_override("hover", base_button.get_stylebox("hover").duplicate())
		upgrade_btn.add_stylebox_override("pressed", base_button.get_stylebox("pressed").duplicate())
		upgrade_btn.add_font_override("font", base_button.get_font("font"))
	# --------------------------------

	upgrade_btn.connect("pressed", self, "_on_upgrade_pressed")
	
	# 2. Find the VBoxContainer dynamically (This avoids the "null instance" error)
	var vbox = find_node("VBoxContainer", true, false)
	
	if vbox:
		vbox.add_child(upgrade_btn)
		
		# 3. Move it above the DiscardButton
		var discard_btn = find_node("DiscardButton", true, false)
		if discard_btn:
			vbox.move_child(upgrade_btn, discard_btn.get_index())
	else:
		push_error("MOD ERROR: Could not find VBoxContainer in ItemPopup!")

func _on_upgrade_pressed():
	var path = "res://mods-unpacked/Testing-start/Upgrades/UpgradeMenu.tscn"
	var upgrade_menu_scene = load(path)
	
	
	if upgrade_menu_scene == null:
		push_error("CRITICAL: Godot cannot find the file at: " + path)
		return

	var upgrade_menu_instance = upgrade_menu_scene.instance()
	get_tree().root.add_child(upgrade_menu_instance)
	

	var container = upgrade_menu_instance.find_node("UpgradesContainer", true, false)
	
	if container and container.has_method("set_weapon_data"):
		container.set_weapon_data(_item_data)
	else:
		push_error("Could not find UpgradesContainer or script is missing on that node!")
	_on_CancelButton_pressed()
