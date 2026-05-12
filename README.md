# CL-BEDS v2.2 — Cognitive Load & Burnout Early Detection System

A real-time, non-invasive, AI-powered burnout monitor that works from
your keyboard and mouse alone. No wearables. No camera. No questionnaires.

---

## Quick Start (3 steps)

```
1. setup_database.bat      ← run ONCE only
2. start_all.bat           ← opens backend + frontend in separate windows
3. agent\start_agent.bat   ← start the keyboard/mouse tracker
```

Then open **http://localhost:5173** in Chrome.

> **First time?** Copy `backend/.env.example` to `backend/.env` and fill in your API keys before starting.

---

## Connect Groq (Recommended — Free & Fast)

Groq gives you AI coaching responses in 0.5–1 second, for free.

1. Get a free key at **https://console.groq.com**
2. Edit `backend/.env`:
   ```
   GROQ_API_KEY=gsk_your_key_here
   USE_GROQ=true
   ```
3. Restart backend. Coaching tab will say "Powered by groq/llama-3.1-8b-instant".

---

## Prerequisites

| Software    | Version   | Download |
|-------------|-----------|----------|
| Python      | 3.11.x    | python.org |
| Node.js     | 18+ LTS   | nodejs.org |
| PostgreSQL  | 16.x      | postgresql.org |
| Redis       | 5.0+      | redis.io (or Memurai for Windows) |
| Chrome      | 88+       | For the extension |

---

## Project Structure

```
CL-BEDS/
├── start_all.bat               ← one-command startup
├── start_backend.bat           ← backend + auto model training
├── start_frontend.bat          ← React dashboard
├── setup_database.bat          ← run once
│
├── agent/
│   ├── cl_beds_agent.py        ← OS-level keyboard + mouse tracker
│   └── start_agent.bat
│
├── backend/
│   ├── app/
│   │   ├── main.py             ← FastAPI app, WebSocket endpoint
│   │   ├── websocket_manager.py← real-time data pipeline
│   │   ├── api/__init__.py     ← all REST endpoints
│   │   ├── models/             ← SQLModel database models
│   │   ├── services/
│   │   │   ├── cmes_service.py         ← Cross-Modal Entropy Sync algorithm
│   │   │   ├── fusion_model.py         ← multimodal score fusion
│   │   │   ├── keystroke_service.py    ← typing dynamics features
│   │   │   ├── mouse_service.py        ← MSD + jerk-RMS model
│   │   │   ├── session_fatigue_service.py  ← HRV replacement
│   │   │   ├── baseline_service.py     ← personalised baselines
│   │   │   ├── trajectory_service.py   ← forecasting + patterns
│   │   │   ├── text_analysis_service.py← RoBERTa + linguistic markers
│   │   │   ├── llm_coach_service.py    ← GPT-4o RISEN+MIND-SAFE coaching
│   │   │   └── shap_service.py         ← explainability
│   │   └── workers/
│   └── requirements.txt
│
├── frontend/
│   └── src/
│       ├── App.tsx             ← full dashboard (6 tabs)
│       └── services/api.ts     ← all API calls
│
├── ml_models/
│   ├── train_fusion_model.py   ← WESAD-calibrated training pipeline
│   ├── sklearn_model.pkl       ← trained model (auto-generated)
│   ├── scaler.pkl
│   └── model_metrics.json      ← accuracy: 93%, AUC: 0.99
│
└── chrome-extension/
    ├── manifest.json
    ├── background.js           ← context detection + badge
    ├── content.js              ← browser typing metrics
    ├── popup.html / popup.js   ← extension UI
    └── README.md
```

---

## Dashboard Tabs

| Tab | What it shows |
|-----|---------------|
| **Dashboard** | Live burnout score, SFS, CMES, behavioral breakdown, time series |
| **Journal** | Free-text entry → RoBERTa emotion analysis → absolutist language detection |
| **Analysis** | Live SHAP bars (9 features explained), behavioral score sub-factors |
| **Coaching** | Groq/GPT-4o personalised intervention (or template fallback) |
| **Chat** | Conversational AI assistant — ask about your scores, get mental wellness support |
| **Trends** | 7-day history, 24h forecast, hourly/weekly patterns, recovery quality, weekly report |
| **Experiment** | Controlled easy vs hard task validation — proves the detector works |
| **Admin** | User management, global platform stats (admin accounts only) |

---

## Chrome Extension

Install from `chrome-extension/` folder (Developer Mode):
- Shows live burnout % badge on every tab
- Classifies current site into work context (coding, email, meetings, etc.)
- Tracks time per context
- Fires notification when risk is HIGH
- Shows component breakdown in popup

---

## Connect OpenAI GPT-4o (Optional)

Edit `backend/.env`:
```
OPENAI_API_KEY=sk-your-key-here
```
Restart backend. Groq takes priority if both are configured.

---

## ML Models

The trained `.pkl` model files are not included in the repository (they are generated locally).
`start_backend.bat` trains them automatically on first run. Or run manually:

```bash
cd ml_models
python train_fusion_model.py
```

This generates `sklearn_model.pkl` and `scaler.pkl` from the included training data.

---

## View Your Data

While backend is running: **http://localhost:8000/docs** (Swagger UI)

Or connect pgAdmin to:
- Host: `localhost` · Port: `5432`
- User: `clbeds` · Password: `clbeds_pass`
- Database: `clbeds_db`

Tables: `users`, `burnout_predictions`, `journal_entries`, `keystroke_data`, `mouse_data`

---

## How the Score is Calculated

```
Burnout Score = SFS × 0.30 + Behavioral × 0.25 + CMES × 0.25 + Emotional × 0.20
```

Weights are **learned from training data** (WESAD-calibrated, 10,000 samples).
Trained model: **SVM, 93% accuracy, ROC-AUC 0.99**.

Score is smoothed with EMA (α=0.25) to prevent single-event spikes.
After 200 keystrokes, a **personalised baseline** adjusts thresholds to your individual patterns.

---

## Key Innovations

1. **CMES** — Cross-Modal Entropy Synchronization: measures coupling between motor cortex (mouse) and prefrontal cortex (keystrokes). Novel algorithm.
2. **SFS** — Session Fatigue Score: software-only replacement for HRV wearable sensors.
3. **Jerk-RMS stiffness** — biomechanically correct mouse tension measure.
4. **Live SHAP on real-time stream** — every 2-second prediction is explained.
5. **Personalised baseline learning** — adapts to your individual patterns.
6. **Burnout trajectory forecasting** — predicts next-24h score.
7. **Context-aware monitoring** — Chrome extension labels predictions by work type.
8. **RISEN+MIND-SAFE coaching** — structured GPT-4o prompting constrained to clinical safety.

---

## Run Order (every session)

```
1. Ensure Redis is running
2. start_backend.bat   → wait for "Application startup complete"
3. start_frontend.bat  → wait for "Local: http://localhost:5173"
4. agent\start_agent.bat → enter User ID when prompted
5. Open http://localhost:5173 → login → dashboard loads
6. (Optional) Load Chrome extension for context monitoring
```
