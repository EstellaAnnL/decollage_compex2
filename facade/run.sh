#!/usr/bin/env bash
# DECOLLAGE on facades: every step, run from anywhere (it cds to the repository root).
#
#   bash facade/run.sh setup            .venv with the packages + build the original cutils helper (once)
#   bash facade/run.sh data             facade cases -> data/facade/, data/facade_test/ + splits/ (original layout)
#   bash facade/run.sh show B006_mixAB  3D window of a case / building / facade/examples/my_building.json
#   bash facade/run.sh check            1-epoch training on 3 styles, 64 augmentations (is everything wired?)
#   bash facade/run.sh train            the original training command (EPOCHS=20, 16 -> 256)
#   bash facade/run.sh test             the original --test with --assign: A/B styles and the swap
#   bash facade/run.sh evaluate         measure the outputs, 3D viewers, validation report
#   bash facade/run.sh preview <step>   re-show a step's summary page
#   bash facade/run.sh notebooks        rewrite facade/notebooks/: every .py as a notebook to read cell by cell
#
# Every step prints the exact original command it runs, writes facade/preview/<step>.html and opens it
# (PREVIEW_OPEN=0 to only print). Logs: facade/logs/<step>.log.
# Test styles: BAL=facade_B000_balcony LOG=facade_B000_loggia (any names in splits/style_seg_facade_30.txt).
set -euo pipefail
cd "$(dirname "$0")/.."
PY=.venv/bin/python
EPOCHS=${EPOCHS:-20}
BAL=${BAL:-facade_B000_balcony}
LOG=${LOG:-facade_B000_loggia}
export PYTHONDONTWRITEBYTECODE=1 PYTORCH_ENABLE_MPS_FALLBACK=1
export PYTHONUNBUFFERED=1   # print progress as it happens (output piped to tee is otherwise held back)
# CPU by default: MPS caches 2-4 GB per input shape and runs out of memory on the many facade shapes.
# DEVICE=mps uses the Apple GPU (fine for the small check, not for train).
export FACADE_DEVICE=${DEVICE:-cpu}
mkdir -p facade/logs

need_venv() { [ -x "$PY" ] || { echo "no .venv yet: run  bash facade/run.sh setup"; exit 1; }; }
need_data() { [ -f data/facade/export.json ] || { echo "no data yet: run  bash facade/run.sh data"; exit 1; }; }
preview() {
  local open=""; [ "${PREVIEW_OPEN:-1}" = "1" ] && open="--open"
  python3 facade/facade.py preview "$1" $open || true
}
run() { echo "+ $*"; "$@"; }
# Training at 16 -> 256 needs far more memory than a 16 GB Mac has (measured: 36 GB and rising; see FACADE.md).
need_ram() {
  [ "$(uname)" = Darwin ] || return 0
  local gb=$(( $(sysctl -n hw.memsize) / 1073741824 ))
  if [ "$gb" -lt 48 ] && [ "${FORCE:-0}" != 1 ]; then
    echo "This Mac has ${gb} GB. DECOLLAGE training at 16 -> 256 needs about 48 GB or more (measured here: 36 GB and"
    echo "still rising, then hours of swapping). Train on a larger machine; see facade/FACADE.md, 'Time and memory'."
    echo "FORCE=1 bash facade/run.sh $1   runs it anyway."
    exit 1
  fi
}

STYLE=style_seg_facade_30
step=${1:-help}
case "$step" in
  setup)
    [ -x "$PY" ] || run python3 -m venv .venv
    run "$PY" -m pip install --upgrade pip
    run "$PY" -m pip install -r facade/requirements.txt
    run "$PY" setup.py build_ext --inplace            # the original build of cutils.pyx
    preview setup ;;
  data)
    need_venv
    run "$PY" facade/facade.py data "${@:2}" 2>&1 | tee facade/logs/data.log
    preview data ;;
  show)
    [ -n "${2:-}" ] || { echo "usage: bash facade/run.sh show B006_mixAB | B006 | facade/examples/my_building.json"; exit 1; }
    python3 facade/facade.py show "${@:2}" ;;
  check)
    need_venv; need_data; need_ram check
    FACADE_NUM_AUGMENTATION=64 run "$PY" main.py --data_style style_seg_facade_check --data_content dummy --data_dir ./data/facade/ \
      --alpha 0.5 --beta 10.0 --input_size 16 --output_size 256 --train --epoch 1 \
      --sample_dir samples/check 2>&1 | tee facade/logs/check.log
    preview check ;;
  train)
    need_venv; need_data; need_ram train
    run "$PY" main.py --data_style $STYLE --data_content dummy --data_dir ./data/facade/ \
      --alpha 0.5 --beta 10.0 --input_size 16 --output_size 256 --train --epoch "$EPOCHS" \
      --sample_dir samples/train 2>&1 | tee facade/logs/train.log
    preview train ;;
  test)
    need_venv; need_data
    CK=${CK:-$(ls -t checkpoint/${STYLE}_ae/IM_AE.model-*.pth 2>/dev/null | head -1 | sed 's#^checkpoint/##')}
    [ -n "$CK" ] || { echo "no checkpoint in checkpoint/${STYLE}_ae/: run  bash facade/run.sh train"; exit 1; }
    rm -rf samples/test
    run "$PY" main.py --data_style $STYLE --data_content dummy --data_dir ./data/facade/ \
      --input_size 16 --output_size 256 --test --checkpoint_model "$CK" --sample_dir samples/test \
      --assign "A=$BAL,B=$LOG;A=$LOG,B=$BAL" 2>&1 | tee facade/logs/test.log
    preview test ;;
  evaluate)
    need_venv
    run "$PY" facade/facade.py evaluate --sample_dir samples/test 2>&1 | tee facade/logs/evaluate.log || true
    preview evaluate ;;
  notebooks)
    run python3 facade/toolkit/make_notebooks.py ;;
  preview)
    PREVIEW_OPEN=${PREVIEW_OPEN:-1} preview "${2:?usage: bash facade/run.sh preview setup|data|check|train|test|evaluate}" ;;
  *)
    sed -n '2,16p' facade/run.sh | sed 's/^# \{0,1\}//' ;;
esac
