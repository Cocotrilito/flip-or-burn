extends Area2D

@export_file("*.tscn") var next_scene: String

func _on_body_entered(body):
	if body.is_in_group("Player") and not next_scene.is_empty():
		get_tree().call_deferred("change_scene_to_file", next_scene)
