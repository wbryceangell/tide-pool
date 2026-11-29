class_name Food
extends RefCounted
## How creatures find and eat pellets, which the pool owns.
## Every pellet node is a Node2D in group GROUP with:
##   var stage: int           SINKING or LANDED
##   func try_eat(species: StringName) -> bool
## try_eat returns true for the first caller only; the pellet then emits Events.food_eaten and leaves.
## A creature only eats a pellet whose stage matches its CreatureData.feeds
## (WATER eats SINKING, FLOOR eats LANDED).

const GROUP: StringName = &"pellets"

enum { SINKING, LANDED }
