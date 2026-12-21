extends Node2D


@onready var shadow: Sprite2D = $SHADOW
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var camera_2d: Camera2D = $Player/Camera2D
@onready var player: CharacterBody2D = $Player
var landed = false
var camera_height = 0.0
var knifes_shadow_tween : Tween

func _ready() -> void:
	if shadow == null:
		return
	shadow.hide()
	shadow.modulate.a = 0.0

func _physics_process(delta):
	if player.is_on_floor() and not landed:
		landed = true
		camera_height = camera_2d.global_position.y
		animation_player.play("knife_fall")
		await get_tree().create_timer(0.2).timeout
		shadow.show()
		knifes_shadow_tween = create_tween()
		knifes_shadow_tween.tween_property(shadow, "modulate:a", 1.0, 0.2)
		
		
		print("aterrizo")
	if landed == true:
		camera_2d.global_position.y = camera_height


func _on_hit_box_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_deferred("reload_current_scene")
