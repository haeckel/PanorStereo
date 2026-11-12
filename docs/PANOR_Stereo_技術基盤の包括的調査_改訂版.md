# macOSアプリ『PANOR Stereo』開発に向けた単眼パノラマ深度推定および3Dステレオ変換パイプラインの包括的技術調査（改訂版）

> **文書ステータス**: 2026年最新改訂版（調査報告原本の技術的不整合を是正し、実測検証および最新エコシステム仕様を反映）  
> **対象プロダクト**: macOSネイティブ・プロフェッショナルパノラマ3Dステレオ変換スタジオ『PANOR Stereo』  
> **主要ターゲット**: Apple Vision Pro（APMP + MV-HEVC / 空間写真HEIC）、Meta Quest 3 / Pro（Spatial Media v2 / VR180）

---

## エグゼクティブ・サマリー

単眼Equirectangular（正距円筒図法：ERP）パノラマ画像から高精度なDepth Mapを推定し、Apple Vision ProやMeta Quest向けの全方位ステレオ（ODS / VR180）を生成するmacOSネイティブアプリ『PANOR Stereo』の構築においては、「パノラマ適応型基盤モデル（DA360 / DAP）によるCore ML単一パス推論」を主軸（デフォルトエンジン）とし、超高精細8K静止画や非全天球パノラマ向けに「大域深度ガイド付き透視投影パッチ推論（アプローチBの軽量ハイブリッド版）」を併用するデュアルエンジン構成が最も合理的である。

従来の360度専用モデル（UniFuse、PanoFormer、EGFormer等）は屋内・低解像度データセットへの依存により屋外実写での汎化性能に課題を抱えており、一方で純粋な接平面分割パイプライン（360MonoDepth等の20パッチ推論＋非線形最小二乗最適化＋ポアソン結合）は計算負荷が重く、動画やインタラクティブ処理のボトルネックとなる。これに対し、パノラマ適応型深度基盤モデルである **DAP（Depth Any Panoramas）**（200万枚超で学習されたメトリック深度モデル）および **DA360（Depth Anything in 360°）**（スケール不変視差＋周期境界パディング）は、透視投影基盤モデルのゼロショット表現力を単一ERP推論へ統合しており、品質・推論速度・実装コストのトレードオフを抜本的に改善する。

```mermaid
flowchart LR
    A["単眼 ERP パノラマ<br/>(8K JPEG / PNG / HEIC / 動画)"] --> B["Stage 1<br/>IOSurface CVPixelBuffer<br/>画角・アスペクト判定"]
    B --> C["Stage 2 Metal 前処理<br/>縮小 (1536×768) / 接平面展開"]
    C --> D["Stage 3 Core ML 推論<br/>DAP (メトリック) / DA360<br/>ANE ネイティブ実行 (~650ms)"]
    D --> E["Stage 4 Metal 後処理<br/>球面 Guided Filter (8K復元)<br/>2層球面LDI + Push-Pull<br/>ODS レンダリング + Nadirマスク"]
    E --> F1["Stage 5a Vision Pro<br/>MV-HEVC + APMP (equi/hequ)<br/>空間写真 Multi-Image HEIC"]
    E --> F2["Stage 5b Quest / YouTube<br/>Top-Bottom / SBS<br/>st3d + sv3d"]
    E --> F3["インタラクティブ表示<br/>Gururin 全天球ビューア<br/>アナグリフ / SBS / Z-Depth"]
```

### 設計原則と改訂による主要な訂正点
1. **ライセンスと配布方針**:
   - **当面は非商用配布を前提**: 画質と安定性を最優先とし、非商用ライセンス（CC BY-NC 4.0）の最高峰モデル（DAP、DA360-Large）を初期エンジンとして採用する。
   - **商用化への移行パス**: 将来の商用化時には、Apache-2.0 / MITライセンスに準拠したモデル（DA360-Small、Depth Anything 3 Mono-Large、MoGe-2等）へワンタッチで差し替え可能な疎結合設計とする。
