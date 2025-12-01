# app.py
# Usage: uvicorn app:app --reload --host 0.0.0.0 --port 8000

import asyncio
import uvicorn
from fastapi import FastAPI, WebSocket, WebSocketDisconnect
from pydantic import BaseModel
import numpy as np
import joblib
import json
import os
from collections import deque
import tensorflow as tf
from typing import List, Dict

MODEL_DIR = 'carbonedge_model'

# -------------------------------------------------
# GLOBAL CONFIG
# -------------------------------------------------
BUFFER_LEN = 60
ROLLING_WINDOW = 30
# -------------------------------------------------

app = FastAPI(title="CarbonEdge AI Realtime API")

# Load model, scaler, meta
if not os.path.exists(MODEL_DIR):
    raise RuntimeError("Model directory not found. Run train_model.py first.")

print("Loading model and artifacts...")
ae = tf.keras.models.load_model(os.path.join(MODEL_DIR, 'ae_model'))
scaler = joblib.load(os.path.join(MODEL_DIR, 'scaler.pkl'))

with open(os.path.join(MODEL_DIR, 'meta.json')) as f:
    meta = json.load(f)

COLUMNS = meta['columns']
SEQ_LEN = meta['seq_len']
THRESHOLD = meta['threshold']

# Sliding buffers per plant
buffers = {'plant_1': deque(maxlen=BUFFER_LEN)}
anomaly_history = {'plant_1': deque(maxlen=ROLLING_WINDOW)}

# ---------------- WebSocket Manager ----------------
class ConnectionManager:
    def __init__(self):
        self.active: List[WebSocket] = []

    async def connect(self, ws: WebSocket):
        await ws.accept()
        self.active.append(ws)

    def disconnect(self, ws: WebSocket):
        if ws in self.active:
            self.active.remove(ws)

    async def broadcast(self, message: dict):
        alive = []
        for ws in list(self.active):
            try:
                await ws.send_json(message)
                alive.append(ws)
            except:
                pass
        self.active = alive

manager = ConnectionManager()

# ---------------- Data Models ----------------
class SensorRow(BaseModel):
    plant_id: str = "plant_1"
    timestamp: str
    values: Dict[str, float]

# ---------------- Helper Functions ----------------
def preprocess_row(values_dict):
    row = [float(values_dict.get(c, 0.0)) for c in COLUMNS]
    row = np.array(row).reshape(1, -1)
    row_scaled = scaler.transform(row)
    return row_scaled.flatten()

def sequence_from_buffer(buf):
    arr = np.array(buf)

    if arr.shape[0] < SEQ_LEN:
        pad_rows = SEQ_LEN - arr.shape[0]
        pad = np.zeros((pad_rows, arr.shape[1]))
        arr = np.vstack([pad, arr])

    if arr.shape[0] > SEQ_LEN:
        arr = arr[-SEQ_LEN:]

    return arr.reshape(1, arr.shape[0], arr.shape[1])

def compute_reconstruction_error(seq):
    pred = ae.predict(seq, verbose=0)
    mse = np.mean(np.square(pred - seq))
    feature_errors = np.mean(np.square(pred - seq), axis=1)[0]
    return float(mse), feature_errors

def get_top_contributing_sensors(feature_errors, top_k=3):
    indices = np.argsort(feature_errors)[::-1][:top_k]
    return [
        {"sensor": COLUMNS[idx], "error": float(feature_errors[idx])}
        for idx in indices
    ]

def compute_rolling_stats(history):
    if len(history) == 0:
        return 0.0, 0.0

    arr = np.array(history)
    return float(np.mean(arr)), float(np.std(arr))

def calculate_severity(anomaly_score, rolling_avg):
    if anomaly_score < 1.0:
        return "normal"
    elif anomaly_score < 1.5:
        return "warning"
    elif anomaly_score < 2.5:
        return "high"
    else:
        return "critical"

def calculate_confidence(rolling_std):
    return float(1.0 / (1.0 + rolling_std))

def calculate_stability_score(rolling_std):
    normalized = min(rolling_std, 1.0)
    return float((1.0 - normalized) * 100)

