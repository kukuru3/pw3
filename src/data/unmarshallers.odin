package game_data

import "base:runtime"
import "core:encoding/json"

prepare_parser :: proc() {
	json.set_user_unmarshalers(new(map[typeid]json.User_Unmarshaler))
	json.register_user_unmarshaler(RefStr, unmarshal_refstr)
}

// RefStr type variables are automatically put into the string vault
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
