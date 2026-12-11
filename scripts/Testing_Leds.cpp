
// Define the pins for each section
const int homeLeds[] = {17, 12};
const int roomLeds[] = {4, 16};
const int authLeds[] = {5, 19};

void setup() {
  // Set all pins as outputs
  for(int i = 0; i < 2; i++) {
    pinMode(homeLeds[i], OUTPUT);
    pinMode(roomLeds[i], OUTPUT);
    pinMode(authLeds[i], OUTPUT);
  }
}

void loop() {
  // 1. Test Home LEDs
  fadeSection(homeLeds, 2);
  delay(1000); // Pause before next section
  
  // 2. Test Room LEDs
  fadeSection(roomLeds, 2);
  delay(1000);
  
  // 3. Test Auth LEDs
  fadeSection(authLeds, 2);
  delay(1000);
}

// Helper function to fade a specific section
void fadeSection(const int pins[], int numPins) {
  // Fade in
  for (int brightness = 0; brightness <= 255; brightness += 5) {
    for (int i = 0; i < numPins; i++) {
      analogWrite(pins[i], brightness);
    }
    delay(10); // Speed of fade
  }
  // Fade out
  for (int brightness = 255; brightness >= 0; brightness -= 5) {
    for (int i = 0; i < numPins; i++) {
      analogWrite(pins[i], brightness);
    }
    delay(10);
  }
}
