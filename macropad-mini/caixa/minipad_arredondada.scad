// =====================================================================
//  MiniPad: caixa ARREDONDADA com painel inclinado (tela + encoder)
//
//  Mesma montagem da caixa inclinada (minipad_inclinada.scad), com:
//   - cantos bem arredondados vistos de cima (raio de 8 mm)
//   - bordas de cima da tampa e do painel arredondadas (raio de 1 mm)
//   - borda de baixo da caixa arredondada (raio de 2.5 mm)
//  Para os parafusos caberem dentro dos cantos redondos, a caixa ficou
//  ~2 mm maior de cada lado.
//
//  As teclas continuam retas. A tela e o encoder ficam num painel que sobe
//  em rampa para tras, virado para quem usa: a tela nao fica mais escondida
//  atras dos keycaps.
//
//  Sao 3 pecas de cima/baixo + o knob:
//    "bottom" -> caixa (imprimir com o fundo na mesa; as paredes ja tem a rampa)
//    "plate"  -> tampa das teclas (ja sai virada: topo na mesa)
//    "panel"  -> painel da tela e do encoder (ja sai virado: frente na mesa)
//    "knob"   -> botao do encoder
//    "all"    -> visualizacao montada (com os modulos em transparencia)
//
//  Fixacao: 8 parafusos M2 x 8 mm (4 na tampa das teclas, 4 no painel).
//  Como na versao compacta: fios SOLDADOS direto (dupont nao cabe).
// =====================================================================

part = "all";         // [all, bottom, plate, panel, knob, teste_tela]
screen = "lcd190";    // [lcd190, lcd096]  tela de 1.9" 320x170 (ST7789) ou 0.96" 160x80
tilt = 25;            // inclinacao do painel, em graus (20 a 35)

/* [Telas - a tela fica DEITADA, com os pinos para a ESQUERDA] */
// [largura da placa (lado dos pinos ate o outro lado), altura da placa,
//  largura da area ativa, altura da area ativa,
//  deslocamento da area ativa (x: + = longe dos pinos; y: + = para cima),
//  altura do vidro acima da placa]
// 0.96": medido no modulo montado
scr096 = [30.0, 24.0, 21.70, 10.80, -1.2, 0, 1.6];
// 1.9" 170x320, 8 pinos (desenho do fabricante): placa 62 x 29 x 1.2 mm,
// vidro 49.72 x 25.80 x 1.43 mm centralizado na placa, area ativa 42.72 x 22.70 mm.
// A area ativa fica ~1.7 mm deslocada para o lado dos pinos (do outro lado
// fica o cabo flat, com uma borda maior).
scr190 = [62.0, 29.0, 42.72, 22.70, -1.7, 0, 1.43];
scr = screen == "lcd190" ? scr190 : scr096;
// folga da janela em volta da area ativa: [ao longo da tela, na altura]
// (1.9": 0.9 mm no comprimento cobre a incerteza da posicao da area ativa)
win_margin = screen == "lcd190" ? [0.9, 0.6] : [0.5, 0.5];
pcb_t = screen == "lcd190" ? 1.2 : 1.6;       // espessura da placa da tela
scr_under = screen == "lcd190" ? 2.0 : 1.0;   // componentes embaixo da placa da tela

/* [Encoder na plaquinha KY-040 (medida: 32 x 19 mm, eixo a 9 mm da ponta)] */
ky_pcb = [32.0, 19.0];
ky_enc_from_end = 11.0;   // 9 medido + 2 de sobra
ky_pins = 7.0;
enc_hole = 7.4;

/* [Teclas] */
pitch      = 19.05;
keys       = 5;
sw_cut     = 14.2;
sw_chamfer = 0.4;

