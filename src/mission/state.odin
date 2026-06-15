package mission

import "krog:genmap"

gamestate: Gamestate
repos: GameRepos
player_ui_state: PlayerUIState // useful stuff, maintained from outside / ui

GameRepos :: struct {
	units:    Pool(Unit),
	parts:    Pool(Part),
	factions: Pool(Faction),
}

@(private = "file")
TimePhase :: enum {
	Unknown,
	Tick,
	Render,
}

Time :: struct {
	tick:      i32,
	wallclock: f32,
	gametime:  f32,
	interp:    f32,
	paused:    bool,
	phase:     TimePhase,
}

Gamestate :: struct {
	world_faction: Key(Faction),
	time:          Time,
}

init_mission_state :: proc() {
	genmap.init(&repos.units)
	genmap.init(&repos.parts)
	genmap.init(&repos.factions)
}

teardown_mission_state :: proc() {
	genmap.destroy(&repos.units)
	genmap.destroy(&repos.parts)
	genmap.destroy(&repos.factions)
}

// resolves a dynamic index based on its type T
// dynamic data lives in repos
resolve_dyn :: proc(k: $K/genmap.Key($T)) -> (ptr: ^T, ok: bool) {
	when T == Unit {
		return xget(&repos.units, k)
	} else when T == Part {
		return xget(&repos.parts, k)
	} else when T == Faction {
		return xget(&repos.factions, k)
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
