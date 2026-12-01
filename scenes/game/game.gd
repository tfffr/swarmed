class_name Game
extends Node2D

const WORLD_BLUEPRINT := preload("res://scenes/world/world.tscn")

var world : World = null


func _ready() -> void:
	_add_world()


func _on_world_game_reset() -> void:
	_delete_world()
	_add_world()


func _delete_world() -> void:
	if world != null:
		world.queue_free()


func _add_world() -> void:
	world = WORLD_BLUEPRINT.instantiate()
	add_child(world)
	world.game_reset.connect(_on_world_game_reset)
