#!/bin/zsh
# DAP ベンチマーク実行用ワンストップスクリプト
#
# モデルの存在を確認し（なければダウンロード案内または自動ダウンロード）、
# テスト用パノラマ画像を取得して、各コンピュート構成のベンチマークを実行します。
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
cd "$SCRIPT_DIR"

echo "================================================================================"
echo "  PANOR Stereo - DAP Core ML 実機ベンチマーク スクリプト"
echo "================================================================================"

# 1. ビルド確認
if [[ ! -x "./dap_benchmark" ]]; then
  echo "▶︎ バイナリをビルド中..."
  ./build.sh
fi

# 2. モデル探索
MODEL_LOCATIONS=(
  "$HOME/Library/Application Support/PanorStereo/Models/DAPModel.mlpackage"
  "$HOME/Library/Application Support/DepthStereo/Models/DAPModel.mlpackage"
  "/tmp/panor_models/DAPModel.mlpackage"
  "./DAPModel.mlpackage"
)

FOUND_MODEL=""
for p in "${MODEL_LOCATIONS[@]}"; do
  if [[ -d "$p" && -s "$p/Data/com.apple.CoreML/model.mlmodel" ]]; then
    FOUND_MODEL="$p"
    break
  fi
done

if [[ -z "$FOUND_MODEL" ]]; then
  TARGET_DIR="/tmp/panor_models"
  echo "⚠️ モデルが見つかりません。"
  echo "   $TARGET_DIR にダウンロードしますか？ (約1.2GB)"
  echo "   ダウンロードを開始します..."
  ./download_model.sh "$TARGET_DIR"
  FOUND_MODEL="$TARGET_DIR/DAPModel.mlpackage"
fi

echo "✓ モデル: $FOUND_MODEL"

# 3. テスト画像探索
TEST_IMAGE="${1:-}"
if [[ -z "$TEST_IMAGE" ]]; then
  DEFAULT_TEST="./test_panorama.png"
  if [[ ! -s "$DEFAULT_TEST" ]]; then
    echo "▶︎ 公式テストパノラマ画像をダウンロード中..."
    curl -fL --retry 3 -o "$DEFAULT_TEST" \
      "https://huggingface.co/pearsonkyle/DepthAnyPanorama-coreml/resolve/main/test/test.png"
  fi
  TEST_IMAGE="$DEFAULT_TEST"
fi

echo "✓ テスト画像: $TEST_IMAGE"

# 4. 出力先
OUTPUT_DIR="./dap_bench_output"
mkdir -p "$OUTPUT_DIR"

echo
echo "▶︎ ベンチマークを開始します (反復: 5回)..."
echo

./dap_benchmark \
  -m "$FOUND_MODEL" \
  -i "$TEST_IMAGE" \
  -o "$OUTPUT_DIR" \
  -n 5

echo
echo "================================================================================"
echo "✓ ベンチマーク完了！"
echo "  生成された深度マップ画像:"
ls -lh "$OUTPUT_DIR"
echo "================================================================================"
