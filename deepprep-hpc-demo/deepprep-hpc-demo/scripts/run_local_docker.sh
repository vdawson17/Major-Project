#!/bin/bash
# ============================================================
# run_local_docker.sh
# Runs DeepPrep locally via Docker for prototyping/testing.
# Mirrors the exact bind-mount structure used in the
# Singularity/SLURM deployment on HPC.
#
# Usage: bash scripts/run_local_docker.sh
# ============================================================

set -euo pipefail

BIDS_DIR="$(pwd)/data/bids_sample"
OUTPUT_DIR="$(pwd)/data/sample_outputs"
WORK_DIR="$(pwd)/work"
FS_LICENSE="$(pwd)/freesurfer_license.txt"
SUBJECT="sub-001"
DEEPPREP_VERSION="24.1.0"

echo "=== DeepPrep Local Docker Test ==="
echo "Subject:    $SUBJECT"
echo "BIDS dir:   $BIDS_DIR"
echo "Output dir: $OUTPUT_DIR"
echo ""

if [ ! -d "$BIDS_DIR" ]; then
    echo "ERROR: BIDS directory not found at $BIDS_DIR"
    exit 1
fi

if [ ! -f "$FS_LICENSE" ]; then
    echo "ERROR: FreeSurfer license not found at $FS_LICENSE"
    echo "Get one free at: https://surfer.nmr.mgh.harvard.edu/registration.html"
    exit 1
fi

mkdir -p "$OUTPUT_DIR" "$WORK_DIR"

echo "Starting DeepPrep container..."
docker run --rm \
    --gpus all \
    -v "${BIDS_DIR}:/input:ro" \
    -v "${OUTPUT_DIR}:/output" \
    -v "${WORK_DIR}:/work" \
    -v "${FS_LICENSE}:/opt/freesurfer/license.txt:ro" \
    pbfslab/deepprep:${DEEPPREP_VERSION} \
    /input \
    /output \
    participant \
    --participant_label "${SUBJECT#sub-}" \
    --bold_only false \
    --work_dir /work \
    --device cuda

echo ""
echo "=== Run complete ==="
echo "Outputs written to: $OUTPUT_DIR"
