package game

import "game:data"
// @(private = "file")
get_transformnode_uptr :: proc(unit: ^Unit, idx: int) -> ^Node {
	key_part := unit.structure.parts[idx]
	ptr_part, ok := resolve_dyn(key_part)
	if !ok do return nil
	return resolve_dyn(ptr_part.key_transformnode) or_else nil
}

@(private = "file")
get_transformnode_ukey :: proc(ukey: Key(Unit), idx: int) -> ^Node {
	uptr, ok := resolve_dyn(ukey)
	if !ok do return nil
	return get_transformnode_uptr(uptr, idx)
}

// treat this as unit.parts[index].transform_node in a language that was not written by gingerBill
get_transformnode :: proc {
	get_transformnode_uptr,
	get_transformnode_ukey,
}

get_partdecl :: proc(unit: ^Unit, idx: int) -> ^data.PartDeclaration {
	return &data.resolve_decl(unit.blueprint).structure[idx]
}
//
