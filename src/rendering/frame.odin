package rendering

import "core:fmt"
import "core:math"
import "core:math/linalg"
import "game:data"
import "game:mission"

import krmath "krog:math"
import rl "vendor:raylib"
import rlgl "vendor:raylib/rlgl"


render_all :: proc() {
	is_alt := rl.IsKeyDown(.LEFT_ALT) || rl.IsKeyDown(.RIGHT_ALT)
	pan, orbt := rl.IsMouseButtonDown(.MIDDLE), rl.IsMouseButtonDown(.RIGHT) && is_alt
	camera_update(&camera, pan, orbt)

	rl.BeginMode3D(mission_cam)

	_render_grid()
	_render_units()

	rl.EndMode3D()

	_render_screenspace()
	// f0 :: proc(v: [3]f32) -> cstring {
	// 	return fmt.ctprintf("(%f %f %f)", v.x, v.y, v.z)
	// }

	// diag := fmt.ctprint("cam", f0(mission_cam.position), f0(mission_cam.target), f0(mission_cam.up))
	// rl.DrawText(diag, 20, 200, 16, rl.GREEN)
}

@(private = "file")
_render_units :: proc() {
	for p in mission.repos.parts.values {
		_draw_part(p)
	}

	for &u in mission.repos.units.values {
		if uistate.units[u.key].selected {
			tc, ok := u.orders.target.(mission.vec3)
			if ok {
				rlgl.Begin(rlgl.LINES); rlgl.Color4ub(0, 100, 100, 255)
				rlgl.Vertex3f(u.pose.position.x, u.pose.position.y, u.pose.position.z)
				rlgl.Vertex3f(tc.x, tc.y, tc.z)
				rlgl.End()

				// a := mission.angle_to({}, tc)
				// fmt.println("Angle is ", a)
			}
		}
	}

}

@(private = "file")
_render_grid :: proc() {
	rlgl.Begin(rlgl.LINES)
	rlgl.Color4ub(255, 255, 255, 60)

	for i in -10 ..= 10 {
		rlgl.Vertex3f(-40, 0, f32(i) * 4)
		rlgl.Vertex3f(40, 0, f32(i) * 4)
	}

	for i in -10 ..= 10 {
		rlgl.Vertex3f(f32(i) * 4, 0, -40)
		rlgl.Vertex3f(f32(i) * 4, 0, 40)
	}

	rlgl.Color4ub(255, 0, 0, 255)
	rlgl.Vertex3f(0, 0, 0)
	rlgl.Vertex3f(20, 0, 0)

	rlgl.Color4ub(55, 55, 255, 255)
	rlgl.Vertex3f(0, 0, 0)
	rlgl.Vertex3f(0, 0, 20)

	rlgl.Color4ub(0, 200, 0, 255)
	rlgl.Vertex3f(0, 0, 0)
	rlgl.Vertex3f(0, 20, 0)

	rlgl.End()
}

@(private)
_render_screenspace :: proc() {
	if uistate.mode == .DragBox {
		min := linalg.min(uistate.rectstart, uistate.lastgoodmousepos)
		max := linalg.max(uistate.rectstart, uistate.lastgoodmousepos)
		rl.DrawRectangleLinesEx({min.x, min.y, max.x - min.x, max.y - min.y}, 1, withalpha(rl.SKYBLUE, 0.5))
	}
	// render stuff in screenspace (including all the text)
}

_draw_part :: proc(part: mission.Part) {
	unit := mission.resolve_dyn_forced(part.unit)
	p := part.worldpose

	unitname := str_get(data.resolve_decl(unit.blueprint).name)
	f := mission.resolve_dyn_forced(unit.faction)
	bp := data.resolve_decl(unit.blueprint)

	decl := bp.structure[part.index]
	#partial switch decl.graphics {
		case .Circle: {
					_circle3d(p.position, mul(vec3{0, 1, 0}, p.rotation), decl.sizes[0], f.primary_color)
				}
		case .FilledTriangle: {
					_draw_tri_filled(p, decl.sizes[0], decl.sizes[1], decl.sizes[2], f.primary_color)
				}
		case .Triangle: {
					_draw_tri_hollow(p, decl.sizes[0], decl.sizes[1], decl.sizes[2], f.primary_color)
				}
		case .Rect: {
					_draw_rect(p, decl.sizes[0], decl.sizes[1], f.primary_color)
				}
		case .Rotor: {
					_draw_rotor(p, decl.sizes[0], decl.sizes[1], f.primary_color, 3)
				}
	}
}

