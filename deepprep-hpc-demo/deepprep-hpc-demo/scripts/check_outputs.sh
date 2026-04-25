#!/bin/bash
# ============================================================
# check_outputs.sh
# Verifies DeepPrep output structure after a run completes.
# Usage: bash scripts/check_outputs.sh [output_dir] [subject]
# ============================================================

OUTPUT_DIR="${1:-$(pwd)/data/sample_outputs}"
SUBJECT="${2:-sub-001}"

echo "=== DeepPrep Output Check ==="
echo "Subject: $SUBJECT"
echo ""

EXPECTED=(
    "deepprep/${SUBJECT}/anat"
    "deepprep/${SUBJECT}/figures"
    "freesurfer/${SUBJECT}"
)

ALL_GOOD=true
for dir in "${EXPECTED[@]}"; do
    if [ -d "${OUTPUT_DIR}/${dir}" ]; then
        FILE_COUNT=$(find "${OUTPUT_DIR}/${dir}" -type f | wc -l)
        echo "✓ Found: $dir ($FILE_COUNT files)"
    else
        echo "✗ Missing: $dir"
        ALL_GOOD=false
    fi
done

echo ""
if $ALL_GOOD; then
    echo "All expected output directories present."
else
    echo "Some outputs missing — check logs for errors."
fi
