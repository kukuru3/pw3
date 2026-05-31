package game

// rule of thumb is: top level methods go here
//
// global TIME variable

gamestate : struct {
  time: struct {
    tick:      i32,
    wallclock: f32,
    gametime:  f32,
    interp:    f32,
    paused:    bool,
  },  
	transforms:    TransformSystem,
  world_faction: RefFaction,
}
