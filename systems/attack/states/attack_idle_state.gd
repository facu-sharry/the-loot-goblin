extends AttackState
class_name AttackIdleState

# Resting state of the attack machine. While the player is not attacking, the
# attack FSM stays here so the animation resolver can fall back to movement.
func _init(p_name: String):
	name = p_name