/* [Caixa] */
edge     = 5.5;            // borda maior: os parafusos dos cantos ficam mais para dentro
strip    = screen == "lcd190" ? 42 : 38;   // profundidade (em planta) da parte inclinada
corner_r = 8;             // raio dos cantos (vista de cima)
fillet_top = 1.0;         // arredondado das bordas de cima (tampa e painel)
fillet_bottom = 2.5;      // arredondado da borda de baixo da caixa
wall     = 2.0;
floor_t  = 1.6;
inner_h  = 11;            // fundo -> baixo da tampa das teclas
plate_t  = 1.5;
lip_h    = 3.0;            // abas mais altas: encaixe por pressao
lip_t    = 1.2;
fit      = 0.3;
post_d   = 5;
post_hole  = 1.7;         // M2 auto-atarraxante
screw_hole = 2.4;

/* [RP2040-Zero] */
board_dims = [18, 23.5];
usb_w = 13; usb_h = 7.5;
board_ledge = 1.0;

/* [Encaixe por pressao] */
// Saliencias nas abas da tampa e do painel entram em canaletas nas paredes:
// as pecas ficam presas sozinhas e os parafusos so dao o aperto final.
snap_r     = 0.8;         // raio da saliencia
snap_out   = 0.6;         // quanto ela sai da aba (folga da parede = fit: aperta 0.3 mm)
snap_len   = 8;

/* [Nervuras da tampa das teclas] */
ribs      = true;         // barras entre as teclas, da tampa ate o fundo
rib_t     = 2.0;
rib_gap   = 0.2;          // folga ate o fundo
wire_pass = [7, 4];       // vao para os fios na ponta de cada nervura (largura, altura)

/* [Posicoes] */
scr_up = 6;               // tela 6 mm mais para cima que na 1a versao (ao longo do painel)

/* [Folgas do painel] */
// O painel e impresso com a frente na mesa: a 1a camada "espalha" (pe de
// elefante) e a borda da frente encostava na tampa das teclas, fazendo o
// painel envergar. Agora: 1 mm de folga na dobra + chanfro na borda +
// furos ovais para os parafusos.
hinge_gap  = 1.0;         // quanto o painel comeca depois da dobra (ao longo da rampa)
edge_chamfer = 0.5;       // chanfro nas bordas da face que vai na mesa
screw_slot = 1.2;         // furos do painel ovais (comprimento extra ao longo da rampa)

/* [Knob] */
// Furo do eixo do encoder (eixo de 6 mm com face plana a 4.5 mm).
// 1 mm maior que a medida do eixo: o furo impresso sai menor que o desenho.
knob_hole = 6.7;          // diametro (testado: 6.2 ficou apertado, 7.2 ficou folgado)
knob_flat = 5.1;          // da face plana ate o lado oposto do furo

$fn = 48;

// ------------------------- medidas derivadas -------------------------
W = keys * pitch + 2 * edge;
y_k = edge + pitch + 2;                 // linha onde comeca a rampa
D = y_k + strip;
H = floor_t + inner_h;                  // altura das paredes na parte reta
L = strip / cos(tilt);                  // comprimento do painel (na rampa)
L0 = 32 / cos(tilt);                    // painel da versao anterior (referencia das posicoes)
H_back = H + strip * tan(tilt);         // altura da parede de tras
// postes dos cantos: o mais perto do canto que cabe dentro da curva da parede
cxy = corner_r - (corner_r - wall - post_d / 2) / sqrt(2) + 0.1;
s_back_post = (D - cxy - y_k) / cos(tilt);     // postes de tras, dentro da curva dos cantos

function zwall(y) = y <= y_k ? H : H + (y - y_k) * tan(tilt);
// ponto do painel (x, s ao longo da rampa, t perpendicular) -> mundo
function P(x, s, t) = [x, y_k + s * cos(tilt) - t * sin(tilt), H + s * sin(tilt) + t * cos(tilt)];

module on_panel() translate([0, y_k, H]) rotate([tilt, 0, 0]) children();

