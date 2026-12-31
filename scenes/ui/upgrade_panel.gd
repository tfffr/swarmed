class_name UpgradePanel
extends TextureRect

enum UpgradeRarity {Common, Uncommon, Rare, Epic}

@export var rarity := UpgradeRarity.Common
@export var rarity_textures: Array[Texture2D]

@onready var upgrade_title: Label = $UpgradeTitle
@export var upgrade_stat_name: Label
@onready var upgrade_before_value: Label = $UpgradeBeforeValue
@onready var upgrade_after_value: Label = $UpgradeAfterValue
@onready var upgrade_description: Label = $UpgradeDescription
@onready var upgrade_icon: TextureRect = $UpgradeIcon


func roll_rarity() -> void:
	var rng := RandomNumberGenerator.new()
	var weights := PackedFloat32Array([65., 20., 10., 5.])
	set_rarity(UpgradeRarity.values()[rng.rand_weighted(weights)])


func set_rarity(upgrade_rarity: UpgradeRarity) -> void:
	texture = rarity_textures[upgrade_rarity]
	rarity = upgrade_rarity


func setup(upgrade_data: UpgradeData, player: Player) -> void:
	upgrade_title.text = upgrade_data.title
	upgrade_description.text = upgrade_data.description
	upgrade_icon.texture = upgrade_data.icon
	upgrade_stat_name.text = upgrade_data.stat_name
	upgrade_before_value.text = str(player.get(upgrade_data.property))
	upgrade_after_value.text = str(
		player.get(upgrade_data.property) + upgrade_data.default_increase + rarity * 1
	)
