# FishingMinigame.gd - Handles the cast, wait, and reel mechanic
extends Node

signal fishing_started()
signal fish_on_line(fish_data: Dictionary)
signal fish_landed(fish_data: Dictionary)
signal fish_escaped()

enum State { IDLE, CASTING, WAITING, REELING, RESULT }

var state: State = State.IDLE
var current_fish: Dictionary = {}
var tension: float = 0.0          # 0.0 - 1.0, too high = line breaks
var reel_progress: float = 0.0    # 0.0 - 1.0, reach 1.0 to land fish
var tension_zone_min: float = 0.3  # sweet spot zone
var tension_zone_max: float = 0.7
var wait_timer: float = 0.0
var wait_duration: float = 0.0

const TENSION_INCREASE_RATE = 0.4
const TENSION_DECREASE_RATE = 0.25
const REEL_RATE = 0.15
const FISH_FIGHT_RATE = 0.08

func start_fishing(location: String) -> void:
	state = State.CASTING
	fishing_started.emit()

func cast_line() -> void:
	if state != State.CASTING:
		return
	state = State.WAITING
	wait_duration = randf_range(2.0, 6.0)
	wait_timer = 0.0

func _process(delta: float) -> void:
	match state:
		State.WAITING:
			_process_waiting(delta)
		State.REELING:
			_process_reeling(delta)

func _process_waiting(delta: float) -> void:
	wait_timer += delta
	if wait_timer >= wait_duration:
		_fish_bites()

func _fish_bites() -> void:
	# Pick a random fish weighted by difficulty/location
	current_fish = _pick_random_fish()
	state = State.REELING
	tension = 0.5
	reel_progress = 0.0
	fish_on_line.emit(current_fish)

func _process_reeling(delta: float) -> void:
	# Fish fights back, increasing tension
	tension += FISH_FIGHT_RATE * current_fish.get("catch_difficulty", 1) * delta
	tension = clamp(tension, 0.0, 1.0)
	
	if tension >= 1.0:
		_fish_escaped()
		return
	
	if reel_progress >= 1.0:
		_fish_landed()

func reel(delta: float) -> void:
	# Called while player holds reel button
	reel_progress += REEL_RATE * delta
	tension -= TENSION_DECREASE_RATE * delta
	tension = clamp(tension, 0.0, 1.0)

func _fish_landed() -> void:
	state = State.RESULT
	GameManager.add_caught_fish(current_fish)
	fish_landed.emit(current_fish)
	await get_tree().create_timer(1.5).timeout
	state = State.IDLE

func _fish_escaped() -> void:
	state = State.IDLE
	fish_escaped.emit()

func _pick_random_fish() -> Dictionary:
	var catalog = GameManager.fish_catalog
	if catalog.is_empty():
		return {}
	# Simple weighted random by inverse difficulty for now
	return catalog[randi() % catalog.size()]

func get_tension() -> float:
	return tension

func get_reel_progress() -> float:
	return reel_progress

func is_in_sweet_spot() -> bool:
	return tension >= tension_zone_min and tension <= tension_zone_max
