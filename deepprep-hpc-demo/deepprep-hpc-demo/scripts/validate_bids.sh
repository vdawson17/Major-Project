#!/bin/bash
# ============================================================
# validate_bids.sh
# Validates BIDS dataset structure before submitting HPC jobs.
# Usage: bash scripts/validate_bids.sh [path/to/bids_dir]
# ============================================================

set -euo pipefail

BIDS_DIR="${1:-$(pwd)/data/bids_sample}"
LOG_DIR="$(pwd)/logs"

mkdir -p "$LOG_DIR"

echo "=== BIDS Validation ==="
echo "Dataset:   $BIDS_DIR"
echo "Timestamp: $(date)"
echo ""

bids-validator "$BIDS_DIR" --verbose 2>&1 | tee "$LOG_DIR/bids_validation.txt"

if [ ${PIPESTATUS[0]} -eq 0 ]; then
    echo ""
    echo "✓ BIDS validation passed. Safe to proceed."
else
    echo ""
    echo "✗ BIDS validation found issues. Review $LOG_DIR/bids_validation.txt"
    exit 1
fi
