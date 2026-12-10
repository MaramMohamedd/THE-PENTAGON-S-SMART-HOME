const int buzzerPin = 14; 

void setup() {
  Serial.begin(115200);
  Serial.println("Buzzer Test Started...");
  
  // 1. Test as an ACTIVE buzzer (using digitalWrite)
  Serial.println("Testing as ACTIVE buzzer (Digital HIGH/LOW)...");
  pinMode(buzzerPin, OUTPUT);
  
  digitalWrite(buzzerPin, HIGH);
  delay(1000); // Beep for 1 second
  digitalWrite(buzzerPin, LOW);
  delay(1000); // Silence for 1 second

  // 2. Test as a PASSIVE buzzer (using tone)
  Serial.println("Testing as PASSIVE buzzer (PWM Tone)...");
  
  // Play a quick siren sweep
  for (int freq = 500; freq <= 2000; freq += 100) {
    tone(buzzerPin, freq); 
    delay(50);
  }
  
  noTone(buzzerPin); // Stop the tone
  delay(1000);
  
  Serial.println("Test complete. Looping...");
}

void loop() {
  // Play a simple beep every 3 seconds
  tone(buzzerPin, 3000); // 1000 Hz tone
  delay(100);
  noTone(buzzerPin);
  delay(100); 
}
