extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var camera_2d: Camera2D = $Player/Camera2D
@onready var player: CharacterBody2D = $Player
var landed = false
var camera_height = 0.0


func _physics_process(delta):
	if player.is_on_floor() and not landed:
		landed = true
		camera_height = camera_2d.global_position.y
		animation_player.play("knife_fall")
		print("aterrizo")
	if landed == true:
		camera_2d.global_position.y = camera_height


func _on_hit_box_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_deferred("reload_current_scene")
