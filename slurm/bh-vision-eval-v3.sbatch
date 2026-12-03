#!/bin/bash
#SBATCH --job-name=bh-vision-eval-v3
#SBATCH --account=<LUMI_PROJECT>  # submituj s: sbatch --account="$LUMI_PROJECT"
#SBATCH --partition=dev-g
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=7
#SBATCH --gpus-per-task=1
#SBATCH --time=01:00:00
#SBATCH --output=bh-vision-eval-v3-%j.out
# BH-Vision eval v3/v4 — PEFT adapter + checkpointi (sve kao --adapter uz isti base).
# Upotreba: sbatch bh-vision-eval-v3.sbatch <job-dir> [adapter] [max-samples] [eval-jsonl] [outtag] [base]
# Eval default v03-val; held-out: ... out/adapter-smo2b-v3 data/heldout-v01/eval.jsonl
set -euo pipefail
: "${LUMI_PROJECT:?postavi LUMI_PROJECT=<tvoj-LUMI-projekt>}"
JOBDIR="${1:?upotreba: sbatch bh-vision-eval-v3.sbatch <job-dir> [adapter] [max-samples] [eval] [outtag]}"
ADPART="${2:-out/adapter-smo2b-v1}"
AD="/job/$ADPART"
MAXN="${3:-0}"
EVALJSON="${4:-data/synth3/val.jsonl}"
OUTTAG="${5:-}"
BASE="${6:-HuggingFaceTB/SmolVLM2-2.2B-Instruct}"
SYSTEM="${7:-}"
TRC="${8:-0}"
TRCFLAG=""
[ "$TRC" = "1" ] && TRCFLAG="--trust-remote-code"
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
run_eval() { # $1=adapter-subdir ("" = final) $2=out-json
  # Napomena: bez -f provjere — /job postoji samo UNUTAR kontejnera, provjera na hostu uvijek padne.
  srun --unbuffered singularity exec -B "$JOBDIR:/job" -B /scratch:/scratch "$SIF" \
    python -u /job/training/eval.py --adapter "$AD/$1" \
      --base "$BASE" --eval "/job/$EVALJSON" --system "$SYSTEM" $TRCFLAG \
      --max-samples "$MAXN" --out "/job/out/$2" || echo "EVAL-FAIL $1"
}
PFX=$(basename "$ADPART")$OUTTAG
run_eval "" "eval-$PFX-final.json"
for ck in 30 60 90 120; do run_eval "checkpoint-$ck" "eval-$PFX-ckpt$ck.json"; done
echo EVAL_DONE
