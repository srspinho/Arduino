// =====================================================================
//  Envio dos quadros para o LCD (roda no nucleo 1)
//
//  ST7735S (0.96", 1.44", 1.8") ou ST7789 (1.9"). A biblioteca da Adafruit
//  cuida da inicializacao; os pixels vao por DMA.
//  Com 2 buffers, o processador desenha o proximo quadro enquanto o
//  anterior e enviado. Com 1 buffer (tela grande), ele espera o envio.
// =====================================================================
#pragma once
#include <SPI.h>
#include <Adafruit_GFX.h>
#if LCD_ST7789
#include <Adafruit_ST7789.h>
#else
#include <Adafruit_ST7735.h>
#endif
#include <hardware/dma.h>
#include <hardware/spi.h>

// Porta SPI escolhida pelo pino SCK (GP2/6/18/22 = SPI0, GP10/14/26 = SPI1)
#define LCD_SPI_PORT ((LCD_SCK / 8) % 2)
#if LCD_SPI_PORT == 0
#define LCD_SPI_OBJ SPI
#define LCD_SPI_HW  spi0
#else
#define LCD_SPI_OBJ SPI1
#define LCD_SPI_HW  spi1
#endif
static_assert(LCD_SCK % 4 == 2, "LCD_SCK precisa ser um pino SCK do RP2040 (GP2, 6, 10, 14, 18, 22 ou 26)");
static_assert(LCD_MOSI == LCD_SCK + 1, "LCD_MOSI precisa ser o pino logo depois do SCK (ex.: SCK GP10 -> MOSI GP11)");

#if LCD_ST7789
static Adafruit_ST7789 tft(&LCD_SPI_OBJ, LCD_CS, LCD_DC, LCD_RST);
#else
static Adafruit_ST7735 tft(&LCD_SPI_OBJ, LCD_CS, LCD_DC, LCD_RST);
#endif

static uint16_t frameBuf[LCD_BUFFERS][LCD_W * LCD_H];
static uint8_t drawIdx = 0;                   // buffer onde o proximo quadro e desenhado
static int dmaCh = -1;
static bool dmaBusy = false;
static uint8_t blLevel = 0;

static void lcdBacklight(uint8_t level) {
  blLevel = level;
  analogWrite(LCD_BL, LCD_BL_ACTIVE_LOW ? 255 - level : level);
}

// Espera o envio anterior terminar e devolve o SPI para 8 bits (comandos)
static void lcdWaitDone() {
  if (!dmaBusy) return;
  dma_channel_wait_for_finish_blocking(dmaCh);
  while (spi_is_busy(LCD_SPI_HW)) tight_loop_contents();
  while (spi_is_readable(LCD_SPI_HW)) (void)spi_get_hw(LCD_SPI_HW)->dr;   // descarta o que "voltou"
  spi_get_hw(LCD_SPI_HW)->icr = SPI_SSPICR_RORIC_BITS;
  spi_set_format(LCD_SPI_HW, 8, SPI_CPOL_0, SPI_CPHA_0, SPI_MSB_FIRST);
  tft.endWrite();
  dmaBusy = false;
}

void lcdBegin() {
  pinMode(LCD_BL, OUTPUT);
  analogWriteFreq(20000);   // PWM fora da faixa audivel e sem cintilar
  lcdBacklight(0);
  LCD_SPI_OBJ.setSCK(LCD_SCK);
  LCD_SPI_OBJ.setTX(LCD_MOSI);
#if LCD_ST7789
  tft.init(LCD_PANEL_W, LCD_PANEL_H);
#else
  tft.initR(LCD_INIT);
#endif
  tft.setSPISpeed(LCD_SPI_HZ);
  tft.setRotation(LCD_ROTATION);
  tft.invertDisplay(LCD_INVERT);
  tft.fillScreen(ST77XX_BLACK);
#if LCD_USE_DMA
  dmaCh = dma_claim_unused_channel(true);
#endif
}

// Buffer onde o proximo quadro deve ser desenhado.
// Com 1 buffer, espera o envio anterior terminar antes de devolver.
uint16_t *lcdDrawBuffer() {
  if (LCD_BUFFERS == 1) lcdWaitDone();
  return frameBuf[drawIdx];
}

// Envia o buffer desenhado (e, com 2 buffers, troca para o outro)
void lcdPush() {
  uint16_t *buf = frameBuf[drawIdx];
  lcdWaitDone();
  tft.startWrite();
  tft.setAddrWindow(0, 0, LCD_W, LCD_H);
#if LCD_USE_DMA
  // 16 bits por transferencia: cada pixel RGB565 sai inteiro, na ordem certa
  spi_set_format(LCD_SPI_HW, 16, SPI_CPOL_0, SPI_CPHA_0, SPI_MSB_FIRST);
  dma_channel_config c = dma_channel_get_default_config(dmaCh);
  channel_config_set_transfer_data_size(&c, DMA_SIZE_16);
  channel_config_set_read_increment(&c, true);
  channel_config_set_write_increment(&c, false);
  channel_config_set_dreq(&c, spi_get_dreq(LCD_SPI_HW, true));
  dma_channel_configure(dmaCh, &c, &spi_get_hw(LCD_SPI_HW)->dr, buf, LCD_W * LCD_H, true);
  dmaBusy = true;
  drawIdx = (drawIdx + 1) % LCD_BUFFERS;
#else
  tft.writePixels(buf, LCD_W * LCD_H, true, false);
  tft.endWrite();
#endif
}