_draw_rotor :: proc(pose: Pose, radius: f32, speed: f32, color: Color, blades: int) {

	// v0 := mul(vec3{}, pose)
	rlgl.Color4ub(color.r, color.g, color.b, color.a)

	rlgl.Begin(rlgl.LINES)
	for i in 0 ..< blades {
		angle := f32(i) / f32(blades) * 180
		rot := krmath.euler({0, angle, 0})
		a := krmath.mul(vec3{0, 0, radius}, rot); a = mul(a, pose)
		b := krmath.mul(vec3{0, 0, -radius}, rot); b = mul(b, pose)
		// rlgl.Vertex3f(v0.x, v0.y, v0.z)
		rlgl.Vertex3f(a.x, a.y, a.z)
		rlgl.Vertex3f(b.x, b.y, b.z)
	}
	rlgl.End()
}

_draw_rect :: proc(pose: Pose, width: f32, height: f32, color: Color) {
	half_width := width * 0.5
	half_height := height * 0.5

	v1 := mul(vec3{-half_width, 0, -half_height}, pose)
	v2 := mul(vec3{half_width, 0, -half_height}, pose)
	v3 := mul(vec3{half_width, 0, half_height}, pose)
	v4 := mul(vec3{-half_width, 0, half_height}, pose)

	rlgl.Begin(rlgl.LINES)
	rlgl.Color4ub(color.r, color.g, color.b, color.a)

	rlgl.Vertex3f(v1.x, v1.y, v1.z)
	rlgl.Vertex3f(v2.x, v2.y, v2.z)

	rlgl.Vertex3f(v2.x, v2.y, v2.z)
	rlgl.Vertex3f(v3.x, v3.y, v3.z)

	rlgl.Vertex3f(v3.x, v3.y, v3.z)
	rlgl.Vertex3f(v4.x, v4.y, v4.z)

	rlgl.Vertex3f(v4.x, v4.y, v4.z)
	rlgl.Vertex3f(v1.x, v1.y, v1.z)

	rlgl.End()
}

@(private)
_circle3d :: proc(pos: vec3, up: vec3, radius: f32, color: Color, segments: u32 = 12) {
	right: vec3 = linalg.normalize(linalg.cross(up, abs(up.x) < 0.9 ? vec3{1, 0, 0} : vec3{0, 1, 0}))
	forward: vec3 = linalg.normalize(linalg.cross(up, right))
	// rl.Begin()
	rlgl.Begin(rlgl.LINES)
	rlgl.Color4ub(color.r, color.g, color.b, color.a)

	prev := pos + right * radius
	for i in 1 ..= segments {
		t := f32(i) / f32(segments) * 2 * math.PI
		point := pos + (right * math.cos(t) + forward * math.sin(t)) * radius
		rlgl.Vertex3f(prev.x, prev.y, prev.z)
		rlgl.Vertex3f(point.x, point.y, point.z)
		prev = point
	}
	rlgl.End()
}

@(private)
_draw_tri_filled :: proc(pose: Pose, len, wdt, rear: f32, color: Color) {
	a := len * vec3{0, 0, 1}
	x := wdt * vec3{1, 0, 0}
	b := -rear * vec3{0, 0, -1}

	rlgl.Begin(rlgl.TRIANGLES)
	rlgl.Color4ub(color.r, color.g, color.b, color.a)
	_vertex(pose, a)
	_vertex(pose, b + x)
	_vertex(pose, b - x)
	rlgl.End()
}

@(private)
_draw_tri_hollow :: proc(pose: Pose, len, wdt, rear: f32, color: Color) {
	a := len * vec3{0, 0, 1}
	x := wdt * vec3{1, 0, 0}
	b := -rear * vec3{0, 0, -1}

	v1 := mul(a, pose)
	v2 := mul(b + x, pose)
	v3 := mul(b - x, pose)

	v :: proc(v: vec3) {
		rlgl.Vertex3f(v.x, v.y, v.z)
	}

	rlgl.Begin(rlgl.LINES)
	rlgl.Color4ub(color.r, color.g, color.b, color.a)

	v(v1); v(v2)
	v(v2); v(v3)
	v(v3); v(v1)

	rlgl.End()
}

@(private)
_vertex :: #force_inline proc(pose: Pose, offset: vec3) {
	v := mul(offset, pose)
	rlgl.Vertex3f(v.x, v.y, v.z)
}
