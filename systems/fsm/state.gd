extends Node
class_name State

var system

# When true, this state's animation takes precedence over the states of the
# entity's other state machines (e.g. an attack overrides walking). Only one
# active state per machine should claim this; the AnimationSystem resolver uses
# it to decide which machine drives the sprite.
var takes_animation_priority: bool = false

func enter(): pass
func exit(): pass
func update(_delta): pass
