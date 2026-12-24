int potPin = A0;     // Potentiometer
int batPin = A1;     // Battery voltage divider (20k and 10k)
int pwmPin = 9;      // MOSFET Gate

int currentPWM = 0;  // Actual speed sent to motor (0 to 255)
int targetPWM  = 0;  // Desired speed from potentiometer
bool lowBattery = false;


void setup() {
  pinMode(pwmPin, OUTPUT);
  Serial.begin(9600);

}

void loop() {
  // 1. Read battery voltage (x3 because of the 20k and 10k in series)
  float batteryVoltage = (analogRead(batPin) / 1023.0) * 5.0 * 3.0;

  // 2. Low-battery cutoff (stops at 9.9V, restarts above 10.5V)
  if (batteryVoltage <= 9.9) {
    lowBattery = true;
  } else if (batteryVoltage >= 10.5) {
    lowBattery = false;
  }

  // 3. making motor run at desired speed
  if (lowBattery==true) {
    targetPWM  = 0;
    currentPWM = 0;  // Immediate safety stop
  } else {
    int potValue = analogRead(potPin);
    targetPWM = map(potValue, 0, 1023, 0, 255);
    if (targetPWM < 10) targetPWM = 0;  // Clean stop near zero
  }

  // 4. Smooth ramp (Soft Start & Soft Stop)
  if (currentPWM < targetPWM) {
    currentPWM = currentPWM + 2;
    if (currentPWM > targetPWM) currentPWM = targetPWM;
  } 
  else if (currentPWM > targetPWM) {
    currentPWM = currentPWM - 2;
    if (currentPWM < targetPWM) currentPWM = targetPWM;
  }

  // 5. Send PWM signal to MOSFET
  analogWrite(pwmPin, currentPWM);

  // 6. Print Duty Cycle and Battery Voltage on Serial Monitor
  float dutyCycle = (currentPWM / 255.0) * 100.0;
  Serial.print("Duty Cycle: ");
  Serial.print(dutyCycle);
  Serial.print("% | Battery: ");
  Serial.print(batteryVoltage);
  Serial.println("V");

  if (lowBattery==true) {
    Serial.println("LOW BATTERY CUTOFF ACTIVE!");
  }

  delay(25);  // Small pause to make the speed ramp smooth 
}


