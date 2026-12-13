

// Gradiente CSS: linear, radial, conico, quad, mesh, espiral e girassol de Fibonacci.
// Versao para Synesthesia: reage ao som, tem seda, luz, halo e video dentro da moldura.
const float VOLTA = 6.28318530718;
int g_tipo; int g_paleta; int g_animacao; float g_velocidade; float g_fase; float g_angulo; float g_deslocar; float g_tamanho; float g_centroX; float g_centroY; int g_borda; int g_mistura; float g_suavidade; float g_forcaRuido; float g_escalaRuido; float g_variacao; float g_granulado; int g_quantidade; vec4 g_cor1; float g_pos1; vec4 g_cor2; float g_pos2; vec4 g_cor3; float g_pos3; vec4 g_cor4; float g_pos4; vec4 g_cor5; float g_pos5; vec4 g_cor6; float g_pos6; int g_moldura; int g_corMoldura; float g_espessura; float g_canto; float g_margem; float g_brilhoMoldura; float g_velMoldura; float g_largMoldura; float g_altMoldura; float g_molduraX; float g_molduraY; int g_textura; int g_areaTextura; float g_larguraFaixa; float g_anguloTextura; float g_forcaTextura; float g_aberturaVeneziana; int g_animarTextura; float g_velTextura; float g_brilho; float g_contraste; float g_saturacao; float g_vinheta; float g_escurecerCentro; float g_voltaMoldura; float g_faseTextura;
float sGrave, sAgudo, sBatida, fAnim, acesa = 0.0;

// Canal verde: espectro ja suavizado pelo Synesthesia
float espectro(float x) { return clamp(texture(syn_Spectrum, x).g, 0.0, 1.0); }

// ---------- Utilitarios seguros para GLSL ----------

int modInt(int x, int m) {
    float r = mod(float(x), float(m));
    int idx = int(floor(r + 0.5));
    if (idx >= m) idx -= m;
    if (idx < 0) idx += m;
    return idx;
}

vec4 gc_rgb(float r, float g, float b) {
    return vec4(r, g, b, 255.0) / 255.0;
}

vec4 lerCor(vec4 c[6], int idx) {
    if (idx == 0) return c[0];
    if (idx == 1) return c[1];
    if (idx == 2) return c[2];
    if (idx == 3) return c[3];
    if (idx == 4) return c[4];
    return c[5];
}

vec4 lerCanto(vec4 c[4], int idx) {
    if (idx == 0) return c[0];
    if (idx == 1) return c[1];
    if (idx == 2) return c[2];
    return c[3];
}

// ---------- Conversao de espaco de cor (sRGB <-> OKLab) ----------

vec3 paraLinear(vec3 c) {
    c = max(c, 0.0);
    return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
}

vec3 paraSrgb(vec3 c) {
    c = max(c, 0.0);
    return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c));
}

vec3 paraOklab(vec3 c) {
    c = paraLinear(c);
    vec3 m = vec3(
        0.4122214708 * c.r + 0.5363325363 * c.g + 0.0514459929 * c.b,
        0.2119034982 * c.r + 0.6806995451 * c.g + 0.1073969566 * c.b,
        0.0883024619 * c.r + 0.2817188376 * c.g + 0.6299787005 * c.b
    );
    m = pow(max(m, 0.0), vec3(1.0 / 3.0));
    return vec3(
        0.2104542553 * m.x + 0.7936177850 * m.y - 0.0040720468 * m.z,
        1.9779984951 * m.x - 2.4285922050 * m.y + 0.4505937099 * m.z,
        0.0259040371 * m.x + 0.7827717662 * m.y - 0.8086757660 * m.z
    );
}

vec3 deOklab(vec3 c) {
    vec3 m = vec3(
        c.x + 0.3963377774 * c.y + 0.2158037573 * c.z,
        c.x - 0.1055613458 * c.y - 0.0638541728 * c.z,
        c.x - 0.0894841775 * c.y - 1.2914855480 * c.z
    );
    m = m * m * m;
    return paraSrgb(vec3(
         4.0767416621 * m.x - 3.3077115913 * m.y + 0.2309699292 * m.z,
        -1.2684380046 * m.x + 2.6097574011 * m.y - 0.3413193965 * m.z,
        -0.0041960863 * m.x - 0.7034186147 * m.y + 1.7076147010 * m.z
    ));
}

// Mistura premultiplicada no espaco ja convertido
vec4 misturarPre(vec4 a, vec4 b, float k) {
    float alfa = mix(a.a, b.a, k);
    vec3 cor = mix(a.rgb * a.a, b.rgb * b.a, k) / max(alfa, 1e-5);
    return vec4(cor, alfa);
}

vec4 misturar(vec4 a, vec4 b, float k) {
    if (g_mistura == 1) {
        a.rgb = paraOklab(a.rgb);
        b.rgb = paraOklab(b.rgb);
    }
    vec4 res = misturarPre(a, b, k);
    if (g_mistura == 1) res.rgb = deOklab(res.rgb);
    return vec4(clamp(res.rgb, 0.0, 1.0), res.a);
}

// ---------- Paletas (carregadas uma unica vez por pixel) ----------

void carregarPaleta(out vec4 c[6], out float p[6], out int n) {
    c[0] = g_cor1; c[1] = g_cor2; c[2] = g_cor3; c[3] = g_cor4; c[4] = g_cor5; c[5] = g_cor5;
    p[0] = 0.0; p[1] = 25.0; p[2] = 50.0; p[3] = 75.0; p[4] = 100.0; p[5] = 100.0;
    n = 5;
}

