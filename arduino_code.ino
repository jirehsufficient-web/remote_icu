/*
 * Remote ICU Monitor - Arduino Code
 * ESP32/ESP8266 with sensors for patient vital monitoring
 * Connected to Firebase for real-time data transmission
 *
 * Hardware Requirements:
 * - ESP32 or ESP8266 board
 * - Heart Rate Sensor (e.g., MAX30102)
 * - Temperature Sensor (e.g., DS18B20)
 * - SpO2 Sensor (integrated with heart rate sensor)
 * - Blood Pressure Sensor (optional, or manual input)
 * - Buzzer for alarms
 * - LCD Display (optional)
 */

#include <WiFi.h>
#include <Firebase_ESP_Client.h>
#include <addons/TokenHelper.h>
#include <addons/RTDBHelper.h>
#include <ArduinoJson.h>
#include <Wire.h>
#include <SPI.h>

// WiFi Configuration
const char* ssid = "YOUR_WIFI_SSID";
const char* password = "YOUR_WIFI_PASSWORD";

// Firebase Configuration
#define API_KEY "AIzaSyCYJYnB2KtILcclSzGHHlqH9w7QfmjHNKM"
#define FIREBASE_PROJECT_ID "icumonitorapp"
#define USER_EMAIL "arduino@icu.com"  // Use a dummy email for auth
#define USER_PASSWORD "password123"   // Set up auth user in Firebase

FirebaseData fbdo;
FirebaseAuth auth;
FirebaseConfig config;

// Sensor Pins (adjust according to your setup)
#define HEART_RATE_PIN 34
#define TEMP_PIN 35
#define BUZZER_PIN 12
#define LED_PIN 13

// Global Variables
float heartRate = 70.0;
float temperature = 37.0;
int spO2 = 98;
int systolicBP = 120;
int diastolicBP = 80;
int respiratoryRate = 16;
int bloodGlucose = 100;

String currentBedNumber = "BED001";
bool alarmActive = false;
unsigned long lastSendTime = 0;
const unsigned long sendInterval = 5000;  // Send every 5 seconds

// Sensor reading functions (implement based on your sensors)
float readHeartRate() {
  // Implement heart rate sensor reading
  // Return BPM value
  return 72.0 + random(-5, 5); // Simulated for demo
}

float readTemperature() {
  // Implement temperature sensor reading
  // Return Celsius value
  return 36.8 + (random(-20, 20) / 10.0); // Simulated for demo
}

int readSpO2() {
  // Implement SpO2 sensor reading
  // Return percentage
  return 97 + random(-2, 2); // Simulated for demo
}

void readBloodPressure(int& sys, int& dia) {
  // Implement blood pressure sensor reading
  // Set sys and dia values
  sys = 118 + random(-5, 5);
  dia = 78 + random(-3, 3);
}

int readRespiratoryRate() {
  // Implement respiratory rate sensor reading
  return 16 + random(-2, 2);
}

int readBloodGlucose() {
  // Implement blood glucose sensor reading
  return 95 + random(-10, 10);
}

// Update all sensor readings
void updateSensorReadings() {
  heartRate = readHeartRate();
  temperature = readTemperature();
  spO2 = readSpO2();
  readBloodPressure(systolicBP, diastolicBP);
  respiratoryRate = readRespiratoryRate();
  bloodGlucose = readBloodGlucose();
}

// API Endpoints

// Health check endpoint
void handleHealth() {
  StaticJsonDocument<200> doc;
  doc["status"] = "OK";
  doc["timestamp"] = millis();
  doc["bed"] = currentBedNumber;

  String response;
  serializeJson(doc, response);
  server.send(200, "application/json", response);
}

// Get available beds
void handleGetBeds() {
  StaticJsonDocument<200> doc;
  JsonArray beds = doc.createNestedArray("beds");
  beds.add("BED001");
  beds.add("BED002");
  beds.add("BED003");
  beds.add("BED004");
  beds.add("BED005");

  String response;
  serializeJson(doc, response);
  server.send(200, "application/json", response);
}

