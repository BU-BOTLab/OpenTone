// OpenTone firmware, version 1.0
//
// Takes a reading when SW1 is pressed, shows its ITA on the display and sends
// it over the serial port. A reading is the mean of 5 cycles. In each cycle
// every channel is averaged over 50 scans, 2 ms apart, with the LED on and
// then with the LED off; the value of a cycle is on minus off.
//
// ITA is computed on the device from the reading and a stored white and dark
// reference, with the color correction matrix of the validation study. The
// references are taken from the menu: hold SW2 for 1 s.
//
// Serial line of a reading:
//   ADC_R=, ADC_G=, ADC_B=, SD_R=, SD_G=, SD_B=,
//   SCALE_R=1.000, SCALE_G=1.000, SCALE_B=1.000, ITA=

#include <SPI.h>
#include <Wire.h>
#include <EEPROM.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include "MCP4922.h"

#define SCREEN_WIDTH 128
#define SCREEN_HEIGHT 32
#define OLED_RESET -1
Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, OLED_RESET);

#define ADC_CS_PIN 3
#define DAC_SDI 11
#define DAC_SCK 13
#define DAC_CS 2
#define DAC_LDAC 16
#define SW1_PIN 8
#define SW2_PIN 9
#define BUZZ_PIN 6
#define DAC_SHDN 15

// Measurement settings
#define DAC_HIGH 2000            // LED drive level
#define SETTLE_MS 250            // wait after switching the LED
#define NUM_REPEATS 5            // cycles per reading
#define SAMPLES_PER_STATE 50     // scans per LED state
#define MAINS_CYCLES 6           // mains cycles per LED state
#define MAINS_PERIOD_US 16667UL  // 60 Hz; 100 ms is also five cycles of 50 Hz
#define SD_FLAG_COUNTS 4.0       // a reading with a larger SD is marked "!"

// Time between scans: 6 x 16667 / 50 = 2000 us
#define STATE_WINDOW_US (MAINS_CYCLES * MAINS_PERIOD_US)
#define SAMPLE_SPACING_US (STATE_WINDOW_US / SAMPLES_PER_STATE)

// Where the references are stored: a marker, then R, G, B as three floats
#define EE_REF_MAGIC        0xA17A
#define EE_WHITE_MAGIC_LOC  16
#define EE_WHITE_LOC        18
#define EE_DARK_MAGIC_LOC   32
#define EE_DARK_LOC         34

// References in use: R, G, B in counts
float whiteRef[3] = { 0, 0, 0 };
float darkRef[3]  = { 0, 0, 0 };
bool whiteStored = false, darkStored = false;

// Color correction matrix of the validation study. Rows R, G, B; columns X, Y, Z.
const float CCM[3][3] = {
  {  37.8154525853579,    9.6577227277445,  -21.5253316757082 },
  {  93.6979173094756,  112.148478354658,   -21.513793507596  },
  { -63.1807870100425,  -44.4037775791368,  120.463904329788  }
};

// Padding. With a USBtinyISP programmer an upload can stop on the last
// 128-byte page of the program when that page is mostly empty. If that
// happens, change this number by about 60 and upload again.
#define PAGE_FILL_BYTES 148
const uint8_t PAGE_FILL[PAGE_FILL_BYTES] PROGMEM = { 0 };

// Last reading
float lastR = 0, lastG = 0, lastB = 0, lastSdMax = 0, lastIta = 0;
bool lastHasIta = false;

MCP4922 dac(DAC_SDI, DAC_SCK, DAC_CS, DAC_LDAC);

