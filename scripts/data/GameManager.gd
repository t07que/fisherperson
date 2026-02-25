# GameManager.gd - Autoload singleton, manages global game state
extends Node

signal fish_caught(fish_data: Dictionary)
signal aquarium_updated()

var fish_catalog: Array = []
var caught_fish: Array = []        # All fish the player has caught (with duplicates)
var aquarium_collection: Array = [] # Fish currently placed in aquariums
var currency: int = 0
var unlocked_locations: Array = ["pond"]

const SAVE_PATH = "user://savegame.json"

func _ready() -> void:
	_load_fish_catalog()
	load_game()

func _load_fish_catalog() -> void:
	var file = FileAccess.open("res://data/fish/fish_catalog.json", FileAccess.READ)
	if file:
		var json = JSON.new()
		var result = json.parse(file.get_as_text())
		if result == OK:
			fish_catalog = json.get_data()
		file.close()

func get_fish_by_id(id: String) -> Dictionary:
	for fish in fish_catalog:
		if fish.id == id:
			return fish
	return {}

func add_caught_fish(fish: Dictionary) -> void:
	caught_fish.append(fish)
	fish_caught.emit(fish)
	save_game()

func get_rarity_color(rarity: String) -> Color:
	match rarity:
		"common":    return Color("#AAAAAA")
		"uncommon":  return Color("#4CAF50")
		"rare":      return Color("#2196F3")
		"legendary": return Color("#FF9800")
	return Color.WHITE

func save_game() -> void:
	var data = {
		"caught_fish": caught_fish,
		"currency": currency,
		"unlocked_locations": unlocked_locations,
		"aquarium_collection": aquarium_collection
	}
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json = JSON.new()
		if json.parse(file.get_as_text()) == OK:
			var data = json.get_data()
			caught_fish = data.get("caught_fish", [])
			currency = data.get("currency", 0)
			unlocked_locations = data.get("unlocked_locations", ["pond"])
			aquarium_collection = data.get("aquarium_collection", [])
		file.close()
