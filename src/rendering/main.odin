package rendering

import "core:fmt"
import "core:math"
import "core:math/linalg"
import "game:game"
import krmath "krog:math"
import rl "vendor:raylib"
import rlgl "vendor:raylib/rlgl"

render_all :: proc() {
	pan, orbt := rl.IsMouseButtonDown(.MIDDLE), rl.IsMouseButtonDown(.RIGHT)
	camera_update(&camera, pan, orbt)

	rl.BeginMode3D(rl_cam)
	_render_units()


	rl.EndMode3D()

	f0 :: proc(v: [3]f32) -> cstring {
		return fmt.ctprintf("(%f %f %f)", v.x, v.y, v.z)
	}

	diag := fmt.ctprint(
		"cam",
		// camera.phi,
		// camera.theta,
		// camera.distance,
		// f0(camera.target),
		f0(rl_cam.position),
		f0(rl_cam.target),
		f0(rl_cam.up),
	)
	rl.DrawText(diag, 20, 200, 16, rl.GREEN)
	// logic sets dirty flags
}

@(private = "file")
_render_units :: proc() {

	// every unit root part inherits the unit's world position and rotation
	for &u in game.repos.units.values {
    
    n := len(u.structure.parts)
    

		// u.structure.parts[0].transform_node.world = u.pose
		assert(n > 0, "Unit without at least one part not allowed")
    game.get_transformnode(&u, 0).world = u.pose
    
    // q.world = u.pose
    // game.get_transformnode(&u, 0) = u.pose
//		p := game.resolve_dyn(u.structure.parts[0]) or_continue
//		game.resolve_dyn_forced(p.transform_node).world = u.pose
	}

	for p in game.repos.parts.values {
		_draw_part(p)
	}
}

_draw_part :: proc(part: game.Part) {
	has_nodes := !game.is_zero_key(part.transform_node)
	unit := game.resolve_dyn_forced(part.unit)
	pose: game.Pose = unit.pose

	if has_nodes {
		pose = game.transform_getworldpose(game.gamestate.transforms, part.transform_node)
	}

	f := game.resolve_dyn_forced(unit.faction)

	bp := game.resolve_decl(unit.blueprint)

	decl := bp.structure[part.index]
	#partial switch decl.graphics {
		case .Circle: {
					// up := krmath.mul(game.vec3{0, 1, 0}, pose.rotation)
					// fmt.println(pose.rotation, up)
					// rl.DrawCircle3D(pose.position, decl.sizes[0], {0, 0, 1}, game.gamestate.time.gametime * 1000, f.primary_color)
					//
					_circle3d(pose.position, mul(vec3{0, 1, 0}, pose.rotation), decl.sizes[0], f.primary_color)
				}
		case .FilledTriangle: {
					_draw_tri_filled(pose, decl.sizes[0], decl.sizes[1], decl.sizes[2], f.primary_color)
				}

		case .Triangle: {
					_draw_tri_hollow(pose, decl.sizes[0], decl.sizes[1], decl.sizes[2], f.primary_color)
				}
	}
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
