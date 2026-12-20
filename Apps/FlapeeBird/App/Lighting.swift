import SpriteKit

// GBDemoLevel.baseLighting and Lighting.render. Sky and additive sun are
// separate so neither contributes opacity to the radial visibility samples.
final class Daylight {
    let sun = SKSpriteNode(imageNamed: "sun")
    let foreground = SKEffectNode()
    private let center = SKUniform(name: "u_center", vectorFloat2: SIMD2<Float>(0.5, 0.5))

    init() {
        sun.size = CGSize(width: 200, height: 200)
        sun.color = UIColor(red: 252/255, green: 1, blue: 1/255, alpha: 1)
        sun.colorBlendFactor = 1
        sun.alpha = 0.2
        sun.blendMode = .add
        sun.zPosition = 0.1
        foreground.zPosition = 1
        foreground.shouldEnableEffects = true
        foreground.shader = SKShader(source: Self.fragment, uniforms: [center])
    }

    func update(time: Double, floor: CGFloat, height: CGFloat) {
        guard height > 0 else { return }
        let x = 0.5 + 0.4 * sin(2 * Double.pi * time / 250)
        let y = floor + 400 * (0.9 + 0.4 * sin(.pi * time.truncatingRemainder(dividingBy: 230) / 230))
        sun.position = CGPoint(x: 400*x, y: y)
        center.vectorFloat2Value = SIMD2(Float(x), Float(y / height))
    }

    // LightingGenerator.glsl.fragment + LightingCompositor.glsl.fragment.
    // SpriteKit supplies premultiplied RGB. Fold the final sky contribution
    // into source-over alpha: sky weight = (1 - coverage) * (1 - rayMix).
    private static let fragment = """
    void main() {
        vec2 uv = v_tex_coord;
        vec4 c = texture2D(u_texture, uv);
        vec2 edge = uv - u_center;
        vec2 ray = edge;
        vec2 sums = vec2(c.a);
        for (int i = 0; i < 16; i++) {
            edge *= 0.9875;
            ray *= 0.95625;
            sums.x += texture2D(u_texture, edge + u_center).a;
            sums.y += texture2D(u_texture, ray + u_center).a;
        }
        vec2 mask = pow(sums / 16.0, vec2(0.4545, 0.9545));
        float light = 1.0 - smoothstep(0.4, 1.0, mask.x);
        float rays = min(1.0 - c.a, 0.45 * smoothstep(0.0, 1.0, mask.y));
        float b = smoothstep(0.0, 0.3, c.r + c.g + c.b) * c.a;
        c.rgb += vec3(124.0, 215.0, 231.0) * (0.3 / 255.0) * light * b;
        gl_FragColor = mix(c, vec4(vec3(122.0, 211.0, 226.0) * (0.9 / 255.0), 1.0), rays);
    }
    """
}
