#!/bin/zsh
# DAP (Depth Any Panoramas) Core ML モデルのダウンロード
# 取得元: https://huggingface.co/pearsonkyle/DepthAnyPanorama-coreml
#
# 使い方:
#   ./download_model.sh                 # 既定: ~/Library/Application Support/PanorStereo/Models
#   ./download_model.sh /path/to/dir    # 保存先を指定
#
# ※ Google ドライブ同期フォルダ（ワークスペース）には置かないこと（約1.2GB）。
set -euo pipefail

TARGET_DEST="${1:-}"
if [[ -z "$TARGET_DEST" ]]; then
  DEFAULT_DIR="$HOME/Library/Application Support/PanorStereo/Models"
  if mkdir -p "$DEFAULT_DIR" 2>/dev/null; then
    DEST_ROOT="$DEFAULT_DIR"
  else
    DEST_ROOT="/tmp/panor_models"
  fi
else
  DEST_ROOT="$TARGET_DEST"
fi
PKG="$DEST_ROOT/DAPModel.mlpackage"
BASE="https://huggingface.co/pearsonkyle/DepthAnyPanorama-coreml/resolve/main/DAPModel.mlpackage"

mkdir -p "$PKG/Data/com.apple.CoreML/weights"

fetch() {
  local rel="$1"
  local out="$PKG/$rel"
  if [[ -s "$out" ]]; then
    echo "skip (exists): $rel"
    return
  fi
  echo "download: $rel"
  curl -fL --retry 3 -C - -o "$out.part" "$BASE/$rel"
  mv "$out.part" "$out"
}

fetch "Manifest.json"
fetch "Data/com.apple.CoreML/model.mlmodel"
fetch "Data/com.apple.CoreML/weights/weight.bin"

# テスト用パノラマ（任意）
TEST_IMG="$DEST_ROOT/dap_test.png"
if [[ ! -s "$TEST_IMG" ]]; then
  curl -fL --retry 3 -o "$TEST_IMG" \
    "https://huggingface.co/pearsonkyle/DepthAnyPanorama-coreml/resolve/main/test/test.png" || true
fi

echo
echo "完了: $PKG"
du -sh "$PKG"
