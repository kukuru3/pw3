package game

import "krog:genmap"

GameTime :: struct {
	tick:      i32,
	wallclock: f32,
	gametime:  f32,
	interp:    f32,
	paused:    bool,
}


game_tick :: proc() { 	// entire game logic on a fixed loop
	for &unit in repos.units.values {
		tick_unit(&unit) // in true ecs this does not exist
	}

	fit_for_removal :: proc(u: Unit) -> bool {
		if u.health != nil do return u.bookkeeping.time_dead > 1000 // we are a wreck for several seconds
		return false
	}
	genmap.remove_where(&repos.units, fit_for_removal)

	transform_propagate(&gamestate.transforms)
}

tick_unit :: proc(unit: ^Unit) {
	unit.bookkeeping.age += 1

	val, ok := unit.health.?
	if ok && val.current_hp <= 0 do unit.bookkeeping.time_dead += 1

}