// posicoes (no proprio painel: x e s)
win = [scr[2] + 2 * win_margin[0], scr[3] + 2 * win_margin[1]];
glass_t = scr[6];
enc_c = [W - wall - fit - (ky_enc_from_end + 0.5), L0 / 2];   // encoder no mesmo lugar
ky_x0 = enc_c[0] - (ky_pcb[0] - ky_enc_from_end);

/* [Trava do meio do painel] */
// Um gancho embaixo do painel prende numa lingueta sustentada por uma coluna
// que sai do fundo. Fica entre a tela e os pinos do encoder.
center_latch = true;
latch_w    = 6;           // largura do gancho
latch_len  = 7;           // comprimento do gancho (abaixo do painel)
latch_t    = 1.6;         // espessura do gancho (quanto mais fino, mais macio)
latch_barb = 1.0;         // quanto o dente do gancho avanca sob a lingueta
// 0.96": no vao entre a tela e os pinos do encoder.
// 1.9": a tela ocupa esse vao; a trava vai para cima da plaquinha do encoder.
// 1.9": a placa (62 mm) nao cabe ao lado da plaquinha do encoder, mas a tela
// inteira (vidro + placa + componentes) tem so ~4.6 mm de altura e a
// plaquinha fica 6.5 mm abaixo do painel: a ponta da placa passa POR CIMA
// da plaquinha e dos pinos dela. O que limita e o corpo do encoder e a trava.
br = fit + 1.2;                                            // cantoneira em volta da placa
scr_left_min  = cxy + post_d / 2 + 0.5 + br;               // depois dos parafusos da esquerda
scr_right_max = min(enc_c[0] - 6 - 0.5, (ky_x0 + enc_c[0]) / 2 - (latch_w + 2) / 2 - 1) - br;
scr_c = screen == "lcd190"
  ? [(scr_left_min + scr_right_max) / 2, (3.5 + post_d / 2 + s_back_post - post_d / 2) / 2]
  : [edge + 1.5 * pitch, L0 / 2 - 1 + scr_up];
win_c = [scr_c[0] + scr[4], scr_c[1] + scr[5]];
latch_x = screen == "lcd190" ? (ky_x0 + enc_c[0]) / 2 : (scr_c[0] + scr[0] / 2 + 1.5 + ky_x0 - ky_pins) / 2;
latch_s = screen == "lcd190" ? enc_c[1] + ky_pcb[1] / 2 + 8.5 : L / 2;

plate_posts = [[cxy, cxy], [W - cxy, cxy], [cxy, y_k - 2.5], [W - cxy, y_k - 2.5]];
panel_posts = [[cxy, 3.5], [W - cxy, 3.5], [cxy, s_back_post], [W - cxy, s_back_post]];   // (x, s)
// as abas laterais do painel terminam antes da curva dos cantos de tras
panel_lip_end = (D - corner_r - y_k - lip_h * sin(tilt)) / cos(tilt) - 0.5;

board_x = scr_c[0] + 6;

echo(str("Caixa arredondada: ", W, " x ", D, " mm; altura ", H + plate_t, " mm na frente e ",
         H_back + plate_t, " mm atras; painel de ", L, " mm a ", tilt, " graus"));

// ---- conferencias ----
assert(enc_c[0] + ky_enc_from_end < W - wall, "placa do encoder nao cabe na lateral direita");
// 0.96": os pinos do encoder ficam 4 mm abaixo da placa da tela: so a cantoneira pode encostar neles
assert(screen == "lcd190" || ky_x0 - ky_pins > scr_c[0] + scr[0] / 2 + fit + 1.2 + 0.5, "pinos do encoder encostam na cantoneira da tela");
// 1.9": a placa precisa caber entre os parafusos e o encoder/trava, e passar por cima da plaquinha
assert(screen != "lcd190" || scr_right_max - scr_left_min >= scr[0], "tela de 1.9 nao cabe entre os parafusos e o encoder");
assert(screen != "lcd190" || glass_t + pcb_t + scr_under + 1.0 < 6.5, "tela de 1.9 encosta na plaquinha do encoder");
assert(enc_c[1] - ky_pcb[1] / 2 > 3.5 + post_d / 2 && enc_c[1] + ky_pcb[1] / 2 < L - 3.5 - post_d / 2,
       "placa do encoder encosta nos parafusos do painel: aumente strip");
