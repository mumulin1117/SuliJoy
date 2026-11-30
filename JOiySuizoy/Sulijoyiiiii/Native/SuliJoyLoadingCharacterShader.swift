nonisolated enum SuliJoyLoadingCharacterShader {
    // 由系统在后台编译，与模型的材质参数及 Swift 顶点布局对应。
    static let source = """
    #include <metal_stdlib>
    using namespace metal;

    struct SuliJoyVertex {
        packed_float3 position;
        packed_float3 normal;
        float2 texture;
    };

    struct SuliJoyPart {
        float4 axisX, axisY, axisZ;
        float4 normalX, normalY, normalZ;
        float4 origin, camera;
        float4 paintColor;
        float4 surface;
    };

    struct SuliJoyFragment {
        float4 position [[position]];
        float3 normal;
        float3 point;
        float2 texture;
    };

    vertex SuliJoyFragment sulijoyLoadingVertex(
        uint vertexID [[vertex_id]],
        const device SuliJoyVertex *mesh [[buffer(0)]],
        constant SuliJoyPart &part [[buffer(1)]]
    ) {
        SuliJoyVertex sample = mesh[vertexID];
        float3x3 model(part.axisX.xyz, part.axisY.xyz, part.axisZ.xyz);
        float3x3 normals(part.normalX.xyz, part.normalY.xyz, part.normalZ.xyz);
        float3 point = model * float3(sample.position) + part.origin.xyz;
        float perspective = 1.0 - point.z / part.camera.w;
        float2 center = float2(part.camera.x * 0.5, part.camera.z);
        float2 projected = (point.xy - center) / perspective + center;
        float2 clip = projected / (part.camera.xy * 0.5) - 1.0;
        float depth = 0.5 - point.z / (part.camera.w * 0.40);
        return {float4(clip * perspective, depth * perspective, perspective), normals * float3(sample.normal), point, sample.texture};
    }

    fragment half4 sulijoyLoadingFragment(SuliJoyFragment input [[stage_in]], constant SuliJoyPart &part [[buffer(1)]]) {
        float3 base = part.paintColor.xyz;
        float finish = part.surface.x;
        float motif = part.surface.y;
        float2 tex = input.texture;
        // 复用定稿的印花、编织纹和发丝条纹。
        if (motif > 1.5 && motif < 2.5) {
            float2 stripe = tex * float2(7.0, 4.5);
            stripe.x += 0.48 * fmod(floor(stripe.y), 2.0);
            float2 p = fract(stripe) - 0.5;
            float petals = 0.225 + 0.064 * cos(5.0 * atan2(p.y, p.x));
            float flower = 1.0 - smoothstep(petals - 0.027, petals + 0.026, length(p));
            base = mix(base, float3(1.0, 0.79, 0.52), flower * 0.91);
            base = mix(base, float3(0.99, 0.58, 0.24), 0.68 * (1.0 - smoothstep(0.046, 0.068, length(p))));
        } else if (motif > 0.5 && motif < 1.5) {
            base *= 1.0 + sin(tex.y * 151.0 + sin(tex.x * 340.0) * 0.8) * 0.055
                       + cos(tex.x * 180.0) * cos(tex.y * 96.0) * 0.035;
        } else if (motif > 2.5) {
            base *= 1.0 + sin(tex.x * 96.0 + 0.9 * sin(tex.y * 9.0)) * 0.04;
        }

        float3 normal = normalize(input.normal);
        float3 sun = normalize(float3(-0.50, 0.81, 0.61));
        float3 bounce = normalize(float3(0.89, 0.19, 0.15));
        float3 rim = normalize(float3(0.43, 0.75, -0.61));
        float3 viewer = normalize(float3(part.camera.x * 0.5, part.camera.z, part.camera.w) - input.point);
        float hemi = saturate(normal.y * 0.52 + 0.48);
        float key = saturate(dot(normal, sun));
        float side = saturate(dot(normal, bounce));
        float back = pow(saturate(dot(normal, rim)), 2.7);
        float sheen = pow(saturate(dot(normal, normalize(sun + viewer))), mix(24.0, 60.0, finish));
        float3 light = mix(float3(0.64, 0.59, 0.58), float3(0.82, 0.83, 0.82), hemi)
                       + float3(0.41, 0.37, 0.29) * key + float3(0.06, 0.12, 0.11) * side;
        return half4(half3(base * light + float3(1, 0.86, 0.66) * (back * 0.11 + sheen * (0.10 + finish * 0.28))), 1);
    }
    """
}