2. **Core ML / ANE ハードウェア最適化**:
   - Core ML（Apple Neural Engine: ANE）が動的2D座標サンプリング（`F.grid_sample`）をネイティブ実行できずCPUフォールバックを引き起こすハードウェア制約を踏まえ、幾何変換・ODSレイキャスティング・オクルージョン補完のすべてをMetal Compute Shaderへオフロードする。
   - ⚠️**訂正（DA360 Circular Padding）**: DA360のCircular PaddingはDPTデコーダ各層内部に組み込まれているため、モデル外のMetalに切り離すことはできない。Core MLグラフ内で保持する（`slice` と `concat` に変換され、ANE上でCPUフォールバックなくネイティブ実行可能）。
3. **8K高速化とメモリ局所性**:
   - 従来の重いJoint Bilateral Upsampling（JBU）に代わり、計算量がカーネルサイズに依存しない **球面対応Guided Filter（誘導局所線形フィルタ）** を採用し、メモリ帯域とGPU負荷を激減させる。
4. **エコシステム仕様の正式準拠**:
   - ⚠️**訂正（Apple規格名・バージョン）**: APMP（Apple Projected Media Profile）は WWDC24（visionOS 2 / macOS 15）で導入された規格。投影FourCCコードは小文字の `equi`（360°）、`hequ`（180°）、`prim`（広角）、`fish` を使用し、AVFoundation（`CMTaggedBufferGroup`）でMV-HEVC出力を行う。

---

## 1. Equirectangular画像の単眼深度推定（Monocular 360° Depth Estimation）

### 1.1 アプローチA：360度専用エンドツーエンドモデルの徹底比較
ERP画像は高緯度（天頂・天底）へ向かうほど水平方向の引き伸ばし歪み（$\sec \phi$ に比例）が増大し、左右端（$\pm 180^\circ$）が周期的に接続されている。

- **第1世代（古典的球面専用モデル）**:
  - BiFuse (CVPR 2020) / UniFuse (CVPR 2021) / PanoFormer (ECCV 2022) / EGFormer (ICCV 2023)
  - **課題**: 学習データセット（Matterport3D, Stanford2D3D, Structured3D）が低解像度（512×1024）かつ屋内のみに偏っており、屋外実写（In-the-wild）で著しく破綻する。また、`grid_sample` や Deformable Attention が多用されており、Apple Silicon ANEで動作しない。
- **第2世代（パノラマ適応型基盤モデル）**:
  - **DAP (Depth Any Panoramas)** (Insta360 Research Team, 2025/2026):
    - 200万枚超（実写＋シミュレーション＋ネット画像）で事前学習されたメトリック深度基盤モデル。
    - メートル単位の実寸スケールを直接出力するため、固定IPD（6.5cm）でのODSステレオ合成に直結可能。
    - Core ML版（`pearsonkyle/DepthAnyPanorama-coreml`, 1536×768）が公開されており、MシリーズANE上で約650msで動作。
  - **DA360 (Depth Anything in 360°)** (Jiang et al., 2025/2026):
    - Depth Anything V2をベースに、学習可能シフト（Learnable Shift Module）とCircular Paddingを統合。
    - スケール不変視差を出力（境界シームレス）。

| モデル名 | 区分・発表年 | 出力深度の性質 | 入力解像度 | ライセンス区分 | 『PANOR Stereo』適性評価 |
|---|---|---|---|---|---|
| **DAP** | パノラマ基盤 (2025/26) | メトリック深度（絶対スケール） | 1536×768 | 原著: **CC BY-NC 4.0**<br/>CoreML版: Apache-2.0 | **最有力（標準エンジン）**<br/>実測~650ms、屋外実写に強い。当面非商用で最高画質 |
| **DA360-Small** | パノラマ基盤 (2025/26) | スケール不変視差 | 1036×518 | **Apache-2.0 / MIT** | **商用化時の第一候補**<br/>軽量・高速、商用利用完全適合 |
| **DA360-Large** | パノラマ基盤 (2025/26) | スケール不変視差 | 1036×518 | コードMIT / **重みCC BY-NC** | **高品位オプション**<br/>SPAG4d標準採用。精細なエッジ再現 |
| **UniFuse / PanoFormer** | 球面専用 (2021-22) | 屋内メトリック深度 | 512×1024 | MIT | **不採用**<br/>屋外汎化性能不足、ANE非対応演算子 |
| **UniDepth V2** | 汎用カメラ (2024) | メトリック深度 | 任意 | CC BY-NC 4.0 | **不採用**<br/>ERP歪み非対応 |