// Get vitals for specific bed
void handleGetVitals() {
  // Update sensor readings before sending
  updateSensorReadings();

  StaticJsonDocument<300> doc;
  doc["id"] = String("vital_") + millis();
  doc["patientId"] = "patient_" + currentBedNumber;
  doc["bedNumber"] = currentBedNumber;
  doc["heartRate"] = heartRate;
  doc["systolic"] = systolicBP;
  doc["diastolic"] = diastolicBP;
  doc["temperature"] = temperature;
  doc["spO2"] = spO2;
  doc["respiratoryRate"] = respiratoryRate;
  doc["bloodGlucose"] = bloodGlucose;
  doc["timestamp"] = millis();

  String response;
  serializeJson(doc, response);
  server.send(200, "application/json", response);
}

// Trigger alarm
void handleTriggerAlarm() {
  if (server.hasArg("plain")) {
    StaticJsonDocument<200> requestDoc;
    DeserializationError error = deserializeJson(requestDoc, server.arg("plain"));

    if (!error) {
      String bedNumber = requestDoc["bedNumber"];
      String message = requestDoc["message"];

      // Activate alarm
      alarmActive = true;
      digitalWrite(BUZZER_PIN, HIGH);
      digitalWrite(LED_PIN, HIGH);

      Serial.println("🚨 ALARM TRIGGERED for " + bedNumber + ": " + message);

      StaticJsonDocument<100> responseDoc;
      responseDoc["status"] = "alarm_triggered";
      responseDoc["bedNumber"] = bedNumber;

      String response;
      serializeJson(responseDoc, response);
      server.send(200, "application/json", response);
      return;
    }
  }

  server.send(400, "application/json", "{\"error\":\"Invalid request\"}");
}

// Clear alarm
void handleClearAlarm() {
  alarmActive = false;
  digitalWrite(BUZZER_PIN, LOW);
  digitalWrite(LED_PIN, LOW);

  Serial.println("✅ ALARM CLEARED");

  StaticJsonDocument<100> doc;
  doc["status"] = "alarm_cleared";

  String response;
  serializeJson(doc, response);
  server.send(200, "application/json", response);
}

// Handle 404
void handleNotFound() {
  server.send(404, "application/json", "{\"error\":\"Endpoint not found\"}");
}

void setup() {
  Serial.begin(115200);

  // Initialize pins
  pinMode(BUZZER_PIN, OUTPUT);
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(BUZZER_PIN, LOW);
  digitalWrite(LED_PIN, LOW);

  // Connect to WiFi
  Serial.println("Connecting to WiFi...");
  WiFi.begin(ssid, password);

  while (WiFi.status() != WL_CONNECTED) {
    delay(1000);
    Serial.println("Connecting...");
  }

  Serial.println("Connected to WiFi!");
  Serial.print("IP Address: ");
  Serial.println(WiFi.localIP());

  // Setup API endpoints
  server.on("/health", HTTP_GET, handleHealth);
  server.on("/beds", HTTP_GET, handleGetBeds);
  server.on("/vitals/" + currentBedNumber, HTTP_GET, handleGetVitals);
  server.on("/alarm", HTTP_POST, handleTriggerAlarm);
  server.on("/alarm/clear", HTTP_POST, handleClearAlarm);
  server.onNotFound(handleNotFound);

  server.begin();
  Serial.println("HTTP server started");

  // Initial sensor reading
  updateSensorReadings();
}

void loop() {
  server.handleClient();

  // Update sensor readings every 30 seconds
  static unsigned long lastReading = 0;
  if (millis() - lastReading > 30000) {
    updateSensorReadings();
    lastReading = millis();

    Serial.println("Sensor Update:");
    Serial.print("Heart Rate: "); Serial.println(heartRate);
    Serial.print("Temperature: "); Serial.println(temperature);
    Serial.print("SpO2: "); Serial.println(spO2);
    Serial.print("Blood Pressure: "); Serial.print(systolicBP); Serial.print("/"); Serial.println(diastolicBP);
  }

  // Handle alarm blinking
  if (alarmActive) {
    static unsigned long lastBlink = 0;
    if (millis() - lastBlink > 500) {
      digitalWrite(LED_PIN, !digitalRead(LED_PIN));
      lastBlink = millis();
    }
  }
}