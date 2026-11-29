class_name Layers
extends RefCounted
## Physics layer bits. Set collision_layer and collision_mask from these, never raw numbers.

## The pool's outer rock walls. Every creature collides with them.
const WALLS: int = 1
## The rocks on the pool floor. Only creatures with blocked_by_rocks collide with them.
const ROCKS: int = 2
## Creatures. They don't collide with each other.
const CREATURES: int = 4
