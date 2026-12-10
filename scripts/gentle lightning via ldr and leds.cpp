const int ldrPin = 34;  // LDR connected to GPIO 34
const int ledPin = 12;  // LED connected to GPIO 12

// Variables to store sensor and LED values
int ldrValue = 0;
int ledBrightness = 0;

// Adjust these thresholds to match your room's lighting!
// Read your Serial Monitor to see the LDR values in bright vs dark.
const int darkThreshold = 2000;  // When it gets darker than this, LED turns ON
const int brightThreshold = 3000; // When it gets brighter than this, LED turns OFF

void setup() {
  Serial.begin(115200);
  
  // GPIO 34 is input-only, so no pinMode needed, but it's good practice
  pinMode(ldrPin, INPUT); 
  
  // Set LED pin as output
  pinMode(ledPin, OUTPUT);
  
  Serial.println("LDR and Gentle LED Test Started...");
}

void loop() {
  // 1. Read the LDR value (ESP32 ADC is 12-bit, so values range from 0 to 4095)
  ldrValue = analogRead(ldrPin);

  // 2. Determine target brightness based on light level
  // If it's dark, we want the LED ON (255). If it's bright, we want it OFF (0).
  int targetBrightness = 0;
  
  if (ldrValue < darkThreshold) {
    targetBrightness = 255; // Full brightness
  } 
  else if (ldrValue > brightThreshold) {
    targetBrightness = 0;   // Turn off
  } 
  else {
    // This is the "twilight" zone between thresholds.
    // We map the LDR value to the LED brightness for a smooth transition.
    // When LDR is at darkThreshold, LED is 255. When at brightThreshold, LED is 0.
    targetBrightness = map(ldrValue, darkThreshold, brightThreshold, 255, 0);
  }

  // 3. Gently fade the LED to the target brightness
  // We step by 1 to make it smooth. If we jumped straight to targetBrightness, it would be a harsh flash.
  if (ledBrightness < targetBrightness) {
    ledBrightness++; // Increase brightness slowly
  } else if (ledBrightness > targetBrightness) {
    ledBrightness--; // Decrease brightness slowly
  }

  // 4. Write the new brightness to the LED
  analogWrite(ledPin, ledBrightness);

  // 5. Print values for debugging
  Serial.print("LDR: ");
  Serial.print(ldrValue);
  Serial.print(" | Target: ");
  Serial.print(targetBrightness);
  Serial.print(" | Actual LED: ");
  Serial.println(ledBrightness);

  // Delay controls how fast the "gentle" fade happens.
  // 5ms means it takes about 1.2 seconds to go from 0 to 255.
  delay(5); 
}
