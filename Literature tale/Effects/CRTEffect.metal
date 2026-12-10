#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Ruído pseudo-aleatório simples (0...1)
static float hash(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// Efeito "tela CRT": tremida, aberração cromática, listras verticais,
// granulado, faixa de brilho que passa devagar, flicker e vinheta.
[[ stitchable ]] half4 crtEffect(float2 position,
                                 SwiftUI::Layer layer,
                                 float2 size,
                                 float time,
                                 float intensidade) {
    float escala = size.x / 1180.0;          // ajusta tudo ao tamanho da tela
    float2 uv = position / size;

    // 1. Tremida horizontal leve (as linhas "ondulam" um pouquinho)
    float tremida = sin(uv.y * 40.0 + time * 6.0) * 0.4
                  + sin(uv.y * 7.0  - time * 2.3) * 0.3;
    float2 pos = position + float2(tremida * escala * intensidade, 0.0);

    // 2. Aberração cromática: vermelho, verde e azul deslocados
    float2 desloc = float2(2.5, 1.5) * escala * intensidade;
    float2 limite = size - 1.0;
    half4 cor = layer.sample(clamp(pos, float2(0.0), limite));
    half r = layer.sample(clamp(pos - desloc, float2(0.0), limite)).r;
    half b = layer.sample(clamp(pos + desloc, float2(0.0), limite)).b;
    float3 rgb = float3(r, cor.g, b);

    // 3. Listras verticais (grade de fósforo do CRT)
    float periodo = 8.0 * escala;
    float listra = 0.5 + 0.5 * sin(position.x * 6.2831 / periodo);
    rgb *= mix(1.0, 0.82 + 0.18 * listra, intensidade);

    // 4. Granulado animado (24 quadros por segundo)
    float quadro = floor(time * 24.0);
    float grao = hash(floor(position / max(escala, 1.0)) + quadro) - 0.5;
    rgb += grao * 0.12 * intensidade;

    // 5. Faixa vertical de brilho que atravessa a tela devagar
    float centroFaixa = fract(time * 0.05) * 1.6 - 0.3;
    float faixa = exp(-pow((uv.x - centroFaixa) / 0.08, 2.0));
    rgb += faixa * 0.10 * intensidade;

    // 6. Flicker sutil
    rgb *= 1.0 + 0.015 * sin(time * 55.0) * intensidade;

    // 7. Vinheta com cantos escuros e arredondados
    float2 d = abs(uv - 0.5) * 2.0;           // 0 no centro, 1 na borda
    float borda = length(pow(d, float2(4.0)));
    float vinheta = 1.0 - smoothstep(0.35, 1.25, borda);
    rgb *= mix(1.0, vinheta, intensidade);

    return half4(half3(saturate(rgb)), cor.a);
}
