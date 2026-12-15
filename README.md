
# CarbonEdge

**CarbonEdge – Industrial ESG & Machine Monitoring Dashboard**

[![Live Demo](https://img.shields.io/badge/Live%20Demo-carbon--edge.vercel.app-00C853?style=for-the-badge)](https://carbon-edge.vercel.app/)

🔗 **Live Demo:** [https://carbon-edge.vercel.app/](https://carbon-edge.vercel.app/)

CarbonEdge is a responsive, full-stack industrial monitoring application built using React.js and JavaScript, powered by a FastAPI backend and a TensorFlow LSTM Autoencoder for real-time industrial rotary kiln monitoring, anomaly detection, root-cause diagnostics, and ESG reporting.

The platform combines machine learning, real-time sensor analytics, and AI-assisted recommendations to improve operational efficiency, identify equipment abnormalities, and support sustainable industrial operations.

---

## Key Features

- **Real-Time Telemetry & Streaming:** Live WebSocket updates (`WS /ws`) and sensor ingestion (`POST /ingest`) for continuous industrial kiln monitoring.

- **LSTM Autoencoder Anomaly Detection:** Evaluates 16 kiln sensor streams over sliding sequences (`seq_len = 80`) using reconstruction MSE against a 99th-percentile threshold (`1.6654`).

- **Diagnostics & Recommendations:** Identifies top contributing sensors, classifies anomaly severity (`normal`, `warning`, `high`, `critical`), computes rolling stability and confidence scores, and generates root-cause insights and actionable recommendations.

- **AI-Assisted Insights:** Integrates Google Gemini API alongside the local ML anomaly detection pipeline for intelligent operational insights.

- **Interactive Charts & Dashboards:** Responsive React.js dashboards with Recharts for real-time sensor visualization, performance indicators, historical trends, and anomaly analytics.

- **Authentication & Cloud Storage:** Firebase Authentication, Google Sign-In, and Cloud Firestore integration for secure user access and cloud-based data management.

- **ESG & Operational Exports:** Generate and export operational and sustainability reports in PDF, Excel (`.xlsx`), and CSV formats using jsPDF, SheetJS, and JavaScript-based export utilities.

- **Responsive Web Interface:** Supports desktop, tablet, and mobile browsers through a responsive component-based frontend.

---

## Tech Stack

### Frontend

- React.js
- JavaScript (ES6+)
- Vite
- HTML5 & CSS3
- Recharts
- WebSocket API
- Fetch API

### Backend / ML API

- Python
- FastAPI
- Uvicorn
- REST APIs
- WebSockets
- TensorFlow / Keras
- scikit-learn
- NumPy
- Pandas
- Joblib

### Cloud & Authentication

- Firebase Authentication
- Google Sign-In
- Cloud Firestore

### AI & Machine Learning

- LSTM Autoencoder
- Reconstruction Error-Based Anomaly Detection
- Google Gemini API
- Sensor-Level Root-Cause Analysis

### Reporting & Deployment

- jsPDF
- SheetJS (XLSX)
- CSV Export
- Vercel
- Git & GitHub

---

## System Architecture

```text
Industrial Kiln Sensors
          |
          v
FastAPI Sensor Ingestion API
          |
          v
Data Preprocessing & Scaling
          |
          v
TensorFlow LSTM Autoencoder
          |
          v
Anomaly Detection & Severity Classification
          |
          v
Root-Cause Analysis & AI Recommendations
          |
          v
REST API / WebSocket Streaming
          |
          v
React.js Monitoring Dashboard
          |
          v
ESG Analytics & Operational Reports
```

Firebase Authentication and Cloud Firestore support secure user authentication and cloud-based data management.

---

## Monitored Kiln Sensors (16 Features)

The ML pipeline in `mlmodel/` monitors the following industrial sensor features:

| Category | Sensors |
| --- | --- |
| **Thermal** | `kiln_temperature`, `secondary_air_temp`, `preheater_temp`, `clinker_temp` |
| **Mechanical & Drive** | `rotary_speed_rpm`, `motor_current`, `vibration_level`, `kiln_torque` |
| **Airflow & Pressure** | `kiln_pressure`, `primary_airflow`, `secondary_airflow` |
| **Fuel & Feed** | `fuel_flow_rate`, `feed_rate` |
| **Exhaust Emissions** | `exhaust_o2`, `exhaust_co`, `exhaust_co2` |

---

## Machine Learning Pipeline

1. Collect real-time data from 16 industrial kiln sensors.
2. Preprocess and normalize incoming sensor readings.
3. Construct sliding sequences of 80 time steps.
4. Pass the sequences through the trained LSTM Autoencoder.
5. Calculate reconstruction Mean Squared Error (MSE).
6. Compare reconstruction error against the anomaly threshold of `1.6654`.
7. Identify the sensors contributing most to abnormal behavior.
8. Classify anomaly severity and generate diagnostic recommendations.
9. Broadcast prediction results to the React.js dashboard through WebSockets.

---

## Project Structure

```text
CarbonEdge/
├── public/                   # Static assets
├── src/
│   ├── assets/               # Images, logos and application assets
│   ├── components/           # Reusable React components
│   ├── pages/                # Dashboard and application pages
│   ├── services/             # REST API and WebSocket integration
│   ├── hooks/                # Custom React hooks
│   ├── utils/                # Reporting and utility functions
│   ├── firebase.js           # Firebase configuration
│   ├── App.jsx               # Main application component
│   └── main.jsx              # React application entry point
├── mlmodel/
│   ├── app.py                # FastAPI REST & WebSocket server
│   ├── train_model.py        # LSTM Autoencoder training pipeline
│   ├── simulate_stream.py    # Real-time CSV sensor stream simulator
│   ├── requirements.txt     # Python API dependencies
│   └── carbonedge_model/
│       ├── ae_model/         # Saved Keras model
│       ├── scaler.pkl        # Trained feature scaler
│       └── meta.json         # Model metadata and thresholds
├── index.html                # Web application entry point
├── package.json              # JavaScript dependencies
├── vite.config.js            # Vite configuration
├── .env.example              # Environment variable template
├── .gitignore
└── README.md
```

---

## Getting Started

### Prerequisites

- Node.js and npm
- Python
- Firebase project
- Google Gemini API key

### 1. Run the ML Anomaly Detection API

```bash
cd mlmodel
pip install -r requirements.txt
uvicorn app:app --reload --host 0.0.0.0 --port 8000
```

Ensure TensorFlow and Joblib are installed for model inference and training.

The backend will be available at:

```text
http://localhost:8000
```

### Available API Endpoints

| Method | Endpoint | Description |
| --- | --- | --- |
| POST | `/ingest` | Ingest timestamped 16-sensor data and return anomaly analytics |
| WebSocket | `/ws` | Subscribe to live prediction broadcasts |
| GET | `/health` | Check model load status, sequence length, and feature schema |
| GET | `/status/{plant_id}` | Inspect sensor buffer and WebSocket status for a plant |

### 2. Run the React.js Frontend

From the project root, install the JavaScript dependencies:

```bash
npm install
```

Start the development server:

```bash
npm run dev
```

The frontend will be available at:

```text
http://localhost:5173
```

### 3. Configure Environment Variables

Create a `.env` file in the frontend project root:

```env
VITE_API_URL=http://localhost:8000
VITE_WS_URL=ws://localhost:8000/ws

VITE_FIREBASE_API_KEY=your_firebase_api_key
VITE_FIREBASE_AUTH_DOMAIN=your_auth_domain
VITE_FIREBASE_PROJECT_ID=your_project_id
VITE_FIREBASE_STORAGE_BUCKET=your_storage_bucket
VITE_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
VITE_FIREBASE_APP_ID=your_app_id
```

Configure the Gemini API key securely on the backend:

```env
GEMINI_API_KEY=your_gemini_api_key
```

Keep private API keys and backend credentials out of version control.

### 4. Simulate Real-Time Sensor Data (Optional)

```bash
cd mlmodel
python simulate_stream.py --csv kiln_dataset.csv --speed normal
```

This simulates continuous industrial sensor readings and sends them to the FastAPI server for real-time anomaly detection.

### 5. Retrain the LSTM Autoencoder (Optional)

```bash
cd mlmodel
python train_model.py --csv kiln_dataset.csv --seq_len 80 --epochs 20
```

### 6. Build for Production

```bash
npm run build
```

The optimized production build will be generated in the `dist/` directory and can be deployed using Vercel.

---

## ESG & Sustainability Monitoring

CarbonEdge supports industrial sustainability and operational efficiency through:

- Real-time carbon emission monitoring.
- Fuel consumption and operational performance analysis.
- Equipment health and stability assessment.
- Early detection of abnormal industrial conditions.
- AI-assisted maintenance recommendations.
- Exportable ESG and operational reports.
- Data-driven industrial decision-making.

---

## Use Cases

- Industrial equipment monitoring
- Predictive maintenance support
- Cement manufacturing and rotary kiln monitoring
- Industrial anomaly detection
- Carbon emission tracking
- ESG and sustainability reporting
- Smart manufacturing and Industry 4.0

---

## Future Enhancements

- Integration with physical IoT sensors and industrial PLC systems.
- Multi-plant monitoring and centralized analytics.
- Advanced predictive maintenance models.
- Automated anomaly notifications and alert management.
- Historical sensor analytics and long-term forecasting.
- Enhanced carbon footprint and energy efficiency analysis.

---

## License

This project is private and intended for authorized use only.
