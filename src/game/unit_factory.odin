package game

import "core:fmt"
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
		part_declaration := decl.structure[i]

		created_part := Part {
			index = u8(i),
			unit  = unitkey,
		}

		key_thispart, part := xinsert(&repos.parts, created_part)
		keys[i] = key_thispart

		append(&unitptr.structure.parts, key_thispart)

		if create_nodes {
			nodekey, node := transform_create(&gamestate.transforms)
			part.key_transformnode = nodekey
			node.local = Pose {
				position = part_declaration.offset,
				rotation = euler(part_declaration.euler),
			}

			fmt.println("Part no. ", i, "has parent index ", part_declaration.parent_index)

			if part_declaration.parent_index >= 0 {
				ptr_parent_part, ok := resolve_dyn(keys[part_declaration.parent_index])

				fmt.println("This index has PARTKEY:", printkey(keys[part_declaration.parent_index]))

				if ptr_parent_part == nil do panic("parent expected to exist")

				parent_transform_node_key := ptr_parent_part.key_transformnode
				if !is_zero_key(parent_transform_node_key) {
					fmt.println("parent transform exists at NODEKEY:", printkey(parent_transform_node_key))
					transform_reparent(&gamestate.transforms, part.key_transformnode, parent_transform_node_key, .KeepLocalTransform)
				} else {
					fmt.println("parent transform does not exist at specified key", printkey(parent_transform_node_key))
				}
			}
		}
	}

	return unitkey, true
}
