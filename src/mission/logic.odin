package mission

import "game:data"
import "krog:genmap"
import km "krog:math"


game_tick :: proc() { 	// entire game logic on a fixed loop
	for &unit in repos.units.values {
		tick_unit(&unit) // in true ecs this does not exist
	}

	fit_for_removal :: proc(u: Unit) -> bool {
		if u.health != nil do return u.bookkeeping.time_dead > 1000 // we are a wreck for several seconds
		return false
	}
	genmap.remove_where(&repos.units, fit_for_removal)

	for &u in repos.units.values do propagate_transform(&u)
}

propagate_transform :: proc(unit: ^Unit) {
	decl := data.resolve_decl(unit.blueprint)
	for i in 0 ..< decl.num_parts {
		part := resolve_dyn_forced(unit.structure.parts[i])
		pi := decl.structure[i].parent_index
		parent_worldpose := unit.pose if pi < 0 else resolve_dyn_forced(unit.structure.parts[pi]).worldpose
		part.worldpose = km.mul(parent_worldpose, part.localpose)
	}
}

tick_unit :: proc(unit: ^Unit) {
	unit.bookkeeping.age += 1
	val, ok := unit.health.?
	if ok && val.current_hp <= 0 do unit.bookkeeping.time_dead += 1

	for &part in list_unit_parts(unit) {
		unitbp := data.resolve_decl(unit.blueprint)
		partbp := unitbp.structure[part.index]
		if partbp.graphics == .Rotor {
			spd := partbp.sizes[1]
			part.localpose.rotation *= km.euler({0, 1, 0} * partbp.sizes[1])
		}
	}
}
