#!/usr/bin/env bash
# End-to-end pipeline runner for Hidden Coordination Detection (Project I2)
# Uses Relate by Neo4j (v1.4.0) as the embedded graph engine.
#
# Usage:
#   ./run.sh            # Run the full pipeline (once all team components are implemented)
#   ./run.sh --example  # Run the investigative agent and benchmark on data/exemple/

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

MODE="${1:-full}"

if [[ "$MODE" == "--example" ]]; then
  echo "[I2] Running investigative agent on sample dataset (data/exemple/)..."
  python3 agent/investigate.py \
    --signals data/exemple/signaux.jsonl \
    --verdicts data/exemple/verdicts.json \
    --config config/seuils.json \
    --output data/exemple/rapport.md

  echo "[I2] Running benchmark on sample dataset (data/exemple/)..."
  python3 agent/benchmark.py \
    --signals data/exemple/signaux.jsonl \
    --verdicts data/exemple/verdicts.json \
    --ground-truth data/exemple/ground_truth.json \
    --config config/seuils.json
  exit 0
fi

echo "[I2] Starting full pipeline..."

# ---------------------------------------------------------------------------
# Stage 1: Synthetic data generation (generateur/)
# Produces one CSV file per entity/relationship type under data/
# plus a separate ground_truth.json file (NEVER loaded into Relate).
# ---------------------------------------------------------------------------
# python3 generateur/generate.py --output data/

# ---------------------------------------------------------------------------
# Stage 2: Graph ingestion into Relate v1.4.0 (ingestion/)
# Loads CSV entities and relationships into the single-file Relate database.
# Ground truth is strictly excluded from the graph.
# ---------------------------------------------------------------------------
# python3 ingestion/ingest.py --input data/ --db data/coordination.relate

# ---------------------------------------------------------------------------
# Stage 3: Detection engine via Cypher queries (requetes/)
# Reads thresholds from config/seuils.json and outputs:
#   - data/signaux.jsonl  (one JSON object per account x signal with raw evidence)
#   - data/verdicts.json  (coordinated accounts, scores, triggered signals, cluster)
# ---------------------------------------------------------------------------
# python3 requetes/detect.py --db data/coordination.relate --config config/seuils.json --output data/

# ---------------------------------------------------------------------------
# Stage 4: Investigative agent & report generation (agent/)
# Reads signaux.jsonl and verdicts.json, assembles evidence paths per
# coordinated account, and writes a natural-language report (rapport.md).
# ---------------------------------------------------------------------------
# python3 agent/investigate.py \
#   --signals data/signaux.jsonl \
#   --verdicts data/verdicts.json \
#   --config config/seuils.json \
#   --output rapport.md

# ---------------------------------------------------------------------------
# Stage 5: Benchmark evaluation (agent/benchmark.py)
# Compares multi-signal verdicts.json against ground_truth.json and against
# a naive single-signal baseline (co-amplification only).
# ---------------------------------------------------------------------------
# python3 agent/benchmark.py \
#   --signals data/signaux.jsonl \
#   --verdicts data/verdicts.json \
#   --ground-truth data/ground_truth.json \
#   --config config/seuils.json

# ---------------------------------------------------------------------------
# Stage 6: Graph & cluster visualization (viz/)
# Generates visual views of detected coordination clusters and timelines.
# ---------------------------------------------------------------------------
# python3 viz/render.py --signals data/signaux.jsonl --verdicts data/verdicts.json --output viz/out/

echo "[I2] Pipeline skeleton complete. Use './run.sh --example' to run the working agent and benchmark on data/exemple/."
