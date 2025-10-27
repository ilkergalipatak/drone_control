// Arduino Drone Motor Control via HM-10 Bluetooth
// HM-10 TXD -> Arduino Pin 10 (RX)
// HM-10 RXD -> Arduino Pin 11 (TX)
#include <SoftwareSerial.h>
#include <Servo.h>

SoftwareSerial BTSerial(10, 11);
Servo motor1, motor2, motor3, motor4;

String buffer = "";
float pitch = 0, roll = 0;

void setup() {
  Serial.begin(9600);
  BTSerial.begin(9600);
  
  motor1.attach(3);
  motor2.attach(5);
  motor3.attach(6);
  motor4.attach(9);
  
  motor1.writeMicroseconds(1000);
  motor2.writeMicroseconds(1000);
  motor3.writeMicroseconds(1000);
  motor4.writeMicroseconds(1000);
  delay(2000);
}

void loop() {
  while (BTSerial.available()) {
    char c = BTSerial.read();
    if (c == '\n') {
      parseData();
      buffer = "";
    } else {
      buffer += c;
    }
  }
  
  controlMotors();
  delay(20);
}

void parseData() {
  int commaIndex = buffer.indexOf(',');
  if (commaIndex > 0) {
    pitch = buffer.substring(0, commaIndex).toFloat();
    roll = buffer.substring(commaIndex + 1).toFloat();
    Serial.print("Pitch: "); Serial.print(pitch);
    Serial.print(" Roll: "); Serial.println(roll);
  }
}

void controlMotors() {
  int baseSpeed = 1200;
  int pitchAdjust = pitch * 100;
  int rollAdjust = roll * 100;
  
  motor1.writeMicroseconds(constrain(baseSpeed + pitchAdjust + rollAdjust, 1000, 2000));
  motor2.writeMicroseconds(constrain(baseSpeed + pitchAdjust - rollAdjust, 1000, 2000));
  motor3.writeMicroseconds(constrain(baseSpeed - pitchAdjust + rollAdjust, 1000, 2000));
  motor4.writeMicroseconds(constrain(baseSpeed - pitchAdjust - rollAdjust, 1000, 2000));
}
