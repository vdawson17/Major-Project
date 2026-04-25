# Troubleshooting Guide

## NVIDIA / GPU Issues

**Error:** `FATAL: container creation failed: no nvidia driver found`  
**Fix:** Ensure `--nv` flag is present in the singularity run command. Confirm your SLURM job requested a GPU with `--gres=gpu:1`.

**Error:** `CUDA out of memory`  
**Fix:** Request more GPU memory or use `--device cpu` for testing (slower).

---

## FreeSurfer License Issues

**Error:** `ERROR: Could not find license file`  
**Fix:** Verify the bind path: `--bind /home/$USER/freesurfer_license.txt:/opt/freesurfer/license.txt:ro`. The `:ro` makes it read-only inside the container, which is required.

---

## BIDS Issues

**Error:** `No T1w images found for subject`  
**Fix:** This dataset contains EEG/fNIRS, not MRI. DeepPrep requires T1w MRI. For this dataset, use the pipeline in EEG-only mode or swap to an MRI BIDS dataset.

**Error:** `dataset_description.json not found`  
**Fix:** Ensure `dataset_description.json` exists at the BIDS root (not inside a subject folder).

---

## Singularity Build Issues

**Error:** `ERROR: Failed to create image`  
**Fix:** Check scratch disk quota — the .sif file is ~10 GB. Run `df -h /scratch/$USER`.

**Error:** `Permission denied pulling from Docker Hub`  
**Fix:** No authentication needed for public images. Check network connectivity from the login node.

---

## SLURM Submission Issues

**Error:** `sbatch: error: invalid partition specified`  
**Fix:** Run `sinfo` to list available partitions on your cluster and update `--partition` in the sbatch header.

**Error:** `Job ran but no outputs produced`  
**Fix:** Check the `.err` log file first. Most silent failures are bind mount path mismatches.
