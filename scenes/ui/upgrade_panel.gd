class_name UpgradePanel
extends TextureRect

enum UpgradeRarity {Common, Uncommon, Rare, Epic}

@export var rarity := UpgradeRarity.Common
@export var rarity_textures: Array[Texture2D]


func roll_rarity() -> void:
	var rng := RandomNumberGenerator.new()
	var weights := PackedFloat32Array([65., 20., 10., 5.])
	set_rarity(UpgradeRarity.values()[rng.rand_weighted(weights)])


func set_rarity(upgrade_rarity: UpgradeRarity) -> void:
	texture = rarity_textures[upgrade_rarity]
	rarity = upgrade_rarity
