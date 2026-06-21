package mission

import "core:fmt"
import "core:math"
import "core:math/linalg"
import "game:data"
import km "krog:math"

TankMotor :: struct {
	current_speed: f32,
}


Motor :: union {
	TankMotor,
	//AirplaneMotor,
	//CopterMotor
}


tick_motor :: proc(unit: ^Unit) {

	extract_target_coords :: proc(target: Target) -> (vec3, bool) {
		switch t in target {
			case Key(Unit):
				key, is_unitkey := target.(Key(Unit))
				if is_unitkey {
					target_unit, has_unit := resolve_dyn(key)
					if has_unit do return target_unit.pose.position, true
				}
			case vec3: return t, true
			case vec2: return vec3{t.x, 0, t.y}, true
		}
		return {}, false
	}

	bp := data.resolve_decl(unit.blueprint)

	desired_speed := 0
	desired_facing: Maybe(f32)

	target_coords: vec3
	has_target_coords: bool

	if unit.orders.action == .Move || unit.orders.action == .CombatMove {
		target_coords, has_target_coords = extract_target_coords(unit.orders.target)
	}

	current_accel := bp.movement.acceleration

	if has_target_coords {
		motor := &unit.motor

		// desired_horizontal_facing := absolute_facing(unit.pose.position, target_coords)

		switch &m in unit.motor {
			case TankMotor: {
						desired_fwd := km.normalize(target_coords - unit.pose.position)
						desired_up := vec3{0, 1, 0}
						desired_rot := km.quaternion_lookrotation(desired_fwd, desired_up)
						delta_rot := (1 / unit.pose.rotation) * desired_rot
						angle, axis := linalg.angle_axis_from_quaternion(delta_rot)
						fmt.printfln("dfwd: %v, angle: %f, axis: %v", desired_fwd, angle * math.DEG_PER_RAD, axis)
					}
		}
	}
}
