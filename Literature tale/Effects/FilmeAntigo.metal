#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Ruído pseudo-aleatório simples (0...1)
static float hashFilme(float2 p) {
    p = fract(p * float2(233.34, 851.73));
    p += dot(p, p + 23.45);
    return fract(p.x * p.y);
}

// Fundo preto com cara de "filme antigo": cinza bem escuro, granulado
// animado, fibras verticais, riscos finos que pulam de lugar,
// flicker leve e vinheta nas bordas.
[[ stitchable ]] half4 filmeAntigo(float2 position,
                                   half4 color,
                                   float2 size,
                                   float time,
                                   float intensidade) {
    float escala = max(size.x / 1180.0, 0.5);   // ajusta tudo ao tamanho da tela
    float2 uv = position / size;
    float quadro = floor(time * 24.0);           // 24 quadros por segundo

    // Cor de base: preto "de película" (não é preto puro)
    float v = 0.11;

    // 1. Granulado fino que muda a cada quadro
    float2 ponto = floor(position / escala);
    float grao = hashFilme(ponto + quadro * 17.0) - 0.5;
    v += grao * 0.06 * intensidade;

    // 2. Fibras verticais: ruído esticado na vertical
    //    (interpolado na vertical e defasado por coluna, para não formar faixas)
    float coluna = floor(position.x / escala);
    float y = position.y / (escala * 40.0) + hashFilme(float2(coluna, 5.0)) * 10.0;
    float trecho = floor(y);
    float a = hashFilme(float2(coluna, trecho + quadro * 3.0));
    float b = hashFilme(float2(coluna, trecho + 1.0 + quadro * 3.0));
    float fibra = mix(a, b, smoothstep(0.0, 1.0, fract(y))) - 0.5;
    v += fibra * 0.05 * intensidade;

    // 3. Riscos verticais finos que aparecem e trocam de lugar
    float riscos = 0.0;
    float sorteio = floor(time * 10.0);
    for (int i = 0; i < 4; i++) {
        float semente = sorteio + float(i) * 13.7;
        float x = hashFilme(float2(semente, 1.3)) * size.x;
        float aparece = step(0.45, hashFilme(float2(semente, 7.1)));
        float brilho = 0.4 + 0.6 * hashFilme(float2(semente, 3.9));
        float dx = (position.x - x) / escala;
        riscos += aparece * brilho * exp(-dx * dx * 1.5);
    }
    v += riscos * 0.07 * intensidade;

    // 4. Flicker: o brilho geral oscila de leve a cada quadro
    v *= 1.0 + (hashFilme(float2(quadro, 3.0)) - 0.5) * 0.08 * intensidade;

    // 5. Vinheta: bordas e cantos mais escuros
    float2 d = abs(uv - 0.5) * 2.0;              // 0 no centro, 1 na borda
    float borda = length(pow(d, float2(4.0)));
    float vinheta = 1.0 - smoothstep(0.3, 1.3, borda) * 0.75;
    v *= mix(1.0, vinheta, intensidade);

    return half4(half3(saturate(v)), 1.0);
}
