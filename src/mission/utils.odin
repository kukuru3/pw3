package mission

import "core:fmt"
import "core:math"
import "core:strconv"
import krmath "krog:math"

// COLOR UTILITIES
//
ColorDeclaration :: union {
	Color,
	[4]f32,
	string,
}

process_color :: proc(decl: ColorDeclaration) -> Color {
	ftb :: proc(f: f32) -> u8 {
		ff := math.clamp(f, 0.0, 1.0)
		return u8(255.0 * ff)
	}

	switch v in decl {
		case Color: return v
		case [4]f32: return Color{ftb(v[0]), ftb(v[1]), ftb(v[2]), ftb(v[3])}
		case string: {
					assert(len(v) >= 6, "Cannot parse color string")
					r := u8(strconv.parse_uint(v[0:2], 16) or_else 0)
					g := u8(strconv.parse_uint(v[2:4], 16) or_else 0)
					b := u8(strconv.parse_uint(v[4:6], 16) or_else 0)
					a: u8 = 255
					if len(v) == 8 do a = u8(strconv.parse_uint(v[6:8], 16) or_else 0)
					return Color{r, g, b, a}
				}
	}
	return {}
}


printkey :: proc(key: $K/Key($T)) -> string {
	id := "else"
	// when T == Node {
	// 	id = "node"
	// } else
	when T == Part {
		id = "part"
	} else when T == Unit {
		id = "unit"
	}
	return fmt.tprint("[", id, ":", key.index, "-", key.gen, "]", sep = "")
}

printpose :: proc(p: Pose) -> string {
	printintv :: proc(v: vec3) -> string {
		return fmt.tprint(i32(v.x), i32(v.y), i32(v.z))
	}
	e := krmath.euler_from_quat(p.rotation)
	return fmt.tprint("(", printintv(p.position), ")", "{", printintv(e), "}")
}
