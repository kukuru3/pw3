package mission

import "core:fmt"
import "game:data"
import km "krog:math"

build_unit :: proc(declkey: data.RefUnitDecl) -> (result_unitkey: RefUnit, ok: bool) {

	_unit := Unit {
		blueprint = declkey,
		structure = {parts = make([dynamic]RefPart, 0, 4)},
	}

	unitkey, unitptr := xinsert(&repos.units, _unit)
	unitptr.key = unitkey

	bp := data.resolve_decl(declkey)
	if bp == nil do return {}, false

	if maxhp, ok := bp.caps.max_hp.?; ok {
		unitptr.health = ExtHealth {
			max_hp     = maxhp,
			current_hp = maxhp,
		}
	}

	// build unit structure:
	keys := [data.MAX_PARTS]RefPart{} // helper array

	create_nodes := bp.num_parts > 1

	for i in 0 ..< bp.num_parts {
		part_bp := bp.structure[i]

		created_part := Part {
			index = u8(i),
			unit = unitkey,
			localpose = {position = part_bp.offset, rotation = km.euler(part_bp.euler)},
		}

		key_thispart, part := xinsert(&repos.parts, created_part)
		keys[i] = key_thispart

		if _, ok := bp.movement.airplane.?; ok {

		}

		unitptr.motor = TankMotor{}

		append(&unitptr.structure.parts, key_thispart)
	}

	return unitkey, true
}
