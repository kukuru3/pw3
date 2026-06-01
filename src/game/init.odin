package game

init_all :: proc() {
	init_datamodel_memory()
	hardcode_blueprints()

	load_units()

	freeze_declarations() // we do not freeze the string vault just yet

	populate_factions()
	transform_initsystem(&gamestate.transforms)
	generate_starting_units()
}

cleanup_all :: proc() {
	release_all_datamodel_memory()
}

@(private = "file")
populate_factions :: proc() {
	gamestate.world_faction = create_faction("world", "888888")
	create_faction("player", "4040c0")
	create_faction("enemy", "c03030")
}

@(private = "file")
create_faction :: proc(name: string, cdecl: ColorDeclaration) -> RefFaction {
	key, ptr := xinsert(&repos.factions, Faction{name = name, primary_color = process_color(cdecl)})
	return key
}

@(private = "file")
find_blueprint :: proc(name: string) -> ^UnitDeclaration {
	for &k, idx in rules.units.data {
		if str_get(k.name) == name do return &k
	}
	return nil
}

@(private = "file")
hardcode_blueprints :: proc() {
	decl := create_unit_decl("Testing")
	part := append_part(decl, "SpinnyThingie", 0)
}

@(private = "file")
generate_starting_units :: proc() {
	spawn("Testing", {}, repos.factions.refs[1])
	spawn("Testing", {30, 0, 0}, repos.factions.refs[2])
	spawn("Testing", {0, 0, 20}, repos.factions.refs[2])
	spawn("Testing", {0, 20, 0}, repos.factions.refs[0])
}

// in the future, we may want to disambiguate between mid-mission instantiation and on-startup instantiation
spawn :: proc(blueprint_id: string, pos: vec3, faction_id: RefFaction) -> ^Unit {
	refunit, ok2 := build_unit(RefUnitDecl{index = 0})
	if !ok2 do return nil

	unit := resolve_dyn_forced(refunit)
	unit.faction = faction_id
	unit.pose = {
		position = pos,
		rotation = quaternion128(1),
	}
	return unit
}
