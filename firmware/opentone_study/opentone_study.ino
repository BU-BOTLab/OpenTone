// OpenTone firmware of the validation study
//
// Takes a reading when SW1 is pressed and sends it over the serial port.
// A reading is the mean of 5 cycles. In each cycle every channel is averaged
// over 50 scans, 2 ms apart, with the LED on and then with the LED off. The
// value of a cycle is the LED-on average minus the LED-off average, times
// the channel scale.
//
// Serial line of a reading:
//   ADC_R=, ADC_G=, ADC_B=, SD_R=, SD_G=, SD_B=,
//   SCALE_R=, SCALE_G=, SCALE_B=, ITA=NA
// ITA is not computed on the device.

#include <SPI.h>
#include <Wire.h>
#include <EEPROM.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>
#include "MCP320x.h"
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

#define EE_MAGIC 0x5791
#define EE_RED_CAL_LOC    2
#define EE_GREEN_CAL_LOC  4
#define EE_BLUE_CAL_LOC   6

// Measurement settings
#define DAC_HIGH 2000            // LED drive level
#define SETTLE_MS 250            // wait after switching the LED
#define NUM_REPEATS 5            // cycles per reading
#define SAMPLES_PER_STATE 50     // scans per LED state
#define MAINS_CYCLES 6           // mains cycles per LED state
#define MAINS_PERIOD_US 16667UL  // 60 Hz; 100 ms is also five cycles of 50 Hz
#define STARTUP_WAIT 5000        // ms after power-on in which a button opens the scale menu

// Time between scans: 6 x 16667 / 50 = 2000 us
#define STATE_WINDOW_US (MAINS_CYCLES * MAINS_PERIOD_US)
#define SAMPLE_SPACING_US (STATE_WINDOW_US / SAMPLES_PER_STATE)

float redScale = 1.0, greenScale = 1.0, blueScale = 1.0;
uint16_t redIs = 1000, greenIs = 1000, blueIs = 1000;

MCP320x adc(ADC_CS_PIN);
MCP4922 dac(DAC_SDI, DAC_SCK, DAC_CS, DAC_LDAC);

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
    sum0 += adc.readChannel(0);   // blue
    sum1 += adc.readChannel(1);   // red
    sum2 += adc.readChannel(2);   // green
    tNext += SAMPLE_SPACING_US;
  }

  avg[0] = sum0 / (double)SAMPLES_PER_STATE;
  avg[1] = sum1 / (double)SAMPLES_PER_STATE;
  avg[2] = sum2 / (double)SAMPLES_PER_STATE;
}

// One cycle: LED-on average minus LED-off average, times the channel scale.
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

  net[0] = (onAvg[0] - offAvg[0]) * blueScale;
  net[1] = (onAvg[1] - offAvg[1]) * redScale;
  net[2] = (onAvg[2] - offAvg[2]) * greenScale;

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

// Set the scale of one channel with the two buttons.
void adjustChannel(uint16_t* isValue, float* scale, const char* label) {
  uint16_t hold_time = 0;
  const uint16_t interval = 200;
  while (true) {
    *scale = *isValue / 1000.0;
    display.clearDisplay();
    display.setTextSize(1);
    display.setCursor(0, 0);
    display.print(F("Adjust ")); display.print(label); display.println(F(" scale"));
    display.setCursor(0, 8);
    display.print(F("Scale: ")); display.println(*scale, 3);
    display.display();

    uint8_t sw1 = digitalRead(SW1_PIN);
    uint8_t sw2 = digitalRead(SW2_PIN);

    if (sw1 == LOW && sw2 == LOW) {
      beep(100);
      while (digitalRead(SW1_PIN) == LOW || digitalRead(SW2_PIN) == LOW);
      return;
    }

    int step = 1;
    if (hold_time > 3000) step = 100;
    else if (hold_time > 2000) step = 25;
    else if (hold_time > 1000) step = 10;

    if (sw1 == LOW) {
      (*isValue) += step;
      beep(10);
      hold_time += interval;
    } else if (sw2 == LOW) {
      if (*isValue > step) (*isValue) -= step;
      else *isValue = 1;
      beep(10);
      hold_time += interval;
    } else {
      hold_time = 0;
    }

    delay(interval);
  }
}

