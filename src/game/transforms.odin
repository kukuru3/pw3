package game

import "core:fmt"
import "core:math/linalg"
import "core:slice"
import "krog:genmap"
import km "krog:math"
import "krog:util"

TransformSystem :: struct {
	root:               Key(Node),
	update_order:       [dynamic]Key(Node),
	update_order_dirty: bool,
}

Node :: struct {
	depth:  u8,
	dirty:  b8,
	local:  Pose,
	world:  Pose,
	parent: Maybe(Key(Node)),
}

transform_initsystem :: proc(sys: ^TransformSystem) {
	pose_identity = Pose {
		position = {0, 0, 0},
		rotation = quaternion128(1),
	}

	gamestate.transforms.update_order = make([dynamic]Key(Node), 0, 100, context.allocator)

	root := Node {
		depth  = 0,
		dirty  = false,
		parent = nil,
		local  = {},
		world  = {},
	}
	key, _ := xinsert(&transforms_repo, root)
	append(&sys.update_order, key)
	sys.root = key
}

transform_create :: proc(sys: ^TransformSystem, parent: Maybe(Key(Node)) = nil) -> NodeRef {
	node := Node {
		local  = pose_identity,
		world  = pose_identity,
		depth  = 1,
		dirty  = true,
		parent = parent.? or_else sys.root,
	}

	key, _ := xinsert(&transforms_repo, node)
	append(&sys.update_order, key)

	fmt.println("Created new transform, key=", key, "parent=", node.parent)
	return key
}

transform_destroy :: proc(sys: ^TransformSystem, ref: NodeRef, method: DestroyMethod = .UnparentChildren) -> (count: int) {
	count_destroyed := 0

	if method == .UnparentChildren {
		idx := util.index_of(sys.update_order[:], ref)
		if idx >= 0 do unordered_remove(&sys.update_order, idx)
		genmap.remove(&transforms_repo, ref)
		count_destroyed = 1
		fmt.println("Unparenting transform w/ key ", ref, "(", method, ")")

	} else if method == .DestroySubtree {
		to_destroy := make([dynamic]NodeRef, context.temp_allocator)
		append(&to_destroy, ref)
		i := 0
		for i < len(to_destroy) {
			cur := to_destroy[i]
			for update_ref in sys.update_order {
				n := resolve(update_ref)
				if n == nil do continue
				if p_ref, ok := n.parent.?; ok && p_ref == cur {
					append(&to_destroy, update_ref)
				}
			}
			i += 1
		}
		for r in to_destroy {
			slot := util.index_of(sys.update_order[:], r)
			if slot >= 0 do unordered_remove(&sys.update_order, slot)
			genmap.remove(&transforms_repo, r)
			count_destroyed += 1
		}
		fmt.println("Destroyed subtree w/ key ", ref, ", count=", count_destroyed)
	}

	if count_destroyed > 0 do sys.update_order_dirty = true
	return count_destroyed
}

DestroyMethod :: enum {
	UnparentChildren,
	DestroySubtree,
}
ReparentMethod :: enum {
	KeepLocalTransform,
	KeepWorldTransform,
}

transform_reparent :: proc(sys: ^TransformSystem, child, parent: NodeRef, method: ReparentMethod = .KeepLocalTransform) {
	c := resolve(child)
	if c.parent == parent do return

	if method == .KeepWorldTransform {
		_reparent_to_root(sys, child)
		p := resolve(parent)
		c.local = km.mul(km.inverse(p.world), c.world) // ensure we stay in place next update
	}

	c.dirty = true
	c.parent = parent
	sys.update_order_dirty = true
}

transform_set_local :: proc(sys: ^TransformSystem, node: NodeRef, newPose: Pose) {
	n := resolve(node)
	n.local = newPose
	n.dirty = true
}

transform_getworldpose :: proc(sys: TransformSystem, node: NodeRef) -> Pose {
	return resolve(node).world
}

@(private = "file")
_reparent_to_root :: proc(sys: ^TransformSystem, ref: NodeRef) {
	assert(sys.root != ref, "cannot reparent root to root!")
	nn := resolve(ref)
	if nn.parent == sys.root do return

	nn.local = nn.world
	nn.parent = sys.root
	nn.depth = 1
	nn.dirty = true
}

transform_propagate :: proc(sys: ^TransformSystem) {
	if sys.update_order_dirty {
		sys.update_order_dirty = false
		_maintain_update_order(sys)
	}
	// run once per frame, walk update_order
	// compute world transforms for dirty nodes

	for ref in sys.update_order {
		node := resolve(ref)
		assert(node != nil, "this should never happen - your ref does not point to a valid node")
		if node == nil do continue
		is_local := true

		if node.parent != nil {
			parent := resolve(node.parent.?)
			if parent != nil {
				if node.dirty || parent.dirty {
					node.world = km.mul(parent.world, node.local)
					node.dirty = true // trick; children will be visited next, and they will see this flag.
					is_local = false
				}
			} else { 	// node.parent is a valid key but polling with that key returned nil
				// this tells us the parent was deleted
				_reparent_to_root(sys, ref)
				sys.update_order_dirty = true
			}
		}
		if is_local && node.dirty do node.world = node.local
	}

	for &item in transforms_repo.values do item.dirty = false
}

@(private = "file")
_maintain_update_order :: proc(sys: ^TransformSystem) {
	// recompute depth of each node by walking its parent chain
	for ref in sys.update_order {
		node := resolve(ref)
		if node == nil do continue
		d: u8 = 0
		cur := node
		for {
			p_ref, has_p := cur.parent.?
			if !has_p do break
			p := resolve(p_ref)
			if p == nil do break
			d += 1
			cur = p
		}
		node.depth = d
	}

	fmt.printfln("Resorting update order...")
	// sort shallowest-first so parents always precede children in propagation
	slice.sort_by(sys.update_order[:], proc(a, b: NodeRef) -> bool {
		return resolve(a).depth < resolve(b).depth
	})
}

// presumably your loop will go like this:
//
// game tick: // call transform_create, set, reparent, destroy ... go nuts
// you can read world_pose. That is fine. All world_poses are guaranteed to be the same as at the start of the tick
// you can also write to local_pose.
// before render: transform_propagate. This applies / computes worldposes
// inside render: call / consume transform_worldpose with accurate up-to-frame information
