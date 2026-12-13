// Cores, visuais prontos e lugares da moldura.
// As 5 amostras de cor sao sempre a verdade: escolher uma paleta pinta as amostras,
// e a imagem desliza devagar ate elas.

var PALETAS = [
  /* Palco */ [[0.0431,0.0235,0.1882],[0.1647,0.0902,0.7216],[0.5412,0.1686,1.0],[1.0,0.2392,0.5451],[1.0,0.6039,0.2392]],
  /* Pr do Sol */ [[0.102,0.0431,0.2314],[0.381,0.1053,0.4144],[0.7056,0.2401,0.4404],[0.969,0.4505,0.3641],[1,0.7569,0.3686]],
  /* Aurora */ [[0.0275,0.0667,0.1216],[0.059,0.3663,0.3693],[0.1384,0.7074,0.5495],[0.4347,0.963,0.6461],[0.7843,1.0,0.6902]],
  /* Oceano */ [[0.0078,0.0431,0.1765],[0.0291,0.1866,0.4638],[0.0,0.4442,0.7046],[0.2226,0.7256,0.8581],[0.549,0.949,0.902]],
  /* Violeta Neon */ [[0.0706,0.0,0.1804],[0.2798,0.0415,0.6598],[0.5559,0.1461,0.9199],[0.8195,0.3014,0.976],[1,0.5412,0.8863]],
  /* Fogo */ [[0.0784,0.0,0.0],[0.4281,0.0396,0.0],[0.7751,0.2168,0.0],[1,0.4943,0.1105],[1,0.8471,0.302]],
  /* Tropical */ [[0.0,0.7882,0.6549],[0.5148,0.8663,0.4934],[0.8218,0.8647,0.3957],[1,0.7269,0.4174],[1,0.3686,0.4941]],
  /* Arco-ris */ [[1.0,0.1765,0.3333],[1.0,0.6902,0.0],[0.1882,0.8196,0.3451],[0.0392,0.5176,1.0],[0.749,0.3529,0.949]],
  /* Ciano e Coral */ [[0.0157,0.1098,0.1961],[0.0157,0.4078,0.549],[0.0706,0.7608,0.7608],[1.0,0.6941,0.6],[1.0,0.302,0.302]],
  /* Ouro */ [[0.1098,0.0627,0.0],[0.4296,0.2743,0.0354],[0.7447,0.5338,0.1461],[0.9636,0.7835,0.3982],[1,0.9529,0.7686]],
  /* Gelo */ [[0.0392,0.1176,0.2471],[0.1462,0.3955,0.666],[0.4032,0.6956,0.9135],[0.7208,0.9217,1],[1,1.0,1.0]],
  /* Preto e Branco */ [[0.0,0.0,0.0],[0.1315,0.1315,0.1315],[0.3886,0.3886,0.3886],[0.6813,0.6813,0.6813],[1,1.0,1.0]],
  /* Meia-Noite  escura */ [[0.0196,0.0235,0.0588],[0.0431,0.0784,0.2157],[0.1216,0.2,0.502],[0.1804,0.0863,0.3765],[0.0157,0.0157,0.0392]],
  /* Vinho  escura */ [[0.0392,0.0078,0.0196],[0.2275,0.0275,0.0941],[0.4784,0.0588,0.1961],[0.102,0.0118,0.0627],[0.6275,0.1098,0.2745]],
  /* Brasa  escura */ [[0.0314,0.0078,0.0039],[0.2275,0.051,0.0118],[0.5608,0.1647,0.0314],[0.0784,0.0157,0.0078],[0.8196,0.3216,0.0588]],
  /* Floresta  escura */ [[0.0078,0.0314,0.0235],[0.0235,0.1882,0.1216],[0.0549,0.3529,0.251],[0.0118,0.0824,0.0627],[0.1216,0.4902,0.3412]],
  /* Abissal  escura */ [[0.0039,0.0235,0.051],[0.0174,0.1544,0.2397],[0.0352,0.2883,0.389],[0.0392,0.2853,0.3686],[0.0078,0.0431,0.0941]],
  /* Grafite  escura */ [[0.0314,0.0353,0.0431],[0.1059,0.1176,0.1412],[0.2039,0.2275,0.2706],[0.0471,0.051,0.0627],[0.2902,0.3176,0.3765]],
  /* Dourado  escura */ [[0.0706,0.0392,0.0118],[0.2902,0.1725,0.0392],[0.7098,0.502,0.1686],[0.1216,0.0706,0.0235],[0.8902,0.7176,0.3529]],
  /* Nuvem  clara */ [[1.0,1.0,1.0],[0.8667,0.9176,1.0],[0.749,0.8392,1.0],[0.9373,0.8941,1.0],[0.8863,0.9569,1.0]],
  /* Lavanda  clara */ [[0.9608,0.9412,1.0],[0.8275,0.7451,1.0],[0.7412,0.8039,1.0],[1.0,0.851,0.9529],[0.9373,0.902,1.0]],
  /* Menta  clara */ [[0.9412,1.0,0.9725],[0.7216,0.9608,0.851],[0.5961,0.902,0.8157],[0.8667,1.0,0.9294],[0.7765,0.9412,1.0]],
  /* Pssego  clara */ [[1.0,0.9451,0.902],[1.0,0.8118,0.702],[1.0,0.702,0.6275],[1.0,0.8863,0.7686],[1.0,0.9725,0.9412]],
  /* Sorvete  clara */ [[1.0,0.8275,0.8824],[1.0,0.9412,0.7216],[0.7765,0.9608,0.8627],[0.8039,0.8863,1.0],[0.9216,0.8275,1.0]],
  /* Amanhecer  clara */ [[1,0.8902,0.7098],[1,0.7934,0.6954],[0.9303,0.776,0.8502],[0.8341,0.8095,1],[0.749,0.8824,1.0]]
];

