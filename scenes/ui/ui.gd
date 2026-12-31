class_name UI
extends CanvasLayer

signal restart_requested

#@export var game_duration_min := 0.1
@export var game_duration_min := 0.5
@export var player: Player = null
@export var possible_upgrades: Array[UpgradeData]

@onready var possible_upgrades_copy := possible_upgrades.duplicate()
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var health_bar: ProgressBar = $HealthBar
@onready var coins_label: Label = $CoinsLabel
@onready var time_left_label: Label = $TimeLeftLabel
@onready var game_over_panel: TextureRect = $GameOverPanel
@onready var win: Control = $GameOverPanel/Win
@onready var lose: Control = $GameOverPanel/Lose
@onready var restart_button: Button = $GameOverPanel/RestartButton
@onready var game_over_time_label: Label = $GameOverPanel/Lose/GameOverTimeLabel
@onready var upgrade_panel: UpgradePanel = $UpgradeDialog/UpgradePanel
@onready var upgrade_panel_2: UpgradePanel = $UpgradeDialog/UpgradePanel2
@onready var upgrade_panel_3: UpgradePanel = $UpgradeDialog/UpgradePanel3
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var upgrade_dialog: Control = $UpgradeDialog
@onready var upgrade_panels := upgrade_dialog.get_children().filter(
	func(node): return node is UpgradePanel
)

var secs_since_start := 0.
var game_over_panel_has_shown := false


func _ready() -> void:
	upgrade_dialog.hide()
	player.dead.connect(_on_player_death)
	player.leveled_up.connect(_on_player_leveled_up)


func _process(delta: float) -> void:
	secs_since_start += delta
	if player == null:
		return
	stamina_bar.value = player.current_stamina
	health_bar.value = float(player.current_health)
	coins_label.text = "%d/%d" % [player.coins_collected, player.next_lvl_requirement]
	if _show_win() || _show_lose() || _show_upgrade():
		return
	_countdown()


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


func _show_upgrade() -> bool:
	if upgrade_dialog.visible:
		return true
	return false


func _show_game_over_panel() -> void:
	if game_over_panel_has_shown:
		return
	_show_panel()
	game_over_panel_has_shown = true
	game_over_panel.visible = true
	_animate_game_over_panel()


func _animate_game_over_panel() -> void:
	var tween := create_tween()
	tween.tween_property(
		game_over_panel, "position", Vector2(game_over_panel.position.x, 42.5), 3.
	).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _countdown() -> void:
	var time_left := int(game_duration_min * 60. - secs_since_start)
	if time_left < 0:
		time_left = 0
	var time_parsed := Time.get_time_dict_from_unix_time(time_left)
	var time_string := "%02d:%02d" % [time_parsed.minute, time_parsed.second]
	time_left_label.text = time_string
	game_over_time_label.text = "TIME LEFT: " + time_string


func _restart() -> void:
	get_tree().paused = false
	restart_requested.emit()


func get_game_progress() -> float:
	var total_secs := game_duration_min * 60.
	return clampf(secs_since_start / total_secs, 0., 1.)


func _on_restart_button_pressed() -> void:
	_restart()


func _on_player_death() -> void:
	lose.visible = true


func _on_player_leveled_up() -> void:
	_show_panel()
	for panel: UpgradePanel in upgrade_panels:
		panel.roll_rarity()
	if !upgrade_panels.is_empty() && upgrade_panels.all(
		func(p): return p.rarity == UpgradePanel.UpgradeRarity.Common
	):
		upgrade_panels.pick_random().set_rarity(UpgradePanel.UpgradeRarity.Uncommon)
	for panel: UpgradePanel in upgrade_panels:
		var random_upgrade: UpgradeData = possible_upgrades.pick_random()
		panel.setup(random_upgrade, player)
	animation_player.play("show_upgrades")


func remove_min_damage_from_upgrade_panel(upgrade: UpgradeData) -> void:
	if player.min_damage + 5 > player.max_damage:
		var min_damage_upgrade: UpgradeData = possible_upgrades_copy.get(4)
		possible_upgrades_copy.erase(min_damage_upgrade)
	


func _show_panel() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
