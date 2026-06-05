package mission

init_playerstate :: proc() {
	player_ui_state.selection = make([dynamic]RefUnit, 0, 50, context.allocator)
}

PlayerUIState :: struct {
	selection: [dynamic]RefUnit,
}
