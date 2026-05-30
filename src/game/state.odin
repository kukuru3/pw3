package game

// rule of thumb is: top level methods go here
//
// global TIME variable

GameState :: struct {
	world_faction: RefFaction,
	time:          GameTime,
	transforms:    TransformSystem,
}

gamestate: GameState
