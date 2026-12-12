#version 450

// SDR picture -> HDR10 (PQ, BT.2020) swapchain, for games that only render SDR (NHL 27 registers an
// 8-bit SDR output even when the display is HDR). Decode the display-encoded picture, expand the
// highlights a little (inverse tone mapping), then encode PQ. The source is the window-sized staging
// image (black bars included), so the whole window is drawn.

layout(location = 0) in vec2 uv;
layout(location = 0) out vec4 color;

layout(binding = 0) uniform sampler2D source;
layout(push_constant) uniform Settings {
	float paper_nits; // luminance of SDR white before the highlight boost
	float boost;      // extra gain at SDR white: white = paper * (1 + boost)
	float power;      // how late the boost starts (higher = only the brightest parts)
	float peak_nits;  // clamp
	float gamma;      // decode exponent; 0 = piecewise sRGB
} s;

vec3 Decode(vec3 rgb) {
	rgb = clamp(rgb, 0.0, 1.0);
	if (s.gamma <= 0.0) {
		return mix(rgb / 12.92, pow((rgb + 0.055) / 1.055, vec3(2.4)), greaterThan(rgb, vec3(0.04045)));
	}
	return pow(rgb, vec3(s.gamma));
}

vec3 PqEncode(vec3 nits) {
	vec3 powered = pow(clamp(nits, 0.0, 10000.0) / 10000.0, vec3(2610.0 / 16384.0));
	return pow((3424.0 / 4096.0 + (2413.0 / 128.0) * powered) / (1.0 + (2392.0 / 128.0) * powered),
	           vec3(2523.0 / 32.0));
}

float Hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void main() {
	vec3 linear = Decode(texture(source, uv).rgb);
	float luma  = dot(linear, vec3(0.2126, 0.7152, 0.0722));
	linear *= 1.0 + s.boost * pow(clamp(luma, 0.0, 1.0), s.power);
	const mat3 to_rec2020 = mat3(0.627404, 0.069097, 0.016391,
	                             0.329283, 0.919540, 0.088013,
	                             0.043313, 0.011362, 0.895595);
	vec3 nits = min(to_rec2020 * linear * s.paper_nits, vec3(s.peak_nits));
	vec3 pq   = PqEncode(nits);
	// Triangular dither of about one 10-bit step: an 8-bit source banded in the dark parts otherwise.
	float noise = Hash(gl_FragCoord.xy) + Hash(gl_FragCoord.xy + 17.0) - 1.0;
	color = vec4(clamp(pq + noise / 1023.0, 0.0, 1.0), 1.0);
}
