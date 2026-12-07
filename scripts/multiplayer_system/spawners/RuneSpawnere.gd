extends MultiplayerSpawner
class_name RuneSpawner

@export var host: Unit


func _ready() -> void: spawn_function = spawn_rune

func spawn_rune(data: Dictionary) -> Rune:
	var tmp : Rune
	var scene: PackedScene = load(data["rune"])
	tmp = scene.instantiate()
	tmp.setup.emit(host)
	tmp.empty.connect(host.remove_rune)
	return tmp
