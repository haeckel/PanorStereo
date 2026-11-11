# DAP (Depth Any Panoramas) Core ML 実機ベンチマーク・検証ツール

Apple Silicon Mac 上で、360度Equirectangularパノラマ深度推定基盤モデル「**DAP (Depth Any Panoramas)**」の Core ML 版（`DAPModel.mlpackage`）を直接実行し、推論速度・メモリ消費・シーム境界不連続度・各種コンピュートユニットの挙動を計測・検証するためのスタンドアロン CLI ツールです。

---

## 🚀 測定・検証項目

1. **コールドスタート時間**:
   - `MLModel.compileModel`（初回のみ）および `MLModel` ロード・初期化時間（ms）
2. **コンピュート構成別の推論レイテンシ & FPS**:
   - `All (Apple Neural Engine + GPU + CPU)`（標準）
   - `CPU & Neural Engine`
   - `CPU & GPU`
3. **シングルパス vs シーム補正デュアルパスの比較**:
   - **Single Pass**: 単一推論（1536×768）
   - **Dual Pass (Seam Fixed)**: 水平50%シフト推論＋フェザーブレンディングによる左右境界シーム段差解消
4. **メモリ使用量 (Resident Memory / ピークメモリ)**:
   - モデル読込前、読込後、推論実行中のプロセス常駐メモリ（MB）
5. **シーム不連続度（左右境界段差）の定量評価**:
   - パノラマ左右端（x=0 と x=W-1）の深度値の平均絶対段差（m）
6. **深度マップ画像の出力**:
   - `depth_single_16bit.png` / `depth_seamfixed_16bit.png`: 16-bit Lossless Grayscale
   - `depth_single_turbo.png` / `depth_seamfixed_turbo.png`: Google Turbo カラーマップ可視化

---

## 🛠️ クイックスタート

### 1. ベンチマークの一括実行

```bash
cd tools/dap_bench
./run_bench.sh
```

※ モデル（約1.2GB）やテスト画像が存在しない場合、自動的に Hugging Face からダウンロードして実行します。

### 2. 独自の手持ちパノラマ画像でテストする場合

```bash
cd tools/dap_bench
./run_bench.sh /path/to/your_equirectangular_panorama.jpg
```

### 3. 個別コマンドによる実行

```bash
# ビルド
./build.sh

# モデルの手動ダウンロード（既定は ~/Library/Application Support/PanorStereo/Models/）
./download_model.sh

# ベンチマーク実行
./dap_benchmark \
  -m "/path/to/DAPModel.mlpackage" \
  -i "test_panorama.png" \
  -o "./dap_bench_output" \
  -n 5
```

---

## 📊 出力ログの見方

実行すると、以下のような詳細なレポートがコンソールに出力されます。

```text
================================================================================
  PANOR Stereo - DAP (Depth Any Panoramas) Core ML 実機ベンチマーク
================================================================================
• モデルパス: .../DAPModel.mlpackage
• 入力画像:   .../test_panorama.png
• 出力先:     ./dap_bench_output
• 計測回数:   5 回反復
• 起動時常駐メモリ: 28.5 MB
--------------------------------------------------------------------------------
• 入力画像解像度: 2048 x 1024

--------------------------------------------------------------------------------
▶︎ コンピュート構成テスト: All (ANE + GPU + CPU)
--------------------------------------------------------------------------------
  - モデルロード/初期化時間: 412.3 ms
  - 入力期待解像度: 1536 x 768
  - モデル読込後常駐メモリ: 1240.2 MB
  - ウォームアップ推論中...
    [Pass 1] 645.2 ms
    [Pass 2] 638.1 ms
    [Pass 3] 641.5 ms
    [Pass 4] 639.8 ms
    [Pass 5] 640.4 ms
  ★ Single Pass 平均: 641.0 ms (最速: 638.1 ms, 最遅: 645.2 ms, 換算: 1.6 FPS)
  - 推論中常駐メモリ: 1450.8 MB
  - 深度範囲: min=0.312 m, max=48.250 m, mean=3.412 m
  - シーム不連続度 (左右境界段差): 0.1240 m
  ✓ 保存: depth_single_16bit.png, depth_single_turbo.png

  ▶︎ シーム補正デュアルパス（Dual-Pass Seam Fix）評価:
    [Dual Pass 1] 1310.4 ms
    [Dual Pass 2] 1295.2 ms
  ★ Dual Pass 平均: 1302.8 ms (換算: 0.8 FPS)
  - シーム補正後不連続度 (左右境界段差): 0.0041 m
  ✓ 保存: depth_seamfixed_16bit.png, depth_seamfixed_turbo.png
```
