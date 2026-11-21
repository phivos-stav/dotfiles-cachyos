#version 300 es
// Digital-vibrance style saturation boost (like NVIDIA Control Panel).
// VIBRANCE: 0.0 = no change, 0.3 = noticeable, 0.6 = strong. Negative desaturates.
precision highp float;
in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

const float VIBRANCE = 0.6;

void main() {
    vec4 c = texture(tex, v_texcoord);
    float luma = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    float mx = max(c.r, max(c.g, c.b));
    float mn = min(c.r, min(c.g, c.b));
    float sat = mx - mn;
    // Boost dull colors more than already-saturated ones (vibrance, not plain saturation)
    float amount = 1.0 + VIBRANCE * (1.0 - sat);
    fragColor = vec4(clamp(mix(vec3(luma), c.rgb, amount), 0.0, 1.0), c.a);
}
