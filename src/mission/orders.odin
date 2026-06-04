package mission

Orders :: struct {
	target: Target,
	action: Action,
}

Target :: union {
	RefUnit,
	vec3,
}

Action :: enum {
	None,
	Move,
	CombatMove,
	Stunned,
}
