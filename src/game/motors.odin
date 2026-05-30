package game 

TankMotor :: struct {
   
}


Motor :: union {
  TankMotor,
  //AirplaneMotor,
  //CopterMotor
}


process_motor :: proc(unit: ^Unit)  {
  motor := &unit.motor
  switch m in motor {
    case TankMotor: { } 
  }
}