// centro x, centro y, largura, altura (fracao da tela)
var LUGARES = [
  [0.5,0.5,0.72,0.74],
  [0.7,0.5,0.52,0.54],
  [0.3,0.5,0.52,0.54],
  [0.5,0.5,0.302,0.92],
  [0.8,0.5,0.302,0.92],
  [0.2,0.5,0.302,0.92],
  [0.79,0.23,0.34,0.35],
  [0.5,0.5,0.955,0.92],
  [0.5,0.5,0.86,0.86],
  [0.5,0.5,1,1],
  [0.5,0.5,0,0]
];

var VISUAIS = [
  {"paleta":0,"tom":0,"brilho":0,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":4,"seda":0.35,"luz_suave":0.4,"filme":0.25,"vinheta":0.2,"moldura":0,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":0,"largura":0.35,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":0.6},
  {"paleta":0,"tom":0,"brilho":-0.12,"saturacao":0.2,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":4,"seda":0.35,"luz_suave":0.4,"filme":0.25,"vinheta":0.2,"moldura":0,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":2,"largura":0.25,"inclinacao":0,"profundidade":0.7,"correr":0,"equalizador":1},
  {"paleta":3,"tom":0,"brilho":0,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":6,"seda":0.35,"luz_suave":0.4,"filme":0.25,"vinheta":0.3,"moldura":0,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":1,"largura":0.22,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":1},
  {"paleta":0,"tom":0,"brilho":-0.2,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":9,"seda":0.35,"luz_suave":0.4,"filme":0.25,"vinheta":0.3,"moldura":4,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":0,"largura":0.35,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":1},
  {"paleta":4,"tom":0,"brilho":-0.4,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":3,"seda":0.35,"luz_suave":0.4,"filme":0.25,"vinheta":0.3,"moldura":4,"lugar":1,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":2,"largura":0.45,"inclinacao":0,"profundidade":0.65,"correr":0,"equalizador":0.6},
  {"paleta":20,"tom":0,"brilho":0,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":11,"seda":0.25,"luz_suave":0.4,"filme":0.25,"vinheta":0,"moldura":1,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":2,"largura":0.5,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":0.6},
  {"paleta":18,"tom":0,"brilho":0,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":7,"seda":0.35,"luz_suave":0.4,"filme":0.25,"vinheta":0.35,"moldura":1,"lugar":4,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":1,"largura":0.4,"inclinacao":0.1,"profundidade":0.65,"correr":0,"equalizador":0.6},
  {"paleta":9,"tom":0,"brilho":0,"saturacao":0,"forma":5,"movimento":0,"velocidade":0.05,"tamanho":1.3,"angulo":0.25,"torcao":0.1,"desenho":4,"seda":0.2,"luz_suave":0.4,"filme":0.25,"vinheta":0.35,"moldura":0,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":0,"largura":0.35,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":0.6},
  {"paleta":4,"tom":0,"brilho":0,"saturacao":0,"forma":6,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0,"desenho":4,"seda":0.1,"luz_suave":0.4,"filme":0.25,"vinheta":0.2,"moldura":0,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":0,"largura":0.35,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":0.6},
  {"paleta":19,"tom":0,"brilho":0,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":3,"seda":0.6,"luz_suave":0.4,"filme":0.25,"vinheta":0,"moldura":0,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":0,"largura":0.35,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":0.6},
  {"paleta":13,"tom":0,"brilho":0,"saturacao":0,"forma":0,"movimento":0,"velocidade":0.05,"tamanho":1,"angulo":0.25,"torcao":0.5,"desenho":7,"seda":0.7,"luz_suave":0.4,"filme":0.25,"vinheta":0.3,"moldura":0,"lugar":0,"mover":[0,0],"tamanho_da_moldura":1,"espessura":0.25,"faixas":0,"largura":0.35,"inclinacao":0,"profundidade":0.6,"correr":0,"equalizador":0.6}
];

// Cenas: o que acontece quando o Resolume (ou voce) dispara. Numero = lugar da moldura
var CENAS = [9, 8, 0, 1, 2, 3, 6, 10];
var ESCONDIDA = 10;

var CORES = ["cor_1", "cor_2", "cor_3", "cor_4", "cor_5"];
var antes = null, tinta = null, quadroAgora = null;
var anda = null, cenaAntes = 0;
var paletaAntes = -1, visualAntes = 0, proximaAntes = 0, anteriorAntes = 0, espera = 0;

function lerCores() {
  var v = [cor_1, cor_2, cor_3, cor_4, cor_5], r = [];
  for (var i = 0; i < 5; i++) r.push(v[i].x, v[i].y, v[i].z);
  return r;
}

function mudou(a, b) {
  for (var i = 0; i < a.length; i++) if (Math.abs(a[i] - b[i]) > 0.0005) return true;
  return false;
}

function pintar(i) {
  var p = PALETAS[i];
  if (!p) return;
  for (var k = 0; k < 5; k++) setControl(CORES[k], p[k]);
  espera = 4;
}

function girar(passo) {
  var n = PALETAS.length;
  setControl("paleta", (Math.round(paleta) + passo + n) % n);
}

function lugarCerto() {
  var n = Math.round(lugar), l = LUGARES[n] || LUGARES[0];
  if (n === ESCONDIDA && quadroAgora) return [quadroAgora[0], quadroAgora[1], 0, 0];
  return [l[0] + mover.x, l[1] + mover.y, Math.min(l[2] * tamanho_da_moldura, 1), Math.min(l[3] * tamanho_da_moldura, 1)];
}

function deslizar(de, para, k) {
  for (var i = 0; i < de.length; i++) de[i] += (para[i] - de[i]) * k;
}

function suave(a, b, x) {
  x = Math.min(Math.max((x - a) / (b - a), 0), 1);
  return x * x * (3 - 2 * x);
}

// A moldura sai de onde esta e chega ao lugar novo em tempo_da_cena segundos
function comecarCena(n) {
  var destino = CENAS[n - 1];
  if (destino === undefined) return;
  if (Math.round(moldura) === 0) {
    quadroAgora[2] = quadroAgora[3] = 0;
    setControl("moldura", 4);
  }
  if (quadroAgora[2] < 0.02 && destino !== ESCONDIDA) {
    quadroAgora[0] = LUGARES[destino][0];
    quadroAgora[1] = LUGARES[destino][1];
  }
  setControl("lugar", destino);
  setControl("tamanho_da_moldura", 1);
  setControl("mover", [0, 0]);
  setControl("video_na_moldura", 1);
  anda = { de: quadroAgora.slice(), t: 0, espera: 2 };
}

function moverQuadro(t) {
  var para = lugarCerto();
  if (!anda) return deslizar(quadroAgora, para, 1 - Math.exp(-t * 5));
  if (anda.espera > 0) { anda.espera--; return; }
  anda.t += t / Math.max(tempo_da_cena, 0.05);
  var x = Math.min(anda.t, 1), k = x * x * x * (x * (6 * x - 15) + 10);
  for (var i = 0; i < 4; i++) quadroAgora[i] = anda.de[i] + (para[i] - anda.de[i]) * k;
  if (x >= 1) anda = null;
}

function enviar() {
  // Com o video na tela toda a borda some; com a moldura fechada tambem
  var m = Math.min(quadroAgora[2], quadroAgora[3]);
  setUniform("borda", suave(0, 0.15, m) * (1 - suave(0.93, 0.999, m)));
  for (var i = 0; i < 5; i++) setUniform("tinta_" + (i + 1), tinta[i * 3], tinta[i * 3 + 1], tinta[i * 3 + 2]);
  setUniform("quadro", quadroAgora[0], quadroAgora[1], quadroAgora[2], quadroAgora[3]);
}

function setup() {
  tinta = lerCores();
  quadroAgora = lugarCerto();
  enviar();
}

function update(dt) {
  var cores = lerCores(), p = Math.round(paleta), v = Math.round(visual_pronto);
  if (!tinta) { tinta = cores.slice(); quadroAgora = lugarCerto(); }

  if (v > 0 && v !== visualAntes) {
    var e = VISUAIS[v - 1];
    for (var nome in e) setControl(nome, e[nome]);
    pintar(e.paleta);
  }
  if (v > 0) setControl("visual_pronto", 0);
  visualAntes = v;

  var c = Math.round(cena);
  if (c > 0 && c !== cenaAntes) comecarCena(c);
  if (c > 0) setControl("cena", 0);
  cenaAntes = c;

  if (proxima > 0.5 && proximaAntes <= 0.5) girar(1);
  if (anterior > 0.5 && anteriorAntes <= 0.5) girar(-1);
  proximaAntes = proxima;
  anteriorAntes = anterior;

  // Se a paleta e as amostras mudaram juntas, foi um preset salvo: vale o que ele guardou
  if (paletaAntes >= 0 && p !== paletaAntes && !(espera <= 0 && antes && mudou(cores, antes))) pintar(p);
  paletaAntes = p;
  antes = cores;
  if (espera > 0) espera--;

  var t = Math.min(dt || 0.016, 0.1);
  deslizar(tinta, cores, 1 - Math.exp(-t * 3.5));
  moverQuadro(t);
  enviar();
}
