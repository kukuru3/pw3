package game_data
// replaces data_repos.odin
// there are multiple memory access types.

// SCRATCH STATE: short-lived (single frame) effects. Goes into temp allocator

// GAME STATE: state that can rapidly change during a game mission. Entities, components, bullets, etc.
// Goes into allocator, and exclusively accessed by handle map
// Golden rule: if it can be destroyed during gameplay, then it must go into Game State bucket
// Implemented by: Handle Map (genmap)

// RULE STATE : this state DOES NOT CHANGE during a game mission. It is for fixed rules such as blueprints.
// It does not need to fully resolve during executable startup. We will probably be deleting this on mission end
// but once mission is loaded, this state is IMMUTABLE.
// We are currently trying to enforce memory immutability on the immutable level
import kmem "krog:mem"

@(private = "file")
pinned_memory: kmem.ProtectedBlock

@(private = "file")
string_vault: kmem.ProtectedBlock

@(private = "file")
memory_initialized: bool

// =================================================
// now the data model of the app
//

Rules :: struct {
	units: [dynamic]UnitDeclaration,
}

rules: Rules

Vaults :: struct {
	strings: [dynamic]u8, // just give me a growing arena blob of bytes, what can possibly go wrong?
}

vaults: Vaults

init_datamodel_memory :: proc() {
	ensure(!memory_initialized, "can't reinit memory")

	kmem.init_protected_block(&pinned_memory)
	kmem.init_protected_block(&string_vault)
	memory_initialized = true

	rules.units = make([dynamic]UnitDeclaration, 0, 20, pinned_memory.alloc)
	vaults.strings = make([dynamic]u8, 0, 1024 * 1024, string_vault.alloc)
}

release_pinned_memory :: proc() {
	ensure(memory_initialized, "Cannot release as memory not yet initialized")
	kmem.teardown_protected_block(&pinned_memory)
	// do we unfreeze the string vault? No, it is the children who are wrong!
}

pin_declaration_memory :: proc() {
	kmem.freeze_block(&pinned_memory)
}

unpin_declarations :: proc() {
	kmem.unfreeze_block(&pinned_memory)
}

// "interns" a string, deduping it and obtaining a reference into the string vault
str_put :: proc(str: string) -> kmem.RefStr {
	return kmem.internstr_put(str, &vaults.strings)
}

// given a reference, retrieve a string from the vault
// string vault is long-lived, so this string will persist between frames.
str_get :: proc(key: kmem.RefStr) -> string {
	return kmem.internstr_getvalue(key, &vaults.strings)
}

// receives a declaration object and inserts it into the appropriate rules pinned array
register_decl :: proc(item: $T) -> (key: DataKey(T), ptr: ^T) {
	if pinned_memory.frozen do panic("Cannot create declaration, pinned memory is frozen")

	append_and_return :: proc(arr: ^$T/[dynamic]$I, item: I) -> (key: DataKey(I), ptr: ^I) {
		res := append(arr, item)
		idx := len(arr) - 1
		return DataKey(I){index = i32(idx)}, &arr[idx]
	}

	when T == UnitDeclaration {
		return append_and_return(&rules.units, item)
	}
}

// resolves a declaration based on key type T
// declarations live in rules
resolve_decl :: proc(key: DataKey($T)) -> ^T {
	when T == UnitDeclaration {
		return &rules.units[key.index]
	}
	panic("Unhandled decl resolution")
}

@(private = "file")
DataKey :: struct($T: typeid) {
	index: i32,
}

RefUnitDecl :: DataKey(UnitDeclaration)
