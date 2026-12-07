extends Resource
class_name Tool

@export_file(".tscn") var rune_scene: String
@export_file(".png") var icon_path: String
@export var pattern: Array[CarvingGlobal.Directions]
@export var cd: float
@export_multiline var desc: String