// cantoneira de tras da tela x parede de tras (o painel e inclinado, a parede e reta)
scr_back = P(0, scr_c[1] + scr[1] / 2 + fit + 1.2, -(glass_t + 1.6 + 1.0));
assert(scr_back[1] < D - wall - 0.5, "cantoneira da tela bate na parede de tras");
ky_back = P(0, enc_c[1] + ky_pcb[1] / 2, -8.6);
assert(ky_back[1] < D - wall - 0.5, "plaquinha do encoder bate na parede de tras");
// ponto mais baixo da plaquinha do encoder (canto da frente, 8.6 mm abaixo do painel)
ky_low = P(0, enc_c[1] - ky_pcb[1] / 2, -8.6);
assert(ky_low[2] > floor_t + 1, "plaquinha do encoder bate no fundo: aumente inner_h");
assert(ky_low[1] > edge + pitch, "plaquinha do encoder bate nos switches");

// ------------------------------ ajudantes ----------------------------
module rounded_rect(w, d, h, r) {
  translate([r, r, 0]) linear_extrude(h) offset(r) square([w - 2 * r, d - 2 * r]);
}
// retangulo com cantos arredondados so de um lado (front = arredonda y=0)
module half_round(w, d, h, r, front) {
  linear_extrude(h) hull() {
    for (x = [r, w - r]) translate([x, front ? r : d - r]) circle(r);
    for (x = [0, w - 0.01]) translate([x, front ? d - 0.01 : 0]) square(0.01);
  }
}
// Contorno (2D) da tampa das teclas: cantos da frente redondos, borda de tras reta.
// ext: quanto a borda de tras passa do limite (para o arredondado nao "fechar" ali)
module plate2d(d, ext = 0) {
  hull() {
    for (x = [corner_r, W - corner_r]) translate([x, corner_r]) circle(corner_r, $fn = 96);
    translate([0, d - 0.01]) square([W, 0.01 + ext]);
  }
}
// Contorno (2D) do painel, em coordenadas do painel (s ao longo da rampa).
// Os cantos de tras sao elipses: vistos de cima, ficam circulos iguais aos da caixa.
module panel2d(ext = 0) {
  rs = corner_r / cos(tilt);
  hull() {
    for (x = [corner_r, W - corner_r]) translate([x, L - rs]) scale([1, 1 / cos(tilt)]) circle(corner_r, $fn = 96);
    translate([0, -ext]) square([W, 0.01 + ext]);
  }
}
// Extrusao com a borda de cima arredondada (fatias cada vez menores)
module fillet_extrude(h, f, n = 6) {
  linear_extrude(h - f + 0.001) children();
  for (i = [0 : n - 1]) {
    dz = f * (i + 1) / n;
    inset = f - sqrt(max(0, f * f - dz * dz));
    translate([0, 0, h - f + f * i / n]) linear_extrude(f / n + 0.001) offset(r = -inset - 0.001) children();
  }
}
// Caixa com cantos redondos (vista de cima) e borda de baixo arredondada.
// Rente a mesa, o arredondado vira um chanfro de 45 graus: imprime sem suporte.
module rounded_bottom_box(w, d, h, r, f) {
  hull() for (x = [r, w - r], y = [r, d - r]) translate([x, y, 0]) {
    translate([0, 0, f]) rotate_extrude($fn = 96) translate([r - f, 0]) circle(f, $fn = 32);
    translate([0, 0, f]) cylinder(r = r, h = h - f, $fn = 96);
    cylinder(r = r - 0.586 * f, h = 0.01, $fn = 96);   // fim do chanfro de 45 graus na mesa
  }
}

