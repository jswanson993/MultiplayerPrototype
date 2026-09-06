extends CharacterBody2D

var speed = 300.0
@export var max_health = 100.0
var current_health = 0
var client_input := Vector2.ZERO
var current_weapon : Node
var tags = []
signal died(player)
var moves = []

@export var input: PlayerInput
@export var movement: PlayerMovement
@onready var rollback_synchronizer = $RollbackSynchronizer

@export var player_id := 1:
	set(id):
		player_id = id
		input.set_multiplayer_authority(id)
		movement.set_multiplayer_authority(id)

func _ready() -> void:
	# Set starting weapon to hand
	current_weapon = $WeaponPoint/Hand
	current_health = max_health
	# Set camera to player camera
	if name == str(multiplayer.get_unique_id()):
		$Camera2D.make_current() 
	else:
		$Camera2D.enabled = false

	rollback_synchronizer.process_settings()

func _rollback_tick(delta, tick, is_fresh):
	movement.apply_movement_from_input(input.movement)
	movement.apply_rotation_from_input(input.rotation)
	_get_attack_from_input()

	
func _get_attack_from_input():
	if not current_weapon.has_method("use"):
		return
	if input.is_attacking:
		current_weapon.use()

## Picks up item and equips it
func pickup(item: PackedScene):
	if multiplayer.is_server():
		server_pickup.rpc(item.resource_path)

@rpc("authority", "call_local", "reliable")
func server_pickup(item_path: String):
	var item = load(item_path)
	current_weapon.queue_free()
	current_weapon = item.instantiate()
	current_weapon.set_name("weapon")
	$WeaponPoint.add_child(current_weapon)
	
## Reduces health by damage taken. When health hits zero player dies
func take_damage(damage: float):
	current_health -= damage;
	current_health = clamp(0, max_health, current_health)
	if(current_health == 0):
		if multiplayer.is_server():
			died.emit(self)
