extends Area2D

@export var push_x := -325.0
@onready var Sprite: AnimatedSprite2D = $AnimatedSprite2D

@onready var CollisionFan: CollisionShape2D = $StaticBody2D/CollisionShape2D

func _ready():
	$WindArrow.text = "<<<" if push_x < 0.0 else ">>>" if push_x > 0.0 else ""
	Sprite.flip_h = push_x < 0.0
	Sprite.play("fan")
	if push_x < 0.0:
		CollisionFan.position.x = -7.222
		Sprite.position.x = 330.0
	else:
		Sprite.position.x = -140.0
		CollisionFan.position.x = -472.778
	
	
	

func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.wind_x += push_x
		



func _on_body_exited(body):
	if body.is_in_group("Player"):
		body.wind_x -= push_x
