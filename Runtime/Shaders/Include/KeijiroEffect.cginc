// KeijiroTube-style disappearing-segment effect for hand-written
// brush shaders. See 0_Subgraphs/KeijiroEffect.hlsl for the design.
//
// Usage in a shader:
//   Properties: _KeijiroMode/_KeijiroDensity/_KeijiroSpeed/_KeijiroAtlasV
//   (Mode default 0 = off; 1 = tube contraction, 2 = ribbon discard)
//   Vertex:   v.vertex.xyz = KeijiroVertex(v.vertex.xyz, texcoord, normal);
//             (texcoord must be float4 with radius in .z for Mode 1)
//   Fragment: KeijiroDiscard(texcoord);  // Mode 2 only, no-op otherwise
//
// The including shader must declare the four uniforms and include
// TimeOverride.cginc (for GetTime) before this file, or define
// KEIJIRO_NO_TIME_OVERRIDE to use _Time directly.

#ifndef OPENBRUSH_KEIJIRO_EFFECT_CGINC
#define OPENBRUSH_KEIJIRO_EFFECT_CGINC

float KeijiroPulseAmount(float uvx)
{
#ifdef KEIJIRO_NO_TIME_OVERRIDE
    float t = _Time.y;
#else
    float t = GetTime().y;
#endif
    float wave = sin((uvx * _KeijiroDensity - t * _KeijiroSpeed) * 6.2831853);
    return smoothstep(0.45, 0.5, saturate(wave));
}

float3 KeijiroVertex(float3 pos, float4 uv, float3 normal)
{
    if (_KeijiroMode > 0.5 && _KeijiroMode < 1.5)
    {
        pos -= KeijiroPulseAmount(uv.x) * uv.z * normal;
    }
    return pos;
}

void KeijiroDiscard(float2 uv)
{
    if (_KeijiroMode > 1.5)
    {
        float pulse = KeijiroPulseAmount(uv.x);
        float a = frac(uv.y * max(_KeijiroAtlasV, 1.0));
        float halfVisible = 0.5 * (1.0 - pulse);
        clip(halfVisible - abs(a - 0.5));
    }
}

#endif
