# PanorStereo：Gururinパノラマ映像作成機能の調査および実装考察

## 1. はじめに
本ドキュメントは、**PanorStereo** の基本機能である「パノラマ画像1枚を元にした映像作成機能」を構築するにあたり、先行するWebApp / macOS実装である **Gururin (v1.2.6)** のアーキテクチャ・演出技法・制御パラメータを調査し、PanorStereoのApple SiliconネイティブMetalパイプラインへ統合・昇華するための考察と仕様案をまとめたものです。

---

## 2. Gururin (v1.2.6) の技術調査

### 2.1 カメラ投影モデル（パノラマ特化の4自由度）
Gururin（[Gururin/index.html](file:///Users/okano/マイドライブ/DEV/PanorStereo/Gururin/index.html)）では、半径 $R = 500$ の球体（`THREE.SphereGeometry(500, 64, 32)`）の内側にEquirectangular（ERP）画像をマッピングし、以下の4つの独立したカメラパラメータで自由自在な画作りを実現しています。

1. **パン / チルト（視線方向：Quaternion / Yaw & Pitch）**
   - 原点 `(0, 0, 0)` を注視点（`controls.target`）に固定した球面回転。
   - 水平360°全方位、垂直±90°を見渡す基本ナビゲーション。
2. **視野角（FOV: 1°〜179°）**
   - 超望遠（1°）から魚眼・超広角（179°）まで連続可変。
   - スライダーおよびマウスホイール（`handleFovScroll`）で直感的にズームイン・ズームアウト可能。
3. **カメラ距離（Camera Distance: 1〜1000+）★最重要演出要素**
   - カメラ位置を球の中心 `(0, 0, 0)` から球面の外側（初期値 `setTunnelView()` では球体半径を超える位置）まで後退させるパラメータ。
   - 単なる「球中心からの見回し」にとどまらず、**リトルプラネット（Little Planet）やトンネルビュー（球体の丸みや歪みを大胆に活かしたワープ演出）** から通常視点へ飛び込むようなダイナミックなカメラワークを可能にしています。
4. **視軸回転（Roll: -180°〜+180°）**
   - 現在の視線方向ベクトル（`viewDirection`）を回転軸として `camera.up` ベクトルを回転（`handleRollChange`）。
   - ドローンや航空機のような傾き・バレルロール演出を提供。

---

### 2.2 映像作成の2大ワークフロー

Gururinの映像作成機能は、用途に応じて **「A. 回転動画モード」** と **「B. キーフレーム動画モード」** の2系統に分かれています。

#### A. 回転動画モード（ワンクリック定常回転）
キーフレームを1つも打たなくても、現在のカメラアングル・FOV・距離を起点として、指定秒数（デフォルト10秒）の360°回転動画を即座に書き出すモード。
- **右回転 / 左回転 (`horizontal-right` / `left`)**: Y軸周りの水平パン360°回転
- **上回転 / 下回転 (`vertical-up` / `down`)**: カメラ横軸（`cross(up, offset)`）周りの垂直宙返り回転
- **時計回り / 反時計回り (`dolly-clockwise` / `counterclockwise`)**: 視線軸周りの360°バレルロール回転

#### B. キーフレーム動画モード（2フェーズ・セグメント構造）
Gururinのキーフレーム補間（`runKeyframeAnimation`）は、各キーフレーム区間 `i → i+1` が **「① カメラアクション（その場での演出）」＋「② トランジション（次フレームへの移動）」** の2段階（セグメント）で構成されている点が最大の特徴です。

1. **フェーズ1：カメラアクション（`activeSegment === 'rotation'`）**
   - 移動を開始する前に、そのキーフレーム位置にとどまって実行するアクション（秒数 `rotationDuration`、回転数 `rotationCount`）：
     - `none`: アクションなし（即座に移動フェーズへ移行）
     - `still`: 静止ホールド
     - `spin_h_cw` / `spin_h_ccw`: 水平360°スピン（右／左）
     - `spin_v_up` / `spin_v_down`: 垂直360°宙返りスピン（上／下）
     - `spin_roll_cw` / `spin_roll_ccw`: 視軸360°バレルスピン（時計／反時計）
2. **フェーズ2：トランジション効果（`activeSegment === 'transition'`）**
   - 次のキーフレームへ移動する際の補間アルゴリズムと特殊エフェクト（秒数 `transitionDuration`）：
     - **`slerp`（スムーズ）**: `easeInOutQuad` による位置 `lerp`、向き `slerp`、FOV `lerp`
     - **`super_smooth`（スーパースムーズ）**: 前後4キーフレーム (`p0, p1, p2, p3`) の Quaternion（最短経路符号反転補正付き `catmullRomInterpolateQuat`）・位置・FOV を **Catmull-Rom スプライン補間**。キーフレーム通過点で速度がゼロにならず、ドローン空撮のように滑らかに連続旋回する。
     - **`linear`（リニア）**: 等速直線移動
     - **特殊演出**:
       - `shake`: 移動中のランダム減衰振動（手ブレ・衝撃）
       - `pulse`: 移動中にFOVがサイン波状に脈動（呼吸・ズームポンピング）
       - `barrel_roll`: 移動しながら視軸が多回転ロール
       - `seasickness`: ロールと上下ヒーブがうねる船酔い効果
       - `drop_frames`: 4fps等に間引いたコマ落とし・クレイアニメ風演出

---

### 2.3 編集ガイドとアスペクト比対応
- **編集ガイド表示**:
  - `none`（画面全体）
  - `16:9` (1920×1080 / YouTube)
  - `9:16` (1080×1920 / TikTok, Reels, Shorts 縦動画)
  - `1:1` (1080×1080 / Instagram スクエア)
  - `4:3` (1440×1080 / クラシック)
  - `5:6` (1080×1296 / ポートレート)
  - `custom`（任意の数値入力）
- **プレビュー用ブラックアウトカーテン**: ガイド枠外を黒帯でマスクし、書き出される構図を正確にプレビュー。

---

### 2.4 WebApp版（Gururin）の課題・限界
1. **実時間録画の制約**: `canvas.captureStream(30)` ＋ `MediaRecorder` API を使用しているため、15秒の動画を書き出すには実際に15秒間再生待機する必要がある。
2. **フレームドロップと画質制限**: CPU負荷やブラウザの描画タイミングによってフレーム落ちが生じたり、WebM/MP4のエンコードビットレートが制限される。
3. **2D限定**: 単眼パノラマの平面映像しか作れず、立体視（3Dステレオ）やApple Vision Pro空間ビデオ（MV-HEVC）には非対応。

---

## 3. PanorStereo への統合・実装に向けた考察

PanorStereo（[`SHARP/`](file:///Users/okano/マイドライブ/DEV/PanorStereo/SHARP/)）には、すでに **Metal による 360° 全天球 ODS レンダラー**（[`DepthMeshRenderer.swift`](file:///Users/okano/マイドライブ/DEV/PanorStereo/SHARP/MetalRender/Scene/DepthMeshRenderer.swift)）と、**AVAssetWriter による非リアルタイム・超高速・ロスレス品質の H.264 / MV-HEVC エクスポーター**（[`VideoExporter.swift`](file:///Users/okano/マイドライブ/DEV/PanorStereo/SHARP/VideoExporter.swift)）が存在します。

Gururinの魅力的な演出力をPanorStereoに取り込むための重要ポイントを以下に整理します。

### 3.1 4つの重要ギャップと解決方針

| 項目 | 現在の PanorStereo | Gururin の強み・取り込むべき要素 | PanorStereo での解決方針 |
| :--- | :--- | :--- | :--- |
| **1. 球面カメラ距離（Little Planet / トンネル）** | 球体中心からのピンホール投影のみ（Yaw, Pitch, Roll, FOV）。 | カメラ位置を中心から外側へ引き、リトルプラネットやトンネルビューを表現できる。 | Metalシェーダーに **`cameraDistance`（球中心からのオフセット距離）** を追加。球面交差方程式を拡張し、中心視点だけでなく球外からのリトルプラネット投影に対応する。 |
| **2. 360°境界（±180°）を跨ぐ回転補間** | 直交座標の線形補間（`simd_mix`）がベース。 | ±180°境界を跨ぐ際に最短経路（Wrap）を取り、逆回転やフリップが起きない。 | パノラマキーフレーム補間に **角度差分最短経路補間（$\Delta \theta \in [-180^\circ, 180^\circ]$）** および **Quaternion Slerp / Catmull-Rom スプライン** を導入。 |
| **3. 回転動画モード＆2フェーズアクション** | 手ブレやスイングなどの微少モーションが主。 | 「ワンクリック360°回転動画」や「キーフレームごとのスピン＋移動エフェクト」が充実。 | [BookmarkAnimationEngine.swift](file:///Users/okano/マイドライブ/DEV/PanorStereo/SHARP/MetalRender/Scene/BookmarkAnimationEngine.swift) を拡張し、パノラマ専用の回転モード（水平・垂直・視軸）とセグメント構造をネイティブ実装。 |
| **4. アスペクト比・縦動画＆3Dステレオ出力** | 平面DIBR向けの解像度設定が中心。 | 16:9、9:16縦動画、1:1等のアスペクト比ガイドと連動した切り出し書き出し。 | ガイド枠に合わせた画角切り出しと、**「2D動画」「3D SBS / Anaglyph」「Apple Vision Pro 空間ビデオ (MV-HEVC)」** のマルチフォーマット出力を実現。 |

---

## 4. 推奨実装アーキテクチャ・ロードマップ

### Step 1: Metal パノラマシェーダーの拡張（カメラ距離・Little Planet 対応）
- [`DepthMeshRenderer.swift`](file:///Users/okano/マイドライブ/DEV/PanorStereo/SHARP/MetalRender/Scene/DepthMeshRenderer.swift) 内の `DepthShaderUniforms` に `cameraDistance` を追加。
- `depthMeshFragment` のパノラマパスにおいて、カメラ原点を `(0, 0, distance)` とした球体レイトレーシング（Ray-Sphere Intersection）をサポート。
- 距離 0 付近では通常の内部パノラマビュー、距離 500〜1000 ではリトルプラネット／トンネルビューとしてシームレスにズームイン・アウト可能にする。
- DAP（Depth Any Panoramas）の深度マップがある場合、リトルプラネット状態から通常パノラマに至る全過程で ODS 立体視を維持。

### Step 2: パノラマアニメーションエンジンの構築
- [`BookmarkAnimationEngine.swift`](file:///Users/okano/マイドライブ/DEV/PanorStereo/SHARP/MetalRender/Scene/BookmarkAnimationEngine.swift) にパノラマ専用のステート評価関数を追加：
  - **回転動画モード**: 始点から360°（水平、垂直、ロール）を等速またはイージング付きで回転。
  - **キーフレームモード**:
    - 各キーフレームで `cameraAction`（スピン、ホールド）を実行。
    - トランジションで `Slerp` / `SuperSmooth (Catmull-Rom)` / `BarrelRoll` / `Pulse` / `DropFrames` 補間を適用。

### Step 3: UI と書き出しパイプラインの統合
- **ビューポート**:
  - Gururinライクなアスペクト比ガイド（16:9, 9:16, 1:1 等）のオーバーレイ表示。
  - マウスドラッグでのパン/チルト、ホイールでのFOV変更、距離スライダーの直感操作。
- **タイムライン / キーフレームパネル**:
  - サムネイル付きキーフレームリスト（追加・更新・削除・並び替え・個別秒数/エフェクト設定）。
  - プレビュー再生（ループ / 単発）。
- **高速オフライン書き出し**:
  - [`VideoExporter.swift`](file:///Users/okano/マイドライブ/DEV/PanorStereo/SHARP/VideoExporter.swift) と連動し、Metalレンダリング結果を直接 `CVPixelBuffer` 経由で `AVAssetWriter` へ転送。
  - 60fps / 4K / 8K または 縦動画（1080×1920）を実時間の数倍のスピードで超高画質書き出し。

---

## 5. まとめ
Gururinが持つ **「直感的な操作性」「リトルプラネットからパノラマへ飛び込むカメラ距離演出」「豊富なスピン＆トランジション効果」** を、PanorStereoが誇る **「Apple Silicon ネイティブMetalレンダリング」「DAPによる高精度メトリック深度」「ODS立体視・空間ビデオ出力」「AVAssetWriterの超高速書き出し」** と融合させることで、世界で唯一の **「パノラマ写真1枚から超高画質な2D/3D/空間ビデオを自在に生み出すクリエイティブスタジオ」** を実現できます。
