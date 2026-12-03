#!/bin/bash
#SBATCH --job-name=bh-vision-eval-base
#SBATCH --account=<LUMI_PROJECT>  # submituj s: sbatch --account="$LUMI_PROJECT"
#SBATCH --partition=dev-g
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=7
#SBATCH --gpus-per-task=1
#SBATCH --time=01:00:00
#SBATCH --output=bh-vision-eval-base-%j.out
# BH-Vision eval — adapter vs val set, rezultat u eval.json. Brz posao (10-30 min).
# Upotreba: sbatch bh-vision-eval-base.sbatch <job-dir> [max-samples, default 0=svi] [eval-jsonl] [out-json]
set -euo pipefail
: "${LUMI_PROJECT:?postavi LUMI_PROJECT=<tvoj-LUMI-projekt>}"
JOBDIR="${1:?upotreba: sbatch bh-vision-eval-base.sbatch <job-dir> [max-samples] [eval] [out]}"
MAXN="${2:-0}"
EVALJSON="${3:-data/synth3/val.jsonl}"
OUTJSON="${4:-out/eval-base-2b-v1.json}"
BASE="${5:-HuggingFaceTB/SmolVLM2-2.2B-Instruct}"
SYSTEM="${6:-}"
module purge
module load Local-LAIF lumi-aif-singularity-bindings
export SIF=/appl/local/laifs/containers/lumi-multitorch-latest.sif
export PYLIBS=/scratch/$LUMI_PROJECT/bh-vision/pylibs
export HF_HUB_CACHE=/scratch/$LUMI_PROJECT/bh-vision/hfcache
export HF_DATASETS_CACHE=/scratch/$LUMI_PROJECT/bh-vision/hfds
export TMPDIR=/scratch/$LUMI_PROJECT/bh-vision/tmp
export SINGULARITYENV_HF_HUB_CACHE="$HF_HUB_CACHE"
export SINGULARITYENV_HF_DATASETS_CACHE="$HF_DATASETS_CACHE"
export SINGULARITYENV_TMPDIR="$TMPDIR"
export SINGULARITYENV_PYTHONPATH="$PYLIBS"
cd "$JOBDIR"
srun --unbuffered singularity exec -B "$JOBDIR:/job" -B /scratch:/scratch "$SIF" \
  python -u /job/training/eval.py \
    --base "$BASE" --eval "/job/$EVALJSON" --system "$SYSTEM" \
    --max-samples "$MAXN" --out "/job/$OUTJSON"
echo EVAL_DONE
