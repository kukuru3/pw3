package game_data

import "base:runtime"
import "core:encoding/json"
import "core:fmt"
import "core:os"

deserialize_rules_layer_from_disk :: proc() {
	prepare_parser()
	load_all_unit_declarations()
}

@(private)
load_all_unit_declarations :: proc() {
	all_parsed_units := make([dynamic]UnitDeclaration, 0, 20, context.temp_allocator)
	append(&all_parsed_units, ..parse_units("content/units.mjson"))

	for &parsed_decl in all_parsed_units {
		if !validate_udecl(parsed_decl) {fmt.println("Failed to validate declaration", str_get(parsed_decl.name)); break}
		for i in 0 ..< MAX_PARTS {
			if parsed_decl.structure[i].name == 0 {
				parsed_decl.num_parts = i
				break
			}
		}
		append(&rules.units, parsed_decl)
	}
}

@(private)
parse_units :: proc(filename: string) -> []UnitDeclaration {
	file := os.read_entire_file(filename, context.temp_allocator) or_else panic("failed to read")

	units := make([dynamic]UnitDeclaration, 0, 20, context.temp_allocator)

	jsonstr := string(file) // loading directly into pinned memory like madmen:
	json.unmarshal(file, &units, json.Specification.MJSON)

	return units[:]
}

@(private = "file")
validate_udecl :: proc(ud: UnitDeclaration) -> bool {
	return true
}
