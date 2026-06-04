package mission

import "krog:genmap"
gamestate: struct {
	time:          struct {
		tick:      i32,
		wallclock: f32,
		gametime:  f32,
		interp:    f32,
		paused:    bool,
	},
	world_faction: Key(Faction),
}


GameRepos :: struct {
	units:    Pool(Unit),
	parts:    Pool(Part),
	factions: Pool(Faction),
}
repos: GameRepos

init_mission_state :: proc() {
	genmap.init(&repos.units)
	genmap.init(&repos.parts)
	genmap.init(&repos.factions)
	// genmap.init(&repos.transforms)
}

teardown_mission_state :: proc() {
	genmap.destroy(&repos.units)
	genmap.destroy(&repos.parts)
	genmap.destroy(&repos.factions)
	// genmap.destroy(&repos.transforms)
}

RefUnit :: genmap.Key(Unit)
RefPart :: genmap.Key(Part)
RefFaction :: genmap.Key(Faction)
// RefTransform :: genmap.Key(Node)

// resolves a dynamic index based on its type T
// dynamic data lives in repos
resolve_dyn :: proc(k: $K/genmap.Key($T)) -> (ptr: ^T, ok: bool) {
	when T == Unit {
		return xget(&repos.units, k)
	} else when T == Part {
		return xget(&repos.parts, k)
	} else when T == Faction {
		return xget(&repos.factions, k)
		// } else when T == Node {
		// 	return xget(&repos.transforms, k)
	}
	return nil, false
}

resolve_dyn_forced :: proc(key: $K/genmap.Key($T)) -> ^T {
	return resolve_dyn(key) or_else panic("Forced resolve of key failed")
}

// this does NOT guarantee that the key points to a valid item
is_zero_key :: proc(key: $K/genmap.Key($I)) -> bool {
	return key.gen == 0 && key.index == 0
}


PlayerUIState :: struct {
	selection: [dynamic]RefUnit,
}

player_ui_state: PlayerUIState
