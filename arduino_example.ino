// Arduino Gyro Sensor (MPU6050) + HM-10 Bluetooth Example
// HM-10 TXD -> Arduino Pin 10 (RX)
// HM-10 RXD -> Arduino Pin 11 (TX)
#include <Wire.h>
#include <SoftwareSerial.h>

SoftwareSerial BTSerial(10, 11); // RX=10, TX=11
const int MPU = 0x68;
int16_t AcX, AcY;

void setup() {
  Serial.begin(9600);   // Debug
  BTSerial.begin(9600); // HM-10
  Wire.begin();
  Wire.beginTransmission(MPU);
  Wire.write(0x6B);
  Wire.write(0);
  Wire.endTransmission(true);
  delay(100);
}

void loop() {
  Wire.beginTransmission(MPU);
  Wire.write(0x3B);
  Wire.endTransmission(false);
  Wire.requestFrom(MPU, 4, true);
  
  AcX = Wire.read() << 8 | Wire.read();
  AcY = Wire.read() << 8 | Wire.read();
  
  float x = AcX / 16384.0;
  float y = AcY / 16384.0;
  
  BTSerial.print(x, 2);
  BTSerial.print(",");
  BTSerial.println(y, 2);
  
  Serial.print(x, 2);
  Serial.print(",");
  Serial.println(y, 2);
  
  delay(100);
}
