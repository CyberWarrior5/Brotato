extends Node

onready var handle_button = $TextureRect/Button
onready var tip_button = $TextureRect/Button2
onready var core_button = $TextureRect/Button3

onready var marker_core = $TextureRect/Control3 
onready var marker_handle = $TextureRect/Control2  
onready var marker_tip = $TextureRect/Control    

onready var line_core = $TextureRect/Line2D
onready var line_tip = $TextureRect/Line2D2
onready var line_handle = $TextureRect/Line2D3

onready var popup = $PopupPanel
onready var label_cost = $PopupPanel/VBoxContainer/Label
onready var label_level = $PopupPanel/VBoxContainer/Label2
onready var label_stats = $PopupPanel/VBoxContainer/Label3

onready var popup_marker_core = $TextureRect/Control4
onready var popup_marker_handle = $TextureRect/Control5
onready var popup_marker_tip = $TextureRect/Control6

func _ready():
	core_button.connect("pressed", self, "_on_core_upgraded")
	tip_button.connect("pressed", self, "_on_tip_upgraded")
	handle_button.connect("pressed", self, "_on_handle_upgraded")

	# Line drawing logic
	var core_marker_pos = marker_core.rect_position + (marker_core.rect_size / 2)
	var handle_marker_pos = marker_handle.rect_position + (marker_handle.rect_size / 2)
	var tip_marker_pos = marker_tip.rect_position + (marker_tip.rect_size / 2)
	var core_btn_pos = core_button.rect_position + (core_button.rect_size * core_button.rect_scale / 2)
	var handle_btn_pos = handle_button.rect_position + (handle_button.rect_size * handle_button.rect_scale / 2)
	var tip_btn_pos = tip_button.rect_position + (tip_button.rect_size * tip_button.rect_scale / 2)
	
	
	core_button.connect("mouse_entered", self, "_on_core_hovered")
	core_button.connect("mouse_exited", self, "_on_mouse_exited")
	
	handle_button.connect("mouse_entered", self, "_on_handle_hovered")
	handle_button.connect("mouse_exited", self, "_on_mouse_exited")
	
	tip_button.connect("mouse_entered", self, "_on_tip_hovered")
	tip_button.connect("mouse_exited", self, "_on_mouse_exited")
	
	line_core.set_point_position(0, core_marker_pos)
	line_core.set_point_position(1, core_btn_pos)
	line_handle.set_point_position(0, handle_marker_pos)
	line_handle.set_point_position(1, handle_btn_pos)
	line_tip.set_point_position(0, tip_marker_pos)
	line_tip.set_point_position(1, tip_btn_pos)
	
	
	load_core_upgrades()
	load_handle_upgrades()

	

func load_core_upgrades():
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "core")
	#For now lets say damage increase from 3% to 200% over 20 levels 
	var t = current_level / 20.0
	var damage_increase = lerp(3, 500, pow(t, 2.5))
	
	for weapon in RunData.players_data[0].weapons:
		if weapon.my_id.begins_with("weapon_stick"):
			weapon.stats = weapon.stats.duplicate()
			weapon.stats.damage += damage_increase

	
func load_handle_upgrades():
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "handle")
	#same stuff as above 
	var t = current_level / 20.0
	var attackspeed_increase = lerp(1, 60, pow(t, 2.5))
	
	for weapon in RunData.players_data[0].weapons:
		if weapon.my_id.begins_with("weapon_stick"):
			weapon.stats = weapon.stats.duplicate()
			weapon.stats.cooldown -= attackspeed_increase

var garenteed = 0
var extra = 0
var last_hovered_type = ""

func _refresh_popup_text():
	if last_hovered_type == "core": _on_core_hovered()
	elif last_hovered_type == "handle": _on_handle_hovered()
	elif last_hovered_type == "tip": _on_tip_hovered()

	
func _on_core_upgraded():
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "core")
	if current_level >= 20:
		print("Max")
		return
	#Calculate price, the base price starts at 10, until at level 20 it should cost 500 because the the 20th root of 50 to the power of 20 is 50, and 50 * 10 is 500, thats why the numbers are so wierd
	var base_price = 10
	var price = round(base_price * pow(pow(50, 1.0/20.0), current_level))
	
	var gears = ModGlobals.get_gears()
	if gears >= price:
		ModGlobals.set_gears(gears - price)
		var current = ModGlobals.get_weapon_upgrade_level("stick", "core")
		ModGlobals.set_weapon_upgrade_level("stick", "core", current + 1)
		print("Core upgraded")
		
		
	else:
		print("Not enough upgrade gears")
		
	load_core_upgrades()
	_refresh_popup_text()
	_show_popup(popup_marker_core, "top_right")
		
	
