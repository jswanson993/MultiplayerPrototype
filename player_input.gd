class_name PlayerInput
extends BaseNetInput

var movement: Vector2 = Vector2.ZERO
var rotation: Vector2 = Vector2.ZERO
var is_attacking: bool = false
var _is_attacking_buffer: bool = false

var _movement_buffer: Vector2 = Vector2.ZERO
var _movement_samples: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	NetworkTime.after_tick.connect(func(_dt, _t): _gather_always())
	
	if get_multiplayer_authority() != multiplayer.get_unique_id():
		set_process(false)
		set_physics_process(false)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	if Input.is_action_just_pressed("ui_attack"):
		_is_attacking_buffer = true
	_movement_buffer += Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down"),
	)
	_movement_samples += 1

func _gather():
	if not is_multiplayer_authority():
		return
	if _movement_samples > 0:
		movement = _movement_buffer / _movement_samples
	else:
		movement = Vector2.ZERO
	rotation = get_owner().get_global_mouse_position()
	_movement_buffer = Vector2.ZERO
	_movement_samples = 0

func _gather_always():
	is_attacking = _is_attacking_buffer
	_is_attacking_buffer = false
