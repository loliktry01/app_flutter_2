Here is the concise Technical Specification document for your Flutter-based MQTT Android application.

---

# Technical Specification: MQTT IoT Control & Monitoring Android App

## 1. Executive Summary & Architecture Overview

This application serves as a mobile dashboard to monitor environmental sensors (Temperature and Humidity) and control an LED actuator via an ESP32 microcontroller using the MQTT protocol.

```
[ ESP32 Microcontroller ] 
   │  ▲ (Publishes Sensor Data / Subscribes to LED Topic)
   ▼  │
[ MQTT Broker (Server) ]
   │  ▲ (Publishes LED Command / Subscribes to Sensor Topics)
   ▼  │
[ Flutter Android App ] ──► [ Local SQLite / Hive ] (Historical Dashboard)

```

---

## 2. Core Features (Fitur Utama)

* **Secure MQTT Authentication:** A login form to input custom MQTT Broker credentials (`Host`, `Port`, `Username`, `Password`).
* **Real-time Actuator Control:** A toggle switch interface that publishes payloads (`1` for ON, `0` for OFF) to the topic `polines/data/led`.
* **Live Telemetry Subscription:** Subscribes to telemetry data from ESP32:
* `polines/data/sensor/suhu` (Temperature)
* `polines/data/sensor/humidity` (Humidity)


* **Smart Environmental Recommendations:** An automated, client-side rule engine that analyzes incoming sensor data to provide actionable alerts (e.g., *"Room is too humid. Consider turning on the exhaust fan."*).
* **Historical Data Dashboard:** A persistent local repository that records incoming sensor logs, rendered via analytical charts or structured data tables.

---

## 3. Application Flow (Alur Aplikasi)

### 3.1 Connection & Initialization Flow

1. User opens the app and enters the MQTT Broker credentials into the configuration form.
2. User taps **"Connect"**.
3. The `mqtt_client` package initiates a secure TCP connection with the broker.
4. **On Success:** The app automatically subscribes to `polines/data/sensor/suhu` and `polines/data/sensor/humidity`, then routes the user to the Dashboard.
5. **On Failure:** Displays an explicit error snackbar and remains on the connection screen.

### 3.2 Data Telemetry & Analytics Flow (Inbound)

1. The ESP32 publishes sensor readings to the broker at a designated interval.
2. The app's persistent MQTT stream listener intercepts the payloads.
3. The incoming payloads are immediately processed through two parallel threads:
* **UI/Recommendation Layer:** Updates the real-time display and triggers the recommendation algorithm based on predefined thresholds.
* **Persistence Layer:** Stores the stamped payload into the local database.



### 3.3 Control Command Flow (Outbound)

1. The user interacts with the LED toggle switch on the UI.
2. The UI event triggers an MQTT publish command.
3. The app publishes an string payload (`1` or `0`) to `polines/data/led` with a Quality of Service (QoS) level of `1` to ensure delivery.
4. The ESP32 receives the payload and changes the physical state of the GPIO pin.

---

## 4. Database Schema (Database Lokal)

To ensure high performance and lightweight operations on Android using Flutter, a local NoSQL Key-Value store (**Hive**) or a lightweight relational database (**SQLite**) is recommended. Below is the relational representation for the historical logs:

### Table: `sensor_logs`

This table records every incoming telemetry update to populate the dashboard charts.

| Column Name | Data Type | Constraints | Description |
| --- | --- | --- | --- |
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Unique log identifier |
| `timestamp` | DATETIME | DEFAULT CURRENT_TIMESTAMP | The exact time the payload was received |
| `sensor_type` | VARCHAR(20) | NOT NULL | Type of sensor (`suhu` or `humidity`) |
| `payload_value` | REAL | NOT NULL | The numerical value received (e.g., `28.5`, `70.2`) |

---

## 5. Technology Stack & Dependencies

* **Frontend Framework:** Flutter (Dart)
* **Target Platform:** Android (API 21+)
* **Protocol Client:** `mqtt_client` (Dart package)
* **Local Storage:** `hive` / `hive_flutter` (Fast NoSQL) OR `sqflite`
* **State Management:** `provider` or `flutter_bloc` (To handle decoupled stream events smoothly)
* **UI Components:** `fl_chart` (For rendering the historical data trends)