// Read one channel of the MCP3204 analog-to-digital converter, single-ended,
// 12 bits (datasheet, Figure 6-1). Byte 1 carries the start bit, the
// single-ended bit and D2, byte 2 D1 and D0; the converter answers with
// B11-B8 in byte 2 and B7-B0 in byte 3.
uint16_t readAdc(uint8_t channel) {
  uint16_t command = 0x0600 | ((uint16_t)channel << 6);
  SPI.beginTransaction(SPISettings(1000000UL, MSBFIRST, SPI_MODE0));
  digitalWrite(ADC_CS_PIN, LOW);
  SPI.transfer(highByte(command));
  uint16_t value = (uint16_t)(SPI.transfer(lowByte(command)) & 0x0F) << 8;
  value |= SPI.transfer(0);
  digitalWrite(ADC_CS_PIN, HIGH);
  SPI.endTransaction();
  return value;
}

// Average of each channel over one LED state. The scans are evenly spaced
// over a whole number of mains cycles, which cancels mains interference.
// avg[0] = blue, avg[1] = red, avg[2] = green.
void mainsAverage(float avg[3]) {
  double sum0 = 0, sum1 = 0, sum2 = 0;

  unsigned long tNext = micros();

  for (uint8_t i = 0; i < SAMPLES_PER_STATE; i++) {
    while ((long)(micros() - tNext) < 0) {
      // wait for the time of the next scan
    }
    sum0 += readAdc(0);   // blue
    sum1 += readAdc(1);   // red
    sum2 += readAdc(2);   // green
    tNext += SAMPLE_SPACING_US;
  }

  avg[0] = sum0 / (double)SAMPLES_PER_STATE;
  avg[1] = sum1 / (double)SAMPLES_PER_STATE;
  avg[2] = sum2 / (double)SAMPLES_PER_STATE;
}

// One cycle: LED-on average minus LED-off average.
// net[0] = blue, net[1] = red, net[2] = green.
void completeMeasurement(float net[3]) {
  float onAvg[3];
  float offAvg[3];

  dac.Set(DAC_HIGH, 0);
  delay(SETTLE_MS);
  mainsAverage(onAvg);

  dac.Set(0, 0);
  delay(SETTLE_MS);
  mainsAverage(offAvg);

  net[0] = onAvg[0] - offAvg[0];
  net[1] = onAvg[1] - offAvg[1];
  net[2] = onAvg[2] - offAvg[2];

  for (uint8_t c = 0; c < 3; c++) {
    if (net[c] < 1.0) net[c] = 1.0;
  }
}

// Sound the buzzer.
void beep(uint16_t ms) {
  tone(BUZZ_PIN, 1000);
  delay(ms);
  noTone(BUZZ_PIN);
}

// Show the number of the cycle that is running.
void showCycle(uint8_t count) {
  display.clearDisplay();
  display.setTextSize(2);
  display.setCursor(0, 12);
  display.print(F("Reading "));
  display.print(count);
  display.display();
}

// One reading: mean and SD of the cycles. Arrays hold blue, red, green.
void acquire(float mean[3], float sd[3]) {
  float net[NUM_REPEATS][3];

  for (uint8_t i = 0; i < NUM_REPEATS; i++) {
    showCycle(i + 1);
    completeMeasurement(net[i]);
  }

  for (uint8_t c = 0; c < 3; c++) {
    double sum = 0;
    for (uint8_t i = 0; i < NUM_REPEATS; i++) sum += net[i][c];
    mean[c] = sum / (double)NUM_REPEATS;

    double sumSq = 0;
    for (uint8_t i = 0; i < NUM_REPEATS; i++) {
      double d = net[i][c] - mean[c];
      sumSq += d * d;
    }
    sd[c] = sqrt(sumSq / (double)(NUM_REPEATS - 1));
  }
}

float maxOf3(float a, float b, float c) {
  float m = a;
  if (b > m) m = b;
  if (c > m) m = c;
  return m;
}

// CIE L*a*b* function: cube root, linear below (6/29)^3.
float labf(float t) {
  const float d = 6.0 / 29.0;
  if (t > d * d * d) return cbrt(t);
  return t / (3.0 * d * d) + 4.0 / 29.0;
}