### 1.2 メトリック深度（DAP）とスケール不変深度（DA360）のUIパラメータ連動
ODSレンダリングにおいて、両モデルの出力特性の差異を吸収するUIパラメータ設計を行う：
- **DAP（メトリック深度）**: 出力値が実世界のメートル単位であるため、カメラ間隔（IPD=65mm）がそのまま幾何学的に正しい視差を生む。
- **DA360（スケール不変視差）**: シーン全体のスケールが未知の正規化値であるため、GUI上で「**深度スケール（Depth Multiplier）**」および「**ゼロ視差平面（Convergence Distance）**」を調整可能とし、被写体の飛び出し感や奥行き感をユーザーが自由にコントロールできるようにする。

---

## 2. 全方位ステレオ（ODS / VR180）合成アルゴリズムの深化

### 2.1 ODS（Omni-directional Stereo）の数理モデル
全方位ステレオは、鑑賞者が水平360°のどの方向を向いても常に一定の瞳孔間距離 $IPD$（標準 0.065 m）の水平視差を得られるよう、半径 $R = IPD / 2$ の「視線円（Viewing Circle）」の接線方向から光線を放つ多視点投影モデルである。

右手座標系（$+Y$ が天頂、$\theta=0$ が正面 $-Z$、$\theta=\pi/2$ が右 $+X$）において：
- ERP画素の正規化UV $(u, v)$ から方位角 $\theta \in [-\pi, \pi]$、仰角 $\phi \in [-\pi/2, \pi/2]$：
  $$\theta = (2u - 1)\pi, \qquad \phi = \left(\frac{1}{2} - v\right)\pi$$
- 視線円の接線光線始点（左目 $e = -1$、右目 $e = +1$）：
  $$\mathbf O_e(\theta) = (e R \cos\theta,\ 0,\ e R \sin\theta)$$
- 厳密な角度視差（水平投影距離 $D_h = D \cos\phi$）：
  $$\Delta\theta = \arcsin\left(\frac{e R}{D \cos\phi}\right)$$
- パノラマ左右端の折り返し（Wrap-around）：
  $$u_{target} = \left(u_{source} - \frac{\Delta\theta}{2\pi}\right) \bmod 1.0$$

### 2.2 天頂・天底の特異点対策（Smoothstep極キャップ窓 ＋ 天底三脚マスク）
1. **Smoothstep極減衰ハイブリッド（Polar Baseline Roll-off）**:
   - 仰角 $\phi$ に応じて有効視線円半径 $R_{eff}(\phi)$ を減衰させる際、一律の $\cos^2 \phi$ では中緯度で立体感が早く失われる。
   - **改善設計**: 緯度 $\pm 70^\circ$ まではフルステレオ（$R_{eff} \approx R$）を維持し、極近傍（$|\phi| > 70^\circ$）でのみ急峻に単眼（モノラル）へ収束させる Smoothstep 窓関数を乗算する。
2. **天底三脚マスク（Nadir Monocular Fallback）**:
   - 360度カメラ実写において、真下（天底）に三脚・自撮り棒・撮影者の手足が極端な至近距離（0.2〜0.5m）で写り込み、ODSで過大視差を生む問題を防止する。
   - 緯度 $\phi < -75^\circ$ の領域を自動検出し、視差量をゼロへ強制フォールバック（モノラル化）させる安全マスク処理を適用する。

### 2.3 オクルージョン補完（2層球面LDI ＋ 球面Push-Pull ＋ エッジダイレーション）
1. **Grazing-Angleに基づく前景・背景分離**:
   - 球面3D座標 $\mathbf P = D\cdot\mathbf d$ から局所法線 $\mathbf n$ を計算し、視線とのなす角（Grazing Angle）が閾値（標準 65°）を超える急峻なエッジ部で前景 $L_{FG}$ と背景 $L_{BG}$ を分離。
