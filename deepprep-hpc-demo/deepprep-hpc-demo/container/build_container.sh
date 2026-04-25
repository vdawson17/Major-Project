#!/bin/bash
# ============================================================
# build_container.sh
# Pulls DeepPrep Docker image and converts to Singularity .sif
# Run this on the HPC login node (requires Singularity/Apptainer)
# ============================================================

set -euo pipefail

VERSION="24.1.0"
IMAGE_NAME="deepprep_${VERSION}.sif"

echo "=== Building DeepPrep Singularity Image ==="
echo "Version: $VERSION"
echo "Output:  $(pwd)/container/${IMAGE_NAME}"
echo ""
echo "NOTE: This downloads ~10GB. Run from scratch filesystem."
echo "      Recommended: cd /scratch/\$USER before running."
echo ""

singularity pull \
    --name "container/${IMAGE_NAME}" \
    docker://pbfslab/deepprep:${VERSION}

echo ""
echo "✓ Container built: container/${IMAGE_NAME}"
echo "  Store in shared project dir to avoid repeated downloads."
