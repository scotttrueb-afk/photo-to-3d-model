#!/usr/bin/env bash
# One photo in, a textured 3D model out, on a plain CPU (no GPU needed).
# Usage: ./run.sh path/to/photo.jpg [output-dir]
# Expect roughly 8 minutes on an 8-core CPU, plus a one-time download of the model files.
set -euo pipefail

PHOTO="${1:?usage: ./run.sh path/to/photo.jpg [output-dir]}"
OUT="${2:-output}"
HERE="$(cd "$(dirname "$0")" && pwd)"
PHOTO="$(realpath "$PHOTO")"   # resolve before we change directory
OUT="$(realpath -m "$OUT")"
WORK="$HERE/.work"          # git-ignored: the TripoSR checkout and the Python environment
COMMIT="$(tr -d '[:space:]' < "$HERE/TRIPOSR_COMMIT")"

PYTHON="${PYTHON:-python3}"
# TripoSR pins old library versions (Pillow 10.1, transformers 4.35) that do not install on Python 3.13+.
if ! "$PYTHON" -c 'import sys; sys.exit(0 if (3,10) <= sys.version_info[:2] <= (3,12) else 1)'; then
  echo "Need Python 3.10, 3.11 or 3.12 (found: $("$PYTHON" --version 2>&1))." >&2
  echo "Point PYTHON at one, e.g.  PYTHON=python3.11 ./run.sh photo.jpg" >&2
  exit 1
fi

mkdir -p "$WORK"
if [ ! -d "$WORK/TripoSR" ]; then
  git clone https://github.com/VAST-AI-Research/TripoSR "$WORK/TripoSR"
fi
cd "$WORK/TripoSR"
git checkout --quiet "$COMMIT"
# Apply our CPU patch once (it swaps torchmcubes for scikit-image's marching cubes and pins rembg's u2net model).
if ! git apply --check -R "$HERE/patches/triposr-cpu-no-torchmcubes.patch" 2>/dev/null; then
  git apply "$HERE/patches/triposr-cpu-no-torchmcubes.patch"
fi

if [ ! -d "$WORK/venv" ]; then
  "$PYTHON" -m venv "$WORK/venv"
  # shellcheck disable=SC1091
  . "$WORK/venv/bin/activate"
  python -m pip install --upgrade pip
  python -m pip install torch --index-url https://download.pytorch.org/whl/cpu
  # torchmcubes needs a compiler and is not used after the patch, so drop it. Add scikit-image instead.
  grep -v torchmcubes requirements.txt > "$WORK/requirements-cpu.txt"
  echo "scikit-image" >> "$WORK/requirements-cpu.txt"
  echo "onnxruntime" >> "$WORK/requirements-cpu.txt"
  python -m pip install -r "$WORK/requirements-cpu.txt"
else
  # shellcheck disable=SC1091
  . "$WORK/venv/bin/activate"
fi

python run.py "$PHOTO" --output-dir "$OUT" --bake-texture --device cpu
echo "Done. Look in: $OUT/0/  (mesh.obj + texture.png). Make a .glb with: $WORK/venv/bin/python scripts/convert_to_glb.py $OUT/0/mesh.obj model.glb"
