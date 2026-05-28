// TFT_eSPI configuration for the CYD-2432S028 (ESP32-2432S028) board.
// Some batches ship with ST7789 instead of ILI9341; the 240x240 symptom
// (only the top-left quarter of the panel used with the ILI9341 driver)
// is the giveaway.  Switch to ST7789_DRIVER to unlock the full 240x320.

#define USER_SETUP_INFO "CYD-2432S028"

#define ST7789_DRIVER

#define TFT_WIDTH  240
#define TFT_HEIGHT 320

#define TFT_MISO 12
#define TFT_MOSI 13
#define TFT_SCLK 14
#define TFT_CS   15
#define TFT_DC    2
#define TFT_RST  -1

#define TFT_BL   21
#define TFT_BACKLIGHT_ON HIGH

// Touch chip select (XPT2046) - shares the HSPI bus with the LCD on this board
#define TOUCH_CS 33

#define LOAD_GLCD
#define LOAD_FONT2
#define LOAD_FONT4
#define LOAD_FONT6
#define LOAD_FONT7
#define LOAD_FONT8
#define LOAD_GFXFF

#define SMOOTH_FONT

#define SPI_FREQUENCY       55000000
#define SPI_READ_FREQUENCY  20000000
#define SPI_TOUCH_FREQUENCY  2500000
