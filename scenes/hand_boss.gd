extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var hits := 0
var stomped_this_round := false


# random gyozas

@export var gyoza_scene: PackedScene
@export var ending_scene: PackedScene


#chef bro
@onready var chef: Sprite2D = $Chef



func _ready():
	chef.frame = 0
	
	
	$HandRight.hide()
	$hand_r_aimed.hide()
	$hand_r_aimed/stomp.monitoring = false
	$hand_r_aimed/stomp.monitoring = false
	$hand_r_aimed/slam_right.monitoring = false
	
	$HandRight/slam_right.set_deferred("monitoring", false)
	$HandRight/stomp.set_deferred("monitoring", false)
	
	$SoyBottleRight.hide()
	$SoyBottleRight.monitoring = false
	
	$SoyBottleLeft.hide()
	$SoyBottleLeft.monitoring = false
	
	
	
	
	await fight_hand(&"hand_slam")
	
	$Hand.hide()
	$Hand/slam.set_deferred("monitoring", false)
	$Hand/stomp.set_deferred("monitoring", false)
	$SoyBottleRight.show()
	$SoyBottleRight.set_deferred("monitoring", true)
	
	
	
	
	
func _on_slam_body_entered(body):
	if body.is_in_group("Player"):
		get_tree().call_deferred("reload_current_scene")
func _on_stomp_body_entered(body):
	if body != $Player or stomped_this_round or hits >= 3:
		return
	if body is CharacterBody2D and body.velocity.y > 0:
		stomped_this_round = true
		hits += 1
		body.velocity.y = -550.0
		print("Pisotones: ", hits, "/3")
func _on_soy_bottle_right_body_entered(body):
	if body != $Player or not $SoyBottleRight.visible:
		return
	
	var player := body as CharacterBody2D
	if player.velocity.y <= 0:
		return
	if player.global_position.y >= $SoyBottleRight.global_position.y:
		return
	
	$SoyBottleRight.hide()
	$SoyBottleRight.set_deferred("monitoring", false)
	player.call("bounce_from_soy")
	chef.frame = 1
	
	await get_tree().create_timer(1.5).timeout
	await play_transition_attacks()
	
	
	$hand_r_aimed/stomp.set_deferred("monitoring", true)
	$hand_r_aimed/slam_right.set_deferred("monitoring", true)
	
	await fight_hand(&"hand_r_aim", $hand_r_aimed)
	
	$hand_r_aimed.hide()
	$hand_r_aimed/stomp.set_deferred("monitoring", false)
	$hand_r_aimed/slam_right.set_deferred("monitoring", false)
	
	$HandRight.show()
	$HandRight/slam_right.set_deferred("monitoring", true)
	$HandRight/stomp.set_deferred("monitoring", true)
	
	await fight_hand(&"hand_r_slam")
	
	$HandRight.hide()
	$HandRight/slam_right.set_deferred("monitoring", false)
	$HandRight/stomp.set_deferred("monitoring", false)
	
	$SoyBottleLeft.show()
	$SoyBottleLeft.set_deferred("monitoring", true)

	
func fight_hand(attack: StringName, hand: Node2D = null):
	hits = 0
	while hits < 3:
		stomped_this_round = false
		
		if hand != null:
			var target_x: float = clampf(
				$Player.global_position.x,
				$AimLeft.global_position.x,
				$AimRight.global_position.x
			)
			hand.global_position.x = target_x
			$AimWarning.global_position.x = target_x
			$AimWarning.show()
			
			
		animation_player.play(attack)
		if hand != null:
			await get_tree().create_timer(1.0).timeout
			$AimWarning.hide()
		await animation_player.animation_finished
	

func play_transition_attacks():
	var spots := $TransitionSpawns.get_children()
	spots.shuffle()
	
	for i in range(2):
		var spot := spots[i] as Marker2D
		var warning := spot.get_node("Warning") as Sprite2D
		
		warning.show()
		await get_tree().create_timer(0.8).timeout
		warning.hide()
		
		var gyoza := gyoza_scene.instantiate() as Node2D
		add_child(gyoza)
		gyoza.global_position = spot.global_position
		gyoza.call("start_attack", $Player)
		
		await  get_tree().create_timer(3.0).timeout
		if is_instance_valid(gyoza):
			gyoza.queue_free()
		
	
		


func _on_soy_bottle_left_body_entered(body: Node2D) -> void:
	var player := body as CharacterBody2D
	if player == null or player != $Player or not $SoyBottleLeft.visible:
		return

	
	$SoyBottleLeft.hide()
	$SoyBottleLeft.set_deferred("monitoring", false)
	player.call("bounce_from_soy")
	player.velocity.x = absf(player.velocity.x)
	
	chef.frame = 2
	
	await get_tree().create_timer(2.5).timeout
	get_tree().change_scene_to_packed(ending_scene)
	
func _physics_process(delta: float) -> void:
	if $SoyBottleLeft.visible and $SoyBottleLeft.overlaps_body($Player):
		_on_soy_bottle_left_body_entered($Player)
	
	
