/*
 * Ambilight (protocolo Adalight) com LEDs enderecaveis + FastLED
 * ---------------------------------------------------------------
 * O PC captura a tela (Hyperion.ng, HyperHDR ou Prismatik) e envia as cores
 * pela USB/serial. Este sketch recebe os quadros e acende a fita de LED.
 *
 * Funciona em: Arduino Uno / Nano / Mega, ESP8266 e ESP32.
 * Biblioteca necessaria: FastLED (Gerenciador de Bibliotecas da IDE).
 *
 * Protocolo Adalight (cada quadro):
 *   'A' 'd' 'a'  hi  lo  checksum  R G B  R G B ...
 *   - (hi << 8 | lo) = quantidade de LEDs - 1
 *   - checksum = hi ^ lo ^ 0x55
 */

#include <FastLED.h>

// =====================  CONFIGURACAO  =====================

// Quantidade total de LEDs da fita (soma de todos os lados da TV/monitor).
// Deve ser IGUAL ao numero configurado no software do PC.
#define NUM_LEDS        60

// Pino de dados da fita.
#if defined(ESP32)
  #define DATA_PIN      16
#elif defined(ESP8266)
  #define DATA_PIN      2      // D4 no NodeMCU / Wemos D1 mini
#else
  #define DATA_PIN      6      // Arduino Uno / Nano / Mega
#endif

// Tipo de fita e ordem das cores. WS2812B quase sempre usa GRB.
// Se o vermelho aparecer verde (ou vice-versa), troque para RGB.
#define LED_TYPE        WS2812B
#define COLOR_ORDER     GRB

// Brilho maximo (0-255) e limite de corrente da fonte, em mA.
// O FastLED reduz o brilho automaticamente para nao passar desse limite.
#define BRIGHTNESS      255
#define MAX_MILLIAMPS   2000

// Velocidade da serial. Use o MESMO valor no software do PC.
// Arduino Uno/Nano: mantenha 115200. ESP32/ESP8266 aguentam 500000 ou mais.
#define SERIAL_BAUD     115200

// Sem dados por esse tempo (ms) os LEDs se apagam.
#define TIMEOUT_MS      5000

// ==========================================================

CRGB leds[NUM_LEDS];

enum Estado { ESPERA_A, ESPERA_D, ESPERA_A2, LE_HI, LE_LO, LE_CHECKSUM, LE_CORES };

Estado   estado       = ESPERA_A;
uint8_t  hi, lo;
uint32_t bytesEsperados = 0;   // bytes de cor do quadro atual
uint32_t bytesLidos     = 0;
uint32_t ultimoDado     = 0;   // millis() do ultimo byte recebido
uint32_t ultimoAda      = 0;   // millis() do ultimo "Ada\n" enviado
bool     ledsApagados   = true;

void testeInicial() {
  // Pisca vermelho, verde e azul para confirmar a ligacao da fita.
  const CRGB cores[] = { CRGB::Red, CRGB::Green, CRGB::Blue };
  for (uint8_t i = 0; i < 3; i++) {
    fill_solid(leds, NUM_LEDS, cores[i]);
    FastLED.show();
    delay(400);
  }
  FastLED.clear(true);
}

void setup() {
  FastLED.addLeds<LED_TYPE, DATA_PIN, COLOR_ORDER>(leds, NUM_LEDS);
  FastLED.setBrightness(BRIGHTNESS);
  FastLED.setMaxPowerInVoltsAndMilliamps(5, MAX_MILLIAMPS);

  testeInicial();

  Serial.begin(SERIAL_BAUD);
  Serial.print("Ada\n");       // handshake usado pelo Prismatik
  ultimoDado = ultimoAda = millis();
}

void processaByte(uint8_t b) {
  switch (estado) {
    case ESPERA_A:
      if (b == 'A') estado = ESPERA_D;
      break;

    case ESPERA_D:
      estado = (b == 'd') ? ESPERA_A2 : (b == 'A' ? ESPERA_D : ESPERA_A);
      break;

    case ESPERA_A2:
      estado = (b == 'a') ? LE_HI : (b == 'A' ? ESPERA_D : ESPERA_A);
      break;

    case LE_HI:
      hi = b;
      estado = LE_LO;
      break;

    case LE_LO:
      lo = b;
      estado = LE_CHECKSUM;
      break;

    case LE_CHECKSUM:
      if (b == (hi ^ lo ^ 0x55)) {
        bytesEsperados = (((uint32_t)hi << 8) | lo) + 1;
        bytesEsperados *= 3;
        bytesLidos = 0;
        estado = LE_CORES;
      } else {
        estado = ESPERA_A;     // cabecalho invalido: recomeca
      }
      break;

    case LE_CORES:
      // CRGB guarda R, G, B nessa ordem na memoria, igual ao protocolo.
      // Se o PC mandar mais LEDs do que NUM_LEDS, o excesso e ignorado.
      if (bytesLidos < (uint32_t)NUM_LEDS * 3) {
        ((uint8_t *)leds)[bytesLidos] = b;
      }
      bytesLidos++;
      if (bytesLidos >= bytesEsperados) {
        FastLED.show();
        ledsApagados = false;
        estado = ESPERA_A;
      }
      break;
  }
}

void loop() {
  uint32_t agora = millis();

  while (Serial.available() > 0) {
    processaByte((uint8_t)Serial.read());
    ultimoDado = agora = millis();
  }

  // Sem dados por algum tempo: apaga os LEDs e volta a anunciar "Ada".
  if (agora - ultimoDado > TIMEOUT_MS) {
    if (!ledsApagados) {
      FastLED.clear(true);
      ledsApagados = true;
      estado = ESPERA_A;
    }
    if (agora - ultimoAda > 1000) {
      Serial.print("Ada\n");
      ultimoAda = agora;
    }
  }
}
