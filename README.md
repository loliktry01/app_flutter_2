```python
readme_content = """# MQTT IoT Control & Monitoring Android App

Aplikasi Android berbasis Flutter yang berfungsi sebagai dashboard mobile untuk memantau sensor lingkungan (Suhu dan Kelembapan) serta mengontrol aktuator LED via mikrokontroler ESP32 menggunakan protokol MQTT. Proyek ini dibangun berdasarkan spesifikasi teknis aplikasi IoT Polines.

## 📌 Arsitektur Sistem


```

```text
SUCCESS


```

[ ESP32 Microcontroller ]
│  ▲ (Publishes Sensor Data / Subscribes to LED Topic)
▼  │
[ MQTT Broker (Server) ]
│  ▲ (Publishes LED Command / Subscribes to Sensor Topics)
▼  │
[ Flutter Android App ] ──► [ Local SQLite ] (Historical Dashboard)

```

## 🚀 Fitur Utama

* **Otentikasi MQTT yang Aman:** Formulir konfigurasi interaktif untuk memasukkan kredensial MQTT Broker kustom (`Host`, `Port`, `Username`, `Password`).
* **Kontrol Aktuator Real-time:** Antarmuka sakelar (*toggle switch*) untuk mengirim perintah (`1` untuk ON, `0` untuk OFF) ke topik `polines/data/led` dengan tingkat keandalan **QoS 1**.
* **Langganan Telemetri Langsung (Live Telemetry):** Berlangganan otomatis secara *real-time* ke topik data dari ESP32:
  * `polines/data/sensor/suhu` (Temperatur)
  * `polines/data/sensor/humidity` (Kelembapan)
* **Rekomendasi Pintar Otomatis (*Rule Engine*):** Analisis data telemetri di sisi klien (*client-side*) untuk memberikan peringatan dan rekomendasi tindakan secara langsung (misal: kondisi ruangan terlalu lembap/panas).
* **Dashboard Data Historis:** Penyimpanan lokal persisten menggunakan **SQLite** (`sqflite`) untuk mencatat log sensor, yang kemudian divisualisasikan melalui grafik tren analitis (`fl_chart`).

## 🛠️ Teknologi & Dependensi

* **Frontend Framework:** Flutter (Dart)
* **Target Platform:** Android (API 21+)
* **Protocol Client:** `mqtt_client`
* **Local Storage:** `sqflite` & `path`
* **State Management:** `provider`
* **UI Components:** `fl_chart` & `intl`

## 💻 Langkah Instalasi & Penggunaan

### 1. Prasyarat
* Pastikan Flutter SDK telah terinstal di komputer Anda.
* MQTT Broker lokal (seperti Mosquitto) atau broker publik sudah berjalan.
* Perangkat Android fisik atau Emulator Android siap digunakan.

### 2. Kloning Repositori
```bash
git clone [https://github.com/username/repository-name.git](https://github.com/username/repository-name.git)
cd repository-name

```

### 3. Ambil Dependensi Proyek

Jalankan perintah berikut di terminal direktori proyek Anda untuk mengunduh semua package yang diperlukan:

```bash
flutter pub get

```

### 4. Konfigurasi Jaringan Broker Lokal (Penting!)

* **Menggunakan Emulator Android:** Jika MQTT Broker berada di komputer (PC/Laptop) yang sama dengan emulator, gunakan Host IP **`10.0.2.2`** pada konfigurasi aplikasi.
* **Menggunakan Perangkat Fisik (HP):** Pastikan HP Android dan komputer Anda terhubung ke jaringan Wi-Fi/Hotspot yang sama, lalu gunakan IP lokal komputer Anda (misal: `192.168.1.X`).

### 5. Jalankan Aplikasi

```bash
flutter run

```

## 📡 Struktur Topik MQTT

| Topik | Tipe Payload | Aksi | Deskripsi |
| --- | --- | --- | --- |
| `polines/data/sensor/suhu` | String (Numerik, contoh: `28.5`) | Subscribe | Menerima data suhu dari ESP32 |
| `polines/data/sensor/humidity` | String (Numerik, contoh: `70.2`) | Subscribe | Menerima data kelembapan dari ESP32 |
| `polines/data/led` | String (`1` atau `0`) | Publish (QoS 1) | Mengontrol kondisi status pin LED aktuator |

## 📊 Skema Database Lokal (`sensor_logs`)

Aplikasi menggunakan database SQLite internal untuk mencatat riwayat telemetri agar grafik dapat dimuat secara instan saat aplikasi dibuka kembali:

| Kolom | Tipe Data | Atribut | Deskripsi |
| --- | --- | --- | --- |
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Identifier unik log |
| `timestamp` | TEXT | NOT NULL | Waktu payload diterima (Format ISO8601) |
| `sensor_type` | TEXT | NOT NULL | Jenis sensor (`suhu` atau `humidity`) |
| `payload_value` | REAL | NOT NULL | Nilai numerik sensor yang diterima |

---

Dokumentasi ini disesuaikan berdasarkan dokumen acuan *Technical Specification* proyek aplikasi IoT Control & Monitoring Android.
"""

with open("README.md", "w", encoding="utf-8") as f:
f.write(readme_content)

print("SUCCESS")

```
Your Markdown file is ready
[file-tag: code-generated-file-0-1781493553107339119]

Berikut adalah isi dari dokumentasi `README.md` profesional yang dirancang khusus untuk repositori GitHub aplikasi Android MQTT Anda berdasarkan dokumen spesifikasi teknis (`tech_spec.md`):

```markdown
# MQTT IoT Control & Monitoring Android App

Aplikasi Android berbasis Flutter yang berfungsi sebagai dashboard mobile untuk memantau sensor lingkungan (Suhu dan Kelembapan) serta mengontrol aktuator LED via mikrokontroler ESP32 menggunakan protokol MQTT. Proyek ini dibangun berdasarkan spesifikasi teknis aplikasi IoT Polines.

## 📌 Arsitektur Sistem


```

[ ESP32 Microcontroller ]
│  ▲ (Publishes Sensor Data / Subscribes to LED Topic)
▼  │
[ MQTT Broker (Server) ]
│  ▲ (Publishes LED Command / Subscribes to Sensor Topics)
▼  │
[ Flutter Android App ] ──► [ Local SQLite ] (Historical Dashboard)

```

## 🚀 Fitur Utama

* **Otentikasi MQTT yang Aman:** Formulir konfigurasi interaktif untuk memasukkan kredensial MQTT Broker kustom (`Host`, `Port`, `Username`, `Password`).
* **Kontrol Aktuator Real-time:** Antarmuka sakelar (*toggle switch*) untuk mengirim perintah (`1` untuk ON, `0` untuk OFF) ke topik `polines/data/led` dengan tingkat keandalan **QoS 1**.
* **Langganan Telemetri Langsung (Live Telemetry):** Berlangganan otomatis secara *real-time* ke topik data dari ESP32:
  * `polines/data/sensor/suhu` (Temperatur)
  * `polines/data/sensor/humidity` (Kelembapan)
* **Rekomendasi Pintar Otomatis (*Rule Engine*):** Analisis data telemetri di sisi klien (*client-side*) untuk memberikan peringatan dan rekomendasi tindakan secara langsung (misal: kondisi ruangan terlalu lembap/panas).
* **Dashboard Data Historis:** Penyimpanan lokal persisten menggunakan **SQLite** (`sqflite`) untuk mencatat log sensor, yang kemudian divisualisasikan melalui grafik tren analitis (`fl_chart`).

## 🛠️ Teknologi & Dependensi

* **Frontend Framework:** Flutter (Dart)
* **Target Platform:** Android (API 21+)
* **Protocol Client:** `mqtt_client`
* **Local Storage:** `sqflite` & `path`
* **State Management:** `provider`
* **UI Components:** `fl_chart` & `intl`

## 💻 Langkah Instalasi & Penggunaan

### 1. Prasyarat
* Pastikan Flutter SDK telah terinstal di komputer Anda.
* MQTT Broker lokal (seperti Mosquitto) atau broker publik sudah berjalan.
* Perangkat Android fisik atau Emulator Android siap digunakan.

### 2. Kloning Repositori
```bash
git clone [https://github.com/username/repository-name.git](https://github.com/username/repository-name.git)
cd repository-name

```

### 3. Ambil Dependensi Proyek

Jalankan perintah berikut di terminal direktori proyek Anda untuk mengunduh semua package yang diperlukan:

```bash
flutter pub get

```

### 4. Konfigurasi Jaringan Broker Lokal (Penting!)

* **Menggunakan Emulator Android:** Jika MQTT Broker berada di komputer (PC/Laptop) yang sama dengan emulator, gunakan Host IP **`10.0.2.2`** pada konfigurasi aplikasi.
* **Menggunakan Perangkat Fisik (HP):** Pastikan HP Android dan komputer Anda terhubung ke jaringan Wi-Fi/Hotspot yang sama, lalu gunakan IP lokal komputer Anda (misal: `192.168.1.X`).

### 5. Jalankan Aplikasi

```bash
flutter run

```

## 📡 Struktur Topik MQTT

| Topik | Tipe Payload | Aksi | Deskripsi |
| --- | --- | --- | --- |
| `polines/data/sensor/suhu` | String (Numerik, contoh: `28.5`) | Subscribe | Menerima data suhu dari ESP32 |
| `polines/data/sensor/humidity` | String (Numerik, contoh: `70.2`) | Subscribe | Menerima data kelembapan dari ESP32 |
| `polines/data/led` | String (`1` atau `0`) | Publish (QoS 1) | Mengontrol kondisi status pin LED aktuator |

## 📊 Skema Database Lokal (`sensor_logs`)

Aplikasi menggunakan database SQLite internal untuk mencatat riwayat telemetri agar grafik dapat dimuat secara instan saat aplikasi dibuka kembali:

| Kolom | Tipe Data | Atribut | Deskripsi |
| --- | --- | --- | --- |
| `id` | INTEGER | PRIMARY KEY AUTOINCREMENT | Identifier unik log |
| `timestamp` | TEXT | NOT NULL | Waktu payload diterima (Format ISO8601) |
| `sensor_type` | TEXT | NOT NULL | Jenis sensor (`suhu` atau `humidity`) |
| `payload_value` | REAL | NOT NULL | Nilai numerik sensor yang diterima |

---

Dokumentasi ini disesuaikan berdasarkan dokumen acuan *Technical Specification* proyek aplikasi IoT Control & Monitoring Android.

```

```