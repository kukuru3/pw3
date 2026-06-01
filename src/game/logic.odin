package game

import "krog:genmap"


game_tick :: proc() { 	// entire game logic on a fixed loop
	for &unit in repos.units.values {
		tick_unit(&unit) // in true ecs this does not exist
	}

	fit_for_removal :: proc(u: Unit) -> bool {
		if u.health != nil do return u.bookkeeping.time_dead > 1000 // we are a wreck for several seconds
		return false
	}
	genmap.remove_where(&repos.units, fit_for_removal)

	// every unit root part inherits the unit's world position and rotation.
	// this should be done before propagation
	for &u in repos.units.values {
		n := len(u.structure.parts)
		if n > 1 {
			nd := get_transformnode(&u, 0)
			nd.world = u.pose
			// nd.dirty = true
			// get_transformnode(&u, 0).world = u.pose
		}
	}

	transform_propagate(&gamestate.transforms)
}

tick_unit :: proc(unit: ^Unit) {
	unit.bookkeeping.age += 1

	val, ok := unit.health.?
	if ok && val.current_hp <= 0 do unit.bookkeeping.time_dead += 1

}
