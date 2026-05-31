package game 

 @(private="file")
get_transformnode_uptr :: proc(unit : ^Unit, idx : int) -> ^Node {
  pkey := unit.structure.parts[idx]
  pref, ok := resolve_dyn(pkey)
  if !ok do return nil
  return resolve_dyn(pref.transform_node) or_else nil
}

@(private="file")
get_transformnode_ukey :: proc(ukey: Key(Unit), idx: int) ->  ^Node {
  uptr, ok := resolve_dyn(ukey)
  if !ok do return nil
  return get_transformnode_uptr(uptr, idx)
}

// treat this as unit.parts[index].transform_node in a language that was not written by gingerBill
get_transformnode :: proc {
  get_transformnode_uptr,
  get_transformnode_ukey
}

//
