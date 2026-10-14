// SPDX-FileCopyrightText: 2026 Pier Luigi Fiorini <pierluigi.fiorini@gmail.com>
// SPDX-License-Identifier: MPL-2.0

#version 440

#extension GL_GOOGLE_include_directive : enable

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float in_mappingValid;
    vec2 in_surfaceSize;
    vec2 in_offset;
    vec2 in_xBasis;
    vec2 in_yBasis;
    vec4 in_corners;
};
layout(binding = 1) uniform sampler2D source;

#include "sdf.glsl"

void main()
{
    if (in_mappingValid == 0.0) {
        fragColor = vec4(0.0);
        return;
    }
    vec2 position = in_offset + qt_TexCoord0.x * in_xBasis + qt_TexCoord0.y * in_yBasis
        - in_surfaceSize * 0.5;
    float distance = sdf_rounded_rectangle(position, in_surfaceSize * 0.5, in_corners);
    float smoothing = max(fwidth(distance), 0.0001);
    float coverage = 1.0 - smoothstep(-smoothing * 0.5, smoothing * 0.5, distance);
    fragColor = texture(source, qt_TexCoord0) * qt_Opacity * coverage;
}
