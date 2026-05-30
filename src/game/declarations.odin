package game

// "Declarations" are like rules. These are classes that are loaded once, on app startup (or before game load as needed)
// and these live in their own repositories
MAX_PARTS :: 5
NUM_RESOURCES :: 2

ResourcePool :: distinct [NUM_RESOURCES]i32

UnitDeclaration :: struct {
	name:         string,
	caps:         UnitCaps,
	structure:    [MAX_PARTS]PartDeclaration,
	num_parts:    int,
	behavior:     struct {
		capabilities: bit_set[enum {
			Automated,
			Sentinel,
			RotateBeforeMoving,
			Evasive,
			Defensive,
			Paradrops,
			HasMinimumSpeed,
			AutoAcquisition,
			FearsAA,
		}],
	},
	movement:     struct {
		move_type:      enum {
			Static,
			Ground,
			Hover,
			Flying,
		},
		rotation_speed: f32,
		acceleration:   f32,
		max_speed:      f32,
		// ripple: f32,
		// _cachedDR: f32, // vmax ^ 2 / 2A,
		airplane:       Maybe(struct {}),
	},
	construction: struct {
		cost:         ResourcePool,
		time:         f32,
		requirements: int,
	},
	/*
  flourishes : struct {
    maneuvers : bit_set[enum { roll, strafe }],
    ejects: bool
  }
  */
}


PartDeclaration :: struct {
	name:         string,
	base_offset:  Pose,
	parent_index: int,
	sizes:        [4]f32, // general-purpose array, depends on graphics type
	graphics:     PartGraphic,
}

create_unit_decl :: proc(name: string) -> ^UnitDeclaration {
	decl := UnitDeclaration {
		name = name,
		caps = {max_hp = 100},
		num_parts = 1,
	}

	decl.structure[0] = PartDeclaration {
		name         = "Root",
		base_offset  = {},
		parent_index = -1,
		graphics     = .Triangle,
	}

	decl.structure[0].sizes = {4, 1.2, 0.6, 0}

	_, ptr := xinsert(&unit_declaration_repo, decl)
	return ptr
}

append_part :: proc(blueprint: ^UnitDeclaration, name: string, index_of_parent: u8) -> ^PartDeclaration {
	idx := blueprint.num_parts
	blueprint.num_parts += 1
	blueprint.structure[idx] = PartDeclaration {
		name         = name,
		base_offset  = {},
		parent_index = int(index_of_parent),
	}
	return &blueprint.structure[idx]
}

UnitCaps :: struct {
	max_hp: Maybe(i32),
}

// A hint as to how a part might be drawn.
PartGraphic :: enum {
	Rect,
	Circle,
	Triangle,
	FilledTriangle,
	Rotor,
}