module key_positions() {
  for (c = [0 : keys - 1]) translate([edge + (c + 0.5) * pitch, edge + pitch / 2, 0]) children();
}
module switch_hole(size) {
  translate([-size / 2, -size / 2, -5]) cube([size, size, 10]);
  hull() {
    translate([-size / 2, -size / 2, plate_t - sw_chamfer]) cube([size, size, 0.01]);
    translate([-size / 2 - sw_chamfer, -size / 2 - sw_chamfer, plate_t])
      cube([size + 2 * sw_chamfer, size + 2 * sw_chamfer, 0.02]);
  }
}
// perfil lateral (y, z): reto na frente, rampa atras
module side_profile() {
  rotate([90, 0, 90]) linear_extrude(W + 2) polygon([[0, 0], [D, 0], [D, H_back], [y_k, H], [0, H]]);
}

// ----------------------- encaixe por pressao --------------------------
// Uma saliencia (groove = false) ou a canaleta correspondente (groove = true).
// pos: ponto na face externa da aba; dir: para onde a face aponta; len ao longo da face.
module snap(pos, dir, groove) {
  r = groove ? snap_r + 0.2 : snap_r;
  l = groove ? snap_len + 2 : snap_len;   // canaleta mais longa: o painel pode acomodar
  c = snap_out - snap_r;                    // centro do cilindro em relacao a face
  translate(pos + c * dir)
    rotate(dir[0] != 0 ? [90, 0, 0] : [0, 90, 0])
      cylinder(r = r, h = l, center = true, $fn = 24);
}
snap_z = -lip_h / 2 - 0.3;
module plate_snaps(groove) {
  zz = groove ? H + snap_z : snap_z;
  ys = (cxy + y_k - 2.5) / 2;               // meio das laterais, entre os postes
  for (x = [W * 0.3, W * 0.7]) snap([x, wall + fit, zz], [0, -1, 0], groove);
  snap([wall + fit, ys, zz], [-1, 0, 0], groove);
  snap([W - wall - fit, ys, zz], [1, 0, 0], groove);
}
module panel_snaps(groove) {
  for (sp = [L * 0.36, L * 0.64]) {
    snap([wall + fit, sp, snap_z], [-1, 0, 0], groove);
    snap([W - wall - fit, sp, snap_z], [1, 0, 0], groove);
  }
}

