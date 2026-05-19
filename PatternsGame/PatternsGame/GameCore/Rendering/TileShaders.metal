#include <metal_stdlib>
using namespace metal;

struct TileVertexIn {
    float2 position [[attribute(0)]];
    float2 textureCoordinate [[attribute(1)]];
};

struct TileVertexOut {
    float4 position [[position]];
    float2 textureCoordinate;
};

vertex TileVertexOut tileVertexShader(TileVertexIn in [[stage_in]]) {
    TileVertexOut out;
    out.position = float4(in.position, 0.0, 1.0);
    out.textureCoordinate = in.textureCoordinate;
    return out;
}

fragment float4 tileFragmentShader(TileVertexOut in [[stage_in]], constant float4 &tint [[buffer(0)]], texture2d<float> tileTexture [[texture(0)]], sampler tileSampler [[sampler(0)]]) {
    if (is_null_texture(tileTexture)) {
        return float4(tint.rgb, 0.72);
    }
    float4 sampled = tileTexture.sample(tileSampler, in.textureCoordinate);
    return float4(sampled.rgb * tint.rgb, sampled.a);
}
