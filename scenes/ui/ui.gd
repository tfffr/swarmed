class_name UI
extends CanvasLayer

signal restart_requested

#@export var game_duration_min := 0.1
@export var game_duration_min := 0.5
@export var player: Player = null
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var health_bar: ProgressBar = $HealthBar
@onready var coins_label: Label = $CoinsLabel
@onready var time_left_label: Label = $TimeLeftLabel
@onready var game_over_panel: TextureRect = $GameOverPanel
@onready var win: Control = $GameOverPanel/Win
@onready var lose: Control = $GameOverPanel/Lose
@onready var restart_button: Button = $GameOverPanel/RestartButton
@onready var game_over_time_label: Label = $GameOverPanel/Lose/GameOverTimeLabel

var secs_since_start := 0.
var game_over_panel_has_shown := false


func _ready() -> void:
	player.dead.connect(_on_player_death)


func _process(delta: float) -> void:
	secs_since_start += delta
	if player == null:
		return
	stamina_bar.value = player.current_stamina
	health_bar.value = float(player.current_health)
	coins_label.text = "%d/%d" % [player.coins_collected, player.next_lvl_requirement]
	if _show_win() || _show_lose():
		return
	_show_time_left()


func _show_win() -> bool:
	win.visible = secs_since_start >= game_duration_min * 60 && lose.visible == false
	if win.visible:
		_show_game_over_panel()
		return true
	return false


func _show_lose() -> bool:
	if lose.visible:
		_show_game_over_panel()
		return true
	return false


func _show_game_over_panel() -> void:
	get_tree().paused = true
	if game_over_panel_has_shown:
		return
	game_over_panel_has_shown = true
	game_over_panel.visible = true
	var tween := create_tween()
	tween.tween_property(
		game_over_panel, "position", Vector2(game_over_panel.position.x, 42.5), 3.
	).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _show_time_left() -> void:
	var time_left := int(game_duration_min * 60. - secs_since_start)
	if time_left < 0:
		time_left = 0
	var time_parsed := Time.get_time_dict_from_unix_time(time_left)
	var time_string := "%02d:%02d" % [time_parsed.minute, time_parsed.second]
	time_left_label.text = time_string
	game_over_time_label.text = "TIME LEFT: " + time_string


func _on_restart_button_pressed() -> void:
	_restart()


func _on_player_death() -> void:
	lose.visible = true
	
	
func _restart() -> void:
	get_tree().paused = false
	restart_requested.emit()


func get_game_progress() -> float:
	var total_secs := game_duration_min * 60.
	return clampf(secs_since_start / total_secs, 0., 1.)
