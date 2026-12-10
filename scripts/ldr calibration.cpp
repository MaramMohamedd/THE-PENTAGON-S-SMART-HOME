// trying both light , dark situations while Writing and observing the LDR value
//after calibration :
// dark = below 100 
// light = above 3000
const int ldrPin = 34; 

void setup() {
  Serial.begin(115200);
  delay(1000);
  Serial.println("LDR Calibration Tool");
  Serial.println("---------------------");
}

void loop() {
  int ldrValue = analogRead(ldrPin);
  
  Serial.print("Current LDR Reading: ");
  Serial.println(ldrValue);
  
  delay(500); // Read twice a second
}
