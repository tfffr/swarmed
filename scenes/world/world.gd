class_name World
extends Node2D

signal game_reset

const BULLET_BLUEPRINT := preload("res://scenes/bullet/bullet.tscn")
const DAMAGE_LABEL_INDICATOR_BLUEPRINT := preload(
	"res://scenes/damage_label_indicator/damage_label_indicator.tscn"
)
const EXPLOSION_BLUEPRINT := preload("res://scenes/explosion/explosion.tscn")
const ENEMY_BLUEPRINT := preload("res://scenes/enemy/enemy.tscn")
const COIN_BLUEPRINT := preload("res://scenes/coin/coin.tscn")

const coins_random_range := 5.

@export var enemies: Array[EnemyData]

@onready var player: Player = $Player
@onready var ui: UI = $UI


func _ready() -> void:
	_spawn_enemies()
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED_HIDDEN


func _spawn_enemies() -> void:
	for i in 20:
		var enemy: Enemy = ENEMY_BLUEPRINT.instantiate()
		enemy.damage_received.connect(_on_enemy_damage_received)
		enemy.splash_damage.connect(_on_enemy_splash_damage)
		enemy.player = player
		enemy.global_position = player.get_random_spawn_position()
		add_child(enemy)
		enemy.setup(_pick_random_enemy())


func _pick_random_enemy() -> EnemyData:
	var weights: PackedFloat32Array
	for enemy in enemies:
		weights.append(enemy.frequency.sample(ui.get_game_progress()))
	var rng := RandomNumberGenerator.new()
	var enemy_data := enemies[rng.rand_weighted(weights)]
	return enemy_data


func _on_player_shot(
	bullet_global_position: Vector2,
	bullet_global_rotation: float,
	bullet_damage: int
) -> void:
	var bullet: Bullet = BULLET_BLUEPRINT.instantiate()
	add_child(bullet)
	bullet.global_position = bullet_global_position
	bullet.global_rotation = bullet_global_rotation
	bullet.damage = bullet_damage


func _on_enemy_damage_received(
	damage_global_position: Vector2, damage: int
) -> void:
	var damage_label_indicator: DamageLabelIndicator = (
		DAMAGE_LABEL_INDICATOR_BLUEPRINT.instantiate()
	)
	add_child(damage_label_indicator)
	damage_label_indicator.global_position = damage_global_position
	damage_label_indicator.set_damage(damage)


func _on_enemy_splash_damage(
	enemy_position: Vector2,
	amount: int,
	reward_type: Coin.CoinType,
	coins_dropped: int,
) -> void:
	var explosion: Explosion = EXPLOSION_BLUEPRINT.instantiate()
	explosion.splash_damage = amount
	explosion.global_position = enemy_position
	add_child.call_deferred(explosion)
	for i in coins_dropped:
		var coin: Coin = COIN_BLUEPRINT.instantiate()
		coin.type = reward_type
		var rand_position_x := randf_range(-coins_random_range, coins_random_range)
		var rand_position_y := randf_range(-coins_random_range, coins_random_range)
		var rand_position := Vector2(rand_position_x, rand_position_y)
		coin.global_position = enemy_position + rand_position
		add_child.call_deferred(coin)


func _on_ui_restart_requested() -> void:
	game_reset.emit()
