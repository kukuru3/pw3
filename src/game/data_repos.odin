package game

// canonical data repositories for handle maps
// this is the only place we allow global logic state outside of state.odin
unit_repo: Pool(Unit)
part_repo: Pool(Part)
faction_repo: Pool(Faction)

transforms_repo: Pool(Node)

unit_declaration_repo: Pool(UnitDeclaration)

init_repos :: proc() {
	xinit(&unit_repo)
	xinit(&part_repo)
	xinit(&faction_repo)
	xinit(&transforms_repo)
	xinit(&unit_declaration_repo)
}

resolve :: proc(key: Key($T)) -> ^T {
	when T == Unit {
		unit, ok := xget(&unit_repo, key)
		if ok do return unit
	} else when T == Part {
		part, ok := xget(&part_repo, key)
		if ok do return part
	} else when T == Faction {
		faction, ok := xget(&faction_repo, key)
		if ok do return faction
	} else when T == Node {
		node, ok := xget(&transforms_repo, key)
		if ok do return node
	} else when T == UnitDeclaration {
    bp, ok := xget(&unit_declaration_repo, key)
    if ok do return bp
  }
	return nil
}


// Refs:
PartRef :: Key(Part)
UnitRef :: Key(Unit)
FactionRef :: Key(Faction)
NodeRef :: Key(Node)

RfPart :: Maybe(Key(Part))
RfUnit :: Maybe(Key(Unit))
RfFaction :: Maybe(Key(Faction))
RfNode :: Maybe(Key(Node))
RfUnitDecl :: Maybe(Key(UnitDeclaration))




// data structure:

// dynamic repos: handle maps. Game-time stuff. Things get deleted all the time.
// fixed repos: arrays etc. Load-time stuff. 

// note that the "load-time stuff" does not need to be loaded at game start (but we may as well since it's tiny)
// it ONLY NEEDS TO BE LOADED at thehe boundary time when the game layer gets initialized

// one thing is important: WE DO NOT EVER OBTAIN WRITABLE POINTERS TO FIXED DATA. 
