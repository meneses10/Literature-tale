#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Ruído pseudo-aleatório simples (0...1)
static float hashPapel(float2 p) {
    p = fract(p * float2(233.34, 851.73));
    p += dot(p, p + 23.45);
    return fract(p.x * p.y);
}

// Fundo de "papel antigo" (sépia): bege com granulado forte e animado,
// fibras verticais, flicker leve e vinheta escura nos cantos.
// É o mesmo jeito do filmeAntigo, só que claro em vez de preto.
[[ stitchable ]] half4 papelAntigo(float2 position,
                                   half4 color,
                                   float2 size,
                                   float time,
                                   float intensidade) {
    float escala = max(size.x / 1180.0, 0.5);   // ajusta tudo ao tamanho da tela
    float2 uv = position / size;
    float quadro = floor(time * 24.0);           // 24 quadros por segundo

    // Cor de base: bege de papel envelhecido
    float3 papel = float3(0.80, 0.74, 0.65);

    // 1. Granulado: pontinhos de ~1,5 px que mudam a cada quadro
    float2 ponto = floor(position / (escala * 1.5));
    float grao = hashPapel(ponto + quadro * 17.0) - 0.5;

    // 2. Fibras verticais bem suaves (como no filme antigo)
    float coluna = floor(position.x / escala);
    float y = position.y / (escala * 40.0) + hashPapel(float2(coluna, 5.0)) * 10.0;
    float trecho = floor(y);
    float a = hashPapel(float2(coluna, trecho + quadro * 3.0));
    float b = hashPapel(float2(coluna, trecho + 1.0 + quadro * 3.0));
    float fibra = mix(a, b, smoothstep(0.0, 1.0, fract(y))) - 0.5;

    // Junta granulado + fibras (o granulado é o mais forte, como na referência)
    float v = 1.0 + grao * 0.22 * intensidade + fibra * 0.06 * intensidade;

    // 3. Flicker: o brilho geral oscila de leve a cada quadro
    v *= 1.0 + (hashPapel(float2(quadro, 3.0)) - 0.5) * 0.05 * intensidade;

    // 4. Vinheta: cantos bem escuros, centro claro, formato arredondado
    float2 d = abs(uv - 0.5) * 2.0;              // 0 no centro, 1 na borda
    float borda = length(pow(d, float2(3.0)));
    float vinheta = 1.0 - smoothstep(0.35, 1.25, borda) * 0.9;

    float3 cor = papel * v * mix(1.0, vinheta, intensidade);
    return half4(half3(saturate(cor)), 1.0);
}
