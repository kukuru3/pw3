package game

import "game:data"

build_unit :: proc(declkey: data.RefUnitDecl) -> (result_unitkey: RefUnit, ok: bool) {

	_unit := Unit {
		blueprint = declkey,
		structure = {parts = make([dynamic]RefPart, 0, 4)},
	}

	unitkey, unitptr := xinsert(&repos.units, _unit)
	unitptr.key = unitkey

	decl := data.resolve_decl(declkey)
	if decl == nil do return {}, false

	if maxhp, ok := decl.caps.max_hp.?; ok {
		unitptr.health = ExtHealth {
			max_hp     = maxhp,
			current_hp = maxhp,
		}
	}

	// build unit structure:
	keys := [data.MAX_PARTS]RefPart{} // helper array

	create_nodes := decl.num_parts > 1

	for i in 0 ..< decl.num_parts {
		part_decl := decl.structure[i]

		part := Part {
			index = u8(i),
			unit  = unitkey,
		}

		partkey, partptr := xinsert(&repos.parts, part)
		keys[i] = partkey

		append(&unitptr.structure.parts, partkey)

		if create_nodes {
			transform_node_key := transform_create(&gamestate.transforms)
			partptr.transform_node = transform_node_key
			part_tn := resolve_dyn_forced(transform_node_key)

			part_tn.local = part_decl.base_offset

			if part_decl.parent_index >= 0 {
				parent_part := resolve_dyn_forced(keys[part_decl.parent_index])
				parent_transform_node_key := parent_part.transform_node
				if !is_zero_key(parent_transform_node_key) {
					transform_reparent(&gamestate.transforms, partptr.transform_node, parent_transform_node_key, .KeepLocalTransform)
				}
			}
		}

	}

	return unitkey, true
}
