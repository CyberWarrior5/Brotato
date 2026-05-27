extends Node

var connected_to_spawner = false
var last_enemy_count = 0

func get_weapon_upgrade_level(weapon_id: String, part: String) -> int:
	# Now dynamically creates a hash like "stick_upgrade_core" or "smg_upgrade_handle"
	var hash_key = Keys.generate_hash(weapon_id + "_upgrade_" + part)
	var effects = RunData.get_player_effects(0)
	
	if not effects.has(hash_key):
		effects[hash_key] = 0
		
	return effects[hash_key]
	
func set_weapon_upgrade_level(weapon_id: String, part: String, value: int):
	# Uses the exact same dynamic string logic to set the value
	var hash_key = Keys.generate_hash(weapon_id + "_upgrade_" + part)
	RunData.get_player_effects(0)[hash_key] = value

func get_gears() -> int:
	var hash_key = Keys.generate_hash("upgrade_gears")
	var effects = RunData.get_player_effects(0)
	if not effects.has(hash_key):
		effects[hash_key] = 0
	return effects[hash_key]

func set_gears(value: int):
	var hash_key = Keys.generate_hash("upgrade_gears")
	RunData.get_player_effects(0)[hash_key] = value


func _process(_delta):


	if connected_to_spawner:
		var spawner = get_tree().root.find_node("EntitySpawner", true, false)
		if not is_instance_valid(spawner):
			reset_connection()
		else:
			return


	var spawner = get_tree().root.find_node("EntitySpawner", true, false)
	if spawner:
		spawner.connect("enemy_number_updated", self, "_on_enemy_death_hook")
		last_enemy_count = spawner.enemies.size()
		connected_to_spawner = true
		print("ModGlobals re-connected to EntitySpawner!")
		
var material_increase = 0
var tip_level = -1 
var garenteed = 0
var extra = 0
var old_sticks = -1 

func _on_enemy_death_hook(_nb_enemies, _nb_births):
	var deaths = last_enemy_count - _nb_enemies
	
	# Only process if deaths actually occurred
	if deaths > 0:
		# Loop through the number of deaths to ensure we don't miss drops
		for i in range(deaths):
			# 1. Gear drops (10% chance per death)
			if randf() < 0.10:
				print("Gear dropped")
				set_gears(get_gears() + 1)
			else:
				print("Didnt drop a gear")
		
		# 2. Material Calculation (only do this once per death event)
		var player_weapons = RunData.players_data[0].weapons
		var total_weapons = player_weapons.size()
		
		if total_weapons > 0:
			var num_sticks = 0
			for weapon in player_weapons:
				if weapon.my_id.begins_with("weapon_stick"):
					num_sticks += 1
			
			var current_tip_level = ModGlobals.get_weapon_upgrade_level("stick", "tip")
			var t = current_tip_level / 20.0
			var material_increase = lerp(3, 500, pow(t, 2.5))
			
			# Apply the stick ratio
			material_increase *= (float(num_sticks) / float(total_weapons))
			
			var guaranteed = floor(material_increase / 100.0)
			var extra = material_increase - (guaranteed * 100.0)
			
			# Apply rewards (multiplied by the number of deaths)
			if guaranteed > 0:
				RunData.add_gold(int(guaranteed) * deaths, 0)
			
			# For extra chance, check for every death
			for i in range(deaths):
				if extra > 0 and randf() <= (extra / 100.0):
					RunData.add_gold(1, 0)
				
	# Update enemy count for next comparison
	last_enemy_count = _nb_enemies

func reset_connection():
	connected_to_spawner = false
	

