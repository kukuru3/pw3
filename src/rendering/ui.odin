package rendering

import "core:fmt"
import "core:math"
import "core:math/linalg"
import "game:mission"
import km "krog:math"
import rl "vendor:raylib"

UIMode :: enum {
	Normal,
	DragBox,
	Targeting, // you have selected an ability and are now in the process of selecting a target for it
}

UIState :: struct {
	mode:                     UIMode,
	lastgoodmousepos:         vec2,
	mousepos:                 Maybe(vec2),
	mousedelta:               Maybe(vec2),
	rectstart:                vec2,
	cursor_terrain_intersect: vec3,
	units:                    map[RefUnit]UnitUIData,
}

process_ui_logic :: proc() {
	sync_unit_uidata()

	newpos := rl.GetMousePosition()
	uistate.mousedelta = nil
	has_mouse_pos := true // handle window unfocus later

	if prevpos, ok := uistate.mousepos.?; ok {
		uistate.mousedelta = newpos - prevpos
	}

	uistate.mousepos = has_mouse_pos ? newpos : nil
	if has_mouse_pos do uistate.lastgoodmousepos = newpos

	if rl.IsMouseButtonPressed(.LEFT) {
		if uistate.mode == .Normal {
			uistate.rectstart = newpos
		}
	}

	if rl.IsMouseButtonDown(.LEFT) {
		d := km.dist(uistate.rectstart, newpos)
		if d > 4 {
			uistate.mode = .DragBox
		}
	}

	if rl.IsMouseButtonUp(.LEFT) {
		if uistate.mode == .DragBox {
			// select all in box per screenpos
			uistate.mode = .Normal
			selected := units_in_screenspace_box(uistate.rectstart, newpos)

			for k, &v in uistate.units do v.selected = false

			for refu in selected {
				data := uistate.units[refu]
				data.selected = true
				uistate.units[refu] = data
			}
		}

		if rl.IsMouseButtonPressed(.RIGHT) {
			if uistate.mode == .Normal {
				for k, &v in uistate.units {
					if v.selected {
						// for now just move the first selected unit to the clicked location, eventually we will have a proper order queue and this will be an order to move to the clicked location
						u := mission.resolve_dyn_forced(k)
						u.orders.target = uistate.cursor_terrain_intersect
						u.orders.action = .Move
						// u.pose.position = uistate.cursor_terrain_intersect
						break
					}
				}
			}
		}
	}

	// compute cursor-terrain intersect:
	if has_mouse_pos {
		ray := rl.GetScreenToWorldRay(newpos, mission_cam)
		terrain_pt: vec3 = {}
		terrain_up: vec3 = {0, 1, 0}
		dist_along_ray := km.dot(terrain_pt - ray.position, terrain_up) / km.dot(ray.direction, terrain_up) // I. uh, maybe this works idk
		if km.is_number(dist_along_ray) {
			uistate.cursor_terrain_intersect = ray.position + ray.direction * dist_along_ray
		}
	}
}

// slice returned is valid for this frame only, if you want to persist it, clone it elsewhere.
units_in_screenspace_box :: proc(a: vec2, b: vec2) -> []RefUnit {
	min := linalg.min(a, b)
	max := linalg.max(a, b)

	result := make([dynamic]RefUnit, 0, 32, context.temp_allocator)

	for ref, uidata in uistate.units {
		if uidata.screenspace_position.x >= min.x &&
		   uidata.screenspace_position.y >= min.y &&
		   uidata.screenspace_position.x <= max.x &&
		   uidata.screenspace_position.y <= max.y {
			append(&result, ref)
		}
	}
	return result[:]
}

get_selected_units :: proc() -> []RefUnit {
	result := make([dynamic]RefUnit, 0, 32, context.temp_allocator)
	for ref, uidata in uistate.units do if uidata.selected do append(&result, ref)
	return result[:]
}
