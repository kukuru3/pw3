package game

import "game:mem"
import "krog:genmap"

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

@(private = "file")
PinnedList :: struct($T: typeid) {
	data: [dynamic]T,
}

@(private = "file")
pinned_memory: mem.ProtectedBlock

@(private = "file")
memory_initialized: bool

// creates a list in pinned memory
//
@(private = "file")
create_pinned_declaration_array :: proc($T: typeid, pre_capacity: int = 4) -> PinnedList(T) {
	ensure(memory_initialized, "Memory not initialized!")
	p := PinnedList(T){}
	p.data = make([dynamic]T, 0, pre_capacity, pinned_memory.alloc)
	return p
}

// =================================================

rules: struct {
	units: PinnedList(UnitDeclaration),
}

repos: struct {
	units:      Pool(Unit),
	parts:      Pool(Part),
	factions:   Pool(Faction),
	transforms: Pool(Node),
}

init_datamodel_memory :: proc() {
	ensure(!memory_initialized, "can't reinit memory")

	mem.build_protected_block(&pinned_memory)
	memory_initialized = true

	rules.units = create_pinned_declaration_array(UnitDeclaration)

	genmap.init(&repos.units)
	genmap.init(&repos.parts)
	genmap.init(&repos.factions)
	genmap.init(&repos.transforms)

	decl := UnitDeclaration {
		name = "Tank",
		caps = {max_hp = 100},
		behavior = {capabilities = {.AutoAcquisition, .FearsAA}},
		num_parts = 1,
		movement = {move_type = .Ground, rotation_speed = 10, acceleration = 10, max_speed = 3},
		construction = {cost = {100, 0}, time = 10},
	}

	decl.structure[0].graphics = .FilledTriangle
	decl.structure[0].sizes = {2, 1.2, 0.3, 0}

	register_decl(decl)
}

release_all_datamodel_memory :: proc() {
	ensure(memory_initialized, "Cannot release as memory not yet initialized")
	mem.teardown_protected_block(&pinned_memory)
}

// receives a declaration object and inserts it into the appropriate rules pinned array
register_decl :: proc(item: $T) -> (key: DataKey(T), ptr: ^T) {
	if pinned_memory.frozen do panic("Cannot create declaration in pinned memory - because pinned memory is frozen")

	append_and_return :: proc(arr: ^$T/PinnedList($I), item: I) -> (key: DataKey(I), ptr: ^I) {
		res := append(&arr.data, item)
		idx := len(arr.data) - 1
		return DataKey(I){index = i32(idx)}, &arr.data[idx]
	}

	when T == UnitDeclaration {
		return append_and_return(&rules.units, item)
	}
}

// resolves a declaration based on key type T
// declarations live in rules
resolve_decl :: proc(key: DataKey($T)) -> ^T {
	when T == UnitDeclaration {
		return &rules.units.data[key.index]
	}
	panic("Unhandled decl resolution")
}
// resolves a dynamic index based on its type T
// dynamic data lives in repos
resolve_dyn :: proc(key: Maybe($K/genmap.Key($T))) -> (ptr: ^T, ok: bool) {
	k, hask := key.?
	if !hask do return nil, false
	when T == Unit {
		return xget(&repos.units, k)
	} else when T == Part {
		return xget(&repos.parts, k)
	} else when T == Faction {
		return xget(&repos.factions, k)
	} else when T == Node {
		return xget(&repos.transforms, k)
	}
	return nil, false
}

resolve_dyn_forced :: proc(key: Maybe($K/genmap.Key($T))) -> ^T {
	return resolve_dyn(key) or_else panic("Forced resolve of key failed")
}

@(private = "file")
DataKey :: struct($T: typeid) {
	index: i32,
}

RefUnit :: Maybe(genmap.Key(Unit))
RefPart :: Maybe(genmap.Key(Part))
RefFaction :: Maybe(genmap.Key(Faction))
RefTransform :: Maybe(genmap.Key(Node))

RefUnitDecl :: DataKey(UnitDeclaration)