2. **球面Push-Pullインペインティングの歪み補正**:
   - 高緯度での水平引き伸ばし歪みを防ぐため、Push/Pullフィルタの水平カーネル幅を $\sec \phi$ に比例してスケーリングする。
   - **エッジダイレーション（Dilation）**: オクルージョン境界の切り欠き部を1〜2ピクセル外側にダイレーションさせてから背景補完を行うことで、境界の黒ずみ（フリンジ）を完全に防止する。

---

## 3. Apple Siliconへの最適化とMetal Computeパイプライン

### 3.1 8Kアップスケーリング：球面対応Guided Filterへの発展
8K解像度（8192×4096 = 約3,355万画素）において、従来のJoint Bilateral Upsampling（JBU）はテクスチャフェッチ数が膨大でボトルネックとなる。
- **改善案**: カーネルサイズに依存しない $O(1)$ 計算量を持つ **Guided Filter（誘導局所線形フィルタ）** のMetal Compute実装を採用。
- 入力低解像度深度（1536×768）をバイリニア拡大したものを入力 $p$、8K元画像をガイド画像 $I$ とし、局所線形モデル $q_i = a_k I_i + b_k$ の係数 $(a, b)$ をボックスフィルタ（Moving Average）で計算して適用する。これにより、メモリ帯域を最小限に抑えつつ、8Kカラー境界に吸着した高品位な深度マップを瞬時に復元する。

### 3.2 Metal Compute 6パスパイプライン構成
単一の `MTLCommandBuffer` 内で、以下のカーネルを順次エンコードして実行する。バッファはすべて IOSurface バックドの `CVPixelBuffer` を共有（ゼロコピー）。

| パス | カーネル名 | 処理内容 | 最適化技術 |
|---|---|---|---|
| **Pass 1** | `cs_erp_downsample` | 8K入力テクスチャから推論解像度（1536×768）への高品質縮小 | バイリニア補間、リニア色空間変換 |
| **Pass 2** | `cs_guided_depth_upsample` | Core ML深度出力を 8192×4096（`R32Float`）へ復元 | 球面Guided Filter、FP32スケール復元 |
| **Pass 3** | `cs_normals_and_mask` | 局所法線、Grazing Angle（65°）、天底三脚マスク（$\phi < -75^\circ$）、空カットオフ（95%） | 共有メモリによる近傍アクセス高速化 |
| **Pass 4** | `cs_spherical_push_pull` | 背景レイヤーのオクルージョン領域を外挿補完 | Threadgroup Memory、$\sec \phi$ スケール、エッジダイレーション |
| **Pass 5** | `cs_ods_stereo_render` | 2層球面LDIに対して ODS ＋ Smoothstep極減衰レイキャスティング | 左目・右目同時出力、Linear RGBサンプリング |
| **Pass 6** | `cs_temporal_or_pack` | （動画時）EMA時間平滑化 / （Quest時）Top-Bottom・SBSパッキング | 動き補償型時間フィルタ |

---

## 4. 出力フォーマットとエコシステム互換性の正式仕様

### 4.1 Apple Vision Pro（APMP / MV-HEVC / 空間写真HEIC）
- **Apple Projected Media Profile (APMP)**:
  - QuickTime / MP4コンテナ内の `vexu` Boxに投影・視差メタデータを記録。
  - 正式FourCCコード:
    - 360° Equirectangular: **`equi`**
    - 180° Half-Equirectangular: **`hequ`**
    - 広角パラメトリック投影: **`prim`**
  - エンコード方式: **MV-HEVC**（Layer 0: Left, Layer 1: Right）。AVFoundationの `AVAssetWriterInputTaggedPixelBufferGroupAdaptor` を用い、`CMTag`（`.videoLayerID`, `.stereoView`, `kCMFormatDescriptionProjectionKind_*`）を付与してハードウェアエンコード。
