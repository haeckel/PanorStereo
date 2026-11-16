# PANOR Stereo 開発指針まとめ

> 出典: `macOSアプリ『PANOR Stereo』開発に向けた単眼パノラマ深度推定および3Dステレオ変換パイプラインの包括的技術調査.pdf`（2026-11）
> 上記PDFを検証し（2026-11-11）、**誤りを修正した内容**で整理しています。PDFの記述と食い違う箇所には「⚠️訂正」と付けています。

---

## 1. プロダクト定義

| 項目 | 内容 |
|---|---|
| 目的 | 単眼の Equirectangular（ERP）パノラマ画像・動画から深度を推定し、全方位ステレオ（360° ODS / VR180）を生成する |
| 主な出力先 | Apple Vision Pro（APMP + MV-HEVC）、Meta Quest / YouTube VR（Spatial Media v2） |
| 対応環境 | macOS 15 以降（APMPの書き出しは macOS 26 以降の API を使う）、Apple Silicon（M1〜） |
| 位置づけ | DepthStereo（平面DIBR）と SplatStereo（3DGS）に続く、パノラマ専用の兄弟アプリ |
| **配布方針** | **当面は非商用**（2026-11-11 決定）。品質を優先し、非商用ライセンス（CC-BY-NC）のモデルも使ってよい。将来商用化するときは §3.3 の「商用」列に従って差し替える |

### DepthStereo との本質的な違い
平面DIBRでやっている「左右カメラを固定のベースラインだけ平行移動する」方法は、**360°にはそのまま使えません**。真横（±90°）を向くと両眼の視差が消えてしまうためです。全方位では**視線円（Viewing Circle）の接線方向から光線を出す ODS モデル**に置き換える必要があります（§4）。

---

## 2. 全体アーキテクチャ（推奨）

```mermaid
flowchart LR
    A["入力 ERP 画像/動画<br/>ImageIO / AVAssetReader"] --> B["Stage 1<br/>IOSurface CVPixelBuffer<br/>画角判定 360/180/広角"]
    B --> C["Stage 2 Metal 前処理<br/>縮小 / 接平面パッチ展開"]
    C --> D["Stage 3 Core ML 推論<br/>Mode A: DAP or DA360<br/>Mode B: + DA-V2-S / DA3 パッチ"]
    D --> E["Stage 4 Metal 後処理<br/>JBU 8K化 → 法線/Grazing<br/>2層LDI → Push-Pull → ODS"]
    E --> F1["Stage 5a Vision Pro<br/>MV-HEVC + APMP vexu"]
    E --> F2["Stage 5b Quest/YouTube<br/>TB/SBS + st3d/sv3d"]
    E --> F3["静止画<br/>空間写真 HEIC / SBS・TB JPEG"]
```

**設計原則**
1. **Core ML には「素直な ViT + DPT」だけを載せる**。`grid_sample` のように座標を動的にサンプリングする演算は ANE で動かず、CPU/GPU へフォールバックするので、幾何変換は **Metal** で行う。
2. **推論は低解像度、出力は 8K**。推論は 1536×768 程度で行い、8K RGB をガイドにした Joint Bilateral Upsampling で引き上げる。
3. **ゼロコピー**。IOSurface をバックにした `CVPixelBuffer` を Metal・Core ML・AVAssetWriter で共有する。
4. **深度のスケール復元と3D座標の計算は FP32 の Metal で行う**（Core ML 側は FP16）。

---

## 3. 深度推定エンジン（デュアルエンジン構成）

### 3.1 Mode A：標準・高速（デフォルト）
パノラマ専用の基盤モデルで、**ERP 全体を1回で推論**します。パッチ分割もポアソン合成も不要です。

