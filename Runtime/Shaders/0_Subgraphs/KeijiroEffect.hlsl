// KeijiroTube-style disappearing-segment effect, for Shader Graph
// Custom Function nodes (vertex + fragment).
//
// The stroke does not stay whole: a travelling wave makes segments
// vanish completely and reappear with pointed tips, moving in the
// drawn direction, like the original KeijiroTube brush:
//   wave  = sin(uv.x - time * 2)
//   pulse = smoothstep(.45, .5, saturate(wave))
//   pos   = pos - pulse * radius * normal
//
// Mode (material property, default 0 = off so shared graphs only
// affect materials that opt in):
//   0 = off
//   1 = tube contraction: vertex shrinks to the centreline using
//       uv0.z as radius (brushes with TubeStoreRadiusInTexcoord0Z)
//   2 = ribbon discard: fragment alpha profile across uv.y gives
//       pointed tips without needing the ribbon half-width.
//       AtlasV is the brush TextureAtlasV (usually 1, Ink = 4).
//
// Density is wave cycles per UV.x unit (distance-UV brushes) or
// cycles per stroke (stretch-UV brushes). Speed is cycles/second.
// Time comes from GetBrushTime(), so Lua shader scripting time
// override applies; the graph must declare those properties.

#ifndef OPENBRUSH_KEIJIRO_EFFECT_INCLUDED
#define OPENBRUSH_KEIJIRO_EFFECT_INCLUDED

#include "Packages/com.icosa.open-brush-unity-tools/Runtime/Shaders/0_Subgraphs/BrushTime.hlsl"

float KeijiroPulse(float uvx, float density, float speed)
{
    float wave = sin((uvx * density - GetBrushTime().y * speed) * 6.2831853);
    return smoothstep(0.45, 0.5, saturate(wave));
}

void KeijiroVertex_float(float4 UV, float3 PosIn, float3 Normal,
                         float Mode, float Density, float Speed,
                         out float3 PosOut)
{
    float pulse = (Mode > 0.5 && Mode < 1.5)
        ? KeijiroPulse(UV.x, Density, Speed) : 0.0;
    PosOut = PosIn - pulse * UV.z * Normal;
}

void KeijiroVertex_half(half4 UV, half3 PosIn, half3 Normal,
                        half Mode, half Density, half Speed,
                        out half3 PosOut)
{
    float3 posOut;
    KeijiroVertex_float((float4)UV, (float3)PosIn, (float3)Normal,
                        (float)Mode, (float)Density, (float)Speed, posOut);
    PosOut = (half3)posOut;
}

void KeijiroAlpha_float(float4 UV, float AlphaIn,
                        float Mode, float Density, float Speed, float AtlasV,
                        out float AlphaOut)
{
    AlphaOut = AlphaIn;
    if (Mode > 1.5)
    {
        float pulse = KeijiroPulse(UV.x, Density, Speed);
        float a = frac(UV.y * max(AtlasV, 1.0));
        float halfVisible = 0.5 * (1.0 - pulse);
        AlphaOut = AlphaIn * step(abs(a - 0.5), halfVisible);
    }
}

void KeijiroAlpha_half(half4 UV, half AlphaIn,
                       half Mode, half Density, half Speed, half AtlasV,
                       out half AlphaOut)
{
    float alphaOut;
    KeijiroAlpha_float((float4)UV, (float)AlphaIn, (float)Mode,
                       (float)Density, (float)Speed, (float)AtlasV, alphaOut);
    AlphaOut = (half)alphaOut;
}

#endif
