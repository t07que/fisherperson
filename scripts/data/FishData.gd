# FishData.gd - Resource definition for a fish species
class_name FishData
extends Resource

@export var id: String = ""
@export var name: String = ""
@export var description: String = ""
@export var rarity: String = "common"  # common, uncommon, rare, legendary
@export var size: String = "small"     # small, medium, large
@export var habitat: String = "pond"   # pond, lake, river, ocean
@export var color_primary: Color = Color.WHITE
@export var color_secondary: Color = Color.WHITE
@export var aquarium_value: int = 10
@export var catch_difficulty: int = 1
@export var model_path: String = ""
