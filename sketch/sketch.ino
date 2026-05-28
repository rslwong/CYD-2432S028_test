#include <SPI.h>
#include <TFT_eSPI.h>

TFT_eSPI tft = TFT_eSPI();

void showRotation(uint8_t rot) {
  tft.setRotation(rot);
  tft.fillScreen(TFT_BLACK);

  // Outer border — should touch all 4 edges if dimensions are correct
  tft.drawRect(0, 0, tft.width(), tft.height(), TFT_GREEN);
  tft.drawRect(3, 3, tft.width() - 6, tft.height() - 6, TFT_DARKGREY);

  // Corner labels — identify which corner is (0,0)
  tft.setTextSize(1);
  tft.setTextColor(TFT_YELLOW, TFT_BLACK);
  tft.setTextDatum(TL_DATUM);
  tft.drawString("(0,0)", 6, 6);
  tft.setTextDatum(TR_DATUM);
  tft.drawString("TR", tft.width() - 6, 6);
  tft.setTextDatum(BL_DATUM);
  tft.drawString("BL", 6, tft.height() - 16);
  tft.setTextDatum(BR_DATUM);
  tft.drawString("BR", tft.width() - 6, tft.height() - 16);

  // Center info
  tft.setTextDatum(MC_DATUM);
  tft.setTextColor(TFT_WHITE, TFT_BLACK);
  tft.setTextSize(2);
  tft.drawString("Rotation " + String(rot), tft.width() / 2, tft.height() / 2 - 16);
  tft.setTextSize(1);
  tft.setTextColor(TFT_CYAN, TFT_BLACK);
  tft.drawString(String(tft.width()) + " x " + String(tft.height()),
                 tft.width() / 2, tft.height() / 2 + 4);

  // Diagonal so you can see scan direction
  tft.drawLine(0, 0, tft.width() - 1, tft.height() - 1, TFT_RED);

  Serial.printf("Rotation %d: %d x %d\n", rot, tft.width(), tft.height());
}

void setup() {
  Serial.begin(115200);
  Serial.println("Rotation diagnostic — cycles 0..7, 3 s each");

  pinMode(TFT_BL, OUTPUT);
  digitalWrite(TFT_BL, HIGH);

  tft.init();
}

void loop() {
  for (uint8_t r = 0; r < 8; r++) {
    showRotation(r);
    delay(3000);
  }
}