func _on_handle_upgraded():
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "handle")
	if current_level >= 20:
		print("Max")
		return
	#Calculate price, for now just a simple increase by 10%
	var base_price = 10
	var price = round(base_price * pow(1.1, current_level))
	var gears = ModGlobals.get_gears()
	if gears >= price:
		ModGlobals.set_gears(gears - price)
		var current = ModGlobals.get_weapon_upgrade_level("stick", "handle")
		ModGlobals.set_weapon_upgrade_level("stick", "handle", current + 1)
		print("Handle upgraded")
	else:
		print("Not enough upgrade gears")
	load_handle_upgrades()
	_refresh_popup_text()
	_show_popup(popup_marker_handle, "bottom_left")
		

func _on_tip_upgraded():
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "tip")
	if current_level >= 20:
		print("Max")
		return
	#Calculate price, for now just a simple increase by 10%
	var base_price = 10
	var price = round(base_price * pow(1.1, current_level))
	
	var gears = ModGlobals.get_gears()
	if gears >= price:
		ModGlobals.set_gears(gears - price)
		var current = ModGlobals.get_weapon_upgrade_level("stick", "tip")
		ModGlobals.set_weapon_upgrade_level("stick", "tip", current + 1)
		print("Tip upgraded")
	else:
		print("Not enough upgrade gears")
	_refresh_popup_text()
	_show_popup(popup_marker_tip, "top_right")
	
		
func _on_core_hovered():
	last_hovered_type = "core"
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "core")
	var price = round(10 * pow(pow(50, 1.0/20.0), current_level))
	if current_level == 20:
		price = str("-")
	var t = current_level / 20.0
	var damage_increase = lerp(3, 500, pow(t, 2.5))
	label_cost.text = "Cost: " + str(price) + " Gears"
	label_level.text = "Current level: " + str(current_level) + "/20"
	label_stats.text = "Current Stats:\nDamage: " + str(damage_increase)
	_show_popup(popup_marker_core, "top_right")


func _on_handle_hovered():
	last_hovered_type = "handle"
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "handle")
	var price = round(10 * pow(pow(50, 1.0/20.0), current_level))
	if current_level == 20:
		price = str("-")
	var t = current_level / 20.0
	var attackspeed_increase = lerp(1, 60, pow(t, 2.5))
	label_cost.text = "Cost: " + str(price) + " Gears"
	label_level.text = "Current stats: level: " + str(current_level)
	label_stats.text = "Current Stats:\nCooldown decrease: " + str(attackspeed_increase)
	_show_popup(popup_marker_handle, "bottom_left")

func _on_tip_hovered():
	last_hovered_type = "tip"
	var current_level = ModGlobals.get_weapon_upgrade_level("stick", "tip")
	var price = round(10 * pow(pow(50, 1.0/20.0), current_level))
	if current_level == 20:
		price = str("-")
	var t = current_level / 20.0
	var material_increase = lerp(3, 500, pow(t, 2.5))
	label_cost.text = "Upgrade Cost: " + str(price) + " Gears"
	label_level.text = "Current level: " + str(current_level) + "/20"
	label_stats.text = "Current Stats:\nGain " + str(material_increase) + "% extra materials"
	_show_popup(popup_marker_tip, "top_right")

func _show_popup(target_node, anchor_type):
	popup.rect_size = Vector2.ZERO 
	popup.show()
	
	# Wait for Godot to calculate the size
	yield(get_tree(), "idle_frame")
	
	# Just grab the global position directly from the Control marker
	var target_pos = target_node.rect_global_position
	
	if anchor_type == "top_right":
		# Align popup top-right to marker top-left
		popup.rect_global_position = target_pos - Vector2(popup.rect_size.x, 0)
	elif anchor_type == "bottom_left":
		# Align popup bottom-left to marker top-left
		popup.rect_global_position = target_pos - Vector2(0, popup.rect_size.y)
		
	# No extra math, just exact coordinate snapping
	
func _on_mouse_exited():
	popup.hide()

# Add this function to your script to override the default close behavior
func _input(event):
	if event.is_action_pressed("ui_cancel") and popup.visible:
		# Only allow closing if the Escape key is pressed
		popup.hide()
		get_tree().set_input_as_handled()
