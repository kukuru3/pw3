package game_mem

import "base:runtime"
import "core:mem"
RefStr :: distinct u32

@(private)
dedup: map[string]RefStr

internstr_put :: proc(str: string, vault: ^[dynamic]u8) -> RefStr {
	val, ok := dedup[str]
	if ok do return val

	first_byte := RefStr(len(vault))

	q := transmute([]u8)str // does this include the null terminator? idk I don't think so
	l := transmute([4]u8)(u32(len(q)))
	append(vault, ..l[:])
	append_elems(vault, ..q)

	dedup[str] = first_byte

	return first_byte
}

internstr_getvalue :: proc(rf: RefStr, vault: ^[dynamic]u8) -> string {
	len := (cast(^u32)&vault[rf])^
	start_idx := u32(rf + 4)
	end_idx := start_idx + len

	q := vault[start_idx:end_idx]
	return transmute(string)q
}
