// --- ULTRASONIC PINS ---
const int trigPin = 12;
const int echoPin = 13;

// --- VARIABLES ---
long duration;
int distance;

void setup() {
  Serial.begin(115200);
  
  // Set pin modes
  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);
  
  Serial.println("Ultrasonic Sensor Test Started...");
}

void loop() {
  // 1. Clear the trigPin by setting it LOW for 2 microseconds
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);

  // 2. Set the trigPin HIGH for 10 microseconds to send the pulse
  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  // 3. Read the echoPin. pulseIn returns the time in microseconds
  // The timeout is set to 30000us (30ms) to prevent the code from freezing if no object is detected
  duration = pulseIn(echoPin, HIGH, 30000);

  // 4. Calculate distance in cm
  // Speed of sound is ~343m/s or 0.0343 cm/us. 
  // We divide by 2 because the sound travels there and back.
  distance = duration * 0.0343 / 2;

  // 5. Print the result
  if (duration == 0) {
    Serial.println("Out of range or no object detected.");
  } else {
    Serial.print("Distance: ");
    Serial.print(distance);
    Serial.println(" cm");
  }

  // Wait a bit before the next reading
  delay(500); 
}
