package omicron_debug

import "core:fmt"
import "krog:debug"
import "krog:ui"

import rl "vendor:raylib"


render_debug_info :: proc() {

	when debug.TRACK_ALLOCATORS {
		alc := debug.get_main_allocator()
		alc_temp := debug.get_temp_allocator()

		txt := fmt.tprint("Alloc", alc.current_memory_allocated, "/ Tmp:", alc_temp.current_memory_allocated)

		ui.draw_boxed_text(
			"unifont",
			{f32(rl.GetScreenWidth() - 420), f32(rl.GetScreenHeight() - 130), 400, 120},
			txt,
			{horizontal_align = .Left, vertical_align = .Middle, color = rl.YELLOW, font_size = 16},
		)
	}

}
