extends Node

@export var body : Node2D
@export var knockback_distance : float = 100
@export var knockback_duration : float = 1
var _should_knockback : bool = false
var _target_position : Vector2
var _knockback_duration_delta : float
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_knockback_duration_delta = knockback_duration


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not _should_knockback:
		pass
	_process_movement()
	_knockback_duration_delta -= delta

func _process_movement():
	var character := body as CharacterBody2D
	if not character:
		#Objects position needs to be moved manually 
		#TODO: Implementation move back code
		pass
	character.velocity = abs(character.global_position - _target_position) / _knockback_duration_delta
	character.move_and_slide()
	if body.global_position == _target_position:
		_should_knockback = false
	

func knockback(direction: Vector2):
	_should_knockback
	if get_owner().is_processing_input():
		get_owner().set_process_input(false)
	_target_position = body.global_position + (direction.normalized() * knockback_distance)	
