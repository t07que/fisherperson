# AquariumManager.gd - Manages aquarium placement and display
extends Node3D

signal fish_placed(fish_data: Dictionary, position: Vector3)
signal fish_removed(fish_data: Dictionary)

var placed_fish: Array = []    # [{data, node, position}]
var max_fish: int = 8

@export var aquarium_bounds: Vector3 = Vector3(4.0, 2.0, 2.0)  # half-extents

func can_place_fish() -> bool:
	return placed_fish.size() < max_fish

func place_fish(fish_data: Dictionary, position: Vector3) -> bool:
	if not can_place_fish():
		return false
	if not _is_within_bounds(position):
		return false
	
	var fish_node = _spawn_fish_model(fish_data, position)
	placed_fish.append({ "data": fish_data, "node": fish_node, "position": position })
	fish_placed.emit(fish_data, position)
	return true

func remove_fish(index: int) -> void:
	if index >= placed_fish.size():
		return
	var entry = placed_fish[index]
	entry.node.queue_free()
	fish_removed.emit(entry.data)
	placed_fish.remove_at(index)

func _is_within_bounds(pos: Vector3) -> bool:
	return (abs(pos.x) <= aquarium_bounds.x and
			abs(pos.y) <= aquarium_bounds.y and
			abs(pos.z) <= aquarium_bounds.z)

func _spawn_fish_model(fish_data: Dictionary, position: Vector3) -> Node3D:
	var model_path = fish_data.get("model", "")
	var node = Node3D.new()
	node.position = position
	
	if model_path != "" and ResourceLoader.exists(model_path):
		var mesh = load(model_path)
		var instance = mesh.instantiate()
		node.add_child(instance)
	
	add_child(node)
	_add_swim_animation(node)
	return node

func _add_swim_animation(node: Node3D) -> void:
	# Simple idle swim bob using a tween
	var tween = create_tween().set_loops()
	tween.tween_property(node, "position:y", node.position.y + 0.05, 1.2).set_trans(Tween.TRANS_SINE)
	tween.tween_property(node, "position:y", node.position.y - 0.05, 1.2).set_trans(Tween.TRANS_SINE)
