package game
import "base:runtime"
import "core:encoding/json"
import "core:os"
import "core:reflect"

unmarshal_refstr :: proc(p: ^json.Parser, v: any) -> json.Unmarshal_Error {
	obj_val, obj_err := json.parse_value(p)
	defer json.destroy_value(obj_val)

	if obj_err != nil do return obj_err
	str, ok := obj_val.(string)
	if !ok do return .Invalid_Data

	handle := str_put(str)
	(^RefStr)(v.data)^ = handle

	json.advance_token(p)

	return nil
}

load_units :: proc() {


	file := os.read_entire_file("content/units.mjson", context.temp_allocator) or_else panic("failed to read")
	json.set_user_unmarshalers(new(map[typeid]json.User_Unmarshaler))
	json.register_user_unmarshaler(RefStr, unmarshal_refstr)
	jsonstr := string(file) // loading directly into pinned memory like madmen:
	json.unmarshal(file, &rules.units.data, json.Specification.MJSON, allocator = rules.units.data.allocator)

	// parsed_units := make([dynamic]UnitDeclaration, 0, 20, context.temp_allocator)
	// json.unmarshal(file, &parsed_units, json.Specification.MJSON)

	// for parsed_decl in parsed_units {
	// 	if validate_udecl(parsed_decl) {
	// 		append(&rules.units.data, parsed_decl) // copies the object - crucial that the object has no pointers, strings etc.
	// 	}
	// }
}

@(private = "file")
validate_udecl :: proc(ud: UnitDeclaration) -> bool {
	if ud.num_parts < 1 do return false

	return true
}
