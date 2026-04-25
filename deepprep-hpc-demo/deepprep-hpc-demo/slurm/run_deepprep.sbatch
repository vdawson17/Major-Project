#!/bin/bash
#SBATCH --job-name=deepprep
#SBATCH --output=logs/deepprep_%j.out
#SBATCH --error=logs/deepprep_%j.err
#SBATCH --time=02:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --gres=gpu:1
#SBATCH --partition=gpu

# ============================================================
# run_deepprep.sbatch — Single subject DeepPrep SLURM job
# Submit with: sbatch slurm/run_deepprep.sbatch
# ============================================================

# --- Edit these paths for your cluster ---
BIDS_DIR="/scratch/$USER/deepprep-hpc-demo/data/bids_sample"
OUTPUT_DIR="/scratch/$USER/deepprep-hpc-demo/data/sample_outputs"
WORK_DIR="/scratch/$USER/deepprep-hpc-demo/work"
FS_LICENSE="/home/$USER/freesurfer_license.txt"
CONTAINER="/scratch/$USER/deepprep-hpc-demo/container/deepprep_24.1.0.sif"
SUBJECT="001"

# --- Load cluster modules ---
module purge
module load singularity   # or: module load apptainer

mkdir -p "$OUTPUT_DIR" "$WORK_DIR" logs/

echo "=== DeepPrep SLURM Job ==="
echo "Job ID:  $SLURM_JOB_ID"
echo "Node:    $SLURMD_NODENAME"
echo "Subject: sub-${SUBJECT}"
echo "Started: $(date)"
echo ""

singularity run \
    --nv \
    --cleanenv \
    --bind "${BIDS_DIR}:/input:ro" \
    --bind "${OUTPUT_DIR}:/output" \
    --bind "${WORK_DIR}:/work" \
    --bind "${FS_LICENSE}:/opt/freesurfer/license.txt:ro" \
    "${CONTAINER}" \
    /input /output participant \
    --participant_label "${SUBJECT}" \
    --bold_only false \
    --work_dir /work \
    --device cuda

echo ""
echo "Finished: $(date)"
echo "=== Job complete ==="
