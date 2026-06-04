package mission

import "game:data"

get_partdecl :: proc(unit: ^Unit, idx: int) -> ^data.PartDeclaration {
	return &data.resolve_decl(unit.blueprint).structure[idx]
}
