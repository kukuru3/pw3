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

	// how pixel wars 2 did it:
	// 1. it would call ProcessUnitEvent(eEventRegularUpdate), which would basically set intents.
	//   this is closest to the high-level AI: it "reads" the current action and writes the intent to maintain it.
	//   this layer ONLY sets destinations and targets.
	//   NOTE: this step only took place once every N frames. Because AI was computationally expensive back then.
	// 2. SetUnitMotion would be called. This would take into account the current unit's pose etc. and the target
	//   (as computed out in step 1) and fills the motion structure: speed, angle, vertangle, momentum.
	// 3. the procedure that called steps 1 and 2 now chews on the motion structure
	//   to apply real deltas to the unit itself.

	// in our new paradigm, we would simply:
	// call unit_think() every tick (can still be staggered!)
	// call update_motor for the unit's motor if one exists. the motor will set the movement struct - I like that approach!
	//   - by necessity it follows that most motors are not dumb "turn then move" engines, but rather more complex
	//     things which may introduce "phases" on how to approach the destination.
	//     They may even implement an internal state machine of sorts - for example, the bombing run.

	motion_type := determine_motion_type(unit)
	switch motion_type {
		case .None: // do nothing, we are dead or otherwise immobile
		case .ActivelySteered: tick_motor(unit)
		case .DeathSpiral: {} 	// todo: implement
		case .Paradrop: {} 	// todo: implement
		// we are shot down and spiraling out of control. We want to keep t
	}

	// update part positions etc.
	for &part in list_unit_parts(unit) {
		unitbp := data.resolve_decl(unit.blueprint)
		partbp := unitbp.structure[part.index]
		if partbp.graphics == .Rotor {
			spd := partbp.sizes[1]
			part.localpose.rotation *= km.euler({0, 1, 0} * partbp.sizes[1])
		}
	}
}


@(private)
unit_think_highlevel :: proc(unit: ^Unit) {
	// high level thinking - but really it boils down to determining Target

}

@(private)
determine_motion_type :: proc(unit: ^Unit) -> UnitMotionType {
	if .Dead in unit.status do return .None
	if .Shotdown in unit.status do return .DeathSpiral
	if .Paradropping in unit.status do return .Paradrop
	return .ActivelySteered
}

UnitMotionType :: enum {
	None,
	ActivelySteered,
	DeathSpiral,
	Paradrop,
}
