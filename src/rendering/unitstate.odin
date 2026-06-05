package rendering

import "game:mission"
import "krog:genmap"
import rl "vendor:raylib"

UnitUIData :: struct {
	screenspace_position: vec2,
	selected:             bool,
}
RefUnit :: mission.RefUnit

units_uidata: map[RefUnit]UnitUIData

// O(n) list maintenance - not terrible, but nontrivial when unit counts go large.
// when that happens we will hook into unit lifecycle specifically, either in genmap itself
// or into our own build and destroy methods
@(private = "package")
sync_unit_uidata :: proc() {
	for ref in mission.repos.units.refs {
		if ref not_in units_uidata do units_uidata[ref] = {}
	}
	for ref, _ in units_uidata {
		if !genmap.has_ref(mission.repos.units, ref) do delete_key(&units_uidata, ref)
	}

	clear(&mission.player_ui_state.selection)

	for k, &v in units_uidata {
		u := mission.resolve_dyn_forced(k)
		v.screenspace_position = screenpos(u.pose.position)
		if v.selected do append(&mission.player_ui_state.selection, k)
	}
}

screenpos :: #force_inline proc(worldpos: vec3) -> vec2 {
	return rl.GetWorldToScreen(worldpos, mission_cam)
}
