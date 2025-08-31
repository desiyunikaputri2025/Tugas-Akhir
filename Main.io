#include <Esp32WifiManager.h>
#include <Adafruit_Sensor.h>
#include "secret.h"
#include <WiFiClientSecure.h>
#include <PubSubClient.h>
#include <ArduinoJSON.h>
#include "Wifi.h"

#include <MQ135.h>
#include "DHT.h"
#define DHT_PIN 2 // Sensor DHT11 dihubungkan dengan pin 4 ESP32
#define DHTTYPE DHT11 //menentukan tipe DHT yang digunakan selain DHT11
ada juga DHT22
MQ135 gasSensor = MQ135(34); // Inisialisasi objek MQ135 dengan pin ADC
A0
DHT dht(DHT_PIN, DHTTYPE);

#define TZ_INFO "PST8PDT" //menentukan data waktu sesuai wilayah negara

// The MQTT topics that this device should publish/subscribe
#define AWS_IOT_PUBLISH_TOPIC "esp32/pub"
#define AWS_IOT_SUBSCRIBE_TOPIC "esp32/sub"
const int SoilSensor = 32;//pin sensor soil dihubungkan pin 35 ESP32

WiFiClientSecure net = WiFiClientSecure();
PubSubClient client(net);
void connectAWS()
{
WiFi.mode(WIFI_STA);
WiFi.begin(WIFI_SSID, WIFI_PASSWORD);
Serial.println("Connecting to Wi-Fi");
while (WiFi.status() != WL_CONNECTED){
delay(500);
Serial.print(".");
}

// Configure WiFiClientSecure to use the AWS IoT device credentials
net.setCACert(AWS_CERT_CA);
net.setCertificate(AWS_CERT_CRT);
net.setPrivateKey(AWS_CERT_PRIVATE);

// Connect to the MQTT broker on the AWS endpoint we defined earlier
client.setServer(AWS_IOT_ENDPOINT, 8883);
// Create a message handler
client.setCallback(messageHandler);
Serial.print("Connecting to AWS IOT");
while (!client.connect(THINGNAME)) {
Serial.print(".");
delay(100);
}
if(!client.connected()){
Serial.println("AWS IoT Timeout!");
return;
}

// Subscribe to a topic
client.subscribe(AWS_IOT_SUBSCRIBE_TOPIC);
Serial.println("AWS IoT Connected!");
}

int t;
int h;
float kelembabanTanah;
float ppm;
String IPAddress;
void publishMessage()
{
StaticJSONDocument<200> doc;
doc["Device_ID"] = "perangkat1";
doc["DHT11_TEMPT"] = t;
doc["DHT11_HUMI"] = h;
doc["Soil_Moisture"] = kelembabanTanah;
doc["Gas_Quality"] = ppm;
char JSONBuffer[512];
serializeJSON(doc, JSONBuffer); // print to client
client.publish(AWS_IOT_PUBLISH_TOPIC, JSONBuffer);
}
void messageHandler(char* topic, byte* payload, unsigned int length) {
Serial.println("incoming: ");
Serial.println(topic);
StaticJSONDocument<200> doc;
deserializeJSON(doc, payload);
const char* message = doc["message"];
Serial.println(message);
}
void setup() {
Serial.begin(9600);
dht.begin();
connectAWS();
}
void loop() {
yield();
// read humidity
h = dht.readHumidity(); //syntax untuk membaca humidity pada sensor
DHT11
// Read temperature as Celsius (the default)
t = dht.readTemperature();//syntax untuk membaca humidity pada sensor
DHT11
//syntax untuk perhitungan soilmoisture berdasarkan

https://www.arduinoindonesia.id/2020/09/cara-mengakses-dan-pemrograman-
soil.html

float hasilPembacaan = analogRead(SoilSensor);
kelembabanTanah = (100 - ((hasilPembacaan / 4095.00) * 100)); //rumus
diganti dari 1023 menjadi 4095 karena esp32 memiliki nilai analog maksimal

4095 https://www.arduino.biz.id/2022/06/esp32-adc-membaca-nilai-analog-
dengan.html

//(100 - ((hasilPembacaan / 1023.00) * 100))
ppm = gasSensor.getPPM();
if (isnan(h) || isnan(t) ) // Check if any reads failed and exit early
(to try again).
{
Serial.println(F("Failed to read from DHT sensor!"));
return;
}
Serial.print(F("DHT11_TEMPT: "));
Serial.println(t);
Serial.print(F("°C DHT11_HUMI: "));
Serial.println(h);
Serial.print("% Soil_Moisture: ");
Serial.println(kelembabanTanah);
Serial.print("% Gas_Quality: ");
Serial.print(ppm);
Serial.println();
Serial.println("Connection established!");
Serial.print("IP address: ");
Serial.println(WiFi.localIP());
IPAddress = WiFi.localIP().toString();

//data dikirimkan per 10detik
Serial.println("Wait 10s");
delay(10000);
publishMessage();
client.loop();
delay(1000);
}