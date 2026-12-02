# MiniPad: 5 teclas, encoder e tela colorida

Versão compacta do MacroPad, com **5 teclas**, um **encoder rotativo** EC11 e uma
tela colorida SPI de 4 fios: **ST7789 1.9" 320×170** (padrão) ou **ST7735S**
(0.96", 1.44" ou 1.8"). A placa é uma **Waveshare RP2040-Zero**.

### Tela de 1.9" (320×170)

![Animação na tela de 1.9"](docs/animacao_190.gif)

![Telas de 1.9"](docs/telas_190.png)

Com 4 vezes mais pixels, a tela de 1.9" tem um layout próprio: dial maior,
ícones de 32 px com o nome embaixo de cada tecla, e fontes maiores.

### Tela de 0.96" (160×80)

![Animação](docs/animacao.gif)

![Telas](docs/telas.png)

## O que tem de diferente

- **Os dois núcleos do RP2040 trabalham ao mesmo tempo.** O núcleo 0 cuida só das
  teclas, do encoder e da USB. O núcleo 1 desenha as animações. Por isso a
  animação nunca atrasa uma tecla.
- **Quadros inteiros na RAM e envio por DMA.** Cada quadro é desenhado na memória
  (40 KB) e enviado por DMA enquanto o próximo já está sendo desenhado (*double
  buffer*). O resultado são ~50 quadros por segundo, sem piscar.
- **Texto suave com acentos** (fonte Inter com *anti-aliasing*) e **ícones
  coloridos** (emojis) nas teclas.
- **Animações:**
  - abertura com o logo em arco-íris;
  - dial do encoder que gira com "rastro" de luz e onda no clique;
  - partículas saindo da tecla apertada;
  - a última ação aparece em destaque, com contador (`×3`) quando repete;
  - a camada inteira desliza para o lado ao trocar;
  - descanso de tela com estrelas depois de 1 minuto;
  - a tela apaga depois de 10 minutos.
- O **LED RGB da própria placa** (GP16) "respira" na cor da camada e pisca a
  cada tecla.

## Peças

| Qtd | Peça | Observação |
|---|---|---|
| 1 | Waveshare RP2040-Zero | ou Raspberry Pi Pico (mesmos GPIOs) |
| 1 | Tela SPI de 4 fios | 1.9" 170x320 ST7789 (padrão), ou ST7735S: 0.96" 80x160, 1.8" 128x160, 1.44" 128x128 |
| 5 | Switches mecânicos (MX ou compatíveis) + keycaps | |
| 1 | Encoder EC11 com botão + knob | |
| — | Fios finos | não precisa de diodos nem de resistores |

## Ligações

Todas as teclas e o encoder fecham contato com o **GND**: o firmware liga os
*pull-ups* internos.

| Componente | Pino do componente | RP2040-Zero |
|---|---|---|
| Tecla 1…5 | um lado / outro lado | GP0, GP1, GP2, GP3, GP4 / GND |
| Encoder | A / B / C (meio) | GP5 / GP6 / GND |
| Botão do encoder | SW / outro pino | GP7 / GND |
| Tela | GND / VCC | GND / **3V3** |
| Tela | SCL (SCK) | GP10 |
| Tela | SDA (MOSI) | GP11 |
| Tela | RES | GP12 |
| Tela | DC (A0) | GP8 |
| Tela | CS | GP9 |
| Tela | BLK (BL / LED) | GP13 |

Nos módulos, "SCL" e "SDA" são nomes enganosos: a ligação é **SPI**, não I2C.
A tela de 1.9" (ST7789) tem os mesmos 8 pinos dos módulos ST7735S e usa a
mesma ligação. Num teste avulso, essa tela funcionou em GP2 a GP7 (SPI0), mas
no MiniPad esses pinos são das teclas e do encoder.
Ficam livres GP14, GP15 e GP26 a GP29.

Os nomes dos pinos estão impressos na própria placa (GP0 a GP15 nas laterais e na ponta).

## Como gravar

1. No Arduino IDE, instale o core **Raspberry Pi Pico/RP2040/RP2350** (Earle
   Philhower). Em *Preferências*, adicione esta URL de placas:
   `https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json`
2. Instale as bibliotecas **Adafruit GFX**, **Adafruit ST7735 and ST7789** e
   **Adafruit NeoPixel**.
3. Placa: **Waveshare RP2040 Zero**. Em *Ferramentas > USB Stack*, deixe **Pico SDK**.
4. Grave primeiro **`firmware/Teste_Hardware`**, que testa a tela, as teclas, o
   encoder e o LED. Confira as faixas de cor do topo: devem aparecer **vermelho,
   verde, azul e branco**, nessa ordem.
5. Depois grave **`firmware/MiniPad`**.

Se a placa não aparecer para gravar, segure o botão **BOOT**, aperte **RESET** e
solte os dois. A placa vira um pendrive e o IDE grava nela.

## Caixa impressa em 3D (`caixa/`)

![Caixa montada](docs/caixa.png)

![Fundo e tampa vista por baixo](docs/caixa_pecas.png)

Arquivo: `caixa/minipad_caixa.scad`. Os STL prontos para a tela de 0.96" ficam em `caixa/stl/`.

| Peça | Arquivo | Como imprimir |
|---|---|---|
| Fundo | `minipad_bottom.stl` | fundo na mesa, sem suporte |
| Tampa (plate) | `minipad_plate.stl` | já sai virada: topo na mesa, sem suporte |
| Knob do encoder | `minipad_knob.stl` | em pé |
| Teste dos furos das teclas | `minipad_teste_furos.stl` | 5 furos de 14.0 a 14.4 mm |
| Teste da tela | `minipad_teste_tela.stl` | só o pedaço da tampa com a janela |

- Tamanho: **111 × 67 mm**, com **20 mm** de altura sem as teclas (tela de 0.96").
- Fixação com **4 parafusos M3 × 8 mm** direto no plástico. Para insertos
  térmicos, use `post_hole = 4.2`. Os rebaixos embaixo são para pezinhos de borracha de 8 mm.
- O furo das teclas usa `sw_cut = 14.2`, o mesmo valor que funcionou no
  MacroPad 4x3. Se trocar de impressora ou filamento, use a peça de teste.
- **Tela:** fica deitada, com os **pinos para a esquerda**. O vidro encosta na
  tampa por baixo e a placa fica entre 4 cantoneiras (prenda com um pouco de cola
  quente). Os módulos variam entre fabricantes. Por isso, **meça o seu** e
  confira as medidas `lcd096` no começo do `.scad`; depois imprima a peça
  `teste_tela`, que leva poucos minutos, antes da tampa inteira. Para a tela de
  1.8" ou de 1.44", mude `screen` e gere os STL de novo no OpenSCAD (F6 e depois F7).
- **RP2040-Zero:** encaixa no berço do fundo, com o USB-C saindo por trás.

Ordem de montagem: switches e encoder na tampa, tela nas cantoneiras, fios
soldados, placa no berço, e só então feche com os parafusos.

### Versão arredondada (`caixa/minipad_arredondada.scad`)

![Caixa arredondada](docs/arredondada.png)

![Vista de lado](docs/arredondada_lado.png)

![Por dentro, com os módulos](docs/arredondada_dentro.png)

É a versão inclinada para a **tela de 1.9"**, com acabamento mais suave:

- **Cantos com raio de 8 mm** vistos de cima (na inclinada são 3 mm). Os cantos
  de trás do painel acompanham a curva da caixa.
- **Bordas de cima arredondadas** (raio de 1 mm) na tampa das teclas e no painel.
- **Borda de baixo arredondada** (raio de 2.5 mm). Rente à mesa, ela vira um
  chanfro de 45°, que imprime sem suporte.
- **Tamanho:** 106.3 × 68.6 mm, com 14 mm de altura na frente e 33.7 mm atrás.
  É uns 2 mm maior de cada lado que a inclinada, para os parafusos dos cantos
  caberem dentro da curva.

Montagem, encaixe por pressão, nervuras, trava do meio, folga na dobra e
furo do knob são os mesmos da versão inclinada.

| Peça | Arquivo |
|---|---|
| Teste da tela (imprima primeiro) | `caixa/stl/arredondada_teste_tela.stl` |
| Caixa | `caixa/stl/arredondada_bottom.stl` |
| Tampa das teclas | `caixa/stl/arredondada_plate.stl` |
| Painel da tela e do encoder | `caixa/stl/arredondada_panel.stl` |
| Knob | `caixa/stl/arredondada_knob.stl` |

O raio dos cantos e dos arredondados é ajustável no começo do arquivo
(`corner_r`, `fillet_top`, `fillet_bottom`).

### Versão inclinada (`caixa/minipad_inclinada.scad`)

Serve para as duas telas: mude `screen` no arquivo (`"lcd190"`, o padrão, ou
`"lcd096"`).

**Com a tela de 1.9"** (**101.7 × 66.3 mm**, com 14 mm de altura na frente e
33.7 mm atrás):

![Caixa inclinada, tela de 1.9"](docs/inclinada_190.png)

![Por dentro, com os módulos](docs/inclinada_190_dentro.png)

**Com a tela de 0.96":**

![Caixa inclinada](docs/inclinada.png)

![Vista de lado](docs/inclinada_lado.png)

É a versão compacta com a **tela e o encoder num painel inclinado a 25°**,
virado para quem usa. Na versão reta, os keycaps escondem a tela: era preciso
olhar de cima, a uns 56°, para ver a borda de baixo da imagem. Com o painel
inclinado, bastam uns 31°.

Com a tela de 0.96", a caixa tem **101.7 × 62.3 mm**, com **14 mm** de altura na frente e **31.8 mm** atrás.

- **Encaixe por pressão:** as abas da tampa e do painel têm saliências que
  entram em canaletas nas paredes. As peças ficam presas sozinhas, e os
  parafusos só dão o aperto final.
- **Nervuras na tampa das teclas:** uma entre cada par de teclas, indo até o
  fundo (0.2 mm de folga), para a tampa não dobrar quando você aperta as
  teclas. Cada nervura tem um vão de 7 × 4 mm na ponta para os fios passarem.
- **Tela 6 mm mais para cima** no painel do que na primeira versão; o encoder
  continua no mesmo lugar.
- **O painel não enverga:** ele é impresso com a frente na mesa, e a primeira
  camada sempre "espalha" um pouco (pé de elefante). Na versão anterior, a
  borda da frente do painel encostava na tampa das teclas e o painel
  envergava. Agora há 1 mm de folga na dobra, chanfro de 0.5 mm nas bordas,
  furos ovais nos parafusos do painel e canaletas mais longas.

![Corte de lado: folga na dobra entre a tampa das teclas e o painel](docs/inclinada_corte.png)
- **Trava no meio do painel:** um gancho flexível embaixo do painel se prende
  numa lingueta sobre uma coluna que sai do fundo, entre a tela e os pinos do
  encoder. Assim o meio do painel não levanta. Para desmontar, puxe o painel
  com firmeza: a face do dente é levemente inclinada e solta. Para desligar a
  trava: `center_latch = false`.

![Corte da trava do meio: gancho do painel preso na lingueta da coluna](docs/inclinada_trava.png)

![Tampa das teclas por baixo, com as nervuras](docs/inclinada_tampa.png)

![Corte do encaixe: a saliência da aba na canaleta da parede](docs/inclinada_encaixe.png)

| Peça | Arquivo | Como imprimir |
|---|---|---|
Os arquivos têm o tamanho da tela no nome: `inclinada_190_…` (1.9") ou
`inclinada_096_…` (0.96").

| Peça | Arquivo | Como imprimir |
|---|---|---|
| Teste da tela | `caixa/stl/inclinada_190_teste_tela.stl` | **imprima primeiro** (pedaço do painel só com a tela) |
| Caixa | `caixa/stl/inclinada_190_bottom.stl` | fundo na mesa (as paredes já têm a rampa) |
| Tampa das teclas | `caixa/stl/inclinada_190_plate.stl` | já sai virada |
| Painel da tela e do encoder | `caixa/stl/inclinada_190_panel.stl` | já sai virado (frente na mesa) |
| Knob | `caixa/stl/inclinada_190_knob.stl` | em pé |

- **Tela de 1.9":** medidas do desenho do fabricante: placa de **62 × 29 ×
  1.2 mm**, vidro de 49.72 × 25.80 × 1.43 mm centralizado na placa, área ativa
  de 42.72 × 22.70 mm (deslocada ~1.7 mm para o lado dos pinos) e componentes
  de até 2 mm embaixo da placa (`scr190` no começo do `.scad`). Imprima o
  teste da tela antes do painel.
- A placa de 62 mm não cabe ao lado da plaquinha do encoder, então a ponta
  dela passa **por cima** da plaquinha: a tela inteira tem ~4.6 mm de altura,
  e a plaquinha fica 6.5 mm abaixo do painel.
- A trava do meio fica em cima da plaquinha do encoder.

- **8 parafusos M2 × 8 mm**: 4 na tampa das teclas e 4 no painel.
- Fios soldados direto, como na versão compacta.
- Encaixe mais duro ou mais mole: ajuste `snap_out` (0.6 mm aperta 0.3 mm
  na parede). Para tirar as nervuras: `ribs = false`.
- O ângulo pode ir de 20° a 35° (`tilt`). Se algo deixar de caber, o OpenSCAD avisa.

### Versão compacta (`caixa/minipad_compacta.scad`)

![Caixa compacta](docs/compacta.png)

![Por dentro](docs/compacta_dentro.png)

**101.7 × 53.5 × 14.1 mm**, contra 111 × 67 × 20 mm da normal. Foi feita para
a tela de 0.96" e o encoder na plaquinha KY-040 (pinos CLK, DT, SW, + e GND).

| Peça | Arquivo |
|---|---|
| Fundo | `caixa/stl/compacta_bottom.stl` |
| Tampa (já sai virada) | `caixa/stl/compacta_plate.stl` |
| Knob (16 mm, mais baixo) | `caixa/stl/compacta_knob.stl` |

- **Fios soldados direto** nos pinos da tela, da plaquinha do encoder e da
  RP2040-Zero. Conectores dupont (jumper) não cabem, porque a capinha deles
  tem 14 mm.
- **Parafusos M2 × 8 mm** auto-atarraxantes nos 4 cantos. A cabeça da M3 não
  cabe ao lado das teclas.
- A **RP2040-Zero fica embaixo da tela**, com o USB-C saindo por trás.
- A **plaquinha do encoder** fica deitada, encostada na lateral direita, com os
  pinos virados para a tela. Meça a sua e confira `ky_pcb`, `ky_enc_from_end`
  e `ky_pins` no começo do arquivo. Se algo não couber, o OpenSCAD avisa
  com uma mensagem de erro (`assert`).
- O furo das teclas (14.2 mm) e a janela da tela são os mesmos da caixa normal.
- A posição da janela da tela de 0.96" foi corrigida com base no módulo
  montado: a área ativa fica 1.2 mm deslocada para o lado dos pinos.

## Ajustes da tela (`config.h`)

| Sintoma | Ajuste |
|---|---|
| Tela de outro tamanho | `LCD_MODEL` → `LCD_190`, `LCD_096`, `LCD_180` ou `LCD_144` |
| Tela em outros pinos | `LCD_SCK`, `LCD_MOSI`, `LCD_CS`, `LCD_DC`, `LCD_RST`, `LCD_BL`. A porta SPI (SPI0 ou SPI1) é escolhida pelo pino SCK. GP0 a GP7 já são das teclas e do encoder |
| Borda com "lixo" ou imagem deslocada (ST7735S) | troque `LCD_INIT` (ex.: `INITR_GREENTAB`) |
| Vermelho e azul trocados | `LCD_BGR 1` |
| Cores em negativo | inverta `LCD_INVERT` (a de 1.9" já vem com 1) |
| Imagem de cabeça para baixo | `LCD_ROTATION 3` |
| Imagem com falhas ou riscos | `LCD_SPI_HZ 16000000` (fios longos) |
| LED da placa com cor trocada | `BOARD_LED_ORDER NEO_GRB` |

Outras telas, também suportadas:

![Outras telas](docs/outras_telas.png)

## Usando

- **Teclas:** fazem a ação da camada atual. Atalhos ficam pressionados enquanto a
  tecla estiver apertada.
- **Girar o encoder:** ação de girar (por padrão, o volume).
- **Clicar o encoder:** ação de clique (por padrão, mudo).
- **Segurar o botão do encoder e girar:** troca de camada.

As camadas vêm prontas: **Mídia**, **Reunião** (atalhos do Teams), **Edição** e
**F13–F20**. Para mudar, edite a lista `LAYERS` no `config.h`:

```cpp
KEYS("💾 Salvar", KEY_LEFT_CTRL, 's'),     // atalho
MEDIA("⏯ Play/Pause", KEY_PLAY_PAUSE),     // tecla de mídia
TEXT("✏ Obrigado", "Obrigado!"),        // digita um texto (sem acentos)
```

Se o nome começar com um emoji da lista em `ferramentas/gerar_icones.py`, a tecla
mostra o ícone. Sem emoji, mostra o nome, que deve ser curto (ex.: "F13").
Para usar outros emojis, acrescente na lista e rode o script (precisa de
`pip install pillow` e da fonte Noto Color Emoji).

## Ferramentas (`ferramentas/`)

- `gerar_fontes.py`: gera o `fonts.h` (fonte Inter, com acentos).
- `gerar_icones.py`: gera o `icons.h` (Noto Color Emoji).
- `simulador/`: roda a **mesma interface do firmware no PC** e gera as imagens
  desta página (`python3 simulador/gerar_previa.py`, precisa de g++ e pillow).
  Dá para testar mudanças na tela sem gravar a placa.

## Licenças das fontes

Inter (Rasmus Andersson) e Noto Color Emoji (Google): ambas são SIL Open Font
License 1.1.