| モデル | 出力 | 入力解像度 | ライセンス | 備考 |
|---|---|---|---|---|
| **DAP**（Depth Any Panoramas, Insta360） | メトリック深度（絶対スケール） | 1536×768（DINOv3 ViT-L/**16**） | ⚠️ **情報が食い違っている**：GitHub リポジトリは **CC BY-NC 4.0**、HF のモデルカードは MIT + DINOv3 License という報告がある。**安全側に倒して非商用扱い**とする | Core ML 版 `pearsonkyle/DepthAnyPanorama-coreml`（約1.2GB、macOS 15以降、M系で約650ms） |
| **DA360**（Depth Anything in 360°） | スケール不変視差 | 1036×518（ViT/14） | コードは **MIT**。重みは土台の DA-V2 のライセンスを引き継ぐ：**Small = Apache-2.0（商用可）／Base・Large = CC-BY-NC 4.0** | 重みは HF `hljiang/DA360`（`DA360_small.pth` / `DA360_base.pth` / `DA360_large.pth` 約1.4GB）。SPAG4d の既定は Large。Core ML 版は**自分で変換が必要**。Circular Padding は DPT デコーダ内部にある |

> [!IMPORTANT]
> **非商用で配布する前提のため、品質を優先して選べます。**
> - **第一候補：DAP**（Core ML 版がすでにあり、すぐ評価できる。出力はメトリック深度）
> - **第二候補：DA360-Large**（スケール不変視差。PyTorch から Core ML へ変換する作業が必要）
> - 商用化に備えた控え：**DA360-Small**（Apache-2.0 + MIT）
>
> M0 で DAP と DA360 を同じ画像で比べ、デフォルトを決めます。

> [!NOTE]
> 非商用であっても、CC BY-NC 4.0 には**表示義務（クレジット）**があります。About 画面と `THIRD_PARTY_NOTICES.md` に、各モデルの著作権表示とライセンス名を必ず記載してください。

> [!WARNING]
> ⚠️訂正：PDF は「DA360 の Circular Padding をグラフから切り離して Metal で処理する」と書いていますが、**これはできません**。Circular Padding はデコーダの各層にあるため、Core ML グラフ内に残します（slice + concat に変換されるので、ANE でも実行できる見込みです）。

### 3.2 Mode B：超高精細・非全天球（8K静止画、180°／広角パノラマ）
SPAG4d の SHARP 360 方式にならった**軽量ハイブリッド**です。
1. Mode A のモデルで大域深度 `D_global` を求める。
2. ERP から透視投影パッチ（水平リング N 面 + 天頂・天底キャップ 2 面、各 518×518、オーバーラップ付き）を切り出す（Metal）。
3. 各パッチを **Depth-Anything-V2-Small（Apache-2.0）** または **DA3 Mono-Large（Apache-2.0）** で推論する。
4. 各パッチの深度を、`D_global` から作った滑らかなグリッドスケール場に合わせる（Ceres による相互最適化やポアソン方程式は使わない）。
5. 方位角と極コーンによる Voronoi クリッピングで ERP に統合する。

### 3.3 ライセンス早見表（非商用 / 商用）

| モデル | 非商用 | 商用 | 備考 |
|---|---|---|---|
| DAP | ○ | **×（要確認）** | GitHub は CC BY-NC 4.0。HF には MIT + DINOv3 という表記もあるが、商用化するときに再確認する |
| DA360-Small | ○ | ○ | コード MIT + 重み Apache-2.0（DA-V2-S 由来） |
| DA360-Base / Large | ○ | **×** | DA-V2-B/L 由来の CC-BY-NC 4.0 を引き継ぐ |
| Depth Anything V2 **Small** | ○ | ○ | Apache-2.0 |
| Depth Anything V2 Base / Large | ○ | **×** | CC-BY-NC-4.0。非商用のうちは Mode B のパッチ推論で使ってよい（DepthStereo の `depthAnythingV2Large` を流用できる）が、商用化するときは外す |
| Depth Anything 3 Small / Base / Mono-Large / Metric-Large | ○ | ○ | Apache-2.0（Large / Giant / Nested は商用 ×） |
| MoGe-2 | ○ | ○ | MIT（透視投影用。Mode B パッチの候補） |
| Marigold | ○ | △ | コードは Apache-2.0、重みは CreativeML Open RAIL++-M |
| Lotus Depth | ○ | △ | Apache-2.0（PDF の「MIT」は誤り）。SD2 由来の制限を確認すること |
| UniDepth / UniDepth V2 | ○ | **×** | CC BY-NC 4.0 |
| UniFuse / PanoFormer / EGFormer / BiFuse | – | – | 不採用（屋内の低解像度データで学習されており屋外で汎化しない。`grid_sample` も多い） |

### 3.4 採用しない手法とその理由
- **第1世代の360°専用モデル**（BiFuse、UniFuse、PanoFormer、EGFormer、HRDFuse、Elite360D）：学習データが Matterport3D / Stanford2D3D / Structured3D（512×1024、屋内）に偏っている。E2C/C2E 変換や Deformable Attention の `grid_sample` で ANE を使えない。
- **純粋な 360MonoDepth 方式**（20 個の接平面 + Ceres + ポアソン）：推論20回に加えて大域最適化が必要で、重すぎて動画には使えない。
- **拡散モデル系の補完**（OmniRoam、ArtiFixer3D など）：約48GB の VRAM と WSL2 が前提で、macOS のコンシューマ向けアプリには向かない。

---

## 4. ステレオ合成の数理（検証済み）

### 4.1 座標系
- 右手系：+Y が天頂、θ=0 が正面（−Z）、θ=π/2 が右（+X）
- ERP の UV から角度へ：

$$\theta=(2u-1)\pi,\qquad \phi=\left(\tfrac12-v\right)\pi$$

- 方向ベクトル：

$$\mathbf d(\theta,\phi)=(\sin\theta\cos\phi,\ \sin\phi,\ -\cos\theta\cos\phi)$$

### 4.2 ODS
- 視線円の半径 R = IPD/2（標準 IPD = 0.065 m）。左目は e = −1、右目は e = +1。
- 光線の始点：

$$\mathbf O_e(\theta)=(e R\cos\theta,\ 0,\ e R\sin\theta)$$

- 厳密な角度視差（D_h = D cosφ は水平距離）：

$$\Delta\theta=\theta_s-\theta_t=\arcsin\!\left(\frac{eR}{D\cos\phi_s}\right)$$

- 近似（D ≫ R のとき）：

$$u_t\approx\left(u_s-\frac{e\cdot\mathrm{IPD}}{4\pi D\cos\phi_s}\right)\bmod 1$$

- 右目（e = +1）では像が左（θ が小さくなる側）へずれる。符号の向きも確認済み。

### 4.3 天頂・天底の特異点対策
1. **極減衰ベースライン**：$R_{eff}(\phi) = (IPD/2)\cdot\cos^\gamma \phi$（標準 $\gamma = 2.0$、範囲 1.5〜2.5）。$\gamma = 2$ にすると $\Delta\theta = e(IPD/2)\cos\phi / D$ となり、極での発散が消える。
   - **Smoothstep極キャップ窓**：中緯度（$\pm 70^\circ$）まではフルステレオ（$R_{eff} \approx R$）を保ち、極直下のキャップ領域でのみ急峻に単眼（モノラル）へ収束させるハイブリッド窓を適用する。
2. **Auto Depth Range と Sky Cutoff**：深度の 1〜99 パーセンタイルでクリップし、95 パーセンタイル以上を無限遠（視差 0）とみなす。さらに `D_clamped = max(D, D_near)` で三脚や床が過大な視差を生まないようにする。
3. **天底三脚マスク（Nadir Monocular Fallback）**：360度カメラ実写で真下に写り込む三脚・自撮り棒・撮影者の手足による過大視差障害を防止するため、緯度 $\phi < -75^\circ$ の領域を検出し、視差をゼロへ滑らかにフォールバック（モノラル化）させる保護マスクを適用する。
4. **VR180 出力**：極減衰に加えて、方位角方向の窓 $\cos^\beta \theta$ をかけて水平端（$|\theta| \to \pi/2$）の伸びを抑える。

### 4.4 オクルージョン補完（DepthStereo の資産を球面向けに拡張）
1. **Grazing Angle による2層分離**：球面3D座標 $\mathbf P = D\cdot\mathbf d$ から法線 $\mathbf n$ を求め、視線とのなす角が閾値（標準 65°、強め 50°）を超えるエッジで前景 $L_{FG}$ と背景 $L_{BG}$ に分ける。
2. **球面 Push-Pull**：背景レイヤーは「より深い画素」だけをソースにして多重解像度で補完する。水平カーネル幅は **$\sec \phi$ でスケールし**、左右端は **wrap** させる。さらにオクルージョン境界の切り欠き部を1〜2ピクセル外側にダイレーション（Dilation）してから補完することで、前景・背景境界の黒ずみ（フリンジ）を防止する。
3. **2層 ODS バックワード・レイキャスティング**：まず前景を探索し、ヒットしなければ（またはフェザー領域なら）補完済みの背景をサンプリングしてアルファブレンドする。
4. **リニア色空間処理**：非線形色空間（sRGB / Display P3）での補間・ブレンディングによるガンマ暗化（輪郭の黒ずみ）を防止するため、シェーダー内部ではすべて **Linear RGB（Extended sRGB / Linear Display P3）** で演算を行い、最終出力時にカラープロファイルを付与する。

### 4.5 動画パイプラインにおける時間軸の一貫性（Temporal Consistency / フリッカー対策）
動画変換（AVAssetReader / AVAssetWriter）において、単眼深度推定特有のフレーム間ちらつき（Temporal Flicker）は激しいVR酔いを引き起こす。
1. **EMA（指数移動平均）深度平滑化**：Metalコンピュートシェーダー上で、直前フレームの深度テクスチャと現在フレームの深度を重み付き平均（静止領域は $\alpha=0.8$ 等で強く平滑化、動体領域は追従）。
2. **オプティカルフロー誘導型時間フィルタ**：Metal Performance Shaders（MPS）または Vision フレームワークの動きベクトルに基づき、前フレームの深度を現在フレームへワープして整合させる時間フィルタパスを適用する。

---

## 5. Metal Compute パイプライン

1つの `MTLCommandBuffer` に、次のカーネルを順番にエンコードします。

| # | カーネル | 処理 |
|---|---|---|
| 1 | `cs_erp_downsample_and_pad` | 8K を 1536×768 にバイリニア縮小（Mode B では接平面パッチ展開も行う）。⚠️DA360 の内部パディングはCore MLグラフ内で完結 |
| 2 | `cs_depth_upsample_and_normals` | FP32 でスケール・シフト復元 → **球面対応Guided Filter（またはJBU）** で 8K（`R32Float`）へ → パーセンタイル解析・空カットオフ・Nadir三脚マスク → 法線と Grazing 角を計算 |
| 3 | `cs_spherical_push_pull_inpaint` | threadgroup メモリでピラミッドを作り、背景を補完（sec φ スケール、wrap、境界エッジダイレーション） |
| 4 | `cs_ods_stereo_render` | 2層 LDI に対して ODS + Smoothstep極減衰でバックワード・レイキャストし、`tex_left` / `tex_right` をリニア色空間で同時に出力 |
| 5 | `cs_temporal_filter` | （動画時）直前フレームとの EMA 平滑化およびオプティカルフロー補償で深度フリッカーを除去 |
| 6 | `cs_pack_tb_sbs` | Quest 向けに TB（360°）／SBS（VR180）の1フレームへパック |

**メモリ**：`CVPixelBufferPool`（IOSurface + Metal 互換）→ `CVMetalTextureCacheCreateTextureFromImage` で同じメモリを Metal に渡す → 同じバッファを Core ML と AVAssetWriter にもそのまま渡す。

---

## 6. 出力フォーマット

| 出力先 | コーデック / コンテナ | ビュー配置 | 投影 | メタデータ |
|---|---|---|---|---|
| Vision Pro 360° | MV-HEVC（.mov / .mp4） | Layer 0 = L、Layer 1 = R | `equi` | `vexu`（`proj` / `prji`, `eyes`, `hfov` …） |
| Vision Pro 180° | MV-HEVC | 同上 | `hequ` | 同上 |
| Vision Pro 広角 | MV-HEVC | 同上 | `prim`（Parametric Immersive）または `fish` | `vexu` + レンズパラメータ |
| Quest / YouTube 360° | HEVC / H.264（.mp4） | Top-Bottom（1:1、例 8192×8192） | Equirectangular | `st3d`（TB）+ `sv3d` → `proj` → `equi` |
| Quest / YouTube VR180 | HEVC / H.264 | SBS（2:1、例 7680×3840） | Half-ERP / Fisheye mesh | `st3d`（SBS）+ `sv3d`（`equi` の crop、または `mshp`） |
| 静止画 | HEIC（空間写真）/ JPEG | Multi-image / SBS / TB | ERP / Rectilinear | ステレオ HEIC メタデータ |

**実装メモ（⚠️訂正済み）**
- 投影タイプは `prji` Box の FourCC（`equi` / `hequ` / `fish` / `prim`）で表す。PDF にある `PROJ-EQUI` などの表記は正式なものではない。Swift では `CMProjectionType` / `kCMFormatDescriptionProjectionKind_*` を使う。
- MV-HEVC の書き出しには `AVAssetWriter` + `AVAssetWriterInputTaggedPixelBufferGroupAdaptor` + `CMTaggedBufferGroup` を使う。タグは `CMTag(.videoLayerID, .stereoView, 投影タグ)`。DepthStereo の `VideoExporter.swift` に実装があるので流用する。
- 静止画「空間写真（Spatial Photo / HEIC）」は、`CGImageDestination` を用いて単一 HEIC 内に Primary（左目）と Secondary（右目）を格納し、`kCGImagePropertyMakerAppleDictionary` 等にステレオ・投影メタデータを付与して Vision Pro の「写真」アプリでネイティブパノラマ立体再生を実現する。
- 色空間は Metal パイプライン内でリニア（Extended Linear sRGB / P3）に統一し、ガンマ暗化フリンジを防ぐ。最終出力時に Display P3 / Rec.709 のプロファイルタグを埋め込む。
- APMP の参考実装は Apple のサンプル「Converting projected video to Apple Projected Media Profile」。PDF にある「ImmersiveVideoFormat」というフレームワークは確認できない（⚠️訂正）。実在する関連機能は ImmersiveMediaSupport（AIV 向け）、`avconvert`、Finder アクション。
- APMP は View Packing（SBS / OU）も表現できる。ただし Vision Pro でのネイティブ再生には **MV-HEVC を推奨**とする。
- 180° の推奨値（片目 3840×3840、60fps、約80Mbps）は Apple の HLS オーサリング仕様で再確認すること。

---

## 7. 既存資産の流用マップ

PanorStereo.xcodeproj は現在 `SHARP/` 共通ソースを参照する構成になっています。

| 既存資産 | 場所 | PANOR Stereo での扱い |
|---|---|---|
| 深度エンジン管理・オンデマンド DL | `DepthAnythingRunner.swift`, `ModelDownloader.swift` | `DepthEngine` に DAP / DA360 を追加する。`depthAnythingV2Large` は非商用のうちは残してよい（商用化するときに外す） |
| 2層 LDI + Push-Pull | `MetalRender/Scene/DepthMeshRenderer.swift` | 球面版（sec φ スケール、wrap 境界）に拡張する |
| MV-HEVC 書き出し | `VideoExporter.swift` | APMP の投影タグと `vexu` を追加する |
| 空間写真 | `SpatialPhotoExporter.swift` | ERP ステレオの HEIC に対応させる |
| 立体視安全性 | `StereoErgonomics.swift` | IPD と極減衰に合わせて再定義する（パノラマには平面の Percival 基準をそのまま当てはめられない） |
| 3DGS 関連 | `MetalSplatter`, `PLYIO`, `SplatIO`, `InfiniSplatRunner` | PANOR Stereo の初期版では不要。ターゲットから外すことを検討する |
| UI / デザイン | [`macOS_App_Development_Style_Guide.md`](../../macOS_App_Development_Style_Guide.md), skill `macos-studio-app-standard` | そのまま継承する |

---

## 8. 開発ロードマップ（案）

```mermaid
flowchart LR
    M0["M0 技術検証<br/>DAP Core ML実測<br/>DA360 Core ML変換・比較"] --> M1["M1 静止画 MVP<br/>Mode A DAP + JBU<br/>ODS 1層 + 極減衰<br/>SBS/TB 書き出し"]
    M1 --> M2["M2 品質<br/>2層LDI + 球面Push-Pull<br/>Auto Depth Range/Sky<br/>プレビュービューア"]
    M2 --> M3["M3 Vision Pro<br/>MV-HEVC + APMP<br/>空間写真"]
    M3 --> M4["M4 動画<br/>時間方向の深度安定化<br/>Quest st3d/sv3d"]
    M4 --> M5["M5 Mode B<br/>パッチハイブリッド<br/>180°/広角対応"]
```

| マイルストーン | 完了条件 |
|---|---|
| M0 | DAP の Core ML 推論時間とピークメモリを Instruments で実測し、ANE への割り当て状況を確認する。DA360-Large を Core ML に変換し、DAP と同じ画像で品質を比べてデフォルトを決める（ライセンスは確認済み） |
| M1 | 8K ERP 1枚から L/R の ERP を生成し、TB / SBS の PNG・JPEG を出力できる。継ぎ目（±180°）に破綻がない |
| M2 | 前景エッジのゴム状の伸びと黒い穴がなくなる。極付近に渦状の歪みがない |
| M3 | Vision Pro の写真アプリで 360° / 180° がネイティブ再生される |
| M4 | 動画で深度のちらつき（フリッカー）が許容範囲に収まる。Quest の標準プレーヤーで立体視再生される |
| M5 | 8K 静止画で Mode A よりエッジの精細さが上回ることを、目視とメトリクスで確認する |

---

## 9. 未解決事項・リスク

| 区分 | 内容 | 対応 |
|---|---|---|
| ライセンス | 当面は非商用なので問題なし。CC BY-NC の表示義務は守る。DAP のライセンス表記の食い違いは、商用化を検討するときに再確認する | `THIRD_PARTY_NOTICES.md` と About 画面にクレジットを記載する |
| 性能 | DAP の 650ms は公表値で、PDF の「2〜3秒」と食い違う | 実測値で置き換える |
| 動画 | PDF は時間方向の一貫性（深度フリッカー対策）に触れていない | M4 で別途調査する（前フレームとの EMA、光学フロー誘導など） |
| ODS の限界 | 極付近は原理的にステレオにならない。近景が大きいと視差が過大になる | 極減衰と D_near で緩和し、UI でユーザーが調整できるようにする |
| 未検証の数値 | 360MonoDepth のパラメータ、SPAG4d の閾値、FP16 の誤差 0.1〜0.5%、ANE 消費電力、PanDA の 40GB | 設計の初期値としてだけ使い、実装時に検証する |
| 仕様 | APMP 180° の推奨解像度・ビットレート | Apple の HLS オーサリング仕様を確認する |

---

## 10. 参考リンク

- DAP: https://github.com/Insta360-Research-Team/DAP / Core ML 版: https://huggingface.co/pearsonkyle/DepthAnyPanorama-coreml
- DA360: arXiv:2512.22819 / https://github.com/antigravity-tech/DA360
- SPAG4d: https://github.com/cedarconnor/SPAG4d
- Depth Anything V2: https://github.com/DepthAnything/Depth-Anything-V2
- Depth Anything 3: https://github.com/ByteDance-Seed/Depth-Anything-3
- 360MonoDepth: arXiv:2111.15669（Rey-Area et al., CVPR 2022）
- MatryODShka: arXiv:2008.06534（Attal et al., ECCV 2020）/ Google Jump「Rendering Omni-directional Stereo Content」
- Spatial Media（st3d / sv3d）: https://github.com/google/spatial-media
- Apple: WWDC25「Learn about Apple Projected Media Profile」、サンプル「Converting projected video to Apple Projected Media Profile」「Converting side-by-side 3D video to multiview HEVC and spatial video」
