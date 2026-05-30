package game

import "game:mem"

init_all :: proc() {
	init_repos()
	hardcode_blueprints()
	populate_factions()
	transform_initsystem(&gamestate.transforms)

	generate_starting_units()

	test_arena()

}

cleanup_all :: proc() {
	release_all_datamodel_memory()
}

test_arena :: proc() {
	// arena : mem.ProtectedArena
	// arena := mem.build_protected_arena()
	//
	init_datamodel_memory()
}

@(private = "file")
populate_factions :: proc() {
	gamestate.world_faction = create_faction("world", "888888")
	create_faction("player", "4040c0")
	create_faction("enemy", "c03030")
}

@(private = "file")
create_faction :: proc(name: string, cdecl: ColorDeclaration) -> FactionRef {
	key, ptr := xinsert(&faction_repo, Faction{name = name, primary_color = process_color(cdecl)})
	return key
}

@(private = "file")
find_blueprint :: proc(name: string) -> ^UnitDeclaration {
	for &k in unit_declaration_repo.values {
		if k.name == name do return &k
	}
	return nil
}

find_blueprint_key_by_name :: proc(name: string) -> (key: Key(UnitDeclaration), ok: bool) {
	for &k, idx in unit_declaration_repo.values {
		if k.name == name do return unit_declaration_repo.refs[idx], true
	}
	return {}, false
}

@(private = "file")
hardcode_blueprints :: proc() {
	decl := create_unit_decl("Testing")
	part := append_part(decl, "SpinnyThingie", 0)
}

@(private = "file")
generate_starting_units :: proc() {
	bp := find_blueprint("Testing")
	assert(bp != nil)

	spawn("Testing", {}, faction_repo.refs[1])
	spawn("Testing", {30, 0, 0}, faction_repo.refs[2])
	spawn("Testing", {0, 0, 20}, faction_repo.refs[2])
	spawn("Testing", {0, 20, 0}, faction_repo.refs[0])
}

// advanced unit creation:
// spawned : unexplained origin.
// built : this has been built by a builder

spawn :: proc(blueprint_id: string, pos: vec3, faction_id: FactionRef) -> ^Unit {
	bp, ok := find_blueprint_key_by_name(blueprint_id)
	if !ok do panic("blueprint not found")

	refunit, ok2 := build_unit(bp)
	if !ok2 do return nil

	unit := resolve(refunit)
	unit.faction = faction_id
	unit.pose = {
		position = pos,
		rotation = quaternion128(1),
	}
	return unit
}
