extends Node
class_name AnimationSystem

@onready var animator : AnimationPlayer = $"../AnimationPlayer"
@onready var sprite : Sprite2D = $"../Sprite2D"

var _body: CharacterBody2D

# Most recent state reported by each machine. The resolver below combines them.
var _movement_state: State
var _attack_state: State

func _ready():
	# Obtains the system associated node's entity object which extends 
	# from (or is) CharacterBody2D
	var specific_entity = get_parent()
	
	# Ensure we are working with a CharacterBody2D
	if specific_entity is CharacterBody2D:
		_body = specific_entity
		specific_entity.systems_ready.connect(_on_systems_ready)
	else:
		push_error("MovementSystem's associated Node must be child of CharacterBody2D")
		return

func _on_systems_ready(_movement: MovementSystem, _attack: AttackSystem, _anim: AnimationSystem):
	# Observe both machines: movement and attack.
	_body.movement_fsm.state_changed.connect(_on_movement_state_changed)
	_body.attack_fsm.state_changed.connect(_on_attack_state_changed)

	var movement = _body.get_node("MovementSystem")
	movement.facing_changed.connect(_on_facing_changed)
	
	# Seed with each machine's current state (they may have entered their
	# initial state before this signal fired), then resolve the first animation.
	_movement_state = _body.movement_fsm.current_state
	_attack_state = _body.attack_fsm.current_state
	_resolve_animation()

func _on_movement_state_changed(state: State):
	_movement_state = state
	_resolve_animation()

func _on_attack_state_changed(state: State):
	_attack_state = state
	_resolve_animation()

# Single place that decides which animation plays. Precedence: an active
# attack (attack > move) overrides the movement animation; otherwise the
# movement machine drives the sprite.
func _resolve_animation() -> void:
	if not animator:
		push_error("AnimationSystem: AnimationPlayer not found")
		return
	
	var shown: State = _movement_state
	if _attack_state != null and _attack_state.takes_animation_priority:
		shown = _attack_state
	
	if shown == null:
		return
	
	match shown.name:
		"Idle":
			animator.play("idle")
		"Move":
			animator.play("walk")
		"Dash":
			animator.play("dash")
		"Attack1":
			animator.play("attack1")

func _on_facing_changed(dir: Vector2):
	sprite.flip_h = dir.x < 0
