// Bright pulse travelling along the drawn direction, for Shader Graph
// Custom Function nodes. Add the output to SurfaceDescription.Emission.
//
// UV.x is the length-direction coordinate of the stroke:
//   - distance-UV brushes: accumulates with drawn length (scaled by
//     tile rate / brush size), so Density is pulses per UV unit
//   - stretch-UV brushes: normalized 0..1 over the stroke, so Density
//     is pulses per stroke
// Speed is in pulse cycles per second; negative values reverse direction.
// Width and Softness are fractions of one pulse period.
// Set Strength to 0 to disable (the default in shared graphs, so only
// materials that opt in show the pulse).
//
// Time comes from GetBrushTime(), so Lua shader scripting time override
// (_TimeSpeed / _TimeBlend / _TimeOverrideValue) applies as usual. The
// graph must declare those properties, as the brush graphs already do.

#ifndef OPENBRUSH_BRUSH_PULSE_INCLUDED
#define OPENBRUSH_BRUSH_PULSE_INCLUDED

#include "Packages/com.icosa.open-brush-unity-tools/Runtime/Shaders/0_Subgraphs/BrushTime.hlsl"

float BrushPulseAmount(float coord, float density, float speed,
                       float width, float softness)
{
    float phase = frac(coord * density - GetBrushTime().y * speed);
    float dist = abs(phase - 0.5);
    float halfWidth = width * 0.5;
    return 1.0 - smoothstep(halfWidth, halfWidth + max(softness, 0.001), dist);
}

void BrushPulse_float(float4 UV, float Density, float Speed, float Width,
                      float Softness, float Strength, float4 PulseColor,
                      out float3 Out)
{
    float amount = BrushPulseAmount(UV.x, Density, Speed, Width, Softness);
    Out = PulseColor.rgb * (amount * Strength);
}

void BrushPulse_half(half4 UV, half Density, half Speed, half Width,
                     half Softness, half Strength, half4 PulseColor,
                     out half3 Out)
{
    float amount = BrushPulseAmount((float)UV.x, (float)Density, (float)Speed,
                                    (float)Width, (float)Softness);
    Out = PulseColor.rgb * ((half)amount * Strength);
}

#endif
