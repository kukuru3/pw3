package rendering

import "game:data"
import km "krog:math"
// adapter layer : here we declare stuff we need from other packages
Color :: km.Color
Pose :: km.Pose
Rot :: km.Rot
vec3 :: km.Pos
vec2 :: [2]f32

mul :: km.mul

// pose_identity: Pose

str_get :: data.str_get
