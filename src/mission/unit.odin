package mission

UnitMotion :: struct {
	momentum:  vec3,
	delta_rot: vec3,
	delta_pos: vec3,
}

Unit :: struct {
	key:         Key(Unit), // own ref
	blueprint:   RefUnitDecl, // pointer to declaration
	faction:     RefFaction, // which faction we belong to?
	pose:        Pose,
	structure:   UnitStructure, // part instances and their parenting hierarchy
	// transform:   Maybe(Key(Node)),

	// optional systems:
	health:      Maybe(ExtHealth),
	bookkeeping: struct {
		age:             i32,
		time_dead:       i32,
		time_last_spoke: i32,
	}, // some statistical state bookkeeping
	status:      bit_set[UnitStatus],
	orders:      Orders,
	motor:       Motor, // this is a union and CAN INTENTIONALLY BE NIL
	movement:    UnitMotion,
}

// xp : Maybe(ExtXP)
// motor: Maybe(ExtMotor)
// harvester: Maybe(ExtHarvester)

// to solve: we do want multiple weapons possibility per unit
// (weapons are part-attached)
// yet we also want to have units influenced by the primary weapon
//   - simplest form of the problem: "casemate" (aka default) : primary weapon that influences unit rotation
//   - fixed wing airplanes may have a cone of engagement but they also have high turning radii
//   - bombers drop bomb batches so they get locked on bombing missions and then need to keep flying for another sortie
// Air units and air stuff
//     - copters are probably normal hoverers
//     - we can have bombers be call-in abilities, not linger on the map
//     - we can also have a special zoomed out mode to show airplane combat but that seems like a micro tax
//     - stuff like seeker missiles, AA shilka-likes, and paradrops
// Air transport
//     - quad osprey-like transport copters


Part :: struct {
	unit:      Key(Unit),
	// key_transformnode: RefTransform, // transform_node CAN BE NULL. This means that the unit has only 1 part.
	index:     u8,
	localpose: Pose,
	worldpose: Pose,
}

UnitStatus :: enum {
	Dead,
	Shotdown,
	Paradropping,
	Cloaked,
	TemporaryCallIn,
}

UnitStructure :: struct {
	parts: [dynamic]RefPart,
}

ExtHealth :: struct {
	max_hp:     i32,
	current_hp: i32,
}

Faction :: struct {
	name:          string,
	primary_color: Color,
}

// this lists unit parts. The data is temp-allocated, valid this frame only
list_unit_parts :: proc(unit: ^Unit) -> []^Part {
	n := len(unit.structure.parts)
	tmp := make([dynamic]^Part, n, context.temp_allocator)
	for v, i in unit.structure.parts do tmp[i] = resolve_dyn_forced(v)
	return tmp[:]
}

// possibly UnitTriggers would be a more fitting name
UnitEvents :: enum {
	Spawned,
	Think, // in the original game, this was staggered based on unit index
	DestinationReached,
	Damaged,
	Fired,
}