// ITA of a reading r, g, b in counts. Returns false if a reference is
// missing or the white reference is not above the dark one.
bool computeITA(float r, float g, float b, float* ita) {
  if (!whiteStored || !darkStored) return false;
  const float reading[3] = {r, g, b};
  float n[3];
  for (uint8_t c = 0; c < 3; c++) {
    float span = whiteRef[c] - darkRef[c];
    if (!(span > 0)) return false;
    n[c] = (reading[c] - darkRef[c]) / span;
  }
  float Y = n[0] * CCM[0][1] + n[1] * CCM[1][1] + n[2] * CCM[2][1];
  float Z = n[0] * CCM[0][2] + n[1] * CCM[1][2] + n[2] * CCM[2][2];
  float fy = labf(Y / 100.000);
  float fz = labf(Z / 107.304);
  float L = 116.0 * fy - 16.0;
  float bStar = 200.0 * (fy - fz);
  float v = atan2(L - 50.0, bStar) * 180.0 / PI;
  if (isnan(v)) return false;
  *ita = v;
  return true;
}

// ITA category
void printCategory(float ita) {
  if (ita > 55)       display.print(F("Very light"));
  else if (ita > 41)  display.print(F("Light"));
  else if (ita > 28)  display.print(F("Intermediate"));
  else if (ita > 10)  display.print(F("Tan"));
  else if (ita > -30) display.print(F("Brown"));
  else                display.print(F("Dark"));
}

// Read the stored references.
void loadReferences() {
  uint16_t m;
  EEPROM.get(EE_WHITE_MAGIC_LOC, m);
  if (m == EE_REF_MAGIC) {
    EEPROM.get(EE_WHITE_LOC, whiteRef);
    whiteStored = true;
  }
  EEPROM.get(EE_DARK_MAGIC_LOC, m);
  if (m == EE_REF_MAGIC) {
    EEPROM.get(EE_DARK_LOC, darkRef);
    darkStored = true;
  }
}

// Send a reference over the serial port.
void printReferenceSerial(bool white) {
  const float* ref = white ? whiteRef : darkRef;
  bool stored = white ? whiteStored : darkStored;
  if (white) Serial.print(F("REF_WHITE"));
  else Serial.print(F("REF_DARK"));
  if (!stored) {
    Serial.println(F(" not stored"));
    return;
  }
  Serial.print(F(" R=")); Serial.print(ref[0], 2);
  Serial.print(F(", G=")); Serial.print(ref[1], 2);
  Serial.print(F(", B=")); Serial.println(ref[2], 2);
}

// Take a reference reading and store it.
void captureReference(bool white) {
  display.clearDisplay();
  display.setTextSize(1);
  display.setCursor(0, 0);
  if (white) display.println(F("White ref: on PTFE"));
  else display.println(F("Dark ref: on velvet"));
  display.setCursor(0, 10);
  display.println(F("SW1: measure"));
  display.setCursor(0, 20);
  display.println(F("SW2: cancel"));
  display.display();

  while (digitalRead(SW1_PIN) == LOW || digitalRead(SW2_PIN) == LOW);
  delay(50);
  while (true) {
    if (digitalRead(SW2_PIN) == LOW) {
      beep(50);
      while (digitalRead(SW2_PIN) == LOW);
      return;
    }
    if (digitalRead(SW1_PIN) == LOW) break;
  }

  beep(100);
  delay(2000);

  float mean[3], sd[3];
  acquire(mean, sd);

  float* ref = white ? whiteRef : darkRef;
  ref[0] = mean[1];
  ref[1] = mean[2];
  ref[2] = mean[0];
  if (white) {
    EEPROM.put(EE_WHITE_LOC, whiteRef);
    EEPROM.put(EE_WHITE_MAGIC_LOC, (uint16_t)EE_REF_MAGIC);
    whiteStored = true;
  } else {
    EEPROM.put(EE_DARK_LOC, darkRef);
    EEPROM.put(EE_DARK_MAGIC_LOC, (uint16_t)EE_REF_MAGIC);
    darkStored = true;
  }
  printReferenceSerial(white);

  display.clearDisplay();
  display.setTextSize(1);
  display.setCursor(0, 0);
  if (white) display.print(F("White ref saved"));
  else display.print(F("Dark ref saved"));
  display.setCursor(0, 10);
  display.print(F("R:")); display.print(ref[0], 0);
  display.print(F(" G:")); display.print(ref[1], 0);
  display.setCursor(0, 20);
  display.print(F("B:")); display.print(ref[2], 0);
  display.print(F(" SD:")); display.print(maxOf3(sd[0], sd[1], sd[2]), 1);
  display.display();
  beep(200);
  delay(2000);
}

