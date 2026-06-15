package run

import "game:devtools"
import krdebug "krog:debug"
import krui "krog:ui"

import dbg "game:debug"
import "game:mission"
import "game:rendering"

import "game:data"

import rl "vendor:raylib"

READ_DATA_FROM_CONTENT_BINARY_FILES :: false

main :: proc() {
	context.allocator, context.temp_allocator = krdebug.create_tracker_allocators()

	// devtools._pack()

	rl.InitWindow(800, 600, "Goranoids")
	defer rl.CloseWindow()

	rl.SetTargetFPS(60)

	when READ_DATA_FROM_CONTENT_BINARY_FILES {
		devtools.unpack_rules()
	} else {
		data.init_datamodel_memory()
		data.deserialize_rules_layer_from_disk()
	}

	data.pin_declaration_memory() // from this moment forward, you can access declarations via pointer without fear you will accidentally modify them
	defer data.release_pinned_memory()

	mission.init_mission()

	defer mission.cleanup_all()

	rendering.camera_init(&rendering.camera)

	font := krui.load_font("content/unifont.otf", 32, "unifont")
	rl.GuiSetFont(font)

	ACCUMULATOR_MAX :: 0.33
	FIXED_DT :: 1.0 / 60

	accumulator: f32 = 0
	time := &mission.gamestate.time

	for !rl.WindowShouldClose() {
		time.phase = .Tick

		frame_time := rl.GetFrameTime()
		time.wallclock += frame_time

		rendering.process_ui_logic()

		// time accumulator
		if !time.paused {
			if frame_time > ACCUMULATOR_MAX do frame_time = ACCUMULATOR_MAX
			time.gametime += frame_time
			accumulator += frame_time
			for accumulator > FIXED_DT {
				accumulator -= FIXED_DT
				time.tick += 1
				mission.game_tick()
			}
			time.interp = accumulator / FIXED_DT
		}

		// pause handling
		if rl.GetKeyPressed() == rl.KeyboardKey.P {
			time.paused = !time.paused
		}

		// RENDER
		time.phase = .Render
		// devtools._dev_update_transformlogic()
		rl.BeginDrawing()
		rl.ClearBackground(rl.BLACK)

		rendering.process_ui_logic()
		rendering.render_all()
		dbg.render_debug_info()

		rl.EndDrawing()

		free_all(context.temp_allocator)
	}
}