// Scale menu. The scales are stored in EEPROM.
void adjustScale() {
  enum MenuItem { RED, GREEN, BLUE, RESET, SAVE_EXIT } menu = RED;

  uint16_t* isArr[] = {&redIs, &greenIs, &blueIs};
  float* scaleArr[] = {&redScale, &greenScale, &blueScale};
  const char* labels[] = {"Red", "Green", "Blue"};

  while (true) {
    display.clearDisplay();
    display.setTextSize(1);
    display.setCursor(0, 0);

    switch (menu) {
      case RED:
      case GREEN:
      case BLUE:
        display.print(F("> ")); display.print(labels[menu]); display.println(F(" Calibration"));
        break;
      case RESET:
        display.println(F("> Reset All Scales"));
        break;
      case SAVE_EXIT:
        display.println(F("> Save & Exit"));
        break;
    }
    display.display();

    uint8_t sw1 = digitalRead(SW1_PIN);
    uint8_t sw2 = digitalRead(SW2_PIN);

    if (sw2 == LOW) {
      menu = static_cast<MenuItem>((menu + 1) % 5);
      beep(100);
      while (digitalRead(SW2_PIN) == LOW);
    }

    if (sw1 == LOW) {
      beep(50);
      while (digitalRead(SW1_PIN) == LOW);

      if (menu <= BLUE) {
        adjustChannel(isArr[menu], scaleArr[menu], labels[menu]);

      } else if (menu == RESET) {
        redIs = greenIs = blueIs = 1000;
        redScale = greenScale = blueScale = 1.0;

        EEPROM.put(EE_RED_CAL_LOC, redIs);
        EEPROM.put(EE_GREEN_CAL_LOC, greenIs);
        EEPROM.put(EE_BLUE_CAL_LOC, blueIs);

        display.clearDisplay();
        display.setCursor(0, 10);
        display.println(F("All scales reset!"));
        display.display();
        beep(200);
        delay(1000);

      } else if (menu == SAVE_EXIT) {
        EEPROM.put(0, EE_MAGIC);
        EEPROM.put(EE_RED_CAL_LOC, redIs);
        EEPROM.put(EE_GREEN_CAL_LOC, greenIs);
        EEPROM.put(EE_BLUE_CAL_LOC, blueIs);

        display.setCursor(0, 24);
        display.println(F("Saved!"));
        display.display();
        delay(1000);
        return;
      }
    }
  }
}

// Start-up screen.
void showVersionScreen() {
  display.clearDisplay();
  display.setTextSize(1);
  display.setTextColor(SSD1306_WHITE);
  display.setCursor(0, 0);
  display.println(F("OpenTone study"));
  display.setCursor(0, 10);
  display.println(F("mains-sync 50/100ms"));
  display.display();
  Serial.println(F("Press SW1 to take measurement."));
}

// Show the number of the cycle that is running.
void showCountdown(uint8_t count) {
  display.clearDisplay();
  display.setTextSize(2);
  display.setCursor(0, 12);
  display.print(F("Reading "));
  display.print(count);
  display.display();
}

// Show a reading on the display and send it over the serial port.
void showResult(float r, float g, float b, float sdR, float sdG, float sdB) {
  display.clearDisplay();
  display.setTextSize(1);
  display.setCursor(0, 0);
  display.print(F("R:")); display.print(r, 0);
  display.setCursor(43, 0);
  display.print(F("S:")); display.print(redScale, 2);

  display.setCursor(0, 10);
  display.print(F("G:")); display.print(g, 0);
  display.setCursor(43, 10);
  display.print(F("S:")); display.print(greenScale, 2);

  display.setCursor(0, 20);
  display.print(F("B:")); display.print(b, 0);
  display.setCursor(43, 20);
  display.print(F("S:")); display.print(blueScale, 2);

  // largest of the three SDs
  float sdMax = sdR;
  if (sdG > sdMax) sdMax = sdG;
  if (sdB > sdMax) sdMax = sdB;

  display.setCursor(86, 0);
  display.print(F("SD:"));
  display.setCursor(86, 10);
  display.print(sdMax, 1);
  display.setCursor(86, 20);
  display.print(F("ITA:GUI"));

  display.display();

  Serial.print(F("ADC_R=")); Serial.print(r, 2); Serial.print(F(", "));
  Serial.print(F("ADC_G=")); Serial.print(g, 2); Serial.print(F(", "));
  Serial.print(F("ADC_B=")); Serial.print(b, 2); Serial.print(F(", "));
  Serial.print(F("SD_R=")); Serial.print(sdR, 3); Serial.print(F(", "));
  Serial.print(F("SD_G=")); Serial.print(sdG, 3); Serial.print(F(", "));
  Serial.print(F("SD_B=")); Serial.print(sdB, 3); Serial.print(F(", "));
  Serial.print(F("SCALE_R=")); Serial.print(redScale, 3); Serial.print(F(", "));
  Serial.print(F("SCALE_G=")); Serial.print(greenScale, 3); Serial.print(F(", "));
  Serial.print(F("SCALE_B=")); Serial.print(blueScale, 3); Serial.print(F(", "));
  Serial.println(F("ITA=NA"));
}