// Menu: white reference, dark reference, exit. SW2 moves on, SW1 selects.
void referenceMenu() {
  enum MenuItem { WHITE_REF, DARK_REF, EXIT, MENU_COUNT } menu = WHITE_REF;

  while (digitalRead(SW1_PIN) == LOW || digitalRead(SW2_PIN) == LOW);

  while (true) {
    display.clearDisplay();
    display.setTextSize(1);
    display.setCursor(0, 0);
    if (menu == WHITE_REF) display.println(F("> White reference"));
    else if (menu == DARK_REF) display.println(F("> Dark reference"));
    else display.println(F("> Exit"));
    if (menu != EXIT) {
      display.setCursor(0, 10);
      if ((menu == WHITE_REF) ? whiteStored : darkStored) display.println(F("  stored"));
      else display.println(F("  not stored"));
    }
    display.setCursor(0, 22);
    display.println(F("SW2 next  SW1 select"));
    display.display();

    if (digitalRead(SW2_PIN) == LOW) {
      menu = static_cast<MenuItem>((menu + 1) % MENU_COUNT);
      beep(100);
      while (digitalRead(SW2_PIN) == LOW);
    }

    if (digitalRead(SW1_PIN) == LOW) {
      beep(50);
      while (digitalRead(SW1_PIN) == LOW);
      if (menu == EXIT) return;
      captureReference(menu == WHITE_REF);
      menu = static_cast<MenuItem>(menu + 1);
    }
  }
}

// Start screen.
void showStartScreen() {
  display.clearDisplay();
  display.setTextSize(1);
  display.setTextColor(SSD1306_WHITE);
  display.setCursor(0, 0);
  display.println(F("OpenTone v1.0"));
  display.setCursor(0, 10);
  display.println(F("SW1: take a reading"));
  display.setCursor(0, 20);
  if (whiteStored && darkStored) display.println(F("Hold SW2: references"));
  else display.println(F("No refs: hold SW2"));
  display.display();
}

// Number of characters that print(v, 1) writes
uint8_t printedLength1(float v) {
  uint8_t n = 2;
  if (v < 0) { n++; v = -v; }
  unsigned long ip = (unsigned long)(v + 0.05);
  do { n++; ip /= 10; } while (ip);
  return n;
}

// Result screen: the R, G, B counts on the left; on the right the largest SD
// ("!" above 4 counts), ITA in large type and its category.
void drawResultScreen() {
  display.clearDisplay();
  display.setTextSize(1);
  display.setCursor(0, 0);
  display.print(F("R:")); display.print(lastR, 0);
  display.setCursor(0, 12);
  display.print(F("G:")); display.print(lastG, 0);
  display.setCursor(0, 24);
  display.print(F("B:")); display.print(lastB, 0);
  display.drawFastVLine(40, 0, SCREEN_HEIGHT, SSD1306_WHITE);

  bool flag = lastSdMax > SD_FLAG_COUNTS;
  uint8_t len = 3 + printedLength1(lastSdMax) + (flag ? 1 : 0);
  display.setCursor(SCREEN_WIDTH - 6 * len, 0);
  display.print(F("SD "));
  display.print(lastSdMax, 1);
  if (flag) display.print('!');

  display.setCursor(45, 0);
  display.print(F("ITA"));
  display.setTextSize(2);
  display.setCursor(45, 9);
  if (lastHasIta) {
    display.print(lastIta, 1);
    display.write((uint8_t)0xF8);       // degree sign
    display.setTextSize(1);
    display.setCursor(45, 24);
    printCategory(lastIta);
  } else {
    display.print(F("--"));
    display.setTextSize(1);
    display.setCursor(45, 24);
    display.print(F("take refs"));
  }
  display.display();
}

