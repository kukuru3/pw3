package pw3_debug

// todo: finish the indicator system
// intent: you can draw labels in worldspace or debugspace during tick time
// without worrying they will be eaten or duplicated at render-time
// which demands a surprising amount of cat-herding to avoid duplicates
//
// look into krog:debug message pump for an existing screenspace solution

vec3 :: [3]f32

WSIndicator :: struct {
	txt:        string,
	worldspace: vec3,
}


@(private)
_indicators: [dynamic]WSIndicator

label_worldspace :: proc(str: string, worldspace: vec3) {
	i: WSIndicator = {
		txt        = str,
		worldspace = worldspace,
	}
	append(&_indicators, i)
}

// tick-time vs logic-time trap here.
// if indicators are in temp allocator, they are singleframe only and will be cleared at the end of the frame.
// if you have multiple ticks in the frame, you will draw allocators more than once.
// but if you have N frames in per tick, you will draw a label once every N frames
//
// so the solution is to:
// - store indicators in a dynamic allocator (main arena works okay, if you rarely resize / destroy the list)
// - have logic to update the indicator

clear_indicators :: proc() {
	clear(&_indicators)
}

init_indicators :: proc() {
	_indicators = make([dynamic]WSIndicator, 0, 128, context.allocator)
}
