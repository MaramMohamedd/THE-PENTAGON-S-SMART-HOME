#include <ESP32Servo.h>

// --- SERVO PINS ---
const int servo1Pin = 14;
const int servo2Pin = 27;

// Create servo objects
Servo servo1;
Servo servo2;

void setup() {
  Serial.begin(115200);
  
  // Allow allocation of all timers (helps prevent PWM conflicts)
  ESP32PWM::allocateTimer(0);
  ESP32PWM::allocateTimer(1);
  ESP32PWM::allocateTimer(2);
  ESP32PWM::allocateTimer(3);

  // Standard 50Hz servo frequency
  servo1.setPeriodHertz(50); 
  servo2.setPeriodHertz(50); 

  // Attach the servos (min pulse width, max pulse width)
  servo1.attach(servo1Pin, 500, 2400);
  servo2.attach(servo2Pin, 500, 2400);
  
  Serial.println("Servo Test Started...");
  delay(1000);
}

void loop() {
  // 1. Test Servo 1 (Sweep from 0 to 180 degrees)
  Serial.println("Testing Servo 1 (Pin 14)...");
  for (int pos = 0; pos <= 180; pos += 1) {
    servo1.write(pos);
    delay(15); // Wait for the servo to reach the position
  }
  for (int pos = 180; pos >= 0; pos -= 1) {
    servo1.write(pos);
    delay(15);
  }
  delay(1000); // Pause

  // 2. Test Servo 2 (Sweep from 0 to 180 degrees)
  Serial.println("Testing Servo 2 (Pin 27)...");
  for (int pos = 0; pos <= 180; pos += 1) {
    servo2.write(pos);
    delay(15);
  }
  for (int pos = 180; pos >= 0; pos -= 1) {
    servo2.write(pos);
    delay(15);
  }
  delay(1000);

  // 3. Test Both Together
  Serial.println("Testing BOTH servos...");
  for (int pos = 0; pos <= 180; pos += 1) {
    servo1.write(pos);
    servo2.write(pos);
    delay(15);
  }
  for (int pos = 180; pos >= 0; pos -= 1) {
    servo1.write(pos);
    servo2.write(pos);
    delay(15);
  }
  delay(2000); // Wait 2 seconds before repeating
}
