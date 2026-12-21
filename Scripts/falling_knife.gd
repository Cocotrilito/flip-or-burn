extends Node2D

var triggered := false
@export var warning_time = 0.4
@export var warning_time_tween = 1.7
@onready var warning_shadow: Sprite2D = $WarningShadow

var warning_tween : Tween

func _ready() -> void:
	if warning_shadow == null:
		return
	warning_shadow.hide()
	

func _on_hit_box_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_deferred("reload_current_scene")


func _on_trigger_body_entered(body):
	if triggered or not body.is_in_group("Player"):
		return
	triggered = true
	warning_shadow.modulate.a = 0.0
	warning_shadow.show()
	warning_tween = create_tween()
	warning_tween.tween_property(warning_shadow, "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(warning_time).timeout
	$AnimationPlayer.play("Falling_Knife")
	var fade_out := create_tween()
	fade_out.tween_interval(warning_time_tween)
	fade_out.tween_property(warning_shadow, "modulate:a", 0.0, 0.3)
	fade_out.tween_callback(warning_shadow.hide)
	
	
		
func start_attack(player: Node2D):
	_on_trigger_body_entered(player)
