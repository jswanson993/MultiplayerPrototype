class_name PlayerMovement
extends Node

@export var speed = 300
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process(false)
	set_physics_process(false)

func apply_movement_from_input(direction: Vector2):
	if get_owner() is not CharacterBody2D:
		return
		
	var character = get_owner()
	if direction:
		character.velocity = direction.normalized() * speed
	else:
		character.velocity.x = move_toward(character.velocity.x, 0, speed)
		character.velocity.y = move_toward(character.velocity.y, 0, speed)
		
	character.velocity *= NetworkTime.physics_factor
	character.move_and_slide()
	character.velocity /= NetworkTime.physics_factor

func apply_rotation_from_input(rotation: Vector2):	
	if get_owner() is not Node2D:
		return
		
	get_owner().look_at(rotation)
