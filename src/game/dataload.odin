package game
import "base:runtime"
import "core:encoding/json"
import "core:os"

load_units :: proc() {
	file := os.read_entire_file("content/units.mjson", context.temp_allocator) or_else panic("failed to read")
	jsonstr := string(file) // loading directly into pinned memory like madmen:
	json.unmarshal(file, &rules.units.data, json.Specification.MJSON, allocator = rules.units.data.allocator)
}
