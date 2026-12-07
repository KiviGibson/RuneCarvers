@tool
extends MultiplayerSpawner
class_name EffectSpawner

@export var host: Unit

func _ready() -> void:
	spawn_function = spawn_effect


func spawn_effect(data: Dictionary) -> Effect:
	var effect: Effect
	if data["type"] == "status":
		effect = load(Effect.str_to_path[data["effect"]]).instantiate()
		effect.effect_name = data["effect"]
		effect.host = host
	elif data["type"] == "passive":
		effect = load(data["effect"]).instantiate()
		effect.host = host
		effect.effect_name = effect.name
	effect.owner_unit = instance_from_id(data["owner"]) as Unit
	return effect
