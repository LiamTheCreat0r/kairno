#version 460 core

// Rendu tramé (Bayer 8x8) : chaque pixel devient l'une des six couleurs
// froides, ou l'une des six chaudes pour ce qui vit.

precision highp float;

uniform sampler2D input_color;

uniform PostFrameInfo {
  vec2 resolution;
  vec2 texel_size;
  float time;
  float _pad;
}
frame;

in vec2 v_uv;

out vec4 frag_color;

float bayer2(vec2 a) {
  a = floor(a);
  return fract(a.x * 0.5 + a.y * a.y * 0.75);
}

float bayer8(vec2 a) {
  return bayer2(a * 0.25) * 0.0625 + bayer2(a * 0.5) * 0.25 + bayer2(a);
}

vec3 cold(int i) {
  if (i <= 0) return vec3(13.0, 22.0, 32.0);
  if (i == 1) return vec3(34.0, 56.0, 74.0);
  if (i == 2) return vec3(76.0, 108.0, 128.0);
  if (i == 3) return vec3(143.0, 171.0, 184.0);
  if (i == 4) return vec3(201.0, 216.0, 220.0);
  return vec3(241.0, 243.0, 238.0);
}

vec3 warm(int i) {
  if (i <= 0) return vec3(29.0, 16.0, 22.0);
  if (i == 1) return vec3(94.0, 36.0, 24.0);
  if (i == 2) return vec3(184.0, 66.0, 26.0);
  if (i == 3) return vec3(255.0, 122.0, 53.0);
  if (i == 4) return vec3(255.0, 184.0, 112.0);
  return vec3(255.0, 240.0, 207.0);
}

// Le moteur réencode l'image en sRGB après cette passe.
vec3 toLinear(vec3 c) {
  return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

void main() {
  vec3 c = max(texture(input_color, v_uv).rgb, vec3(0.0));
  float l = pow(clamp(dot(c, vec3(0.34, 0.5, 0.16)), 0.0, 1.0), 0.82);
  bool alive = c.r > c.b * 1.3 + 0.02;
  if (alive) l = clamp(l * 1.12 + 0.04, 0.0, 1.0);
  vec2 cell = floor(v_uv * frame.resolution);
  int k = int(clamp(floor(l * 5.0 + bayer8(cell) * 0.94 + 0.03), 0.0, 5.0));
  frag_color = vec4(toLinear((alive ? warm(k) : cold(k)) / 255.0), 1.0);
}
