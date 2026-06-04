package mission

TankMotor :: struct {
	current_speed: f32,
}


Motor :: union {
	TankMotor,
	//AirplaneMotor,
	//CopterMotor
}


process_motor :: proc(unit: ^Unit) {
	motor := &unit.motor
	switch m in motor {
		case TankMotor: {

				}
	}
}