def determine_root_cause(top_sensors):
    if not top_sensors:
        return "Insufficient data for root cause analysis"

    top_sensor = top_sensors[0]['sensor'].lower()

    if 'temp' in top_sensor:
        return "Temperature anomaly - airflow or combustion issue"
    elif 'vibration' in top_sensor:
        return "Vibration anomaly - mechanical wear or imbalance"
    elif 'pressure' in top_sensor:
        return "Pressure anomaly - blockage or flow restriction"
    elif 'speed' in top_sensor or 'rpm' in top_sensor:
        return "Speed variation - drive system irregularity"
    elif 'current' in top_sensor:
        return "Electrical anomaly - load imbalance"
    else:
        return f"Anomaly detected in {top_sensor}"

def generate_recommendation(severity, top_sensors, root_cause):
    if severity == "critical":
        return "CRITICAL: Initiate controlled shutdown and inspect immediately."

    if not top_sensors:
        return "No immediate action required."

    top_sensor = top_sensors[0]['sensor'].lower()

    if 'temp' in top_sensor:
        return "Adjust airflow by 2–3% and check fan alignment."
    elif 'vibration' in top_sensor:
        return "Inspect bearings and alignment within 12 hours."
    elif 'pressure' in top_sensor:
        return "Check filters and cyclone systems for blockage."
    elif 'speed' in top_sensor or 'rpm' in top_sensor:
        return "Verify motor controller and inspect coupling."
    elif 'current' in top_sensor:
        return "Balance electrical loads across phases."
    else:
        return f"Monitor {top_sensors[0]['sensor']}."

# ---------------- Ingest Endpoint ----------------
@app.post("/ingest")
async def ingest(row: SensorRow):
    plant = row.plant_id

    if plant not in buffers:
        buffers[plant] = deque(maxlen=BUFFER_LEN)
        anomaly_history[plant] = deque(maxlen=ROLLING_WINDOW)

    row_scaled = preprocess_row(row.values)
    buffers[plant].append(row_scaled.tolist())

    response = {
        "plant_id": plant,
        "timestamp": row.timestamp,
        "received": True,
        "buffer_len": len(buffers[plant])
    }

    # Only predict when buffer full
    if len(buffers[plant]) >= BUFFER_LEN:

        seq = sequence_from_buffer(buffers[plant])
        raw_err, feature_err = compute_reconstruction_error(seq)

        anomaly_score = raw_err / THRESHOLD
        anomaly_history[plant].append(anomaly_score)

        rolling_avg, rolling_std = compute_rolling_stats(anomaly_history[plant])

        stability = calculate_stability_score(rolling_std)
        confidence = calculate_confidence(rolling_std)

        severity = calculate_severity(anomaly_score, rolling_avg)
        top_sensors = get_top_contributing_sensors(feature_err, top_k=3)

        root_cause = determine_root_cause(top_sensors)
        recommendation = generate_recommendation(severity, top_sensors, root_cause)

        # CLEAN JSON ANALYTICS BLOCK
        analytics = {
            "plant_id": plant,
            "timestamp": row.timestamp,

            "severity": severity,
            "anomaly_score": round(anomaly_score, 4),
            "confidence": round(confidence * 100, 2),   # percent
            "stability": round(stability, 2),            # percent

            "rolling_avg": round(rolling_avg, 4),
            "rolling_std": round(rolling_std, 4),

            "top_causes": [
                {"sensor": t["sensor"], "impact": round(t["error"], 4)}
                for t in top_sensors
            ],

            "root_cause": root_cause,
            "recommendation": recommendation,

            "buffer_filled": True,
            "buffer_len": len(buffers[plant])
        }

        # WebSocket push
        event = {"type": "prediction", **analytics}
        asyncio.create_task(manager.broadcast(event))

        response.update(analytics)

    return response

# ---------------- WebSocket Endpoint ----------------
@app.websocket("/ws")
async def websocket_endpoint(ws: WebSocket):
    await manager.connect(ws)
    try:
        while True:
            await asyncio.sleep(1)
    except WebSocketDisconnect:
        manager.disconnect(ws)

# ---------------- Health Check ----------------
@app.get("/health")
def health():
    return {
        "status": "ok",
        "model_loaded": True,
        "seq_len": SEQ_LEN,
        "buffer_len": BUFFER_LEN,
        "threshold": THRESHOLD,
        "columns": COLUMNS
    }

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)