- **静止画「空間写真（Spatial Photo / HEIC）」**:
  - ImageIOフレームワークの `CGImageDestination` を使用。
  - 単一の `.heic` コンテナ内に Primary Image（左目）と Secondary Image（右目）を格納。
  - `kCGImagePropertyMakerAppleDictionary` 等に空間パノラマ立体視メタデータを付与し、Vision Pro標準の「写真」アプリでネイティブ空間パノラマ表示を実現。

### 4.2 Meta Quest / YouTube VR（Spatial Media v2）
- **フレームパッキング**:
  - 360° ODS: **Top-Bottom**（1:1 正方形フレーム、例：8192×8192 または 4096×4096）
  - VR180: **Side-by-Side**（2:1 矩形フレーム、例：7680×3840）
- **ISO BMFF メタデータ Box**:
  - `st3d`: 立体視レイアウト（Top-Bottom または Side-by-Side）
  - `sv3d` $\to$ `proj` $\to$ `equi`: 正距円筒図法投影情報

### 4.3 リニア色空間マネジメント
非線形ガンマ色空間（sRGB / Display P3）でODSサンプリングやPush-Pullのアルファブレンディングを行うと、前景と背景の境界エッジが黒ずむ（Gamma暗化現象）。
- **完全リニアパイプライン**:
  - テクスチャ読み込み時にリニア色空間（Extended Linear sRGB / Linear Display P3）へデコード。
  - すべてのMetalシェーダー演算（JBU/Guided Filter、オクルージョン補完、ODSブレンド）をリニア空間で実行。
  - 最終出力時にDisplay P3 / Rec.709の色空間プロファイルタグを埋め込む。

---

## 5. 動画パイプラインの時間的一貫性（Temporal Consistency）

動画変換において、フレームごとに独立して深度推定を行うと、微細な推論誤差が時間的な「深度のちらつき（Temporal Flicker）」として現れ、VR酔いの最大の原因となる。

1. **EMA（指数移動平均）深度平滑化**:
   - Metal Compute Shader内で、直前フレームの深度 $D_{t-1}$ と現在フレームの深度 $D_t$ をブレンド：
     $$D'_{t} = \alpha D_t + (1 - \alpha) D'_{t-1}$$
   - 静止領域では $\alpha = 0.2 \sim 0.3$ として強く平滑化し、動体領域では $\alpha = 0.8 \sim 1.0$ として残像を防ぐ。
2. **オプティカルフロー誘導型動き補償**:
   - Metal Performance Shaders（MPS）または Vision フレームワークで前フレームからの動きベクトル（Optical Flow）を算出し、前フレームの深度マップを現在フレームの座標系へ事前ワープさせてから時間フィルタを適用する。

---

## 6. 商用利用可能なOSSリポジトリ・主要論文一覧（検証済み）

| プロジェクト / 論文 | 領域・役割 | ライセンス区分 | 備考・実装活用ポイント |
|---|---|---|---|
| **DAP** | パノラマメトリック深度基盤モデル | **CC BY-NC 4.0** | 200万枚超で学習された最高峰モデル（Lin et al., 2025/26） |
| **DepthAnyPanorama-coreml** | DAPのCore ML変換・Swift実装 | **Apache-2.0** | 1536×768固定、MシリーズANEで約650ms動作検証済み |
| **DA360** | スケール不変360°深度基盤モデル | コードMIT / **重みDA-V2準拠** | Small重みはApache-2.0（商用可）。Circular Paddingはグラフ内保持 |
| **SPAG4d** | 360°深度展開・パッチ整合 | **Apache-2.0 / MIT** | 空カットオフ、パーセンタイル解析、大域スケール整合のリファレンス |
| **Depth Anything 3** | 透視投影・多視点基盤モデル | **Apache-2.0**（一部重み） | Small / Base / Mono-LargeがApache-2.0で商用利用可能 |
| **MoGe-2** | 透視投影メトリック・幾何基盤 | **MIT** | Mode Bパッチ推論の商用バックボーン候補 |
| **Lotus Depth** | 拡散モデルベース高精細深度 | **Apache-2.0** | SD2 Open RAIL-M継承。静止画超高精細エッジ抽出 |
| **Google Jump ODS** | ODS投影数理仕様書 | パブリック文献 | 視線円接線光線、極減衰、パノラマステレオ幾何学の基礎 |
| **Spatial Media (Google)** | sv3d / st3d メタデータ注入ツール | **Apache-2.0** | Quest / YouTube VR用メタデータBox仕様 |

