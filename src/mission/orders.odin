package mission

Orders :: struct {
	target: Target,
	action: Action,
}

Target :: union {
	Key(Unit),
	vec3,
	vec2,
}

Action :: enum {
	None,
	Move,
	CombatMove,
	Stunned,
}
