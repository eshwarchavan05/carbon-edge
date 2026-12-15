# CarbonEdge

**CarbonEdge – Industrial ESG & Machine Monitoring Dashboard**

[![Live Demo](https://img.shields.io/badge/Live%20Demo-carbon--edge.vercel.app-00C853?style=for-the-badge)](https://carbon-edge.vercel.app/)

🔗 **Live Demo:** [https://carbon-edge.vercel.app/](https://carbon-edge.vercel.app/)

CarbonEdge is a cross-platform Flutter application paired with a FastAPI + TensorFlow LSTM Autoencoder backend for real-time industrial rotary kiln monitoring, anomaly detection, root-cause diagnostics, and ESG reporting.

---

## Key Features

- **Real-Time Telemetry & Streaming:** Live WebSocket updates (`WS /ws`) and sensor ingestion (`POST /ingest`) for industrial kiln operations.
- **LSTM Autoencoder Anomaly Detection:** Evaluates 16 kiln sensor streams over sliding sequences (`seq_len = 80`) using reconstruction MSE against a 99th-percentile threshold (`1.6654`).
- **Diagnostics & Recommendations:** Identifies top contributing sensors, classifies severity (`normal`, `warning`, `high`, `critical`), computes rolling stability & confidence scores, and generates root-cause insights and recommendations.
- **AI-Assisted Insights:** Integrates `google_generative_ai` alongside the local ML anomaly pipeline.
- **Interactive Charts & Dashboards:** Built with `fl_chart`, `percent_indicator`, and `google_fonts`.
- **Authentication & Cloud Storage:** Firebase Authentication, Google Sign-In, and Cloud Firestore integration (`firebase_auth`, `google_sign_in`, `cloud_firestore`).
- **ESG & Operational Exports:** Export reports to PDF, Excel (`.xlsx`), and CSV (`pdf`, `excel`, `csv`, `printing`).

---

## Tech Stack

- **Frontend:** Flutter (Dart SDK `^3.9.0`) targeting Web, Android, iOS, Windows, macOS, and Linux
- **Backend / ML API:** Python, FastAPI, Uvicorn, WebSockets, TensorFlow/Keras, scikit-learn, NumPy, Pandas
- **Cloud & Auth:** Firebase Auth, Google Sign-In, Cloud Firestore

---

## Monitored Kiln Sensors (16 Features)

The ML pipeline in `mlmodel/` monitors the following features:

| Category | Sensors |
| --- | --- |
| **Thermal** | `kiln_temperature`, `secondary_air_temp`, `preheater_temp`, `clinker_temp` |
| **Mechanical & Drive** | `rotary_speed_rpm`, `motor_current`, `vibration_level`, `kiln_torque` |
| **Airflow & Pressure** | `kiln_pressure`, `primary_airflow`, `secondary_airflow` |
| **Fuel & Feed** | `fuel_flow_rate`, `feed_rate` |
| **Exhaust Emissions** | `exhaust_o2`, `exhaust_co`, `exhaust_co2` |

---

## Project Structure

```text
CarbonEdge/
├── android/                  # Android platform runner & Firebase config
├── ios/                      # iOS platform runner
├── web/                      # Web entry point & PWA manifest
├── windows/                  # Windows desktop runner
├── macos/                    # macOS desktop runner
├── linux/                    # Linux desktop runner
├── assets/                   # Application assets (logo, etc.)
├── test/                     # Flutter widget tests
├── mlmodel/                  # FastAPI + LSTM Autoencoder anomaly detection service
│   ├── app.py                # FastAPI REST & WebSocket server
│   ├── train_model.py        # LSTM Autoencoder training pipeline
│   ├── simulate_stream.py    # Real-time CSV sensor stream simulator
│   ├── requirements.txt      # Python API dependencies
│   └── carbonedge_model/     # Saved Keras model (ae_model/), scaler.pkl, meta.json
├── firebase.json             # FlutterFire platform configuration
└── pubspec.yaml              # Flutter dependencies & assets
```

---

## Getting Started

### 1. Run the ML Anomaly Detection API

```bash
cd mlmodel
pip install -r requirements.txt
# Ensure tensorflow and joblib are also installed for model inference/training
uvicorn app:app --reload --host 0.0.0.0 --port 8000
```

**Available Endpoints:**
- `POST /ingest` — Ingest a timestamped 16-sensor payload and return anomaly analytics
- `WS /ws` — Subscribe to live prediction broadcasts
- `GET /health` — Check model load status, sequence length, and feature schema
- `GET /status/{plant_id}` — Inspect buffer and WebSocket status for a plant

*(Optional)* Simulate a live sensor stream against the running server:

```bash
python simulate_stream.py --csv kiln_dataset.csv --speed normal
```

*(Optional)* Retrain the LSTM Autoencoder model:

```bash
python train_model.py --csv kiln_dataset.csv --seq_len 80 --epochs 20
```

### 2. Run the Flutter App

> **Note:** Make sure Flutter (`SDK ^3.9.0`) and your `lib/` application source & `lib/firebase_options.dart` (via `flutterfire configure`) are present locally before building.

```bash
flutter pub get
flutter run -d chrome
```

---

## License

This project is private (`publish_to: 'none'` in `pubspec.yaml`).