vec4 amostrarRampa(vec4 c[6], float p[6], int n, float u) {
    float up = u * 100.0;
    if (up <= p[0]) return c[0];
    float pAnt = p[0];
    vec4 cAnt = c[0];
    float suav = g_suavidade * 0.01;
    for (int i = 1; i < 6; i++) {
        if (i >= n) break;
        float pAtual = max(p[i], pAnt);
        if (up <= pAtual) {
            float k = (up - pAnt) / max(pAtual - pAnt, 1e-4);
            k = mix(k, smoothstep(0.0, 1.0, k), suav);
            return misturar(cAnt, c[i], k);
        }
        pAnt = pAtual;
        cAnt = c[i];
    }
    return cAnt;
}

float aplicarBorda(float u) {
    if (g_borda == 0) return 1.0 - abs(mod(u, 2.0) - 1.0);
    if (g_borda == 1) return fract(u);
    return clamp(u, 0.0, 1.0);
}

// ---------- Ruido e Hash ----------

float gc_ign(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

float gc_hash(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec2 sorteio(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yzx + 33.33);
    return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0;
}

float ruidoSuave(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    return mix(
        mix(dot(sorteio(i), f), dot(sorteio(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0)), u.x),
        mix(dot(sorteio(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0)), dot(sorteio(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0)), u.x),
        u.y
    );
}

vec2 ruido2(vec2 p) {
    return vec2(ruidoSuave(p), ruidoSuave(p + vec2(37.2, 91.7)));
}

// ---------- Modos Linear / Radial / Conico ----------

vec4 corClassica(vec2 px, vec2 tela, vec4 c[6], float p[6], int n, float fAnim) {
    float t = fAnim * VOLTA;
    float angEfetivo = g_angulo;
    if (g_animacao == 2 && g_tipo != 1) angEfetivo += fAnim * 360.0;
    if (g_animacao == 3) angEfetivo += sin(t) * 22.0;

    float a = angEfetivo * VOLTA / 360.0;
    vec2 meio = vec2(g_centroX, g_centroY) * 0.01 * tela;
    if (g_animacao == 2 && g_tipo == 1) meio += min(tela.x, tela.y) * 0.12 * vec2(cos(t), sin(t));

    vec2 d = px - meio;
    float esc = max(g_tamanho * 0.01, 0.001);
    if (g_animacao == 4 && g_tipo != 2) esc *= exp2(sin(t) * 0.45);

    float u = 0.0;
    if (g_tipo == 0) {
        vec2 dir = vec2(sin(a), cos(a));
        float comprimento = abs(tela.x * dir.x) + abs(tela.y * dir.y);
        u = dot(d, dir) / (comprimento * esc) + 0.5;
        if (g_animacao == 3) u += 0.06 * sin(dot(d, vec2(-dir.y, dir.x)) / max(min(tela.x, tela.y), 1.0) * 6.0 + t);
    } else if (g_tipo == 1) {
        vec2 g_canto = max(meio, tela - meio);
        u = length(d) / (length(g_canto) * esc);
        if (g_animacao == 3) u += 0.05 * smoothstep(0.0, 0.5, u) * sin(atan(d.y, d.x) * 4.0 + t);
    } else {
        u = fract((atan(d.x, d.y) - a) / VOLTA);
        if (g_animacao == 4) u += 0.1 * sin(t) * sin(u * VOLTA);
        u /= esc;
        if (g_borda == 0) u *= 2.0; // Fecha o ciclo 0->1->0 sem emenda em 360 graus
    }

    float desl = g_deslocar + (g_animacao == 1 ? fAnim : 0.0);
    if (g_borda == 0) u -= 2.0 * desl;
    else u -= desl;

    return amostrarRampa(c, p, n, aplicarBorda(u));
}

// ---------- Fibonacci: espiral aurea e girassol ----------

const float AUREO = 1.61803398875;
const float LNPHI = 0.48121182506;

// Voltas da espiral aurea: o raio cresce AUREO a cada quarto de volta.
float voltaAurea(vec2 q, float aperto) {
    return atan(q.x, q.y) / VOLTA - log(max(length(q), 1e-4)) / (4.0 * LNPHI) * aperto;
}

// Cor em uma volta da espiral; 'px1' e o g_tamanho de um pixel em voltas (suaviza a virada do Repetir)
vec4 corDaVolta(float u, float px1, vec4 c[6], float p[6], int n) {
    if (g_borda == 0) return amostrarRampa(c, p, n, 1.0 - abs(mod(2.0 * u, 2.0) - 1.0));
    u = fract(u);
    vec4 cor = amostrarRampa(c, p, n, u);
    float w = clamp(px1 * 1.5, 1e-4, 0.5);
    if (u > 1.0 - w) cor = misturar(cor, c[0], (u - 1.0 + w) / w);
    return cor;
}

vec4 corEspiral(vec2 px, vec2 tela, vec4 c[6], float p[6], int n, float fAnim) {
    float t = fAnim * VOLTA, a = (g_angulo - 90.0) * VOLTA / 360.0;
    float ref = 0.5 * min(tela.x, tela.y);
    vec2 q = (px - vec2(g_centroX, g_centroY) * 0.01 * tela) / ref;
    float r = max(length(q), 1.5 / ref);
    float aperto = 100.0 / max(g_tamanho, 5.0);
    if (g_animacao == 4) aperto *= exp2(sin(t) * 0.45);
    float u = voltaAurea(q * (r / max(length(q), 1e-5)), aperto) - a / VOLTA - g_deslocar;
    if (g_animacao == 1) u -= fAnim;
    if (g_animacao == 2) u += fAnim;
    if (g_animacao == 3) u += 0.12 * sin(log(r) * 3.0 - t);
    return corDaVolta(u, (0.16 + 0.52 * aperto) / (r * ref), c, p, n);
}

// Semente j: raio = passo * sqrt(j + nasc), g_angulo = j * g_angulo aureo.
void testarSemente(float j, float nasc, float giro, vec2 q, inout vec4 perto, inout float d2) {
    if (j + nasc < 0.0) return;
    float an = (fract(j * (AUREO - 1.0)) + giro) * VOLTA;
    vec2 s = sqrt(j + nasc) * vec2(sin(an), cos(an));
    float d = length(q - s);
    if (abs(j - perto.w) < 0.5) return;
    if (d < perto.z) { d2 = perto.z; perto = vec4(s, d, j); }
    else d2 = min(d2, d);
}

vec4 corGirassol(vec2 px, vec2 tela, vec4 c[6], float p[6], int n, float fAnim) {
    float t = fAnim * VOLTA, a = (g_angulo - 90.0) / 360.0;
    float passo = 0.5 * length(tela) / sqrt(233.0) * max(g_tamanho, 5.0) * 0.01;
    if (g_animacao == 4) passo *= exp2(sin(t) * 0.35);
    vec2 q = (px - vec2(g_centroX, g_centroY) * 0.01 * tela) / passo;
    float giro = a + (g_animacao == 2 ? fAnim : 0.0);
    float giroCor = giro; // a cor nao acompanha o giro do nascimento, senao o loop pula
    if (g_animacao == 3) giro += 0.035 * sin(log(length(q) + 1.0) * 2.0 - t);

    // Fluir: nascem 13 sementes por ciclo (13 e Fibonacci, entao o padrao fecha sem emenda)
    float nasc = g_animacao == 1 ? 13.0 * fAnim : 0.0;
    if (g_animacao == 1) giro += fAnim * 0.03444185375;

    // Vizinhas ficam a numeros de Fibonacci de distancia: basta procurar na malha local
    float i2 = dot(q, q);
    float k = max(2.0, floor(log(4.0 * 3.14159265 * 2.2360679775 * max(i2, 0.05)) / (2.0 * LNPHI)));
    float f0 = floor(pow(AUREO, k) / 2.2360679775 + 0.5), f1 = floor(pow(AUREO, k + 1.0) / 2.2360679775 + 0.5);
    float sinal = mod(k, 2.0) < 0.5 ? -1.0 : 1.0;
    float g0 = sinal * pow(AUREO, -k), g1 = -sinal * pow(AUREO, -k - 1.0);
    float th = fract(atan(q.x, q.y) / VOLTA - giro), al = i2 - nasc;
    float det = g0 * f1 - g1 * f0;
    vec4 perto = vec4(0.0, 0.0, 1e5, -999.0);
    float d2 = 1e5;
    for (int v = -1; v <= 1; v++) {
        vec2 m = floor(vec2(((th + float(v)) * f1 - al * g1) / det, (al * g0 - (th + float(v)) * f0) / det) + 0.5);
        for (int x = -1; x <= 1; x++)
            for (int y = -1; y <= 1; y++)
                testarSemente(dot(m + vec2(float(x), float(y)), vec2(f0, f1)), nasc, giro, q, perto, d2);
    }
    if (i2 < 16.0) for (int z = 0; z < 22; z++) testarSemente(float(z) - floor(nasc), nasc, giro, q, perto, d2);

    // Cada semente recebe a cor da espiral aurea no seu centro
    float un = voltaAurea(perto.xy + 1e-3, 1.0) - giroCor - g_deslocar;
    if (g_animacao == 1) un -= fAnim;
    float suav = g_suavidade * 0.01;
    float up = voltaAurea(q + 1e-3, 1.0) - giroCor - g_deslocar - (g_animacao == 1 ? fAnim : 0.0);
    vec4 cor = corDaVolta(un, 0.0, c, p, n);
    cor = misturar(cor, corDaVolta(up, 0.01, c, p, n), suav);
    float beira = (d2 - perto.z) * 0.5;
    float volume = smoothstep(0.0, 0.55, beira) * 0.55 + 0.45;
    cor.rgb *= mix(volume, 1.0, suav);
    return cor;
}

// ---------- Modo Quad ----------

vec4 corQuad(vec2 px, vec2 tela, vec4 c[6], float p[6], int n, float fAnim) {
    vec4 cantos[4];
    for (int i = 0; i < 4; i++) {
        cantos[i] = amostrarRampa(c, p, n, float(i) / 3.0);
        if (g_mistura == 1) cantos[i].rgb = paraOklab(cantos[i].rgb);
    }

    float giro = 4.0 * (g_deslocar + (g_animacao == 2 ? fAnim : 0.0));
    vec4 rot[4];
    for (int i = 0; i < 4; i++) {
        float f = float(i) + giro;
        int i0 = modInt(int(floor(f)), 4);
        int i1 = modInt(i0 + 1, 4);
        rot[i] = misturarPre(lerCanto(cantos, i0), lerCanto(cantos, i1), fract(f));
    }

    float a = (g_angulo - 90.0) * VOLTA / 360.0;
    float esc = max(g_tamanho * 0.01, 0.001);
    float t = fAnim * VOLTA;
    if (g_animacao == 4) esc *= exp2(sin(t) * 0.45);

    vec2 d = px - vec2(g_centroX, g_centroY) * 0.01 * tela;
    if (g_animacao == 1) d += tela * 0.25 * vec2(sin(t), sin(2.0 * t + 0.8) * 0.8);

    float ca = cos(a), sa = sin(a);
    d = vec2(d.x * ca - d.y * sa, d.x * sa + d.y * ca);

    vec2 q = d / (tela * esc) + 0.5;
    if (g_animacao == 3) q += 0.14 * vec2(sin(q.y * 5.0 + t), sin(q.x * 4.0 - t + 1.3));

    q.x = aplicarBorda(q.x);
    q.y = aplicarBorda(q.y);
    float suav = g_suavidade * 0.01;
    q = mix(q, smoothstep(0.0, 1.0, q), suav);

    vec4 baseB = misturarPre(rot[3], rot[2], q.x);
    vec4 topoB = misturarPre(rot[0], rot[1], q.x);
    vec4 res = misturarPre(baseB, topoB, q.y);

    if (g_mistura == 1) res.rgb = deOklab(res.rgb);
    return vec4(clamp(res.rgb, 0.0, 1.0), res.a);
}

// ---------- Modo Mesh ----------

vec2 pontoBaseMesh(int i) {
    if (i == 0) return vec2(-0.42,  0.38);
    if (i == 1) return vec2( 0.40,  0.42);
    if (i == 2) return vec2( 0.38, -0.36);
    if (i == 3) return vec2(-0.36, -0.42);
    if (i == 4) return vec2( 0.02,  0.05);
    return vec2(0.04, -0.48);
}

vec4 corMesh(vec2 px, vec2 tela, vec4 c[6], float p[6], int n, float fAnim) {
    int total = (g_paleta == 0) ? n : 6;
    vec4 manchas[6];
    for (int i = 0; i < 6; i++) {
        if (i >= total) {
            manchas[i] = vec4(0.0);
        } else {
            vec4 mc = (g_paleta == 0) ? c[i] : amostrarRampa(c, p, n, float(i) / 5.0);
            if (g_mistura == 1) mc.rgb = paraOklab(mc.rgb);
            manchas[i] = mc;
        }
    }

    float a = (g_angulo - 90.0) * VOLTA / 360.0;
    float tm = fAnim * VOLTA;
    float v = floor(g_variacao + 0.5);
    float t = g_deslocar * VOLTA + (g_animacao == 1 ? tm : 0.0);

    vec2 d = px - vec2(g_centroX, g_centroY) * 0.01 * tela;
    float ca = cos(a), sa = sin(a);
    d = vec2(d.x * ca - d.y * sa, d.x * sa + d.y * ca);

    // Media geometrica evita distorcao das manchas em paineis ultra-wide
    float refTela = sqrt(tela.x * tela.y);
    vec2 q = d / (refTela * max(g_tamanho * 0.01, 0.001));

    if (g_animacao == 3) {
        float g = 1.5 * sin(tm) * exp(-dot(q, q) * 2.5);
        float cg = cos(g), sg = sin(g);
        q = vec2(q.x * cg - q.y * sg, q.x * sg + q.y * cg) + 0.08 * vec2(cos(tm), sin(tm));
    }

    float pulso = (g_animacao == 4) ? sin(tm) : 0.0;
    vec2 nCoord = q * max(g_escalaRuido * 0.01, 0.01) * 1.7 + v * vec2(7.31, 3.17) + 0.7 * vec2(cos(t), sin(t));
    vec2 w = ruido2(nCoord);
    w = ruido2(nCoord + 0.5 * w + 11.0) + 0.5 * w;
    q = q * exp2(-0.45 * pulso) + w * g_forcaRuido * 0.011 * (1.0 + 0.6 * pulso);

    vec4 soma = vec4(0.0);
    float pesos = 0.0;
    float fTotal = float(total);

    for (int i = 0; i < 6; i++) {
        if (i >= total) break;
        float giro = float(i) + (g_animacao == 2 ? fAnim * fTotal : 0.0);
        int g0 = modInt(int(floor(giro)), total);
        int g1 = modInt(g0 + 1, total);
        vec4 corM = misturarPre(lerCor(manchas, g0), lerCor(manchas, g1), fract(giro));

        vec2 posM = pontoBaseMesh(i)
            + 0.22 * sorteio(vec2(float(i) * 3.7 + 1.0, v * 5.3 + 2.0))
            + 0.12 * vec2(sin(t + float(i) * 2.1), cos(t + float(i) * 1.7));
        vec2 e = q - posM;
        float k = exp(-dot(e, e) * 6.5) + 1e-5;
        soma += vec4(corM.rgb * corM.a, corM.a) * k;
        pesos += k;
    }

    soma /= pesos;
    vec3 cor = soma.rgb / max(soma.a, 1e-5);
    if (g_mistura == 1) cor = deOklab(cor);
    return vec4(clamp(cor, 0.0, 1.0), soma.a);
}

// ---------- Moldura ----------

float caixaRedonda(vec2 d, vec2 h, float r) {
    vec2 q = abs(d) - h + r;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

vec2 meiaMoldura(vec2 tela) {
    return max(0.5 * tela * vec2(g_largMoldura, g_altMoldura) * 0.01 - g_margem * 0.01 * min(tela.x, tela.y), vec2(4.0));
}

float distMoldura(vec2 px, vec2 tela) {
    vec2 h = meiaMoldura(tela);
    return caixaRedonda(px - vec2(g_molduraX, g_molduraY) * 0.01 * tela, h, g_canto * 0.01 * min(h.x, h.y));
}

// Ponto do contorno mais proximo na direcao do pixel, e posicao 0..1 ao longo do perimetro
float perimetro(vec2 d, vec2 h, out vec2 e) {
    vec2 q = d / h;
    e = q / max(max(abs(q.x), abs(q.y)), 1e-4) * h;
    float s;
    if (abs(q.y) >= abs(q.x)) s = q.y > 0.0 ? e.x + h.x : 3.0 * h.x + 2.0 * h.y - e.x;
    else s = q.x > 0.0 ? 2.0 * h.x + h.y - e.y : 4.0 * h.x + 3.0 * h.y + e.y;
    return s / (4.0 * (h.x + h.y));
}

// Cobertura suavizada de uma faixa entre as distancias a e b
float faixa(float d, float a, float b) { return clamp(d - a + 0.5, 0.0, 1.0) * clamp(b - d + 0.5, 0.0, 1.0); }

vec4 comMoldura(vec4 fundo, vec2 px, vec2 tela, vec4 c[6], float p[6], int n) {
    if (g_moldura == 0) return fundo;
    float ref = min(tela.x, tela.y);
    vec2 h = meiaMoldura(tela);
    float menor = min(h.x, h.y);
    float r = g_canto * 0.01 * menor;
    float esp = min(g_espessura * 0.001 * ref, menor);
    float forca = g_brilhoMoldura * 0.01;
    vec2 d = px - vec2(g_molduraX, g_molduraY) * 0.01 * tela;
    float dist = caixaRedonda(d, h, r);
    vec2 e;
    float s = perimetro(d, h, e);

    vec4 cor = vec4(1.0);
    if (g_corMoldura <= 1) cor = amostrarRampa(c, p, n, 1.0 - abs(mod(2.0 * (s - g_voltaMoldura), 2.0) - 1.0));
    if (g_corMoldura == 1) cor.rgb = mix(cor.rgb, vec3(1.0), 0.5);
    if (g_corMoldura == 3) cor = g_cor1;

    float linha = esp > 0.01 ? faixa(dist, -esp, 0.0) : 0.0;
    if (g_moldura == 2) linha = max(faixa(dist, -esp * 0.45, 0.0), faixa(dist, -esp * 2.2, -esp * 1.75)) * step(0.01, esp);
    if (g_moldura == 3) {
        float ateCanto = (h.x - abs(e.x)) + (h.y - abs(e.y));
        linha *= clamp(r + 0.28 * menor - ateCanto + 0.5, 0.0, 1.0);
    }
    float dentro = clamp(0.5 - dist, 0.0, 1.0);
    vec4 res = fundo;

    if (g_moldura == 4) {
        // Neon: halo dos dois lados da linha, somado como luz
        float longe = abs(dist + 0.5 * esp) - 0.5 * esp;
        float halo = exp(-max(longe, 0.0) / (0.012 * ref + esp)) * 0.75 + exp(-max(longe, 0.0) / (0.05 * ref + 2.0 * esp)) * 0.35;
        vec3 luz = cor.rgb * halo * forca;
        res.rgb = 1.0 - (1.0 - res.rgb * (1.0 - 0.35 * forca)) * (1.0 - clamp(luz, 0.0, 1.0));
        cor.rgb = mix(cor.rgb, vec3(1.0), 0.45 * smoothstep(0.0, 0.5 * esp + 0.5, -longe));
    } else if (g_moldura == 5) {
        // Painel: o lado de fora escurece e recebe a sombra do painel
        float sombra = exp(-max(dist, 0.0) / (0.05 * ref));
        res.rgb *= mix((1.0 - 0.7 * forca) * (1.0 - 0.6 * forca * sombra), 1.0, dentro);
    } else if (g_moldura == 6) {
        res.a *= dentro;
    } else {
        // Linha, Dupla e Cantos: sombra suave para a g_borda descolar do fundo
        float fora = g_moldura == 2 ? max(dist, -dist - 2.2 * esp) : abs(dist + 0.5 * esp) - 0.5 * esp;
        float peso = g_moldura == 3 ? smoothstep(0.0, 0.3 * menor, r + 0.4 * menor - (h.x - abs(e.x)) - (h.y - abs(e.y))) : 1.0;
        res.rgb *= 1.0 - 0.55 * forca * peso * exp(-max(fora, 0.0) / (0.018 * ref + 0.5 * esp)) * step(0.01, esp);
    }

    float k = linha * cor.a;
    float alfa = mix(res.a, 1.0, k);
    res.rgb = mix(res.rgb * res.a, cor.rgb, k) / max(alfa, 1e-5);
    res.a = alfa;
    return res;
}

// ---------- Textura: veneziana e vidro canelado ----------
// Muda o ponto lido do gradiente (px) e devolve sombra (luz.x, multiplica) e reflexo (luz.y, soma).

void aplicarTextura(inout vec2 px, vec2 tela, out vec2 luz) {
    luz = vec2(1.0, 0.0);
    if (g_textura == 0) return;
    float onde = 1.0;
    if (g_areaTextura > 0) {
        onde = clamp(0.5 - distMoldura(px, tela), 0.0, 1.0);
        if (g_areaTextura == 2) onde = 1.0 - onde;
        if (onde <= 0.0) return;
    }
    float ref = min(tela.x, tela.y), t = g_faseTextura * VOLTA;
    float a = g_anguloTextura * VOLTA / 360.0;
    vec2 dir = g_textura == 1 ? vec2(-sin(a), -cos(a)) : vec2(cos(a), -sin(a));
    float w = max(g_larguraFaixa * 0.003 * ref, 4.0);
    // Deslizar anda 4 faixas por ciclo: numero inteiro, entao o loop fecha
    float x = dot(px - 0.5 * tela, dir) / w + (g_animarTextura == 1 ? -4.0 * g_faseTextura : 0.0);
    float faixaN = floor(x), f = x - faixaN;
    float forca = g_forcaTextura * 0.01;
    float pixel = 1.0 / w;
    vec2 desvio;

    if (g_textura == 1) {
        float aberta = g_aberturaVeneziana * 0.01;
        if (g_animarTextura == 2) aberta *= 0.5 - 0.5 * cos(t);
        if (g_animarTextura == 3) aberta *= 0.5 - 0.5 * cos(t - faixaN * 0.45);
        float lamina = 1.0 - 0.85 * aberta;
        float g = clamp(f / lamina, 0.0, 1.0);
        // Cada lamina puxa a cor do gradiente para o proprio centro e inclina um pouco a leitura
        desvio = dir * w * ((0.5 - f) * 0.7 + (g - 0.5) * 1.6) * forca;
        float corpo = 1.0 + forca * (0.10 - 0.62 * g * g);
        float quina = forca * 0.22 * smoothstep(0.16, 0.0, g) * smoothstep(0.0, 2.0 * pixel, f);
        float vao = 1.0 - forca * (0.95 - 0.35 * smoothstep(0.0, 1.0, (f - lamina) / max(1.0 - lamina, 1e-3)));
        float noVao = smoothstep(lamina - pixel, lamina + pixel, f) * step(0.004, aberta);
        noVao *= 1.0 - smoothstep(1.0 - pixel, 1.0, f) * 0.5;
        luz = vec2(mix(corpo, vao, noVao), quina * (1.0 - noVao));
    } else {
        float n = 2.0 * f - 1.0;
        float lente = forca;
        if (g_animarTextura == 2) lente *= 0.5 - 0.5 * cos(t);
        if (g_animarTextura == 3) lente *= 0.6 + 0.4 * sin(t - faixaN * 0.45);
        // A lente volta a zero no ultimo pixel da faixa para a emenda nao serrilhar
        float beira = smoothstep(0.0, 1.5 * pixel, f) * smoothstep(0.0, 1.5 * pixel, 1.0 - f);
        desvio = dir * (0.22 * ref + 1.5 * w) * n * (0.55 + 0.45 * n * n) * lente * beira;
        float sombra = pow(abs(n), 5.0);
        luz = vec2(1.0 - forca * (0.30 * sombra * step(0.0, n) + 0.10 * sombra), forca * 0.16 * exp(-pow((n + 0.62) / 0.2, 2.0)));
    }
    if (equalizador > 0.001) {
        float meia = 0.5 * (abs(tela.x * dir.x) + abs(tela.y * dir.y)) / w;
        acesa = onde * reacao_ao_som * equalizador * espectro(clamp(0.03 + 0.85 * abs(faixaN + 0.5) / max(meia, 1.0), 0.0, 1.0));
    }
    px += desvio * onde;
    luz = mix(vec2(1.0, 0.0), luz, onde);
}

vec4 comLuz(vec4 c, vec2 luz) {
    c.rgb = clamp(c.rgb * luz.x, 0.0, 1.0);
    // A faixa acende na propria cor
    c.rgb = 1.0 - (1.0 - c.rgb) * (1.0 - clamp(c.rgb * 2.2 * acesa + 0.10 * acesa * acesa, 0.0, 1.0));
    // O reflexo acompanha a claridade do fundo: nao lava os escuros
    float claro = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    c.rgb += (1.0 - c.rgb) * luz.y * (0.25 + 0.75 * sqrt(claro));
    return c;
}

// ---------- Ajustes de imagem (so no fundo: a g_moldura mantem a cor dela) ----------

vec4 ajustar(vec4 c, vec2 px, vec2 tela) {
    if (g_saturacao != 0.0 || g_contraste != 0.0 || g_brilho != 0.0) {
        float cinza = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
        c.rgb = clamp(mix(vec3(cinza), c.rgb, 1.0 + g_saturacao * 0.01), 0.0, 1.0);
        // Curva em S: preto e branco ficam no lugar, sem estourar
        vec3 s = c.rgb * c.rgb * (3.0 - 2.0 * c.rgb);
        c.rgb = g_contraste >= 0.0 ? mix(c.rgb, s, g_contraste * 0.01) : mix(c.rgb, vec3(0.5), -g_contraste * 0.005);
        // Brilho: -100 chega ao preto; para cima clareia sem cortar os claros
        float b = g_brilho * 0.01;
        c.rgb = b <= 0.0 ? c.rgb * (1.0 + b) : 1.0 - pow(1.0 - clamp(c.rgb, 0.0, 1.0), vec3(1.0 + 1.5 * b));
    }
    // Distancia ao centro acompanhando o formato da tela: 1.0 no g_canto
    vec2 q = (px / tela - 0.5) * 2.0;
    float d = length(q) * 0.70711;
    if (g_vinheta > 0.0) c.rgb *= 1.0 - g_vinheta * 0.01 * smoothstep(0.30, 1.0, d);
    if (g_escurecerCentro > 0.0) {
        vec2 m = (px / tela - vec2(g_molduraX, g_molduraY) * 0.01) * 2.0;
        c.rgb *= 1.0 - g_escurecerCentro * 0.009 * (1.0 - smoothstep(0.10, 0.85, length(m) * 0.70711));
    }
    return c;
}

// ---------- Preparacao: controles do Synesthesia + som ----------

// Gira o matiz, a saturacao e o brilho de uma cor em OKLab, para nenhuma cor sujar
vec4 ajustarCor(vec3 c) {
    c = paraOklab(c);
    float a = tom * VOLTA, k = saturacao < 0.0 ? 1.0 + saturacao : 1.0 + 0.7 * saturacao;
    c.yz = mat2(cos(a), sin(a), -sin(a), cos(a)) * c.yz * k;
    c.x = brilho < 0.0 ? c.x * (1.0 + 0.85 * brilho) : mix(c.x, 1.0, 0.75 * brilho);
    if (brilho > 0.0) c.yz *= 1.0 - 0.45 * brilho;
    return vec4(clamp(deOklab(c), 0.0, 1.0), 1.0);
}

void prepara() {
    float som = reacao_ao_som;
    sGrave = som * clamp(syn_BassLevel, 0.0, 1.0);
    sAgudo = som * clamp(syn_HighLevel, 0.0, 1.0);
    sBatida = som * 0.8 * batida * clamp(syn_OnBeat, 0.0, 1.0);
    float pulso = grave * sGrave;
    int fo = int(forma + 0.5); g_tipo = fo == 0 ? 4 : fo == 1 ? 3 : fo < 5 ? fo - 2 : fo; g_paleta = 0; g_animacao = int(movimento + 0.5) + 1; g_borda = 0; g_mistura = 1; g_quantidade = 5;
    g_cor1 = ajustarCor(tinta_1); g_cor2 = ajustarCor(tinta_2); g_cor3 = ajustarCor(tinta_3); g_cor4 = ajustarCor(tinta_4); g_cor5 = ajustarCor(tinta_5);
    g_moldura = quadro.z > 0.002 && quadro.w > 0.002 ? int(moldura + 0.5) : 0; g_corMoldura = 1; g_espessura = espessura * 35.0 * borda; g_canto = 8.0 * borda; g_margem = 0.0;
    g_brilhoMoldura = min(55.0 * (1.0 + 0.8 * pulso), 100.0) * borda;
    g_molduraX = quadro.x * 100.0; g_molduraY = quadro.y * 100.0; g_largMoldura = quadro.z * 100.0; g_altMoldura = quadro.w * 100.0;
    // Com moldura, o desenho nasce atras dela
    float atras = g_moldura > 0 ? smoothstep(0.0, 0.3, quadro.z) : 0.0; g_centroX = mix(50.0, g_molduraX, atras); g_centroY = mix(50.0, g_molduraY, atras);
    g_angulo = angulo * 360.0; g_deslocar = 0.0; g_tamanho = tamanho * 100.0 * (1.0 + 0.16 * pulso); g_suavidade = 0.0;
    g_forcaRuido = torcao * 100.0 + 35.0 * pulso; g_escalaRuido = 60.0; g_variacao = desenho;
    g_voltaMoldura = fract(0.08 * TIME);
    g_textura = int(faixas + 0.5); g_areaTextura = g_moldura > 0 ? 2 : 0; g_larguraFaixa = largura * 100.0;
    g_anguloTextura = inclinacao * 360.0; g_forcaTextura = profundidade * 100.0;
    g_aberturaVeneziana = min(28.0 + 60.0 * sBatida, 100.0); g_animarTextura = 1; g_faseTextura = fract(correr);
    g_brilho = 0.0; g_contraste = 0.0; g_saturacao = 0.0; g_vinheta = vinheta * 100.0; g_escurecerCentro = 0.0;
    fAnim = fract(velocidade + 0.05 * grave * som * syn_BassTime);
}

// Gradiente + textura, sem moldura
vec4 fundo() {
    vec2 tela = RENDERSIZE, px = _uv * tela, pxTela = px, luz;
    aplicarTextura(px, tela, luz);
    vec4 c[6]; float p[6]; int n;
    carregarPaleta(c, p, n);
    if (g_tipo != 4) {
        // Torcao: entorta o espaco antes de desenhar, como o Mesh ja faz por dentro
        float ref = min(tela.x, tela.y), t = fAnim * VOLTA;
        vec2 q = (px - 0.5 * tela) / ref;
        px += ruido2(q * 1.25 + g_variacao * vec2(7.31, 3.17) + 0.4 * vec2(cos(t), sin(t))) * g_forcaRuido * 0.0034 * ref;
    }
    vec4 res;
    if (g_tipo == 3) res = corQuad(px, tela, c, p, n, fAnim);
    else if (g_tipo == 4) res = corMesh(px, tela, c, p, n, fAnim);
    else if (g_tipo == 5) res = corEspiral(px, tela, c, p, n, fAnim);
    else if (g_tipo == 6) res = corGirassol(px, tela, c, p, n, fAnim);
    else res = corClassica(px, tela, c, p, n, fAnim);
    return ajustar(comLuz(res, luz), pxTela, tela);
}

// Dobras de tecido: altura de um campo suave, lida de lado por uma luz rasante
float alturaSeda(vec2 p, vec2 w, vec2 g) {
    float a = ruidoSuave(vec2(0.80 * p.x - 0.60 * p.y, 1.9 * (0.60 * p.x + 0.80 * p.y)) * 1.15 + 1.5 * w + g);
    return sin(a * 8.0 + 2.0 * w.x);
}
vec4 seda1() {
    vec2 p = (_uv - 0.5) * vec2(RENDERSIZE.x / RENDERSIZE.y, 1.0);
    p = p * mix(0.8, 1.15, fract(g_variacao * 0.37)) + floor(g_variacao + 0.5) * vec2(3.1, 1.7) + float(g_tipo) * vec2(5.3, 2.9);
    float t = fAnim * VOLTA; vec2 g = 0.35 * vec2(cos(t), sin(t)), w = ruido2(p * 0.9 + 4.0 - 0.6 * g), e = vec2(0.012, 0.0);
    float a = alturaSeda(p, w, g);
    vec2 d = (vec2(alturaSeda(p + e.xy, w, g), alturaSeda(p + e.yx, w, g)) - a) / e.x;
    float l = dot(d, normalize(vec2(-0.55, 0.83))) / sqrt(1.0 + 0.16 * dot(d, d));
    return vec4(0.5 + 0.17 * l, 0.5 + 0.5 * a, 0.0, 1.0);
}

vec3 borrao(sampler2D img, vec2 dir) {
    vec3 c = vec3(0.0); float t = 0.0;
    for (int i = -10; i <= 10; i++) {
        float w = exp(-float(i * i) / 40.0);
        c += texture(img, _uv + dir * float(i) * 1.6 / RENDERSIZE).rgb * w; t += w;
    }
    return c / t;
}

// Video, imagem ou camera escolhidos no Synesthesia, preenchendo a moldura sem esticar
vec3 midia(vec2 d, vec2 h) {
    vec2 ts = vec2(textureSize(syn_Media, 0)), uv = d / (2.0 * h);
    float ma = ts.x / max(ts.y, 1.0), fa = h.x / h.y;
    if (ma > fa) uv.x *= fa / ma; else uv.y *= ma / fa;
    uv += 0.5;
    return texture(syn_Media, uv).rgb;
}

vec4 renderMain() {
    prepara();
    if (PASSINDEX == 0) return fundo();
    if (PASSINDEX == 1) return seda1();
    if (PASSINDEX == 2) return vec4(borrao(fundoBuf, vec2(1.0, 0.0)), 1.0);
    if (PASSINDEX == 3) return vec4(borrao(haloBuf, vec2(0.0, 1.0)), 1.0);

    vec2 tela = RENDERSIZE, px = _uv * tela, pa = (_uv - 0.5) * vec2(tela.x / tela.y, 1.0);
    vec4 res = texture(fundoBuf, _uv);
    vec3 c = res.rgb, h = texture(haloBuf2, _uv).rgb;

    // Seda: sombra multiplica, brilho usa a propria cor, entao preto continua preto
    float sd = texture(sedaBuf, _uv).r * 2.0 - 1.0, fs = seda * (1.0 + 0.5 * sGrave);
    c = clamp(c * (1.0 + 0.80 * fs * min(sd, 0.0)), 0.0, 1.0);
    c = 1.0 - (1.0 - c) * (1.0 - c * clamp(fs * (0.55 * max(sd, 0.0) + 1.1 * pow(clamp(sd * 1.15, 0.0, 1.0), 3.0)), 0.0, 1.0));

    // Duas luzes largas passeiam pelo fundo
    float t = fAnim * VOLTA;
    vec2 l1 = pa - vec2(0.55 * cos(t + 0.6), 0.28 * sin(t + 0.6)), l2 = pa - vec2(-0.62 * cos(t - 0.4), 0.30 * sin(2.0 * t + 1.0));
    float b = exp(-dot(l1, l1) * 4.0) + 0.7 * exp(-dot(l2, l2) * 5.5);
    c *= 1.0 - 0.28 * luz_suave;
    c = 1.0 - (1.0 - c) * (1.0 - c * clamp(0.75 * luz_suave * b, 0.0, 1.0));
    // Halo e batida acendem a cor que ja esta ali
    c = clamp(c, 0.0, 1.0);
    c = 1.0 - (1.0 - c) * (1.0 - clamp(h * h * ((0.75 * luz_suave) * (0.55 + 0.6 * sGrave) + 0.75 * sBatida), 0.0, 1.0));
    vec2 pf = mat2(0.88, 0.48, -0.48, 0.88) * pa;
    c *= 1.0 + filme * 0.4 * (0.5 * ruidoSuave(pa * 210.0) + 0.7 * ruidoSuave(pf * vec2(38.0, 290.0)) + 0.3 * ruidoSuave(pa * 2.3));
    res.rgb = clamp(c, 0.0, 1.0);

    float limpo = 0.0; // dentro do video nao entra grao
    if (g_moldura > 0) {
        vec4 cs[6]; float ps[6]; int n;
        carregarPaleta(cs, ps, n);
        vec2 hm = meiaMoldura(tela), d = px - vec2(g_molduraX, g_molduraY) * 0.01 * tela, e;
        float dist = distMoldura(px, tela);
        float mid = _isMediaActive() ? video_na_moldura : 0.0;
        if (mid > 0.001) res.rgb = mix(res.rgb, midia(d, hm), mid * clamp(0.5 - dist, 0.0, 1.0));
        limpo = mid * clamp(0.5 - dist, 0.0, 1.0);
        vec3 antes = res.rgb;
        res = comMoldura(res, px, tela, cs, ps, n);
        // O brilho e a sombra da moldura nao mexem no video
        float linha = min(g_espessura * 0.001 * min(tela.x, tela.y), min(hm.x, hm.y)) * (g_moldura == 2 ? 2.2 : 1.0);
        if (mid > 0.001 && g_moldura != 3) res.rgb = mix(res.rgb, antes, mid * clamp(-dist - linha, 0.0, 1.0));
        // O espectro corre pela moldura: grave embaixo no centro, agudo em cima
        if (equalizador * borda > 0.001) {
            float s = perimetro(d, hm, e), alt = 0.5 + 0.5 * d.y / max(hm.y + 0.06 * tela.y, 1.0);
            float lado = abs(d.x) / max(hm.x, 1.0), f = clamp(0.06 + 0.22 * lado + 0.60 * alt, 0.0, 1.0);
            float q = borda * reacao_ao_som * equalizador * espectro(f), ref = min(tela.x, tela.y);
            vec3 cm = g_corMoldura == 2 ? vec3(1.0) : amostrarRampa(cs, ps, n, 1.0 - abs(mod(2.0 * (s - g_voltaMoldura), 2.0) - 1.0)).rgb;
            if (g_corMoldura == 1) cm = mix(cm, vec3(1.0), 0.5);
            if (g_corMoldura == 3) cm = g_cor1.rgb;
            // So para fora: o video de dentro fica limpo
            float g = step(0.0, dist) * exp(-dist / (ref * (0.008 + 0.07 * q)));
            if (g_moldura != 6) res.rgb = 1.0 - (1.0 - res.rgb) * (1.0 - clamp(cm * g * q * 1.2, 0.0, 1.0));
        }
    }
    // Grao de pelicula: forte nos meios-tons, some no preto e no branco
    float lum = clamp(dot(res.rgb, vec3(0.3, 0.5, 0.2)), 0.0, 1.0);
    vec2 q = floor(_xy) + mod(floor(TIME * 24.0), 512.0) * 13.37;
    res.rgb += (gc_hash(q) + gc_hash(q + 19.37) - 1.0) * filme * (1.0 - limpo) * 0.24 * (0.16 + 0.80 * sqrt(lum) * (1.0 - lum));
    res.rgb += (gc_ign(_xy) + gc_ign(_xy + 47.0) - 1.0) / 255.0;
    return vec4(clamp(res.rgb, 0.0, 1.0) * res.a, 1.0);
}
