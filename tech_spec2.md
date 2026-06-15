# Technical Specification: Flutter MQTT IoT Dashboard App

This document outlines the technical design for a Flutter-based Android application utilizing the `mqtt_client` package to interface with an ESP32 microcontroller.

---

## 1. Core Features

### 1.1 Secure MQTT Authentication

* **Dynamic Broker Configuration:** A login form allowing inputs for MQTT Broker Address, Port, Username, and Password.
* **Session Persistence:** Securely retains the last successful broker configuration for seamless auto-reconnection.

### 1.2 Real-Time Actuator Control (ESP32 LED)

* **Topic:** `polines/data/led`
* **Control Interface:** A responsive UI toggle switch or button mirroring the current state of the LED.
* **Payload Protocol:**
* `1`: Turn LED ON
* `0`: Turn LED OFF



### 1.3 Telemetry Telemetry Monitoring & Ingestion

* **Temperature Subscriptions:** Subscribes to `polines/data/sensor/suhu` to capture ambient temperature data.
* **Humidity Subscriptions:** Subscribes to `polines/data/sensor/humidity` to capture ambient humidity data.
* **Live Stream UI:** Instantaneous state updates on a clean dashboard card whenever new payloads hit the broker.

### 1.4 Historical Analytics Dashboard

* **Data Persistence:** Automatic local storage logging of incoming telemetry streams.
* **Historical View:** A structured view (list view or graph representation) highlighting all prior sensor inputs with timestamp metrics.

### 1.5 Automated Recommendation Engine

* **Rule-Based Logic:** Evaluates real-time sensor metrics to yield contextual ambient comfort suggestions (e.g., alerting when thresholds exceed standard levels).

---

## 2. Application Flow

```
[ Login Screen ] ──(Validates Credentials & Connects)──> [ MQTT Broker ]
                                                               │
                                                       (Successful Conn.)
                                                               │
                                                               ▼
[ Historical Logs DB ] <──(Saves Data)── [ Dashboard Screen (Subscribed) ]
         │                                       ▲              │
  (Populates UI)                                 │              │
         │                                (Live Updates)  (Publish Trigger)
         ▼                                       │              │
[ Analytics View ]                       [ Sensor Topics ]      ▼
                                                 ▲       [ LED Topic ]
                                                 │              │
                                           (Publishes)     (Subscribes)
                                                 │              │
                                          [ ESP32 Sensors ]     ▼
                                                         [ ESP32 LED ]

```

### 2.1 Connection & Authentication Flow

1. User inputs MQTT broker host, port, username, and password into the authentication form.
2. The application attempts a connection handshake using `mqtt_client` via SSL/TLS or TCP.
3. **Success:** The application caches connection metadata and routes the user to the main dashboard.
4. **Failure:** The UI triggers an error state displaying detailed exception handling (e.g., timeout, bad credentials).

### 2.2 Data Ingestion & Presentation Flow

1. Upon dashboard initialization, the app subscribes to `polines/data/sensor/suhu` and `polines/data/sensor/humidity`.
2. When the ESP32 publishes payloads to these topics, the app's stream listener intercepts them.
3. The raw payloads are parsed, stamped with the current datetime, stored in the local database, and updated on the state layout.
4. The recommendation engine evaluates the incoming values to change the UI advice prompt.

### 2.3 Command Transmission Flow

1. The user interacts with the UI LED button widget.
2. The UI state updates locally to present a pending/active state while a message containing `1` or `0` is published to `polines/data/led`.
3. The ESP32 receives the payload and flips its physical GPIO pin state accordingly.

---

## 3. Database Schema

To handle historical tracking of the incoming metrics, a local SQLite database (`sqflite` or `drift` package) will be implemented using the structure below.

### 3.1 Table: `sensor_logs`

Maintains a transactional history of all telemetry pushed from the ESP32 microcontrollers.

| Column Name | Data Type | Constraints | Description |
| --- | --- | --- | --- |
| **id** | INTEGER | PRIMARY KEY AUTOINCREMENT | Unique record identifier |
| **temperature** | REAL | NOT NULL | Recorded temperature value in Celsius |
| **humidity** | REAL | NOT NULL | Recorded relative humidity percentage |
| **timestamp** | TEXT | NOT NULL | ISO 8601 formatted datetime (`YYYY-MM-DD HH:MM:SS`) |

### 3.2 Table: `mqtt_config` (Optional Utility Table)

Maintains secure, encrypted references to previous system credentials to bypass repeated logins.

| Column Name | Data Type | Constraints | Description |
| --- | --- | --- | --- |
| **id** | INTEGER | PRIMARY KEY | Unique configuration identifier (Single row configuration) |
| **broker_host** | TEXT | NOT NULL | Domain or IP address of target broker |
| **port** | INTEGER | NOT NULL | Network connection port |
| **username** | TEXT | NULLABLE | Broker access identity |
| **password** | TEXT | NULLABLE | Obfuscated token or access secret |