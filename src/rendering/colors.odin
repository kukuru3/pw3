package rendering

withalpha :: proc(c: Color, a: f32) -> Color {
	q := u8(clamp(a, 0, 1) * 255)
	return Color{c.r, c.g, c.b, q}
}
