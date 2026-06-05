package rendering

import "core:math/linalg"
import km "krog:math"
import rl "vendor:raylib"

UIMode :: enum {
	Normal,
	DragBox,
	Targeting, // you have selected an ability and are now in the process of selecting a target for it
}

UIState :: struct {
	mode:             UIMode,
	lastgoodmousepos: vec2,
	mousepos:         Maybe(vec2),
	mousedelta:       Maybe(vec2),
	rectstart:        vec2,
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
			get_in_box(uistate.rectstart, newpos)
		}
	}
}

// slice returned is valid for this frame only, if you want to persist it, clone it elsewhere.
get_in_box :: proc(a: vec2, b: vec2) -> []RefUnit {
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