// Main loop: SW1 takes a reading; holding SW2 for 1 s opens the scale menu.
void runStandalone() {
  while (true) {
    if (digitalRead(SW2_PIN) == LOW) {
      delay(1000);
      if (digitalRead(SW2_PIN) == LOW) {
        adjustScale();
        showVersionScreen();
        continue;
      }
    }

    showVersionScreen();
    while (digitalRead(SW1_PIN) == HIGH && digitalRead(SW2_PIN) == HIGH);
    delay(50);

    if (digitalRead(SW1_PIN) == LOW) {
      beep(100);
      Serial.println(F("Measurement starting in 2 seconds..."));
      delay(2000);

      // sums and sums of squares over the cycles, for the mean and the SD
      double sum[3] = {0, 0, 0};
      double sumSq[3] = {0, 0, 0};

      for (uint8_t i = 0; i < NUM_REPEATS; i++) {
        showCountdown(i + 1);

        float net[3];
        completeMeasurement(net);

        for (uint8_t c = 0; c < 3; c++) {
          sum[c] += net[c];
          sumSq[c] += (double)net[c] * net[c];
        }
      }

      float mean[3];
      float sd[3];
      for (uint8_t c = 0; c < 3; c++) {
        mean[c] = sum[c] / (double)NUM_REPEATS;
        double varN = (sumSq[c] - sum[c] * sum[c] / (double)NUM_REPEATS)
                      / (double)(NUM_REPEATS - 1);
        sd[c] = (varN > 0) ? sqrt(varN) : 0.0;
      }

      // the arrays hold blue, red, green
      showResult(mean[1], mean[2], mean[0], sd[1], sd[2], sd[0]);

      while (digitalRead(SW1_PIN) == LOW);
      while (digitalRead(SW1_PIN) == HIGH);
    }
  }
}

void setup() {
  // 115200 baud does not work with the 8 MHz internal clock
  Serial.begin(250000);
  Serial.println(F("OPENTONE_STUDY,mains-sync,N=50,window=100ms,reps=5"));
  Serial.println(F("ADC_R,ADC_G,ADC_B,SD_R,SD_G,SD_B,SCALE_R,SCALE_G,SCALE_B,ITA"));

  pinMode(SW1_PIN, INPUT_PULLUP);
  pinMode(SW2_PIN, INPUT_PULLUP);
  pinMode(BUZZ_PIN, OUTPUT);
  pinMode(DAC_SHDN, OUTPUT);
  digitalWrite(DAC_SHDN, HIGH);

  SPI.begin();
  Wire.begin();
  delay(500);

  if (!display.begin(SSD1306_SWITCHCAPVCC, 0x3C, true, true)) {
    for (;;);
  }
  display.clearDisplay();
  display.setTextColor(SSD1306_WHITE);
  display.setTextSize(1);
  display.display();

  // first start: store scales of 1.000
  if (EEPROM.read(0) != (EE_MAGIC & 0xFF)) {
    redIs = greenIs = blueIs = 1000;
    EEPROM.put(0, EE_MAGIC);
    EEPROM.put(EE_RED_CAL_LOC, redIs);
    EEPROM.put(EE_GREEN_CAL_LOC, greenIs);
    EEPROM.put(EE_BLUE_CAL_LOC, blueIs);
  }
  EEPROM.get(EE_RED_CAL_LOC, redIs);
  EEPROM.get(EE_GREEN_CAL_LOC, greenIs);
  EEPROM.get(EE_BLUE_CAL_LOC, blueIs);

  redScale = redIs / 1000.0;
  greenScale = greenIs / 1000.0;
  blueScale = blueIs / 1000.0;

  // a button pressed during the start-up wait opens the scale menu
  uint32_t start = millis();
  while (millis() - start < STARTUP_WAIT) {
    if (digitalRead(SW1_PIN) == LOW || digitalRead(SW2_PIN) == LOW) {
      adjustScale();
      break;
    }
  }
  runStandalone();
}

void loop() {
  // not used
}
