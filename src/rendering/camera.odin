package rendering

import "core:math"
import "core:math/linalg"
import km "krog:math"
import rl "vendor:raylib"

OrbitCamera :: struct {
	theta:    f32,
	phi:      f32,
	target:   km.vec3,
	distance: f32,
}

mission_cam: rl.Camera3D

camera_init :: proc(cam: ^OrbitCamera) {
	cam.distance = 0.5
	cam.target = {0, 0, 0}
	cam.phi = 45
	cam.theta = 4

	mission_cam.fovy = 20
	mission_cam.projection = .PERSPECTIVE
	mission_cam.target = cam.target
}

PAN_SENS :: 0.05
THETA_SENS :: -0.1
PHI_SENS :: 0.1

DIST_SENS :: f32(-0.1)
MAX_DIST :: f32(400.0)
MIN_DIST :: f32(100.0)
DIST_POWER :: f32(1.0)

// LiveTweak

camera_update :: proc(cam: ^OrbitCamera, panning: bool, orbiting: bool) {
	wheel := rl.GetMouseWheelMove()
	delta := rl.GetMouseDelta()

	if orbiting {
		cam.theta += delta.x * THETA_SENS
		cam.phi += delta.y * PHI_SENS
	}
	cam.phi = clamp(cam.phi, 20, 80)
	cam.distance += wheel * DIST_SENS
	cam.distance = clamp(cam.distance, 0, 1)

	qrot := km.euler({cam.phi, cam.theta, 0})
	fwd := km.mul(km.vec3{0, 0, 1}, qrot)
	up := km.mul(km.vec3{0, 1, 0}, qrot)
	right := km.mul(km.vec3{1, 0, 0}, qrot)

	if panning do cam.target += right * delta.x * PAN_SENS + up * delta.y * PAN_SENS

	camdistfactor := math.pow(cam.distance, DIST_POWER)
	// while zoom is changing, nudge camera target towards the terrain intersection
	//

	mission_cam.target = cam.target

	distance := math.lerp(MIN_DIST, MAX_DIST, camdistfactor)

	mission_cam.position = cam.target - fwd * distance
	mission_cam.up = up
}
