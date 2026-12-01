/*
  Teste do display TFT ST7789 1.9" (170x320) com RP2040-Zero (Waveshare)

  Core da placa: "Raspberry Pi Pico/RP2040" (Earle Philhower)
    URL no Gerenciador de Placas:
    https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json
    Placa: "Waveshare RP2040 Zero"

  Bibliotecas (Gerenciador de Bibliotecas):
    - Adafruit ST7735 and ST7789 Library
    - Adafruit GFX Library

  Ligacoes (display -> RP2040-Zero):
    GND -> GND
    VCC -> 3V3
    SCL -> GP6  (SPI0 SCK)
    SDA -> GP7  (SPI0 TX / MOSI)
    RES -> GP3
    DC  -> GP4
    CS  -> GP5
    BLK -> GP2  (backlight; pode ligar direto no 3V3)
*/

#include <SPI.h>
#include <Adafruit_GFX.h>
#include <Adafruit_ST7789.h>

#define TFT_SCK  6
#define TFT_MOSI 7
#define TFT_CS   5
#define TFT_DC   4
#define TFT_RST  3
#define TFT_BL   2

Adafruit_ST7789 tft(&SPI, TFT_CS, TFT_DC, TFT_RST);

void setup() {
  Serial.begin(115200);

  pinMode(TFT_BL, OUTPUT);
  digitalWrite(TFT_BL, HIGH);

  SPI.setSCK(TFT_SCK);
  SPI.setTX(TFT_MOSI);

  tft.init(170, 320);           // resolucao do 1.9"
  tft.setSPISpeed(40000000);
  tft.setRotation(1);           // paisagem: 320x170

  // 1) Cores solidas
  uint16_t cores[] = { ST77XX_RED, ST77XX_GREEN, ST77XX_BLUE, ST77XX_WHITE, ST77XX_BLACK };
  for (uint16_t c : cores) {
    tft.fillScreen(c);
    delay(500);
  }

  // 2) Moldura para conferir se as bordas estao alinhadas
  tft.drawRect(0, 0, tft.width(), tft.height(), ST77XX_YELLOW);
  tft.drawLine(0, 0, tft.width() - 1, tft.height() - 1, ST77XX_CYAN);
  tft.drawLine(tft.width() - 1, 0, 0, tft.height() - 1, ST77XX_CYAN);
  delay(1500);

  // 3) Texto
  tft.fillScreen(ST77XX_BLACK);
  tft.setTextWrap(false);
  tft.setCursor(10, 10);
  tft.setTextColor(ST77XX_YELLOW);
  tft.setTextSize(3);
  tft.println("ST7789 1.9\"");
  tft.setCursor(10, 50);
  tft.setTextColor(ST77XX_GREEN);
  tft.setTextSize(2);
  tft.print("RP2040-Zero OK!");
  tft.setCursor(10, 80);
  tft.setTextColor(ST77XX_WHITE);
  tft.print(tft.width());
  tft.print(" x ");
  tft.print(tft.height());
}

void loop() {
  // Contador + barra animada
  static uint32_t n = 0;
  tft.fillRect(10, 115, 200, 20, ST77XX_BLACK);
  tft.setCursor(10, 115);
  tft.setTextColor(ST77XX_MAGENTA);
  tft.setTextSize(2);
  tft.print("Contador: ");
  tft.print(n);

  int w = (n % 31) * 10;
  tft.fillRect(0, 150, w, 15, ST77XX_BLUE);
  tft.fillRect(w, 150, tft.width() - w, 15, ST77XX_BLACK);

  n++;
  delay(200);
}
