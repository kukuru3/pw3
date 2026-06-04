package mission
import "game:data"

init_mission :: proc() {
	populate_factions()
	// transform_initsystem(&gamestate.transforms)
	generate_starting_units()
	init_ui()
}

init_ui :: proc() {
	player_ui_state.selection = make([dynamic]RefUnit, 0, 50, context.allocator)
}

cleanup_all :: proc() {
	data.release_pinned_memory()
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
find_blueprint :: proc(name: string) -> ^data.UnitDeclaration {
	for &k, idx in data.rules.units {
		if data.str_get(k.name) == name do return &k
	}
	return nil
}

@(private = "file")
generate_starting_units :: proc() {
	u := spawn("Testing", {5, 0, 0}, repos.factions.refs[1])
	u.pose.rotation = euler({0, 45, 0})
}

// in the future, we may want to disambiguate between mid-mission instantiation and on-startup instantiation
spawn :: proc(blueprint_id: string, pos: vec3, faction_id: RefFaction) -> ^Unit {
	refunit, ok2 := build_unit(data.RefUnitDecl{index = 0})
	if !ok2 do return nil

	unit := resolve_dyn_forced(refunit)
	unit.faction = faction_id
	unit.pose = {
		position = pos,
		rotation = quaternion128(1),
	}
	return unit
}