// Send a reading over the serial port.
void printResultSerial(float r, float g, float b, float sdR, float sdG, float sdB) {
  Serial.print(F("ADC_R=")); Serial.print(r, 2); Serial.print(F(", "));
  Serial.print(F("ADC_G=")); Serial.print(g, 2); Serial.print(F(", "));
  Serial.print(F("ADC_B=")); Serial.print(b, 2); Serial.print(F(", "));
  Serial.print(F("SD_R=")); Serial.print(sdR, 3); Serial.print(F(", "));
  Serial.print(F("SD_G=")); Serial.print(sdG, 3); Serial.print(F(", "));
  Serial.print(F("SD_B=")); Serial.print(sdB, 3); Serial.print(F(", "));
  Serial.print(F("SCALE_R=1.000, SCALE_G=1.000, SCALE_B=1.000, "));
  if (lastHasIta) {
    Serial.print(F("ITA="));
    Serial.println(lastIta, 2);
  } else {
    Serial.println(F("ITA=NA"));
  }
}

// Main loop: SW1 takes a reading; holding SW2 for 1 s opens the menu.
void runStandalone() {
  showStartScreen();
  while (true) {
    if (digitalRead(SW2_PIN) == LOW) {
      delay(1000);
      if (digitalRead(SW2_PIN) == LOW) {
        beep(100);
        referenceMenu();
        showStartScreen();
      }
      continue;
    }

    if (digitalRead(SW1_PIN) == LOW) {
      beep(100);
      Serial.println(F("Measurement starting in 2 seconds..."));
      delay(2000);

      float mean[3];
      float sd[3];
      acquire(mean, sd);

      // the arrays hold blue, red, green
      lastR = mean[1]; lastG = mean[2]; lastB = mean[0];
      lastSdMax = maxOf3(sd[1], sd[2], sd[0]);
      lastHasIta = computeITA(lastR, lastG, lastB, &lastIta);

      drawResultScreen();
      printResultSerial(mean[1], mean[2], mean[0], sd[1], sd[2], sd[0]);

      while (digitalRead(SW1_PIN) == LOW);
      delay(50);
    }
  }
}

void setup() {
  // 115200 baud does not work with the 8 MHz internal clock
  Serial.begin(250000);
  Serial.println(F("OPENTONE_V1.0,mains-sync,N=50,window=100ms,reps=5"));
  Serial.println(F("ADC_R,ADC_G,ADC_B,SD_R,SD_G,SD_B,SCALE_R,SCALE_G,SCALE_B,ITA"));

  pinMode(SW1_PIN, INPUT_PULLUP);
  pinMode(SW2_PIN, INPUT_PULLUP);
  pinMode(BUZZ_PIN, OUTPUT);
  pinMode(DAC_SHDN, OUTPUT);
  digitalWrite(DAC_SHDN, HIGH);

  pinMode(ADC_CS_PIN, OUTPUT);
  digitalWrite(ADC_CS_PIN, HIGH);
  SPI.begin();
  Wire.begin();
  delay(500);

  if (!display.begin(SSD1306_SWITCHCAPVCC, 0x3C, true, true)) {
    for (;;);
  }
  display.clearDisplay();
  display.setTextColor(SSD1306_WHITE);
  display.setTextSize(1);
  display.cp437(true);
  display.display();

  // keeps the padding in the program
  volatile uint8_t pageFillKeep = pgm_read_byte(&PAGE_FILL[0]);
  (void)pageFillKeep;

  loadReferences();
  printReferenceSerial(true);
  printReferenceSerial(false);
  Serial.println(F("Press SW1 to take measurement."));

  runStandalone();
}

void loop() {
  // not used
}
