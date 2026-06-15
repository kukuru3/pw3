package mission

import "core:fmt"
import "core:math"
import "core:math/linalg"
import km "krog:math"

braking_distance :: proc(spd: f32, accel: f32) -> f32 {
	return (spd * spd) / (2 * accel)
}

angle_to :: proc(from: vec3, to: vec3) -> f32 {
	d := to - from
	q := math.atan2(d.x, d.z)
	return q * math.DEG_PER_RAD
}

delta_facing :: proc(p: Pose, target: vec3) -> f32 {
	desired_forward := km.normalize(target - p.position)
	current_forward := km.mul(vec3{0, 0, 1}, p.rotation)
	q := linalg.atan2(desired_forward.z, desired_forward.x)
	q *= math.DEG_PER_RAD

	// fmt.println("target", target, "fwd:", current_forward, "desired", desired_forward, "hor angle (atan2)", q)
	return q
}

Degs :: distinct f32
Rads :: distinct f32
Euler :: [3]Degs

Rot3D :: union {
	Euler,
	quaternion128,
}

eulers :: proc {
	eulers_from_vec,
	eulers_from_xyz,
}

@(private = "file")
eulers_from_vec :: proc(v: vec3) -> Euler {
	return Euler{Degs(v.x), Degs(v.y), Degs(v.z)}
}

@(private = "file")
eulers_from_xyz :: proc(x: Degs, y: Degs, z: Degs) -> Euler {
	return Euler{x, y, z}
}

get_pose :: proc(v: vec3, e: Rot3D) -> Pose {
	return Pose{position = v, rotation = _resolve_quat(e)}
}

@(private = "file")
_resolve_quat :: #force_inline proc(r: Rot3D) -> Rot {
	switch v in r {
		case Euler: return km.euler(vec3{f32(v[0]), f32(v[1]), f32(v[2])})
		case quaternion128: return v
	}
	return {}
}
