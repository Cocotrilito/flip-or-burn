extends Area2D

@export var push_x := -325.0

func _ready():
	$WindArrow.text = "<<<" if push_x < 0.0 else ">>>" if push_x > 0.0 else ""


func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.wind_x += push_x



func _on_body_exited(body):
	if body.is_in_group("Player"):
		body.wind_x -= push_x