// ------------------------ trava do meio do painel --------------------
// Coordenadas do painel: x, s (ao longo da rampa), t (perpendicular; negativo = para dentro).
// Gancho: lamina que desce do painel, com um dente virado para a frente (-s).
module latch_hook() {
  tip = -latch_len;
  translate([latch_x - latch_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(latch_w)
    polygon([
      [latch_s, 0.01], [latch_s + latch_t, 0.01], [latch_s + latch_t, tip],   // lamina
      [latch_s - 0.2, tip],                                                    // ponta
      [latch_s - latch_barb, tip + 1.2],                                       // rampa de entrada
      [latch_s - latch_barb, tip + 1.8],                                       // dente
      [latch_s, tip + 2.1],                                                    // face que segura (um pouco inclinada: da para soltar puxando forte)
    ]);
}
// Lingueta (fica logo acima do dente) + coluna ate o fundo.
module latch_catch() {
  tip = -latch_len;
  t_low = tip + 2.1 + 0.2;            // face de baixo da lingueta (0.2 mm acima do dente)
  t_high = t_low + 2.5;
  s0 = latch_s - latch_barb - 4;      // comeco da lingueta (lado da frente)
  s1 = latch_s - 0.3;                 // ponta da lingueta (0.3 mm do gancho)
  sp = latch_s - latch_barb - 0.6;    // ate onde a coluna sustenta (deixa o vao do dente)
  w = latch_w + 2;
  // lingueta
  on_panel() translate([latch_x - w / 2, s0, t_low]) cube([w, s1 - s0, t_high - t_low]);
  // coluna: da parte de tras da lingueta ate o fundo, na vertical
  a = P(0, s0, t_low); b = P(0, sp, t_low); c = P(0, sp, t_high); d = P(0, s0, t_high);
  hull() {
    on_panel() translate([latch_x - w / 2, s0, t_low]) cube([w, sp - s0, t_high - t_low]);
    for (q = [a, b, c, d]) translate([latch_x - w / 2, q[1] - 0.01, 0]) cube([w, 0.02, floor_t + 0.01]);
  }
}

// nervuras entre as teclas (presas na tampa, encostam no fundo)
module plate_ribs() {
  h = inner_h - rib_gap;
  y0 = wall + fit + lip_t + 0.3;
  y1 = y_k - 2.5;
  for (i = [1 : keys - 1])
    translate([edge + i * pitch - rib_t / 2, y0, -h]) difference() {
      cube([rib_t, y1 - y0, h]);
      // vao para os fios, encostado no fundo
      translate([-1, (y1 - y0 - wire_pass[0]) / 2, -1]) cube([rib_t + 2, wire_pass[0], wire_pass[1] + 1]);
    }
}

// ---------------------------- caixa inferior -------------------------
module bottom() {
  bw = board_dims[0]; bl = board_dims[1];
  usb_z = floor_t + board_ledge + 1.6 + 1.6;
  intersection() {
    difference() {
      union() {
        difference() {
          rounded_bottom_box(W, D, H_back + 1, corner_r, fillet_bottom);
          translate([wall, wall, floor_t]) rounded_rect(W - 2 * wall, D - 2 * wall, H_back + 5, max(0.5, corner_r - wall));
        }
        // postes da tampa das teclas
        for (p = plate_posts) translate([p[0], p[1], 0]) cylinder(d = post_d, h = H - 0.1);
        // postes do painel: seguem a perpendicular do painel ate o fundo
        for (p = panel_posts) {
          top = P(p[0], p[1], -0.1);
          down = (top[2] - floor_t) / cos(tilt);
          bot = P(p[0], p[1], -0.1 - down);
          hull() {
            translate(top) rotate([tilt, 0, 0]) cylinder(d = post_d, h = 0.01);
            translate([bot[0], bot[1], 0]) cylinder(d = post_d, h = floor_t + 0.01);
          }
        }
        if (center_latch) latch_catch();
        // berco da RP2040-Zero, encostado na parede de tras
        translate([board_x - bw / 2, D - wall - bl, floor_t]) {
          for (x = [0, bw - 2]) translate([x, 0, 0]) cube([2, bl, board_ledge]);
          for (x = [-1.2 - fit, bw + fit]) translate([x, bl - 8, 0]) cube([1.2, 8, board_ledge + 2.5]);
          translate([0, -1.2 - fit, 0]) cube([bw, 1.2, board_ledge + 2]);
        }
      }
      for (p = plate_posts) translate([p[0], p[1], floor_t]) cylinder(d = post_hole, h = H);
      for (p = panel_posts) on_panel() translate([p[0], p[1], -10]) cylinder(d = post_hole, h = 10.5);
      // canaletas do encaixe por pressao
      plate_snaps(true);
      on_panel() panel_snaps(true);
      translate([board_x, D - wall / 2, usb_z]) rotate([90, 0, 0])
        linear_extrude(wall + 2, center = true) offset(1.5) square([usb_w - 3, usb_h - 3], center = true);
    }
    translate([-1, 0, 0]) side_profile();
    rounded_bottom_box(W, D, H_back + 1, corner_r, fillet_bottom);   // nada sai pelos cantos redondos
  }
}

// ------------------------ tampa das teclas ---------------------------
module plate() {
  d = y_k - 0.7;   // folga para o painel inclinado
  difference() {
    union() {
      intersection() {
        fillet_extrude(plate_t, fillet_top) plate2d(d, fillet_top + 1);
        linear_extrude(plate_t) plate2d(d);
      }
      // aba na frente e nas laterais (acompanha a curva dos cantos)
      translate([0, 0, -lip_h]) difference() {
        linear_extrude(lip_h) intersection() {
          difference() {
            translate([wall + fit, wall + fit]) offset(r = corner_r - wall - fit) offset(delta = -(corner_r - wall - fit))
              square([W - 2 * (wall + fit), D]);
            translate([wall + fit + lip_t, wall + fit + lip_t]) offset(r = max(0.5, corner_r - wall - fit - lip_t)) offset(delta = -max(0.5, corner_r - wall - fit - lip_t))
              square([W - 2 * (wall + fit + lip_t), D]);
          }
          square([W, d]);
        }
        for (p = plate_posts) translate([p[0], p[1], -1]) cylinder(d = post_d + 1.2, h = lip_h + 2);
      }
      plate_snaps(false);
      if (ribs) plate_ribs();
    }
    key_positions() switch_hole(sw_cut);
    // chanfro na borda de tras (encontra o painel)
    translate([-1, d, plate_t]) rotate([45, 0, 0]) cube([W + 2, edge_chamfer * 1.42, edge_chamfer * 1.42], center = true);
    for (p = plate_posts) {
      translate([p[0], p[1], -5]) cylinder(d = screw_hole, h = 10);
      translate([p[0], p[1], plate_t - 0.6]) cylinder(d1 = screw_hole, d2 = screw_hole + 1.2, h = 0.61);
    }
  }
}

// ---------------- painel inclinado (coordenadas do painel) -----------
module panel() {
  ow = scr[0]; od = scr[1];
  hh = glass_t + pcb_t + 1.0;
  difference() {
    union() {
      intersection() {
        fillet_extrude(plate_t, fillet_top) panel2d(fillet_top + 1);
        linear_extrude(plate_t) panel2d();
      }
      // abas nas laterais (encaixam por dentro das paredes; param antes da curva de tras)
      for (x = [wall + fit, W - wall - fit - lip_t])
        translate([x, 4, -lip_h]) cube([lip_t, panel_lip_end - 4, lip_h]);
      panel_snaps(false);
      if (center_latch) latch_hook();
      // cantoneiras da tela
      translate([scr_c[0], scr_c[1], -hh])
        for (sx = [-1, 1], sy = [-1, 1])
          translate([sx * (ow / 2 + fit), sy * (od / 2 + fit), 0])
            mirror([sx < 0 ? 1 : 0, 0, 0]) mirror([0, sy < 0 ? 1 : 0, 0])
              difference() {
                translate([-5, -5, 0]) cube([6.2, 6.2, hh]);
                translate([-6, -6, -1]) cube([6, 6, hh + 2]);
              }
    }
    // folga na dobra (o painel comeca hinge_gap depois)
    translate([-1, -1, -lip_h - 10]) cube([W + 2, 1 + hinge_gap, lip_h + 20]);
    // chanfro nas bordas da frente (face de cima = face que vai na mesa)
    translate([-1, hinge_gap, plate_t]) rotate([45, 0, 0]) cube([W + 2, edge_chamfer * 1.42, edge_chamfer * 1.42], center = true);
    translate([enc_c[0], enc_c[1], -5]) cylinder(d = enc_hole, h = 10);
    translate([win_c[0], win_c[1], -0.01]) hull() {
      cube([win[0], win[1], 0.01], center = true);
      translate([0, 0, plate_t]) cube([win[0] + 2 * plate_t, win[1] + 2 * plate_t, 0.02], center = true);
    }
    for (p = panel_posts) {
      hull() for (ds = [-screw_slot / 2, screw_slot / 2]) translate([p[0], p[1] + ds, -5]) cylinder(d = screw_hole, h = 10);
      hull() for (ds = [-screw_slot / 2, screw_slot / 2])
        translate([p[0], p[1] + ds, plate_t - 0.6]) cylinder(d1 = screw_hole, d2 = screw_hole + 1.2, h = 0.61);
      translate([p[0], p[1], -lip_h - 1]) cylinder(d = post_d + 1.2, h = lip_h + 1);   // abas livres nos postes
    }
  }
}

// Pedaco do painel so com a tela: imprima antes para conferir o encaixe
module screen_test() {
  m = 6;
  intersection() {
    panel();
    translate([scr_c[0] - scr[0] / 2 - m, scr_c[1] - scr[1] / 2 - m, -20]) cube([scr[0] + 2 * m, scr[1] + 2 * m, 40]);
  }
}

// -------------------------------- knob -------------------------------
module knob() {
  kd = 16; kh = 11;
  difference() {
    union() {
      cylinder(d = kd, h = kh, $fn = 64);
      translate([0, kd / 2 - 1.5, kh]) cylinder(d = 1.8, h = 0.5);
    }
    translate([0, 0, -0.01]) intersection() {
      cylinder(d = knob_hole, h = kh - 2);
      translate([-5, knob_hole / 2 - knob_flat, 0]) cube([10, 10, kh]);
    }
    for (a = [0 : 15 : 359]) rotate(a) translate([kd / 2 + 0.3, 0, 2]) cylinder(d = 1.5, h = kh, $fn = 12);
  }
}

// --------------------- modulos (so para visualizar) ------------------
module ghosts() {
  on_panel() {
    color("darkred", 0.8) translate([scr_c[0] - scr[0] / 2, scr_c[1] - scr[1] / 2, -glass_t - pcb_t]) cube([scr[0], scr[1], pcb_t]);
    color("dimgray", 0.6) translate([scr_c[0] - scr[0] / 2 + 3, scr_c[1] - scr[1] / 2 + 3, -glass_t - pcb_t - scr_under]) cube([scr[0] - 6, scr[1] - 6, scr_under]);
    color("#123") translate([win_c[0] - scr[2] / 2, win_c[1] - scr[3] / 2, -glass_t]) cube([scr[2], scr[3], glass_t - 0.05]);
    color("silver") translate([enc_c[0] - 6, enc_c[1] - 6, -6.5]) cube([12, 12, 6.5]);
    color("darkblue", 0.8) translate([ky_x0, enc_c[1] - ky_pcb[1] / 2, -8.1]) cube([ky_pcb[0], ky_pcb[1], 1.6]);
    color("gold") translate([ky_x0 - ky_pins, enc_c[1] - 5, -7.6]) cube([ky_pins, 10, 0.6]);
  }
  color("black", 0.8) translate([board_x - board_dims[0] / 2, D - wall - board_dims[1], floor_t + board_ledge]) cube([board_dims[0], board_dims[1], 1.6]);
  color("gray", 0.5) key_positions() translate([-7, -7, H - 8.3]) cube([14, 14, 8.3]);
}

// ------------------------------- montagem ----------------------------
if (part == "bottom") bottom();
else if (part == "plate") translate([0, 0, plate_t]) rotate([180, 0, 0]) translate([0, -y_k, 0]) plate();
else if (part == "panel") translate([0, 0, plate_t]) rotate([180, 0, 0]) translate([0, -L, 0]) panel();
else if (part == "knob") knob();
else if (part == "teste_tela") translate([0, 0, plate_t]) rotate([180, 0, 0]) translate([0, -L, 0]) screen_test();
else if (part == "all") {
  color("dimgray") bottom();
  ghosts();
  color("lightgray") translate([0, 0, H]) plate();
  color("lightgray") on_panel() panel();
  color("black") on_panel() translate([enc_c[0], enc_c[1], plate_t + 5]) knob();
  color("whitesmoke") translate([0, 0, H + plate_t]) key_positions() translate([-9, -9, 6]) cube([18, 18, 7]);
}
