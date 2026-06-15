# MQTT IoT Control & Monitoring Android App

[![Flutter Version](https://img.shields.io/badge/Flutter-3.x-blue.svg)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-green.svg)](https://developer.android.com)
[![MQTT Protocol](https://img.shields.io/badge/Protocol-MQTT%20v3.1.1-orange.svg)](https://mqtt.org)

Aplikasi Android berbasis Flutter yang berfungsi sebagai dashboard mobile untuk memantau sensor lingkungan (Suhu dan Kelembapan) serta mengontrol aktuator LED secara *real-time* via protokol MQTT. Aplikasi ini juga dilengkapi dengan penyimpanan lokal untuk data historis dan mesin aturan otomatis (*rule engine*) di sisi klien.

---

## 📌 Arsitektur & Alur Sistem

Sistem ini melibatkan integrasi antara perangkat keras (ESP32), MQTT Broker sebagai jembatan komunikasi, dan aplikasi Flutter Android sebagai antarmuka pengguna.

```text
[ ESP32 Microcontroller ] 
   │  ▲ (Publishes Sensor Data / Subscribes to LED Topic)
   ▼  │
[ MQTT Broker (Server) ]
   │  ▲ (Publishes LED Command / Subscribes to Sensor Topics)
   ▼  │
[ Flutter Android App ] ──► [ Local SQLite ] (Historical Dashboard)

```

---

## 🚀 Fitur Utama

* **Autentikasi MQTT Fleksibel:** Formulir masuk dinamis untuk mengonfigurasi kredensial MQTT Broker (`Host`, `Port`, `Username`, dan `Password`).
* **Kontrol Aktuator Real-Time:** Sakelar *toggle* UI yang mempublikasikan *payload* (`1` untuk ON, `0` untuk OFF) ke topik `polines/data/led` dengan kualitas layanan **QoS 1**.
* **Penerima Telemetri Langsung:** Berlangganan secara otomatis (*auto-subscribe*) ke topik sensor:
* `polines/data/sensor/suhu` (Data Suhu)
* `polines/data/sensor/humidity` (Data Kelembapan)


* **Smart Environmental Recommendations:** *Client-side rule engine* yang menganalisis data sensor masuk untuk memberikan peringatan atau rekomendasi tindakan secara otomatis.
* **Dashboard Data Historis:** Penyimpanan persisten lokal menggunakan **SQLite** untuk mencatat log sensor, yang kemudian divisualisasikan dalam bentuk grafik analitis interaktif.

---

## 🛠️ Spesifikasi Teknologi & Dependensi

Aplikasi ini dibangun menggunakan komponen-komponen andal berikut:

| Komponen | Teknologi / Package | Kegunaan |
| --- | --- | --- |
| **Framework** | Flutter (Dart) | Pengembangan aplikasi lintas platform (Android API 21+) |
| **Protokol** | `mqtt_client` | Library utama komunikasi data MQTT stream |
| **Penyimpanan Lokal** | `sqflite` & `path` | Relational database lokal untuk manajemen log sensor |
| **State Management** | `provider` | Mengelola state aplikasi dan *stream event* MQTT secara *decoupled* |
| **Visualisasi UI** | `fl_chart` | Merender grafik tren data historis secara interaktif |

---

## 📊 Skema Database Lokal

### Tabel: `sensor_logs`

Setiap data telemetri yang masuk melalui *stream listener* akan dicatat ke dalam tabel berikut:

| Nama Kolom | Tipe Data | Aturan / Constraints | Deskripsi |
| --- | --- | --- | --- |
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Identifier unik setiap log |
| `timestamp` | TEXT / DATETIME | DEFAULT CURRENT_TIMESTAMP | Waktu saat payload diterima oleh aplikasi |
| `sensor_type` | VARCHAR(20) | NOT NULL | Jenis data sensor (`suhu` atau `humidity`) |
| `payload_value` | REAL | NOT NULL | Nilai numerik sensor (Contoh: `28.5`, `70.2`) |

---

## 💻 Langkah Instalasi & Konfigurasi

### 1. Prasyarat

* Flutter SDK (Versi 3.x direkomendasikan)
* Android Studio / VS Code dengan ekstensi Flutter terinstal
* MQTT Broker lokal (seperti *Mosquitto*, *EMQX*, atau *HiveMQ*) yang sedang berjalan

### 2. Kloning Repositori

```bash
git clone [https://github.com/username/mqtt-iot-control-app.git](https://github.com/username/mqtt-iot-control-app.git)
cd mqtt-iot-control-app

```

### 3. Pasang Dependensi

Unduh seluruh package yang dibutuhkan melalui terminal:

```bash
flutter pub get

```

### 4. Konfigurasi Jaringan (Penting untuk Local Broker)

Jika Anda menguji aplikasi menggunakan **Android Emulator** dan MQTT Broker berjalan di komputer yang sama (`localhost`), gunakan IP berikut saat melakukan koneksi di aplikasi:

* **Host Emulator Android:** `10.0.2.2`
* **Port Default:** `1883`

> 💡 **Catatan untuk Perangkat Fisik:** Jika menguji langsung menggunakan HP Android fisik, pastikan HP dan komputer Anda berada dalam satu jaringan Wi-Fi yang sama, lalu gunakan IP lokal komputer Anda (misal: `192.168.1.X`).

### 5. Jalankan Aplikasi

```bash
flutter run

```

---

## 🎛️ Konfigurasi Topik MQTT

Untuk mengintegrasikan perangkat keras (seperti ESP32) Anda dengan aplikasi ini, pastikan kode pada mikroklontroler mempublikasikan dan berlangganan ke topik berikut:

* **Publish (Dari ESP32):**
* `polines/data/sensor/suhu` -> Mengirim nilai desimal (String) contoh: `29.5`
* `polines/data/sensor/humidity` -> Mengirim nilai desimal (String) contoh: `65.0`


* **Subscribe (Oleh ESP32):**
* `polines/data/led` -> Menerima perintah status `1` (ON) atau `0` (OFF)



---

## 📝 Lisensi

Proyek ini dilisensikan di bawah **MIT License** - Lihat file [LICENSE](https://www.google.com/search?q=LICENSE) untuk informasi lebih lanjut.
