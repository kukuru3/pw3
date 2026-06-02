package game

Orders :: struct {
	target: Target,
	action: Action,
	// 	destination:        Vec3,
	// 	destination_facing: i32, // -1 = don't care
	// 	priority:           Unit_AI_Usage,
	// 	signals:            Signal_Flags,
}

Target :: union {
	RefUnit,
	vec3,
}

Action :: enum {
	None,
	Move,
	CombatMove,
}
