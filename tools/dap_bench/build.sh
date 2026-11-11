#!/bin/zsh
# DAPBenchmark ビルドスクリプト
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
cd "$SCRIPT_DIR"

CACHE_DIR="/tmp/swift_module_cache_panor"
mkdir -p "$CACHE_DIR"

echo "=== DAPBenchmark のビルド中 (Apple Silicon 最適化 -O) ==="

swiftc -O \
  -module-cache-path "$CACHE_DIR" \
  -parse-as-library \
  -o dap_benchmark DAPBenchmark.swift \
  -framework CoreML \
  -framework Vision \
  -framework CoreImage \
  -framework CoreGraphics \
  -framework AppKit

chmod +x dap_benchmark
echo "✓ ビルド成功: $SCRIPT_DIR/dap_benchmark"
ls -lh dap_benchmark
