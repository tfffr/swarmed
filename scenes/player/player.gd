class_name Player
extends CharacterBody2D

enum PlayerState {Idle, Moving, Shooting, Hurting, Dying}

signal shot(
	bullet_global_position: Vector2,
	bullet_global_rotation: float,
	bullet_damage: int,
)
signal dead
signal leveled_up

@export var normal_speed := 60
@export var max_speed := 120
@export var max_stamina := 100.
@export var fire_rate := 3.
@export var min_damage := 1
@export var max_damage := 3
@export var coins_collected := 0
@export var magnet_strength := 50.
@export var max_health := 100

@onready var sprite_body: Sprite2D = $SpriteBody
@onready var sprite_shadow: Sprite2D = $SpriteShadow
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var weapon: Weapon = $SpriteBody/WeaponPivot/Weapon
@onready var weapon_pivot: Node2D = $SpriteBody/WeaponPivot
@onready var shot_timer: Timer = $ShotTimer
@onready var bullet_spawn_location: Node2D = (
	$SpriteBody/WeaponPivot/Weapon/BulletSpawnLocation
)
@onready var magnet_area: Area2D = $MagnetArea
@onready var magnet_sphere: CollisionShape2D = $MagnetArea/MagnetSphere
@onready var enemy_area: Area2D = $EnemyArea

var current_state := PlayerState.Idle
var current_speed := normal_speed
var current_stamina := max_stamina
var current_health := max_health
var current_level := 1
var next_lvl_requirement := 5
var level_cost_increase := 2


func _ready() -> void:
	_set_fire_rate()
	magnet_sphere.shape.radius = magnet_strength


func _set_fire_rate() -> void:
	shot_timer.start(1. / fire_rate)


func _physics_process(delta: float) -> void:
	if current_state == PlayerState.Dying:
		return
	var direction := Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	_choose_action(direction)
	_choose_flip()
	_aim_at(get_global_mouse_position())
	velocity = direction * current_speed
	move_and_slide()
	_attract_coins(delta)


func _choose_action(direction: Vector2) -> void:
	_choose_state(direction)
	if direction == Vector2.ZERO:
		_idle()
	else:
		_move()


func _choose_state(direction: Vector2) -> void:
	if current_health == 0:
		current_state = PlayerState.Dying
		dead.emit()
		return
	if current_state == PlayerState.Hurting:
		return
	if direction == Vector2.ZERO:
		current_state = PlayerState.Idle
	else:
		current_state = PlayerState.Moving


func _reset_state() -> void:
	current_state = PlayerState.Idle


func _idle() -> void:
	if current_state == PlayerState.Idle:
		animation_player.play("idle")
	_increase_stamina(2)


func _move() -> void:
	if current_state == PlayerState.Moving:
		animation_player.play("move")
	if Input.is_action_pressed("sprint"):
		_sprint()
	else:
		_walk()


func _sprint() -> void:
	current_speed = max_speed
	_decrease_stamina()
	if current_stamina == 0:
		current_speed = normal_speed


func _walk() -> void:
	current_speed = normal_speed
	_increase_stamina()


func _aim_at(target: Vector2) -> void:
	var weapon_direction := weapon_pivot.global_position.direction_to(target)
	weapon_pivot.rotation = weapon_direction.angle()


func _decrease_stamina() -> void:
	current_stamina -= 1
	if current_stamina < 0:
		current_stamina = 0


func _increase_stamina(modifier: int = 1) -> void:
	current_stamina += modifier
	if current_stamina > max_stamina:
		current_stamina = max_stamina


func _shoot() -> void:
	weapon.animation_player.play("shoot")
	var damage := randi_range(min_damage, max_damage)
	shot.emit(
		bullet_spawn_location.global_position,
		bullet_spawn_location.global_rotation,
		damage
	)


func _on_shot_timer_timeout() -> void:
	if current_state == PlayerState.Dying:
		return
	_shoot()


func _choose_flip() -> void:
	if get_global_mouse_position().x < position.x:
		_flip_left()
	else:
		_flip_right()


func _flip_left() -> void:
	sprite_body.flip_h = true
	weapon_pivot.scale.y = -1.
	weapon.position.x = 6.
	sprite_shadow.position.x = 2.
	collision_shape_2d.position.x = 1.


func _flip_right() -> void:
	sprite_body.flip_h = false
	weapon_pivot.scale.y = 1.
	weapon.position.x = 4.
	sprite_shadow.position.x = 0.
	collision_shape_2d.position.x = -1.


func add_coins(amount: int) -> void:
	coins_collected += amount
	check_level_up()


func check_level_up() -> void:
	if coins_collected >= next_lvl_requirement:
		current_level += 1
		level_cost_increase += current_level * 2
		next_lvl_requirement += level_cost_increase
		leveled_up.emit()

func _attract_coins(delta: float) -> void:
	for area: Area2D in magnet_area.get_overlapping_areas():
		if area is not Coin:
			continue
		var coin: Coin = area
		var coin_direction := coin.position.direction_to(position)
		var coin_distance := coin.position.distance_to(position)
		var calculated_coin_distance := 30. - coin_distance
		if calculated_coin_distance <= 0.:
			calculated_coin_distance = 1.
		else:
			calculated_coin_distance *= 0.3
		coin.position += (
			coin_direction * magnet_strength * calculated_coin_distance * delta
		)


func get_random_spawn_position() -> Vector2:
	var random_angle := randf_range(0., TAU) # TAU = 2 * PI
	return position + Vector2.from_angle(random_angle) * 200.


func _on_enemy_area_body_entered(body: Node2D) -> void:
	_hurt(body)


func _hurt(body: Node2D) -> void:
	if body is Enemy:
		var enemy: Enemy = body
		_hurting(enemy.damage_to_player)


func _hurting(damage: int) -> void:
	#if current_state in [PlayerState.Dying, PlayerState.Hurting]:
	if current_state == PlayerState.Dying:
		return
	current_health -= damage
	current_state = PlayerState.Hurting
	animation_player.play("hurt")
	if current_health < 0:
		current_health = 0
