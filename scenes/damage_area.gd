extends Area2D

@export var damage = 25

func _on_body_entered(body: Node2D):
	if body.is_in_group("player"):
		body.take_damage(damage)
	
