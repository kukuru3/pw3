package devtools

import "core:fmt"
import game "game:mission"
import "krog:genmap"
import rl "vendor:raylib"

Pool :: game.Pool
Key :: game.Key

pool: Pool(K)

init_observers :: proc() {
	genmap.init(&pool)
}

@(private = "file")
K :: rl.KeyboardKey

process_observers :: proc() {
	find :: proc(num: K) -> Maybe(Key(K)) {
		for item, idx in pool.values {
			if item == num do return pool.refs[idx]
		}
		return nil
	}

	kbdKey := rl.GetKeyPressed()
	shift := rl.IsKeyDown(.LEFT_SHIFT) || rl.IsKeyDown(.RIGHT_SHIFT)

	if kbdKey != .KEY_NULL {
		if shift { 	// try remove
			arrkey := find(kbdKey)
			if arrkey != nil do genmap.remove(&pool, arrkey.?)
		} else {
			_, _ = genmap.insert(&pool, kbdKey)
		}
	}
}

render_observers :: proc() {

	print :: proc(k: Key(K)) -> string {
		return fmt.tprint("i", k.index, "/g", k.gen, sep = "")
	}

	for i in 0 ..< len(pool.values) {

		txt := fmt.ctprintf("[%i] %c %s", i, i32(pool.values[i]), print(pool.refs[i]))
		rl.DrawText(txt, 40, i32(20 + 20 * i), 16, rl.WHITE)
	}

	for i in 0 ..< len(pool.slot_data) {
		ionos := pool.slot_data[i].index_or_next
		gos := pool.slot_data[i].gen
		col := rl.GREEN

		// it is not possible to create a key from a pool slot as the pool slot is the DESTINATION of the key's index.

		if int(ionos) >= len(pool.refs) do col = rl.RED
		else if gos != pool.refs[ionos].gen do col = rl.ORANGE

		txt := fmt.ctprintf("[%i] g%i | (%i)", i, gos, ionos)

		rl.DrawText(txt, 400, i32(20 + 20 * i), 16, col)
	}


	// but HARK!

	//

}
