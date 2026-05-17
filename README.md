# NailongUIC-ProphetHacks

Trading-track agent for [Prophet Hacks 2026](https://www.prophetarena.co) — scored on **Average Return** (betting edge vs Kalshi prices). Full plan: [PROPHET_HACKS_GAME_PLAN.md](PROPHET_HACKS_GAME_PLAN.md).

## What you need from organizers / team

| Secret | Where | Required for |
|--------|-------|----------------|
| `OPENROUTER_API_KEY` | [.env](.env) | Real LLM forecasts |
| `TAVILY_API_KEY` or `EXA_API_KEY` | `.env` | Quality news (optional; DuckDuckGo fallback) |
| `ai-prophet` CLI | `pip install ai-prophet` | Fetching live `events.json` |

Copy `.env.example` → `.env` and fill in keys.

## Quick start

```powershell
cd c:\porper_code_projs\NailongUIC-ProphetHacks
python -m venv .venv
.\.venv\Scripts\activate
pip install -r requirements.txt
copy .env.example .env
# Edit .env — add OPENROUTER_API_KEY at minimum

uvicorn agent.main:app --reload --port 8000
```

**Test one prediction** (second terminal):

```powershell
curl.exe -s -X POST http://localhost:8000/predict -H "Content-Type: application/json" -d "@data/sample_event.json"
```

Without `OPENROUTER_API_KEY`, the agent returns **market-anchored** probabilities (safe demo). With the key, it runs retrieval → Claude/Gemini forecast → calibration vs market.

Check spend: `curl http://localhost:8000/stats`

## Run tests (CI)

```powershell
pytest -q
```

## Backtest workflow (P4)

**1. Start the agent** (terminal 1):

```powershell
uvicorn agent.main:app --port 8000
```

**2. Generate predictions** (terminal 2):

```powershell
# Single sample event
python -m eval.backtest --events data/sample_event.json --limit 1

# Or after fetching live events:
# bash scripts/fetch_events.sh
python -m eval.backtest --events data/events.json --limit 20 --concurrency 3
```

**3. Score against resolved events:**

```powershell
python -m eval.eval --events data/events_test.json --predictions data/submission.json
```

`data/events_test.json` is a small local set with known outcomes for offline scoring.

## Stage 4 — optimization toolkit

**Dashboard** (Brier, avg return, cost, top wins/losses):

```powershell
python -m eval.dashboard --events data/events_test.json --predictions data/submission.json
```

**Tune per-category market blend** (writes `data/alpha_by_category.json`):

```powershell
python -m eval.tune_alpha --events data/events_test.json --predictions data/submission.json
```

**Strategy comparison** (market vs single vs ensemble):

```powershell
python -m eval.compare --events data/events_test.json --predictions data/submission.json
```

**Budget projection** (flags if projected spend > $150):

```powershell
python -m eval.budget --events-per-day 20 --days 10
```

Stage 4 agent behavior:

- Ensemble (3 models) with disagreement → lower α toward market
- Model router + degradation chain (ensemble → Opus/Sonnet/cheap → market)
- Category-aware retrieval and `data/alpha_by_category.json` calibration
- Ambiguous events return market-anchored (no edge)
- `USE_PROMPT_CACHE=true` for cheaper repeated system prompts

## Prophet Arena CLI

```powershell
pip install ai-prophet
prophet forecast events --deadline 2026-05-25 --out data/events.json
prophet forecast predict --events data/events.json --agent-url http://localhost:8000/predict
```

## Repository layout

| Directory | Owner | Role |
|-----------|-------|------|
| `agent/` | P1 | FastAPI `/predict`, pipeline, OpenRouter, cost SQLite |
| `retrieval/` | P2 | Search (Tavily/Exa/DDG), cache, query generation |
| `forecasting/` | P3 | Prompts, forecast, JSON parse, market calibration |
| `eval/` | P4 | `backtest.py`, `eval.py`, Brier, return simulator |
| `prompts/` | P3 | Versioned prompt files |
| `data/` | P4 | Events + submissions |

## Docker (Stage 5)

```powershell
docker build -t prophet-agent .
docker run -p 8000:8000 --env-file .env prophet-agent
```

## Linux one-command run

```bash
bash run.sh
```
