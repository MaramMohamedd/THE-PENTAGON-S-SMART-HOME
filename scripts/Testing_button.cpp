const int buttonPin = 21; // Change this if you use a different pin

int buttonState = HIGH;        // Current reading from the pin
int lastButtonState = HIGH;    // Previous reading
unsigned long lastDebounceTime = 0;  // The last time the output pin was toggled
unsigned long debounceDelay = 50;    // 50ms debounce time

void setup() {
  Serial.begin(115200);
  
  // Using INPUT_PULLUP means we wire the button to GND. 
  // If you used Method A (External 10k resistor to GND), change this to just INPUT.
  pinMode(buttonPin, INPUT_PULLUP); 
  
  Serial.println("Button test started. Press the button!");
}

void loop() {
  // Read the current state of the button
  int reading = digitalRead(buttonPin);

  // If the switch changed, due to noise or pressing:
  if (reading != lastButtonState) {
    lastDebounceTime = millis(); // reset the debouncing timer
  }

  // Whatever the reading is at, it's been there for longer than the debounce
  // delay, so take it as the actual current state:
  if ((millis() - lastDebounceTime) > debounceDelay) {
    
    // If the button state has changed:
    if (reading != buttonState) {
      buttonState = reading;

      // Only print when the button is pressed (LOW) 
      // Because we are using INPUT_PULLUP
      if (buttonState == LOW) {
        Serial.println("Button PRESSED!");
      } else {
        Serial.println("Button RELEASED!");
      }
    }
  }

  // Save the reading. Next time through the loop, it'll be the lastButtonState:
  lastButtonState = reading;
}
