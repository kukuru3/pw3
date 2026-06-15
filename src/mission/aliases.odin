package mission

import "game:data"
import "krog:genmap"
import km "krog:math"

// adapter layer : here we declare stuff we need from other packages

Key :: genmap.Key
Pool :: genmap.Array

xinsert :: genmap.insert
xget :: genmap.get
xinit :: genmap.init

Color :: km.Color
Pose :: km.Pose
Rot :: km.Rot
vec3 :: [3]f32
vec2 :: [2]f32

euler :: km.euler

pose_identity: Pose

RefUnitDecl :: data.RefUnitDecl

RefUnit :: genmap.Key(Unit)
RefPart :: genmap.Key(Part)
RefFaction :: genmap.Key(Faction)
