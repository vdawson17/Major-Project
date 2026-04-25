#!/bin/bash
#SBATCH --job-name=deepprep_array
#SBATCH --output=logs/deepprep_%A_%a.out
#SBATCH --error=logs/deepprep_%A_%a.err
#SBATCH --time=02:00:00
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --gres=gpu:1
#SBATCH --partition=gpu
#SBATCH --array=1-3

# ============================================================
# run_deepprep_array.sbatch — Process all 3 subjects in parallel
# Each array task processes one subject independently.
# Submit with: sbatch slurm/run_deepprep_array.sbatch
# ============================================================

BIDS_DIR="/scratch/$USER/deepprep-hpc-demo/data/bids_sample"
OUTPUT_DIR="/scratch/$USER/deepprep-hpc-demo/data/sample_outputs"
WORK_DIR="/scratch/$USER/deepprep-hpc-demo/work/${SLURM_ARRAY_TASK_ID}"
FS_LICENSE="/home/$USER/freesurfer_license.txt"
CONTAINER="/scratch/$USER/deepprep-hpc-demo/container/deepprep_24.1.0.sif"

SUBJECT=$(printf "%03d" "$SLURM_ARRAY_TASK_ID")

module purge
module load singularity

mkdir -p "$OUTPUT_DIR" "$WORK_DIR" logs/

echo "Array task $SLURM_ARRAY_TASK_ID — Processing sub-${SUBJECT} at $(date)"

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
    --work_dir /work \
    --device cuda

echo "Completed sub-${SUBJECT} at $(date)"
