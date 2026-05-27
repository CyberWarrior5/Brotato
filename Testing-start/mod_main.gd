extends Node

const MOD_DIR = "Testing-start"
var dir = "res://mods-unpacked/" + MOD_DIR + "/"

func _init():
	
	ModLoaderMod.install_script_extension(dir + "item_popup_extension.gd")
	ModLoaderMod.install_script_extension(dir + "ui_gold_extension.gd")



func _ready():
	pass
