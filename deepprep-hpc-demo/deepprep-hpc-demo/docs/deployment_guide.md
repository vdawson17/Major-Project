# DeepPrep HPC Deployment Guide

## Overview

This guide documents the full workflow for deploying DeepPrep inside a Singularity container on a university HPC cluster (SLURM-managed). It was developed as part of a cyberinfrastructure course project demonstrating containerization and pipeline portability for neuroimaging data.

---

## Prerequisites

| Requirement | Notes |
|---|---|
| HPC cluster access | SLURM scheduler with GPU partition |
| Singularity or Apptainer | Most university clusters have one installed |
| FreeSurfer license | Free at https://surfer.nmr.mgh.harvard.edu/registration.html |
| BIDS-formatted dataset | Validated with bids-validator before use |
| ~15 GB scratch space | For container image + working directory |

---

## Step 1 — Validate Your BIDS Dataset

Before submitting any jobs, confirm your dataset is BIDS-compliant.

```bash
# On your local machine
npm install -g bids-validator
bids-validator data/bids_sample/ --verbose | tee logs/bids_validation.txt
```

Expected: zero errors. Warnings about optional fields are acceptable.

---

## Step 2 — Transfer Files to HPC

```bash
# Transfer your project repo
scp -r deepprep-hpc-demo/ username@hpc.university.edu:/scratch/$USER/

# Transfer FreeSurfer license separately (never commit this to Git)
scp freesurfer_license.txt username@hpc.university.edu:/home/$USER/
```

---

## Step 3 — Build the Singularity Container

SSH into the HPC login node, then:

```bash
cd /scratch/$USER/deepprep-hpc-demo

# Check Singularity/Apptainer is available
module load singularity
singularity --version

# Pull the container (~10 GB download)
bash container/build_container.sh
```

This creates `container/deepprep_24.1.0.sif`. Store it in a shared project directory if multiple users will run it — there is no need for each person to re-download.

---

## Step 4 — Configure the SLURM Job Script

Open `slurm/run_deepprep.sbatch` and update the path variables at the top to match your cluster's filesystem:

```bash
BIDS_DIR="/scratch/$USER/deepprep-hpc-demo/data/bids_sample"
OUTPUT_DIR="/scratch/$USER/deepprep-hpc-demo/data/sample_outputs"
WORK_DIR="/scratch/$USER/deepprep-hpc-demo/work"
FS_LICENSE="/home/$USER/freesurfer_license.txt"
CONTAINER="/scratch/$USER/deepprep-hpc-demo/container/deepprep_24.1.0.sif"
```

Also update the `--partition` name to match your cluster's GPU partition (common names: `gpu`, `gpu-shared`, `a100`, `v100`).

---

## Step 5 — Submit the Job

```bash
# Single subject
sbatch slurm/run_deepprep.sbatch

# All 3 subjects in parallel (array job)
sbatch slurm/run_deepprep_array.sbatch

# Monitor job status
squeue -u $USER

# View live output
tail -f logs/deepprep_<JOBID>.out
```

---

## Step 6 — Verify Outputs

```bash
bash scripts/check_outputs.sh data/sample_outputs sub-001
```

Expected output directory structure after a successful run:

```
data/sample_outputs/
├── deepprep/
│   └── sub-001/
│       ├── anat/          # Preprocessed T1w, brain mask, etc.
│       └── figures/       # QC HTML report images
└── freesurfer/
    └── sub-001/           # Full FreeSurfer recon-all outputs
        ├── mri/
        ├── surf/
        └── label/
```

---

## Bind Mount Reference

| Host Path | Container Path | Purpose |
|---|---|---|
| `$BIDS_DIR` | `/input` | BIDS dataset (read-only) |
| `$OUTPUT_DIR` | `/output` | DeepPrep outputs |
| `$WORK_DIR` | `/work` | Intermediate working files |
| `$FS_LICENSE` | `/opt/freesurfer/license.txt` | FreeSurfer license |

---

## Common Errors and Fixes

See `docs/troubleshooting.md` for the full list. Quick reference:

| Error | Fix |
|---|---|
| `NVIDIA driver not found` | Add `--nv` flag to singularity command |
| `license.txt not found` | Confirm bind path; check FreeSurfer env var |
| `Permission denied on /scratch` | Check cluster scratch quota |
| `BIDS validation errors` | Run bids-validator and fix before submitting |
| `Job timeout` | Increase `--time` in sbatch header |
