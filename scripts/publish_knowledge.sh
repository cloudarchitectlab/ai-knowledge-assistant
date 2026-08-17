# Generates and validates metadata, synchronizes the governed knowledge corpus
# to Amazon S3, starts a Bedrock Knowledge Base ingestion job, and waits for the
# ingestion job to reach a terminal state.

#!/usr/bin/env bash

set -euo pipefail

# -----------------------------------------------------------------------------
# CAL-003 Knowledge Publication Pipeline
#
# Generates and validates metadata, synchronizes the governed knowledge corpus
# to Amazon S3, starts a Bedrock Knowledge Base ingestion job, and waits for the
# ingestion job to reach a terminal state.
# -----------------------------------------------------------------------------

KNOWLEDGE_BASE_ID="2MHJF4FLXN"
DATA_SOURCE_ID="CIPAGFBPAH"
AWS_REGION="us-east-1"
S3_URI="s3://cal-003-ai-knowledge-assistant-knowledge-4c546b83/knowledge/"

POLL_INTERVAL=5

echo
echo "CAL-003 Knowledge Publication"
echo "============================="
echo

# -----------------------------------------------------------------------------
# 1. Generate metadata
# -----------------------------------------------------------------------------

echo "[1/7] Generating metadata..."

python3 scripts/generate_metadata.py

echo
echo "Metadata generation: PASS"
echo

# -----------------------------------------------------------------------------
# 2. Validate metadata governance
# -----------------------------------------------------------------------------

echo "[2/7] Validating metadata governance..."

python3 scripts/validate_metadata.py

echo
echo "Metadata validation: PASS"
echo

# -----------------------------------------------------------------------------
# 3. Remove non-knowledge artifacts from published S3 corpus
# -----------------------------------------------------------------------------

echo "[3/7] Cleaning non-knowledge artifacts from S3..."

aws s3 rm "$S3_URI" \
  --recursive \
  --exclude "*" \
  --include "*.DS_Store"

aws s3 rm "$S3_URI" \
  --recursive \
  --exclude "*" \
  --include "*.gitkeep"

echo
echo "S3 corpus hygiene: PASS"
echo

# -----------------------------------------------------------------------------
# 4. Synchronize governed knowledge to S3
# -----------------------------------------------------------------------------

echo "[4/7] Synchronizing knowledge corpus to S3..."

aws s3 sync \
  knowledge/ \
  "$S3_URI" \
  --delete \
  --exclude ".DS_Store" \
  --exclude "*/.DS_Store" \
  --exclude ".gitkeep" \
  --exclude "*/.gitkeep"

echo
echo "S3 synchronization: PASS"
echo

# -----------------------------------------------------------------------------
# 5. Start Bedrock Knowledge Base ingestion
# -----------------------------------------------------------------------------

echo "[5/7] Starting Bedrock ingestion job..."

JOB_ID=$(
  aws bedrock-agent start-ingestion-job \
    --knowledge-base-id "$KNOWLEDGE_BASE_ID" \
    --data-source-id "$DATA_SOURCE_ID" \
    --region "$AWS_REGION" \
    --query 'ingestionJob.ingestionJobId' \
    --output text
)

if [[ -z "$JOB_ID" || "$JOB_ID" == "None" ]]; then
  echo "ERROR: Bedrock did not return an ingestion job ID."
  exit 1
fi

echo "Ingestion job ID: $JOB_ID"
echo

# -----------------------------------------------------------------------------
# 6. Wait for ingestion completion
# -----------------------------------------------------------------------------

echo "[6/7] Waiting for ingestion job..."

while true; do

  STATUS=$(
    aws bedrock-agent get-ingestion-job \
      --knowledge-base-id "$KNOWLEDGE_BASE_ID" \
      --data-source-id "$DATA_SOURCE_ID" \
      --ingestion-job-id "$JOB_ID" \
      --region "$AWS_REGION" \
      --query 'ingestionJob.status' \
      --output text
  )

  echo "Ingestion status: $STATUS"

  case "$STATUS" in

    COMPLETE)
      echo
      echo "Bedrock ingestion: PASS"
      break
      ;;

    FAILED|STOPPED)
      echo
      echo "ERROR: Bedrock ingestion ended with status: $STATUS"
      echo
      echo "Ingestion details:"

      aws bedrock-agent get-ingestion-job \
        --knowledge-base-id "$KNOWLEDGE_BASE_ID" \
        --data-source-id "$DATA_SOURCE_ID" \
        --ingestion-job-id "$JOB_ID" \
        --region "$AWS_REGION"

      exit 1
      ;;

    STARTING|IN_PROGRESS)
      sleep "$POLL_INTERVAL"
      ;;

    *)
      echo
      echo "ERROR: Unexpected ingestion status: $STATUS"
      exit 1
      ;;

  esac

done

# -----------------------------------------------------------------------------
# 6. Report final ingestion statistics
# -----------------------------------------------------------------------------

echo
echo "Ingestion statistics:"
echo

aws bedrock-agent get-ingestion-job \
  --knowledge-base-id "$KNOWLEDGE_BASE_ID" \
  --data-source-id "$DATA_SOURCE_ID" \
  --ingestion-job-id "$JOB_ID" \
  --region "$AWS_REGION" \
  --query 'ingestionJob.statistics'

# -----------------------------------------------------------------------------
# 7. Post-ingestion retrieval smoke test
# -----------------------------------------------------------------------------

echo
echo "[7/7] Running post-ingestion retrieval smoke test..."

SMOKE_QUERY="What is the purpose of the CAL-003 Knowledge Authority Model?"
EXPECTED_SOURCE="knowledge-authority-model.md"

SMOKE_RESULT=$(
  aws bedrock-agent-runtime retrieve \
    --knowledge-base-id "$KNOWLEDGE_BASE_ID" \
    --retrieval-query "{
      \"text\": \"$SMOKE_QUERY\"
    }" \
    --retrieval-configuration '{
      "vectorSearchConfiguration": {
        "numberOfResults": 5
      }
    }' \
    --region "$AWS_REGION"
)

RESULT_COUNT=$(
  echo "$SMOKE_RESULT" | \
  python3 -c 'import json,sys; print(len(json.load(sys.stdin).get("retrievalResults", [])))'
)

if [[ "$RESULT_COUNT" -eq 0 ]]; then
  echo
  echo "ERROR: Smoke test returned no retrieval results."
  exit 1
fi

if ! echo "$SMOKE_RESULT" | grep -q "$EXPECTED_SOURCE"; then
  echo
  echo "ERROR: Smoke test did not retrieve expected source: $EXPECTED_SOURCE"
  exit 1
fi

TOP_SCORE=$(
  echo "$SMOKE_RESULT" | \
  python3 -c '
import json, sys
data = json.load(sys.stdin)
results = data.get("retrievalResults", [])
print(results[0].get("score", "unknown") if results else "unknown")
'
)

echo "Smoke query:     $SMOKE_QUERY"
echo "Results:         $RESULT_COUNT"
echo "Expected source: $EXPECTED_SOURCE"
echo "Top score:       $TOP_SCORE"

echo
echo "Retrieval smoke test: PASS"

echo
echo "======================================"
echo "CAL-003 KNOWLEDGE PUBLICATION: SUCCESS"
echo "======================================"
echo
echo "Knowledge Base: $KNOWLEDGE_BASE_ID"
echo "Data Source:    $DATA_SOURCE_ID"
echo "Ingestion Job:  $JOB_ID"
echo