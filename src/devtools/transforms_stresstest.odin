package devtools

import "core:fmt"
import g "game:game"
import rl "vendor:raylib"

_dev_init_transforms :: proc() {
	tsys := &g.gamestate.transforms

	refs := make([dynamic]g.NodeRef, 0, 20, context.temp_allocator)

	for i in 0 ..< 20 {
		tt := g.transform_create(tsys)
		node := g.resolve(tt)
		append(&refs, tt)
	}

	for i in 0 ..< 10 {
		g.transform_destroy(tsys, refs[i])
	}

	for i in 11 ..< 20 {
		for j in 0 ..< 5 {
			g.transform_create(tsys, refs[i])
		}
	}

	fmt.println("Total transforms", len(g.repos.transforms.values))
}

_dev_update_transformlogic :: proc() {
	kp := rl.GetKeyPressed()
	// fmt.println(kp)
	if kp == .S {
		for t, i in g.gamestate.transforms.update_order {
			item := g.resolve(t)
			g.gamestate.transforms.update_order_dirty = true
			if item != nil {
				fmt.println("Update idx", i, "genmap idx", t, "depth", item.depth, "parent", item.parent)
			}
		}
	}
}
