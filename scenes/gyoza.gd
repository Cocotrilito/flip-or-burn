extends Node2D

func start_attack(player: Node2D):
	$CharacterBody2D._on_trigger_body_entered(player)
