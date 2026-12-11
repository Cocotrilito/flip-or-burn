extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var hits := 0
var stomped_this_round := false


# random knifes and gyozas
@export var knife_scene: PackedScene
@export var gyoza_scene: PackedScene



func _ready():
	$HandRight.hide()
	$HandRight/slam_right.set_deferred("monitoring", false)
	$HandRight/stomp.set_deferred("monitoring", false)
	$SoyBottleRight.hide()
	$SoyBottleRight.monitoring = false
	$Stain1.hide()
	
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
	$Stain1.show()
	
	await get_tree().create_timer(1.5).timeout
	await play_transition_attacks()
	
	$HandRight.show()
	$HandRight/slam_right.set_deferred("monitoring", true)
	$HandRight/stomp.set_deferred("monitoring", true)
	
	await fight_hand(&"hand_r_slam")
	
	$HandRight.hide()
	$HandRight/slam_right.set_deferred("monitoring", false)
	$HandRight/stomp.set_deferred("monitoring", false)

	
func fight_hand(attack: StringName):
	hits = 0
	while hits < 3:
		stomped_this_round = false
		animation_player.play(attack)
		await animation_player.animation_finished
	

func play_transition_attacks():
	var attacks: Array[PackedScene] = [knife_scene, gyoza_scene]
	attacks.shuffle()
	
	var spots := $TransitionSpawns.get_children()
	spots.shuffle()
	
	for i in range(attacks.size()):
		var hazard := attacks[i].instantiate() as Node2D
		var spot := spots[i] as Marker2D
		add_child(hazard)
		hazard.global_position = spot.global_position
		hazard.call("start_attack", $Player)
		
		await  get_tree().create_timer(3.0).timeout
		if is_instance_valid(hazard):
			hazard.queue_free()
		
	
		
