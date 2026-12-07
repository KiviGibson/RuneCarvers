class_name HudInterface
extends CanvasLayer
# Host po lewej, klient po prawej

@export_category("Player")
@export var carving_uis: Array[CarvingUI] # 4 for a player
@export var hp_bars: Array[HpBar]
@export var stamina_bars: Array[ProgressBar]
@export var counter_labels: Array[Label]
@export_category("Camera")
@export var pov_cameras: Array[CustomCamera]

@export_category("Inventory")
@export var trader_screens: Array[Trader]
@export var gem_views: Array[EscapableUI]
@export var gem_slots: Array[GemOption]
@export var search_menus: Array[SearchMenu]

# Ze względu na większą ilość elementów
func get_carving_ui(id: int) -> Array[CarvingUI]:
	if id == 1:
		return carving_uis.slice(0, 4, 1) # Pierwsza połowa
	return carving_uis.slice(4, 8, 1) # Druga połowa

func get_gem_options(id: int) -> Array[GemOption]:
	if id == 1:
		return gem_slots.slice(0, 4, 1) # Pierwsza połowa
	return gem_slots.slice(4, 8, 1) # Druga połowa
