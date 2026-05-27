extends "res://ui/hud/ui_gold.gd"

var gear_label: Label
var gear_icon: TextureRect

func _ready() -> void:
	

	
	gear_label = Label.new()
	gear_label.set_message_translation(false)
	gear_label.add_font_override("font", gold_label.get_font("font"))
	
	gear_icon = TextureRect.new()
	gear_icon.texture = preload("res://items/all/cog/cog_icon.png")
	gear_icon.rect_min_size = Vector2(50, 50)
	gear_icon.expand = true
	gear_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	var spacer = Control.new()
	spacer.rect_min_size = Vector2(50, 0)
	add_child(spacer)
	
	add_child(gear_icon)
	add_child(gear_label)
	
	
	call_deferred("update_minimum_size")
	

func update_value(value: int) -> void:
	.update_value(value)
	gear_label.text = str(ModGlobals.get_gears())
