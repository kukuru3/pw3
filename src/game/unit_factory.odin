package game


build_unit :: proc(declkey: Key(UnitDeclaration)) -> (result_unitkey: UnitRef, ok: bool) {

	_unit := Unit {
		blueprint = declkey,
		structure = {parts = make([dynamic]PartRef, 0, 4)},
	}

	unitkey, unitptr := xinsert(&unit_repo, _unit)
	unitptr.key = unitkey

	decl := resolve(declkey)
	if decl == nil do return {}, false

	if maxhp, ok := decl.caps.max_hp.?; ok {
		unitptr.health = ExtHealth {
			max_hp     = maxhp,
			current_hp = maxhp,
		}
	}

	// build unit structure:
	keys := [MAX_PARTS]PartRef{} // helper array

	create_nodes := decl.num_parts > 1

	for i in 0 ..< decl.num_parts {
		part_decl := decl.structure[i]

		part := Part {
			index = u8(i),
			unit  = unitkey,
		}

		partkey, partptr := xinsert(&part_repo, part)
		keys[i] = partkey

		append(&unitptr.structure.parts, partkey)

		if create_nodes {
			transform_node_key := transform_create(&gamestate.transforms)
			partptr.transform_node = transform_node_key
			part_tn := resolve(transform_node_key)

			part_tn.local = part_decl.base_offset

			if part_decl.parent_index >= 0 {
				parent_part := resolve(keys[part_decl.parent_index])
				assert(parent_part != nil, "Something wrong with index hierarchy of parts")
				parent_transform_node_key, ok := parent_part.transform_node.?
				if ok {
					transform_reparent(&gamestate.transforms, partptr.transform_node.?, parent_transform_node_key, .KeepLocalTransform)
				}
			}
		}

	}

	return unitkey, true
}
