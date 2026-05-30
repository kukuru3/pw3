package game

import "core:fmt"
import "core:mem"
import vmem "core:mem/virtual"

ProtectedArena :: struct {
  arena : vmem.Arena,
  alloc: mem.Allocator,
  frozen: bool
}


@require_results
build_protected_arena :: proc() -> (arena: ProtectedArena) {
  block := ProtectedArena{}
  err := vmem.arena_init_growing(&block.arena)
  ensure(err == .None, "Problem initializing arena")
  block.alloc = vmem.arena_allocator(&block.arena)
  return block
}

arena_freeze :: proc(block : ^ProtectedArena) -> (ok : bool) {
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

arena_unfreeze :: proc(block : ^ProtectedArena) -> (ok : bool) {
 ensure(block != nil, "Cannot unfreeze nil block")
 if !block.frozen {
   fmt.println("block already unfrozen")
   return false
 }

 for b := block.arena.curr_block; b != nil; b = b.prev {
   if b.base == nil || b.committed == 0 do continue;
   header := uint(uintptr(b.base) - uintptr(b))
   vmem.protect(rawptr(b), header + b.committed, {.Read, .Write})
 }
 block.frozen = false;
 return false
}