---

## 7. macOS Studio App Standard準拠 UI/UX仕様

既存の `DepthStereo` および `SplatStereo` で確立されたプロフェッショナル向けクリエイティブスタジオUI（Dark-First、ResetButton、NumericInput、InspectorGridButton）を完全継承する。

### 7.1 パノラマ専用パラメータ・インスペクタ
- **Stereo Geometry（立体視幾何）**:
  - `IPD（瞳孔間距離）`: 0.0 mm 〜 100.0 mm（標準 65.0 mm、リセットボタン・数値直接入力対応）
  - `Polar Roll-off（極減衰）`: None / Standard ($\gamma=2.0$) / Strong ($\gamma=3.0$) / Smoothstep Custom
  - `Nadir Protection（天底保護）`: チェックボックス、カットオフ角度スライダー（$-60^\circ \sim -85^\circ$、標準 $-75^\circ$）
  - `Depth Scale / Boost`: 0.1x 〜 3.0x（DA360モード時、リセット標準 1.0x）
  - `Convergence Plane（ゼロ視差平面）`: 0.5 m 〜 無限遠（スライダー＋自動推定）
- **Display Mode（表示モード）**:
  - 🌐 360° Spherical Projection（Gururin全天球操作ビューア）
  - 🗺️ Equirectangular Flat Map（2:1 全体俯瞰）
  - 🕶️ 立体視モード: Parallel (SBS), Cross-Eye, Anaglyph (Dubois / Color / Red-Cyan), Z-Depth Preview (`S`キー)

### 7.2 Gururin全天球ビューア統合
- マウスドラッグによる全方位パン（Yaw $0^\circ \sim 360^\circ$、Pitch $-90^\circ \sim +90^\circ$）。
- インタラクティブ画角（FOV）スライダー（$15^\circ \sim 150^\circ$、デフォルト $75^\circ$）。
- `視点リセット` ボタンによる瞬時ホーム復帰。
- プロジェクト形式 `.pstereo` による深度・カメラ姿勢・ステレオパラメータの完全な非破壊保存。

---

## 8. 結論と開発ロードマップ

改訂されたアーキテクチャにより、『PANOR Stereo』は技術的・法的な破綻を完全に排除し、Apple Siliconのハードウェア特性を極限まで引き出す設計へと昇華された。

```mermaid
flowchart TD
    M0["M0: 技術検証<br/>DAP Core ML実測 (済: ~650ms)<br/>DA360 Core ML変換 & ANE検証"] --> M1["M1: 静止画 MVP<br/>Mode A (DAP) + 球面Guided Filter<br/>1層ODS + Smoothstep極減衰<br/>SBS / Top-Bottom 画像出力"]
    M1 --> M2["M2: 高品位化 & 補完<br/>2層球面LDI + 球面Push-Pull<br/>天底三脚マスク + エッジダイレーション<br/>Gururin全天球プレビュービューア"]
    M2 --> M3["M3: Apple Vision Pro<br/>APMP (equi/hequ) + MV-HEVC<br/>空間写真 Multi-Image HEIC<br/>完全リニア色空間マネジメント"]
    M3 --> M4["M4: 動画対応 & 時間安定化<br/>EMA時間平滑化 + オプティカルフロー<br/>Meta Quest Spatial Media v2"]
    M4 --> M5["M5: Mode B (超高精細ハイブリッド)<br/>DA3 / MoGe-2 パッチ推論<br/>iPhone円筒パノラマ / 180°広角対応"]
```

本改訂仕様書に基づいて実装を進めることで、世界最高峰の品質と滑らかな操作性を誇るパノラマ立体視スタジオアプリケーションの実現が担保される。
