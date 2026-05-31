package game_mem

import "core:fmt"
import "core:mem"
import vmem "core:mem/virtual"

// kandidate for promotion to KROG

// A simple "protected block" with its own growing arena allocator
// Simply call init_protected_block() and you're set. Then call freeze_block and unfreeze_block at will
// While frozen, the block / arena cannot be written into
// the intended use case is memory that is create once, read only afterwards - unit consts, etc.

// The use case is an arena that can be grown on and you fill it with stuff on game load or level load, 
// and then you freeze it so it becomes effectively read-only.
// this then gives you the full benefits of accessing by pointer, without the fear of accidentally
// overwriting it.

ProtectedBlock :: struct { 
	arena:  vmem.Arena,
	alloc:  mem.Allocator,
	frozen: bool,
}

init_protected_block :: proc(block: ^ProtectedBlock) {
	err := vmem.arena_init_growing(&block.arena)
	ensure(err == .None, "Problem initializing arena")
	block.alloc = vmem.arena_allocator(&block.arena)
}

teardown_protected_block :: proc(block: ^ProtectedBlock) {
	if block.frozen do unfreeze_block(block)
	vmem.arena_destroy(&block.arena)
	block.frozen = false
}

freeze_block :: proc(block: ^ProtectedBlock) -> (ok: bool) {
	ensure(block != nil, "Cannot freeze nil block")
	if block.frozen {
		fmt.println("block already frozen")
		return false
	}

	for b := block.arena.curr_block; b != nil; b = b.prev {
		if b.base == nil || b.committed == 0 do continue
		header := uint(uintptr(b.base) - uintptr(b)) // bytes before usable
		ok := vmem.protect(rawptr(b), header + b.committed, {.Read})
		ensure(ok, "fixed arena freeze failed")
	}
	block.frozen = true
	return true
}

unfreeze_block :: proc(block: ^ProtectedBlock) -> (ok: bool) {
	ensure(block != nil, "Cannot unfreeze nil block")
	if !block.frozen {
		fmt.println("block already unfrozen")
		return false
	}

	for b := block.arena.curr_block; b != nil; b = b.prev {
		if b.base == nil || b.committed == 0 do continue
		header := uint(uintptr(b.base) - uintptr(b))
		vmem.protect(rawptr(b), header + b.committed, {.Read, .Write})
	}
	block.frozen = false
	return true
}
