
#include <Arduino.h>

#define RXD2 16
#define TXD2 17

HardwareSerial FPGA(2);

void setup() {
    // ESP32 to computer
    Serial.begin(115200);

    // ESP32 to FPGA
    FPGA.begin(9600, SERIAL_8N1, RXD2, TXD2);

    Serial.println("FPGA UART Echo Test");
    Serial.println("Enter a message:");
}

void loop() {
    // Send computer message to FPGA
    if (Serial.available()) {
        String message = Serial.readStringUntil('\n');

        message.trim();

        if (message.length() > 0) {
            Serial.print("Sent: ");
            Serial.println(message);

            FPGA.println(message);

            Serial.print("Received: ");
        }
    }

    // Receive echoed message from FPGA
    while (FPGA.available()) {
        char received = FPGA.read();
        Serial.write(received);
    }
}
