package rendering

import "core:fmt"
import "core:math"
import "core:math/linalg"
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

			for k, &v in units_uidata do v.selected = false

			for refu in selected {
				data := units_uidata[refu]
				data.selected = true
				units_uidata[refu] = data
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

	for ref, uidata in units_uidata {
		if uidata.screenspace_position.x >= min.x &&
		   uidata.screenspace_position.y >= min.y &&
		   uidata.screenspace_position.x <= max.x &&
		   uidata.screenspace_position.y <= max.y {
			append(&result, ref)
		}
	}
	return result[:]
}
